import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/tarefa.dart';
import '../services/api_exception.dart';
import '../state/app_state.dart';
import 'nova_tarefa_page.dart';
import 'tarefa_detalhe_page.dart';

class TarefasTab extends StatefulWidget {
  const TarefasTab({super.key, required this.usuarioId});

  final int usuarioId;

  @override
  State<TarefasTab> createState() => _TarefasTabState();
}

class _TarefasTabState extends State<TarefasTab> {
  List<Tarefa>? _lista;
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
      final t = await app.api.tarefasVisiveisParaUsuario(widget.usuarioId);
      if (mounted) setState(() => _lista = t);
    } on ApiException catch (e) {
      if (mounted) setState(() => _erro = e.message);
    } catch (e) {
      if (mounted) setState(() => _erro = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final ok = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => NovaTarefaPage(proprietarioId: widget.usuarioId)),
          );
          if (ok == true && mounted) _carregar();
        },
        child: const Icon(Icons.add),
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
    final lista = _lista ?? [];
    if (lista.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: const [
          SizedBox(height: 48),
          Text('Nenhuma tarefa visível. Crie uma com o botão +.'),
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
      itemCount: lista.length,
      itemBuilder: (context, i) {
        final t = lista[i];
        final dono = t.proprietario.id == widget.usuarioId;
        return Card(
          child: ListTile(
            title: Text(t.titulo),
            subtitle: Text(
              '${dono ? 'Você é o dono' : 'Compartilhada'} · ${_rotuloStatus(t.status)}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TarefaDetalhePage(tarefaId: t.id, usuarioId: widget.usuarioId),
                ),
              );
              if (mounted) _carregar();
            },
          ),
        );
      },
    );
  }

  String _rotuloStatus(StatusTarefa s) {
    switch (s) {
      case StatusTarefa.pendente:
        return 'Pendente';
      case StatusTarefa.emAndamento:
        return 'Em andamento';
      case StatusTarefa.concluida:
        return 'Concluída';
    }
  }
}
