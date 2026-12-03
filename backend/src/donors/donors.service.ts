import { Injectable, ForbiddenException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { UpdateDonorDto } from './dto/update-donor.dto';

@Injectable()
export class DonorsService {
  constructor(private prisma: PrismaService) {}

  private formatDonor(donor: any, userEmail: string) {
    return {
      id: donor.id,
      email: userEmail,
      firstName: donor.firstName,
      lastName: donor.lastName,
      whatsappNumber: donor.whatsappNumber,
      address: {
        street: donor.street,
        city: donor.city,
        state: donor.state,
        zipCode: donor.zipCode,
      },
    };
  }

  async getProfile(user: any) {
    if (user.userType !== 'donor' || !user.donor) {
      throw new ForbiddenException('Acesso restrito a doadores.');
    }

    return this.formatDonor(user.donor, user.email);
  }

  async updateProfile(user: any, dto: UpdateDonorDto) {
    if (user.userType !== 'donor' || !user.donor) {
      throw new ForbiddenException('Acesso restrito a doadores.');
    }

    const donorUpdate: any = {};
    if (dto.firstName !== undefined) donorUpdate.firstName = dto.firstName;
    if (dto.lastName !== undefined) donorUpdate.lastName = dto.lastName;
    if (dto.whatsappNumber !== undefined) donorUpdate.whatsappNumber = dto.whatsappNumber;
    if (dto.address) {
      donorUpdate.street = dto.address.street;
      donorUpdate.city = dto.address.city;
      donorUpdate.state = dto.address.state;
      donorUpdate.zipCode = dto.address.zipCode;
    }

    // Update email on User table if provided
    if (dto.email !== undefined) {
      await this.prisma.user.update({
        where: { id: user.id },
        data: { email: dto.email },
      });
    }

    const updatedDonor = await this.prisma.donor.update({
      where: { userId: user.id },
      data: donorUpdate,
      include: { user: true },
    });

    return this.formatDonor(updatedDonor, updatedDonor.user.email);
  }
}
