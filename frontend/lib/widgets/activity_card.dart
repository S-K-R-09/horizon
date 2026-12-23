
import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../utils/app_theme.dart';
import '../utils/weather_utils.dart';

class ActivityCard extends StatelessWidget {
  final ForecastPoint point;
  final bool best;

  const ActivityCard({
    super.key,
    required this.point,
    required this.best,
  });

  String suitability(int score) {
    if (score >= 85) return 'Excellent weather match';
    if (score >= 70) return 'Good weather match';
    if (score >= 50) return 'Moderate weather match';
    return 'Poor weather match';
  }

  Color scoreColor(int score) {
    if (score >= 70) return primaryBlue;
    if (score >= 50) return Colors.orange.shade800;
    return Colors.red.shade700;
  }

  Widget metric(
    IconData icon,
    String label,
    String value,
  ) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: const Color(0xFFDCEAFF),
          ),

          const SizedBox(height: 8),

          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFDCEAFF),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget explanation() {
    return Container(
      decoration: panelDecoration(color: Colors.white),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(
          horizontal: 14,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(
          16, 0, 16, 16,
        ),
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: primaryBlue,
        collapsedIconColor: muted,
        leading: const Icon(
          Icons.lightbulb_outline,
          color: primaryBlue,
          size: 21,
        ),
        title: const Text(
          'Why this time?',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              point.reason,
              style: const TextStyle(
                color: muted,
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget featuredCard(int score) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF3275D8),
                Color(0xFF2059B8),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Match label and score.

              Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x33FFFFFF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            score >= 70
                                ? Icons.auto_awesome
                                : Icons.info_outline,
                            color: Colors.white,
                            size: 14,
                          ),

                          const SizedBox(width: 5),

                          Flexible(
                            child: Text(
                              score >= 70
                                  ? 'Best match'
                                  : 'Highest score',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  const Spacer(),

                  Text(
                    '$score/100',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // Recommended time and weather icon.

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          point.time,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          suitability(score),
                          style: const TextStyle(
                            color: Color(0xFFDCEAFF),
                            fontSize: 13,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          point.condition,
                          style: const TextStyle(
                            color: Color(0xFFDCEAFF),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  Icon(
                    weatherIcon(point.icon),
                    color: Colors.white,
                    size: 64,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              const Divider(
                color: Color(0x44FFFFFF),
                height: 1,
              ),

              const SizedBox(height: 18),

              // Weather metrics.

              Row(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  metric(
                    Icons.thermostat,
                    'Temperature',
                    degrees(point.temp),
                  ),

                  const SizedBox(width: 8),

                  metric(
                    Icons.water_drop_outlined,
                    'Rain chance',
                    '${point.rain}%',
                  ),

                  const SizedBox(width: 8),

                  metric(
                    Icons.air,
                    'Wind',
                    '${point.wind} m/s',
                  ),
                ],
              ),
            ],
          ),
        ),

        // Expandable explanation.

        if (point.reason.isNotEmpty) ...[
          const SizedBox(height: 10),
          explanation(),
        ],
      ],
    );
  }

  Widget compactCard(int score) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: panelDecoration(color: Colors.white),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 4,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(
          16, 0, 16, 16,
        ),
        shape: const Border(),
        collapsedShape: const Border(),

        leading: Icon(
          weatherIcon(point.icon),
          color: weatherColor(point.icon),
          size: 32,
        ),

        title: Text(
          point.time,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '$score/100 · ${suitability(score)}',
            style: TextStyle(
              color: scoreColor(score),
              fontSize: 11,
            ),
          ),
        ),

        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              degrees(point.temp),
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(width: 5),

            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: muted,
              size: 18,
            ),
          ],
        ),

        children: [
          const Divider(),

          const SizedBox(height: 6),

          Row(
            children: [
              const Icon(
                Icons.water_drop_outlined,
                color: primaryBlue,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                'Rain ${point.rain}%',
                style: const TextStyle(fontSize: 12),
              ),

              const Spacer(),

              const Icon(
                Icons.air,
                color: primaryBlue,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                '${point.wind} m/s',
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),

          if (point.reason.isNotEmpty) ...[
            const SizedBox(height: 12),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                point.reason,
                style: const TextStyle(
                  color: muted,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final score = point.score.clamp(0, 100).toInt();

    return best
        ? featuredCard(score)
        : compactCard(score);
  }
}
