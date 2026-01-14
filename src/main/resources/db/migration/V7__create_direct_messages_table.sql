-- =============================================
-- V7: Create Direct Messages Table
-- =============================================

CREATE TABLE direct_messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Participants
    sender_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    recipient_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    -- Content
    content TEXT NOT NULL,

    -- Status
    is_read BOOLEAN DEFAULT FALSE,
    read_at TIMESTAMPTZ,

    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    deleted_by_sender BOOLEAN DEFAULT FALSE,
    deleted_by_recipient BOOLEAN DEFAULT FALSE,

    -- Constraints
    CONSTRAINT dm_content_length CHECK (char_length(content) BETWEEN 1 AND 2000),
    CONSTRAINT no_self_dm CHECK (sender_id <> recipient_id)
);

-- Indexes
CREATE INDEX idx_dm_sender ON direct_messages(sender_id, created_at DESC);
CREATE INDEX idx_dm_recipient ON direct_messages(recipient_id, created_at DESC);
CREATE INDEX idx_dm_conversation ON direct_messages(
    LEAST(sender_id, recipient_id),
    GREATEST(sender_id, recipient_id),
    created_at DESC
);
CREATE INDEX idx_dm_unread ON direct_messages(recipient_id, is_read) WHERE is_read = FALSE;

COMMENT ON TABLE direct_messages IS 'One-to-one direct messages between users';