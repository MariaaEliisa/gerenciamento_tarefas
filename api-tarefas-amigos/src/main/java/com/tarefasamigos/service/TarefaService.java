package com.tarefasamigos.service;

import com.tarefasamigos.dto.AtualizarStatusRequest;
import com.tarefasamigos.dto.CompartilharTarefaRequest;
import com.tarefasamigos.model.Tarefa;
import com.tarefasamigos.model.TarefaCompartilhamento;
import com.tarefasamigos.model.Usuario;
import com.tarefasamigos.repository.TarefaCompartilhamentoRepository;
import com.tarefasamigos.repository.TarefaRepository;
import com.tarefasamigos.repository.UsuarioRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@Service
public class TarefaService {

    private final TarefaRepository tarefaRepository;
    private final TarefaCompartilhamentoRepository compartilhamentoRepository;
    private final UsuarioRepository usuarioRepository;
    private final AmizadeService amizadeService;

    public TarefaService(
            TarefaRepository tarefaRepository,
            TarefaCompartilhamentoRepository compartilhamentoRepository,
            UsuarioRepository usuarioRepository,
            AmizadeService amizadeService) {
        this.tarefaRepository = tarefaRepository;
        this.compartilhamentoRepository = compartilhamentoRepository;
        this.usuarioRepository = usuarioRepository;
        this.amizadeService = amizadeService;
    }

    public Tarefa criar(Tarefa tarefa) {
        if (tarefa.getProprietario() == null || tarefa.getProprietario().getId() == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "proprietario.id é obrigatório");
        }
        Usuario dono = usuarioRepository.findById(tarefa.getProprietario().getId())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Proprietário não encontrado"));
        tarefa.setProprietario(dono);
        if (tarefa.getTitulo() == null || tarefa.getTitulo().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Título é obrigatório");
        }
        return tarefaRepository.save(tarefa);
    }

    public List<Tarefa> listarTodas() {
        return tarefaRepository.findAll();
    }

    public List<Tarefa> listarVisiveisParaUsuario(Long usuarioId) {
        if (!usuarioRepository.existsById(usuarioId)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuário não encontrado");
        }
        return tarefaRepository.findVisiveisParaUsuario(usuarioId);
    }

    public List<Tarefa> listarDoProprietario(Long proprietarioId) {
        if (!usuarioRepository.existsById(proprietarioId)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuário não encontrado");
        }
        return tarefaRepository.findByProprietarioId(proprietarioId);
    }

    public Tarefa buscarPorId(Long id, Long usuarioRequisitanteId) {
        Tarefa t = tarefaRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Tarefa não encontrada"));
        if (!podeVisualizar(t, usuarioRequisitanteId)) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Sem permissão para ver esta tarefa");
        }
        return t;
    }

    public Tarefa compartilhar(Long tarefaId, CompartilharTarefaRequest req) {
        if (req.getProprietarioId() == null || req.getAmigoId() == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "proprietarioId e amigoId são obrigatórios");
        }
        Tarefa tarefa = tarefaRepository.findById(tarefaId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Tarefa não encontrada"));

        Long donoId = tarefa.getProprietario().getId();
        if (!donoId.equals(req.getProprietarioId())) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Apenas o dono da tarefa pode compartilhar");
        }
        if (!amizadeService.saoAmigosAceitos(donoId, req.getAmigoId())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Só é possível compartilhar com amigos (amizade aceita)");
        }
        if (req.getAmigoId().equals(donoId)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Não compartilhe a tarefa com o próprio dono");
        }
        if (compartilhamentoRepository.existsByTarefaIdAndColaboradorId(tarefaId, req.getAmigoId())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Tarefa já compartilhada com este usuário");
        }

        Usuario colaborador = usuarioRepository.findById(req.getAmigoId())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Amigo não encontrado"));

        TarefaCompartilhamento tc = new TarefaCompartilhamento();
        tc.setTarefa(tarefa);
        tc.setColaborador(colaborador);
        compartilhamentoRepository.save(tc);
        return tarefa;
    }

    public Tarefa atualizarStatus(Long tarefaId, AtualizarStatusRequest req) {
        if (req.getUsuarioId() == null || req.getStatus() == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "usuarioId e status são obrigatórios");
        }
        Tarefa tarefa = tarefaRepository.findById(tarefaId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Tarefa não encontrada"));
        if (!podeAlterarStatus(tarefa, req.getUsuarioId())) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Apenas o dono ou um colaborador pode atualizar o status");
        }
        tarefa.setStatus(req.getStatus());
        return tarefaRepository.save(tarefa);
    }

    private boolean podeVisualizar(Tarefa tarefa, Long usuarioId) {
        if (tarefa.getProprietario().getId().equals(usuarioId)) {
            return true;
        }
        return compartilhamentoRepository.existsByTarefaIdAndColaboradorId(tarefa.getId(), usuarioId);
    }

    private boolean podeAlterarStatus(Tarefa tarefa, Long usuarioId) {
        return podeVisualizar(tarefa, usuarioId);
    }
}
