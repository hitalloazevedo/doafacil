import { Controller, Post, Get, Body, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth } from '@nestjs/swagger';
import { AuthService } from './auth.service';
import { LoginDto } from './dto/login.dto';
import { RegisterDonorDto } from './dto/register-donor.dto';
import { RegisterOngDto } from './dto/register-ong.dto';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@ApiTags('Auth')
@Controller('auth')
export class AuthController {
  constructor(private authService: AuthService) {}

  @Post('login')
  @ApiOperation({ summary: 'Autentica um usuário por e-mail e senha' })
  @ApiResponse({ status: 200, description: 'Login realizado com sucesso' })
  @ApiResponse({ status: 401, description: 'Credenciais inválidas' })
  async login(@Body() dto: LoginDto) {
    return this.authService.login(dto);
  }

  @Post('register/donor')
  @ApiOperation({ summary: 'Cadastra um novo Doador e retorna sessão autenticada' })
  @ApiResponse({ status: 201, description: 'Doador cadastrado com sucesso' })
  @ApiResponse({ status: 400, description: 'Dados inválidos' })
  @ApiResponse({ status: 409, description: 'E-mail já cadastrado' })
  async registerDonor(@Body() dto: RegisterDonorDto) {
    return this.authService.registerDonor(dto);
  }

  @Post('register/ong')
  @ApiOperation({ summary: 'Cadastra uma nova ONG (status inicial "pending")' })
  @ApiResponse({ status: 201, description: 'ONG cadastrada com status pendente' })
  @ApiResponse({ status: 400, description: 'Dados inválidos' })
  @ApiResponse({ status: 409, description: 'E-mail ou CNPJ já cadastrado' })
  async registerOng(@Body() dto: RegisterOngDto) {
    return this.authService.registerOng(dto);
  }

  @Get('me')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Retorna os dados do usuário autenticado pelo token JWT' })
  @ApiResponse({ status: 200, description: 'Perfil da sessão atual' })
  @ApiResponse({ status: 401, description: 'Token ausente ou inválido' })
  async me(@CurrentUser() user: any) {
    return this.authService.getMe(user);
  }
}
