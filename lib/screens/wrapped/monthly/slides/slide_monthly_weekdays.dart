// screens/wrapped/monthly/slides/slide_monthly_weekdays.dart
import 'package:birrawrapped/models/monthly_wrapped_data.dart';
import 'package:birrawrapped/screens/wrapped/monthly/slides/monthly_slide_widgets.dart';
import 'package:flutter/material.dart';

class SlideMonthlyWeekdays extends StatelessWidget {
  final MonthlyWrappedData data;

  const SlideMonthlyWeekdays({Key? key, required this.data}) : super(key: key);

  static const _short = ['DL', 'DM', 'DX', 'DJ', 'DV', 'DS', 'DG'];

  @override
  Widget build(BuildContext context) {
    final items = data.beersByDayOfWeek;

    WeekdayCount? top;
    for (final item in items) {
      if (top == null || item.count > top.count) top = item;
    }

    final subtitle = (top != null && top.count > 0)
        ? 'El teu dia preferit: ${top.day} (${beersLabel(top.count)})'
        : 'Quins dies de la setmana beus més?';

    return MonthlyChartSlide(
      gradient: const [Color(0xFF1A0A2E), Color(0xFF2E1A4A)],
      title: 'Dies de la setmana',
      subtitle: subtitle,
      child: AnimatedBarChart(
        values: items.map((e) => e.count.toDouble()).toList(),
        barWidth: 24,
        labelFor: (i) => i < _short.length ? _short[i] : '',
      ),
    );
  }
}
