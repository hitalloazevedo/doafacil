import { PrismaClient } from '@prisma/client';
import * as bcrypt from 'bcrypt';

const prisma = new PrismaClient();

const SALT_ROUNDS = 10;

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

const ongs: OngSeedData[] = [
  {
    id: 'amigos-de-patas',
    email: 'contato@amigos-de-patas.org',
    name: 'Amigos de Patas',
    taxID: '11.345.678/0001-91',
    description: 'Resgate e reabilitação de animais abandonados na zona sul.',
    causes: ['animals'],
    coverImageUrl:
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS4i4YJbb56OxdCjCOAWLZduqeXvJlJiChSN6KTdN_DbEmsMh3XvE-LwRa8&s=10',
    address: {
      street: 'Rua das Acácias, 120',
      city: 'São Paulo',
      state: 'SP',
      zipCode: '04101-000',
    },
    whatsappNumber: '+5519999990001',
    pixKey: 'a1b2c3d4-0000-4000-8000-000000000001',
    pixKeyType: 'random',
    registrationStatus: 'approved',
    featured: true,
    acceptedCategories: ['food', 'hygiene', 'medicine'],
  },
  {
    id: 'prato-cheio',
    email: 'contato@prato-cheio.org',
    name: 'Prato Cheio',
    taxID: '12.345.678/0001-92',
    description: 'Distribuição de refeições para famílias em situação de vulnerabilidade.',
    causes: ['hunger'],
    coverImageUrl:
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS4i4YJbb56OxdCjCOAWLZduqeXvJlJiChSN6KTdN_DbEmsMh3XvE-LwRa8&s=10',
    address: { street: 'Av. Brasil, 450', city: 'Campinas', state: 'SP', zipCode: '13010-000' },
    whatsappNumber: '+5519999990002',
    pixKey: '12.345.678/0001-92',
    pixKeyType: 'cnpj',
    registrationStatus: 'approved',
    featured: true,
    acceptedCategories: ['food'],
  },
  {
    id: 'mesa-solidaria',
    email: 'contato@mesa-solidaria.org',
    name: 'Mesa Solidária',
    taxID: '13.345.678/0001-93',
    description:
      'Garantindo segurança alimentar para famílias em situação de vulnerabilidade extrema na região.',
    causes: ['hunger'],
    coverImageUrl:
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS4i4YJbb56OxdCjCOAWLZduqeXvJlJiChSN6KTdN_DbEmsMh3XvE-LwRa8&s=10',
    address: {
      street: 'Rua da Esperança, 88',
      city: 'Campinas',
      state: 'SP',
      zipCode: '13015-100',
    },
    whatsappNumber: '+5519999990003',
    pixKey: 'contato@mesa-solidaria.org',
    pixKeyType: 'email',
    registrationStatus: 'approved',
    featured: false,
    acceptedCategories: ['food', 'hygiene'],
  },
  {
    id: 'agasalho-acolhedor',
    email: 'contato@agasalho-acolhedor.org',
    name: 'Agasalho Acolhedor',
    taxID: '14.345.678/0001-94',
    description:
      'Coleta e distribuição de roupas de frio, cobertores e calçados para pessoas em situação de rua.',
    causes: ['homelessness'],
    coverImageUrl:
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS4i4YJbb56OxdCjCOAWLZduqeXvJlJiChSN6KTdN_DbEmsMh3XvE-LwRa8&s=10',
    address: {
      street: 'Rua do Comércio, 301',
      city: 'Sorocaba',
      state: 'SP',
      zipCode: '18010-000',
    },
    whatsappNumber: '+5519999990004',
    pixKey: '+5519999990004',
    pixKeyType: 'phone',
    registrationStatus: 'approved',
    featured: false,
    acceptedCategories: ['clothing'],
  },
  {
    id: 'espaco-crianca-feliz',
    email: 'contato@espaco-crianca-feliz.org',
    name: 'Espaço Criança Feliz',
    taxID: '15.345.678/0001-95',
    description:
      'Apoio educacional e recreativo no contraturno escolar para crianças de comunidades carentes.',
    causes: ['children', 'education'],
    coverImageUrl:
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS4i4YJbb56OxdCjCOAWLZduqeXvJlJiChSN6KTdN_DbEmsMh3XvE-LwRa8&s=10',
    address: { street: 'Rua das Flores, 57', city: 'Limeira', state: 'SP', zipCode: '13480-000' },
    whatsappNumber: '+5519999990005',
    pixKey: 'a1b2c3d4-0000-4000-8000-000000000005',
    pixKeyType: 'random',
    registrationStatus: 'approved',
    featured: false,
    acceptedCategories: ['toys', 'other'],
  },
  {
    id: 'saude-solidaria',
    email: 'contato@saude-solidaria.org',
    name: 'Saúde Solidária',
    taxID: '21.345.678/0001-91',
    description:
      'Distribuição de medicamentos e kits de higiene para famílias atendidas por postos de saúde da região.',
    causes: ['health'],
    coverImageUrl:
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS4i4YJbb56OxdCjCOAWLZduqeXvJlJiChSN6KTdN_DbEmsMh3XvE-LwRa8&s=10',
    address: { street: 'Rua da Saúde, 210', city: 'Campinas', state: 'SP', zipCode: '13020-000' },
    whatsappNumber: '+5519999990006',
    pixKey: 'contato@saude-solidaria.org',
    pixKeyType: 'email',
    registrationStatus: 'pending',
    featured: false,
    acceptedCategories: ['medicine', 'hygiene'],
  },
  {
    id: 'quintal-educativo',
    email: 'contato@quintal-educativo.org',
    name: 'Quintal Educativo',
    taxID: '22.345.678/0001-92',
    description: 'Reforço escolar e oficinas culturais para crianças de comunidades da periferia.',
    causes: ['education', 'children'],
    coverImageUrl:
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS4i4YJbb56OxdCjCOAWLZduqeXvJlJiChSN6KTdN_DbEmsMh3XvE-LwRa8&s=10',
    address: {
      street: 'Av. dos Estudantes, 45',
      city: 'Sorocaba',
      state: 'SP',
      zipCode: '18020-000',
    },
    whatsappNumber: '+5519999990007',
    pixKey: '22.345.678/0001-92',
    pixKeyType: 'cnpj',
    registrationStatus: 'pending',
    featured: false,
    acceptedCategories: ['toys', 'other'],
  },
];

