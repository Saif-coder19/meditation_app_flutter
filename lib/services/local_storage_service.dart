import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _userProfileKey = 'userProfile';
  static const String _lastSessionKey = 'lastOpenedSession';
  static const String _userActionsKey = 'userActions';
  static const String _notificationsKey = 'userNotifications';

  // Saves user profile data as JSON
  Future<void> saveUserProfile(dynamic profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userProfileKey, jsonEncode(profile));
  }

  // Retrieves stored user profile data
  Future<dynamic> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final String? profileString = prefs.getString(_userProfileKey);
    if (profileString == null || profileString.isEmpty) {
      return null;
    }
    return jsonDecode(profileString);
  }

  // Saves the title of the last opened meditation session
  Future<void> saveLastSession(String sessionTitle) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastSessionKey, sessionTitle);
  }

  // Retrieves the last opened meditation session title
  Future<String?> getLastSession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastSessionKey);
  }

  // Appends a user action to local storage
  Future<void> saveUserAction(String action) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> actions =
        List<String>.from(prefs.getStringList(_userActionsKey) ?? []);
    actions.add(action);
    await prefs.setStringList(_userActionsKey, actions);
  }

  // Retrieves all saved user actions
  Future<List<String>> getUserActions() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_userActionsKey) ?? [];
  }

  // Appends a notification/reminder message to local storage
  Future<void> saveNotification(String message) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> notifications =
        List<String>.from(prefs.getStringList(_notificationsKey) ?? []);
    notifications.add(message);
    await prefs.setStringList(_notificationsKey, notifications);
  }

  // Retrieves all saved notifications
  Future<List<String>> getNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_notificationsKey) ?? [];
  }
}