import {
  Controller,
  Get,
  Patch,
  Param,
  Query,
  Body,
  UseGuards,
} from '@nestjs/common';
import {
  ApiTags,
  ApiOperation,
  ApiResponse,
  ApiBearerAuth,
  ApiQuery,
} from '@nestjs/swagger';
import { OngsService } from './ongs.service';
import { UpdateOngDto } from './dto/update-ong.dto';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@ApiTags('ONGs')
@Controller('ongs')
export class OngsController {
  constructor(private ongsService: OngsService) {}

  @Get()
  @ApiOperation({ summary: 'Lista ONGs aprovadas (com filtros opcionais)' })
  @ApiQuery({ name: 'search', required: false, type: String })
  @ApiQuery({ name: 'cause', required: false, type: String })
  @ApiQuery({ name: 'featured', required: false, type: Boolean })
  @ApiResponse({ status: 200, description: 'Lista de ONGs aprovadas' })
  async list(
    @Query('search') search?: string,
    @Query('cause') cause?: string,
    @Query('featured') featured?: string,
  ) {
    const featuredBool =
      featured === 'true' ? true : featured === 'false' ? false : undefined;
    return this.ongsService.listApproved(search, cause, featuredBool);
  }

  @Get('me')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ong')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Retorna o perfil completo da ONG autenticada' })
  @ApiResponse({ status: 200, description: 'Perfil da própria ONG' })
  @ApiResponse({ status: 401, description: 'Token ausente ou inválido' })
  @ApiResponse({ status: 403, description: 'Acesso restrito a ONGs' })
  async getOwnProfile(@CurrentUser() user: any) {
    return this.ongsService.getOwnProfile(user);
  }

  @Patch('me')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ong')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Atualiza o perfil da ONG autenticada (exceto nome e CNPJ)' })
  @ApiResponse({ status: 200, description: 'Perfil da ONG atualizado' })
  @ApiResponse({ status: 400, description: 'Dados inválidos' })
  @ApiResponse({ status: 401, description: 'Token ausente ou inválido' })
  @ApiResponse({ status: 403, description: 'Acesso restrito a ONGs' })
  async updateOwnProfile(@CurrentUser() user: any, @Body() dto: UpdateOngDto) {
    return this.ongsService.updateOwnProfile(user, dto);
  }

  @Get('me/donations')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ong')
  @ApiBearerAuth()
  @ApiOperation({
    summary: 'Lista doações de itens destinadas à ONG autenticada + estatísticas',
  })
  @ApiQuery({ name: 'status', required: false, type: String })
  @ApiResponse({ status: 200, description: 'Painel de doações recebidas da ONG' })
  @ApiResponse({ status: 401, description: 'Token ausente ou inválido' })
  @ApiResponse({ status: 403, description: 'Acesso restrito a ONGs' })
  async getOngDonations(
    @CurrentUser() user: any,
    @Query('status') status?: string,
  ) {
    return this.ongsService.getOngDonationsDashboard(user, status);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Retorna os detalhes públicos de uma ONG' })
  @ApiResponse({ status: 200, description: 'Detalhes da ONG' })
  @ApiResponse({ status: 404, description: 'ONG não encontrada' })
  async findById(@Param('id') id: string) {
    return this.ongsService.findById(id);
  }
}
