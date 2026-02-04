package com.example.app.blogpost;

import com.example.app.industry.Industry;
import com.example.app.industry.IndustryRepository;
import com.example.app.industry.IndustryService;
import com.example.app.product.Product;
import com.example.app.product.ProductRepository;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class BlogPostService {

    private final BlogPostRepository blogPostRepository;
    private final ProductRepository productRepository;
    private final IndustryRepository industryRepository;

    public record BlogPostDto(
            UUID id,
            String title,
            String slug,
            String summary,
            String content,
            String author,
            String authorImageUrl,
            String imageUrl,
            String thumbnailUrl,
            List<ProductSummaryDto> products,
            List<IndustryService.IndustrySummaryDto> industries,
            Boolean isFeatured,
            Boolean isActive,
            Integer displayOrder,
            Long viewCount,
            Instant publishedAt,
            Instant createdAt,
            Instant updatedAt
    ) {
        public static BlogPostDto fromEntity(BlogPost blogPost) {
            List<ProductSummaryDto> productDtos = blogPost.getProducts().stream()
                    .map(ProductSummaryDto::fromEntity)
                    .toList();
            List<IndustryService.IndustrySummaryDto> industryDtos = blogPost.getIndustries().stream()
                    .map(IndustryService.IndustrySummaryDto::fromEntity)
                    .toList();
            return new BlogPostDto(
                    blogPost.getId(),
                    blogPost.getTitle(),
                    blogPost.getSlug(),
                    blogPost.getSummary(),
                    blogPost.getContent(),
                    blogPost.getAuthor(),
                    blogPost.getAuthorImageUrl(),
                    blogPost.getImageUrl(),
                    blogPost.getThumbnailUrl(),
                    productDtos,
                    industryDtos,
                    blogPost.getIsFeatured(),
                    blogPost.getIsActive(),
                    blogPost.getDisplayOrder(),
                    blogPost.getViewCount(),
                    blogPost.getPublishedAt(),
                    blogPost.getCreatedAt(),
                    blogPost.getUpdatedAt()
            );
        }
    }

    public record BlogPostSummaryDto(
            UUID id,
            String title,
            String slug,
            String summary,
            String author,
            String thumbnailUrl,
            Boolean isFeatured,
            Instant publishedAt
    ) {
        public static BlogPostSummaryDto fromEntity(BlogPost blogPost) {
            return new BlogPostSummaryDto(
                    blogPost.getId(),
                    blogPost.getTitle(),
                    blogPost.getSlug(),
                    blogPost.getSummary(),
                    blogPost.getAuthor(),
                    blogPost.getThumbnailUrl(),
                    blogPost.getIsFeatured(),
                    blogPost.getPublishedAt()
            );
        }
    }

    public record ProductSummaryDto(
            UUID id,
            String name,
            String slug
    ) {
        public static ProductSummaryDto fromEntity(Product product) {
            return new ProductSummaryDto(
                    product.getId(),
                    product.getName(),
                    product.getSlug()
            );
        }
    }

    public record CreateBlogPostRequest(
            String title,
            String slug,
            String summary,
            String content,
            String author,
            String authorImageUrl,
            String imageUrl,
            String thumbnailUrl,
            List<UUID> productIds,
            List<UUID> industryIds,
            Boolean isFeatured,
            Boolean isActive,
            Integer displayOrder,
            Instant publishedAt
    ) {}

    public record UpdateBlogPostRequest(
            String title,
            String slug,
            String summary,
            String content,
            String author,
            String authorImageUrl,
            String imageUrl,
            String thumbnailUrl,
            List<UUID> productIds,
            List<UUID> industryIds,
            Boolean isFeatured,
            Boolean isActive,
            Integer displayOrder,
            Instant publishedAt
    ) {}

    @Transactional(readOnly = true)
    public List<BlogPostDto> findAll() {
        return blogPostRepository.findAll().stream()
                .map(BlogPostDto::fromEntity)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<BlogPostDto> findAllActive() {
        return blogPostRepository.findByIsActiveTrueOrderByDisplayOrderAsc().stream()
                .map(BlogPostDto::fromEntity)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<BlogPostDto> findAllFeatured() {
        return blogPostRepository.findByIsFeaturedTrueAndIsActiveTrueOrderByDisplayOrderAsc().stream()
                .map(BlogPostDto::fromEntity)
                .toList();
    }

    @Transactional(readOnly = true)
    public BlogPostDto findById(UUID id) {
        return blogPostRepository.findById(id)
                .map(BlogPostDto::fromEntity)
                .orElseThrow(() -> new EntityNotFoundException("Blog post not found with id: " + id));
    }

    @Transactional(readOnly = true)
    public BlogPostDto findBySlug(String slug) {
        return blogPostRepository.findBySlug(slug)
                .map(BlogPostDto::fromEntity)
                .orElseThrow(() -> new EntityNotFoundException("Blog post not found with slug: " + slug));
    }

    @Transactional
    public BlogPostDto create(CreateBlogPostRequest request) {
        BlogPost blogPost = BlogPost.builder()
                .title(request.title())
                .slug(request.slug())
                .summary(request.summary())
                .content(request.content())
                .author(request.author())
                .authorImageUrl(request.authorImageUrl())
                .imageUrl(request.imageUrl())
                .thumbnailUrl(request.thumbnailUrl())
                .isFeatured(request.isFeatured() != null ? request.isFeatured() : false)
                .isActive(request.isActive() != null ? request.isActive() : true)
                .displayOrder(request.displayOrder() != null ? request.displayOrder() : 0)
                .publishedAt(request.publishedAt())
                .build();

        if (request.productIds() != null && !request.productIds().isEmpty()) {
            Set<Product> products = request.productIds().stream()
                    .map(id -> productRepository.findById(id)
                            .orElseThrow(() -> new EntityNotFoundException("Product not found with id: " + id)))
                    .collect(Collectors.toSet());
            blogPost.setProducts(products);
        }

        if (request.industryIds() != null && !request.industryIds().isEmpty()) {
            Set<Industry> industries = request.industryIds().stream()
                    .map(id -> industryRepository.findById(id)
                            .orElseThrow(() -> new EntityNotFoundException("Industry not found with id: " + id)))
                    .collect(Collectors.toSet());
            blogPost.setIndustries(industries);
        }

        BlogPost saved = blogPostRepository.save(blogPost);
        return BlogPostDto.fromEntity(saved);
    }

    @Transactional
    public BlogPostDto update(UUID id, UpdateBlogPostRequest request) {
        BlogPost blogPost = blogPostRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("Blog post not found with id: " + id));

        if (request.title() != null) {
            blogPost.setTitle(request.title());
        }
        if (request.slug() != null) {
            blogPost.setSlug(request.slug());
        }
        if (request.summary() != null) {
            blogPost.setSummary(request.summary());
        }
        if (request.content() != null) {
            blogPost.setContent(request.content());
        }
        if (request.author() != null) {
            blogPost.setAuthor(request.author());
        }
        if (request.authorImageUrl() != null) {
            blogPost.setAuthorImageUrl(request.authorImageUrl());
        }
        if (request.imageUrl() != null) {
            blogPost.setImageUrl(request.imageUrl());
        }
        if (request.thumbnailUrl() != null) {
            blogPost.setThumbnailUrl(request.thumbnailUrl());
        }
        if (request.isFeatured() != null) {
            blogPost.setIsFeatured(request.isFeatured());
        }
        if (request.isActive() != null) {
            blogPost.setIsActive(request.isActive());
        }
        if (request.displayOrder() != null) {
            blogPost.setDisplayOrder(request.displayOrder());
        }
        if (request.publishedAt() != null) {
            blogPost.setPublishedAt(request.publishedAt());
        }
        if (request.productIds() != null) {
            Set<Product> products = request.productIds().stream()
                    .map(productId -> productRepository.findById(productId)
                            .orElseThrow(() -> new EntityNotFoundException("Product not found with id: " + productId)))
                    .collect(Collectors.toSet());
            blogPost.setProducts(products);
        }
        if (request.industryIds() != null) {
            Set<Industry> industries = request.industryIds().stream()
                    .map(industryId -> industryRepository.findById(industryId)
                            .orElseThrow(() -> new EntityNotFoundException("Industry not found with id: " + industryId)))
                    .collect(Collectors.toSet());
            blogPost.setIndustries(industries);
        }

        BlogPost saved = blogPostRepository.save(blogPost);
        return BlogPostDto.fromEntity(saved);
    }

    @Transactional
    public void delete(UUID id) {
        if (!blogPostRepository.existsById(id)) {
            throw new EntityNotFoundException("Blog post not found with id: " + id);
        }
        blogPostRepository.deleteById(id);
    }

    @Transactional(readOnly = true)
    public boolean existsBySlug(String slug) {
        return blogPostRepository.existsBySlug(slug);
    }

    @Transactional(readOnly = true)
    public List<BlogPostDto> findByProductId(UUID productId) {
        if (!productRepository.existsById(productId)) {
            throw new EntityNotFoundException("Product not found with id: " + productId);
        }
        return blogPostRepository.findByProductsIdAndIsActiveTrue(productId).stream()
                .map(BlogPostDto::fromEntity)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<BlogPostDto> findByIndustryId(UUID industryId) {
        if (!industryRepository.existsById(industryId)) {
            throw new EntityNotFoundException("Industry not found with id: " + industryId);
        }
        return blogPostRepository.findByIndustriesIdAndIsActiveTrue(industryId).stream()
                .map(BlogPostDto::fromEntity)
                .toList();
    }

    @Transactional
    public void incrementViewCount(UUID id) {
        if (!blogPostRepository.existsById(id)) {
            throw new EntityNotFoundException("Blog post not found with id: " + id);
        }
        blogPostRepository.incrementViewCount(id);
    }

    @Transactional(readOnly = true)
    public List<BlogPostSummaryDto> findRelatedPosts(UUID blogPostId, int limit) {
        BlogPost blogPost = blogPostRepository.findById(blogPostId)
                .orElseThrow(() -> new EntityNotFoundException("Blog post not found with id: " + blogPostId));

        List<UUID> industryIds = blogPost.getIndustries().stream()
                .map(Industry::getId)
                .toList();

        List<BlogPost> relatedPosts;
        if (!industryIds.isEmpty()) {
            relatedPosts = blogPostRepository.findRelatedPostsByIndustries(blogPostId, industryIds, PageRequest.of(0, limit));
            if (relatedPosts.size() < limit) {
                List<UUID> existingIds = relatedPosts.stream().map(BlogPost::getId).toList();
                List<BlogPost> additionalPosts = blogPostRepository.findRelatedPosts(blogPostId, PageRequest.of(0, limit - relatedPosts.size()))
                        .stream()
                        .filter(p -> !existingIds.contains(p.getId()))
                        .toList();
                relatedPosts = new java.util.ArrayList<>(relatedPosts);
                relatedPosts.addAll(additionalPosts);
            }
        } else {
            relatedPosts = blogPostRepository.findRelatedPosts(blogPostId, PageRequest.of(0, limit));
        }

        return relatedPosts.stream()
                .limit(limit)
                .map(BlogPostSummaryDto::fromEntity)
                .toList();
    }
}
