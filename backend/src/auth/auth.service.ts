import {
  Injectable,
  UnauthorizedException,
  ConflictException,
  BadRequestException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcrypt';
import { PrismaService } from '../prisma/prisma.service';
import { LoginDto } from './dto/login.dto';
import { RegisterDonorDto } from './dto/register-donor.dto';
import { RegisterOngDto } from './dto/register-ong.dto';

const SALT_ROUNDS = 10;

@Injectable()
export class AuthService {
  constructor(
    private prisma: PrismaService,
    private jwtService: JwtService,
  ) {}

  private generateToken(userId: string, email: string, userType: string): string {
    return this.jwtService.sign({
      sub: userId,
      email,
      userType,
    });
  }

  private formatDonor(donor: any) {
    return {
      id: donor.id,
      email: donor.user?.email ?? donor.email,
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

  private formatAdmin(admin: any) {
    return {
      id: admin.id,
      email: admin.email,
      name: admin.name,
    };
  }

  private buildMeResponse(user: any) {
    const result: any = { userType: user.userType };

    if (user.userType === 'donor' && user.donor) {
      result.donor = this.formatDonor({ ...user.donor, email: user.email });
    } else {
      result.donor = null;
    }

    if (user.userType === 'ong' && user.ong) {
      result.ong = this.formatOng(user.ong);
    } else {
      result.ong = null;
    }

    if (user.userType === 'admin' && user.admin) {
      result.admin = this.formatAdmin(user.admin);
    } else {
      result.admin = null;
    }

    return result;
  }

  async login(dto: LoginDto) {
    const user = await this.prisma.user.findUnique({
      where: { email: dto.email },
      include: { donor: true, ong: true, admin: true },
    });

    if (!user) {
      throw new UnauthorizedException('Credenciais inválidas.');
    }

    const passwordValid = await bcrypt.compare(dto.password, user.passwordHash);
    if (!passwordValid) {
      throw new UnauthorizedException('Credenciais inválidas.');
    }

    const token = this.generateToken(user.id, user.email, user.userType);
    const me = this.buildMeResponse(user);

    return { ...me, token };
  }

  async registerDonor(dto: RegisterDonorDto) {
    const existing = await this.prisma.user.findUnique({
      where: { email: dto.email },
    });
    if (existing) {
      throw new ConflictException('E-mail já cadastrado.');
    }

    const passwordHash = await bcrypt.hash(dto.password, SALT_ROUNDS);

    const user = await this.prisma.user.create({
      data: {
        email: dto.email,
        passwordHash,
        userType: 'donor',
        donor: {
          create: {
            firstName: dto.firstName,
            lastName: dto.lastName,
            whatsappNumber: dto.whatsappNumber,
            street: dto.address.street,
            city: dto.address.city,
            state: dto.address.state,
            zipCode: dto.address.zipCode,
          },
        },
      },
      include: { donor: true, ong: true, admin: true },
    });

    const token = this.generateToken(user.id, user.email, user.userType);
    const me = this.buildMeResponse(user);

    return { ...me, token };
  }

  async registerOng(dto: RegisterOngDto) {
    const existingEmail = await this.prisma.user.findUnique({
      where: { email: dto.email },
    });
    if (existingEmail) {
      throw new ConflictException('E-mail já cadastrado.');
    }

    const existingTaxID = await this.prisma.ong.findUnique({
      where: { taxID: dto.taxID },
    });
    if (existingTaxID) {
      throw new ConflictException('CNPJ já cadastrado.');
    }

    const passwordHash = await bcrypt.hash(dto.password, SALT_ROUNDS);

    // Generate a slug-like id from the name
    const slug = dto.name
      .toLowerCase()
      .normalize('NFD')
      .replace(/[\u0300-\u036f]/g, '')
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/(^-|-$)/g, '');

    const user = await this.prisma.user.create({
      data: {
        email: dto.email,
        passwordHash,
        userType: 'ong',
        ong: {
          create: {
            id: slug,
            email: dto.email,
            name: dto.name,
            taxID: dto.taxID,
            description: dto.description,
            coverImageUrl: dto.coverImageUrl,
            causes: JSON.stringify(dto.causes),
            acceptedCategories: JSON.stringify(dto.acceptedCategories),
            pixKey: dto.pixKey,
            pixKeyType: dto.pixKeyType,
            whatsappNumber: dto.whatsappNumber,
            street: dto.address.street,
            city: dto.address.city,
            state: dto.address.state,
            zipCode: dto.address.zipCode,
            registrationStatus: 'pending',
            featured: false,
          },
        },
      },
      include: { donor: true, ong: true, admin: true },
    });

    const token = this.generateToken(user.id, user.email, user.userType);
    const me = this.buildMeResponse(user);

    return { ...me, token };
  }

  async getMe(user: any) {
    return this.buildMeResponse(user);
  }
}
