import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import 'amigos_tab.dart';
import 'pendentes_tab.dart';
import 'tarefas_tab.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final u = app.usuario!;

    final tabs = [
      TarefasTab(usuarioId: u.id!),
      PendentesTab(usuarioId: u.id!),
      AmigosTab(usuarioId: u.id!),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(u.nome),
        actions: [
          IconButton(
            tooltip: 'Sair',
            onPressed: () => context.read<AppState>().sair(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: tabs[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.task_alt), label: 'Tarefas'),
          NavigationDestination(icon: Icon(Icons.mail_outline), label: 'Pedidos'),
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'Amigos'),
        ],
      ),
    );
  }
}
