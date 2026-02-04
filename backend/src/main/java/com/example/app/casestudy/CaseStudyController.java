package com.example.app.casestudy;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/v1/case-studies")
@RequiredArgsConstructor
public class CaseStudyController {

    private final CaseStudyService caseStudyService;

    @GetMapping
    public ResponseEntity<List<CaseStudyService.CaseStudyDto>> getAllCaseStudies() {
        return ResponseEntity.ok(caseStudyService.findAll());
    }

    @GetMapping("/active")
    public ResponseEntity<List<CaseStudyService.CaseStudyDto>> getActiveCaseStudies() {
        return ResponseEntity.ok(caseStudyService.findAllActive());
    }

    @GetMapping("/featured")
    public ResponseEntity<List<CaseStudyService.CaseStudyDto>> getFeaturedCaseStudies() {
        return ResponseEntity.ok(caseStudyService.findAllFeatured());
    }

    @GetMapping("/{id}")
    public ResponseEntity<CaseStudyService.CaseStudyDto> getCaseStudyById(@PathVariable UUID id) {
        return ResponseEntity.ok(caseStudyService.findById(id));
    }

    @GetMapping("/slug/{slug}")
    public ResponseEntity<CaseStudyService.CaseStudyDto> getCaseStudyBySlug(@PathVariable String slug) {
        return ResponseEntity.ok(caseStudyService.findBySlug(slug));
    }

    @PostMapping
    public ResponseEntity<CaseStudyService.CaseStudyDto> createCaseStudy(
            @Valid @RequestBody CaseStudyService.CreateCaseStudyRequest request) {
        CaseStudyService.CaseStudyDto created = caseStudyService.create(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(created);
    }

    @PutMapping("/{id}")
    public ResponseEntity<CaseStudyService.CaseStudyDto> updateCaseStudy(
            @PathVariable UUID id,
            @Valid @RequestBody CaseStudyService.UpdateCaseStudyRequest request) {
        return ResponseEntity.ok(caseStudyService.update(id, request));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteCaseStudy(@PathVariable UUID id) {
        caseStudyService.delete(id);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/product/{productId}")
    public ResponseEntity<List<CaseStudyService.CaseStudyDto>> getCaseStudiesByProductId(@PathVariable UUID productId) {
        return ResponseEntity.ok(caseStudyService.findByProductId(productId));
    }

    @GetMapping("/industry/{industryId}")
    public ResponseEntity<List<CaseStudyService.CaseStudyDto>> getCaseStudiesByIndustryId(@PathVariable UUID industryId) {
        return ResponseEntity.ok(caseStudyService.findByIndustryId(industryId));
    }
}
