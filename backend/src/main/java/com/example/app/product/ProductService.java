package com.example.app.product;

import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class ProductService {

    private final ProductRepository productRepository;

    public record ProductDto(
            UUID id,
            String name,
            String slug,
            String description,
            String shortDescription,
            String imageUrl,
            Boolean isActive,
            Integer displayOrder,
            Instant createdAt,
            Instant updatedAt
    ) {
        public static ProductDto fromEntity(Product product) {
            return new ProductDto(
                    product.getId(),
                    product.getName(),
                    product.getSlug(),
                    product.getDescription(),
                    product.getShortDescription(),
                    product.getImageUrl(),
                    product.getIsActive(),
                    product.getDisplayOrder(),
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
            Integer displayOrder
    ) {}

    public record UpdateProductRequest(
            String name,
            String slug,
            String description,
            String shortDescription,
            String imageUrl,
            Boolean isActive,
            Integer displayOrder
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
}
