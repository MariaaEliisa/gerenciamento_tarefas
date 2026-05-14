package com.tarefasamigos.dto;

import com.tarefasamigos.model.StatusTarefa;

public class AtualizarStatusRequest {

    private StatusTarefa status;
    /** Quem está alterando o status (dono ou colaborador com acesso). */
    private Long usuarioId;

    public StatusTarefa getStatus() {
        return status;
    }

    public void setStatus(StatusTarefa status) {
        this.status = status;
    }

    public Long getUsuarioId() {
        return usuarioId;
    }

    public void setUsuarioId(Long usuarioId) {
        this.usuarioId = usuarioId;
    }
}
