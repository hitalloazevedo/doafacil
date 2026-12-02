import { Injectable, NotFoundException, ForbiddenException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { UpdateOngDto } from './dto/update-ong.dto';

@Injectable()
export class OngsService {
  constructor(private prisma: PrismaService) {}

  private formatOng(ong: any) {
    return {
      id: ong.id,
      email: ong.email,
      name: ong.name,
      taxID: ong.taxID,
      description: ong.description,
      coverImageUrl: ong.coverImageUrl,
      causes: JSON.parse(ong.causes),
      acceptedCategories: JSON.parse(ong.acceptedCategories),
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

  private async getMonthlyCompletedDonations(ongId: string): Promise<number> {
    const now = new Date();
    const startOfMonth = new Date(now.getFullYear(), now.getMonth(), 1);

    return this.prisma.itemDonation.count({
      where: {
        ongId,
        status: 'completed',
        completedAt: {
          gte: startOfMonth,
        },
      },
    });
  }

  async listApproved(search?: string, cause?: string, featured?: boolean) {
    const where: any = { registrationStatus: 'approved' };

    if (search) {
      where.name = { contains: search };
    }

    if (featured !== undefined) {
      where.featured = featured;
    }

    const ongs = await this.prisma.ong.findMany({ where });

    let results = ongs.map((o) => this.formatOng(o));

    // Filter by cause in the JSON array (SQLite doesn't support JSON contains)
    if (cause) {
      results = results.filter((o: any) => o.causes.includes(cause));
    }

    return results;
  }

  async findById(id: string) {
    const ong = await this.prisma.ong.findUnique({ where: { id } });
    if (!ong || ong.registrationStatus !== 'approved') {
      throw new NotFoundException('ONG não encontrada.');
    }

    const formatted = this.formatOng(ong);
    const monthlyCompletedDonations = await this.getMonthlyCompletedDonations(ong.id);

    return { ...formatted, monthlyCompletedDonations };
  }

  async getOwnProfile(user: any) {
    if (user.userType !== 'ong' || !user.ong) {
      throw new ForbiddenException('Acesso restrito a ONGs.');
    }

    return this.formatOng(user.ong);
  }

  async updateOwnProfile(user: any, dto: UpdateOngDto) {
    if (user.userType !== 'ong' || !user.ong) {
      throw new ForbiddenException('Acesso restrito a ONGs.');
    }

    const updateData: any = {};

    if (dto.email !== undefined) {
      updateData.email = dto.email;
      // Also update the User record email
      await this.prisma.user.update({
        where: { id: user.id },
        data: { email: dto.email },
      });
    }
    if (dto.description !== undefined) updateData.description = dto.description;
    if (dto.coverImageUrl !== undefined) updateData.coverImageUrl = dto.coverImageUrl;
    if (dto.whatsappNumber !== undefined) updateData.whatsappNumber = dto.whatsappNumber;
    if (dto.causes !== undefined) updateData.causes = JSON.stringify(dto.causes);
    if (dto.acceptedCategories !== undefined)
      updateData.acceptedCategories = JSON.stringify(dto.acceptedCategories);
    if (dto.pixKey !== undefined) updateData.pixKey = dto.pixKey;
    if (dto.pixKeyType !== undefined) updateData.pixKeyType = dto.pixKeyType;
    if (dto.address) {
      updateData.street = dto.address.street;
      updateData.city = dto.address.city;
      updateData.state = dto.address.state;
      updateData.zipCode = dto.address.zipCode;
    }

    const updatedOng = await this.prisma.ong.update({
      where: { id: user.ong.id },
      data: updateData,
    });

    return this.formatOng(updatedOng);
  }

  async getOngDonationsDashboard(user: any, statusFilter?: string) {
    if (user.userType !== 'ong' || !user.ong) {
      throw new ForbiddenException('Acesso restrito a ONGs.');
    }

    const ongId = user.ong.id;

    // Stats
    const now = new Date();
    const startOfMonth = new Date(now.getFullYear(), now.getMonth(), 1);

    const [pendingCount, completedThisMonth, totalCompleted] = await Promise.all([
      this.prisma.itemDonation.count({ where: { ongId, status: 'pending' } }),
      this.prisma.itemDonation.count({
        where: {
          ongId,
          status: 'completed',
          completedAt: { gte: startOfMonth },
        },
      }),
      this.prisma.itemDonation.count({ where: { ongId, status: 'completed' } }),
    ]);

    const stats = { pendingCount, completedThisMonth, totalCompleted };

    // Donations list
    const where: any = { ongId };
    if (statusFilter) {
      where.status = statusFilter;
    }

    const donations = await this.prisma.itemDonation.findMany({
      where,
      include: {
        donor: { include: { user: true } },
        deliveryConfirmation: true,
      },
      orderBy: { createdAt: 'desc' },
    });

    const formattedDonations = donations.map((d) => {
      const result: any = {
        id: d.id,
        donorId: d.donorId,
        ongId: d.ongId,
        category: d.category,
        description: d.description,
        status: d.status,
        createdAt: d.createdAt.toISOString(),
        completedAt: d.completedAt ? d.completedAt.toISOString() : null,
        canceledAt: d.canceledAt ? d.canceledAt.toISOString() : null,
        canceledBy: d.canceledBy ?? null,
        cancelReason: d.cancelReason ?? null,
        donorName: `${d.donor.firstName} ${d.donor.lastName}`,
        donorWhatsapp: d.donor.whatsappNumber ?? null,
      };

      // confirmationCode visible only for pending donations
      if (d.status === 'pending' && d.deliveryConfirmation) {
        result.confirmationCode = d.deliveryConfirmation.plainCode;
      } else {
        result.confirmationCode = null;
      }

      return result;
    });

    return { stats, donations: formattedDonations };
  }
}
