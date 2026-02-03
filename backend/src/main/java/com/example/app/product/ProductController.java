package com.example.app.product;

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
@RequestMapping("/v1/products")
@RequiredArgsConstructor
public class ProductController {

    private final ProductService productService;

    @GetMapping
    public ResponseEntity<List<ProductService.ProductDto>> getAllProducts() {
        return ResponseEntity.ok(productService.findAll());
    }

    @GetMapping("/active")
    public ResponseEntity<List<ProductService.ProductDto>> getActiveProducts() {
        return ResponseEntity.ok(productService.findAllActive());
    }

    @GetMapping("/{id}")
    public ResponseEntity<ProductService.ProductDto> getProductById(@PathVariable UUID id) {
        return ResponseEntity.ok(productService.findById(id));
    }

    @GetMapping("/slug/{slug}")
    public ResponseEntity<ProductService.ProductDto> getProductBySlug(@PathVariable String slug) {
        return ResponseEntity.ok(productService.findBySlug(slug));
    }

    @PostMapping
    public ResponseEntity<ProductService.ProductDto> createProduct(
            @Valid @RequestBody ProductService.CreateProductRequest request) {
        ProductService.ProductDto created = productService.create(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(created);
    }

    @PutMapping("/{id}")
    public ResponseEntity<ProductService.ProductDto> updateProduct(
            @PathVariable UUID id,
            @Valid @RequestBody ProductService.UpdateProductRequest request) {
        return ResponseEntity.ok(productService.update(id, request));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteProduct(@PathVariable UUID id) {
        productService.delete(id);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/industry/{industryId}")
    public ResponseEntity<List<ProductService.ProductDto>> getProductsByIndustryId(@PathVariable UUID industryId) {
        return ResponseEntity.ok(productService.findByIndustryId(industryId));
    }

    @GetMapping("/industry/slug/{slug}")
    public ResponseEntity<List<ProductService.ProductDto>> getProductsByIndustrySlug(@PathVariable String slug) {
        return ResponseEntity.ok(productService.findByIndustrySlug(slug));
    }

    @PutMapping("/{id}/industries")
    public ResponseEntity<ProductService.ProductDto> updateProductIndustries(
            @PathVariable UUID id,
            @Valid @RequestBody ProductService.UpdateProductIndustriesRequest request) {
        return ResponseEntity.ok(productService.updateIndustries(id, request));
    }

    @PostMapping("/{productId}/industries/{industryId}")
    public ResponseEntity<ProductService.ProductDto> addIndustryToProduct(
            @PathVariable UUID productId,
            @PathVariable UUID industryId) {
        return ResponseEntity.ok(productService.addIndustry(productId, industryId));
    }

    @DeleteMapping("/{productId}/industries/{industryId}")
    public ResponseEntity<ProductService.ProductDto> removeIndustryFromProduct(
            @PathVariable UUID productId,
            @PathVariable UUID industryId) {
        return ResponseEntity.ok(productService.removeIndustry(productId, industryId));
    }
}
