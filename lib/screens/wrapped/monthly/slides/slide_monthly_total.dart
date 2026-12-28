// screens/wrapped/monthly/slides/slide_monthly_total.dart
import 'package:birrawrapped/models/monthly_wrapped_data.dart';
import 'package:flutter/material.dart';

class SlideMonthlyTotal extends StatefulWidget {
  final MonthlyWrappedData data;

  const SlideMonthlyTotal({Key? key, required this.data}) : super(key: key);

  @override
  _SlideMonthlyTotalState createState() => _SlideMonthlyTotalState();
}

class _SlideMonthlyTotalState extends State<SlideMonthlyTotal>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<int> _countAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _countAnim = IntTween(begin: 0, end: widget.data.totalBeers).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final activeDays = data.comparison.activeDays.current.toInt();

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D1B2A), Color(0xFF1B3A5C)],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Durant ${data.period.monthName} has begut',
              style: const TextStyle(
                fontFamily: 'Kameron',
                fontSize: 22,
                color: Colors.white60,
              ),
            ),
            const SizedBox(height: 16),
            AnimatedBuilder(
              animation: _countAnim,
              builder: (context, child) => Text(
                '${_countAnim.value}',
                style: const TextStyle(
                  fontFamily: 'Kameron',
                  fontSize: 100,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            Text(
              data.totalBeers == 1 ? 'birra' : 'birres',
              style: const TextStyle(
                fontFamily: 'Kameron',
                fontSize: 36,
                color: Color(0xFFB5884C),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white12,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'Equivalent a ${data.totalLiters.toStringAsFixed(1)} litres 🍺',
                style: const TextStyle(
                  fontFamily: 'Kameron',
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              activeDays == 1
                  ? 'en un sol dia'
                  : 'repartides en $activeDays dies',
              style: const TextStyle(
                fontFamily: 'Kameron',
                fontSize: 16,
                color: Colors.white60,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
