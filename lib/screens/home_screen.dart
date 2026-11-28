import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../routes/app_routes.dart';
import '../theme/app_styles.dart';
import 'detail_screen.dart';

// Main home screen displaying user greeting, meditation sections, and session cards
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String username = 'Meditator';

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
    _loadUsername();
  }

  // Loads the saved username from SharedPreferences
  Future<void> _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    final savedName = prefs.getString('username');
    if (savedName != null && savedName.isNotEmpty && mounted) {
      setState(() {
        username = savedName;
      });
    }
  }

  // Navigates back to the Login screen
  void _logout() {
    Navigator.pushReplacementNamed(context, AppRoutes.login);
  }

  // Opens DetailScreen for the tapped meditation session and applies updates/deletion
  Future<void> _openDetail(dynamic rawItem) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailScreen(item: rawItem),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        if (result['action'] == 'delete') {
          popularMeditations.remove(rawItem);
          dailyMeditations.remove(rawItem);
        } else if (result['action'] == 'update') {
          rawItem['done'] = result['done'] == true;
        }
      });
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
                onPressed: () {
                  setState(() {
                    rawItem['done'] = !isDone;
                  });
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

  // Builds the main layout with welcome header and meditation sections
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find your perfect meditation'),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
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