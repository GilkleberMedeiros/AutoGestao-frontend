import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_validator/form_validator.dart';
import 'package:go_router/go_router.dart';
import "package:all_validations_br/all_validations_br.dart";

import '../../color_scheme.dart';
import '../../widgets/inputs.dart';
import "../../widgets/buttons/app_button.dart";
import "../../widgets/buttons/redirect_link_button.dart";
import "../../errors.dart";
import '../../services/auth.dart';

class RegisterScreen extends StatefulWidget {
  final AuthService _authService;

  RegisterScreen({super.key, AuthService? authService})
    : _authService = authService ?? AuthService();

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    setState(() {
      _errorMessage = null;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await widget._authService.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        phoneNumber: _phoneController.text.trim().isNotEmpty
            ? _phoneController.text.trim()
            : null,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Conta criada com sucesso!')),
      );
      if (!mounted) return;
      context.go('/login');
    } on AppError catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } on Exception catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            "Registro falhou por erro desconhecido. Tente novamente.";
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 64.h),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(width: double.infinity),
                Text(
                  'Cadastre-se',
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                Text(
                  'Crie sua conta para começar',
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.7),
                    fontSize: 16.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 32.h),

                if (_errorMessage != null)
                  Container(
                    padding: EdgeInsets.all(12.w),
                    margin: EdgeInsets.only(bottom: 20.h),
                    decoration: BoxDecoration(
                      color: colorScheme.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: colorScheme.error),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(
                        color: colorScheme.error,
                        fontSize: 14.sp,
                      ),
                    ),
                  ),

                AppTextFormField(
                  controller: _nameController,
                  label: 'Nome Completo',
                  placeholder: 'Seu nome',
                  validator: ValidationBuilder()
                      .minLength(3, 'Nome deve ter no mínimo 3 caracteres')
                      .build(),
                ),
                SizedBox(height: 10.h),

                AppTextFormField(
                  controller: _emailController,
                  label: 'Email',
                  placeholder: 'seu@email.com',
                  validator: ValidationBuilder()
                      .email('Email inválido')
                      .build(),
                ),
                SizedBox(height: 10.h),

                AppTextFormField(
                  controller: _phoneController,
                  label: 'Telefone (Opcional)',
                  placeholder: '(11) 99999-9999',
                  validator: ValidationBuilder(optional: true)
                      .add(
                        (v) => AllValidations.isBrazilianCellPhone(v ?? '')
                            ? null
                            : 'Telefone inválido',
                      )
                      .build(),
                ),
                SizedBox(height: 10.h),

                AppTextFormField(
                  controller: _passwordController,
                  label: 'Senha',
                  placeholder: 'Mínimo 8 caracteres',
                  isPassword: true,
                  validator: ValidationBuilder()
                      .minLength(8, 'Senha deve ter no mínimo 8 caracteres')
                      .build(),
                ),
                SizedBox(height: 10.h),

                AppTextFormField(
                  controller: _confirmPasswordController,
                  label: 'Confirmar Senha',
                  placeholder: 'Repita sua senha',
                  isPassword: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Confirmação de senha é obrigatória';
                    }
                    if (value != _passwordController.text) {
                      return 'As senhas não coincidem';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 8.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 4.w,
                  children: [
                    Text(
                      "Já possui uma conta?",
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 14.sp,
                      ),
                    ),
                    RedirectLinkButton(
                      text: "Entre",
                      onPressed: () {
                        context.go('/login');
                      },
                    ),
                  ],
                ),
                SizedBox(height: 32.h),

                AppButton(
                  onPressed: _isLoading ? null : _register,
                  child: Center(
                    widthFactor: 1.0,
                    child: _isLoading
                        ? SizedBox(
                            width: 16.w,
                            height: 16.h,
                            child: CircularProgressIndicator(
                              color: colorScheme.onPrimary,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Criar Conta',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
