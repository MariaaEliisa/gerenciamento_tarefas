import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/tarefa.dart';
import '../models/usuario.dart';
import '../services/api_exception.dart';
import '../state/app_state.dart';

class TarefaDetalhePage extends StatefulWidget {
  const TarefaDetalhePage({super.key, required this.tarefaId, required this.usuarioId});

  final int tarefaId;
  final int usuarioId;

  @override
  State<TarefaDetalhePage> createState() => _TarefaDetalhePageState();
}

class _TarefaDetalhePageState extends State<TarefaDetalhePage> {
  Tarefa? _t;
  List<Usuario>? _amigos;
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
      final t = await app.api.buscarTarefa(widget.tarefaId, widget.usuarioId);
      final amigos = await app.api.listarAmigos(widget.usuarioId);
      if (mounted) {
        setState(() {
          _t = t;
          _amigos = amigos;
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

  Future<void> _mudarStatus(StatusTarefa s) async {
    final app = context.read<AppState>();
    try {
      final t = await app.api.atualizarStatus(
        tarefaId: widget.tarefaId,
        usuarioId: widget.usuarioId,
        status: s,
      );
      if (mounted) setState(() => _t = t);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Status atualizado')));
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _compartilhar() async {
    final t = _t;
    final amigos = _amigos;
    if (t == null || amigos == null) return;
    final dono = t.proprietario.id == widget.usuarioId;
    if (!dono) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Só o dono pode compartilhar.')));
      return;
    }
    final opcoes = amigos.where((a) => a.id != t.proprietario.id).toList();
    if (opcoes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Você precisa ter amigos aceitos para compartilhar.')),
      );
      return;
    }
    Usuario? escolhido = opcoes.first;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Compartilhar com'),
          content: StatefulBuilder(
            builder: (context, setLocal) {
              return DropdownButtonFormField<Usuario>(
                initialValue: escolhido,
                decoration: const InputDecoration(labelText: 'Amigo'),
                items: opcoes
                    .map(
                      (a) => DropdownMenuItem(
                        value: a,
                        child: Text('${a.nome} (${a.email})'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setLocal(() => escolhido = v),
              );
            },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Compartilhar')),
          ],
        );
      },
    );
    if (ok != true || escolhido?.id == null) return;
    final app = context.read<AppState>();
    final donoId = t.proprietario.id;
    final amigoId = escolhido!.id;
    if (donoId == null || amigoId == null) return;
    try {
      await app.api.compartilharTarefa(
        tarefaId: widget.tarefaId,
        proprietarioId: donoId,
        amigoId: amigoId,
      );
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Compartilhado com sucesso')));
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tarefa')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _erro != null
              ? Center(child: Padding(padding: const EdgeInsets.all(20), child: Text(_erro!)))
              : _buildDetalhe(),
    );
  }

  Widget _buildDetalhe() {
    final t = _t!;
    final dono = t.proprietario.id == widget.usuarioId;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(t.titulo, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text('Dono: ${t.proprietario.nome}'),
        if (t.descricao != null && t.descricao!.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(t.descricao!, style: Theme.of(context).textTheme.bodyLarge),
        ],
        const SizedBox(height: 24),
        Text('Status', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Pendente'),
              selected: t.status == StatusTarefa.pendente,
              onSelected: (_) => _mudarStatus(StatusTarefa.pendente),
            ),
            ChoiceChip(
              label: const Text('Em andamento'),
              selected: t.status == StatusTarefa.emAndamento,
              onSelected: (_) => _mudarStatus(StatusTarefa.emAndamento),
            ),
            ChoiceChip(
              label: const Text('Concluída'),
              selected: t.status == StatusTarefa.concluida,
              onSelected: (_) => _mudarStatus(StatusTarefa.concluida),
            ),
          ],
        ),
        if (dono) ...[
          const SizedBox(height: 32),
          FilledButton.tonalIcon(
            onPressed: _compartilhar,
            icon: const Icon(Icons.share),
            label: const Text('Compartilhar com amigo'),
          ),
        ],
      ],
    );
  }
}
