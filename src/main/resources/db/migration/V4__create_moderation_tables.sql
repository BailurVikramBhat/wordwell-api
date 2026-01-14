-- =============================================
-- V4: Create Moderation Tables (Blocks, Mutes, Reports)
-- =============================================

-- Blocks (mutual invisibility)
CREATE TABLE blocks (
    blocker_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    blocked_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),

    PRIMARY KEY (blocker_id, blocked_id),
    CONSTRAINT no_self_block CHECK (blocker_id <> blocked_id)
);

CREATE INDEX idx_blocks_blocker ON blocks(blocker_id);
CREATE INDEX idx_blocks_blocked ON blocks(blocked_id);

-- Mute type enum
CREATE TYPE mute_type AS ENUM ('USER', 'WORD', 'HASHTAG');

-- Mutes (soft block - hides content)
CREATE TABLE mutes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    mute_type mute_type NOT NULL,

    -- One of these will be populated based on mute_type
    muted_user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    muted_word VARCHAR(100),
    muted_hashtag VARCHAR(100),

    created_at TIMESTAMPTZ DEFAULT NOW(),

    -- Ensure proper type usage
    CONSTRAINT mute_target_check CHECK (
        (mute_type = 'USER' AND muted_user_id IS NOT NULL AND muted_word IS NULL AND muted_hashtag IS NULL) OR
        (mute_type = 'WORD' AND muted_word IS NOT NULL AND muted_user_id IS NULL AND muted_hashtag IS NULL) OR
        (mute_type = 'HASHTAG' AND muted_hashtag IS NOT NULL AND muted_user_id IS NULL AND muted_word IS NULL)
    )
);

CREATE INDEX idx_mutes_user ON mutes(user_id);
CREATE INDEX idx_mutes_muted_user ON mutes(muted_user_id) WHERE muted_user_id IS NOT NULL;

-- Report reason enum
CREATE TYPE report_reason AS ENUM (
    'SPAM',
    'HARASSMENT',
    'HATE_SPEECH',
    'VIOLENCE',
    'SELF_HARM',
    'ILLEGAL_CONTENT',
    'IMPERSONATION',
    'OTHER'
);

-- Report status enum
CREATE TYPE report_status AS ENUM ('PENDING', 'REVIEWED', 'ACTIONED', 'DISMISSED');

-- Reports
CREATE TABLE reports (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    reporter_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    -- One of these will be populated
    reported_user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    reported_post_id UUID REFERENCES posts(id) ON DELETE CASCADE,

    reason report_reason NOT NULL,
    details TEXT,

    status report_status DEFAULT 'PENDING',
    reviewed_at TIMESTAMPTZ,
    reviewed_by UUID REFERENCES users(id),
    review_notes TEXT,

    created_at TIMESTAMPTZ DEFAULT NOW(),

    CONSTRAINT report_target_check CHECK (
        reported_user_id IS NOT NULL OR reported_post_id IS NOT NULL
    )
);

CREATE INDEX idx_reports_status ON reports(status) WHERE status = 'PENDING';
CREATE INDEX idx_reports_reporter ON reports(reporter_id);

COMMENT ON TABLE blocks IS 'User blocks - mutual invisibility';
COMMENT ON TABLE mutes IS 'User mutes - hide content without blocking';
COMMENT ON TABLE reports IS 'Content and user reports for moderation';