/// URL base da API Spring Boot.
///
/// - Emulador Android: `http://10.0.2.2:8080` (mapeia para localhost do PC).
/// - iOS Simulator / Chrome / Windows: `http://127.0.0.1:8080`.
/// - Celular físico na mesma rede: `http://<IP-do-PC>:8080`.
class ApiConfig {
  ApiConfig._();

  static const String emuladorAndroid = 'http://10.0.2.2:8080';
  static const String localhost = 'http://127.0.0.1:8080';
}
