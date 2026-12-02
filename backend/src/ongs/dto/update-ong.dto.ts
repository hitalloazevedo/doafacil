import {
  IsEmail,
  IsString,
  IsOptional,
  IsArray,
  ArrayMinSize,
  IsEnum,
  IsUrl,
  ValidateNested,
} from 'class-validator';
import { Type } from 'class-transformer';
import { ApiPropertyOptional } from '@nestjs/swagger';
import { AddressDto } from '../../auth/dto/register-donor.dto';
import { Cause, ItemDonationCategory, PixKeyType } from '../../auth/dto/register-ong.dto';

export class UpdateOngDto {
  @ApiPropertyOptional({ example: 'contato@ong.org' })
  @IsOptional()
  @IsEmail()
  email?: string;

  @ApiPropertyOptional({ example: 'Nova descrição' })
  @IsOptional()
  @IsString()
  description?: string;

  @ApiPropertyOptional({ example: 'https://example.com/image.png' })
  @IsOptional()
  @IsUrl()
  coverImageUrl?: string;

  @ApiPropertyOptional({ type: AddressDto })
  @IsOptional()
  @ValidateNested()
  @Type(() => AddressDto)
  address?: AddressDto;

  @ApiPropertyOptional({ example: '+5519999990002' })
  @IsOptional()
  @IsString()
  whatsappNumber?: string;

  @ApiPropertyOptional({ enum: Cause, isArray: true })
  @IsOptional()
  @IsArray()
  @ArrayMinSize(1)
  @IsEnum(Cause, { each: true })
  causes?: Cause[];

  @ApiPropertyOptional({ enum: ItemDonationCategory, isArray: true })
  @IsOptional()
  @IsArray()
  @ArrayMinSize(1)
  @IsEnum(ItemDonationCategory, { each: true })
  acceptedCategories?: ItemDonationCategory[];

  @ApiPropertyOptional({ example: '12.345.678/0001-92' })
  @IsOptional()
  @IsString()
  pixKey?: string;

  @ApiPropertyOptional({ enum: PixKeyType })
  @IsOptional()
  @IsEnum(PixKeyType)
  pixKeyType?: PixKeyType;
}
