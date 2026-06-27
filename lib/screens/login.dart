// Port of screens/login.tsx
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import 'register.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      await context.read<AppState>().signIn(_email.text, _password.text);
      // AuthGate rebuilds into the app automatically.
    } on ApiError {
      if (!mounted) return;
      setState(() => _loading = false);
      toast(context, 'Invalid email or password', error: true);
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
                  const Text('Welcome back',
                      style: TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Sign in to manage your finances.',
                      style: TextStyle(color: p.mutedForeground)),
                  const SizedBox(height: 20),
                  const AppLabel('Email'),
                  const SizedBox(height: 8),
                  AppInput(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress),
                  const SizedBox(height: 16),
                  const AppLabel('Password'),
                  const SizedBox(height: 8),
                  AppInput(controller: _password, obscure: true),
                  const SizedBox(height: 20),
                  AppButton(
                    onPressed: _loading ? null : _submit,
                    child: Text(_loading ? 'Signing in…' : 'Sign in'),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('No account? ',
                            style: TextStyle(
                                fontSize: 14, color: p.mutedForeground)),
                        GestureDetector(
                          onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const RegisterScreen())),
                          child: Text('Create one',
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
