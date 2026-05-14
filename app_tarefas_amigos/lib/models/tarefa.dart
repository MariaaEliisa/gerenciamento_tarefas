import 'usuario.dart';

enum StatusTarefa { pendente, emAndamento, concluida }

StatusTarefa statusTarefaFromApi(String? raw) {
  switch (raw) {
    case 'EM_ANDAMENTO':
      return StatusTarefa.emAndamento;
    case 'CONCLUIDA':
      return StatusTarefa.concluida;
    case 'PENDENTE':
    default:
      return StatusTarefa.pendente;
  }
}

String statusTarefaToApi(StatusTarefa s) {
  switch (s) {
    case StatusTarefa.emAndamento:
      return 'EM_ANDAMENTO';
    case StatusTarefa.concluida:
      return 'CONCLUIDA';
    case StatusTarefa.pendente:
      return 'PENDENTE';
  }
}

class Tarefa {
  const Tarefa({
    required this.id,
    required this.titulo,
    this.descricao,
    required this.status,
    required this.proprietario,
    this.criadaEm,
  });

  final int id;
  final String titulo;
  final String? descricao;
  final StatusTarefa status;
  final Usuario proprietario;
  final String? criadaEm;

  factory Tarefa.fromJson(Map<String, dynamic> json) {
    return Tarefa(
      id: (json['id'] as num).toInt(),
      titulo: json['titulo'] as String? ?? '',
      descricao: json['descricao'] as String?,
      status: statusTarefaFromApi(json['status'] as String?),
      proprietario: Usuario.fromJson(json['proprietario'] as Map<String, dynamic>),
      criadaEm: json['criadaEm'] as String?,
    );
  }
}
