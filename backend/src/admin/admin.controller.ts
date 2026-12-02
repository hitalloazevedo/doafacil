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
import { AdminService } from './admin.service';
import { UpdateOngStatusDto } from './dto/update-ong-status.dto';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';

@ApiTags('Admin')
@ApiBearerAuth()
@Controller('admin')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles('admin')
export class AdminController {
  constructor(private adminService: AdminService) {}

  @Get('ongs')
  @ApiOperation({ summary: 'Lista cadastros de ONGs para revisão do administrador' })
  @ApiQuery({ name: 'status', required: false, type: String })
  @ApiResponse({ status: 200, description: 'Lista de ONGs filtrada por status' })
  @ApiResponse({ status: 401, description: 'Token ausente ou inválido' })
  @ApiResponse({ status: 403, description: 'Acesso restrito a administradores' })
  async listOngs(@Query('status') status?: string) {
    return this.adminService.listOngs(status);
  }

  @Patch('ongs/:id/status')
  @ApiOperation({ summary: 'Aprova ou rejeita o cadastro de uma ONG' })
  @ApiResponse({ status: 200, description: 'Status da ONG atualizado' })
  @ApiResponse({ status: 401, description: 'Token ausente ou inválido' })
  @ApiResponse({ status: 403, description: 'Acesso restrito a administradores' })
  @ApiResponse({ status: 404, description: 'ONG não encontrada' })
  async updateOngStatus(
    @Param('id') id: string,
    @Body() dto: UpdateOngStatusDto,
  ) {
    return this.adminService.updateOngStatus(id, dto);
  }
}
