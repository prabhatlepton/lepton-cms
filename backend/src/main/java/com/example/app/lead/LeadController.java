package com.example.app.lead;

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
@RequestMapping("/v1/leads")
@RequiredArgsConstructor
public class LeadController {

    private final LeadService leadService;

    @GetMapping
    public ResponseEntity<List<LeadService.LeadDto>> getAllLeads() {
        return ResponseEntity.ok(leadService.findAll());
    }

    @GetMapping("/active")
    public ResponseEntity<List<LeadService.LeadDto>> getActiveLeads() {
        return ResponseEntity.ok(leadService.findAllActive());
    }

    @GetMapping("/{id}")
    public ResponseEntity<LeadService.LeadDto> getLeadById(@PathVariable UUID id) {
        return ResponseEntity.ok(leadService.findById(id));
    }

    @GetMapping("/email/{email}")
    public ResponseEntity<LeadService.LeadDto> getLeadByEmail(@PathVariable String email) {
        return ResponseEntity.ok(leadService.findByEmail(email));
    }

    @GetMapping("/status/{status}")
    public ResponseEntity<List<LeadService.LeadDto>> getLeadsByStatus(@PathVariable Lead.LeadStatus status) {
        return ResponseEntity.ok(leadService.findByStatus(status));
    }

    @GetMapping("/source/{source}")
    public ResponseEntity<List<LeadService.LeadDto>> getLeadsBySource(@PathVariable Lead.LeadSource source) {
        return ResponseEntity.ok(leadService.findBySource(source));
    }

    @PostMapping
    public ResponseEntity<LeadService.LeadDto> createLead(
            @Valid @RequestBody LeadService.CreateLeadRequest request) {
        LeadService.LeadDto created = leadService.create(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(created);
    }

    @PutMapping("/{id}")
    public ResponseEntity<LeadService.LeadDto> updateLead(
            @PathVariable UUID id,
            @Valid @RequestBody LeadService.UpdateLeadRequest request) {
        return ResponseEntity.ok(leadService.update(id, request));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteLead(@PathVariable UUID id) {
        leadService.delete(id);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/product/{productId}")
    public ResponseEntity<List<LeadService.LeadDto>> getLeadsByProductId(@PathVariable UUID productId) {
        return ResponseEntity.ok(leadService.findByProductId(productId));
    }

    @GetMapping("/industry/{industryId}")
    public ResponseEntity<List<LeadService.LeadDto>> getLeadsByIndustryId(@PathVariable UUID industryId) {
        return ResponseEntity.ok(leadService.findByIndustryId(industryId));
    }
}
