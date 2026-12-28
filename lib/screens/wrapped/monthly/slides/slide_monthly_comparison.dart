// screens/wrapped/monthly/slides/slide_monthly_comparison.dart
import 'package:birrawrapped/models/monthly_wrapped_data.dart';
import 'package:flutter/material.dart';

class SlideMonthlyComparison extends StatelessWidget {
  final MonthlyWrappedData data;

  const SlideMonthlyComparison({Key? key, required this.data})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final c = data.comparison;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D1B2A), Color(0xFF1B3A5C)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Comparat amb ${c.previousMonthName}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Kameron',
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Com has anat respecte al mes anterior',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Kameron',
                fontSize: 16,
                color: Colors.white60,
              ),
            ),
            const SizedBox(height: 32),
            _StatCard(
              label: 'Birres',
              item: c.beers,
              format: (v) => v.toInt().toString(),
            ),
            _StatCard(
              label: 'Litres',
              item: c.liters,
              format: (v) => v.toStringAsFixed(1),
            ),
            _StatCard(
              label: 'Dies amb birra',
              item: c.activeDays,
              format: (v) => v.toInt().toString(),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final ComparisonItem item;
  final String Function(double) format;

  const _StatCard({
    required this.label,
    required this.item,
    required this.format,
  });

  String get _trendText {
    final pct = item.percentage;
    if (pct == null) return item.current > 0 ? 'Nou!' : '–';
    return '${pct > 0 ? '+' : ''}${pct.toStringAsFixed(0)}%';
  }

  IconData get _trendIcon {
    if (item.isUp) return Icons.arrow_upward;
    if (item.isDown) return Icons.arrow_downward;
    return Icons.remove;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Kameron',
                    fontSize: 14,
                    color: Colors.white60,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      format(item.current),
                      style: const TextStyle(
                        fontFamily: 'Kameron',
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'abans: ${format(item.previous)}',
                      style: const TextStyle(
                        fontFamily: 'Kameron',
                        fontSize: 14,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            children: [
              Icon(_trendIcon, color: const Color(0xFFB5884C)),
              const SizedBox(height: 2),
              Text(
                _trendText,
                style: const TextStyle(
                  fontFamily: 'Kameron',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFB5884C),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
