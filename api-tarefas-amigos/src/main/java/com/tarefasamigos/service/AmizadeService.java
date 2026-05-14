package com.tarefasamigos.service;

import com.tarefasamigos.dto.SolicitarAmizadeRequest;
import com.tarefasamigos.model.Amizade;
import com.tarefasamigos.model.StatusAmizade;
import com.tarefasamigos.model.Usuario;
import com.tarefasamigos.repository.AmizadeRepository;
import com.tarefasamigos.repository.UsuarioRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.util.ArrayList;
import java.util.List;

@Service
public class AmizadeService {

    private final AmizadeRepository amizadeRepository;
    private final UsuarioRepository usuarioRepository;

    public AmizadeService(AmizadeRepository amizadeRepository, UsuarioRepository usuarioRepository) {
        this.amizadeRepository = amizadeRepository;
        this.usuarioRepository = usuarioRepository;
    }

    public Amizade solicitar(SolicitarAmizadeRequest req) {
        if (req.getSolicitanteId() == null || req.getDestinatarioId() == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "solicitanteId e destinatarioId são obrigatórios");
        }
        if (req.getSolicitanteId().equals(req.getDestinatarioId())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Não é possível solicitar amizade com você mesmo");
        }
        Usuario solicitante = usuarioRepository.findById(req.getSolicitanteId())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Solicitante não encontrado"));
        Usuario destinatario = usuarioRepository.findById(req.getDestinatarioId())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Destinatário não encontrado"));

        if (amizadeRepository.existeAmizadeAceitaEntre(StatusAmizade.ACEITA, solicitante.getId(), destinatario.getId())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Amizade já aceita entre estes usuários");
        }

        var existente = amizadeRepository.findBySolicitanteIdAndDestinatarioId(solicitante.getId(), destinatario.getId());
        if (existente.isPresent()) {
            Amizade a = existente.get();
            if (a.getStatus() == StatusAmizade.PENDENTE) {
                throw new ResponseStatusException(HttpStatus.CONFLICT, "Solicitação já pendente neste sentido");
            }
            if (a.getStatus() == StatusAmizade.ACEITA) {
                throw new ResponseStatusException(HttpStatus.CONFLICT, "Amizade já aceita");
            }
            if (a.getStatus() == StatusAmizade.RECUSADA) {
                a.setStatus(StatusAmizade.PENDENTE);
                return amizadeRepository.save(a);
            }
        }

        var inversa = amizadeRepository.findBySolicitanteIdAndDestinatarioId(destinatario.getId(), solicitante.getId());
        if (inversa.isPresent() && inversa.get().getStatus() == StatusAmizade.PENDENTE) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Já existe solicitação no sentido inverso; o outro usuário deve aceitar ou recusar antes");
        }

        Amizade amizade = new Amizade();
        amizade.setSolicitante(solicitante);
        amizade.setDestinatario(destinatario);
        amizade.setStatus(StatusAmizade.PENDENTE);
        return amizadeRepository.save(amizade);
    }

    public Amizade aceitar(Long amizadeId, Long usuarioId) {
        if (usuarioId == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "usuarioId é obrigatório");
        }
        Amizade amizade = amizadeRepository.findById(amizadeId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Solicitação não encontrada"));
        if (!amizade.getDestinatario().getId().equals(usuarioId)) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Apenas o destinatário pode aceitar");
        }
        if (amizade.getStatus() != StatusAmizade.PENDENTE) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Solicitação não está pendente");
        }
        amizade.setStatus(StatusAmizade.ACEITA);
        return amizadeRepository.save(amizade);
    }

    public List<Usuario> listarAmigos(Long usuarioId) {
        if (!usuarioRepository.existsById(usuarioId)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuário não encontrado");
        }
        List<Amizade> linhas = amizadeRepository.findByStatusAndUsuarioEnvolvido(StatusAmizade.ACEITA, usuarioId);
        List<Usuario> amigos = new ArrayList<>();
        for (Amizade a : linhas) {
            if (a.getSolicitante().getId().equals(usuarioId)) {
                amigos.add(a.getDestinatario());
            } else {
                amigos.add(a.getSolicitante());
            }
        }
        return amigos;
    }

    public List<Amizade> listarPendentesRecebidas(Long destinatarioId) {
        if (!usuarioRepository.existsById(destinatarioId)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuário não encontrado");
        }
        return amizadeRepository.findByDestinatarioIdAndStatus(destinatarioId, StatusAmizade.PENDENTE);
    }

    public boolean saoAmigosAceitos(Long u1, Long u2) {
        return amizadeRepository.existeAmizadeAceitaEntre(StatusAmizade.ACEITA, u1, u2);
    }
}
