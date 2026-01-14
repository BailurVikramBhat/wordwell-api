-- =============================================
-- V1: Create Users Table
-- =============================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Identity
    username VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE,
    phone VARCHAR(20) UNIQUE,
    password_hash VARCHAR(255),

    -- Profile
    display_name VARCHAR(30) NOT NULL,
    bio VARCHAR(160),

    -- Status
    is_verified BOOLEAN DEFAULT FALSE,
    is_suspended BOOLEAN DEFAULT FALSE,

    -- Legal consent tracking (quick lookup)
    tos_version VARCHAR(20),
    tos_agreed_at TIMESTAMPTZ,
    privacy_version VARCHAR(20),
    privacy_agreed_at TIMESTAMPTZ,
    requires_legal_review BOOLEAN DEFAULT FALSE,

    -- Settings (JSONB for flexibility)
    settings JSONB DEFAULT '{}',

    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),

    -- Constraints
    CONSTRAINT username_format CHECK (username ~ '^[a-zA-Z][a-zA-Z0-9_-]{2,19}$'),
    CONSTRAINT email_or_phone CHECK (email IS NOT NULL OR phone IS NOT NULL)
);

-- Indexes
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_email ON users(email) WHERE email IS NOT NULL;
CREATE INDEX idx_users_created_at ON users(created_at DESC);

-- Trigger for updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

COMMENT ON TABLE users IS 'WordWell user accounts';
COMMENT ON COLUMN users.username IS 'Unique username, 3-20 chars, alphanumeric + underscore/hyphen';
COMMENT ON COLUMN users.settings IS 'User preferences stored as JSON';