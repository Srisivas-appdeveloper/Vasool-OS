-- Vasool OS canonical PostgreSQL reference schema.
-- Target: PostgreSQL 16+
-- Status: design reference; convert to reviewed Alembic revisions before deployment.
-- Vasool OS records recurring collections. It is not lending software.

BEGIN;

CREATE EXTENSION IF NOT EXISTS citext;
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE SCHEMA IF NOT EXISTS vasool;
SET search_path TO vasool, public;

CREATE DOMAIN currency_code AS char(3)
    CHECK (VALUE ~ '^[A-Z]{3}$');

CREATE DOMAIN money_amount AS numeric(16, 2)
    CHECK (VALUE >= 0);

CREATE FUNCTION set_record_metadata()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at := clock_timestamp();
    NEW.row_version := OLD.row_version + 1;
    RETURN NEW;
END;
$$;

CREATE FUNCTION current_business_id()
RETURNS uuid
LANGUAGE sql
STABLE
AS $$
    SELECT NULLIF(current_setting('app.business_id', true), '')::uuid
$$;

-- Authentication and authorization ------------------------------------------------

CREATE TABLE users (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    email citext,
    phone_e164 varchar(16),
    password_hash text NOT NULL,
    display_name varchar(160) NOT NULL,
    status varchar(24) NOT NULL DEFAULT 'active'
        CHECK (status IN ('invited', 'active', 'locked', 'disabled')),
    email_verified_at timestamptz,
    phone_verified_at timestamptz,
    last_login_at timestamptz,
    failed_login_count integer NOT NULL DEFAULT 0
        CHECK (failed_login_count >= 0),
    locked_until timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK (email IS NOT NULL OR phone_e164 IS NOT NULL),
    CHECK (phone_e164 IS NULL OR phone_e164 ~ '^\+[1-9][0-9]{7,14}$'),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_users_email_active
    ON users (email)
    WHERE email IS NOT NULL AND deleted_at IS NULL;
CREATE UNIQUE INDEX uq_users_phone_active
    ON users (phone_e164)
    WHERE phone_e164 IS NOT NULL AND deleted_at IS NULL;
CREATE INDEX ix_users_status_active
    ON users (status)
    WHERE deleted_at IS NULL;

CREATE TABLE permissions (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    code varchar(120) NOT NULL,
    description varchar(500) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK (code ~ '^[a-z][a-z0-9_.:-]+$'),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_permissions_code_active
    ON permissions (code)
    WHERE deleted_at IS NULL;

CREATE TABLE roles (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid,
    code varchar(80) NOT NULL,
    name varchar(120) NOT NULL,
    description varchar(500),
    is_system boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK (code ~ '^[a-z][a-z0-9_-]+$'),
    CHECK ((is_system AND business_id IS NULL) OR NOT is_system),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_roles_system_code_active
    ON roles (code)
    WHERE business_id IS NULL AND deleted_at IS NULL;
CREATE UNIQUE INDEX uq_roles_business_code_active
    ON roles (business_id, code)
    WHERE business_id IS NOT NULL AND deleted_at IS NULL;
CREATE INDEX ix_roles_business_active
    ON roles (business_id)
    WHERE deleted_at IS NULL;

CREATE TABLE role_permissions (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    role_id uuid NOT NULL REFERENCES roles (id) ON DELETE CASCADE,
    permission_id uuid NOT NULL REFERENCES permissions (id) ON DELETE CASCADE,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_role_permissions_active
    ON role_permissions (role_id, permission_id)
    WHERE deleted_at IS NULL;
CREATE INDEX ix_role_permissions_permission_active
    ON role_permissions (permission_id, role_id)
    WHERE deleted_at IS NULL;

-- Tenant root --------------------------------------------------------------------

CREATE TABLE businesses (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_user_id uuid NOT NULL REFERENCES users (id) ON DELETE RESTRICT,
    name varchar(180) NOT NULL,
    legal_name varchar(240),
    business_code varchar(40),
    status varchar(24) NOT NULL DEFAULT 'active'
        CHECK (status IN ('trial', 'active', 'suspended', 'closed')),
    default_currency currency_code NOT NULL DEFAULT 'INR',
    timezone varchar(64) NOT NULL DEFAULT 'Asia/Kolkata',
    locale varchar(16) NOT NULL DEFAULT 'en-IN',
    financial_day_starts_at time NOT NULL DEFAULT time '00:00:00',
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK (business_code IS NULL OR business_code ~ '^[A-Z0-9_-]{3,40}$'),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

ALTER TABLE roles
    ADD CONSTRAINT fk_roles_business
    FOREIGN KEY (business_id) REFERENCES businesses (id) ON DELETE CASCADE;

CREATE UNIQUE INDEX uq_businesses_code_active
    ON businesses (business_code)
    WHERE business_code IS NOT NULL AND deleted_at IS NULL;
CREATE INDEX ix_businesses_owner_active
    ON businesses (owner_user_id)
    WHERE deleted_at IS NULL;

CREATE TABLE user_roles (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    user_id uuid NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    role_id uuid NOT NULL REFERENCES roles (id) ON DELETE RESTRICT,
    granted_by_user_id uuid REFERENCES users (id) ON DELETE SET NULL,
    valid_from timestamptz NOT NULL DEFAULT clock_timestamp(),
    valid_until timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK (valid_until IS NULL OR valid_until > valid_from),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_user_roles_active
    ON user_roles (business_id, user_id, role_id)
    WHERE deleted_at IS NULL;
CREATE INDEX ix_user_roles_user_business_active
    ON user_roles (user_id, business_id)
    WHERE deleted_at IS NULL;
CREATE INDEX ix_user_roles_role_active
    ON user_roles (role_id)
    WHERE deleted_at IS NULL;

CREATE FUNCTION enforce_user_role_scope()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    role_business_id uuid;
BEGIN
    SELECT business_id INTO role_business_id
    FROM roles
    WHERE id = NEW.role_id AND deleted_at IS NULL;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Role % is unavailable', NEW.role_id;
    END IF;
    IF role_business_id IS NOT NULL AND role_business_id <> NEW.business_id THEN
        RAISE EXCEPTION 'Tenant-specific role does not belong to the assignment business';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_user_roles_scope
BEFORE INSERT OR UPDATE OF business_id, role_id ON user_roles
FOR EACH ROW EXECUTE FUNCTION enforce_user_role_scope();

CREATE TABLE branches (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    code varchar(40) NOT NULL,
    name varchar(160) NOT NULL,
    timezone varchar(64),
    phone_e164 varchar(16),
    address_summary varchar(500),
    status varchar(20) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'inactive', 'closed')),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    CHECK (phone_e164 IS NULL OR phone_e164 ~ '^\+[1-9][0-9]{7,14}$'),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_branches_code_active
    ON branches (business_id, code)
    WHERE deleted_at IS NULL;
CREATE INDEX ix_branches_business_status_active
    ON branches (business_id, status)
    WHERE deleted_at IS NULL;

CREATE TABLE employees (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    branch_id uuid,
    user_id uuid REFERENCES users (id) ON DELETE SET NULL,
    employee_code varchar(40) NOT NULL,
    display_name varchar(160) NOT NULL,
    employment_status varchar(24) NOT NULL DEFAULT 'active'
        CHECK (employment_status IN ('invited', 'active', 'inactive', 'terminated')),
    joined_on date,
    ended_on date,
    is_collector boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    FOREIGN KEY (business_id, branch_id)
        REFERENCES branches (business_id, id) ON DELETE RESTRICT,
    CHECK (ended_on IS NULL OR joined_on IS NULL OR ended_on >= joined_on),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_employees_code_active
    ON employees (business_id, employee_code)
    WHERE deleted_at IS NULL;
CREATE UNIQUE INDEX uq_employees_user_active
    ON employees (business_id, user_id)
    WHERE user_id IS NOT NULL AND deleted_at IS NULL;
CREATE INDEX ix_employees_branch_status_active
    ON employees (business_id, branch_id, employment_status)
    WHERE deleted_at IS NULL;

-- Secure sessions ---------------------------------------------------------------

CREATE TABLE devices (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid REFERENCES businesses (id) ON DELETE CASCADE,
    user_id uuid NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    employee_id uuid,
    installation_key_hash bytea NOT NULL,
    platform varchar(20) NOT NULL
        CHECK (platform IN ('android', 'ios', 'web', 'unknown')),
    model varchar(160),
    operating_system_version varchar(80),
    app_version varchar(40),
    push_token_ciphertext bytea,
    trust_status varchar(20) NOT NULL DEFAULT 'active'
        CHECK (trust_status IN ('active', 'blocked', 'retired')),
    first_seen_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_seen_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    revoked_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    FOREIGN KEY (business_id, employee_id)
        REFERENCES employees (business_id, id) ON DELETE SET NULL (employee_id),
    CHECK (revoked_at IS NULL OR revoked_at >= first_seen_at),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_devices_installation_active
    ON devices (user_id, installation_key_hash)
    WHERE deleted_at IS NULL;
CREATE INDEX ix_devices_business_user_active
    ON devices (business_id, user_id, trust_status)
    WHERE deleted_at IS NULL;

CREATE TABLE user_sessions (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid REFERENCES businesses (id) ON DELETE CASCADE,
    user_id uuid NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    device_id uuid NOT NULL REFERENCES devices (id) ON DELETE CASCADE,
    session_family_id uuid NOT NULL DEFAULT gen_random_uuid(),
    status varchar(20) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'revoked', 'expired')),
    authenticated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_seen_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    idle_expires_at timestamptz,
    absolute_expires_at timestamptz NOT NULL,
    revoked_at timestamptz,
    revoke_reason varchar(120),
    ip_created inet,
    user_agent_hash bytea,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    CHECK (absolute_expires_at > authenticated_at),
    CHECK (idle_expires_at IS NULL OR idle_expires_at > authenticated_at),
    CHECK ((status = 'revoked') = (revoked_at IS NOT NULL)),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE INDEX ix_user_sessions_user_status
    ON user_sessions (user_id, status, absolute_expires_at DESC)
    WHERE deleted_at IS NULL;
CREATE INDEX ix_user_sessions_device_status
    ON user_sessions (device_id, status)
    WHERE deleted_at IS NULL;

CREATE TABLE refresh_tokens (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    session_id uuid NOT NULL REFERENCES user_sessions (id) ON DELETE CASCADE,
    user_id uuid NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    token_hash bytea NOT NULL,
    jti uuid NOT NULL,
    family_id uuid NOT NULL,
    parent_token_id uuid REFERENCES refresh_tokens (id) ON DELETE SET NULL,
    replaced_by_token_id uuid REFERENCES refresh_tokens (id) ON DELETE SET NULL,
    issued_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    expires_at timestamptz NOT NULL,
    consumed_at timestamptz,
    revoked_at timestamptz,
    revoke_reason varchar(120),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    CHECK (expires_at > issued_at),
    CHECK (consumed_at IS NULL OR consumed_at >= issued_at),
    CHECK (revoked_at IS NULL OR revoked_at >= issued_at),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_refresh_tokens_hash
    ON refresh_tokens (token_hash);
CREATE UNIQUE INDEX uq_refresh_tokens_jti
    ON refresh_tokens (jti);
CREATE INDEX ix_refresh_tokens_session_active
    ON refresh_tokens (session_id, expires_at DESC)
    WHERE revoked_at IS NULL AND consumed_at IS NULL AND deleted_at IS NULL;
CREATE INDEX ix_refresh_tokens_family
    ON refresh_tokens (family_id, issued_at DESC);

-- Customers ---------------------------------------------------------------------

CREATE TABLE customers (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    branch_id uuid,
    customer_code varchar(50) NOT NULL,
    display_name varchar(200) NOT NULL,
    customer_type varchar(20) NOT NULL DEFAULT 'person'
        CHECK (customer_type IN ('person', 'business')),
    status varchar(24) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'paused', 'closed')),
    preferred_language varchar(16),
    search_text text,
    opened_on date NOT NULL DEFAULT CURRENT_DATE,
    closed_on date,
    created_by_user_id uuid REFERENCES users (id) ON DELETE SET NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    FOREIGN KEY (business_id, branch_id)
        REFERENCES branches (business_id, id) ON DELETE RESTRICT,
    CHECK (closed_on IS NULL OR closed_on >= opened_on),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_customers_code_active
    ON customers (business_id, customer_code)
    WHERE deleted_at IS NULL;
CREATE INDEX ix_customers_branch_status_active
    ON customers (business_id, branch_id, status, display_name)
    WHERE deleted_at IS NULL;
CREATE INDEX ix_customers_name_trgm_active
    ON customers USING gin (display_name gin_trgm_ops)
    WHERE deleted_at IS NULL;
CREATE INDEX ix_customers_search_text_trgm_active
    ON customers USING gin (search_text gin_trgm_ops)
    WHERE search_text IS NOT NULL AND deleted_at IS NULL;

CREATE TABLE customer_addresses (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    customer_id uuid NOT NULL,
    address_type varchar(20) NOT NULL DEFAULT 'primary'
        CHECK (address_type IN ('primary', 'billing', 'service', 'other')),
    line1 varchar(240) NOT NULL,
    line2 varchar(240),
    locality varchar(160),
    city varchar(120),
    district varchar(120),
    state varchar(120),
    postal_code varchar(16),
    country_code char(2) NOT NULL DEFAULT 'IN'
        CHECK (country_code ~ '^[A-Z]{2}$'),
    latitude numeric(9, 6),
    longitude numeric(9, 6),
    is_primary boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    FOREIGN KEY (business_id, customer_id)
        REFERENCES customers (business_id, id) ON DELETE CASCADE,
    CHECK (latitude IS NULL OR latitude BETWEEN -90 AND 90),
    CHECK (longitude IS NULL OR longitude BETWEEN -180 AND 180),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_customer_primary_address_active
    ON customer_addresses (business_id, customer_id)
    WHERE is_primary AND deleted_at IS NULL;
CREATE INDEX ix_customer_addresses_customer_active
    ON customer_addresses (business_id, customer_id, address_type)
    WHERE deleted_at IS NULL;

CREATE TABLE customer_contacts (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    customer_id uuid NOT NULL,
    contact_type varchar(20) NOT NULL
        CHECK (contact_type IN ('phone', 'email', 'whatsapp', 'other')),
    label varchar(60),
    contact_value varchar(320) NOT NULL,
    normalized_value varchar(320) NOT NULL,
    is_primary boolean NOT NULL DEFAULT false,
    consent_status varchar(20) NOT NULL DEFAULT 'unknown'
        CHECK (consent_status IN ('unknown', 'granted', 'revoked')),
    consent_updated_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    FOREIGN KEY (business_id, customer_id)
        REFERENCES customers (business_id, id) ON DELETE CASCADE,
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_customer_contact_value_active
    ON customer_contacts (business_id, customer_id, contact_type, normalized_value)
    WHERE deleted_at IS NULL;
CREATE UNIQUE INDEX uq_customer_primary_contact_active
    ON customer_contacts (business_id, customer_id, contact_type)
    WHERE is_primary AND deleted_at IS NULL;
CREATE INDEX ix_customer_contacts_lookup_active
    ON customer_contacts (business_id, normalized_value)
    WHERE deleted_at IS NULL;

CREATE TABLE customer_notes (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    customer_id uuid NOT NULL,
    author_user_id uuid REFERENCES users (id) ON DELETE SET NULL,
    note_text text NOT NULL,
    visibility varchar(20) NOT NULL DEFAULT 'business'
        CHECK (visibility IN ('business', 'supervisors', 'author')),
    pinned boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    FOREIGN KEY (business_id, customer_id)
        REFERENCES customers (business_id, id) ON DELETE CASCADE,
    CHECK (length(btrim(note_text)) > 0),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE INDEX ix_customer_notes_customer_recent_active
    ON customer_notes (business_id, customer_id, created_at DESC)
    WHERE deleted_at IS NULL;

CREATE TABLE customer_documents (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    customer_id uuid NOT NULL,
    document_type varchar(60) NOT NULL,
    object_key varchar(512) NOT NULL,
    original_filename varchar(255),
    media_type varchar(120) NOT NULL,
    size_bytes bigint NOT NULL CHECK (size_bytes > 0),
    sha256 bytea NOT NULL CHECK (octet_length(sha256) = 32),
    encryption_key_reference varchar(255),
    uploaded_by_user_id uuid REFERENCES users (id) ON DELETE SET NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    FOREIGN KEY (business_id, customer_id)
        REFERENCES customers (business_id, id) ON DELETE CASCADE,
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_customer_documents_object_active
    ON customer_documents (business_id, object_key)
    WHERE deleted_at IS NULL;
CREATE INDEX ix_customer_documents_customer_active
    ON customer_documents (business_id, customer_id, document_type)
    WHERE deleted_at IS NULL;

-- Payment schedules, occurrences, assignments, and collections ------------------

CREATE TABLE collection_plans (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    customer_id uuid NOT NULL,
    branch_id uuid,
    plan_code varchar(60) NOT NULL,
    name varchar(160),
    expected_amount money_amount NOT NULL CHECK (expected_amount > 0),
    currency currency_code NOT NULL DEFAULT 'INR',
    frequency varchar(20) NOT NULL
        CHECK (frequency IN ('daily', 'weekly', 'monthly', 'custom')),
    interval_count smallint NOT NULL DEFAULT 1 CHECK (interval_count > 0),
    days_of_week smallint[],
    day_of_month smallint,
    custom_rule jsonb,
    starts_on date NOT NULL,
    ends_on date,
    timezone varchar(64) NOT NULL DEFAULT 'Asia/Kolkata',
    status varchar(20) NOT NULL DEFAULT 'active'
        CHECK (status IN ('draft', 'active', 'paused', 'completed', 'cancelled')),
    generated_through date,
    created_by_user_id uuid REFERENCES users (id) ON DELETE SET NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    FOREIGN KEY (business_id, customer_id)
        REFERENCES customers (business_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (business_id, branch_id)
        REFERENCES branches (business_id, id) ON DELETE RESTRICT,
    CHECK (ends_on IS NULL OR ends_on >= starts_on),
    CHECK (day_of_month IS NULL OR day_of_month BETWEEN 1 AND 31),
    CHECK (
        frequency <> 'weekly'
        OR (
            days_of_week IS NOT NULL
            AND cardinality(days_of_week) > 0
            AND days_of_week <@ ARRAY[1,2,3,4,5,6,7]::smallint[]
        )
    ),
    CHECK (frequency <> 'monthly' OR day_of_month IS NOT NULL),
    CHECK (frequency <> 'custom' OR custom_rule IS NOT NULL),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_collection_plans_code_active
    ON collection_plans (business_id, plan_code)
    WHERE deleted_at IS NULL;
CREATE INDEX ix_collection_plans_customer_status_active
    ON collection_plans (business_id, customer_id, status, starts_on)
    WHERE deleted_at IS NULL;
CREATE INDEX ix_collection_plans_generation_active
    ON collection_plans (business_id, status, generated_through)
    WHERE status = 'active' AND deleted_at IS NULL;

CREATE TABLE collection_schedule (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    plan_id uuid NOT NULL,
    customer_id uuid NOT NULL,
    branch_id uuid,
    occurrence_number integer NOT NULL CHECK (occurrence_number > 0),
    scheduled_for date NOT NULL,
    due_at timestamptz,
    expected_amount money_amount NOT NULL CHECK (expected_amount > 0),
    received_amount money_amount NOT NULL DEFAULT 0,
    currency currency_code NOT NULL DEFAULT 'INR',
    status varchar(20) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'partial', 'paid', 'skipped', 'cancelled')),
    resolution_reason varchar(120),
    resolved_at timestamptz,
    generated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    FOREIGN KEY (business_id, plan_id)
        REFERENCES collection_plans (business_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (business_id, customer_id)
        REFERENCES customers (business_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (business_id, branch_id)
        REFERENCES branches (business_id, id) ON DELETE RESTRICT,
    CHECK (received_amount <= expected_amount),
    CHECK (
        (status IN ('paid', 'skipped', 'cancelled') AND resolved_at IS NOT NULL)
        OR (status IN ('pending', 'partial'))
    ),
    CHECK (status <> 'paid' OR received_amount = expected_amount),
    CHECK (status <> 'partial' OR (received_amount > 0 AND received_amount < expected_amount)),
    CHECK (status NOT IN ('skipped', 'cancelled') OR received_amount = 0),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_collection_schedule_plan_occurrence_active
    ON collection_schedule (business_id, plan_id, occurrence_number)
    WHERE deleted_at IS NULL;
CREATE UNIQUE INDEX uq_collection_schedule_plan_date_active
    ON collection_schedule (business_id, plan_id, scheduled_for)
    WHERE deleted_at IS NULL;
CREATE INDEX ix_collection_schedule_daily_worklist_active
    ON collection_schedule (business_id, branch_id, scheduled_for, status, customer_id)
    INCLUDE (expected_amount, received_amount, currency)
    WHERE status IN ('pending', 'partial') AND deleted_at IS NULL;
CREATE INDEX ix_collection_schedule_customer_history_active
    ON collection_schedule (business_id, customer_id, scheduled_for DESC)
    WHERE deleted_at IS NULL;

CREATE TABLE assignments (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    employee_id uuid NOT NULL,
    customer_id uuid,
    occurrence_id uuid,
    assigned_by_user_id uuid REFERENCES users (id) ON DELETE SET NULL,
    valid_from timestamptz NOT NULL DEFAULT clock_timestamp(),
    valid_until timestamptz,
    priority smallint NOT NULL DEFAULT 0,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    FOREIGN KEY (business_id, employee_id)
        REFERENCES employees (business_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (business_id, customer_id)
        REFERENCES customers (business_id, id) ON DELETE CASCADE,
    FOREIGN KEY (business_id, occurrence_id)
        REFERENCES collection_schedule (business_id, id) ON DELETE CASCADE,
    CHECK (num_nonnulls(customer_id, occurrence_id) = 1),
    CHECK (valid_until IS NULL OR valid_until > valid_from),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE INDEX ix_assignments_employee_current_active
    ON assignments (business_id, employee_id, valid_from, valid_until)
    WHERE deleted_at IS NULL;
CREATE INDEX ix_assignments_customer_current_active
    ON assignments (business_id, customer_id, valid_from DESC)
    WHERE customer_id IS NOT NULL AND deleted_at IS NULL;
CREATE INDEX ix_assignments_occurrence_current_active
    ON assignments (business_id, occurrence_id, valid_from DESC)
    WHERE occurrence_id IS NOT NULL AND deleted_at IS NULL;

CREATE TABLE collections (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    occurrence_id uuid,
    plan_id uuid,
    customer_id uuid NOT NULL,
    branch_id uuid,
    collector_employee_id uuid,
    device_id uuid,
    client_mutation_id uuid NOT NULL,
    receipt_number varchar(80),
    amount_received money_amount NOT NULL CHECK (amount_received > 0),
    currency currency_code NOT NULL DEFAULT 'INR',
    payment_method varchar(24) NOT NULL
        CHECK (payment_method IN ('cash', 'upi', 'bank_transfer', 'card', 'cheque', 'other')),
    outcome varchar(20) NOT NULL
        CHECK (outcome IN ('full', 'partial', 'custom')),
    status varchar(20) NOT NULL DEFAULT 'recorded'
        CHECK (status IN ('recorded', 'voided', 'reversed')),
    collected_at timestamptz NOT NULL,
    business_date date NOT NULL,
    note text,
    recorded_by_user_id uuid NOT NULL REFERENCES users (id) ON DELETE RESTRICT,
    voided_at timestamptz,
    voided_by_user_id uuid REFERENCES users (id) ON DELETE RESTRICT,
    void_reason varchar(240),
    synced_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    FOREIGN KEY (business_id, occurrence_id)
        REFERENCES collection_schedule (business_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (business_id, plan_id)
        REFERENCES collection_plans (business_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (business_id, customer_id)
        REFERENCES customers (business_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (business_id, branch_id)
        REFERENCES branches (business_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (business_id, collector_employee_id)
        REFERENCES employees (business_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (business_id, device_id)
        REFERENCES devices (business_id, id) ON DELETE SET NULL (device_id),
    CHECK (
        (status = 'voided' AND voided_at IS NOT NULL AND void_reason IS NOT NULL)
        OR (status <> 'voided' AND voided_at IS NULL)
    ),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_collections_client_mutation
    ON collections (business_id, client_mutation_id);
CREATE UNIQUE INDEX uq_collections_receipt_active
    ON collections (business_id, receipt_number)
    WHERE receipt_number IS NOT NULL AND deleted_at IS NULL;
CREATE INDEX ix_collections_customer_history_active
    ON collections (business_id, customer_id, collected_at DESC, id)
    INCLUDE (amount_received, currency, status, payment_method)
    WHERE deleted_at IS NULL;
CREATE INDEX ix_collections_occurrence_active
    ON collections (business_id, occurrence_id, collected_at)
    WHERE occurrence_id IS NOT NULL AND deleted_at IS NULL;
CREATE INDEX ix_collections_daily_report_active
    ON collections (business_id, branch_id, business_date, status, collector_employee_id)
    INCLUDE (amount_received, currency)
    WHERE deleted_at IS NULL;
CREATE INDEX ix_collections_collector_recent_active
    ON collections (business_id, collector_employee_id, collected_at DESC)
    WHERE collector_employee_id IS NOT NULL AND deleted_at IS NULL;
CREATE INDEX ix_collections_collected_at_brin
    ON collections USING brin (collected_at) WITH (pages_per_range = 64);

CREATE FUNCTION protect_collection_financial_fields()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF (
        NEW.business_id,
        NEW.occurrence_id,
        NEW.plan_id,
        NEW.customer_id,
        NEW.amount_received,
        NEW.currency,
        NEW.payment_method,
        NEW.collected_at,
        NEW.business_date,
        NEW.recorded_by_user_id,
        NEW.client_mutation_id
    ) IS DISTINCT FROM (
        OLD.business_id,
        OLD.occurrence_id,
        OLD.plan_id,
        OLD.customer_id,
        OLD.amount_received,
        OLD.currency,
        OLD.payment_method,
        OLD.collected_at,
        OLD.business_date,
        OLD.recorded_by_user_id,
        OLD.client_mutation_id
    ) THEN
        RAISE EXCEPTION 'Collection financial facts are immutable; create an adjustment';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_collections_financial_immutability
BEFORE UPDATE ON collections
FOR EACH ROW EXECUTE FUNCTION protect_collection_financial_fields();

CREATE TABLE collection_adjustments (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    collection_id uuid NOT NULL,
    adjustment_type varchar(24) NOT NULL
        CHECK (adjustment_type IN ('correction', 'reversal', 'allocation')),
    amount_delta numeric(16, 2) NOT NULL CHECK (amount_delta <> 0),
    reason_code varchar(60) NOT NULL,
    reason_text text,
    requested_by_user_id uuid NOT NULL REFERENCES users (id) ON DELETE RESTRICT,
    approved_by_user_id uuid REFERENCES users (id) ON DELETE RESTRICT,
    approved_at timestamptz,
    effective_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    client_mutation_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    FOREIGN KEY (business_id, collection_id)
        REFERENCES collections (business_id, id) ON DELETE RESTRICT,
    CHECK ((approved_by_user_id IS NULL) = (approved_at IS NULL)),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_collection_adjustments_mutation
    ON collection_adjustments (business_id, client_mutation_id);
CREATE INDEX ix_collection_adjustments_collection_active
    ON collection_adjustments (business_id, collection_id, effective_at)
    WHERE deleted_at IS NULL;

CREATE TABLE payment_transactions (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    collection_id uuid NOT NULL,
    transaction_type varchar(24) NOT NULL DEFAULT 'record'
        CHECK (transaction_type IN ('record', 'provider_payment', 'refund', 'chargeback')),
    provider varchar(60),
    provider_reference varchar(180),
    amount money_amount NOT NULL CHECK (amount > 0),
    currency currency_code NOT NULL DEFAULT 'INR',
    status varchar(24) NOT NULL
        CHECK (status IN ('pending', 'succeeded', 'failed', 'cancelled', 'refunded')),
    occurred_at timestamptz NOT NULL,
    settled_at timestamptz,
    failure_code varchar(80),
    metadata jsonb NOT NULL DEFAULT '{}'::jsonb
        CHECK (jsonb_typeof(metadata) = 'object'),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    FOREIGN KEY (business_id, collection_id)
        REFERENCES collections (business_id, id) ON DELETE RESTRICT,
    CHECK (settled_at IS NULL OR settled_at >= occurred_at),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_payment_transactions_provider_reference_active
    ON payment_transactions (business_id, provider, provider_reference)
    WHERE provider IS NOT NULL
      AND provider_reference IS NOT NULL
      AND deleted_at IS NULL;
CREATE INDEX ix_payment_transactions_collection_active
    ON payment_transactions (business_id, collection_id, occurred_at)
    WHERE deleted_at IS NULL;
CREATE INDEX ix_payment_transactions_settlement_active
    ON payment_transactions (business_id, status, occurred_at)
    INCLUDE (amount, currency)
    WHERE deleted_at IS NULL;

CREATE TABLE pending_collections (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    occurrence_id uuid NOT NULL,
    customer_id uuid NOT NULL,
    assigned_employee_id uuid,
    scheduled_for date NOT NULL,
    expected_amount money_amount NOT NULL,
    received_amount money_amount NOT NULL DEFAULT 0,
    remaining_amount money_amount NOT NULL,
    currency currency_code NOT NULL DEFAULT 'INR',
    pending_status varchar(20) NOT NULL DEFAULT 'pending'
        CHECK (pending_status IN ('pending', 'partial', 'overdue', 'deferred')),
    next_attempt_on date,
    reason_code varchar(60),
    projection_updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    FOREIGN KEY (business_id, occurrence_id)
        REFERENCES collection_schedule (business_id, id) ON DELETE CASCADE,
    FOREIGN KEY (business_id, customer_id)
        REFERENCES customers (business_id, id) ON DELETE CASCADE,
    FOREIGN KEY (business_id, assigned_employee_id)
        REFERENCES employees (business_id, id) ON DELETE SET NULL (assigned_employee_id),
    CHECK (received_amount <= expected_amount),
    CHECK (remaining_amount = expected_amount - received_amount),
    CHECK (remaining_amount > 0),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_pending_collections_occurrence_active
    ON pending_collections (business_id, occurrence_id)
    WHERE deleted_at IS NULL;
CREATE INDEX ix_pending_collections_worklist_active
    ON pending_collections (
        business_id,
        assigned_employee_id,
        scheduled_for,
        pending_status,
        customer_id
    )
    INCLUDE (remaining_amount, currency)
    WHERE deleted_at IS NULL;

-- Expenses and reporting snapshots ----------------------------------------------

CREATE TABLE expenses (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    branch_id uuid,
    employee_id uuid,
    expense_date date NOT NULL,
    category varchar(80) NOT NULL,
    description varchar(500) NOT NULL,
    amount money_amount NOT NULL CHECK (amount > 0),
    currency currency_code NOT NULL DEFAULT 'INR',
    payment_method varchar(24)
        CHECK (payment_method IS NULL OR payment_method IN (
            'cash', 'upi', 'bank_transfer', 'card', 'cheque', 'other'
        )),
    receipt_object_key varchar(512),
    receipt_sha256 bytea,
    approval_status varchar(20) NOT NULL DEFAULT 'pending'
        CHECK (approval_status IN ('pending', 'approved', 'rejected', 'voided')),
    submitted_by_user_id uuid NOT NULL REFERENCES users (id) ON DELETE RESTRICT,
    approved_by_user_id uuid REFERENCES users (id) ON DELETE RESTRICT,
    approved_at timestamptz,
    client_mutation_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    FOREIGN KEY (business_id, branch_id)
        REFERENCES branches (business_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (business_id, employee_id)
        REFERENCES employees (business_id, id) ON DELETE RESTRICT,
    CHECK ((approved_by_user_id IS NULL) = (approved_at IS NULL)),
    CHECK (receipt_sha256 IS NULL OR octet_length(receipt_sha256) = 32),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_expenses_client_mutation
    ON expenses (business_id, client_mutation_id);
CREATE INDEX ix_expenses_daily_report_active
    ON expenses (business_id, branch_id, expense_date, approval_status)
    INCLUDE (amount, currency)
    WHERE deleted_at IS NULL;

CREATE TABLE daily_reports (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    branch_id uuid,
    employee_id uuid,
    report_date date NOT NULL,
    currency currency_code NOT NULL DEFAULT 'INR',
    expected_count integer NOT NULL DEFAULT 0 CHECK (expected_count >= 0),
    completed_count integer NOT NULL DEFAULT 0 CHECK (completed_count >= 0),
    partial_count integer NOT NULL DEFAULT 0 CHECK (partial_count >= 0),
    pending_count integer NOT NULL DEFAULT 0 CHECK (pending_count >= 0),
    expected_amount money_amount NOT NULL DEFAULT 0,
    collected_amount money_amount NOT NULL DEFAULT 0,
    pending_amount money_amount NOT NULL DEFAULT 0,
    expense_amount money_amount NOT NULL DEFAULT 0,
    generated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    generation_version integer NOT NULL DEFAULT 1 CHECK (generation_version > 0),
    source_watermark timestamptz NOT NULL,
    is_final boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE NULLS NOT DISTINCT (
        business_id, branch_id, employee_id, report_date, currency
    ),
    FOREIGN KEY (business_id, branch_id)
        REFERENCES branches (business_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (business_id, employee_id)
        REFERENCES employees (business_id, id) ON DELETE RESTRICT,
    CHECK (completed_count + partial_count + pending_count <= expected_count),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE INDEX ix_daily_reports_business_date_active
    ON daily_reports (business_id, report_date DESC, branch_id, employee_id)
    WHERE deleted_at IS NULL;

CREATE TABLE monthly_reports (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    branch_id uuid,
    employee_id uuid,
    report_month date NOT NULL CHECK (date_trunc('month', report_month)::date = report_month),
    currency currency_code NOT NULL DEFAULT 'INR',
    expected_count bigint NOT NULL DEFAULT 0 CHECK (expected_count >= 0),
    completed_count bigint NOT NULL DEFAULT 0 CHECK (completed_count >= 0),
    partial_count bigint NOT NULL DEFAULT 0 CHECK (partial_count >= 0),
    pending_count bigint NOT NULL DEFAULT 0 CHECK (pending_count >= 0),
    expected_amount money_amount NOT NULL DEFAULT 0,
    collected_amount money_amount NOT NULL DEFAULT 0,
    pending_amount money_amount NOT NULL DEFAULT 0,
    expense_amount money_amount NOT NULL DEFAULT 0,
    generated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    generation_version integer NOT NULL DEFAULT 1 CHECK (generation_version > 0),
    source_watermark timestamptz NOT NULL,
    is_final boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE NULLS NOT DISTINCT (
        business_id, branch_id, employee_id, report_month, currency
    ),
    FOREIGN KEY (business_id, branch_id)
        REFERENCES branches (business_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (business_id, employee_id)
        REFERENCES employees (business_id, id) ON DELETE RESTRICT,
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE INDEX ix_monthly_reports_business_month_active
    ON monthly_reports (business_id, report_month DESC, branch_id, employee_id)
    WHERE deleted_at IS NULL;

CREATE TABLE yearly_reports (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    branch_id uuid,
    employee_id uuid,
    report_year smallint NOT NULL CHECK (report_year BETWEEN 2000 AND 2200),
    currency currency_code NOT NULL DEFAULT 'INR',
    expected_count bigint NOT NULL DEFAULT 0 CHECK (expected_count >= 0),
    completed_count bigint NOT NULL DEFAULT 0 CHECK (completed_count >= 0),
    partial_count bigint NOT NULL DEFAULT 0 CHECK (partial_count >= 0),
    pending_count bigint NOT NULL DEFAULT 0 CHECK (pending_count >= 0),
    expected_amount money_amount NOT NULL DEFAULT 0,
    collected_amount money_amount NOT NULL DEFAULT 0,
    pending_amount money_amount NOT NULL DEFAULT 0,
    expense_amount money_amount NOT NULL DEFAULT 0,
    generated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    generation_version integer NOT NULL DEFAULT 1 CHECK (generation_version > 0),
    source_watermark timestamptz NOT NULL,
    is_final boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE NULLS NOT DISTINCT (
        business_id, branch_id, employee_id, report_year, currency
    ),
    FOREIGN KEY (business_id, branch_id)
        REFERENCES branches (business_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (business_id, employee_id)
        REFERENCES employees (business_id, id) ON DELETE RESTRICT,
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE INDEX ix_yearly_reports_business_year_active
    ON yearly_reports (business_id, report_year DESC, branch_id, employee_id)
    WHERE deleted_at IS NULL;

-- Notifications, synchronization, settings, and audit ---------------------------

CREATE TABLE notifications (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid REFERENCES businesses (id) ON DELETE CASCADE,
    user_id uuid NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    notification_type varchar(80) NOT NULL,
    title varchar(200) NOT NULL,
    body text NOT NULL,
    data jsonb NOT NULL DEFAULT '{}'::jsonb
        CHECK (jsonb_typeof(data) = 'object'),
    priority varchar(16) NOT NULL DEFAULT 'normal'
        CHECK (priority IN ('low', 'normal', 'high')),
    channel varchar(16) NOT NULL DEFAULT 'in_app'
        CHECK (channel IN ('in_app', 'push', 'email', 'sms')),
    delivery_status varchar(20) NOT NULL DEFAULT 'queued'
        CHECK (delivery_status IN ('queued', 'sent', 'delivered', 'failed', 'cancelled')),
    scheduled_at timestamptz,
    sent_at timestamptz,
    read_at timestamptz,
    expires_at timestamptz,
    deduplication_key varchar(180),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    CHECK (sent_at IS NULL OR sent_at >= created_at),
    CHECK (read_at IS NULL OR read_at >= created_at),
    CHECK (expires_at IS NULL OR expires_at > created_at),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_notifications_dedup_active
    ON notifications (user_id, deduplication_key)
    WHERE deduplication_key IS NOT NULL AND deleted_at IS NULL;
CREATE INDEX ix_notifications_user_inbox_active
    ON notifications (user_id, read_at, created_at DESC)
    WHERE deleted_at IS NULL;
CREATE INDEX ix_notifications_delivery_queue_active
    ON notifications (delivery_status, scheduled_at, created_at)
    WHERE delivery_status = 'queued' AND deleted_at IS NULL;

CREATE TABLE sync_queue (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    user_id uuid NOT NULL REFERENCES users (id) ON DELETE RESTRICT,
    device_id uuid NOT NULL,
    mutation_id uuid NOT NULL,
    entity_type varchar(80) NOT NULL,
    entity_id uuid NOT NULL,
    operation varchar(16) NOT NULL
        CHECK (operation IN ('create', 'update', 'delete', 'adjust')),
    base_version bigint CHECK (base_version IS NULL OR base_version > 0),
    payload jsonb NOT NULL CHECK (jsonb_typeof(payload) = 'object'),
    payload_hash bytea NOT NULL CHECK (octet_length(payload_hash) = 32),
    status varchar(20) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'processing', 'applied', 'conflict', 'rejected', 'failed')),
    attempt_count integer NOT NULL DEFAULT 0 CHECK (attempt_count >= 0),
    next_attempt_at timestamptz,
    locked_at timestamptz,
    locked_by varchar(120),
    applied_at timestamptz,
    error_code varchar(100),
    error_detail jsonb,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    FOREIGN KEY (business_id, device_id)
        REFERENCES devices (business_id, id) ON DELETE RESTRICT,
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_sync_queue_device_mutation
    ON sync_queue (business_id, device_id, mutation_id);
CREATE INDEX ix_sync_queue_worker
    ON sync_queue (status, next_attempt_at, created_at)
    WHERE status IN ('pending', 'failed') AND deleted_at IS NULL;
CREATE INDEX ix_sync_queue_entity
    ON sync_queue (business_id, entity_type, entity_id, created_at DESC);
CREATE INDEX ix_sync_queue_device_status
    ON sync_queue (business_id, device_id, status, created_at DESC);

CREATE TABLE sync_change_log (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    change_sequence bigint GENERATED ALWAYS AS IDENTITY,
    entity_type varchar(80) NOT NULL,
    entity_id uuid NOT NULL,
    operation varchar(16) NOT NULL
        CHECK (operation IN ('upsert', 'delete')),
    entity_version bigint NOT NULL CHECK (entity_version > 0),
    changed_fields text[],
    payload jsonb NOT NULL CHECK (jsonb_typeof(payload) = 'object'),
    source_mutation_id uuid,
    changed_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    UNIQUE (business_id, change_sequence),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE INDEX ix_sync_change_log_pull
    ON sync_change_log (business_id, change_sequence)
    INCLUDE (entity_type, entity_id, operation, entity_version);
CREATE INDEX ix_sync_change_log_entity
    ON sync_change_log (business_id, entity_type, entity_id, change_sequence DESC);
CREATE INDEX ix_sync_change_log_changed_at_brin
    ON sync_change_log USING brin (changed_at) WITH (pages_per_range = 64);

CREATE TABLE sync_cursors (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid NOT NULL REFERENCES businesses (id) ON DELETE CASCADE,
    device_id uuid NOT NULL,
    last_pulled_sequence bigint NOT NULL DEFAULT 0 CHECK (last_pulled_sequence >= 0),
    last_pull_at timestamptz,
    last_push_at timestamptz,
    full_resync_required boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE (business_id, id),
    FOREIGN KEY (business_id, device_id)
        REFERENCES devices (business_id, id) ON DELETE CASCADE,
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE UNIQUE INDEX uq_sync_cursors_device_active
    ON sync_cursors (business_id, device_id)
    WHERE deleted_at IS NULL;

CREATE TABLE audit_logs (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid REFERENCES businesses (id) ON DELETE RESTRICT,
    actor_user_id uuid REFERENCES users (id) ON DELETE SET NULL,
    actor_employee_id uuid,
    actor_device_id uuid,
    action varchar(120) NOT NULL,
    entity_type varchar(80) NOT NULL,
    entity_id uuid,
    request_id varchar(128),
    source varchar(24) NOT NULL
        CHECK (source IN ('api', 'mobile_sync', 'worker', 'admin', 'system')),
    result varchar(20) NOT NULL
        CHECK (result IN ('succeeded', 'denied', 'failed')),
    reason_code varchar(100),
    old_values jsonb,
    new_values jsonb,
    metadata jsonb NOT NULL DEFAULT '{}'::jsonb
        CHECK (jsonb_typeof(metadata) = 'object'),
    ip_address inet,
    occurred_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    FOREIGN KEY (business_id, actor_employee_id)
        REFERENCES employees (business_id, id) ON DELETE SET NULL (actor_employee_id),
    FOREIGN KEY (business_id, actor_device_id)
        REFERENCES devices (business_id, id) ON DELETE SET NULL (actor_device_id),
    CHECK (old_values IS NULL OR jsonb_typeof(old_values) = 'object'),
    CHECK (new_values IS NULL OR jsonb_typeof(new_values) = 'object'),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE INDEX ix_audit_logs_business_time
    ON audit_logs (business_id, occurred_at DESC, id);
CREATE INDEX ix_audit_logs_entity
    ON audit_logs (business_id, entity_type, entity_id, occurred_at DESC)
    WHERE entity_id IS NOT NULL;
CREATE INDEX ix_audit_logs_actor
    ON audit_logs (business_id, actor_user_id, occurred_at DESC)
    WHERE actor_user_id IS NOT NULL;
CREATE INDEX ix_audit_logs_request
    ON audit_logs (request_id)
    WHERE request_id IS NOT NULL;
CREATE INDEX ix_audit_logs_occurred_at_brin
    ON audit_logs USING brin (occurred_at) WITH (pages_per_range = 64);

CREATE FUNCTION protect_audit_log()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF current_setting('app.allow_audit_maintenance', true) IS DISTINCT FROM 'on' THEN
        RAISE EXCEPTION 'Audit logs are append-only';
    END IF;
    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_audit_logs_append_only
BEFORE UPDATE OR DELETE ON audit_logs
FOR EACH ROW EXECUTE FUNCTION protect_audit_log();

CREATE TABLE app_settings (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id uuid REFERENCES businesses (id) ON DELETE CASCADE,
    user_id uuid REFERENCES users (id) ON DELETE CASCADE,
    setting_key varchar(160) NOT NULL,
    setting_value jsonb NOT NULL,
    value_schema_version integer NOT NULL DEFAULT 1 CHECK (value_schema_version > 0),
    is_sensitive boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0),
    UNIQUE NULLS NOT DISTINCT (business_id, user_id, setting_key),
    CHECK (setting_key ~ '^[a-z][a-z0-9_.:-]+$'),
    CHECK (business_id IS NOT NULL OR user_id IS NULL),
    CHECK (deleted_at IS NULL OR deleted_at >= created_at)
);

CREATE INDEX ix_app_settings_business_active
    ON app_settings (business_id, setting_key)
    WHERE deleted_at IS NULL;
CREATE INDEX ix_app_settings_user_active
    ON app_settings (user_id, setting_key)
    WHERE user_id IS NOT NULL AND deleted_at IS NULL;

-- Traceable history view. Adjustments are represented explicitly, never by
-- overwriting the original Collection amount.
CREATE VIEW customer_payment_history AS
SELECT
    c.business_id,
    c.customer_id,
    c.id AS collection_id,
    c.occurrence_id,
    c.collected_at AS occurred_at,
    c.amount_received
        + COALESCE(SUM(a.amount_delta) FILTER (WHERE a.deleted_at IS NULL), 0)
        AS effective_amount,
    c.currency,
    c.payment_method,
    c.status,
    c.receipt_number,
    c.row_version
FROM collections AS c
LEFT JOIN collection_adjustments AS a
    ON a.business_id = c.business_id
   AND a.collection_id = c.id
WHERE c.deleted_at IS NULL
GROUP BY c.id;

-- Metadata triggers --------------------------------------------------------------

DO $$
DECLARE
    table_name text;
BEGIN
    FOREACH table_name IN ARRAY ARRAY[
        'users', 'permissions', 'roles', 'role_permissions', 'businesses',
        'user_roles', 'branches', 'employees', 'devices', 'user_sessions',
        'refresh_tokens', 'customers', 'customer_addresses', 'customer_contacts',
        'customer_notes', 'customer_documents', 'collection_plans',
        'collection_schedule', 'assignments', 'collections',
        'collection_adjustments', 'payment_transactions', 'pending_collections',
        'expenses', 'daily_reports', 'monthly_reports', 'yearly_reports',
        'notifications', 'sync_queue', 'sync_change_log', 'sync_cursors',
        'audit_logs', 'app_settings'
    ]
    LOOP
        EXECUTE format(
            'CREATE TRIGGER %I BEFORE UPDATE ON %I '
            'FOR EACH ROW EXECUTE FUNCTION set_record_metadata()',
            'trg_' || table_name || '_metadata',
            table_name
        );
    END LOOP;
END;
$$;

-- Row-level tenant isolation -----------------------------------------------------

ALTER TABLE businesses ENABLE ROW LEVEL SECURITY;
ALTER TABLE businesses FORCE ROW LEVEL SECURITY;
CREATE POLICY businesses_tenant_isolation ON businesses
    USING (id = current_business_id())
    WITH CHECK (id = current_business_id());

DO $$
DECLARE
    table_name text;
BEGIN
    FOREACH table_name IN ARRAY ARRAY[
        'branches', 'employees', 'devices', 'user_sessions', 'customers',
        'customer_addresses', 'customer_contacts', 'customer_notes',
        'customer_documents', 'collection_plans', 'collection_schedule',
        'assignments', 'collections', 'collection_adjustments',
        'payment_transactions', 'pending_collections', 'expenses',
        'daily_reports', 'monthly_reports', 'yearly_reports', 'notifications',
        'sync_queue', 'sync_change_log', 'sync_cursors', 'audit_logs',
        'app_settings', 'user_roles'
    ]
    LOOP
        EXECUTE format('ALTER TABLE %I ENABLE ROW LEVEL SECURITY', table_name);
        EXECUTE format('ALTER TABLE %I FORCE ROW LEVEL SECURITY', table_name);
        EXECUTE format(
            'CREATE POLICY tenant_isolation ON %I '
            'USING (business_id = current_business_id()) '
            'WITH CHECK (business_id = current_business_id())',
            table_name
        );
    END LOOP;
END;
$$;

-- Global roles are visible to all authenticated tenants; tenant-defined roles
-- remain isolated. Role writes require a matching tenant.
ALTER TABLE roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE roles FORCE ROW LEVEL SECURITY;
CREATE POLICY roles_tenant_read ON roles
    FOR SELECT
    USING (business_id IS NULL OR business_id = current_business_id());
CREATE POLICY roles_tenant_write ON roles
    FOR ALL
    USING (business_id = current_business_id())
    WITH CHECK (business_id = current_business_id());

COMMIT;
