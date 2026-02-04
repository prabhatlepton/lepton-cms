-- Create case_studies table
CREATE TABLE app.case_studies (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    slug VARCHAR(255) NOT NULL UNIQUE,
    summary TEXT,
    content TEXT,
    client_name VARCHAR(255),
    client_logo_url VARCHAR(500),
    image_url VARCHAR(500),
    challenge TEXT,
    solution TEXT,
    results TEXT,
    is_featured BOOLEAN NOT NULL DEFAULT false,
    is_active BOOLEAN NOT NULL DEFAULT true,
    display_order INTEGER DEFAULT 0,
    published_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Create index on slug for faster lookups
CREATE INDEX idx_case_studies_slug ON app.case_studies(slug);

-- Create index on is_active and display_order for listing queries
CREATE INDEX idx_case_studies_active_order ON app.case_studies(is_active, display_order);

-- Create index on is_featured for featured queries
CREATE INDEX idx_case_studies_featured ON app.case_studies(is_featured, is_active);

-- Create case_study_products junction table
CREATE TABLE app.case_study_products (
    case_study_id UUID NOT NULL REFERENCES app.case_studies(id) ON DELETE CASCADE,
    product_id UUID NOT NULL REFERENCES app.products(id) ON DELETE CASCADE,
    PRIMARY KEY (case_study_id, product_id)
);

-- Create case_study_industries junction table
CREATE TABLE app.case_study_industries (
    case_study_id UUID NOT NULL REFERENCES app.case_studies(id) ON DELETE CASCADE,
    industry_id UUID NOT NULL REFERENCES app.industries(id) ON DELETE CASCADE,
    PRIMARY KEY (case_study_id, industry_id)
);

-- Create indexes on junction tables for faster joins
CREATE INDEX idx_case_study_products_product ON app.case_study_products(product_id);
CREATE INDEX idx_case_study_industries_industry ON app.case_study_industries(industry_id);
