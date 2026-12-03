import {
  Controller,
  Post,
  Get,
  Patch,
  Param,
  Body,
  UseGuards,
} from '@nestjs/common';
import {
  ApiTags,
  ApiOperation,
  ApiResponse,
  ApiBearerAuth,
} from '@nestjs/swagger';
import { DonationsService } from './donations.service';
import { CreateDonationDto } from './dto/create-donation.dto';
import { UpdateDonationDto } from './dto/update-donation.dto';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@ApiTags('Donations')
@ApiBearerAuth()
@Controller('donations')
@UseGuards(JwtAuthGuard, RolesGuard)
export class DonationsController {
  constructor(private donationsService: DonationsService) {}

  @Post()
  @Roles('donor')
  @ApiOperation({ summary: 'Cria uma nova doação de item (Doador -> ONG aprovada)' })
  @ApiResponse({ status: 201, description: 'Doação criada com status "pending"' })
  @ApiResponse({ status: 400, description: 'Dados inválidos ou categoria não aceita' })
  @ApiResponse({ status: 401, description: 'Token ausente ou inválido' })
  @ApiResponse({ status: 403, description: 'Acesso restrito a doadores' })
  @ApiResponse({ status: 404, description: 'ONG não encontrada' })
  async create(@CurrentUser() user: any, @Body() dto: CreateDonationDto) {
    return this.donationsService.create(user, dto);
  }

  @Get('me')
  @Roles('donor')
  @ApiOperation({ summary: 'Lista o histórico de doações de itens do doador autenticado' })
  @ApiResponse({ status: 200, description: 'Lista de doações do doador' })
  @ApiResponse({ status: 401, description: 'Token ausente ou inválido' })
  @ApiResponse({ status: 403, description: 'Acesso restrito a doadores' })
  async getHistory(@CurrentUser() user: any) {
    return this.donationsService.getDonorHistory(user);
  }

  @Patch(':id')
  @Roles('donor')
  @ApiOperation({ summary: 'Edita uma doação de item ainda pendente (Doador dono)' })
  @ApiResponse({ status: 200, description: 'Doação atualizada' })
  @ApiResponse({ status: 400, description: 'Doação não está mais pendente ou categoria não aceita' })
  @ApiResponse({ status: 401, description: 'Token ausente ou inválido' })
  @ApiResponse({ status: 403, description: 'Sem permissão' })
  @ApiResponse({ status: 404, description: 'Doação não encontrada' })
  async update(
    @CurrentUser() user: any,
    @Param('id') id: string,
    @Body() dto: UpdateDonationDto,
  ) {
    return this.donationsService.update(user, id, dto);
  }

  @Post(':id/confirm')
  @Roles('donor')
  @ApiOperation({ summary: 'Confirma a entrega informando o código de 4 caracteres' })
  @ApiResponse({ status: 200, description: 'Resultado da tentativa de confirmação' })
  @ApiResponse({ status: 401, description: 'Token ausente ou inválido' })
  @ApiResponse({ status: 403, description: 'Sem permissão' })
  @ApiResponse({ status: 404, description: 'Doação não encontrada' })
  async confirm(
    @CurrentUser() user: any,
    @Param('id') id: string,
    @Body() body: { code: string },
  ) {
    return this.donationsService.confirmDelivery(user, id, body.code);
  }

  @Post(':id/cancel')
  @Roles('donor', 'ong')
  @ApiOperation({ summary: 'Cancela uma doação pendente' })
  @ApiResponse({ status: 200, description: 'Doação cancelada' })
  @ApiResponse({ status: 400, description: 'Apenas doações pendentes podem ser canceladas' })
  @ApiResponse({ status: 401, description: 'Token ausente ou inválido' })
  @ApiResponse({ status: 403, description: 'Sem permissão' })
  @ApiResponse({ status: 404, description: 'Doação não encontrada' })
  async cancel(
    @CurrentUser() user: any,
    @Param('id') id: string,
    @Body() body: { cancelReason?: string },
  ) {
    return this.donationsService.cancel(user, id, body?.cancelReason);
  }
}
