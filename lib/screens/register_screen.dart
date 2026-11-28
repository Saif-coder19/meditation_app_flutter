import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../country_list.dart';
import '../routes/app_routes.dart';
import '../services/local_storage_service.dart';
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
  final LocalStorageService _storageService = LocalStorageService();

  List<String> countries = [];
  String? selectedCountry;
  bool isLoadingCountries = true;

  String? errorMessage;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadCountries();
  }

  Future<void> _loadCountries() async {
    final fetchedCountries = await fetchCountries();
    if (!mounted) return;

    setState(() {
      countries = fetchedCountries;
      if (countries.isNotEmpty) {
        selectedCountry =
            countries.contains('Jordan') ? 'Jordan' : countries.first;
      }
      isLoadingCountries = false;
    });
  }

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
    final username = usernameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final country = selectedCountry ?? 'Jordan';

    await prefs.setString('username', username);
    await prefs.setString('email', email);
    await prefs.setString('password', password);
    await prefs.setString('country', country);

    await _storageService.saveUserProfile({
      'username': username,
      'email': email,
      'country': country,
    });
    await _storageService.saveUserAction(
      'Registered account for $username ($country)',
    );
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
              const SizedBox(height: AppStyles.fieldSpacing),
              if (isLoadingCountries)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                DropdownButtonFormField(
                  value: selectedCountry,
                  decoration: AppStyles.inputDecoration(
                    'Select your country',
                    Icons.public,
                  ),
                  items: countries
                      .map(
                        (country) => DropdownMenuItem(
                          value: country,
                          child: Text(country),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedCountry = value?.toString();
                    });
                  },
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