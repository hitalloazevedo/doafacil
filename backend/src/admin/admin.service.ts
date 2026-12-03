import { Injectable, NotFoundException } from '@nestjs/common';
import { RegistrationStatus } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { UpdateOngStatusDto } from './dto/update-ong-status.dto';

@Injectable()
export class AdminService {
  constructor(private prisma: PrismaService) {}

  private formatOng(ong: any) {
    return {
      id: ong.id,
      email: ong.email,
      name: ong.name,
      taxID: ong.taxID,
      description: ong.description,
      coverImageUrl: ong.coverImageUrl,
      causes: ong.causes,
      acceptedCategories: ong.acceptedCategories,
      pixKey: ong.pixKey,
      pixKeyType: ong.pixKeyType,
      whatsappNumber: ong.whatsappNumber,
      address: {
        street: ong.street,
        city: ong.city,
        state: ong.state,
        zipCode: ong.zipCode,
      },
      registrationStatus: ong.registrationStatus,
      featured: ong.featured,
    };
  }

  async listOngs(status?: string) {
    const registrationStatus = (status || 'pending') as RegistrationStatus;

    const ongs = await this.prisma.ong.findMany({
      where: { registrationStatus },
    });

    return ongs.map((o) => this.formatOng(o));
  }

  async updateOngStatus(ongId: string, dto: UpdateOngStatusDto) {
    const ong = await this.prisma.ong.findUnique({ where: { id: ongId } });
    if (!ong) {
      throw new NotFoundException('ONG não encontrada.');
    }

    const updateData: any = {
      registrationStatus: dto.registrationStatus,
    };

    if (dto.featured !== undefined) {
      updateData.featured = dto.featured;
    }

    const updated = await this.prisma.ong.update({
      where: { id: ongId },
      data: updateData,
    });

    return this.formatOng(updated);
  }
}
