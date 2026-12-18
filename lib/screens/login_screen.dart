import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final auth = context.read<AuthProvider>();
    if (auth.loading || !_formKey.currentState!.validate()) return;
    if (_register) {
      auth.register(_name.text.trim(), _email.text.trim(), _password.text);
    } else {
      auth.login(_email.text.trim(), _password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.menu_book, size: 72),
                    const SizedBox(height: 12),
                    Text(
                      _register ? 'Реєстрація' : 'Вхід',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 24),
                    if (_register) ...[
                      TextFormField(
                        key: const ValueKey('name'),
                        controller: _name,
                        decoration: const InputDecoration(
                            labelText: "Ім'я",
                            border: OutlineInputBorder()),
                        validator: (v) => (v ?? '').trim().isEmpty
                            ? "Введіть ім'я"
                            : null,
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      key: const ValueKey('email'),
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                          labelText: 'Email', border: OutlineInputBorder()),
                      validator: (v) => RegExp(r'^\S+@\S+\.\S+$')
                              .hasMatch((v ?? '').trim())
                          ? null
                          : 'Некоректний email',
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const ValueKey('password'),
                      controller: _password,
                      obscureText: true,
                      onFieldSubmitted: (_) => _submit(),
                      decoration: const InputDecoration(
                          labelText: 'Пароль',
                          border: OutlineInputBorder()),
                      validator: (v) => (v ?? '').length < 6
                          ? 'Мінімум 6 символів'
                          : null,
                    ),
                    if (auth.error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          auth.error!,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error),
                        ),
                      ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: auth.loading ? null : _submit,
                      child: auth.loading
                          ? const SizedBox.square(
                              dimension: 20,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2))
                          : Text(_register ? 'Зареєструватися' : 'Увійти'),
                    ),
                    TextButton(
                      onPressed: auth.loading
                          ? null
                          : () {
                              auth.clearError();
                              setState(() => _register = !_register);
                            },
                      child: Text(_register
                          ? 'Вже є акаунт? Увійти'
                          : 'Немає акаунта? Реєстрація'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
