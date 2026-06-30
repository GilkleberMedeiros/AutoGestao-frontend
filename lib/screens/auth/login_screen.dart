import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_validator/form_validator.dart';

import '../../color_scheme.dart';
import "../../errors.dart";
import "../../notifiers/user_notifier.dart";
import '../../widgets/inputs.dart';
import '../../widgets/buttons/app_button.dart';
import "../../widgets/buttons/redirect_link_button.dart";
import '../../services/auth.dart';
import "../../services/user.dart";

class LoginScreen extends StatefulWidget {
  final AuthService _authService;

  LoginScreen({super.key, AuthService? authService})
    : _authService = authService ?? AuthService();

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      _errorMessage = null;
    });

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await widget._authService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login realizado com sucesso!')),
      );
      final userData = await UserService().me();
      UserNotifier().value = userData;

      if (!userData.isEmailValid) {
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed('/verify-email');
        return;
      }

      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/');
    } on AppError catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Ocorreu um erro inesperado durante o login. Tente novamente.';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(width: double.infinity),
                Text(
                  'Entre',
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                Text(
                  'Acesse sua conta AutoGestão',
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
                  controller: _emailController,
                  label: 'Email',
                  placeholder: 'seu@email.com',
                  validator: ValidationBuilder()
                      .email('Email inválido')
                      .build(),
                ),
                SizedBox(height: 10.h),

                AppTextFormField(
                  controller: _passwordController,
                  label: 'Senha',
                  placeholder: 'Sua senha',
                  isPassword: true,
                  validator: ValidationBuilder()
                      .minLength(8, 'Senha deve ter no mínimo 8 caracteres')
                      .build(),
                ),
                SizedBox(height: 8.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 4.w,
                  children: [
                    Text(
                      "Ainda não possui uma conta?",
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 14.sp,
                      ),
                    ),
                    RedirectLinkButton(
                      text: "Cadastre-se",
                      onPressed: () {
                        Navigator.of(context).pushNamed("/register");
                      },
                    ),
                  ],
                ),
                SizedBox(height: 32.h),

                AppButton(
                  onPressed: _isLoading ? null : _login,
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
                            'Entrar',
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
