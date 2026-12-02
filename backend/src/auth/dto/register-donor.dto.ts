import { IsEmail, IsString, MinLength, ValidateNested } from 'class-validator';
import { Type } from 'class-transformer';
import { ApiProperty } from '@nestjs/swagger';

export class AddressDto {
  @ApiProperty({ example: 'Av. Brasil, 450' })
  @IsString()
  street!: string;

  @ApiProperty({ example: 'Campinas' })
  @IsString()
  city!: string;

  @ApiProperty({ example: 'SP' })
  @IsString()
  state!: string;

  @ApiProperty({ example: '13010-000' })
  @IsString()
  zipCode!: string;
}

export class RegisterDonorDto {
  @ApiProperty({ example: 'maria@email.com' })
  @IsEmail()
  email!: string;

  @ApiProperty({ example: 'senha123', minLength: 6 })
  @IsString()
  @MinLength(6)
  password!: string;

  @ApiProperty({ example: 'Maria' })
  @IsString()
  firstName!: string;

  @ApiProperty({ example: 'Silva' })
  @IsString()
  lastName!: string;

  @ApiProperty({ example: '+5519999991111' })
  @IsString()
  whatsappNumber!: string;

  @ApiProperty({ type: AddressDto })
  @ValidateNested()
  @Type(() => AddressDto)
  address!: AddressDto;
}
