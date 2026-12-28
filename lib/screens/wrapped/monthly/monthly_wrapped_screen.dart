import 'package:birrawrapped/models/monthly_wrapped_data.dart';
import 'package:birrawrapped/providers/user_provider.dart';
import 'package:birrawrapped/services/wrapped_service.dart';
import 'package:birrawrapped/screens/wrapped/monthly/slides/slide_monthly_comparison.dart';
import 'package:birrawrapped/screens/wrapped/monthly/slides/slide_monthly_days.dart';
import 'package:birrawrapped/screens/wrapped/monthly/slides/slide_monthly_evolution.dart';
import 'package:birrawrapped/screens/wrapped/monthly/slides/slide_monthly_final.dart';
import 'package:birrawrapped/screens/wrapped/monthly/slides/slide_monthly_hours.dart';
import 'package:birrawrapped/screens/wrapped/monthly/slides/slide_monthly_intro.dart';
import 'package:birrawrapped/screens/wrapped/monthly/slides/slide_monthly_total.dart';
import 'package:birrawrapped/screens/wrapped/monthly/slides/slide_monthly_types.dart';
import 'package:birrawrapped/screens/wrapped/monthly/slides/slide_monthly_weekdays.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MonthlyWrappedScreen extends StatefulWidget {
  const MonthlyWrappedScreen({Key? key}) : super(key: key);

  @override
  _MonthlyWrappedScreenState createState() => _MonthlyWrappedScreenState();
}

class _MonthlyWrappedScreenState extends State<MonthlyWrappedScreen>
    with TickerProviderStateMixin {
  int _currentSlide = 0;
  MonthlyWrappedData? _data;
  List<Widget> _slides = [];
  bool _isLoading = true;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeInOut,
    );
    _loadData();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final userId = context.read<UserProvider>().getUserId();
    final service = context.read<WrappedService>();

    MonthlyWrappedData? data;
    if (userId != null) {
      // Per provar sense esperar al dia 1: month: '2026-11'
      data = await service.getMonthlyWrappedData(userId);
    }

    if (!mounted) return;
    setState(() {
      _data = data;
      if (data != null && data.hasData) _slides = _buildSlides(data);
      _isLoading = false;
    });
    _animController.forward();
  }

  void _nextSlide() {
    if (_currentSlide < _slides.length - 1) {
      _animController.reverse().then((_) {
        if (!mounted) return;
        setState(() => _currentSlide++);
        _animController.forward();
      });
    }
  }

  void _prevSlide() {
    if (_currentSlide > 0) {
      _animController.reverse().then((_) {
        if (!mounted) return;
        setState(() => _currentSlide--);
        _animController.forward();
      });
    }
  }

  List<Widget> _buildSlides(MonthlyWrappedData d) => [
        SlideMonthlyIntro(period: d.period, onStart: _nextSlide),
        SlideMonthlyTotal(data: d),
        SlideMonthlyDays(data: d),
        SlideMonthlyWeekdays(data: d),
        SlideMonthlyHours(data: d),
        SlideMonthlyTypes(data: d),
        SlideMonthlyEvolution(data: d),
        SlideMonthlyComparison(data: d),
        SlideMonthlyFinal(onClose: () => Navigator.pop(context)),
      ];

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Color(0xFFB5884C)),
              SizedBox(height: 16),
              Text(
                'Preparant el teu resum mensual... 🍺',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Kameron',
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_data == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            'No s\'han pogut carregar les dades.',
            style: TextStyle(color: Colors.white70, fontFamily: 'Kameron'),
          ),
        ),
      );
    }

    if (!_data!.hasData) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'No hi ha birres registrades a ${_data!.period.monthName}.',
                style: const TextStyle(
                  color: Colors.white70,
                  fontFamily: 'Kameron',
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Tornar',
                  style: TextStyle(color: Color(0xFFB5884C)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTapUp: (details) {
          final screenWidth = MediaQuery.of(context).size.width;
          if (details.globalPosition.dx > screenWidth / 2) {
            _nextSlide();
          } else {
            _prevSlide();
          }
        },
        child: Stack(
          children: [
            FadeTransition(
              opacity: _fadeAnim,
              child: _slides[_currentSlide],
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 16,
              right: 16,
              child: Row(
                children: List.generate(
                  _slides.length,
                  (index) => Expanded(
                    child: Container(
                      height: 3,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: index <= _currentSlide
                            ? Colors.white
                            : Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
