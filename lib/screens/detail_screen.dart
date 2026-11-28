import 'package:flutter/material.dart';
import '../theme/app_styles.dart';

// DetailScreen displays selected session details and supports completion toggle or deletion
class DetailScreen extends StatefulWidget {
  final dynamic item;

  const DetailScreen({super.key, required this.item});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late bool isDone;

  @override
  void initState() {
    super.initState();
    isDone = widget.item['done'] == true;
  }

  // Returns updated completion status back to HomeScreen
  void _saveAndGoBack() {
    Navigator.pop(context, {
      'action': 'update',
      'done': isDone,
    });
  }

  // Requests deletion of the current session from HomeScreen
  void _deleteItem() {
    Navigator.pop(context, {
      'action': 'delete',
    });
  }

  @override
  Widget build(BuildContext context) {
    final String title = widget.item['title'].toString();
    final String tag = widget.item['tag']?.toString() ?? 'meditation';
    final String duration = widget.item['duration']?.toString() ?? '10 minutes';
    final String description = widget.item['description']?.toString() ??
        'Find a quiet spot, breathe slowly through your nose, and stay present for $duration ($tag).';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          // Delete icon to remove the session from the list
          IconButton(
            onPressed: _deleteItem,
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete Session',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.self_improvement,
              size: 48,
              color: AppStyles.primaryColor,
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '$tag • $duration',
              style: AppStyles.subtitleStyle,
            ),
            const SizedBox(height: 14),
            Text(
              description,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 20),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mark session as completed'),
              value: isDone,
              onChanged: (value) {
                setState(() {
                  isDone = value;
                });
              },
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveAndGoBack,
                child: const Text('Back to List'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}