-- Create join table for many-to-many relationship between products and industries
CREATE TABLE app.product_industries (
    product_id UUID NOT NULL,
    industry_id UUID NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (product_id, industry_id),
    CONSTRAINT fk_product_industries_product FOREIGN KEY (product_id) REFERENCES app.products(id) ON DELETE CASCADE,
    CONSTRAINT fk_product_industries_industry FOREIGN KEY (industry_id) REFERENCES app.industries(id) ON DELETE CASCADE
);

-- Create indexes for efficient lookups from both sides
CREATE INDEX idx_product_industries_product ON app.product_industries(product_id);
CREATE INDEX idx_product_industries_industry ON app.product_industries(industry_id);
