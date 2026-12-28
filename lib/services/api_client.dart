// services/api_client.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart'; // Si fas servir dotenv
import 'dart:io';
import 'package:birrawrapped/services/api_exception.dart';
import 'package:http_parser/http_parser.dart';

class ApiClient {
  // Singleton: Perquè sigui la mateixa instància a tot arreu
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  static const Duration TIMEOUT_DURATION = Duration(seconds: 8);

  // Variables internes
  String? _accessToken;
  String? _refreshToken;
  Future<bool>? _refreshing;
  final String _baseUrl = dotenv.env['API_URL'] ?? 'http://217.160.2.122:3100';

  Function(String newAccess, String newRefresh)? onTokensRefreshed;
  Function()? onSessionExpired;

  bool get hasSession => _accessToken != null;

  //Configurem els tokens i els callbacks
  void configure(
      {String? accessToken,
      String? refreshToken,
      Function(String, String)? onRefreshed,
      Function()? onExpired}) {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    if (onRefreshed != null) onTokensRefreshed = onRefreshed;
    if (onExpired != null) onSessionExpired = onExpired;
  }

  // --- Generador de Headers automàtic ---
  Map<String, String> get _headers {
    return {
      'Content-Type': 'application/json',
      if (_accessToken != null) 'Authorization': 'Bearer $_accessToken',
    };
  }

  // --- Mètodes Genèrics (GET, POST, PUT, DELETE) ---

  // GET
  Future<dynamic> get(String endpoint, {Map<String, String>? queryParams}) {
    // Construeix la URI amb els query params si n'hi ha
    final uri = Uri.parse('$_baseUrl$endpoint').replace(
      queryParameters: queryParams,
    );
    return _send(
        () => http.get(uri, headers: _headers).timeout(TIMEOUT_DURATION));
  }

  // POST
  Future<dynamic> post(String endpoint, Map<String, dynamic> body) {
    final uri = Uri.parse('$_baseUrl$endpoint');
    return _send(() => http
        .post(uri, headers: _headers, body: jsonEncode(body))
        .timeout(TIMEOUT_DURATION));
  }

  // PUT
  Future<dynamic> put(String endpoint, Map<String, dynamic> body) {
    final uri = Uri.parse('$_baseUrl$endpoint');
    return _send(() => http
        .put(uri, headers: _headers, body: jsonEncode(body))
        .timeout(TIMEOUT_DURATION));
  }

  // DELETE
  Future<dynamic> delete(String endpoint, Map<String, dynamic> body) {
    final uri = Uri.parse('$_baseUrl$endpoint');
    return _send(() => http
        .delete(uri, headers: _headers, body: jsonEncode(body))
        .timeout(TIMEOUT_DURATION));
  }

  // PUT amb un fitxer
  Future<dynamic> putFile(String endpoint, File file, String fieldName) {
    final uri = Uri.parse('$_baseUrl$endpoint');

    // Detectem el mimetype manualment segons l'extensió
    final ext = file.path.split('.').last.toLowerCase();
    final mimeType = switch (ext) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };

    return _send(() async {
      final request = http.MultipartRequest('PUT', uri);

      request.headers['Authorization'] = 'Bearer $_accessToken';

      request.files.add(
        await http.MultipartFile.fromPath(
          fieldName,
          file.path,
          contentType:
              MediaType.parse(mimeType), // <-- especifiquem el contentType
        ),
      );

      return http.Response.fromStream(await request.send());
    });
  }

  /// Envia la petició i, si el token ha caducat, el renova i la repeteix UNA
  /// sola vegada. Si torna a fallar és que realment no tenim permisos.
  Future<dynamic> _send(Future<http.Response> Function() request) async {
    var response = await request();

    if (response.statusCode == 401 || response.statusCode == 403) {
      if (await _tryRefreshToken()) {
        print("Token renovat. Reintentant petició...");
        response = await request();
      }
    }

    return _processResponse(response);
  }

  // Si diverses peticions fallen alhora, comparteixen la mateixa renovació
  Future<bool> _tryRefreshToken() =>
      _refreshing ??= _refreshTokens().whenComplete(() => _refreshing = null);

  Future<bool> _refreshTokens() async {
    if (_refreshToken == null) return false;

    try {
      final uri = Uri.parse('$_baseUrl/api/auth/refresh-token');
      // Normalment el refresh token s'envia al body o com a header, ajusta segons la teva API
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_refreshToken'
        },
        //body: jsonEncode({'refreshToken': _refreshToken}),
      ).timeout(TIMEOUT_DURATION);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final newAccess =
            data['accessToken']; // Ajusta les claus segons el teu JSON
        final newRefresh =
            data['refreshToken']; // A vegades el refresh també canvia

        // 1. Actualitzem memòria de l'ApiClient
        _accessToken = newAccess;
        _refreshToken = newRefresh ??
            _refreshToken; // Si no en torna un de nou, mantenim el vell

        // 2. Avisem al UserProvider perquè ho guardi al disc
        if (onTokensRefreshed != null && newAccess != null) {
          onTokensRefreshed!(newAccess, _refreshToken!);
        }
        return true;
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        // El refresh token ha caducat o s'ha revocat: fem logout
        if (onSessionExpired != null) onSessionExpired!();
        return false;
      } else {
        // Error puntual del servidor: no tanquem la sessió
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  // Helper per gestionar errors comuns
  dynamic _processResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      // Petita millora: a vegades la API torna buit i jsonDecode peta
      if (response.body.isEmpty) return {};
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      throw ApiException(401, 'Sessió caducada (401) - No s\'ha pogut renovar');
    } else if (response.statusCode == 403) {
      throw ApiException(403, 'No tens permisos (403)');
    } else {
      throw ApiException(response.statusCode,
          'Error API: ${response.statusCode} ${response.body}');
    }
  }
}
