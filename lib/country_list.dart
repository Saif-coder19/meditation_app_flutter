import 'dart:convert';
import 'package:http/http.dart' as http;

// Fetches country names from REST Countries API via an HTTP GET request
Future<List<String>> fetchCountries() async {
  const String apiUrl = 'https://restcountries.com/v3.1/all?fields=name';

  // Fallback list used if network request fails or times out
  const List<String> fallbackCountries = [
    'Jordan',
    'Kuwait',
    'Saudi Arabia',
    'United Arab Emirates',
    'Egypt',
    'United States',
  ];

  try {
    final response = await http
        .get(Uri.parse(apiUrl))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final dynamic decoded = jsonDecode(response.body);
      if (decoded is List) {
        final List<String> countries = [];

        for (final item in decoded) {
          if (item is Map && item['name'] is Map) {
            final String? commonName = item['name']['common']?.toString();
            if (commonName != null && commonName.isNotEmpty) {
              countries.add(commonName);
            }
          }
        }

        if (countries.isNotEmpty) {
          countries.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
          return countries;
        }
      }
    }

    return List<String>.from(fallbackCountries);
  } catch (_) {
    return List<String>.from(fallbackCountries);
  }
}