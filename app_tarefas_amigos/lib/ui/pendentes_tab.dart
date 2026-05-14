import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/amizade.dart';
import '../services/api_exception.dart';
import '../state/app_state.dart';

class PendentesTab extends StatefulWidget {
  const PendentesTab({super.key, required this.usuarioId});

  final int usuarioId;

  @override
  State<PendentesTab> createState() => _PendentesTabState();
}

class _PendentesTabState extends State<PendentesTab> {
  List<Amizade>? _lista;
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
      final list = await app.api.amizadesPendentesRecebidas(widget.usuarioId);
      if (mounted) setState(() => _lista = list);
    } on ApiException catch (e) {
      if (mounted) setState(() => _erro = e.message);
    } catch (e) {
      if (mounted) setState(() => _erro = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _aceitar(Amizade a) async {
    final app = context.read<AppState>();
    try {
      await app.api.aceitarAmizade(amizadeId: a.id, usuarioId: widget.usuarioId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Amizade aceita')));
        _carregar();
      }
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _carregar,
      child: _body(),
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
    final lista = _lista ?? [];
    if (lista.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: const [
          SizedBox(height: 48),
          Text('Nenhum pedido de amizade pendente para você.'),
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: lista.length,
      itemBuilder: (context, i) {
        final a = lista[i];
        return Card(
          child: ListTile(
            title: Text(a.solicitante.nome),
            subtitle: Text('Quer ser seu amigo · ${a.solicitante.email}'),
            trailing: FilledButton(
              onPressed: () => _aceitar(a),
              child: const Text('Aceitar'),
            ),
          ),
        );
      },
    );
  }
}
