import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/amizade.dart';
import '../models/tarefa.dart';
import '../models/usuario.dart';
import 'api_exception.dart';

class ApiService {
  ApiService(String baseUrl) {
    _base = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
  }

  late final String _base;

  Uri _u(String path, [Map<String, String>? query]) {
    return Uri.parse('$_base$path').replace(queryParameters: query);
  }

  Future<void> _throwIfNotOk(http.Response r) async {
    if (r.statusCode >= 200 && r.statusCode < 300) return;
    String body = r.body;
    try {
      final j = jsonDecode(body);
      if (j is Map && j['message'] != null) body = j['message'].toString();
    } catch (_) {}
    throw ApiException(body.isEmpty ? 'Erro HTTP ${r.statusCode}' : body, statusCode: r.statusCode);
  }

  Future<List<Usuario>> listarUsuarios() async {
    final r = await http.get(_u('/usuarios'));
    await _throwIfNotOk(r);
    final list = jsonDecode(utf8.decode(r.bodyBytes)) as List<dynamic>;
    return list.map((e) => Usuario.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Usuario> cadastrarUsuario(Usuario u) async {
    final r = await http.post(
      _u('/usuarios'),
      headers: {'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode(u.toJson()),
    );
    await _throwIfNotOk(r);
    return Usuario.fromJson(jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>);
  }

  Future<List<Tarefa>> tarefasVisiveisParaUsuario(int usuarioId) async {
    final r = await http.get(_u('/tarefas/usuario/$usuarioId'));
    await _throwIfNotOk(r);
    final list = jsonDecode(utf8.decode(r.bodyBytes)) as List<dynamic>;
    return list.map((e) => Tarefa.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Tarefa> criarTarefa({
    required int proprietarioId,
    required String titulo,
    String? descricao,
  }) async {
    final body = <String, dynamic>{
      'titulo': titulo,
      'proprietario': {'id': proprietarioId},
      if (descricao != null && descricao.isNotEmpty) 'descricao': descricao,
    };
    final r = await http.post(
      _u('/tarefas'),
      headers: {'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode(body),
    );
    await _throwIfNotOk(r);
    return Tarefa.fromJson(jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>);
  }

  Future<Tarefa> buscarTarefa(int tarefaId, int usuarioId) async {
    final r = await http.get(_u('/tarefas/$tarefaId', {'usuarioId': '$usuarioId'}));
    await _throwIfNotOk(r);
    return Tarefa.fromJson(jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>);
  }

  Future<Tarefa> atualizarStatus({
    required int tarefaId,
    required int usuarioId,
    required StatusTarefa status,
  }) async {
    final r = await http.patch(
      _u('/tarefas/$tarefaId/status'),
      headers: {'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode({
        'status': statusTarefaToApi(status),
        'usuarioId': usuarioId,
      }),
    );
    await _throwIfNotOk(r);
    return Tarefa.fromJson(jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>);
  }

  Future<void> compartilharTarefa({
    required int tarefaId,
    required int proprietarioId,
    required int amigoId,
  }) async {
    final r = await http.post(
      _u('/tarefas/$tarefaId/compartilhar'),
      headers: {'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode({'proprietarioId': proprietarioId, 'amigoId': amigoId}),
    );
    await _throwIfNotOk(r);
  }

  Future<List<Usuario>> listarAmigos(int usuarioId) async {
    final r = await http.get(_u('/amizades/amigos/usuario/$usuarioId'));
    await _throwIfNotOk(r);
    final list = jsonDecode(utf8.decode(r.bodyBytes)) as List<dynamic>;
    return list.map((e) => Usuario.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Amizade>> amizadesPendentesRecebidas(int destinatarioId) async {
    final r = await http.get(_u('/amizades/pendentes/usuario/$destinatarioId'));
    await _throwIfNotOk(r);
    final list = jsonDecode(utf8.decode(r.bodyBytes)) as List<dynamic>;
    return list.map((e) => Amizade.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Amizade> solicitarAmizade({required int solicitanteId, required int destinatarioId}) async {
    final r = await http.post(
      _u('/amizades'),
      headers: {'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode({'solicitanteId': solicitanteId, 'destinatarioId': destinatarioId}),
    );
    await _throwIfNotOk(r);
    return Amizade.fromJson(jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>);
  }

  Future<Amizade> aceitarAmizade({required int amizadeId, required int usuarioId}) async {
    final r = await http.put(
      _u('/amizades/$amizadeId/aceitar'),
      headers: {'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode({'usuarioId': usuarioId}),
    );
    await _throwIfNotOk(r);
    return Amizade.fromJson(jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>);
  }
}
