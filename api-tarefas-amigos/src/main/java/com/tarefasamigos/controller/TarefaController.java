package com.tarefasamigos.controller;

import com.tarefasamigos.dto.AtualizarStatusRequest;
import com.tarefasamigos.dto.CompartilharTarefaRequest;
import com.tarefasamigos.model.Tarefa;
import com.tarefasamigos.service.TarefaService;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/tarefas")
@CrossOrigin(origins = "*")
public class TarefaController {

    private final TarefaService tarefaService;

    public TarefaController(TarefaService tarefaService) {
        this.tarefaService = tarefaService;
    }

    @PostMapping
    public Tarefa cadastrar(@RequestBody Tarefa tarefa) {
        return tarefaService.criar(tarefa);
    }

    @GetMapping
    public List<Tarefa> listarTodas() {
        return tarefaService.listarTodas();
    }

    @GetMapping("/usuario/{usuarioId}")
    public List<Tarefa> listarVisiveisParaUsuario(@PathVariable Long usuarioId) {
        return tarefaService.listarVisiveisParaUsuario(usuarioId);
    }

    @GetMapping("/proprietario/{proprietarioId}")
    public List<Tarefa> listarDoProprietario(@PathVariable Long proprietarioId) {
        return tarefaService.listarDoProprietario(proprietarioId);
    }

    @GetMapping("/{id}")
    public Tarefa buscarPorId(@PathVariable Long id, @RequestParam Long usuarioId) {
        return tarefaService.buscarPorId(id, usuarioId);
    }

    @PostMapping("/{id}/compartilhar")
    public Tarefa compartilhar(@PathVariable Long id, @RequestBody CompartilharTarefaRequest body) {
        return tarefaService.compartilhar(id, body);
    }

    @PatchMapping("/{id}/status")
    public Tarefa atualizarStatus(@PathVariable Long id, @RequestBody AtualizarStatusRequest body) {
        return tarefaService.atualizarStatus(id, body);
    }
}
