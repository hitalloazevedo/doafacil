import 'package:flutter/material.dart';

import 'core/theme/app_button_styles.dart';
import 'core/theme/app_colors.dart';
import 'login/widgets/email_field.dart';
import 'login/widgets/google_sign_in_button.dart';
import 'login/widgets/login_header.dart';
import 'login/widgets/login_image_placeholder.dart';
import 'login/widgets/or_divider.dart';
import 'login/widgets/password_field.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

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

  void _handleGoogleSignIn() {
    // TODO: integrar com google_sign_in
  }

  void _handleEmailSubmit() {
    if (_formKey.currentState!.validate()) {
      // TODO: integrar com autenticação por e-mail/senha
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const LoginImagePlaceholder(),
                  const SizedBox(height: 24),
                  const LoginHeader(
                    title: 'Bem-vindo ao DoaFácil',
                    subtitle: 'Entre para continuar ajudando sua comunidade.',
                  ),
                  const SizedBox(height: 32),
                  GoogleSignInButton(onPressed: _handleGoogleSignIn),
                  const SizedBox(height: 24),
                  const OrDivider(label: 'ou entre com seu e-mail'),
                  const SizedBox(height: 24),
                  EmailField(controller: _emailController),
                  const SizedBox(height: 16),
                  PasswordField(controller: _passwordController),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _handleEmailSubmit,
                    style: AppButtonStyles.primary,
                    child: const Text(
                      'Entrar / Cadastrar',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
