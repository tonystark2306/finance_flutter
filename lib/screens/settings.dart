// Port of screens/settings.tsx
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import '../widgets/page_header.dart';

const _currencies = ['VND', 'USD', 'EUR', 'JPY', 'SGD'];

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _name = TextEditingController();
  String _currency = 'VND';
  bool _saving = false;
  bool _initialized = false;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final me = app.me;
    if (!_initialized && me != null) {
      _name.text = me.name;
      _currency = me.baseCurrency;
      _initialized = true;
    }
    final p = context.palette;
    final dark = app.isDark(context);

    return ListView(
      children: [
        const PageHeader(title: 'Settings'),

        // Profile
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Profile',
                  style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              const AppLabel('Display name'),
              const SizedBox(height: 8),
              AppInput(controller: _name),
              const SizedBox(height: 16),
              const AppLabel('Base currency'),
              const SizedBox(height: 8),
              AppSelect<String>(
                value: _currency,
                onChanged: (v) => setState(() => _currency = v),
                options:
                    _currencies.map((c) => SelectOption(c, c)).toList(),
              ),
              const SizedBox(height: 16),
              AppButton(
                onPressed: _saving
                    ? null
                    : () async {
                        setState(() => _saving = true);
                        try {
                          await app.api.meUpdate({
                            'name': _name.text,
                            'baseCurrency': _currency,
                          });
                          await app.refreshMe();
                          app.bumpData(); // re-format amounts everywhere
                          if (context.mounted) toast(context, 'Profile saved');
                        } on ApiError catch (e) {
                          if (context.mounted) {
                            toast(context, e.message, error: true);
                          }
                        } finally {
                          if (mounted) setState(() => _saving = false);
                        }
                      },
                child: const Text('Save changes'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Appearance
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Appearance',
                  style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              AppButton(
                variant: BtnVariant.outline,
                onPressed: () => app.toggleTheme(context),
                child: BtnContent(dark ? 'Light mode' : 'Dark mode',
                    icon: dark ? Icons.light_mode : Icons.dark_mode),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Account
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Account',
                  style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              AppButton(
                variant: BtnVariant.secondary,
                onPressed: () => app.signOut(),
                child: const BtnContent('Sign out', icon: Icons.logout),
              ),
              const SizedBox(height: 12),
              AppButton(
                variant: BtnVariant.destructive,
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: p.card,
                      title: const Text('Delete account'),
                      content: const Text(
                          'Delete your account and all data? This cannot be undone.'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel')),
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: Text('Delete',
                                style: TextStyle(color: p.danger))),
                      ],
                    ),
                  );
                  if (ok == true) {
                    await app.api.meRemove();
                    await app.signOut();
                  }
                },
                child: const Text('Delete account'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
