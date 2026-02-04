package com.example.app.industry;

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
@RequestMapping("/v1/industries")
@RequiredArgsConstructor
public class IndustryController {

    private final IndustryService industryService;

    @GetMapping
    public ResponseEntity<List<IndustryService.IndustryDto>> getAllIndustries() {
        return ResponseEntity.ok(industryService.findAll());
    }

    @GetMapping("/active")
    public ResponseEntity<List<IndustryService.IndustryDto>> getActiveIndustries() {
        return ResponseEntity.ok(industryService.findAllActive());
    }

    @GetMapping("/{id}")
    public ResponseEntity<IndustryService.IndustryDto> getIndustryById(@PathVariable UUID id) {
        return ResponseEntity.ok(industryService.findById(id));
    }

    @GetMapping("/slug/{slug}")
    public ResponseEntity<IndustryService.IndustryDto> getIndustryBySlug(@PathVariable String slug) {
        return ResponseEntity.ok(industryService.findBySlug(slug));
    }

    @PostMapping
    public ResponseEntity<IndustryService.IndustryDto> createIndustry(
            @Valid @RequestBody IndustryService.CreateIndustryRequest request) {
        IndustryService.IndustryDto created = industryService.create(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(created);
    }

    @PutMapping("/{id}")
    public ResponseEntity<IndustryService.IndustryDto> updateIndustry(
            @PathVariable UUID id,
            @Valid @RequestBody IndustryService.UpdateIndustryRequest request) {
        return ResponseEntity.ok(industryService.update(id, request));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteIndustry(@PathVariable UUID id) {
        industryService.delete(id);
        return ResponseEntity.noContent().build();
    }
}
