import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSubmitting = false;

  Future<void> _login() async {
  if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите логин и пароль')),
      );
    }
    return;
  }

  setState(() => _isSubmitting = true);

  final userProvider = Provider.of<UserProvider>(context, listen: false);
  final user = await userProvider.loginUser (
    _usernameController.text,
    _passwordController.text,
  );

  setState(() => _isSubmitting = false);

  if (user != null) 
  {
    if (user.username == 'admin' && user.password == 'adminpass')
     {
      if (mounted) 
      {
        Navigator.pushReplacementNamed(context, '/admin');
      }
    } 
    else 
    {
      if (mounted) 
      {
        Navigator.pushReplacementNamed(context, '/user');
      }
    }
  } else {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Неверный логин или пароль')),
      );
    }
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Вход')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person, size: 80),
            const SizedBox(height: 20),
            TextField(controller: _usernameController, decoration: const InputDecoration(labelText: 'Логин')),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Пароль'),
            ),
            const SizedBox(height: 24),
            _isSubmitting
                ? const CircularProgressIndicator()
                : ElevatedButton(onPressed: _login, child: const Text('Войти')),
          ],
        ),
      ),
    );
  }
}