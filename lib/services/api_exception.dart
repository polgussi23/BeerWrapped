/// El servidor ha respost, però amb un error. Si no hi ha hagut resposta
/// (sense xarxa, timeout...) es llança una altra excepció, no aquesta.
class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'Exception: $message';
}
