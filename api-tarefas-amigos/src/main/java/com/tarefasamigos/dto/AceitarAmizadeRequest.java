package com.tarefasamigos.dto;

public class AceitarAmizadeRequest {

    /** Deve ser o destinatário original da solicitação. */
    private Long usuarioId;

    public Long getUsuarioId() {
        return usuarioId;
    }

    public void setUsuarioId(Long usuarioId) {
        this.usuarioId = usuarioId;
    }
}
