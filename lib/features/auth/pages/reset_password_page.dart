import 'package:fixit_app/data/repositories/auth_repository.dart';
import 'package:fixit_app/features/auth/reset_password_cubit.dart';
import 'package:fixit_app/l10n/l10n_ext.dart';
import 'package:fixit_app/shared/widgets/empty_state.dart';
import 'package:fixit_app/shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ResetPasswordPage extends StatelessWidget {
  const ResetPasswordPage({super.key, required this.authRepository, required this.email});

  final AuthRepository authRepository;
  final String email;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EmailResetCubit(authRepository),
      child: _ResetBody(email: email),
    );
  }
}

class _ResetBody extends StatefulWidget {
  const _ResetBody({required this.email});

  final String email;

  @override
  State<_ResetBody> createState() => _ResetBodyState();
}

class _ResetBodyState extends State<_ResetBody> {
  final _otp = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _otp.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (widget.email.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.resetPasswordTitle)),
        body: EmptyState(
          icon: Icons.link_off_rounded,
          title: 'Invalid Reset Link',
          subtitle: l10n.resetPasswordOpenFromEmail,
          onRetry: () => context.go('/forgot-password'),
          retryLabel: 'Go Back',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.newPasswordTitle)),
      body: SafeArea(
        child: BlocConsumer<EmailResetCubit, ResetPasswordState>(
          listener: (context, state) {
            if (state.phase == ResetPhase.done) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.passwordUpdated)),
              );
              context.go('/login');
            }
            if (state.phase == ResetPhase.error && state.message != null) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message!)));
            }
          },
          builder: (context, state) {
            final busy = state.phase == ResetPhase.resetting;
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(l10n.emailColon(widget.email)),
                const SizedBox(height: 16),
                TextField(
                  controller: _otp,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: InputDecoration(
                    labelText: l10n.sixDigitCode,
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _pass,
                  obscureText: true,
                  decoration: InputDecoration(labelText: l10n.newPassword),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _confirm,
                  obscureText: true,
                  decoration: InputDecoration(labelText: l10n.confirmPassword),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: busy
                      ? null
                      : () {
                          if (_pass.text != _confirm.text) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.passwordsNoMatch)),
                            );
                            return;
                          }
                          context.read<EmailResetCubit>().submit(
                                email: widget.email,
                                otp: _otp.text.trim(),
                                newPassword: _pass.text,
                              );
                        },
                  child: busy ? const LoadingShimmer.circular(size: 20) : Text(l10n.updatePassword),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

