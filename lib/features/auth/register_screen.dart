import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/feedback_helper.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_cards.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/auth_footer_link.dart';
import '../../core/widgets/responsive_body.dart';
import '../../data/models/app_user.dart';
import '../../data/repositories/auth_repository.dart';
import '../../state/account_controller.dart';
import 'widgets/auth_header.dart';
import 'widgets/role_selector.dart';

/// Route: AppRoutes.register ('/register').
/// Includes National ID + Live Camera Verification flow for Service Providers.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.repository});

  final AuthRepository? repository;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _nationalId = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  UserRole _role = UserRole.customer;
  bool _idFrontCaptured = false;
  bool _idBackCaptured = false;
  bool _selfieCaptured = false;
  bool _acceptedTerms = false;
  bool _showTermsError = false;
  bool _showVerificationError = false;
  bool _isLoading = false;

  AuthRepository get _repo => widget.repository ?? MockAuthRepository.instance;

  bool get _allDocsCaptured =>
      _idFrontCaptured && _idBackCaptured && _selfieCaptured;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _nationalId.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _captureDocument({
    required String title,
    required String hint,
    required VoidCallback onCaptured,
  }) async {
    final bool? captured = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text('Live Camera — $title'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.camera_alt_rounded,
              size: AppSizes.avatarMd,
              color: Theme.of(ctx).colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '$hint\n\n(Simulated live camera capture — gallery uploads are disabled for security.)',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.camera),
            label: const Text('Capture'),
          ),
        ],
      ),
    );
    if (captured == true && mounted) {
      setState(() {
        onCaptured();
        if (_allDocsCaptured) _showVerificationError = false;
      });
      showMessage(context, '$title captured successfully');
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final bool formOk = _formKey.currentState?.validate() ?? false;
    final bool needsDocs = _role == UserRole.provider && !_allDocsCaptured;
    setState(() {
      _showTermsError = !_acceptedTerms;
      _showVerificationError = needsDocs;
    });
    if (!formOk || !_acceptedTerms || needsDocs) return;

    setState(() => _isLoading = true);
    try {
      final AppUser user = await _repo.register(
        RegisterRequest(
          fullName: _name.text,
          email: _email.text,
          phone: _phone.text,
          password: _password.text,
          role: _role,
          nationalId:
              _role == UserRole.provider ? _nationalId.text.trim() : null,
          hasLiveVerification: _role == UserRole.provider && _allDocsCaptured,
        ),
      );
      if (!mounted) return;
      AccountController.instance.syncFromUser(user);
      showMessage(context, AppStrings.registerSuccess);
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

  void _goToLogin() {
    final NavigatorState nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      nav.pushReplacementNamed(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: _goToLogin)),
      body: ResponsiveBody(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const AuthHeader(
                title: AppStrings.registerTitle,
                subtitle: AppStrings.registerSubtitle,
                showLogo: false,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(AppStrings.iAmA, style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              RoleSelector(
                selected: _role,
                onChanged: (UserRole role) => setState(() {
                  _role = role;
                  if (_role == UserRole.customer) {
                    _showVerificationError = false;
                  }
                }),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: AppStrings.fullName,
                hint: AppStrings.fullNameHint,
                controller: _name,
                prefixIcon: Icons.person_outline_rounded,
                keyboardType: TextInputType.name,
                validator: Validators.fullName,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: AppStrings.email,
                hint: AppStrings.emailHint,
                controller: _email,
                prefixIcon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: AppStrings.phone,
                hint: AppStrings.phoneHint,
                controller: _phone,
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
              ),
              AnimatedCrossFade(
                duration: AppDurations.normal,
                crossFadeState: _role == UserRole.provider
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                firstChild: const SizedBox.shrink(),
                secondChild: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: AppCard(
                    borderColor: _showVerificationError
                        ? theme.colorScheme.error
                        : theme.colorScheme.primary.withValues(alpha: 0.4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Icon(
                              Icons.verified_user_outlined,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                'Strict Identity Verification',
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Required for craftsmen: National ID + live camera selfie.',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          label: AppStrings.nationalId,
                          hint: AppStrings.nationalIdHint,
                          controller: _nationalId,
                          prefixIcon: Icons.badge_outlined,
                          keyboardType: TextInputType.number,
                          maxLength: 14,
                          validator: _role == UserRole.provider
                              ? Validators.nationalId
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _CaptureTile(
                          title: 'National ID (Front)',
                          done: _idFrontCaptured,
                          icon: Icons.credit_card,
                          onTap: () => _captureDocument(
                            title: 'National ID Front',
                            hint: 'Align the front of your National ID card.',
                            onCaptured: () => _idFrontCaptured = true,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _CaptureTile(
                          title: 'National ID (Back)',
                          done: _idBackCaptured,
                          icon: Icons.credit_card_outlined,
                          onTap: () => _captureDocument(
                            title: 'National ID Back',
                            hint: 'Align the back of your National ID card.',
                            onCaptured: () => _idBackCaptured = true,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _CaptureTile(
                          title: 'Live Selfie Check',
                          done: _selfieCaptured,
                          icon: Icons.face_retouching_natural,
                          onTap: () => _captureDocument(
                            title: 'Live Selfie',
                            hint:
                                'Center your face in good lighting to match your ID.',
                            onCaptured: () => _selfieCaptured = true,
                          ),
                        ),
                        if (_showVerificationError) ...<Widget>[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            AppStrings.verificationRequired,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: AppStrings.password,
                hint: AppStrings.passwordHint,
                controller: _password,
                prefixIcon: Icons.lock_outline_rounded,
                isPassword: true,
                validator: Validators.password,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: AppStrings.confirmPassword,
                hint: AppStrings.confirmPasswordHint,
                controller: _confirm,
                prefixIcon: Icons.lock_outline_rounded,
                isPassword: true,
                textInputAction: TextInputAction.done,
                validator: (String? v) =>
                    Validators.confirmPassword(v, _password.text),
              ),
              const SizedBox(height: AppSpacing.sm),
              CheckboxListTile(
                value: _acceptedTerms,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  AppStrings.agreeTerms,
                  style: theme.textTheme.bodyMedium,
                ),
                subtitle: _showTermsError
                    ? Text(
                        AppStrings.termsRequired,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      )
                    : null,
                onChanged: (bool? value) => setState(() {
                  _acceptedTerms = value ?? false;
                  if (_acceptedTerms) _showTermsError = false;
                }),
              ),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: AppStrings.createAccount,
                isLoading: _isLoading,
                onPressed: _submit,
              ),
              const SizedBox(height: AppSpacing.md),
              AuthFooterLink(
                question: AppStrings.haveAccount,
                actionLabel: AppStrings.login,
                onTap: _goToLogin,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CaptureTile extends StatelessWidget {
  const _CaptureTile({
    required this.title,
    required this.done,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final bool done;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return ListTile(
      dense: true,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.mdAll,
        side: BorderSide(color: done ? AppColors.success : colors.outline),
      ),
      leading: Icon(icon, color: done ? AppColors.success : colors.primary),
      title: Text(title),
      trailing: Icon(
        done ? Icons.check_circle : Icons.camera_alt_outlined,
        color: done ? AppColors.success : colors.onSurfaceVariant,
      ),
      onTap: onTap,
    );
  }
}
