import { IsString, MinLength, IsEnum } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';
import { ItemDonationCategory } from '../../auth/dto/register-ong.dto';

export class CreateDonationDto {
  @ApiProperty({ example: 'prato-cheio' })
  @IsString()
  ongId!: string;

  @ApiProperty({ enum: ItemDonationCategory, example: 'food' })
  @IsEnum(ItemDonationCategory)
  category!: ItemDonationCategory;

  @ApiProperty({ example: '3 pacotes de arroz 5kg e 2 pacotes de feijão', minLength: 3 })
  @IsString()
  @MinLength(3)
  description!: string;
}
