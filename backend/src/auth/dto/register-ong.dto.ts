import {
  IsEmail,
  IsString,
  MinLength,
  IsArray,
  ArrayMinSize,
  IsEnum,
  IsUrl,
  ValidateNested,
} from 'class-validator';
import { Type } from 'class-transformer';
import { ApiProperty } from '@nestjs/swagger';
import { AddressDto } from './register-donor.dto';

export enum Cause {
  ANIMALS = 'animals',
  HUNGER = 'hunger',
  HOMELESSNESS = 'homelessness',
  CHILDREN = 'children',
  EDUCATION = 'education',
  HEALTH = 'health',
}

export enum ItemDonationCategory {
  FOOD = 'food',
  CLOTHING = 'clothing',
  HYGIENE = 'hygiene',
  TOYS = 'toys',
  MEDICINE = 'medicine',
  OTHER = 'other',
}

export enum PixKeyType {
  CPF = 'cpf',
  CNPJ = 'cnpj',
  EMAIL = 'email',
  PHONE = 'phone',
  RANDOM = 'random',
}

export class RegisterOngDto {
  @ApiProperty({ example: 'contato@ong.org' })
  @IsEmail()
  email!: string;

  @ApiProperty({ example: 'senha123', minLength: 6 })
  @IsString()
  @MinLength(6)
  password!: string;

  @ApiProperty({ example: 'ONG Esperança' })
  @IsString()
  name!: string;

  @ApiProperty({ example: '12.345.678/0001-92' })
  @IsString()
  taxID!: string;

  @ApiProperty({ type: AddressDto })
  @ValidateNested()
  @Type(() => AddressDto)
  address!: AddressDto;

  @ApiProperty({ example: '+5519999990002' })
  @IsString()
  whatsappNumber!: string;

  @ApiProperty({ example: 'Descrição da ONG' })
  @IsString()
  description!: string;

  @ApiProperty({ example: 'https://example.com/image.png' })
  @IsUrl()
  coverImageUrl!: string;

  @ApiProperty({ enum: Cause, isArray: true, example: ['hunger'] })
  @IsArray()
  @ArrayMinSize(1)
  @IsEnum(Cause, { each: true })
  causes!: Cause[];

  @ApiProperty({
    enum: ItemDonationCategory,
    isArray: true,
    example: ['food'],
  })
  @IsArray()
  @ArrayMinSize(1)
  @IsEnum(ItemDonationCategory, { each: true })
  acceptedCategories!: ItemDonationCategory[];

  @ApiProperty({ example: '12.345.678/0001-92' })
  @IsString()
  pixKey!: string;

  @ApiProperty({ enum: PixKeyType, example: 'cnpj' })
  @IsEnum(PixKeyType)
  pixKeyType!: PixKeyType;
}
