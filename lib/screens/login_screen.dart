import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../routes/app_routes.dart';
import '../theme/app_styles.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String? errorMessage;
  bool isLoggingIn = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  bool validateForm() {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        errorMessage = 'Please enter both email and password';
      });
      return false;
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(email)) {
      setState(() {
        errorMessage = 'Please enter a valid email address';
      });
      return false;
    }

    setState(() {
      errorMessage = null;
    });
    return true;
  }

  Future<void> authenticateUser() async {
    setState(() {
      isLoggingIn = true;
    });

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final savedEmail = prefs.getString('email')?.trim() ?? '';
      final savedPassword = prefs.getString('password')?.trim() ?? '';

      final enteredEmail = emailController.text.trim();
      final enteredPassword = passwordController.text.trim();

      if (savedEmail.isEmpty || savedPassword.isEmpty) {
        if (!mounted) return;
        setState(() {
          errorMessage = 'No account found. Please sign up first.';
        });
        return;
      }

      if (enteredEmail == savedEmail && enteredPassword == savedPassword) {
        if (!mounted) return;
        setState(() {
          errorMessage = null;
        });
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      } else {
        if (!mounted) return;
        setState(() {
          errorMessage = 'Invalid email or password';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoggingIn = false;
        });
      }
    }
  }

  void handleLogin() {
    if (validateForm()) {
      authenticateUser();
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
              const SizedBox(height: 32),
              const Text('Welcome Back', style: AppStyles.titleStyle),
              const SizedBox(height: 6),
              const Text(
                'Log in to continue your meditation sessions',
                style: AppStyles.subtitleStyle,
              ),
              const SizedBox(height: 24),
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
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Password reset is not available yet.'),
                      ),
                    );
                  },
                  child: const Text(
                    'Forgot Password?',
                    style: TextStyle(
                      color: AppStyles.primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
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
                onPressed: isLoggingIn ? null : handleLogin,
                style: AppStyles.primaryButtonStyle,
                child: isLoggingIn
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Login'),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Don't have an account? ",
                    style: AppStyles.subtitleStyle,
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.register);
                    },
                    child: const Text(
                      'Sign Up',
                      style: TextStyle(
                        color: AppStyles.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}