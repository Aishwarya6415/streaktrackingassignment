import 'package:flutter/material.dart';
import 'dart:async';
import 'api.dart';

String _todayUtcYmd() => DateTime.now().toUtc().toIso8601String().substring(0, 10);
String _ymdUtc(DateTime dt) => dt.toUtc().toIso8601String().substring(0, 10);

class StreakHome extends StatefulWidget {
  const StreakHome({super.key});
  @override
  State<StreakHome> createState() => _StreakHomeState();
}

class _StreakHomeState extends State<StreakHome> {
  bool loading = false;
  String? error;

  // Backend state (verbatim)
  int currentStreak = 0;
  int longestStreak = 0;
  String? lastCheckIn; // YYYY-MM-DD or null

  // Missed window (verbatim)
  String? windowStart;
  String? windowEnd;
  List<String> missedDays = [];

  Timer? _minuteTimer;
  bool _showReminderCard = false;

  bool get _isAfter8pmLocal => DateTime.now().hour >= 20;
  bool get _checkedInToday => lastCheckIn == _todayUtcYmd();

  String get _lastMissedDay {
    if (missedDays.isEmpty) return '—';
    final sorted = [...missedDays]..sort();
    return sorted.last;
  }

  // Minimal “calendar”: show last 30 days; highlight missed vs not missed.
  List<DateTime> get _last31Dates {
    final today = DateTime.now().toUtc();
    final start = today.subtract(const Duration(days: 30));
    return [for (int i = 0; i <= 30; i++) start.add(Duration(days: i))];
  }

  Set<String> get _missedSet => missedDays.toSet();

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final results = await Future.wait([
        Api.getStreak(),
        Api.getMissedDays(),
      ]);
      final s = results[0];
      final m = results[1];
      currentStreak = (s['currentStreak'] ?? 0) as int;
      longestStreak = (s['longestStreak'] ?? 0) as int;
      lastCheckIn = s['lastCheckIn'];

      windowStart = m['windowStart'];
      windowEnd = m['windowEnd'];
      missedDays = (m['missedDays'] as List).map((e) => e.toString()).toList();

      // Show reminder card only if after 8 PM and not checked-in
      _showReminderCard = _isAfter8pmLocal && !_checkedInToday;
    } catch (e) {
      error = e.toString();
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> _doCheckIn() async {
    try {
      final res = await Api.checkIn();
      // Update UI strictly from backend response
      currentStreak = (res['currentStreak'] ?? currentStreak) as int;
      longestStreak = (res['longestStreak'] ?? longestStreak) as int;
      lastCheckIn = res['lastCheckIn'] ?? lastCheckIn;

      // Refresh missed days from backend too
      final m = await Api.getMissedDays();
      windowStart = m['windowStart'];
      windowEnd = m['windowEnd'];
      missedDays = (m['missedDays'] as List).map((e) => e.toString()).toList();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message']?.toString() ?? 'Checked in')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      setState(() {
        // Hide reminder if we just checked in
        if (_checkedInToday) _showReminderCard = false;
      });
    }
  }

  void _tickReminder() {
    final shouldShow = _isAfter8pmLocal && !_checkedInToday;
    if (shouldShow && !_showReminderCard) {
      // “Simulated notification”
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⏰ Don't forget to check-in today!")),
      );
    }
    setState(() => _showReminderCard = shouldShow);
  }

  @override
  void initState() {
    super.initState();
    _load();
    _minuteTimer = Timer.periodic(const Duration(minutes: 1), (_) => _tickReminder());
    WidgetsBinding.instance.addPostFrameCallback((_) => _tickReminder());
  }

  @override
  void dispose() {
    _minuteTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Streak Tracker'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: loading && currentStreak == 0 && lastCheckIn == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text('Error: $error', style: TextStyle(color: cs.error)),
                    ),

                  if (_showReminderCard)
                    Card(
                      color: cs.secondaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.notifications_active),
                            const SizedBox(width: 12),
                            const Expanded(child: Text("It's after 8 PM — keep your streak alive!")),
                            TextButton(onPressed: _doCheckIn, child: const Text('Check in')),
                            TextButton(
                              onPressed: () => setState(() => _showReminderCard = false),
                              child: const Text('Snooze'),
                            ),
                          ],
                        ),
                      ),
                    ),

                  Text(
                    '$currentStreak-day streak',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _chip(icon: Icons.local_fire_department, label: 'Longest', value: '$longestStreak days'),
                      _chip(icon: Icons.event_available, label: 'Last check-in', value: lastCheckIn ?? '—'),
                      _chip(icon: Icons.event_busy, label: 'Last missed', value: _lastMissedDay),
                    ],
                  ),
                  const SizedBox(height: 16),

                  FilledButton.icon(
                    onPressed: _checkedInToday ? null : _doCheckIn,
                    icon: Icon(_checkedInToday ? Icons.check_circle : Icons.calendar_today),
                    label: Text(_checkedInToday ? 'Already checked in' : 'Check in for today'),
                  ),

                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Text('Last 30 days', style: Theme.of(context).textTheme.titleMedium),
                      const Spacer(),
                      if (windowStart != null && windowEnd != null)
                        Text('$windowStart → $windowEnd', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Calendar: we only use backend lists; no streak math.
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _last31Dates.map((dt) {
                      final ymd = _ymdUtc(dt);
                      final isToday = ymd == _todayUtcYmd();
                      final isMissed = _missedSet.contains(ymd);
                      final isChecked = lastCheckIn == ymd;
                      return Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: isMissed
                              ? cs.errorContainer
                              : (isChecked ? cs.primaryContainer : cs.surfaceContainerHighest),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            width: isToday ? 2 : 1,
                            color: isToday ? cs.primary : cs.outlineVariant,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          dt.day.toString().padLeft(2, '0'),
                          style: TextStyle(
                            fontWeight: isChecked ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 12),
                  Text(
                    'Missed days (last 30): ${missedDays.isEmpty ? "None 🎉" : missedDays.join(", ")}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _chip({required IconData icon, required String label, required String value}) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(12)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 18),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w600)),
        Text(value),
      ]),
    );
  }
}
