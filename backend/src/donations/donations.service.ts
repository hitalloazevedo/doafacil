import {
  Injectable,
  BadRequestException,
  NotFoundException,
  ForbiddenException,
} from '@nestjs/common';
import { randomBytes } from 'crypto';
import * as bcrypt from 'bcrypt';
import { PrismaService } from '../prisma/prisma.service';
import { CreateDonationDto } from './dto/create-donation.dto';
import { UpdateDonationDto } from './dto/update-donation.dto';

const ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const CODE_LENGTH = 4;
const SALT_ROUNDS = 10;
const MAX_FAILED_ATTEMPTS = 5;
const CODE_EXPIRY_DAYS = 7;

function generateCode(length = CODE_LENGTH): string {
  const bytes = randomBytes(length);
  return Array.from(bytes)
    .map((b) => ALPHABET[b % ALPHABET.length])
    .join('');
}

@Injectable()
export class DonationsService {
  constructor(private prisma: PrismaService) {}

  private formatDonorView(donation: any) {
    const result: any = {
      id: donation.id,
      donorId: donation.donorId,
      ongId: donation.ongId,
      category: donation.category,
      description: donation.description,
      status: donation.status,
      createdAt: donation.createdAt instanceof Date ? donation.createdAt.toISOString() : donation.createdAt,
      completedAt: donation.completedAt
        ? donation.completedAt instanceof Date ? donation.completedAt.toISOString() : donation.completedAt
        : null,
      canceledAt: donation.canceledAt
        ? donation.canceledAt instanceof Date ? donation.canceledAt.toISOString() : donation.canceledAt
        : null,
      canceledBy: donation.canceledBy ?? null,
      cancelReason: donation.cancelReason ?? null,
    };

    if (donation.ong) {
      result.ong = {
        id: donation.ong.id,
        name: donation.ong.name,
        whatsappNumber: donation.ong.whatsappNumber,
        coverImageUrl: donation.ong.coverImageUrl,
      };
    }

    return result;
  }

  async create(user: any, dto: CreateDonationDto) {
    if (user.userType !== 'donor' || !user.donor) {
      throw new ForbiddenException('Apenas doadores podem criar doações.');
    }

    // Validate ONG exists and is approved
    const ong = await this.prisma.ong.findUnique({
      where: { id: dto.ongId },
    });

    if (!ong) {
      throw new NotFoundException('ONG não encontrada.');
    }

    if (ong.registrationStatus !== 'approved') {
      throw new BadRequestException('Esta ONG ainda não foi aprovada.');
    }

    // Validate category is accepted by the ONG
    const acceptedCategories: string[] = JSON.parse(ong.acceptedCategories);
    if (!acceptedCategories.includes(dto.category)) {
      throw new BadRequestException(
        `Esta ONG não aceita doações da categoria "${dto.category}".`,
      );
    }

    // Generate confirmation code
    const plainCode = generateCode();
    const codeHash = await bcrypt.hash(plainCode, SALT_ROUNDS);
    const expiresAt = new Date();
    expiresAt.setDate(expiresAt.getDate() + CODE_EXPIRY_DAYS);

    // Create donation + delivery confirmation in a transaction
    const donation = await this.prisma.itemDonation.create({
      data: {
        donorId: user.donor.id,
        ongId: dto.ongId,
        category: dto.category,
        description: dto.description,
        status: 'pending',
        deliveryConfirmation: {
          create: {
            codeHash,
            plainCode,
            expiresAt,
            failedAttempts: 0,
          },
        },
      },
      include: { ong: true },
    });

    // Return donor view (NO confirmationCode)
    return this.formatDonorView(donation);
  }

  async getDonorHistory(user: any) {
    if (user.userType !== 'donor' || !user.donor) {
      throw new ForbiddenException('Apenas doadores podem acessar este recurso.');
    }

    const donations = await this.prisma.itemDonation.findMany({
      where: { donorId: user.donor.id },
      include: { ong: true },
      orderBy: { createdAt: 'desc' },
    });

    return donations.map((d) => this.formatDonorView(d));
  }

  async update(user: any, donationId: string, dto: UpdateDonationDto) {
    if (user.userType !== 'donor' || !user.donor) {
      throw new ForbiddenException('Apenas doadores podem editar doações.');
    }

    const donation = await this.prisma.itemDonation.findUnique({
      where: { id: donationId },
      include: { ong: true },
    });

    if (!donation) {
      throw new NotFoundException('Doação não encontrada.');
    }

    if (donation.donorId !== user.donor.id) {
      throw new ForbiddenException('Você não tem permissão para editar esta doação.');
    }

    if (donation.status !== 'pending') {
      throw new BadRequestException('Apenas doações pendentes podem ser editadas.');
    }

    // If updating category, validate it's accepted by the ONG
    if (dto.category) {
      const acceptedCategories: string[] = JSON.parse(donation.ong.acceptedCategories);
      if (!acceptedCategories.includes(dto.category)) {
        throw new BadRequestException(
          `Esta ONG não aceita doações da categoria "${dto.category}".`,
        );
      }
    }

    const updateData: any = {};
    if (dto.category !== undefined) updateData.category = dto.category;
    if (dto.description !== undefined) updateData.description = dto.description;

    const updated = await this.prisma.itemDonation.update({
      where: { id: donationId },
      data: updateData,
      include: { ong: true },
    });

    return this.formatDonorView(updated);
  }

