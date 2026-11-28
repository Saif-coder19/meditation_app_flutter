import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../routes/app_routes.dart';
import '../services/local_storage_service.dart';
import '../theme/app_styles.dart';
import 'detail_screen.dart';

// Main home screen displaying user greeting, stored notifications/actions, settings drawer, and sessions
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LocalStorageService _storageService = LocalStorageService();
  String username = 'Meditator';
  String? userEmail;
  String? userCountry;
  String? lastSession;
  List<String> userActions = [];
  List<String> notifications = [];

  // Popular meditation sessions list
  final List<dynamic> popularMeditations = [
    {
      'title': 'Mindful Breathing',
      'tag': 'calmness',
      'duration': '10 minutes',
      'done': false,
    },
    {
      'title': 'Deep Focus Reset',
      'tag': 'focus',
      'duration': '15 minutes',
      'done': true,
    },
  ];

  // Daily meditation sessions list
  final List<dynamic> dailyMeditations = [
    {
      'title': 'Morning Gratitude',
      'tag': 'mindfulness',
      'duration': '8 minutes',
      'done': false,
    },
    {
      'title': 'Evening Wind-Down',
      'tag': 'sleep',
      'duration': '20 minutes',
      'done': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Loads profile, last session, user actions, and notifications from local storage
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedName = prefs.getString('username');
    final savedCountryPref = prefs.getString('country');
    final rawProfile = await _storageService.getUserProfile();
    final savedLastSession = await _storageService.getLastSession();
    final savedActions = await _storageService.getUserActions();
    var savedNotifications = await _storageService.getNotifications();

    if (savedNotifications.isEmpty) {
      await _storageService.saveNotification('Time for your daily meditation');
      savedNotifications = await _storageService.getNotifications();
    }

    final Map<String, dynamic>? savedProfile =
        rawProfile is Map ? Map<String, dynamic>.from(rawProfile) : null;

    final resolvedName = (savedName != null && savedName.isNotEmpty)
        ? savedName
        : (savedProfile?['username']?.toString() ?? 'Meditator');

    final resolvedEmail = savedProfile?['email']?.toString();
    final resolvedCountry =
        savedProfile?['country']?.toString() ?? savedCountryPref;

    await _storageService.saveUserProfile({
      'username': resolvedName,
      if (resolvedEmail != null && resolvedEmail.isNotEmpty)
        'email': resolvedEmail,
      if (resolvedCountry != null && resolvedCountry.isNotEmpty)
        'country': resolvedCountry,
      'platform': 'Flutter',
      'focusArea': 'Daily Mindfulness',
    });

    if (!mounted) return;

    setState(() {
      username = resolvedName;
      userEmail = resolvedEmail;
      userCountry = resolvedCountry;
      lastSession = savedLastSession;
      userActions = savedActions;
      notifications = savedNotifications;
    });
  }

  // Logs action to local storage and refreshes displayed actions
  Future<void> _recordAction(String actionText) async {
    await _storageService.saveUserAction(actionText);
    final updatedActions = await _storageService.getUserActions();
    if (!mounted) return;
    setState(() {
      userActions = updatedActions;
    });
  }

  // Clears stored user data and navigates back to the Login screen
  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('username');
    await prefs.remove('email');
    await prefs.remove('password');
    await prefs.remove('country');
    await prefs.remove('userProfile');

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.login);
  }

  // Shows a simple modal dialog for menu items
  void _showInfoDialog(String title, String body) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Opens DetailScreen, records action, and applies updates or deletion
  Future<void> _openDetail(dynamic rawItem) async {
    final Map<String, dynamic> itemMap =
        Map<String, dynamic>.from(rawItem as Map);
    final String sessionTitle = itemMap['title'].toString();

    await _storageService.saveLastSession(sessionTitle);
    await _recordAction('Opened "$sessionTitle"');

    if (!mounted) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailScreen(item: rawItem),
      ),
    );

    if (result == null || !mounted || result is! Map) {
      setState(() {
        lastSession = sessionTitle;
      });
      return;
    }

    setState(() {
      lastSession = sessionTitle;
      if (result['action'] == 'delete') {
        popularMeditations.remove(rawItem);
        dailyMeditations.remove(rawItem);
      } else if (result['action'] == 'update') {
        rawItem['done'] = result['done'] == true;
      }
    });

    if (result['action'] == 'delete') {
      await _recordAction('Deleted "$sessionTitle"');
    } else if (result['action'] == 'update') {
      final status = result['done'] == true ? 'Completed' : 'Unmarked';
      await _recordAction('$status "$sessionTitle"');
    }
  }

  // Builds a card widget for each meditation session
  Widget _buildMeditationCard(dynamic rawItem) {
    final Map<String, dynamic> item = Map<String, dynamic>.from(rawItem as Map);
    final bool isDone = item['done'] == true;
    final String title = item['title'].toString();
    final String tag = item['tag'].toString();
    final String duration = item['duration'].toString();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _openDetail(rawItem),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(33, 150, 243, 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.self_improvement,
                  color: AppStyles.primaryColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$tag • $duration',
                      style: AppStyles.subtitleStyle,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () async {
                  final nextDone = !isDone;
                  setState(() {
                    rawItem['done'] = nextDone;
                  });
                  await _recordAction(
                    nextDone ? 'Completed "$title"' : 'Unmarked "$title"',
                  );
                },
                icon: Icon(
                  isDone ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: isDone ? Colors.green : Colors.grey,
                ),
                tooltip: isDone ? 'Mark as Not Done' : 'Mark as Done',
              ),
              IconButton(
                onPressed: () => _openDetail(rawItem),
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'View & Edit Session',
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Builds the main layout with settings drawer and conditional rendering for stored data
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find your perfect meditation'),
        actions: [
          IconButton(
            onPressed: _handleLogout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: AppStyles.primaryColor),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Icon(
                    Icons.self_improvement,
                    color: Colors.white,
                    size: 36,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Hello, $username!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (userCountry != null && userCountry!.isNotEmpty)
                    Text(
                      'Country: $userCountry',
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('User Information'),
              onTap: () async {
                Navigator.pop(context);
                await _recordAction('Viewed User Information');
                if (!mounted) return;
                _showInfoDialog(
                  'User Information',
                  'Username: $username\n'
                      'Email: ${userEmail ?? 'Not set'}\n'
                      'Country: ${userCountry ?? 'Not set'}',
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Account Settings'),
              onTap: () async {
                Navigator.pop(context);
                await _recordAction('Opened Account Settings');
                if (!mounted) return;
                _showInfoDialog(
                  'Account Settings',
                  'Focus Area: Daily Mindfulness\n'
                      'Local Storage: SharedPreferences active',
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: const Text('Notifications'),
              onTap: () async {
                Navigator.pop(context);
                await _storageService
                    .saveNotification('Reminder: Take a mindful break');
                final updatedNotifications =
                    await _storageService.getNotifications();
                await _recordAction('Added meditation reminder');
                if (!mounted) return;
                setState(() {
                  notifications = updatedNotifications;
                });
                _showInfoDialog(
                  'Notifications',
                  'A new daily meditation reminder has been saved.',
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About'),
              onTap: () async {
                Navigator.pop(context);
                await _recordAction('Viewed About');
                if (!mounted) return;
                _showInfoDialog(
                  'About Meditation App',
                  'A Flutter mindfulness and meditation tracking app built with local persistence and REST API integration.',
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: AppStyles.errorColor),
              title: const Text('Logout'),
              onTap: () async {
                Navigator.pop(context);
                await _handleLogout();
              },
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppStyles.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hello, $username!', style: AppStyles.titleStyle),
            const SizedBox(height: 6),
            const Text(
              'Explore sessions and track your daily practice.',
              style: AppStyles.subtitleStyle,
            ),
            if (lastSession != null && lastSession!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Last session: $lastSession',
                style: AppStyles.subtitleStyle,
              ),
            ],
            if (notifications.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text(
                'Notifications',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              ...notifications.map(
                (note) => Text('• $note', style: AppStyles.subtitleStyle),
              ),
            ],
            if (userActions.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text(
                'Recent Actions',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              ...userActions.reversed.take(3).map(
                    (act) => Text('• $act', style: AppStyles.subtitleStyle),
                  ),
            ],
            const SizedBox(height: 20),
            const Text(
              'Popular Meditations',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...popularMeditations.map(_buildMeditationCard),
            const SizedBox(height: 16),
            const Text(
              'Daily Meditation',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...dailyMeditations.map(_buildMeditationCard),
          ],
        ),
      ),
    );
  }
}