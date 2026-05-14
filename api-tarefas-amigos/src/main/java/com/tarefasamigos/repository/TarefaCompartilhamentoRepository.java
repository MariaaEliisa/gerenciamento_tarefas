package com.tarefasamigos.repository;

import com.tarefasamigos.model.TarefaCompartilhamento;
import org.springframework.data.jpa.repository.JpaRepository;

public interface TarefaCompartilhamentoRepository extends JpaRepository<TarefaCompartilhamento, Long> {

    boolean existsByTarefaIdAndColaboradorId(Long tarefaId, Long colaboradorId);
}
