import 'package:flutter/material.dart';

class ReminderCard extends StatelessWidget {
  const ReminderCard({super.key, required this.onCheckIn, required this.onSnooze});

  final VoidCallback onCheckIn;
  final VoidCallback onSnooze;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      color: cs.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.notifications_active),
            const SizedBox(width: 12),
            const Expanded(child: Text("It's after 8 PM — keep your streak alive!")),
            TextButton(onPressed: onCheckIn, child: const Text('Check in')),
            TextButton(
              onPressed: onSnooze,
              child: const Text('Snooze'),
            ),
          ],
        ),
      ),
    );
  }
}
