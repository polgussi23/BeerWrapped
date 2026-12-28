// services/wrapped_service.dart
import 'package:birrawrapped/models/monthly_wrapped_data.dart';
import 'package:birrawrapped/services/api_client.dart';
import 'package:flutter/material.dart';

class WrappedService extends ChangeNotifier {
  final _client = ApiClient();

  bool _monthly = false;
  bool get monthly => _monthly;

  Future<({bool show, String? type, bool monthly})> getWrappedStatus(
      int userId) async {
    try {
      final data = await _client.get('/api/users/$userId/wrapped-status');
      final show = data['show'] as bool? ?? false;
      final type = data['type'] as String?;
      final monthly = data['monthly'] as bool? ?? false;

      _setMonthly(monthly);
      return (show: show, type: type, monthly: monthly);
    } catch (e) {
      // Sense xarxa: no mostrem el banner, però l'app continua funcionant
      print('⚠️ No s\'ha pogut comprovar l\'estat del wrapped: $e');
      return (show: false, type: null, monthly: false);
    }
  }

  void _setMonthly(bool value) {
    if (_monthly == value) return;
    _monthly = value;
  }

  Future<MonthlyWrappedData?> getMonthlyWrappedData(int userId) async {
    try {
      final data = await _client.get('/api/users/$userId/wrapped-month');
      final wrapped = data['wrapped'] as Map<String, dynamic>;
      return MonthlyWrappedData.fromJson(wrapped);
    } catch (e) {
      print('Error carregant wrapped data: $e');
      return null;
    }
  }

  Future<void> markWrappedAsSeen(int userId) async {
    await _client.put('/api/users/$userId/wrapped-seen', {});
  }

  Future<bool> checkAndShowWrapped(BuildContext context, int? userId) async {
    if (userId == null) return false;

    final status = await getWrappedStatus(userId);
    if (!status.show) return false;

    if (status.type == 'banner') return true;

    if (status.type == 'popup') {
      if (!context.mounted) return false;

      final wantsToSee = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFFEDE4D3),
          title: const Text(
            'El teu BirraWrapped és aquí! 🍺',
            style: TextStyle(
              fontFamily: 'Kameron',
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Ha passat un any! Vols veure el resum de totes les teves birres?',
            style: TextStyle(fontFamily: 'Kameron'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Més tard',
                  style: TextStyle(color: Colors.black54)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                'Veure\'l ara! 🍻',
                style: TextStyle(
                  color: Color(0xFFB5884C),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );

      if (wantsToSee == true && context.mounted) {
        await markWrappedAsSeen(userId);
        Navigator.pushNamed(context, '/wrapped');
        return false;
      }

      return true;
    }

    return false;
  }
}
