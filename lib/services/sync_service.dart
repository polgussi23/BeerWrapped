// services/sync_service.dart
import 'package:birrawrapped/services/api_client.dart';
import 'package:birrawrapped/services/api_exception.dart';
import 'package:birrawrapped/services/beers_service.dart';
import 'package:birrawrapped/services/local_database.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  final _localDb = LocalDatabase();
  final _beersService = BeersService();
  Future<bool>? _running;
  bool _runAgain = false;

  /// Crida això una sola vegada al main.dart per escoltar canvis de xarxa.
  void startListening() {
    Connectivity().onConnectivityChanged.listen((results) {
      final hasConnection = results.any((r) => r != ConnectivityResult.none);
      if (hasConnection) syncPending();
    });
  }

  /// Intenta enviar totes les birres pendents de l'usuari actual.
  /// Es pot cridar manualment (p.ex. a l'inici de l'app) o automàticament.
  /// Si ja n'hi ha una en marxa, s'hi afegeix i torna a mirar els pendents.
  Future<bool> syncPending() {
    if (_running != null) {
      _runAgain = true;
      return _running!;
    }
    return _running = _run();
  }

  Future<bool> _run() async {
    try {
      bool allSynced;
      do {
        _runAgain = false;
        allSynced = await _syncOnce();
      } while (_runAgain);
      return allSynced;
    } catch (e) {
      print('Error sincronitzant les birres: $e');
      return false;
    } finally {
      _running = null;
    }
  }

  Future<bool> _syncOnce() async {
    // Només les birres de l'usuari actual: si en queden d'un altre compte,
    // s'enviaran quan torni a iniciar sessió.
    final userId = (await SharedPreferences.getInstance()).getInt('userId');
    if (userId == null || !ApiClient().hasSession) return false;

    final pending = await _localDb.getPendingBeers(userId.toString());
    if (pending.isEmpty) return true; // no hi havia res pendent = tot ok

    bool allSynced = true;
    Set<String>? alreadyOnServer;

    for (final beer in pending) {
      try {
        // Un intent anterior pot haver arribat al servidor encara que no
        // en rebéssim la resposta: ho comprovem per no duplicar la birra.
        if (beer['attempted'] == 1) {
          alreadyOnServer ??= await _fetchServerMoments(
            userId.toString(),
            pending.where((b) => b['attempted'] == 1),
          );
          if (alreadyOnServer.contains(_moment(beer['date'], beer['time']))) {
            await _localDb.markAsSynced(beer['local_id']);
            continue;
          }
        } else {
          await _localDb.markAsAttempted(beer['local_id']);
        }

        await _beersService.postBeerToUser(
          beer['user_id'],
          beer['beer_id'],
          beer['date'],
          beer['time'],
          beer['day_of_week'],
        );
        await _localDb.markAsSynced(beer['local_id']);
      } on ApiException catch (e) {
        if (e.statusCode == 401 || e.statusCode == 403) return false;
        // El servidor ha rebutjat aquesta birra: que no bloquegi les altres
        print('No s\'ha pogut pujar la birra ${beer['local_id']}: $e');
        allSynced = false;
      } catch (e) {
        return false; // xarxa fallida
      }
    }

    return allSynced;
  }

  /// Moments (data i hora amb segons) de les birres que ja té el servidor,
  /// des de la més antiga de les que cal comprovar.
  Future<Set<String>> _fetchServerMoments(
    String userId,
    Iterable<Map<String, dynamic>> beers,
  ) async {
    final from = beers
        .map((b) => _normalizeDate(b['date']))
        .reduce((a, b) => a.compareTo(b) <= 0 ? a : b);
    final history = await _beersService.getLast7DaysUserBeers(userId, from);
    return history.map((b) => _moment(b['date'], b['time'])).toSet();
  }

  // L'app desa "2026-7-6 9:5:3" i el servidor retorna "2026-07-06 09:05:03"
  static String _moment(String date, String time) =>
      '${_normalizeDate(date)} ${_pad(time.split('.').first, ':')}';

  static String _normalizeDate(String date) => _pad(date, '-');

  static String _pad(String value, String separator) => value
      .split(separator)
      .map((part) => part.padLeft(2, '0'))
      .join(separator);
}
