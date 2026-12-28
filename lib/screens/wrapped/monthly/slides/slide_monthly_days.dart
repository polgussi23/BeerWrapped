// screens/wrapped/monthly/slides/slide_monthly_days.dart
import 'package:birrawrapped/models/monthly_wrapped_data.dart';
import 'package:birrawrapped/screens/wrapped/monthly/slides/monthly_slide_widgets.dart';
import 'package:flutter/material.dart';

class SlideMonthlyDays extends StatelessWidget {
  final MonthlyWrappedData data;

  const SlideMonthlyDays({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final days = data.beersByDay;

    DayCount? peak;
    for (final d in days) {
      if (peak == null || d.count > peak.count) peak = d;
    }

    final subtitle = (peak != null && peak.count > 0)
        ? 'El dia més intens: el ${peak.dayOfMonth} ${data.period.deMonth} (${beersLabel(peak.count)})'
        : 'Dia a dia, així ha anat el mes';

    return MonthlyChartSlide(
      gradient: const [Color(0xFF0A2E1A), Color(0xFF0D4A2A)],
      title: 'Birres per dia',
      subtitle: subtitle,
      child: AnimatedBarChart(
        values: days.map((d) => d.count.toDouble()).toList(),
        barWidth: 6,
        labelFor: (i) => '${days[i].dayOfMonth}',
        showLabel: (i) {
          final day = days[i].dayOfMonth;
          return day == 1 || day % 5 == 0;
        },
      ),
    );
  }
}
