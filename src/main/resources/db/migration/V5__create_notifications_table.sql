-- =============================================
-- V5: Create Notifications Table
-- =============================================

-- Notification type enum
CREATE TYPE notification_type AS ENUM (
    'LIKE',
    'REPLY',
    'FOLLOW',
    'REPOST',
    'QUOTE',
    'MENTION'
);

CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Recipient
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    -- Type and actor
    type notification_type NOT NULL,
    actor_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    -- Related post (if applicable)
    post_id UUID REFERENCES posts(id) ON DELETE CASCADE,

    -- Status
    is_read BOOLEAN DEFAULT FALSE,
    read_at TIMESTAMPTZ,

    -- For grouping (e.g., "X and 5 others liked your post")
    group_key VARCHAR(255),

    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_notifications_user ON notifications(user_id, created_at DESC);
CREATE INDEX idx_notifications_unread ON notifications(user_id, is_read) WHERE is_read = FALSE;
CREATE INDEX idx_notifications_group ON notifications(group_key) WHERE group_key IS NOT NULL;

COMMENT ON TABLE notifications IS 'User notifications for social interactions';
COMMENT ON COLUMN notifications.group_key IS 'Used to group similar notifications (e.g., multiple likes on same post)';