async function main() {
  console.log('🌱 Seeding database...');

  // Seed admin
  const adminPasswordHash = await bcrypt.hash('admin123', SALT_ROUNDS);
  const adminUser = await prisma.user.upsert({
    where: { email: 'admin@doafacil.com' },
    update: {},
    create: {
      email: 'admin@doafacil.com',
      passwordHash: adminPasswordHash,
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

  // Seed a test donor account (for development / demo)
  const testDonorHash = await bcrypt.hash('teste123', SALT_ROUNDS);
  const testDonor = await prisma.user.upsert({
    where: { email: 'doador@teste.com' },
    update: {},
    create: {
      email: 'doador@teste.com',
      passwordHash: testDonorHash,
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

  // Seed a test ONG account (already approved, for development / demo)
  const testOngHash = await bcrypt.hash('teste123', SALT_ROUNDS);
  const testOng = await prisma.user.upsert({
    where: { email: 'ong@teste.com' },
    update: {},
    create: {
      email: 'ong@teste.com',
      passwordHash: testOngHash,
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
          causes: JSON.stringify(['hunger', 'children']),
          acceptedCategories: JSON.stringify(['food', 'hygiene']),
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

  // Seed ONGs
  const ongPasswordHash = await bcrypt.hash('ong12345', SALT_ROUNDS);

  for (const ong of ongs) {
    const ongUser = await prisma.user.upsert({
      where: { email: ong.email },
      update: {},
      create: {
        email: ong.email,
        passwordHash: ongPasswordHash,
        userType: 'ong',
        ong: {
          create: {
            id: ong.id,
            email: ong.email,
            name: ong.name,
            taxID: ong.taxID,
            description: ong.description,
            coverImageUrl: ong.coverImageUrl,
            causes: JSON.stringify(ong.causes),
            acceptedCategories: JSON.stringify(ong.acceptedCategories),
            pixKey: ong.pixKey,
            pixKeyType: ong.pixKeyType,
            whatsappNumber: ong.whatsappNumber,
            street: ong.address.street,
            city: ong.address.city,
            state: ong.address.state,
            zipCode: ong.address.zipCode,
            registrationStatus: ong.registrationStatus,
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
