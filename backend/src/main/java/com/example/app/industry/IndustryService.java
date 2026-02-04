package com.example.app.industry;

import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class IndustryService {

    private final IndustryRepository industryRepository;

    public record IndustryDto(
            UUID id,
            String name,
            String slug,
            String description,
            String imageUrl,
            Boolean isActive,
            Integer displayOrder,
            Instant createdAt,
            Instant updatedAt
    ) {
        public static IndustryDto fromEntity(Industry industry) {
            return new IndustryDto(
                    industry.getId(),
                    industry.getName(),
                    industry.getSlug(),
                    industry.getDescription(),
                    industry.getImageUrl(),
                    industry.getIsActive(),
                    industry.getDisplayOrder(),
                    industry.getCreatedAt(),
                    industry.getUpdatedAt()
            );
        }
    }

    public record IndustrySummaryDto(
            UUID id,
            String name,
            String slug
    ) {
        public static IndustrySummaryDto fromEntity(Industry industry) {
            return new IndustrySummaryDto(
                    industry.getId(),
                    industry.getName(),
                    industry.getSlug()
            );
        }
    }

    public record CreateIndustryRequest(
            String name,
            String slug,
            String description,
            String imageUrl,
            Boolean isActive,
            Integer displayOrder
    ) {}

    public record UpdateIndustryRequest(
            String name,
            String slug,
            String description,
            String imageUrl,
            Boolean isActive,
            Integer displayOrder
    ) {}

    @Transactional(readOnly = true)
    public List<IndustryDto> findAll() {
        return industryRepository.findAll().stream()
                .map(IndustryDto::fromEntity)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<IndustryDto> findAllActive() {
        return industryRepository.findByIsActiveTrueOrderByDisplayOrderAsc().stream()
                .map(IndustryDto::fromEntity)
                .toList();
    }

    @Transactional(readOnly = true)
    public IndustryDto findById(UUID id) {
        return industryRepository.findById(id)
                .map(IndustryDto::fromEntity)
                .orElseThrow(() -> new EntityNotFoundException("Industry not found with id: " + id));
    }

    @Transactional(readOnly = true)
    public IndustryDto findBySlug(String slug) {
        return industryRepository.findBySlug(slug)
                .map(IndustryDto::fromEntity)
                .orElseThrow(() -> new EntityNotFoundException("Industry not found with slug: " + slug));
    }

    @Transactional
    public IndustryDto create(CreateIndustryRequest request) {
        Industry industry = Industry.builder()
                .name(request.name())
                .slug(request.slug())
                .description(request.description())
                .imageUrl(request.imageUrl())
                .isActive(request.isActive() != null ? request.isActive() : true)
                .displayOrder(request.displayOrder() != null ? request.displayOrder() : 0)
                .build();

        Industry saved = industryRepository.save(industry);
        return IndustryDto.fromEntity(saved);
    }

    @Transactional
    public IndustryDto update(UUID id, UpdateIndustryRequest request) {
        Industry industry = industryRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("Industry not found with id: " + id));

        if (request.name() != null) {
            industry.setName(request.name());
        }
        if (request.slug() != null) {
            industry.setSlug(request.slug());
        }
        if (request.description() != null) {
            industry.setDescription(request.description());
        }
        if (request.imageUrl() != null) {
            industry.setImageUrl(request.imageUrl());
        }
        if (request.isActive() != null) {
            industry.setIsActive(request.isActive());
        }
        if (request.displayOrder() != null) {
            industry.setDisplayOrder(request.displayOrder());
        }

        Industry saved = industryRepository.save(industry);
        return IndustryDto.fromEntity(saved);
    }

    @Transactional
    public void delete(UUID id) {
        if (!industryRepository.existsById(id)) {
            throw new EntityNotFoundException("Industry not found with id: " + id);
        }
        industryRepository.deleteById(id);
    }

    @Transactional(readOnly = true)
    public boolean existsBySlug(String slug) {
        return industryRepository.existsBySlug(slug);
    }
}
