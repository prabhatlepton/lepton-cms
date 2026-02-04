package com.example.app.casestudy;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface CaseStudyRepository extends JpaRepository<CaseStudy, UUID> {

    Optional<CaseStudy> findBySlug(String slug);

    List<CaseStudy> findByIsActiveTrueOrderByDisplayOrderAsc();

    List<CaseStudy> findByIsFeaturedTrueAndIsActiveTrueOrderByDisplayOrderAsc();

    boolean existsBySlug(String slug);

    List<CaseStudy> findByProductsId(UUID productId);

    List<CaseStudy> findByProductsIdAndIsActiveTrue(UUID productId);

    List<CaseStudy> findByIndustriesId(UUID industryId);

    List<CaseStudy> findByIndustriesIdAndIsActiveTrue(UUID industryId);
}
