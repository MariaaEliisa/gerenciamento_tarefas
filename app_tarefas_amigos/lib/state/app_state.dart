import 'package:flutter/foundation.dart';

import '../config/api_config.dart';
import '../models/usuario.dart';
import '../services/api_service.dart';

class AppState extends ChangeNotifier {
  String _baseUrl = ApiConfig.emuladorAndroid;
  Usuario? _usuario;

  String get baseUrl => _baseUrl;
  Usuario? get usuario => _usuario;

  ApiService get api => ApiService(_baseUrl);

  void setBaseUrl(String url) {
    final t = url.trim();
    if (t.isEmpty) return;
    _baseUrl = t.endsWith('/') ? t.substring(0, t.length - 1) : t;
    notifyListeners();
  }

  void definirUsuario(Usuario? u) {
    _usuario = u;
    notifyListeners();
  }

  void sair() {
    _usuario = null;
    notifyListeners();
  }
}
