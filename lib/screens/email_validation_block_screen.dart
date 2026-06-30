import 'package:autogestao_frontend/widgets/buttons/redirect_link_button.dart';
import 'package:autogestao_frontend/widgets/inputs.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../errors.dart';
import "../dtos/user_dto.dart";
import "../notifiers/user_notifier.dart";
import '../services/auth.dart';
import '../services/user.dart';
import '../widgets/buttons/app_button.dart';

class EmailValidationBlockScreen extends StatefulWidget {
  final AuthService authService;
  final UserService userService;

  EmailValidationBlockScreen({
    super.key,
    AuthService? authService,
    UserService? userService,
  }) : authService = authService ?? AuthService(),
       userService = userService ?? UserService();

  @override
  State<EmailValidationBlockScreen> createState() =>
      _EmailValidationBlockScreenState();
}

class _EmailValidationBlockScreenState
    extends State<EmailValidationBlockScreen> {
  bool _isLoading = false;
  bool _isFetchingStatus = true;
  String? _email;
  String? _errorMessage;

  // Controllers
  final TextEditingController _validationCodeController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserStatus();
    _validationCodeController.addListener(_validateEmail);
  }

  @override
  void dispose() {
    _validationCodeController.removeListener(_validateEmail);
    _validationCodeController.dispose();
    super.dispose();
  }

  Future<void> _loadUserStatus() async {
    setState(() {
      _isFetchingStatus = true;
      _errorMessage = null;
    });

    try {
      UserDto? user = UserNotifier().value;
      if (user == null) {
        Navigator.of(context).pushReplacementNamed('/login');
        //user = await widget.userService.me();
        //UserNotifier().value = user;
      }

      if (user!.isEmailValid) {
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed('/');
        return;
      }

      setState(() {
        _email = user!.email;
        _errorMessage = null;
      });
    } on UnauthenticatedError {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/login');
    } on AppError catch (error) {
      setState(() {
        _errorMessage = error.message;
      });
    } catch (_) {
      setState(() {
        _errorMessage =
            'Não foi possível logar na sua conta de usuário. Tente novamente.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isFetchingStatus = false;
        });
      }
    }
  }

  Future<void> _resendValidationEmail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await widget.authService.requestEmailValidation();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('E-mail de validação reenviado com sucesso!'),
        ),
      );
    } on UnauthenticatedError {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/login');
    } on ServerError catch (error) {
      setState(() {
        _errorMessage = error.message;
      });
    } on AppError catch (error) {
      setState(() {
        _errorMessage = error.message;
      });
    } catch (_) {
      setState(() {
        _errorMessage =
            'Não foi possível reenviar o e-mail de verificação. Tente novamente.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _logout() async {
    try {
      await widget.authService.logout();
    } catch (_) {
      // Ignore logout errors and continue navigating to login.
    }

    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  Future<void> _changeEmail() async {
    if (!mounted) return;

    // Navigate to user profile screen to allow user change his email.
  }

  // Valida email conforme o código inserido pelo usuário. Se a validação for bem-sucedida, redireciona para a tela principal.
  Future<void> _validateEmail() async {
    final code = _validationCodeController.text.trim();
    if (code.isEmpty) {
      setState(() {
        _errorMessage = 'Por favor, insira o código de validação.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await widget.authService.validateEmail(code: code);
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/');
    } on UnauthenticatedError {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/login');
    } on InvalidValidationCodeError catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.message;
      });
    } on ServerError catch (error) {
      setState(() {
        _errorMessage = error.message;
      });
    } on AppError catch (error) {
      setState(() {
        _errorMessage = error.message;
      });
    } catch (_) {
      setState(() {
        _errorMessage = 'Não foi possível validar o e-mail. Tente novamente.';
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
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
          child: _isFetchingStatus
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 120.h),
                    child: CircularProgressIndicator(
                      color: colorScheme.primary,
                    ),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHead(context),
                    SizedBox(height: 8.h),
                    Text(
                      "Confirme seu Email",
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 24.h),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        children: [
                          const TextSpan(text: "Enviamos um e-mail para "),
                          TextSpan(
                            text: _email ?? 'carregando...',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const TextSpan(
                            text: " contendo um código de validação. ",
                          ),
                          TextSpan(
                            text: "Email errado?",
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF56CCF2),
                            ),
                            recognizer: (() {
                              final recognizer = TapGestureRecognizer();
                              recognizer.onTap = _changeEmail;
                              return recognizer;
                            })(),
                          ),
                        ],
                      ),
                    ),
                    if (_errorMessage != null) ...[
                      SizedBox(height: 16.h),
                      _buildError(colorScheme),
                    ],
                    SizedBox(height: 50.h),
                    _buildMain(context),
                    SizedBox(height: 24.h),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildHead(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 34.w, vertical: 8.h),
          child: AppButton(
            style: "primary",
            padding: EdgeInsets.all(8.dg),
            onPressed: _logout,
            child: FaIcon(
              FontAwesomeIcons.arrowRightFromBracket,
              color: colorScheme.onPrimary,
              size: 18.sp,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMain(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      spacing: 4.h,
      children: [
        AppTextField(
          controller: _validationCodeController,
          label: "Código de validação",
          placeholder: "código...",
          style: AppTextFieldStyle(width: 220.w),
        ),
        Text(
          "Insira o código de validação.",
          style: TextStyle(color: colorScheme.onSurface, fontSize: 14.sp),
        ),
        Text(
          "Não recebeu o código? ",
          style: TextStyle(
            color: const Color(0xFFBDBDBD),
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        RedirectLinkButton(text: "Reenviar", onPressed: _resendValidationEmail),
      ],
    );
  }

  Widget _buildError(ColorScheme scheme) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: scheme.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(
        _errorMessage ?? '',
        style: TextStyle(color: scheme.error, fontSize: 14.sp),
      ),
    );
  }
}
