import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_haptics.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/motion.dart';
import '../domain/auth_repository.dart';
import 'session_cubit.dart';
import 'sign_in_cubit.dart';

/// Sign-in. Client checks are limited to "required"; whether the credentials
/// are right is the server's answer, shown verbatim.
class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          SignInCubit(getIt<AuthRepository>(), getIt<SessionCubit>()),
      child: const _SignInForm(),
    );
  }
}

class _SignInForm extends StatefulWidget {
  const _SignInForm();

  @override
  State<_SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<_SignInForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;
  String? _emailRequired;
  String? _passwordRequired;

  /// Bumped on every refused attempt; the form shakes when it changes.
  int _refusals = 0;

  void _refused() {
    AppHaptics.error();
    setState(() => _refusals++);
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _email.text.trim();
    final password = _password.text;
    setState(() {
      _emailRequired = email.isEmpty ? 'auth.email_required'.tr() : null;
      _passwordRequired = password.isEmpty
          ? 'auth.password_required'.tr()
          : null;
    });
    if (email.isEmpty || password.isEmpty) {
      _refused();
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<SignInCubit>().submit(
      email: email,
      password: password,
      deviceName: 'FindoGroup mobile',
    );
  }

  Future<void> _forgot() async {
    await showAppSheet<void>(
      context,
      builder: (_) => _ForgotPasswordSheet(initialEmail: _email.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;

    return AppScaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.all(AppSpacing.page),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: BlocConsumer<SignInCubit, SignInState>(
                listenWhen: (a, b) =>
                    b.failure != null && a.failure != b.failure,
                listener: (context, state) => _refused(),
                builder: (context, state) {
                  final cubit = context.read<SignInCubit>();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            gradient: c.primaryButtonGradient,
                            shape: BoxShape.circle,
                            border: Border.all(color: c.primaryButtonBorder),
                          ),
                          child: Icon(
                            Icons.hub_rounded,
                            size: 34,
                            color: c.onPrimaryButton,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'auth.title'.tr(),
                        style: text.headline,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        'auth.subtitle'.tr(),
                        style: text.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Shake(
                        trigger: _refusals,
                        child: GlassCard(
                          padding: const EdgeInsetsDirectional.all(
                            AppSpacing.dialog - 3,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (state.bannerMessage != null) ...[
                                _Banner(message: state.bannerMessage!),
                                const SizedBox(height: AppSpacing.md),
                              ],
                              AppTextField(
                                label: 'auth.email'.tr(),
                                controller: _email,
                                hint: 'name@company.com',
                                required: true,
                                ltr: true,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                                errorText: _emailRequired ?? state.emailError,
                                onChanged: (_) {
                                  cubit.clearError();
                                  if (_emailRequired != null) {
                                    setState(() => _emailRequired = null);
                                  }
                                },
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AppTextField(
                                label: 'auth.password'.tr(),
                                controller: _password,
                                required: true,
                                ltr: true,
                                obscureText: _hidePassword,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.password],
                                errorText: _passwordRequired,
                                onChanged: (_) {
                                  cubit.clearError();
                                  if (_passwordRequired != null) {
                                    setState(() => _passwordRequired = null);
                                  }
                                },
                                onSubmitted: (_) => _submit(),
                                suffixIcon: IconButton(
                                  tooltip: _hidePassword
                                      ? 'auth.show_password'.tr()
                                      : 'auth.hide_password'.tr(),
                                  icon: Icon(
                                    _hidePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                  onPressed: () => setState(
                                    () => _hidePassword = !_hidePassword,
                                  ),
                                ),
                              ),
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: TextButton(
                                  onPressed: _forgot,
                                  child: Text('auth.forgot'.tr()),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              AppButton(
                                label: 'auth.sign_in'.tr(),
                                loading: state.submitting,
                                onPressed: _submit,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'auth.demo_hint'.tr(),
                        style: text.caption,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: c.dangerSoft,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        border: Border.all(color: c.dangerButtonBorder),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, size: 18, color: c.danger),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              message,
              style: context.text.bodySmall.copyWith(color: c.danger),
            ),
          ),
        ],
      ),
    );
  }
}

class _ForgotPasswordSheet extends StatefulWidget {
  const _ForgotPasswordSheet({required this.initialEmail});

  final String initialEmail;

  @override
  State<_ForgotPasswordSheet> createState() => _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends State<_ForgotPasswordSheet> {
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _sending = false;
  String? _requiredError;
  String? _confirmation;
  int _refusals = 0;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _email.text.trim();
    if (email.isEmpty) {
      AppHaptics.error();
      setState(() {
        _requiredError = 'auth.email_required'.tr();
        _refusals++;
      });
      return;
    }
    setState(() {
      _sending = true;
      _requiredError = null;
    });
    final message = await getIt<AuthRepository>().forgotPassword(email);
    if (!mounted) return;
    setState(() {
      _sending = false;
      _confirmation = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.dialog,
        AppSpacing.dialog,
        AppSpacing.dialog,
        AppSpacing.dialog + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('auth.forgot_title'.tr(), style: context.text.sectionTitle),
          const SizedBox(height: AppSpacing.xxs),
          Text('auth.forgot_message'.tr(), style: context.text.bodySmall),
          const SizedBox(height: AppSpacing.md),
          if (_confirmation != null) ...[
            Text(_confirmation!, style: context.text.body),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'common.close'.tr(),
              kind: AppButtonKind.secondary,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ] else ...[
            Shake(
              trigger: _refusals,
              child: AppTextField(
                label: 'auth.email'.tr(),
                controller: _email,
                ltr: true,
                keyboardType: TextInputType.emailAddress,
                errorText: _requiredError,
                onSubmitted: (_) => _send(),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'auth.forgot_send'.tr(),
              loading: _sending,
              onPressed: _send,
            ),
          ],
        ],
      ),
    );
  }
}
