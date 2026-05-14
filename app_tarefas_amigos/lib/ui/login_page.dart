import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/api_config.dart';
import '../models/usuario.dart';
import '../services/api_exception.dart';
import '../state/app_state.dart';
import 'cadastro_usuario_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String? _erroLista;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Tarefas entre amigos')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Suba a API (`mvn spring-boot:run` na pasta api-tarefas-amigos), escolha a URL deste dispositivo e selecione seu usuário.',
            style: TextStyle(fontSize: 15),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                label: const Text('URL emulador Android'),
                onPressed: () => app.setBaseUrl(ApiConfig.emuladorAndroid),
              ),
              ActionChip(
                label: const Text('URL localhost'),
                onPressed: () => app.setBaseUrl(ApiConfig.localhost),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: app.baseUrl,
            decoration: const InputDecoration(
              labelText: 'URL base da API',
              border: OutlineInputBorder(),
              helperText: 'Celular físico: http://IP-DO-PC:8080',
            ),
            onChanged: app.setBaseUrl,
          ),
          const SizedBox(height: 20),
          if (_erroLista != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_erroLista!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          _ListaUsuariosLogin(
            key: ValueKey(app.baseUrl),
            onErro: (m) => setState(() => _erroLista = m),
            onEscolher: (u) {
              if (u.id != null) app.definirUsuario(u);
            },
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () async {
              await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => const CadastroUsuarioPage()),
              );
              if (mounted) setState(() {});
            },
            icon: const Icon(Icons.person_add),
            label: const Text('Cadastrar novo usuário'),
          ),
        ],
      ),
    );
  }
}

class _ListaUsuariosLogin extends StatefulWidget {
  const _ListaUsuariosLogin({super.key, required this.onEscolher, required this.onErro});

  final void Function(Usuario u) onEscolher;
  final void Function(String?) onErro;

  @override
  State<_ListaUsuariosLogin> createState() => _ListaUsuariosLoginState();
}

class _ListaUsuariosLoginState extends State<_ListaUsuariosLogin> {
  List<Usuario>? _lista;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final app = context.read<AppState>();
    widget.onErro(null);
    setState(() => _loading = true);
    try {
      final u = await app.api.listarUsuarios();
      if (mounted) setState(() => _lista = u);
    } on ApiException catch (e) {
      widget.onErro(e.message);
    } catch (e) {
      widget.onErro('$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()));
    }
    final lista = _lista ?? [];
    if (lista.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Nenhum usuário na API. Cadastre um usuário.'),
          TextButton(onPressed: _refresh, child: const Text('Atualizar lista')),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(child: Text('Quem está usando o app:', style: TextStyle(fontWeight: FontWeight.w600))),
            IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh), tooltip: 'Atualizar'),
          ],
        ),
        const SizedBox(height: 8),
        ...lista.map(
          (u) => Card(
            child: ListTile(
              title: Text(u.nome),
              subtitle: Text(u.email),
              trailing: const Icon(Icons.chevron_right),
              onTap: u.id == null ? null : () => widget.onEscolher(u),
            ),
          ),
        ),
      ],
    );
  }
}
