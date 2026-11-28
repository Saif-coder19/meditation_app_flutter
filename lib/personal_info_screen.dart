import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'country_list.dart';
import 'services/local_storage_service.dart';
import 'theme/app_styles.dart';

class PersonalInfoScreen extends StatefulWidget {
  const PersonalInfoScreen({super.key});

  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final LocalStorageService _storageService = LocalStorageService();

  double _age = 21;
  List<String> _countries = [];
  String _country = 'Jordan';
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final dynamic rawProfile = await _storageService.getUserProfile();
    final Map<String, dynamic>? profile =
        rawProfile is Map ? Map<String, dynamic>.from(rawProfile) : null;

    final String savedName =
        prefs.getString('name') ?? profile?['name']?.toString() ?? '';
    final String savedUsername =
        prefs.getString('username') ?? profile?['username']?.toString() ?? '';
    final double savedAge =
        prefs.getDouble('age') ?? (profile?['age'] as num?)?.toDouble() ?? 21;
    final String savedCountry =
        prefs.getString('country') ?? profile?['country']?.toString() ?? 'Jordan';

    final List<String> fetchedCountries = await fetchCountries();
    if (!mounted) return;

    final List<String> availableCountries = fetchedCountries.isNotEmpty
        ? fetchedCountries
        : ['Jordan', 'United States', 'Canada', 'India'];

    final String resolvedCountry = availableCountries.contains(savedCountry)
        ? savedCountry
        : (availableCountries.contains('Jordan')
            ? 'Jordan'
            : availableCountries.first);

    setState(() {
      _nameController.text = savedName;
      _usernameController.text = savedUsername;
      _age = savedAge.clamp(18, 100);
      _countries = availableCountries;
      _country = resolvedCountry;
      _isLoading = false;
    });
  }

  Future<void> _saveUserData() async {
    final String name = _nameController.text.trim();
    final String username = _usernameController.text.trim();

    if (username.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a username.')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('name', name);
    await prefs.setString('username', username);
    await prefs.setDouble('age', _age);
    await prefs.setString('country', _country);

    await _storageService.saveUserProfile({
      'name': name,
      'username': username,
      'age': _age,
      'country': _country,
      'platform': 'Flutter',
      'focusArea': 'Daily Mindfulness',
    });
    await _storageService.saveUserAction(
      'Updated profile for $username ($_country, age ${_age.round()})',
    );

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Personal Info')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppStyles.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Profile Settings', style: AppStyles.titleStyle),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _nameController,
                    decoration: AppStyles.inputDecoration(
                      'Name',
                      Icons.badge_outlined,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _usernameController,
                    decoration: AppStyles.inputDecoration(
                      'Username',
                      Icons.person_outline,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Age: ${_age.round()}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Slider(
                    value: _age,
                    min: 18,
                    max: 100,
                    divisions: 82,
                    label: _age.round().toString(),
                    onChanged: (value) {
                      setState(() {
                        _age = value;
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField(
                    value: _country,
                    decoration: AppStyles.inputDecoration(
                      'Country',
                      Icons.public,
                    ),
                    items: _countries
                        .map(
                          (country) => DropdownMenuItem(
                            value: country,
                            child: Text(country),
                          ),
                        )
                        .toList(),
                    onChanged: (newValue) {
                      if (newValue != null) {
                        setState(() {
                          _country = newValue.toString();
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _saveUserData,
                    style: AppStyles.primaryButtonStyle,
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Save Changes'),
                  ),
                ],
              ),
            ),
    );
  }
}