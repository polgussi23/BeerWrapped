// screens/wrapped/monthly/slides/slide_monthly_final.dart
import 'package:flutter/material.dart';

class SlideMonthlyFinal extends StatelessWidget {
  final VoidCallback onClose;

  const SlideMonthlyFinal({Key? key, required this.onClose}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A0A00), Color(0xFF3D1F00)],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🍻', style: TextStyle(fontSize: 80)),
            const SizedBox(height: 24),
            const Text(
              'Fins el mes\nque ve!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Kameron',
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Segueix registrant\nles teves birres',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Kameron',
                fontSize: 18,
                color: Colors.white60,
              ),
            ),
            const SizedBox(height: 48),
            GestureDetector(
              onTap: onClose,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFB5884C),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  'Tancar',
                  style: TextStyle(
                    fontFamily: 'Kameron',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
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
