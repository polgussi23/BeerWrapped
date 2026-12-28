import 'package:birrawrapped/models/login_response.dart';
import 'package:birrawrapped/models/register_response.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/api_client.dart';

class UserProvider extends ChangeNotifier {
  final _storage = FlutterSecureStorage();
  int? _userId;
  String? _username;
  String? _email;
  String? _emailVerified;
  DateTime? _startDay;
  DateTime? _birthDate;
  String? _pendingGroupCode;

  String? _accessToken;
  String? _refreshToken;

  bool isLogged() {
    if (_accessToken == null) {
      return false;
    } else {
      return true;
    }
  }

  int? getUserId() {
    return _userId;
  }

  String? getRefreshToken() {
    return _refreshToken;
  }

  String? getUsername() {
    return _username;
  }

  String? getEmail() {
    return _email;
  }

  bool? isEmailVerified() {
    print("_emailVerified=$_emailVerified");

    if (_emailVerified == "YES")
      return true;
    else
      return false;
  }

  DateTime? getStartDay() {
    return _startDay;
  }

  DateTime? getBirthDate() {
    return _birthDate;
  }

  /// L'app s'hi subscriu per portar l'usuari al login
  VoidCallback? onSessionExpired;

  String? get pendingGroupCode => _pendingGroupCode;

  /// Retorna la invitació pendent i l'esborra, perquè només s'obri una vegada
  String? takePendingGroupCode() {
    final code = _pendingGroupCode;
    _pendingGroupCode = null;
    notifyListeners();
    return code;
  }

  void setPendingGroupCode(String? code) {
    _pendingGroupCode = code;
    notifyListeners();
  }

  Future<void> setEmailVerified() async {
    final prefs = await SharedPreferences.getInstance();
    _emailVerified = 'YES';
    prefs.setString('emailVerified', 'YES');
  }

  Future<void> setEmail(String email) async {
    _email = email;
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('email', email);
    notifyListeners();
  }

  Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();

    _userId = prefs.getInt('userId');
    _username = prefs.getString('username');
    _email = prefs.getString('email');
    _emailVerified = prefs.getString('emailVerified');

    try {
      final dateStr = prefs.getString('startDay');
      if (dateStr != null && dateStr.isNotEmpty) {
        _startDay = DateFormat('yyyy-MM-dd', 'ca').parse(dateStr);
      }
    } catch (e) {
      print("Error llegint la data: $e");
      _startDay = null; // En cas d'error, el deixem buit per no bloquejar l'app
    }

    try {
      final dateStr = prefs.getString('birthDate');
      if (dateStr != null && dateStr.isNotEmpty) {
        _birthDate = DateFormat('yyyy-MM-dd', 'ca').parse(dateStr);
      }
    } catch (e) {
      print("Error llegint la data de neixament: $e");
      _birthDate =
          null; // En cas d'error, el deixem buit per no bloquejar l'app
    }

    //_accessToken = prefs.getString('accessToken');
    _accessToken = await _storage.read(key: 'accessToken');
    _refreshToken = await _storage.read(key: 'refreshToken');

    ApiClient().configure(
      accessToken: _accessToken,
      refreshToken: _refreshToken,
      onRefreshed: _handleTokensRefreshed, // Li passem la funció de dalt
      onExpired: _handleSessionExpired, // Li passem la funció de logout
    );

