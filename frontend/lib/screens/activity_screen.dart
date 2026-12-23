
import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../utils/app_theme.dart';
import '../widgets/activity_card.dart';

class ActivityScreen extends StatefulWidget {
  final Map<String, List<ForecastPoint>> recommendations;
  final String todayDate;

  const ActivityScreen({
    super.key,
    required this.recommendations,
    required this.todayDate,
  });

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  String activity = 'Cycling';
  int selectedDay = 1;

  IconData activityIcon(String activity) {
    switch (activity) {
      case 'Walking':
        return Icons.directions_walk;
      case 'Cycling':
        return Icons.directions_bike;
      case 'Outdoor study':
        return Icons.menu_book_outlined;
      case 'Drying clothes':
        return Icons.checkroom_outlined;
      case 'College commute':
        return Icons.directions_bus_outlined;
      default:
        return Icons.event_available_outlined;
    }
  }

  String activityHours(String activity) {
    switch (activity) {
      case 'Walking':
      case 'Cycling':
        return '6 AM - 6 PM';
      case 'Outdoor study':
        return '8 AM - 6 PM';
      case 'Drying clothes':
        return '9 AM - 5 PM';
      case 'College commute':
        return '7 AM - 10 AM or 3 PM - 6 PM';
      default:
        return 'Daytime';
    }
  }

  String formatDate(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  String displayDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'May', 'Jun', 'Jul', 'Aug',
      'Sep', 'Oct', 'Nov', 'Dec'
    ];

    return '${date.day} ${months[date.month - 1]}';
  }

  Widget dateButton(
    String label,
    DateTime date,
    int value,
  ) {
    final selected = selectedDay == value;

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          onTap: () {
            setState(() {
              selectedDay = value;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: selected
                  ? Colors.white
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: selected ? primaryBlue : muted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  displayDate(date),
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: panelDecoration(color: Colors.white),
      child: Column(
        children: [
          const Icon(
            Icons.event_busy_outlined,
            size: 46,
            color: muted,
          ),

          const SizedBox(height: 14),

          const Text(
            'No upcoming time slots',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'No forecast periods match your preferred '
            'activity hours. Try another date or activity.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: muted,
              height: 1.5,
            ),
          ),

          if (selectedDay == 0) ...[
            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  setState(() {
                    selectedDay = 1;
                  });
                },
                style: FilledButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(14),
                ),
                child: const Text('View tomorrow'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activities = widget.recommendations.keys.toList();

    if (activities.isEmpty) {
      return const Center(
        child: Text('No activities available.'),
      );
    }

    final selected = activities.contains(activity)
        ? activity
        : activities.first;

    final today = DateTime.parse(widget.todayDate);

    final tomorrow = DateTime(
      today.year,
      today.month,
      today.day + 1,
    );

    final date = selectedDay == 0 ? today : tomorrow;

    final points = widget.recommendations[selected]!
        .where((p) => p.date == formatDate(date))
        .toList();

    points.sort((a, b) => b.score.compareTo(a.score));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const Text(
          'Plan your day.',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),

        const SizedBox(height: 5),

        const Text(
          'Good weather. Better plans.',
          style: TextStyle(
            color: muted,
            fontSize: 14,
          ),
        ),

        const SizedBox(height: 22),

        // Activity selection.

        Container(
          padding: const EdgeInsets.all(14),
          decoration: panelDecoration(color: Colors.white),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'What are you planning?',
                style: TextStyle(
                  color: muted,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDF5FD),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      activityIcon(selected),
                      color: primaryBlue,
                      size: 24,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selected,
                        isExpanded: true,
                        borderRadius: BorderRadius.circular(16),
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: muted,
                        ),
                        style: const TextStyle(
                          color: Color(0xFF12284B),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        items: activities.map((a) {
                          return DropdownMenuItem(
                            value: a,
                            child: Text(a),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              activity = value;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  const Icon(
                    Icons.schedule,
                    size: 14,
                    color: muted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Preferred: ${activityHours(selected)}',
                      style: const TextStyle(
                        color: muted,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Today and Tomorrow selector.

        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFDFEAF7),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              dateButton('Today', today, 0),
              const SizedBox(width: 4),
              dateButton('Tomorrow', tomorrow, 1),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Recommended times.

        Row(
          children: [
            Expanded(
              child: Text(
                points.isNotEmpty && points.first.score >= 70
                    ? 'Best time to go'
                    : 'Available times',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            Text(
              displayDate(date),
              style: const TextStyle(
                color: muted,
                fontSize: 12,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (points.isEmpty)
          emptyState()
        else ...[
          // Featured recommendation.

          ActivityCard(
            key: ValueKey(
              '$selected-${points.first.date}-${points.first.time}',
            ),
            point: points.first,
            best: true,
          ),

          // Compact alternative recommendations.

          if (points.length > 1) ...[
            const SizedBox(height: 20),

            const Text(
              'Other available times',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            for (var i = 1; i < points.length; i++)
              ActivityCard(
                key: ValueKey(
                  '$selected-${points[i].date}-${points[i].time}',
                ),
                point: points[i],
                best: false,
              ),
          ],
        ],

        const SizedBox(height: 18),

        // Forecast disclaimer.

        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline,
              size: 15,
              color: muted,
            ),

            SizedBox(width: 7),

            Expanded(
              child: Text(
                'Based on 3-hour weather forecasts in the '
                'selected city. Suggestions represent weather '
                'preferences, not safety guarantees.',
                style: TextStyle(
                  color: muted,
                  fontSize: 11,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
