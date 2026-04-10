import 'package:fixit_app/data/models/user_model.dart';
import 'package:fixit_app/features/auth/bloc/auth_bloc.dart';
import 'package:fixit_app/features/location/bloc/location_cubit.dart';
import 'package:fixit_app/l10n/app_localizations.dart';
import 'package:fixit_app/l10n/l10n_ext.dart';
import 'package:fixit_app/shared/widgets/fixit_logo.dart';
import 'package:fixit_app/shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  UserRole _role = UserRole.client;
  String _spec = 'Plumber';

  List<DropdownMenuEntry<String>> _specEntries(AppLocalizations l10n) {
    return [
      DropdownMenuEntry(value: 'Plumber', label: l10n.specPlumber),
      DropdownMenuEntry(value: 'Electrician', label: l10n.specElectrician),
      DropdownMenuEntry(value: 'Carpenter', label: l10n.specCarpenter),
      DropdownMenuEntry(value: 'HVAC', label: l10n.specHvacTech),
      DropdownMenuEntry(value: 'Painter', label: l10n.specPainter),
      DropdownMenuEntry(value: 'General', label: l10n.specGeneral),
      DropdownMenuEntry(value: 'Other', label: 'Other'),
    ];
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.createAccountTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthFailure) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
            }
            final path = GoRouterState.of(context).uri.path;
            if (path == '/register' && state is AuthAuthenticated) {
              context.go('/verify-otp?phone=${Uri.encodeComponent(state.user.phone)}');
            }
          },
          listenWhen: (p, c) =>
              c is AuthFailure || (c is AuthAuthenticated && p is! AuthAuthenticated),
          builder: (context, state) {
            final loading = state is AuthLoading;
            return ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              children: [
                const Center(child: FixItLogo(size: 64, showText: false)),
                const SizedBox(height: 32),
                Text(
                  l10n.createAccountTitle,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _name,
                  decoration: InputDecoration(
                    labelText: l10n.fullName,
                    prefixIcon: const Icon(Icons.badge_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: l10n.email,
                    prefixIcon: const Icon(Icons.mail_outline),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: l10n.phone,
                    prefixIcon: const Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _password,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: l10n.password,
                    prefixIcon: const Icon(Icons.lock_outline),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.iAmA,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<UserRole>(
                    style: SegmentedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    segments: [
                      ButtonSegment(
                        value: UserRole.client,
                        label: Text(l10n.roleClient),
                        icon: const Icon(Icons.person_outline),
                      ),
                      ButtonSegment(
                        value: UserRole.technician,
                        label: Text(l10n.roleTechnician),
                        icon: const Icon(Icons.handyman_outlined),
                      ),
                    ],
                    selected: {_role},
                    onSelectionChanged: (s) => setState(() => _role = s.first),
                  ),
                ),
                if (_role == UserRole.technician) ...[
                  const SizedBox(height: 12),
                  DropdownMenu<String>(
                    initialSelection: _spec,
                    label: Text(l10n.specialization),
                    width: MediaQuery.of(context).size.width - 48,
                    dropdownMenuEntries: _specEntries(l10n),
                    onSelected: (v) => setState(() => _spec = v ?? _spec),
                  ),
                  if (_spec == 'Other') ...[
                    const SizedBox(height: 12),
                    TextField(
                      onChanged: (v) => setState(() => _spec = v),
                      decoration: const InputDecoration(
                        labelText: 'Specify Specialization',
                        hintText: 'e.g. Gardener, Tutor...',
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: loading
                        ? null
                        : () {
                            final loc = context.read<LocationCubit>().state;
                            context.read<AuthBloc>().add(
                                  AuthRegisterRequested(
                                    fullName: _name.text.trim(),
                                    email: _email.text.trim(),
                                    phone: _phone.text.trim(),
                                    password: _password.text,
                                    role: _role,
                                    lat: loc.lat,
                                    lng: loc.lng,
                                    specialization: _role == UserRole.technician ? _spec : 'none',
                                  ),
                                );
                          },
                    child: loading
                        ? const LoadingShimmer.circular(size: 24)
                        : Text(l10n.register),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l10n.alreadyHaveAccount),
                    TextButton(
                      onPressed: () => context.pop(),
                      child: Text(l10n.signIn),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            );
          },
        ),
      ),
    );
  }
}

