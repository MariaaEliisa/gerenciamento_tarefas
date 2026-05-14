package com.tarefasamigos.controller;

import com.tarefasamigos.dto.AceitarAmizadeRequest;
import com.tarefasamigos.dto.SolicitarAmizadeRequest;
import com.tarefasamigos.model.Amizade;
import com.tarefasamigos.model.Usuario;
import com.tarefasamigos.service.AmizadeService;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/amizades")
@CrossOrigin(origins = "*")
public class AmizadeController {

    private final AmizadeService amizadeService;

    public AmizadeController(AmizadeService amizadeService) {
        this.amizadeService = amizadeService;
    }

    @PostMapping
    public Amizade solicitar(@RequestBody SolicitarAmizadeRequest body) {
        return amizadeService.solicitar(body);
    }

    @PutMapping("/{id}/aceitar")
    public Amizade aceitar(@PathVariable Long id, @RequestBody AceitarAmizadeRequest body) {
        return amizadeService.aceitar(id, body.getUsuarioId());
    }

    @GetMapping("/pendentes/usuario/{destinatarioId}")
    public List<Amizade> listarPendentesRecebidas(@PathVariable Long destinatarioId) {
        return amizadeService.listarPendentesRecebidas(destinatarioId);
    }

    @GetMapping("/amigos/usuario/{usuarioId}")
    public List<Usuario> listarAmigos(@PathVariable Long usuarioId) {
        return amizadeService.listarAmigos(usuarioId);
    }
}
