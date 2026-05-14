package com.tarefasamigos.repository;

import com.tarefasamigos.model.Amizade;
import com.tarefasamigos.model.StatusAmizade;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface AmizadeRepository extends JpaRepository<Amizade, Long> {

    @Query("""
            SELECT CASE WHEN COUNT(a) > 0 THEN true ELSE false END
            FROM Amizade a
            WHERE a.status = :aceita
              AND (
                    (a.solicitante.id = :u1 AND a.destinatario.id = :u2)
                 OR (a.solicitante.id = :u2 AND a.destinatario.id = :u1)
              )
            """)
    boolean existeAmizadeAceitaEntre(@Param("aceita") StatusAmizade aceita, @Param("u1") Long u1, @Param("u2") Long u2);

    @Query("""
            SELECT a FROM Amizade a
            WHERE a.status = :status
              AND (a.solicitante.id = :usuarioId OR a.destinatario.id = :usuarioId)
            """)
    List<Amizade> findByStatusAndUsuarioEnvolvido(@Param("status") StatusAmizade status, @Param("usuarioId") Long usuarioId);

    Optional<Amizade> findBySolicitanteIdAndDestinatarioId(Long solicitanteId, Long destinatarioId);

    List<Amizade> findByDestinatarioIdAndStatus(Long destinatarioId, StatusAmizade status);
}
