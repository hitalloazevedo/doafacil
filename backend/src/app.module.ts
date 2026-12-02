import { Module } from '@nestjs/common';
import { PrismaModule } from './prisma/prisma.module';
import { AuthModule } from './auth/auth.module';
import { DonorsModule } from './donors/donors.module';
import { OngsModule } from './ongs/ongs.module';
import { DonationsModule } from './donations/donations.module';
import { AdminModule } from './admin/admin.module';

@Module({
  imports: [
    PrismaModule,
    AuthModule,
    DonorsModule,
    OngsModule,
    DonationsModule,
    AdminModule,
  ],
})
export class AppModule {}
