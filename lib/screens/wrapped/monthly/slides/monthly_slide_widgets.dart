// screens/wrapped/monthly/slides/monthly_slide_widgets.dart
// Peces compartides per les slides amb gràfica del wrapped mensual.
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

const Color kMonthlyGold = Color(0xFFB5884C);

/// "1 birra" / "5 birres"
String beersLabel(int n) => n == 1 ? '1 birra' : '$n birres';

/// Estructura comuna: fons degradat + títol + subtítol + contingut.
class MonthlyChartSlide extends StatelessWidget {
  final List<Color> gradient;
  final String title;
  final String subtitle;
  final Widget child;

  const MonthlyChartSlide({
    Key? key,
    required this.gradient,
    required this.title,
    required this.subtitle,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Kameron',
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Kameron',
                fontSize: 16,
                color: Colors.white60,
              ),
            ),
            const SizedBox(height: 32),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

/// Gràfica de barres animada (creix des de 0), amb etiquetes a l'eix X.
class AnimatedBarChart extends StatefulWidget {
  final List<double> values;
  final String Function(int index) labelFor;

  /// Per amagar etiquetes quan hi ha moltes barres (p. ex. cada 5 dies)
  final bool Function(int index)? showLabel;
  final double barWidth;
  final Color color;

  const AnimatedBarChart({
    Key? key,
    required this.values,
    required this.labelFor,
    this.showLabel,
    this.barWidth = 16,
    this.color = kMonthlyGold,
  }) : super(key: key);

  @override
  _AnimatedBarChartState createState() => _AnimatedBarChartState();
}

class _AnimatedBarChartState extends State<AnimatedBarChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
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
    final values = widget.values;
    final maxValue =
        values.isEmpty ? 0.0 : values.reduce((a, b) => a > b ? a : b);
    final maxY = maxValue <= 0 ? 5.0 : maxValue + 1;

    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) => BarChart(
        BarChartData(
          maxY: maxY,
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= values.length) {
                    return const SizedBox.shrink();
                  }
                  if (widget.showLabel != null && !widget.showLabel!(i)) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      widget.labelFor(i),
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
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => const FlLine(
              color: Colors.white12,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(values.length, (index) {
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: values[index] * _anim.value,
                  color: widget.color,
                  width: widget.barWidth,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(widget.barWidth / 4),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
