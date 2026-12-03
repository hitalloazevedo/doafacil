import {
  PrismaClient,
  Cause,
  ItemDonationCategory,
  PixKeyType,
  RegistrationStatus,
} from '@prisma/client';
import * as bcrypt from 'bcrypt';
import ongsData from '../docs/seed/ongs.json';

const prisma = new PrismaClient();

const SALT_ROUNDS = 10;
const SEED_PASSWORD = process.env.SEED_PASSWORD ?? 'doafacil123';

interface OngSeedData {
  id: string;
  email: string;
  name: string;
  taxID: string;
  description: string;
  causes: string[];
  coverImageUrl: string;
  address: { street: string; city: string; state: string; zipCode: string };
  whatsappNumber: string;
  pixKey: string;
  pixKeyType: string;
  registrationStatus: string;
  featured: boolean;
  acceptedCategories: string[];
}

const ongs = ongsData as OngSeedData[];

async function main() {
  console.log('🌱 Seeding database...');

  const seedPasswordHash = await bcrypt.hash(SEED_PASSWORD, SALT_ROUNDS);

  // Seed admin
  const adminUser = await prisma.user.upsert({
    where: { email: 'admin@doafacil.com' },
    update: {},
    create: {
      email: 'admin@doafacil.com',
      passwordHash: seedPasswordHash,
      userType: 'admin',
      admin: {
        create: {
          name: 'Administrador',
          email: 'admin@doafacil.com',
        },
      },
    },
  });
  console.log(`  ✅ Admin created: ${adminUser.email}`);

  // Seed demo donor account (required by plan US-00 CA-9)
  const demoDonor = await prisma.user.upsert({
    where: { email: 'maria@email.com' },
    update: {},
    create: {
      email: 'maria@email.com',
      passwordHash: seedPasswordHash,
      userType: 'donor',
      donor: {
        create: {
          firstName: 'Maria',
          lastName: 'Silva',
          whatsappNumber: '+5519999991111',
          street: 'Av. Brasil, 100',
          city: 'Campinas',
          state: 'SP',
          zipCode: '13010-000',
        },
      },
    },
  });
  console.log(`  ✅ Demo donor created: ${demoDonor.email}`);

  // Seed a test donor account (existing, for development / demo)
  const testDonor = await prisma.user.upsert({
    where: { email: 'doador@teste.com' },
    update: {},
    create: {
      email: 'doador@teste.com',
      passwordHash: seedPasswordHash,
      userType: 'donor',
      donor: {
        create: {
          firstName: 'João',
          lastName: 'Teste',
          whatsappNumber: '+5519999991111',
          street: 'Rua de Teste, 100',
          city: 'Campinas',
          state: 'SP',
          zipCode: '13000-000',
        },
      },
    },
  });
  console.log(`  ✅ Test donor created: ${testDonor.email}`);

  // Seed a test ONG account (existing, already approved, for development / demo)
  const testOng = await prisma.user.upsert({
    where: { email: 'ong@teste.com' },
    update: {},
    create: {
      email: 'ong@teste.com',
      passwordHash: seedPasswordHash,
      userType: 'ong',
      ong: {
        create: {
          id: 'ong-teste',
          email: 'ong@teste.com',
          name: 'ONG Teste',
          taxID: '99.999.999/0001-99',
          description: 'ONG de teste para desenvolvimento e demonstração.',
          coverImageUrl:
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS4i4YJbb56OxdCjCOAWLZduqeXvJlJiChSN6KTdN_DbEmsMh3XvE-LwRa8&s=10',
          causes: ['hunger', 'children'] as Cause[],
          acceptedCategories: ['food', 'hygiene'] as ItemDonationCategory[],
          pixKey: 'ong-teste-pix',
          pixKeyType: 'random',
          whatsappNumber: '+5519999990000',
          street: 'Rua das Flores, 200',
          city: 'Campinas',
          state: 'SP',
          zipCode: '13020-000',
          registrationStatus: 'approved',
          featured: false,
        },
      },
    },
  });
  console.log(`  ✅ Test ONG created: ${testOng.email}`);

  // Seed ONGs from the canonical source (docs/seed/ongs.json)
  for (const ong of ongs) {
    const ongUser = await prisma.user.upsert({
      where: { email: ong.email },
      update: {},
      create: {
        email: ong.email,
        passwordHash: seedPasswordHash,
        userType: 'ong',
        ong: {
          create: {
            id: ong.id,
            email: ong.email,
            name: ong.name,
            taxID: ong.taxID,
            description: ong.description,
            coverImageUrl: ong.coverImageUrl,
            causes: ong.causes as Cause[],
            acceptedCategories: ong.acceptedCategories as ItemDonationCategory[],
            pixKey: ong.pixKey,
            pixKeyType: ong.pixKeyType as PixKeyType,
            whatsappNumber: ong.whatsappNumber,
            street: ong.address.street,
            city: ong.address.city,
            state: ong.address.state,
            zipCode: ong.address.zipCode,
            registrationStatus: ong.registrationStatus as RegistrationStatus,
            featured: ong.featured,
          },
        },
      },
    });
    console.log(`  ✅ ONG created: ${ongUser.email} (${ong.id})`);
  }

  console.log('🌱 Seeding complete!');
}

main()
  .catch((e) => {
    console.error('❌ Seed failed:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
