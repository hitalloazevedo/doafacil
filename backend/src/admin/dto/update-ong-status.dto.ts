import { IsEnum, IsBoolean, IsOptional } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export enum RegistrationStatusAction {
  APPROVED = 'approved',
  REJECTED = 'rejected',
}

export class UpdateOngStatusDto {
  @ApiProperty({ enum: RegistrationStatusAction, example: 'approved' })
  @IsEnum(RegistrationStatusAction)
  registrationStatus!: RegistrationStatusAction;

  @ApiPropertyOptional({
    description: 'Opcionalmente marca/desmarca destaque na Home',
    example: true,
  })
  @IsOptional()
  @IsBoolean()
  featured?: boolean;
}
