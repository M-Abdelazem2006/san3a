import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/feedback_helper.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/auth_footer_link.dart';
import '../../core/widgets/responsive_body.dart';
import '../../data/models/app_user.dart';
import '../../data/repositories/auth_repository.dart';
import '../../state/account_controller.dart';
import 'widgets/auth_header.dart';

/// Route: AppRoutes.login ('/login').
/// Demo accounts: customer@san3a.app / Customer123, provider@san3a.app / Provider123
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.repository});

  final AuthRepository? repository;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _identifier = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _isLoading = false;

  AuthRepository get _repo => widget.repository ?? MockAuthRepository.instance;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  void _fillDemo(String id, String pass) {
    setState(() {
      _identifier.text = id;
      _password.text = pass;
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);
    try {
      final AppUser user = await _repo.login(
        identifier: _identifier.text,
        password: _password.text,
      );
      if (!mounted) return;
      AccountController.instance.syncFromUser(user);
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.home,
        (Route<dynamic> route) => false,
        arguments: user,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ResponsiveBody(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: AppSpacing.lg),
              const AuthHeader(
                title: AppStrings.loginTitle,
                subtitle: AppStrings.loginSubtitle,
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  ActionChip(
                    avatar: const Icon(
                      Icons.person_outline,
                      size: AppSizes.iconSm,
                    ),
                    label: const Text('Customer Demo'),
                    onPressed: () =>
                        _fillDemo('customer@san3a.app', 'Customer123'),
                  ),
                  ActionChip(
                    avatar: const Icon(
                      Icons.handyman_outlined,
                      size: AppSizes.iconSm,
                    ),
                    label: const Text('Provider Demo'),
                    onPressed: () =>
                        _fillDemo('provider@san3a.app', 'Provider123'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: AppStrings.emailOrPhone,
                hint: AppStrings.emailOrPhoneHint,
                controller: _identifier,
                prefixIcon: Icons.person_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.emailOrPhone,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: AppStrings.password,
                hint: AppStrings.passwordHint,
                controller: _password,
                prefixIcon: Icons.lock_outline_rounded,
                isPassword: true,
                textInputAction: TextInputAction.done,
                validator: Validators.requiredField,
                onFieldSubmitted: (_) => _submit(),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () =>
                      showMessage(context, AppStrings.forgotPasswordSoon),
                  child: const Text(AppStrings.forgotPassword),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: AppStrings.login,
                isLoading: _isLoading,
                onPressed: _submit,
              ),
              const SizedBox(height: AppSpacing.lg),
              AuthFooterLink(
                question: AppStrings.noAccount,
                actionLabel: AppStrings.signUp,
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.register),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
