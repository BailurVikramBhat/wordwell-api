-- =============================================
-- V2: Create Posts Table
-- =============================================

-- Post visibility enum
CREATE TYPE post_visibility AS ENUM ('PUBLIC', 'FOLLOWERS');

CREATE TABLE posts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Author
    author_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    -- Content
    content TEXT NOT NULL,
    visibility post_visibility DEFAULT 'PUBLIC',

    -- Threading
    reply_to_id UUID REFERENCES posts(id) ON DELETE SET NULL,
    quote_of_id UUID REFERENCES posts(id) ON DELETE SET NULL,

    -- Edit tracking
    is_edited BOOLEAN DEFAULT FALSE,
    edit_count INT DEFAULT 0,
    edited_at TIMESTAMPTZ,
    original_content TEXT,

    -- Denormalized counts (for performance)
    like_count INT DEFAULT 0,
    reply_count INT DEFAULT 0,
    repost_count INT DEFAULT 0,
    quote_count INT DEFAULT 0,
    view_count INT DEFAULT 0,

    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    deleted_at TIMESTAMPTZ,

    -- Constraints
    CONSTRAINT content_length CHECK (char_length(content) BETWEEN 1 AND 777),
    CONSTRAINT content_not_empty CHECK (trim(content) <> '')
);

-- Indexes
CREATE INDEX idx_posts_author ON posts(author_id, created_at DESC);
CREATE INDEX idx_posts_created_at ON posts(created_at DESC) WHERE deleted_at IS NULL;
CREATE INDEX idx_posts_reply_to ON posts(reply_to_id) WHERE reply_to_id IS NOT NULL;
CREATE INDEX idx_posts_quote_of ON posts(quote_of_id) WHERE quote_of_id IS NOT NULL;

-- Full-text search index
CREATE INDEX idx_posts_content_search ON posts USING gin(to_tsvector('english', content));

-- Trigger for updated counts
CREATE TRIGGER posts_updated_at
    BEFORE UPDATE ON posts
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

COMMENT ON TABLE posts IS 'User posts (max 777 characters)';
COMMENT ON COLUMN posts.content IS 'Post text content, 1-777 characters';
COMMENT ON COLUMN posts.original_content IS 'Stored on first edit for moderation purposes';