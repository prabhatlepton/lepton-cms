package com.example.app.blogpost;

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
@RequestMapping("/v1/blog-posts")
@RequiredArgsConstructor
public class BlogPostController {

    private final BlogPostService blogPostService;

    @GetMapping
    public ResponseEntity<List<BlogPostService.BlogPostDto>> getAllBlogPosts() {
        return ResponseEntity.ok(blogPostService.findAll());
    }

    @GetMapping("/active")
    public ResponseEntity<List<BlogPostService.BlogPostDto>> getActiveBlogPosts() {
        return ResponseEntity.ok(blogPostService.findAllActive());
    }

    @GetMapping("/featured")
    public ResponseEntity<List<BlogPostService.BlogPostDto>> getFeaturedBlogPosts() {
        return ResponseEntity.ok(blogPostService.findAllFeatured());
    }

    @GetMapping("/{id}")
    public ResponseEntity<BlogPostService.BlogPostDto> getBlogPostById(@PathVariable UUID id) {
        return ResponseEntity.ok(blogPostService.findById(id));
    }

    @GetMapping("/slug/{slug}")
    public ResponseEntity<BlogPostService.BlogPostDto> getBlogPostBySlug(@PathVariable String slug) {
        return ResponseEntity.ok(blogPostService.findBySlug(slug));
    }

    @PostMapping
    public ResponseEntity<BlogPostService.BlogPostDto> createBlogPost(
            @Valid @RequestBody BlogPostService.CreateBlogPostRequest request) {
        BlogPostService.BlogPostDto created = blogPostService.create(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(created);
    }

    @PutMapping("/{id}")
    public ResponseEntity<BlogPostService.BlogPostDto> updateBlogPost(
            @PathVariable UUID id,
            @Valid @RequestBody BlogPostService.UpdateBlogPostRequest request) {
        return ResponseEntity.ok(blogPostService.update(id, request));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteBlogPost(@PathVariable UUID id) {
        blogPostService.delete(id);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/product/{productId}")
    public ResponseEntity<List<BlogPostService.BlogPostDto>> getBlogPostsByProductId(@PathVariable UUID productId) {
        return ResponseEntity.ok(blogPostService.findByProductId(productId));
    }

    @GetMapping("/industry/{industryId}")
    public ResponseEntity<List<BlogPostService.BlogPostDto>> getBlogPostsByIndustryId(@PathVariable UUID industryId) {
        return ResponseEntity.ok(blogPostService.findByIndustryId(industryId));
    }

    @PostMapping("/{id}/view")
    public ResponseEntity<Void> incrementViewCount(@PathVariable UUID id) {
        blogPostService.incrementViewCount(id);
        return ResponseEntity.ok().build();
    }

    @GetMapping("/{id}/related")
    public ResponseEntity<List<BlogPostService.BlogPostSummaryDto>> getRelatedPosts(
            @PathVariable UUID id,
            @org.springframework.web.bind.annotation.RequestParam(defaultValue = "3") int limit) {
        return ResponseEntity.ok(blogPostService.findRelatedPosts(id, limit));
    }
}