    notifyListeners();
  }

  Future<void> setSessionFromLoginResponse(LoginResponse r) async {
    final prefs = await SharedPreferences.getInstance();
    _userId = r.userId;
    _username = r.username;
    _email = r.email;
    _emailVerified = r.emailVerified;
    try {
      final dateStr = r.startDay;
      if (dateStr != null && dateStr.isNotEmpty) {
        _startDay = DateFormat('yyyy-MM-dd', 'ca').parse(dateStr);
      }
    } catch (e) {
      print("Error llegint la data: $e");
      _startDay = null; // En cas d'error, el deixem buit per no bloquejar l'app
    }

    try {
      final dateStr = r.birthDate;
      if (dateStr != null && dateStr.isNotEmpty) {
        _birthDate = DateFormat('yyyy-MM-dd', 'ca').parse(dateStr);
      }
    } catch (e) {
      print("Error llegint la data de neixament: $e");
      _birthDate =
          null; // En cas d'error, el deixem buit per no bloquejar l'app
    }

    _accessToken = r.accessToken;
    _refreshToken = r.refreshToken;

    prefs.setInt('userId', r.userId);
    prefs.setString('username', r.username);
    prefs.setString('email', r.email);
    prefs.setString('emailVerified', r.emailVerified);
    prefs.setString('startDay', r.startDay ?? '');
    prefs.setString('birthDate', r.birthDate ?? '');

    await _storage.write(key: 'accessToken', value: r.accessToken);
    await _storage.write(key: 'refreshToken', value: r.refreshToken);

    ApiClient().configure(
      accessToken: r.accessToken,
      refreshToken: r.refreshToken,
      onRefreshed: _handleTokensRefreshed,
      onExpired: _handleSessionExpired,
    );
  }

  void setStartDay(DateTime startDay) async {
    _startDay = startDay;

    final prefs = await SharedPreferences.getInstance();
    prefs.setString(
        'startDay', DateFormat('yyyy-MM-dd', 'ca').format(startDay));
  }

  Future<void> setSessionFromRegisterResponse(RegisterResponse r) async {
    final prefs = await SharedPreferences.getInstance();
    _userId = r.userId;
    _username = r.username;
    _email = r.email;
    _emailVerified = "NO";

    _birthDate = DateFormat("yyyy-MM-dd").parse(r.birthDate);

    _accessToken = r.accessToken;
    _refreshToken = r.refreshToken;

    prefs.setInt('userId', r.userId);
    prefs.setString('username', r.username);
    prefs.setString('email', r.email);
    prefs.setString('emailVerified', 'NO');

    await _storage.write(key: 'accessToken', value: r.accessToken);
    await _storage.write(key: 'refreshToken', value: r.refreshToken);

    ApiClient().configure(
      accessToken: r.accessToken,
      refreshToken: r.refreshToken,
      onRefreshed: _handleTokensRefreshed,
      onExpired: _handleSessionExpired,
    );
  }

  Future<void> setSession(
      int id,
      String username,
      String email,
      String emailVerified,
      DateTime startDay,
      DateTime birthDate,
      String access,
      String refresh) async {
    final prefs = await SharedPreferences.getInstance();

    _userId = id;
    _username = username;
    _email = email;
    _emailVerified = emailVerified;
    _startDay = startDay;
    _birthDate = birthDate;
    _accessToken = access;
    _refreshToken = refresh;

    prefs.setInt('userId', id);
    prefs.setString('username', username);
    prefs.setString('email', email);
    prefs.setString('emailVerified', emailVerified);
    prefs.setString('startDay', startDay.toString());
    prefs.setString('birthDate', birthDate.toString());

    await _storage.write(key: 'accessToken', value: access);
    await _storage.write(key: 'refreshToken', value: refresh);
  }

  void _handleTokensRefreshed(String newAccess, String newRefresh) {
    _accessToken = newAccess;
    _refreshToken = newRefresh;

    // Guardem al disc silenciosament
    _storage.write(key: 'accessToken', value: newAccess);
    _storage.write(key: 'refreshToken', value: newRefresh);

    // No cal fer notifyListeners() perquè la UI no canvia, només la sessió interna
    print(
        "Tokens actualitzats i guardats al disc correctament via UserProvider");
  }

  // Aquesta funció s'executa si el refresh falla (el refresh token ha caducat)
  void _handleSessionExpired() {
    logout();
    onSessionExpired?.call();
  }

  Future<void> logout() async {
    // Primer la memòria, perquè ningú faci servir la sessió mentre s'esborra
    _userId = null;
    _username = null;
    _email = null;
    _emailVerified = null;
    _startDay = null;
    _birthDate = null;
    _accessToken = null;
    _refreshToken = null;
    ApiClient().configure(); // sense tokens

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await _storage.deleteAll();
  }
}
