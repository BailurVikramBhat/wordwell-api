-- =============================================
-- V6: Create Legal/Consent Tables
-- =============================================

-- Document status enum
CREATE TYPE document_status AS ENUM ('DRAFT', 'ACTIVE', 'SUPERSEDED', 'ARCHIVED');

-- Change type enum
CREATE TYPE change_type AS ENUM ('MAJOR', 'MINOR', 'PATCH');

-- Legal documents (Terms of Service, Privacy Policy, etc.)
CREATE TABLE legal_documents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Identification
    slug VARCHAR(100) NOT NULL,
    version VARCHAR(20) NOT NULL,

    -- Content
    title VARCHAR(255) NOT NULL,
    summary TEXT,
    content_url VARCHAR(500) NOT NULL,
    content_hash VARCHAR(64) NOT NULL,

    -- Status
    status document_status DEFAULT 'DRAFT',
    effective_date TIMESTAMPTZ NOT NULL,
    requires_reconsent BOOLEAN DEFAULT TRUE,

    -- Change tracking
    change_type change_type,
    change_summary TEXT,

    -- Audit
    created_at TIMESTAMPTZ DEFAULT NOW(),
    created_by UUID REFERENCES users(id),

    CONSTRAINT unique_doc_version UNIQUE (slug, version)
);

CREATE INDEX idx_legal_docs_slug ON legal_documents(slug, status);
CREATE INDEX idx_legal_docs_active ON legal_documents(slug, effective_date DESC) WHERE status = 'ACTIVE';

-- Consent method enum
CREATE TYPE consent_method AS ENUM ('SIGNUP', 'UPDATE_PROMPT', 'SETTINGS', 'API');

-- User consent records (audit trail)
CREATE TABLE user_legal_consents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Who agreed
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    -- What they agreed to
    legal_document_id UUID NOT NULL REFERENCES legal_documents(id),
    document_slug VARCHAR(100) NOT NULL,
    document_version VARCHAR(20) NOT NULL,

    -- When and how
    consented_at TIMESTAMPTZ DEFAULT NOW(),
    consent_method consent_method NOT NULL,

    -- Context (for legal defensibility)
    ip_address INET,
    user_agent TEXT,
    device_type VARCHAR(50),
    app_version VARCHAR(20),

    -- Consent details
    explicit_action BOOLEAN DEFAULT TRUE,
    checkbox_checked BOOLEAN,

    -- Withdrawal (GDPR)
    withdrawn_at TIMESTAMPTZ,
    withdrawal_reason TEXT
);

CREATE INDEX idx_consents_user ON user_legal_consents(user_id, document_slug);
CREATE INDEX idx_consents_document ON user_legal_consents(legal_document_id);

-- View: Current active version of each document
CREATE VIEW current_legal_documents AS
SELECT DISTINCT ON (slug)
    id,
    slug,
    version,
    title,
    summary,
    content_url,
    effective_date,
    requires_reconsent,
    change_type,
    change_summary
FROM legal_documents
WHERE status = 'ACTIVE'
  AND effective_date <= NOW()
ORDER BY slug, effective_date DESC;

COMMENT ON TABLE legal_documents IS 'Versioned legal documents (ToS, Privacy Policy, etc.)';
COMMENT ON TABLE user_legal_consents IS 'Audit trail of user consent to legal documents';