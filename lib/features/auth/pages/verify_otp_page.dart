import 'dart:async';

import 'package:fixit_app/data/models/user_model.dart';
import 'package:fixit_app/features/auth/bloc/auth_bloc.dart';
import 'package:fixit_app/l10n/l10n_ext.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class VerifyOtpPage extends StatefulWidget {
  const VerifyOtpPage({super.key, this.email, this.phone});

  final String? email;
  final String? phone;

  @override
  State<VerifyOtpPage> createState() => _VerifyOtpPageState();
}

class _VerifyOtpPageState extends State<VerifyOtpPage> {
  final _otp = TextEditingController();
  int _seconds = 60;
  Timer? _timer;

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _seconds = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_seconds <= 1) {
        setState(() => _seconds = 0);
        t.cancel();
      } else {
        setState(() => _seconds--);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final secStr = _seconds.toString().padLeft(2, '0');
    return Scaffold(
      appBar: AppBar(title: Text(l10n.verifyTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.enterSixDigit,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (widget.phone != null) ...[
                const SizedBox(height: 8),
                Text(l10n.sentTo(widget.phone!)),
              ],
              const SizedBox(height: 24),
              TextField(
                controller: _otp,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: InputDecoration(
                  labelText: l10n.sixDigitCode,
                  counterText: '',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _seconds > 0 ? l10n.resendIn(secStr) : l10n.resendReady,
              ),
              TextButton(
                onPressed: _seconds > 0
                    ? null
                    : () {
                        _startCountdown();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.resendRequested)),
                        );
                      },
                child: Text(l10n.resendCode),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () {
                  if (_otp.text.trim().length != 6) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.enterAllDigits)),
                    );
                    return;
                  }
                  final auth = context.read<AuthBloc>().state;
                  if (auth is AuthAuthenticated) {
                    final home = auth.user.role == UserRole.technician ? '/tech/jobs' : '/client/home';
                    context.go(home);
                  } else {
                    context.go('/login');
                  }
                },
                child: Text(l10n.verifyContinue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

