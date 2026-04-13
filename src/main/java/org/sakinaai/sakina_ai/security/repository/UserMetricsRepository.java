package org.sakinaai.sakina_ai.security.repository;

import org.sakinaai.sakina_ai.security.model.UserMetrics;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;
import java.util.UUID;

@Repository
public interface UserMetricsRepository extends JpaRepository<UserMetrics, UUID> {

    Optional<UserMetrics> findByUserId(UUID userId);

    boolean existsByUserId(UUID userId);
}