package com.example.app.casestudy;

import com.example.app.industry.Industry;
import com.example.app.industry.IndustryRepository;
import com.example.app.industry.IndustryService;
import com.example.app.product.Product;
import com.example.app.product.ProductRepository;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class CaseStudyService {

    private final CaseStudyRepository caseStudyRepository;
    private final ProductRepository productRepository;
    private final IndustryRepository industryRepository;

    public record CaseStudyDto(
            UUID id,
            String title,
            String slug,
            String summary,
            String content,
            String clientName,
            String clientLogoUrl,
            String imageUrl,
            String challenge,
            String solution,
            String results,
            List<ProductSummaryDto> products,
            List<IndustryService.IndustrySummaryDto> industries,
            Boolean isFeatured,
            Boolean isActive,
            Integer displayOrder,
            Instant publishedAt,
            Instant createdAt,
            Instant updatedAt
    ) {
        public static CaseStudyDto fromEntity(CaseStudy caseStudy) {
            List<ProductSummaryDto> productDtos = caseStudy.getProducts().stream()
                    .map(ProductSummaryDto::fromEntity)
                    .toList();
            List<IndustryService.IndustrySummaryDto> industryDtos = caseStudy.getIndustries().stream()
                    .map(IndustryService.IndustrySummaryDto::fromEntity)
                    .toList();
            return new CaseStudyDto(
                    caseStudy.getId(),
                    caseStudy.getTitle(),
                    caseStudy.getSlug(),
                    caseStudy.getSummary(),
                    caseStudy.getContent(),
                    caseStudy.getClientName(),
                    caseStudy.getClientLogoUrl(),
                    caseStudy.getImageUrl(),
                    caseStudy.getChallenge(),
                    caseStudy.getSolution(),
                    caseStudy.getResults(),
                    productDtos,
                    industryDtos,
                    caseStudy.getIsFeatured(),
                    caseStudy.getIsActive(),
                    caseStudy.getDisplayOrder(),
                    caseStudy.getPublishedAt(),
                    caseStudy.getCreatedAt(),
                    caseStudy.getUpdatedAt()
            );
        }
    }

    public record CaseStudySummaryDto(
            UUID id,
            String title,
            String slug,
            String summary,
            String clientName,
            String imageUrl,
            Boolean isFeatured,
            Instant publishedAt
    ) {
        public static CaseStudySummaryDto fromEntity(CaseStudy caseStudy) {
            return new CaseStudySummaryDto(
                    caseStudy.getId(),
                    caseStudy.getTitle(),
                    caseStudy.getSlug(),
                    caseStudy.getSummary(),
                    caseStudy.getClientName(),
                    caseStudy.getImageUrl(),
                    caseStudy.getIsFeatured(),
                    caseStudy.getPublishedAt()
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

    public record CreateCaseStudyRequest(
            String title,
            String slug,
            String summary,
            String content,
            String clientName,
            String clientLogoUrl,
            String imageUrl,
            String challenge,
            String solution,
            String results,
            List<UUID> productIds,
            List<UUID> industryIds,
            Boolean isFeatured,
            Boolean isActive,
            Integer displayOrder,
            Instant publishedAt
    ) {}

    public record UpdateCaseStudyRequest(
            String title,
            String slug,
            String summary,
            String content,
            String clientName,
            String clientLogoUrl,
            String imageUrl,
            String challenge,
            String solution,
            String results,
            List<UUID> productIds,
            List<UUID> industryIds,
            Boolean isFeatured,
            Boolean isActive,
            Integer displayOrder,
            Instant publishedAt
    ) {}

    @Transactional(readOnly = true)
    public List<CaseStudyDto> findAll() {
        return caseStudyRepository.findAll().stream()
                .map(CaseStudyDto::fromEntity)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<CaseStudyDto> findAllActive() {
        return caseStudyRepository.findByIsActiveTrueOrderByDisplayOrderAsc().stream()
                .map(CaseStudyDto::fromEntity)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<CaseStudyDto> findAllFeatured() {
        return caseStudyRepository.findByIsFeaturedTrueAndIsActiveTrueOrderByDisplayOrderAsc().stream()
                .map(CaseStudyDto::fromEntity)
                .toList();
    }

    @Transactional(readOnly = true)
    public CaseStudyDto findById(UUID id) {
        return caseStudyRepository.findById(id)
                .map(CaseStudyDto::fromEntity)
                .orElseThrow(() -> new EntityNotFoundException("Case study not found with id: " + id));
    }

    @Transactional(readOnly = true)
    public CaseStudyDto findBySlug(String slug) {
        return caseStudyRepository.findBySlug(slug)
                .map(CaseStudyDto::fromEntity)
                .orElseThrow(() -> new EntityNotFoundException("Case study not found with slug: " + slug));
    }

    @Transactional
    public CaseStudyDto create(CreateCaseStudyRequest request) {
        CaseStudy caseStudy = CaseStudy.builder()
                .title(request.title())
                .slug(request.slug())
                .summary(request.summary())
                .content(request.content())
                .clientName(request.clientName())
                .clientLogoUrl(request.clientLogoUrl())
                .imageUrl(request.imageUrl())
                .challenge(request.challenge())
                .solution(request.solution())
                .results(request.results())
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
            caseStudy.setProducts(products);
        }

        if (request.industryIds() != null && !request.industryIds().isEmpty()) {
            Set<Industry> industries = request.industryIds().stream()
                    .map(id -> industryRepository.findById(id)
                            .orElseThrow(() -> new EntityNotFoundException("Industry not found with id: " + id)))
                    .collect(Collectors.toSet());
            caseStudy.setIndustries(industries);
        }

        CaseStudy saved = caseStudyRepository.save(caseStudy);
        return CaseStudyDto.fromEntity(saved);
    }

    @Transactional
    public CaseStudyDto update(UUID id, UpdateCaseStudyRequest request) {
        CaseStudy caseStudy = caseStudyRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("Case study not found with id: " + id));

        if (request.title() != null) {
            caseStudy.setTitle(request.title());
        }
        if (request.slug() != null) {
            caseStudy.setSlug(request.slug());
        }
        if (request.summary() != null) {
            caseStudy.setSummary(request.summary());
        }
        if (request.content() != null) {
            caseStudy.setContent(request.content());
        }
        if (request.clientName() != null) {
            caseStudy.setClientName(request.clientName());
        }
        if (request.clientLogoUrl() != null) {
            caseStudy.setClientLogoUrl(request.clientLogoUrl());
        }
        if (request.imageUrl() != null) {
            caseStudy.setImageUrl(request.imageUrl());
        }
        if (request.challenge() != null) {
            caseStudy.setChallenge(request.challenge());
        }
        if (request.solution() != null) {
            caseStudy.setSolution(request.solution());
        }
        if (request.results() != null) {
            caseStudy.setResults(request.results());
        }
        if (request.isFeatured() != null) {
            caseStudy.setIsFeatured(request.isFeatured());
        }
        if (request.isActive() != null) {
            caseStudy.setIsActive(request.isActive());
        }
        if (request.displayOrder() != null) {
            caseStudy.setDisplayOrder(request.displayOrder());
        }
        if (request.publishedAt() != null) {
            caseStudy.setPublishedAt(request.publishedAt());
        }
        if (request.productIds() != null) {
            Set<Product> products = request.productIds().stream()
                    .map(productId -> productRepository.findById(productId)
                            .orElseThrow(() -> new EntityNotFoundException("Product not found with id: " + productId)))
                    .collect(Collectors.toSet());
            caseStudy.setProducts(products);
        }
        if (request.industryIds() != null) {
            Set<Industry> industries = request.industryIds().stream()
                    .map(industryId -> industryRepository.findById(industryId)
                            .orElseThrow(() -> new EntityNotFoundException("Industry not found with id: " + industryId)))
                    .collect(Collectors.toSet());
            caseStudy.setIndustries(industries);
        }

        CaseStudy saved = caseStudyRepository.save(caseStudy);
        return CaseStudyDto.fromEntity(saved);
    }

    @Transactional
    public void delete(UUID id) {
        if (!caseStudyRepository.existsById(id)) {
            throw new EntityNotFoundException("Case study not found with id: " + id);
        }
        caseStudyRepository.deleteById(id);
    }

    @Transactional(readOnly = true)
    public boolean existsBySlug(String slug) {
        return caseStudyRepository.existsBySlug(slug);
    }

    @Transactional(readOnly = true)
    public List<CaseStudyDto> findByProductId(UUID productId) {
        if (!productRepository.existsById(productId)) {
            throw new EntityNotFoundException("Product not found with id: " + productId);
        }
        return caseStudyRepository.findByProductsIdAndIsActiveTrue(productId).stream()
                .map(CaseStudyDto::fromEntity)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<CaseStudyDto> findByIndustryId(UUID industryId) {
        if (!industryRepository.existsById(industryId)) {
            throw new EntityNotFoundException("Industry not found with id: " + industryId);
        }
        return caseStudyRepository.findByIndustriesIdAndIsActiveTrue(industryId).stream()
                .map(CaseStudyDto::fromEntity)
                .toList();
    }
}
