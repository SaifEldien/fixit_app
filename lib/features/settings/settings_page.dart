import 'package:fixit_app/core/settings/app_settings_cubit.dart';
import 'package:fixit_app/features/auth/bloc/auth_bloc.dart';
import 'package:fixit_app/l10n/l10n_ext.dart';
import 'package:fixit_app/shared/widgets/confirm_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final authState = context.watch<AuthBloc>().state;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: BlocBuilder<AppSettingsCubit, AppSettingsState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (authState is AuthAuthenticated) ...[
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(l10n.editProfile),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/profile'),
                ),
                const Divider(),
                const SizedBox(height: 16),
              ],
              Text(l10n.appearance, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(value: ThemeMode.system, label: Text(l10n.themeSystem)),
                  ButtonSegment(value: ThemeMode.light, label: Text(l10n.themeLight)),
                  ButtonSegment(value: ThemeMode.dark, label: Text(l10n.themeDark)),
                ],
                selected: {state.themeMode},
                onSelectionChanged: (s) {
                  context.read<AppSettingsCubit>().setThemeMode(s.first);
                },
              ),
              const SizedBox(height: 24),
              Text(l10n.language, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'system', label: Text(l10n.langSystem)),
                  ButtonSegment(value: 'en', label: Text(l10n.langEnglish)),
                  ButtonSegment(value: 'ar', label: Text(l10n.langArabic)),
                ],
                selected: {
                  state.locale == null
                      ? 'system'
                      : state.locale!.languageCode == 'ar'
                          ? 'ar'
                          : 'en',
                },
                onSelectionChanged: (s) {
                  context.read<AppSettingsCubit>().setLanguageCode(s.first);
                },
              ),
              const SizedBox(height: 32),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: Text(
                  l10n.logout,
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
                onTap: () async {
                  final confirmed = await ConfirmDialog.show(
                    context,
                    title: l10n.logout,
                    content: l10n.logoutConfirm,
                    confirmLabel: l10n.logout,
                    isDestructive: true,
                  );
                  if (confirmed == true) {
                    if (context.mounted) {
                      context.read<AuthBloc>().add(const AuthLogoutRequested());
                    }
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

