// screens/wrapped/monthly/slides/slide_monthly_evolution.dart
import 'package:birrawrapped/models/monthly_wrapped_data.dart';
import 'package:birrawrapped/screens/wrapped/monthly/slides/monthly_slide_widgets.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class SlideMonthlyEvolution extends StatefulWidget {
  final MonthlyWrappedData data;

  const SlideMonthlyEvolution({Key? key, required this.data}) : super(key: key);

  @override
  _SlideMonthlyEvolutionState createState() => _SlideMonthlyEvolutionState();
}

class _SlideMonthlyEvolutionState extends State<SlideMonthlyEvolution>
    with SingleTickerProviderStateMixin {
  static const _colors = [
    kMonthlyGold,
    Color(0xFF4FC3F7),
    Color(0xFF81C784),
  ];

  late AnimationController _controller;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _anim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final evo = widget.data.typeEvolution;
    final series = evo.series;
    final nPoints = evo.labels.length;

    if (series.isEmpty || nPoints == 0) {
      return const MonthlyChartSlide(
        gradient: [Color(0xFF0A2A2E), Color(0xFF0D434A)],
        title: 'Els teus favorits',
        subtitle: 'No hi ha prou dades per mostrar l\'evolució',
        child: SizedBox.shrink(),
      );
    }

    double maxY = 1;
    for (final s in series) {
      for (final v in s.cumulative) {
        if (v > maxY) maxY = v.toDouble();
      }
    }
    maxY += 1;
    final interval = maxY <= 6 ? 1.0 : (maxY / 5).ceilToDouble();

    int dayOf(int i) => int.parse(evo.labels[i].substring(8, 10));

    return MonthlyChartSlide(
      gradient: const [Color(0xFF0A2A2E), Color(0xFF0D434A)],
      title: 'Els teus favorits',
      subtitle: series.length == 1
          ? 'Com ha crescut el teu tipus estrella'
          : 'Com han crescut els teus ${series.length} tipus més consumits',
      child: Column(
        children: [
          Expanded(
            child: AnimatedBuilder(
              animation: _anim,
              builder: (context, child) {
                final visible =
                    (nPoints * _anim.value).ceil().clamp(1, nPoints).toInt();

                return LineChart(
                  LineChartData(
                    minX: 0,
                    maxX: (nPoints - 1).toDouble(),
                    minY: 0,
                    maxY: maxY,
                    lineTouchData: const LineTouchData(enabled: false),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: interval,
                      getDrawingHorizontalLine: (value) => const FlLine(
                        color: Colors.white12,
                        strokeWidth: 1,
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          interval: interval,
                          getTitlesWidget: (value, meta) => Text(
                            '${value.toInt()}',
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 10,
                              fontFamily: 'Kameron',
                            ),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 1,
                          getTitlesWidget: (value, meta) {
                            final i = value.toInt();
                            if (i < 0 || i >= nPoints) {
                              return const SizedBox.shrink();
                            }
                            final day = dayOf(i);
                            if (day != 1 && day % 5 != 0) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                '$day',
                                style: const TextStyle(
                                  color: Colors.white60,
                                  fontSize: 10,
                                  fontFamily: 'Kameron',
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    lineBarsData: List.generate(series.length, (idx) {
                      final s = series[idx];
                      final count =
                          visible < s.cumulative.length ? visible : s.cumulative.length;
                      return LineChartBarData(
                        spots: List.generate(
                          count,
                          (i) => FlSpot(i.toDouble(), s.cumulative[i].toDouble()),
                        ),
                        isCurved: true,
                        preventCurveOverShooting: true,
                        color: _colors[idx % _colors.length],
                        barWidth: 3,
                        dotData: const FlDotData(show: false),
                      );
                    }),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: List.generate(series.length, (idx) {
              final s = series[idx];
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _colors[idx % _colors.length],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${s.name} (${s.total})',
                    style: const TextStyle(
                      fontFamily: 'Kameron',
                      fontSize: 13,
                      color: Colors.white,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}
