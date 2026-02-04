package com.example.app.lead;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface LeadRepository extends JpaRepository<Lead, UUID> {

    Optional<Lead> findByEmail(String email);

    List<Lead> findByIsActiveTrueOrderByCreatedAtDesc();

    List<Lead> findByStatus(Lead.LeadStatus status);

    List<Lead> findByStatusAndIsActiveTrue(Lead.LeadStatus status);

    List<Lead> findBySource(Lead.LeadSource source);

    List<Lead> findBySourceAndIsActiveTrue(Lead.LeadSource source);

    List<Lead> findByProductsId(UUID productId);

    List<Lead> findByProductsIdAndIsActiveTrue(UUID productId);

    List<Lead> findByIndustriesId(UUID industryId);

    List<Lead> findByIndustriesIdAndIsActiveTrue(UUID industryId);

    boolean existsByEmail(String email);
}
