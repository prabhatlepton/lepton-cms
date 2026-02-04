package com.example.app.lead;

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
public class LeadService {

    private final LeadRepository leadRepository;
    private final ProductRepository productRepository;
    private final IndustryRepository industryRepository;

    public record LeadDto(
            UUID id,
            String firstName,
            String lastName,
            String email,
            String phone,
            String company,
            String jobTitle,
            String message,
            Lead.LeadStatus status,
            Lead.LeadSource source,
            List<ProductSummaryDto> products,
            List<IndustryService.IndustrySummaryDto> industries,
            Boolean isActive,
            Instant createdAt,
            Instant updatedAt
    ) {
        public static LeadDto fromEntity(Lead lead) {
            List<ProductSummaryDto> productDtos = lead.getProducts().stream()
                    .map(ProductSummaryDto::fromEntity)
                    .toList();
            List<IndustryService.IndustrySummaryDto> industryDtos = lead.getIndustries().stream()
                    .map(IndustryService.IndustrySummaryDto::fromEntity)
                    .toList();
            return new LeadDto(
                    lead.getId(),
                    lead.getFirstName(),
                    lead.getLastName(),
                    lead.getEmail(),
                    lead.getPhone(),
                    lead.getCompany(),
                    lead.getJobTitle(),
                    lead.getMessage(),
                    lead.getStatus(),
                    lead.getSource(),
                    productDtos,
                    industryDtos,
                    lead.getIsActive(),
                    lead.getCreatedAt(),
                    lead.getUpdatedAt()
            );
        }
    }

