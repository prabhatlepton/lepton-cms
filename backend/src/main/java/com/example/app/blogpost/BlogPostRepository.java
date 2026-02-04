package com.example.app.blogpost;

import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface BlogPostRepository extends JpaRepository<BlogPost, UUID> {

    Optional<BlogPost> findBySlug(String slug);

    List<BlogPost> findByIsActiveTrueOrderByDisplayOrderAsc();

    List<BlogPost> findByIsFeaturedTrueAndIsActiveTrueOrderByDisplayOrderAsc();

    boolean existsBySlug(String slug);

    List<BlogPost> findByProductsId(UUID productId);

    List<BlogPost> findByProductsIdAndIsActiveTrue(UUID productId);

    List<BlogPost> findByIndustriesId(UUID industryId);

    List<BlogPost> findByIndustriesIdAndIsActiveTrue(UUID industryId);

    @Modifying
    @Query("UPDATE BlogPost b SET b.viewCount = b.viewCount + 1 WHERE b.id = :id")
    void incrementViewCount(@Param("id") UUID id);

    @Query("SELECT b FROM BlogPost b WHERE b.isActive = true AND b.id != :excludeId ORDER BY b.publishedAt DESC")
    List<BlogPost> findRelatedPosts(@Param("excludeId") UUID excludeId, Pageable pageable);

    @Query("SELECT DISTINCT b FROM BlogPost b JOIN b.industries i WHERE b.isActive = true AND b.id != :excludeId AND i.id IN :industryIds ORDER BY b.publishedAt DESC")
    List<BlogPost> findRelatedPostsByIndustries(@Param("excludeId") UUID excludeId, @Param("industryIds") List<UUID> industryIds, Pageable pageable);
}
