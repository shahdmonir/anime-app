
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final AuthService authService = AuthService();

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  bool validateInputs() {
    final username = usernameController.text.trim();
    final password = passwordController.text;

    if (username.isEmpty) {
      showMessage('Please enter a username');
      return false;
    }

    if (password.length < 6) {
      showMessage('Password must be at least 6 characters');
      return false;
    }

    return true;
  }

  Future<void> login() async {
    if (!validateInputs()) return;

    final success = await authService.login(
      username: usernameController.text.trim(),
      password: passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      context.go('/home');
    } else {
      showMessage('Wrong username or password');
    }
  }

  Future<void> signUp() async {
    if (!validateInputs()) return;

    final result = await authService.signUp(
      username: usernameController.text.trim(),
      password: passwordController.text,
    );

    if (!mounted) return;

    showMessage(result);
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: usernameController,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: login,
                  child: const Text('Log in'),
                ),
              ),

              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: signUp,
                  child: const Text('Sign up'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
