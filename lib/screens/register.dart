// Port of screens/register.tsx
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/ui.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _error;
  bool _loading = false;

  Future<void> _submit() async {
    setState(() => _error = null);
    if (_password.text.length < 8) {
      setState(() => _error = 'Password must be at least 8 characters');
      return;
    }
    setState(() => _loading = true);
    try {
      await context
          .read<AppState>()
          .signUp(_name.text, _email.text, _password.text);
      // On success AuthGate swaps to the app; pop the register route.
      if (mounted) Navigator.of(context).maybePop();
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      toast(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 384),
            child: AppCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Create account',
                      style: TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Start tracking your money in minutes.',
                      style: TextStyle(color: p.mutedForeground)),
                  const SizedBox(height: 20),
                  const AppLabel('Name'),
                  const SizedBox(height: 8),
                  AppInput(controller: _name),
                  const SizedBox(height: 16),
                  const AppLabel('Email'),
                  const SizedBox(height: 8),
                  AppInput(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress),
                  const SizedBox(height: 16),
                  const AppLabel('Password'),
                  const SizedBox(height: 8),
                  AppInput(controller: _password, obscure: true),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!,
                        style: TextStyle(fontSize: 14, color: p.danger)),
                  ],
                  const SizedBox(height: 20),
                  AppButton(
                    onPressed: _loading ? null : _submit,
                    child: Text(_loading ? 'Creating…' : 'Create account'),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('Already have an account? ',
                            style: TextStyle(
                                fontSize: 14, color: p.mutedForeground)),
                        GestureDetector(
                          onTap: () => Navigator.of(context).maybePop(),
                          child: Text('Sign in',
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: p.foreground,
                                  decoration: TextDecoration.underline)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
