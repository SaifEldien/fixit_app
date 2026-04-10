import 'package:fixit_app/data/repositories/auth_repository.dart';
import 'package:fixit_app/features/auth/reset_password_cubit.dart';
import 'package:fixit_app/l10n/l10n_ext.dart';
import 'package:fixit_app/shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key, required this.repository});

  final AuthRepository repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ForgotPasswordCubit(repository),
      child: const _ForgotBody(),
    );
  }
}

class _ForgotBody extends StatefulWidget {
  const _ForgotBody();

  @override
  State<_ForgotBody> createState() => _ForgotBodyState();
}

class _ForgotBodyState extends State<_ForgotBody> {
  final _email = TextEditingController();
  final _phone = TextEditingController();
  var _useEmail = true;

  @override
  void dispose() {
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.forgotPasswordTitle)),
      body: SafeArea(
        child: BlocConsumer<ForgotPasswordCubit, ResetPasswordState>(
          listener: (context, state) {
            if (state.phase == ResetPhase.sent) {
              if (_useEmail) {
                context.go('/reset-password?email=${Uri.encodeComponent(_email.text.trim())}');
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(context.l10n.forgotPhoneDevNote)),
                );
              }
            }
            if (state.phase == ResetPhase.error && state.message != null) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message!)));
            }
          },
          builder: (context, state) {
            final busy = state.phase == ResetPhase.sending;
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  l10n.resetViaEmailOrPhone,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(value: true, label: Text(l10n.emailLabel)),
                    ButtonSegment(value: false, label: Text(l10n.phoneLabel)),
                  ],
                  selected: {_useEmail},
                  onSelectionChanged: (s) => setState(() => _useEmail = s.first),
                ),
                const SizedBox(height: 16),
                if (_useEmail)
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: l10n.email,
                      prefixIcon: const Icon(Icons.mail_outline),
                    ),
                  )
                else
                  TextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: l10n.phone,
                      prefixIcon: const Icon(Icons.phone_outlined),
                    ),
                  ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: busy
                      ? null
                      : () {
                          if (_useEmail) {
                            context.read<ForgotPasswordCubit>().requestEmail(_email.text.trim());
                          } else {
                            context.read<ForgotPasswordCubit>().requestPhone(_phone.text.trim());
                          }
                        },
                  child: busy ? const LoadingShimmer.circular(size: 20) : Text(l10n.sendCode),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

