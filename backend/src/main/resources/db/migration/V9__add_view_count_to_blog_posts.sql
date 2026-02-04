-- Add view_count column to blog_posts table
ALTER TABLE app.blog_posts ADD COLUMN view_count BIGINT NOT NULL DEFAULT 0;

-- Create index on view_count for popular posts queries
CREATE INDEX idx_blog_posts_view_count ON app.blog_posts(view_count DESC);
