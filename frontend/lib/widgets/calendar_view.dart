import 'package:flutter/material.dart';
import '../utils/date_utils.dart';

class CalendarView extends StatelessWidget {
  const CalendarView({
    super.key,
    required this.last31Dates,
    required this.missedSet,
    required this.lastCheckIn,
  });

  final List<DateTime> last31Dates;
  final Set<String> missedSet;
  final String? lastCheckIn;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: last31Dates.map((dt) {
        final ymd = ymdUtc(dt);
        final isToday = ymd == todayUtcYmd();
        final isMissed = missedSet.contains(ymd);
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
    );
  }
}