package com.tarefasamigos.repository;

import com.tarefasamigos.model.Tarefa;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface TarefaRepository extends JpaRepository<Tarefa, Long> {

    List<Tarefa> findByProprietarioId(Long proprietarioId);

    @Query("""
            SELECT DISTINCT t FROM Tarefa t
            LEFT JOIN TarefaCompartilhamento c ON c.tarefa = t
            WHERE t.proprietario.id = :usuarioId OR c.colaborador.id = :usuarioId
            ORDER BY t.criadaEm DESC
            """)
    List<Tarefa> findVisiveisParaUsuario(@Param("usuarioId") Long usuarioId);
}
