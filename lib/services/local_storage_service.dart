import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _userProfileKey = 'userProfile';
  static const String _lastSessionKey = 'lastOpenedSession';

  Future<void> saveUserProfile(dynamic profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userProfileKey, jsonEncode(profile));
  }

  Future<dynamic> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final String? profileString = prefs.getString(_userProfileKey);
    if (profileString == null || profileString.isEmpty) {
      return null;
    }
    return jsonDecode(profileString);
  }

  Future<void> saveLastSession(String sessionTitle) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastSessionKey, sessionTitle);
  }

  Future<String?> getLastSession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastSessionKey);
  }
}