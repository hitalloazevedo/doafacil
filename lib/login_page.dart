import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/auth_bloc.dart';
import 'core/theme/app_button_styles.dart';
import 'core/theme/app_colors.dart';
import 'core/widgets/app_back_bar.dart';
import 'login/register_page.dart';
import 'login/widgets/email_field.dart';
import 'login/widgets/login_header.dart';
import 'login/widgets/login_image_placeholder.dart';
import 'login/widgets/password_field.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.infoMessage});

  final String? infoMessage;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleEmailSubmit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      AuthLoginSubmitted(
        email: _emailController.text,
        password: _passwordController.text,
      ),
    );
  }

  Future<void> _openRegister() async {
    final registered = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const RegisterPage()));
    if (registered == true && mounted) {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(true);
      } else {
        Navigator.of(context).pushReplacementNamed('/home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
        if (state.status == AuthStatus.authenticated) {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop(true);
          } else {
            Navigator.of(context).pushReplacementNamed('/home');
          }
        } else if (state.status == AuthStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        final isLoading = state.status == AuthStatus.loading;

        return Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          appBar: canPop ? const AppBackBar() : null,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const LoginImagePlaceholder(),
                        const SizedBox(height: 24),
                        LoginHeader(
                          title: 'Bem-vindo ao DoaFácil',
                          subtitle: widget.infoMessage ?? 'Entre na sua conta para doar itens, acompanhar entregas ou gerenciar sua ONG.',
                        ),
                        const SizedBox(height: 24),
                        EmailField(controller: _emailController),
                        const SizedBox(height: 16),
                        PasswordField(controller: _passwordController),
                        const SizedBox(height: 28),
                        ElevatedButton(
                          onPressed: isLoading ? null : _handleEmailSubmit,
                          style: AppButtonStyles.primary,
                          child: Text(
                            isLoading ? 'Entrando...' : 'Entrar',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: isLoading ? null : _openRegister,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            foregroundColor: AppColors.brand,
                            side: const BorderSide(color: AppColors.brand),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Criar nova conta (Doador ou ONG)',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (!canPop) ...[
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () =>
                                Navigator.of(context)
                                    .pushReplacementNamed('/home'),
                            child: const Text(
                              'Explorar ONGs como visitante',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
