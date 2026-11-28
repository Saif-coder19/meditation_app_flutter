import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/local_storage_service.dart';
import 'theme/app_styles.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final LocalStorageService _storageService = LocalStorageService();

  bool notificationsEnabled = false;
  List<String> selectedSessions = [];
  List<String> selectedTimes = [];
  bool isLoading = true;

  final List<String> availableSessions = [
    'Mindful Breathing',
    'Deep Focus Reset',
    'Morning Gratitude',
    'Evening Wind-Down',
  ];

  final List<String> availableTimes = [
    'Morning',
    'Afternoon',
    'Evening',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool enabled = prefs.getBool('notificationsEnabled') ?? false;
    final List<String> savedSessions =
        prefs.getStringList('notificationSessions') ?? ['Mindful Breathing'];
    final List<String> savedTimes =
        prefs.getStringList('notificationTimes') ?? ['Morning'];

    if (!mounted) return;
    setState(() {
      notificationsEnabled = enabled;
      selectedSessions = List<String>.from(savedSessions);
      selectedTimes = List<String>.from(savedTimes);
      isLoading = false;
    });
  }

  Future<void> _saveNotificationSettings() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notificationsEnabled', notificationsEnabled);
    await prefs.setStringList('notificationSessions', selectedSessions);
    await prefs.setStringList('notificationTimes', selectedTimes);
  }

  Future<void> _sendTestNotification() async {
    if (!notificationsEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enable notifications first.'),
        ),
      );
      return;
    }

    final String sessionsText = selectedSessions.isNotEmpty
        ? selectedSessions.join(', ')
        : 'Daily Meditation';
    final String timesText =
        selectedTimes.isNotEmpty ? selectedTimes.join(', ') : 'Anytime';
    final String message = 'Reminder ($timesText): $sessionsText';

    await _storageService.saveNotification(message);
    await _storageService.saveUserAction('Sent test notification: $message');

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Test notification sent: $message'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppStyles.primaryColor,
        foregroundColor: Colors.white,
        title: const Text('Notifications'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SwitchListTile(
                    title: const Text('Enable Notifications'),
                    subtitle: Text(
                      notificationsEnabled
                          ? 'Notifications are ON'
                          : 'Notifications are OFF',
                    ),
                    value: notificationsEnabled,
                    onChanged: (value) async {
                      setState(() {
                        notificationsEnabled = value;
                      });
                      await _saveNotificationSettings();
                    },
                  ),
                  const Divider(),
                  const SizedBox(height: 8),
                  const Text(
                    'Select Sessions for Notification',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: availableSessions.map((session) {
                      final bool isSelected = selectedSessions.contains(session);
                      return FilterChip(
                        label: Text(session),
                        selected: isSelected,
                        onSelected: (bool selected) async {
                          setState(() {
                            if (selected) {
                              if (!selectedSessions.contains(session)) {
                                selectedSessions.add(session);
                              }
                            } else {
                              selectedSessions.remove(session);
                            }
                          });
                          await _saveNotificationSettings();
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Select Times for Notification',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: availableTimes.map((time) {
                      final bool isSelected = selectedTimes.contains(time);
                      return FilterChip(
                        label: Text(time),
                        selected: isSelected,
                        onSelected: (bool selected) async {
                          setState(() {
                            if (selected) {
                              if (!selectedTimes.contains(time)) {
                                selectedTimes.add(time);
                              }
                            } else {
                              selectedTimes.remove(time);
                            }
                          });
                          await _saveNotificationSettings();
                        },
                      );
                    }).toList(),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _sendTestNotification,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppStyles.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: const Text('Send Test Notification'),
                  ),
                ],
              ),
            ),
    );
  }
}