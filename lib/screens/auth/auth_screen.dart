import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isRegister = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                const _Brand(),
                const SizedBox(height: 28),
                Text(
                  _isRegister ? 'Создать аккаунт' : 'Войти в 2ГИС',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Друзья, карта, чат и realtime геолокация.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: _isRegister
                            ? Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: TextFormField(
                                  controller: _username,
                                  decoration: const InputDecoration(
                                    labelText: 'Username',
                                    prefixIcon: Icon(Icons.person_outline),
                                  ),
                                  validator: (value) =>
                                      (value == null || value.trim().length < 3)
                                      ? 'Минимум 3 символа'
                                      : null,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      TextFormField(
                        controller: _email,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.mail_outline),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) =>
                            (value == null || !value.contains('@'))
                            ? 'Введите корректный email'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _password,
                        decoration: const InputDecoration(
                          labelText: 'Пароль',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                        obscureText: true,
                        validator: (value) =>
                            (value == null || value.length < 6)
                            ? 'Минимум 6 символов'
                            : null,
                      ),
                    ],
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: _loading ? null : _submit,
                  icon: _loading
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(_isRegister ? Icons.person_add : Icons.login),
                  label: Text(_isRegister ? 'Зарегистрироваться' : 'Войти'),
                ),
                TextButton(
                  onPressed: _loading
                      ? null
                      : () => setState(() {
                          _isRegister = !_isRegister;
                          _error = null;
                        }),
                  child: Text(
                    _isRegister
                        ? 'Уже есть аккаунт? Войти'
                        : 'Нет аккаунта? Регистрация',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final auth = context.read<AuthService>();

      if (_isRegister) {
        await auth.register(
          username: _username.text.trim(),
          email: _email.text.trim(),
          password: _password.text.trim(),
        );

        debugPrint('REGISTER SUCCESS');
      } else {
        await auth.signIn(
          email: _email.text.trim(),
          password: _password.text.trim(),
        );

        debugPrint('LOGIN SUCCESS');
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('FIREBASE ERROR: ${e.code}');

      setState(() {
        _error = _friendlyError(e.code);
      });
    } catch (e) {
      debugPrint('UNKNOWN ERROR: $e');

      setState(() {
        _error = 'Unexpected error occurred';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  String _friendlyError(String value) {
    if (value.contains('email-already-in-use')) return 'Email уже используется';
    if (value.contains('wrong-password') ||
        value.contains('invalid-credential')) {
      return 'Неверный email или пароль';
    }
    if (value.contains('user-not-found')) return 'Пользователь не найден';
    if (value.contains('network')) return 'Нет подключения к сети';
    return 'Ошибка Firebase. Проверьте настройки проекта.';
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: 76,
        height: 76,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF1BA84A),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Text(
          '2ГИС',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 20,
          ),
        ),
      ),
    );
  }
}
