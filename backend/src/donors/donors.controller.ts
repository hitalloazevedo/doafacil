import { Controller, Get, Patch, Body, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth } from '@nestjs/swagger';
import { DonorsService } from './donors.service';
import { UpdateDonorDto } from './dto/update-donor.dto';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@ApiTags('Donors')
@ApiBearerAuth()
@Controller('donors')
@UseGuards(JwtAuthGuard, RolesGuard)
export class DonorsController {
  constructor(private donorsService: DonorsService) {}

  @Get('me')
  @Roles('donor')
  @ApiOperation({ summary: 'Obtém o perfil do doador autenticado' })
  @ApiResponse({ status: 200, description: 'Perfil do doador' })
  @ApiResponse({ status: 401, description: 'Token ausente ou inválido' })
  @ApiResponse({ status: 403, description: 'Acesso restrito a doadores' })
  async getProfile(@CurrentUser() user: any) {
    return this.donorsService.getProfile(user);
  }

  @Patch('me')
  @Roles('donor')
  @ApiOperation({ summary: 'Atualiza os dados cadastrais do doador autenticado' })
  @ApiResponse({ status: 200, description: 'Perfil atualizado' })
  @ApiResponse({ status: 400, description: 'Dados inválidos' })
  @ApiResponse({ status: 401, description: 'Token ausente ou inválido' })
  @ApiResponse({ status: 403, description: 'Acesso restrito a doadores' })
  async updateProfile(@CurrentUser() user: any, @Body() dto: UpdateDonorDto) {
    return this.donorsService.updateProfile(user, dto);
  }
}
