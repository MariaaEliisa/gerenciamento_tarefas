import 'usuario.dart';

enum StatusAmizade { pendente, aceita, recusada }

StatusAmizade statusAmizadeFromApi(String? raw) {
  switch (raw) {
    case 'ACEITA':
      return StatusAmizade.aceita;
    case 'RECUSADA':
      return StatusAmizade.recusada;
    case 'PENDENTE':
    default:
      return StatusAmizade.pendente;
  }
}

class Amizade {
  const Amizade({
    required this.id,
    required this.solicitante,
    required this.destinatario,
    required this.status,
  });

  final int id;
  final Usuario solicitante;
  final Usuario destinatario;
  final StatusAmizade status;

  factory Amizade.fromJson(Map<String, dynamic> json) {
    return Amizade(
      id: (json['id'] as num).toInt(),
      solicitante: Usuario.fromJson(json['solicitante'] as Map<String, dynamic>),
      destinatario: Usuario.fromJson(json['destinatario'] as Map<String, dynamic>),
      status: statusAmizadeFromApi(json['status'] as String?),
    );
  }
}
