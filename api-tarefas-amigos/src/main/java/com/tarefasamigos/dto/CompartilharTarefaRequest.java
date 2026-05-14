package com.tarefasamigos.dto;

public class CompartilharTarefaRequest {

    /** Dono da tarefa que autoriza o compartilhamento. */
    private Long proprietarioId;

    /** Amigo com quem a tarefa será compartilhada (precisa ser amizade aceita). */
    private Long amigoId;

    public Long getProprietarioId() {
        return proprietarioId;
    }

    public void setProprietarioId(Long proprietarioId) {
        this.proprietarioId = proprietarioId;
    }

    public Long getAmigoId() {
        return amigoId;
    }

    public void setAmigoId(Long amigoId) {
        this.amigoId = amigoId;
    }
}
