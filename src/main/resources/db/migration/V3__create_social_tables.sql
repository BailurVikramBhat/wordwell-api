-- =============================================
-- V3: Create Social Tables (Follows, Likes, Reposts)
-- =============================================

-- Follows
CREATE TABLE follows (
    follower_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    following_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),

    PRIMARY KEY (follower_id, following_id),
    CONSTRAINT no_self_follow CHECK (follower_id <> following_id)
);

CREATE INDEX idx_follows_follower ON follows(follower_id);
CREATE INDEX idx_follows_following ON follows(following_id);

-- Likes
CREATE TABLE likes (
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    post_id UUID NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),

    PRIMARY KEY (user_id, post_id)
);

CREATE INDEX idx_likes_post ON likes(post_id);
CREATE INDEX idx_likes_user ON likes(user_id);

-- Reposts
CREATE TABLE reposts (
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    post_id UUID NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),

    PRIMARY KEY (user_id, post_id)
);

CREATE INDEX idx_reposts_post ON reposts(post_id);
CREATE INDEX idx_reposts_user ON reposts(user_id);

-- Pinned posts (one per user)
CREATE TABLE pinned_posts (
    user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    post_id UUID NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    pinned_at TIMESTAMPTZ DEFAULT NOW()
);

COMMENT ON TABLE follows IS 'User follow relationships';
COMMENT ON TABLE likes IS 'Post likes';
COMMENT ON TABLE reposts IS 'Post reposts (simple repost, not quote)';
COMMENT ON TABLE pinned_posts IS 'Pinned post per user profile';