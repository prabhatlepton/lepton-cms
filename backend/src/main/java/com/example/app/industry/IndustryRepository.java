package com.example.app.industry;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface IndustryRepository extends JpaRepository<Industry, UUID> {

    Optional<Industry> findBySlug(String slug);

    List<Industry> findByIsActiveTrueOrderByDisplayOrderAsc();

    boolean existsBySlug(String slug);
}
