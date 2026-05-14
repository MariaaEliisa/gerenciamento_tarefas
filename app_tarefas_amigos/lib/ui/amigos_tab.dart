import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/usuario.dart';
import '../services/api_exception.dart';
import '../state/app_state.dart';

class AmigosTab extends StatefulWidget {
  const AmigosTab({super.key, required this.usuarioId});

  final int usuarioId;

  @override
  State<AmigosTab> createState() => _AmigosTabState();
}

class _AmigosTabState extends State<AmigosTab> {
  List<Usuario>? _amigos;
  List<Usuario>? _todos;
  String? _erro;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final app = context.read<AppState>();
    setState(() {
      _loading = true;
      _erro = null;
    });
    try {
      final amigos = await app.api.listarAmigos(widget.usuarioId);
      final todos = await app.api.listarUsuarios();
      if (mounted) {
        setState(() {
          _amigos = amigos;
          _todos = todos;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _erro = e.message);
    } catch (e) {
      if (mounted) setState(() => _erro = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _solicitar(Usuario destino) async {
    final app = context.read<AppState>();
    try {
      await app.api.solicitarAmizade(solicitanteId: widget.usuarioId, destinatarioId: destino.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Pedido enviado para ${destino.nome}')));
        _carregar();
      }
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _abrirSolicitar() async {
    final todos = _todos ?? [];
    final amigosIds = (_amigos ?? []).map((a) => a.id).whereType<int>().toSet();
    final candidatos = todos
        .where((u) => u.id != null && u.id != widget.usuarioId && !amigosIds.contains(u.id))
        .toList();
    if (candidatos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não há outros usuários para convidar.')),
      );
      return;
    }
    Usuario? alvo = candidatos.first;
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Solicitar amizade'),
          content: StatefulBuilder(
            builder: (context, setLocal) {
              return DropdownButtonFormField<Usuario>(
                initialValue: alvo,
                decoration: const InputDecoration(labelText: 'Usuário'),
                items: candidatos
                    .map((u) => DropdownMenuItem(value: u, child: Text('${u.nome} (${u.email})')))
                    .toList(),
                onChanged: (v) => setLocal(() => alvo = v),
              );
            },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                if (alvo?.id != null) _solicitar(alvo!);
              },
              child: const Text('Enviar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loading ? null : _abrirSolicitar,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Convidar'),
      ),
      body: RefreshIndicator(
        onRefresh: _carregar,
        child: _body(),
      ),
    );
  }

  Widget _body() {
    if (_loading) {
      return ListView(children: const [SizedBox(height: 120), Center(child: CircularProgressIndicator())]);
    }
    if (_erro != null) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(_erro!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          TextButton(onPressed: _carregar, child: const Text('Tentar novamente')),
        ],
      );
    }
    final amigos = _amigos ?? [];
    if (amigos.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
        children: const [
          Text('Você ainda não tem amigos aceitos. Use Convidar para enviar um pedido.'),
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
      itemCount: amigos.length,
      itemBuilder: (context, i) {
        final a = amigos[i];
        return Card(
          child: ListTile(
            title: Text(a.nome),
            subtitle: Text(a.email),
          ),
        );
      },
    );
  }
}
