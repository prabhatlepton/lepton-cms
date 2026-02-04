package com.example.app.product;

import com.example.app.industry.Industry;
import com.example.app.industry.IndustryRepository;
import com.example.app.industry.IndustryService;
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
public class ProductService {

    private final ProductRepository productRepository;
    private final IndustryRepository industryRepository;

    public record ProductDto(
            UUID id,
            String name,
            String slug,
            String description,
            String shortDescription,
            String imageUrl,
            Boolean isActive,
            Integer displayOrder,
            List<IndustryService.IndustrySummaryDto> industries,
            Instant createdAt,
            Instant updatedAt
    ) {
        public static ProductDto fromEntity(Product product) {
            List<IndustryService.IndustrySummaryDto> industryDtos = product.getIndustries().stream()
                    .map(IndustryService.IndustrySummaryDto::fromEntity)
                    .toList();
            return new ProductDto(
                    product.getId(),
                    product.getName(),
                    product.getSlug(),
                    product.getDescription(),
                    product.getShortDescription(),
                    product.getImageUrl(),
                    product.getIsActive(),
                    product.getDisplayOrder(),
                    industryDtos,
                    product.getCreatedAt(),
                    product.getUpdatedAt()
            );
        }
    }

    public record CreateProductRequest(
            String name,
            String slug,
            String description,
            String shortDescription,
            String imageUrl,
            Boolean isActive,
            Integer displayOrder,
            List<UUID> industryIds
    ) {}

    public record UpdateProductRequest(
            String name,
            String slug,
            String description,
            String shortDescription,
            String imageUrl,
            Boolean isActive,
            Integer displayOrder,
            List<UUID> industryIds
    ) {}

    public record UpdateProductIndustriesRequest(
            List<UUID> industryIds
    ) {}

    @Transactional(readOnly = true)
    public List<ProductDto> findAll() {
        return productRepository.findAll().stream()
                .map(ProductDto::fromEntity)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<ProductDto> findAllActive() {
        return productRepository.findByIsActiveTrueOrderByDisplayOrderAsc().stream()
                .map(ProductDto::fromEntity)
                .toList();
    }

    @Transactional(readOnly = true)
    public ProductDto findById(UUID id) {
        return productRepository.findById(id)
                .map(ProductDto::fromEntity)
                .orElseThrow(() -> new EntityNotFoundException("Product not found with id: " + id));
    }

    @Transactional(readOnly = true)
    public ProductDto findBySlug(String slug) {
        return productRepository.findBySlug(slug)
                .map(ProductDto::fromEntity)
                .orElseThrow(() -> new EntityNotFoundException("Product not found with slug: " + slug));
    }

    @Transactional
    public ProductDto create(CreateProductRequest request) {
        Product product = Product.builder()
                .name(request.name())
                .slug(request.slug())
                .description(request.description())
                .shortDescription(request.shortDescription())
                .imageUrl(request.imageUrl())
                .isActive(request.isActive() != null ? request.isActive() : true)
                .displayOrder(request.displayOrder() != null ? request.displayOrder() : 0)
                .build();

        if (request.industryIds() != null && !request.industryIds().isEmpty()) {
            Set<Industry> industries = request.industryIds().stream()
                    .map(id -> industryRepository.findById(id)
                            .orElseThrow(() -> new EntityNotFoundException("Industry not found with id: " + id)))
                    .collect(Collectors.toSet());
            product.setIndustries(industries);
        }

        Product saved = productRepository.save(product);
        return ProductDto.fromEntity(saved);
    }

    @Transactional
    public ProductDto update(UUID id, UpdateProductRequest request) {
        Product product = productRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("Product not found with id: " + id));

        if (request.name() != null) {
            product.setName(request.name());
        }
        if (request.slug() != null) {
            product.setSlug(request.slug());
        }
        if (request.description() != null) {
            product.setDescription(request.description());
        }
        if (request.shortDescription() != null) {
            product.setShortDescription(request.shortDescription());
        }
        if (request.imageUrl() != null) {
            product.setImageUrl(request.imageUrl());
        }
        if (request.isActive() != null) {
            product.setIsActive(request.isActive());
        }
        if (request.displayOrder() != null) {
            product.setDisplayOrder(request.displayOrder());
        }
        if (request.industryIds() != null) {
            Set<Industry> industries = request.industryIds().stream()
                    .map(industryId -> industryRepository.findById(industryId)
                            .orElseThrow(() -> new EntityNotFoundException("Industry not found with id: " + industryId)))
                    .collect(Collectors.toSet());
            product.setIndustries(industries);
        }

        Product saved = productRepository.save(product);
        return ProductDto.fromEntity(saved);
    }

    @Transactional
    public void delete(UUID id) {
        if (!productRepository.existsById(id)) {
            throw new EntityNotFoundException("Product not found with id: " + id);
        }
        productRepository.deleteById(id);
    }

    @Transactional(readOnly = true)
    public boolean existsBySlug(String slug) {
        return productRepository.existsBySlug(slug);
    }

    @Transactional
    public ProductDto updateIndustries(UUID id, UpdateProductIndustriesRequest request) {
        Product product = productRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("Product not found with id: " + id));

        Set<Industry> industries = request.industryIds().stream()
                .map(industryId -> industryRepository.findById(industryId)
                        .orElseThrow(() -> new EntityNotFoundException("Industry not found with id: " + industryId)))
                .collect(Collectors.toSet());
        product.setIndustries(industries);

        Product saved = productRepository.save(product);
        return ProductDto.fromEntity(saved);
    }

    @Transactional
    public ProductDto addIndustry(UUID productId, UUID industryId) {
        Product product = productRepository.findById(productId)
                .orElseThrow(() -> new EntityNotFoundException("Product not found with id: " + productId));
        Industry industry = industryRepository.findById(industryId)
                .orElseThrow(() -> new EntityNotFoundException("Industry not found with id: " + industryId));

        product.getIndustries().add(industry);
        Product saved = productRepository.save(product);
        return ProductDto.fromEntity(saved);
    }

    @Transactional
    public ProductDto removeIndustry(UUID productId, UUID industryId) {
        Product product = productRepository.findById(productId)
                .orElseThrow(() -> new EntityNotFoundException("Product not found with id: " + productId));

        product.getIndustries().removeIf(industry -> industry.getId().equals(industryId));
        Product saved = productRepository.save(product);
        return ProductDto.fromEntity(saved);
    }

    @Transactional(readOnly = true)
    public List<ProductDto> findByIndustryId(UUID industryId) {
        if (!industryRepository.existsById(industryId)) {
            throw new EntityNotFoundException("Industry not found with id: " + industryId);
        }
        return productRepository.findByIndustriesId(industryId).stream()
                .map(ProductDto::fromEntity)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<ProductDto> findByIndustrySlug(String slug) {
        Industry industry = industryRepository.findBySlug(slug)
                .orElseThrow(() -> new EntityNotFoundException("Industry not found with slug: " + slug));
        return productRepository.findByIndustriesId(industry.getId()).stream()
                .map(ProductDto::fromEntity)
                .toList();
    }
}
