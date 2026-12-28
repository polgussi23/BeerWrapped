// screens/wrapped/monthly/slides/slide_monthly_hours.dart
import 'package:birrawrapped/models/monthly_wrapped_data.dart';
import 'package:birrawrapped/screens/wrapped/monthly/slides/monthly_slide_widgets.dart';
import 'package:flutter/material.dart';

class SlideMonthlyHours extends StatelessWidget {
  final MonthlyWrappedData data;

  const SlideMonthlyHours({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final hours = data.beersByHour;

    HourCount? peak;
    for (final h in hours) {
      if (peak == null || h.count > peak.count) peak = h;
    }

    final subtitle = (peak != null && peak.count > 0)
        ? 'La teva hora punta: les ${peak.hour}h (${beersLabel(peak.count)})'
        : 'A quina hora beus més?';

    return MonthlyChartSlide(
      gradient: const [Color(0xFF2E0A1A), Color(0xFF4A0D2A)],
      title: 'Distribució horària',
      subtitle: subtitle,
      child: AnimatedBarChart(
        values: hours.map((e) => e.count.toDouble()).toList(),
        barWidth: 8,
        labelFor: (i) => '${hours[i].hour}h',
        showLabel: (i) => hours[i].hour % 3 == 0,
      ),
    );
  }
}