    public record LeadSummaryDto(
            UUID id,
            String firstName,
            String lastName,
            String email,
            String company,
            Lead.LeadStatus status,
            Instant createdAt
    ) {
        public static LeadSummaryDto fromEntity(Lead lead) {
            return new LeadSummaryDto(
                    lead.getId(),
                    lead.getFirstName(),
                    lead.getLastName(),
                    lead.getEmail(),
                    lead.getCompany(),
                    lead.getStatus(),
                    lead.getCreatedAt()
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

    public record CreateLeadRequest(
            String firstName,
            String lastName,
            String email,
            String phone,
            String company,
            String jobTitle,
            String message,
            Lead.LeadStatus status,
            Lead.LeadSource source,
            List<UUID> productIds,
            List<UUID> industryIds,
            Boolean isActive
    ) {}

    public record UpdateLeadRequest(
            String firstName,
            String lastName,
            String email,
            String phone,
            String company,
            String jobTitle,
            String message,
            Lead.LeadStatus status,
            Lead.LeadSource source,
            List<UUID> productIds,
            List<UUID> industryIds,
            Boolean isActive
    ) {}

    @Transactional(readOnly = true)
    public List<LeadDto> findAll() {
        return leadRepository.findAll().stream()
                .map(LeadDto::fromEntity)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<LeadDto> findAllActive() {
        return leadRepository.findByIsActiveTrueOrderByCreatedAtDesc().stream()
                .map(LeadDto::fromEntity)
                .toList();
    }

    @Transactional(readOnly = true)
    public LeadDto findById(UUID id) {
        return leadRepository.findById(id)
                .map(LeadDto::fromEntity)
                .orElseThrow(() -> new EntityNotFoundException("Lead not found with id: " + id));
    }

    @Transactional(readOnly = true)
    public LeadDto findByEmail(String email) {
        return leadRepository.findByEmail(email)
                .map(LeadDto::fromEntity)
                .orElseThrow(() -> new EntityNotFoundException("Lead not found with email: " + email));
    }

    @Transactional(readOnly = true)
    public List<LeadDto> findByStatus(Lead.LeadStatus status) {
        return leadRepository.findByStatusAndIsActiveTrue(status).stream()
                .map(LeadDto::fromEntity)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<LeadDto> findBySource(Lead.LeadSource source) {
        return leadRepository.findBySourceAndIsActiveTrue(source).stream()
                .map(LeadDto::fromEntity)
                .toList();
    }

    @Transactional
    public LeadDto create(CreateLeadRequest request) {
        Lead lead = Lead.builder()
                .firstName(request.firstName())
                .lastName(request.lastName())
                .email(request.email())
                .phone(request.phone())
                .company(request.company())
                .jobTitle(request.jobTitle())
                .message(request.message())
                .status(request.status() != null ? request.status() : Lead.LeadStatus.NEW)
                .source(request.source())
                .isActive(request.isActive() != null ? request.isActive() : true)
                .build();

        if (request.productIds() != null && !request.productIds().isEmpty()) {
            Set<Product> products = request.productIds().stream()
                    .map(id -> productRepository.findById(id)
                            .orElseThrow(() -> new EntityNotFoundException("Product not found with id: " + id)))
                    .collect(Collectors.toSet());
            lead.setProducts(products);
        }

        if (request.industryIds() != null && !request.industryIds().isEmpty()) {
            Set<Industry> industries = request.industryIds().stream()
                    .map(id -> industryRepository.findById(id)
                            .orElseThrow(() -> new EntityNotFoundException("Industry not found with id: " + id)))
                    .collect(Collectors.toSet());
            lead.setIndustries(industries);
        }

        Lead saved = leadRepository.save(lead);
        return LeadDto.fromEntity(saved);
    }

    @Transactional
    public LeadDto update(UUID id, UpdateLeadRequest request) {
        Lead lead = leadRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("Lead not found with id: " + id));

        if (request.firstName() != null) {
            lead.setFirstName(request.firstName());
        }
        if (request.lastName() != null) {
            lead.setLastName(request.lastName());
        }
        if (request.email() != null) {
            lead.setEmail(request.email());
        }
        if (request.phone() != null) {
            lead.setPhone(request.phone());
        }
        if (request.company() != null) {
            lead.setCompany(request.company());
        }
        if (request.jobTitle() != null) {
            lead.setJobTitle(request.jobTitle());
        }
        if (request.message() != null) {
            lead.setMessage(request.message());
        }
        if (request.status() != null) {
            lead.setStatus(request.status());
        }
        if (request.source() != null) {
            lead.setSource(request.source());
        }
        if (request.isActive() != null) {
            lead.setIsActive(request.isActive());
        }
        if (request.productIds() != null) {
            Set<Product> products = request.productIds().stream()
                    .map(productId -> productRepository.findById(productId)
                            .orElseThrow(() -> new EntityNotFoundException("Product not found with id: " + productId)))
                    .collect(Collectors.toSet());
            lead.setProducts(products);
        }
        if (request.industryIds() != null) {
            Set<Industry> industries = request.industryIds().stream()
                    .map(industryId -> industryRepository.findById(industryId)
                            .orElseThrow(() -> new EntityNotFoundException("Industry not found with id: " + industryId)))
                    .collect(Collectors.toSet());
            lead.setIndustries(industries);
        }

        Lead saved = leadRepository.save(lead);
        return LeadDto.fromEntity(saved);
    }

    @Transactional
    public void delete(UUID id) {
        if (!leadRepository.existsById(id)) {
            throw new EntityNotFoundException("Lead not found with id: " + id);
        }
        leadRepository.deleteById(id);
    }

    @Transactional(readOnly = true)
    public boolean existsByEmail(String email) {
        return leadRepository.existsByEmail(email);
    }

    @Transactional(readOnly = true)
    public List<LeadDto> findByProductId(UUID productId) {
        if (!productRepository.existsById(productId)) {
            throw new EntityNotFoundException("Product not found with id: " + productId);
        }
        return leadRepository.findByProductsIdAndIsActiveTrue(productId).stream()
                .map(LeadDto::fromEntity)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<LeadDto> findByIndustryId(UUID industryId) {
        if (!industryRepository.existsById(industryId)) {
            throw new EntityNotFoundException("Industry not found with id: " + industryId);
        }
        return leadRepository.findByIndustriesIdAndIsActiveTrue(industryId).stream()
                .map(LeadDto::fromEntity)
                .toList();
    }
}
