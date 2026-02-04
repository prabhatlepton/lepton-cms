package com.example.app.blogpost;

import org.springframework.data.jpa.repository.JpaRepository;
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
}
