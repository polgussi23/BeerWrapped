// screens/wrapped/monthly/slides/slide_monthly_types.dart
import 'package:birrawrapped/models/monthly_wrapped_data.dart';
import 'package:birrawrapped/screens/wrapped/monthly/slides/monthly_slide_widgets.dart';
import 'package:flutter/material.dart';

class SlideMonthlyTypes extends StatefulWidget {
  final MonthlyWrappedData data;

  const SlideMonthlyTypes({Key? key, required this.data}) : super(key: key);

  @override
  _SlideMonthlyTypesState createState() => _SlideMonthlyTypesState();
}

class _SlideMonthlyTypesState extends State<SlideMonthlyTypes>
    with SingleTickerProviderStateMixin {
  static const _maxRows = 6;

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
    final all = widget.data.beersByType;

    // Si hi ha molts tipus, agrupem la cua en "Altres"
    final List<TypeCount> rows = all.length <= _maxRows
        ? all
        : [
            ...all.take(_maxRows - 1),
            TypeCount(
              name: 'Altres',
              count: all
                  .skip(_maxRows - 1)
                  .fold<int>(0, (sum, e) => sum + e.count),
            ),
          ];

    final maxCount =
        rows.isEmpty ? 1 : rows.map((e) => e.count).reduce((a, b) => a > b ? a : b);

    final subtitle = all.length == 1
        ? 'Has begut un sol tipus de birra'
        : 'Has begut ${all.length} tipus diferents';

    return MonthlyChartSlide(
      gradient: const [Color(0xFF2E1A0A), Color(0xFF4A2D0D)],
      title: 'Tipus de birra',
      subtitle: subtitle,
      child: AnimatedBuilder(
        animation: _anim,
        builder: (context, child) => Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: rows
              .map((r) => _TypeRow(
                    type: r,
                    fraction: (r.count / maxCount) * _anim.value,
                  ))
              .toList(),
        ),
      ),
    );
  }
}

class _TypeRow extends StatelessWidget {
  final TypeCount type;
  final double fraction;

  const _TypeRow({required this.type, required this.fraction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              type.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Kameron',
                fontSize: 14,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 14,
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: Colors.white12,
                borderRadius: BorderRadius.circular(7),
              ),
              child: FractionallySizedBox(
                widthFactor: fraction.clamp(0.0, 1.0).toDouble(),
                child: Container(
                  decoration: BoxDecoration(
                    color: kMonthlyGold,
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 28,
            child: Text(
              '${type.count}',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'Kameron',
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
