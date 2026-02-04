-- Create blog_posts table
CREATE TABLE app.blog_posts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    slug VARCHAR(255) NOT NULL UNIQUE,
    summary TEXT,
    content TEXT,
    author VARCHAR(255),
    author_image_url VARCHAR(500),
    image_url VARCHAR(500),
    thumbnail_url VARCHAR(500),
    is_featured BOOLEAN NOT NULL DEFAULT false,
    is_active BOOLEAN NOT NULL DEFAULT true,
    display_order INTEGER DEFAULT 0,
    published_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Create index on slug for faster lookups
CREATE INDEX idx_blog_posts_slug ON app.blog_posts(slug);

-- Create index on is_active and display_order for listing queries
CREATE INDEX idx_blog_posts_active_order ON app.blog_posts(is_active, display_order);

-- Create index on is_featured for featured queries
CREATE INDEX idx_blog_posts_featured ON app.blog_posts(is_featured, is_active);

-- Create index on published_at for chronological queries
CREATE INDEX idx_blog_posts_published ON app.blog_posts(published_at);

-- Create blog_post_products junction table
CREATE TABLE app.blog_post_products (
    blog_post_id UUID NOT NULL REFERENCES app.blog_posts(id) ON DELETE CASCADE,
    product_id UUID NOT NULL REFERENCES app.products(id) ON DELETE CASCADE,
    PRIMARY KEY (blog_post_id, product_id)
);

-- Create blog_post_industries junction table
CREATE TABLE app.blog_post_industries (
    blog_post_id UUID NOT NULL REFERENCES app.blog_posts(id) ON DELETE CASCADE,
    industry_id UUID NOT NULL REFERENCES app.industries(id) ON DELETE CASCADE,
    PRIMARY KEY (blog_post_id, industry_id)
);

-- Create indexes on junction tables for faster joins
CREATE INDEX idx_blog_post_products_product ON app.blog_post_products(product_id);
CREATE INDEX idx_blog_post_industries_industry ON app.blog_post_industries(industry_id);