  async confirmDelivery(user: any, donationId: string, code: string) {
    if (user.userType !== 'donor' || !user.donor) {
      throw new ForbiddenException('Apenas doadores podem confirmar entregas.');
    }

    const donation = await this.prisma.itemDonation.findUnique({
      where: { id: donationId },
      include: { deliveryConfirmation: true, ong: true },
    });

    if (!donation) {
      throw new NotFoundException('Doação não encontrada.');
    }

    if (donation.donorId !== user.donor.id) {
      throw new ForbiddenException('Você não tem permissão para confirmar esta doação.');
    }

    if (donation.status !== 'pending') {
      throw new BadRequestException('Esta doação não está mais pendente.');
    }

    const dc = donation.deliveryConfirmation;
    if (!dc) {
      throw new BadRequestException('Código de confirmação não encontrado.');
    }

    // Check if max failed attempts exceeded
    if (dc.failedAttempts >= MAX_FAILED_ATTEMPTS) {
      return { result: 'tooManyAttempts', donation: null, ongsHelpedThisMonth: null };
    }

    // Check if code has expired
    if (new Date() > dc.expiresAt) {
      return { result: 'expired', donation: null, ongsHelpedThisMonth: null };
    }

    // Validate code
    const codeValid = await bcrypt.compare(code, dc.codeHash);

    if (!codeValid) {
      // Increment failed attempts
      await this.prisma.deliveryConfirmation.update({
        where: { id: dc.id },
        data: { failedAttempts: dc.failedAttempts + 1 },
      });

      return { result: 'wrongCode', donation: null, ongsHelpedThisMonth: null };
    }

    // Code is correct — mark donation as completed
    const now = new Date();
    const updatedDonation = await this.prisma.itemDonation.update({
      where: { id: donationId },
      data: {
        status: 'completed',
        completedAt: now,
      },
      include: { ong: true },
    });

    // Calculate ONGs helped this month
    const startOfMonth = new Date(now.getFullYear(), now.getMonth(), 1);
    const distinctOngs = await this.prisma.itemDonation.findMany({
      where: {
        donorId: user.donor.id,
        status: 'completed',
        completedAt: { gte: startOfMonth },
      },
      select: { ongId: true },
      distinct: ['ongId'],
    });

    return {
      result: 'confirmed',
      donation: this.formatDonorView(updatedDonation),
      ongsHelpedThisMonth: distinctOngs.length,
    };
  }

  async cancel(user: any, donationId: string, cancelReason?: string) {
    const donation = await this.prisma.itemDonation.findUnique({
      where: { id: donationId },
      include: { ong: true },
    });

    if (!donation) {
      throw new NotFoundException('Doação não encontrada.');
    }

    if (donation.status !== 'pending') {
      throw new BadRequestException('Apenas doações pendentes podem ser canceladas.');
    }

    // Determine who is canceling
    let canceledBy: string;

    if (user.userType === 'donor' && user.donor) {
      if (donation.donorId !== user.donor.id) {
        throw new ForbiddenException('Você não tem permissão para cancelar esta doação.');
      }
      canceledBy = 'donor';
    } else if (user.userType === 'ong' && user.ong) {
      if (donation.ongId !== user.ong.id) {
        throw new ForbiddenException('Você não tem permissão para cancelar esta doação.');
      }
      canceledBy = 'ong';
    } else {
      throw new ForbiddenException('Sem permissão para cancelar esta doação.');
    }

    const updated = await this.prisma.itemDonation.update({
      where: { id: donationId },
      data: {
        status: 'canceled',
        canceledAt: new Date(),
        canceledBy,
        cancelReason: cancelReason ?? null,
      },
      include: { ong: true },
    });

    return {
      id: updated.id,
      donorId: updated.donorId,
      ongId: updated.ongId,
      category: updated.category,
      description: updated.description,
      status: updated.status,
      createdAt: updated.createdAt.toISOString(),
      completedAt: updated.completedAt ? updated.completedAt.toISOString() : null,
      canceledAt: updated.canceledAt ? updated.canceledAt.toISOString() : null,
      canceledBy: updated.canceledBy ?? null,
      cancelReason: updated.cancelReason ?? null,
    };
  }
}
