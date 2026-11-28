import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../routes/app_routes.dart';
import '../theme/app_styles.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String? errorMessage;
  bool isSaving = false;

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  bool validateForm() {
    final username = usernameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (username.isEmpty || email.isEmpty || password.isEmpty) {
      setState(() {
        errorMessage = 'All fields are required';
      });
      return false;
    }

    setState(() {
      errorMessage = null;
    });
    return true;
  }

  Future<void> saveUserData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', usernameController.text.trim());
    await prefs.setString('email', emailController.text.trim());
    await prefs.setString('password', passwordController.text.trim());
  }

  Future<void> _handleSignUp() async {
    if (!validateForm()) {
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await saveUserData();
      if (!mounted) return;
      Navigator.pushNamed(context, AppRoutes.login);
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppStyles.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              const Text('Create Account', style: AppStyles.titleStyle),
              const SizedBox(height: 6),
              const Text(
                'Sign up to start your meditation journey',
                style: AppStyles.subtitleStyle,
              ),
              const SizedBox(height: 24),
              TextField(
                controller: usernameController,
                decoration: AppStyles.inputDecoration(
                  'Enter your username',
                  Icons.person_outline,
                ),
              ),
              const SizedBox(height: AppStyles.fieldSpacing),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: AppStyles.inputDecoration(
                  'Enter your email',
                  Icons.email_outlined,
                ),
              ),
              const SizedBox(height: AppStyles.fieldSpacing),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: AppStyles.inputDecoration(
                  'Enter your password',
                  Icons.lock_outline,
                ),
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: 10),
                Text(
                  errorMessage!,
                  style: const TextStyle(
                    color: AppStyles.errorColor,
                    fontSize: 13,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: isSaving ? null : _handleSignUp,
                style: AppStyles.primaryButtonStyle,
                child: isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Sign Up'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.login);
                },
                child: const Text('Already have an account? Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}