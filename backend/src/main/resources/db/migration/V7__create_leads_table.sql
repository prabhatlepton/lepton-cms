-- Create leads table
CREATE TABLE app.leads (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    first_name VARCHAR(255) NOT NULL,
    last_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(50),
    company VARCHAR(255),
    job_title VARCHAR(255),
    message TEXT,
    status VARCHAR(50) NOT NULL DEFAULT 'NEW',
    source VARCHAR(50),
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Create index on email for faster lookups
CREATE INDEX idx_leads_email ON app.leads(email);

-- Create index on status for filtering queries
CREATE INDEX idx_leads_status ON app.leads(status, is_active);

-- Create index on source for filtering queries
CREATE INDEX idx_leads_source ON app.leads(source, is_active);

-- Create index on is_active and created_at for listing queries
CREATE INDEX idx_leads_active_created ON app.leads(is_active, created_at DESC);

-- Create lead_products junction table
CREATE TABLE app.lead_products (
    lead_id UUID NOT NULL REFERENCES app.leads(id) ON DELETE CASCADE,
    product_id UUID NOT NULL REFERENCES app.products(id) ON DELETE CASCADE,
    PRIMARY KEY (lead_id, product_id)
);

-- Create lead_industries junction table
CREATE TABLE app.lead_industries (
    lead_id UUID NOT NULL REFERENCES app.leads(id) ON DELETE CASCADE,
    industry_id UUID NOT NULL REFERENCES app.industries(id) ON DELETE CASCADE,
    PRIMARY KEY (lead_id, industry_id)
);

-- Create indexes on junction tables for faster joins
CREATE INDEX idx_lead_products_product ON app.lead_products(product_id);
CREATE INDEX idx_lead_industries_industry ON app.lead_industries(industry_id);
