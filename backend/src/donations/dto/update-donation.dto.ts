import { IsString, MinLength, IsEnum, IsOptional } from 'class-validator';
import { ApiPropertyOptional } from '@nestjs/swagger';
import { ItemDonationCategory } from '../../auth/dto/register-ong.dto';

export class UpdateDonationDto {
  @ApiPropertyOptional({ enum: ItemDonationCategory })
  @IsOptional()
  @IsEnum(ItemDonationCategory)
  category?: ItemDonationCategory;

  @ApiPropertyOptional({ example: 'Descrição atualizada', minLength: 3 })
  @IsOptional()
  @IsString()
  @MinLength(3)
  description?: string;
}
