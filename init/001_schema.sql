-- Automaticare Database Schema
-- PostgreSQL 16

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================
-- ENUM TYPES
-- ============================================================
CREATE TYPE user_role         AS ENUM ('Customer','Mekanik','Driver','Bengkel','CS','Admin');
CREATE TYPE mitra_status      AS ENUM ('Pending','Verified','Suspended','Rejected');
CREATE TYPE mitra_tier        AS ENUM ('Silver','Gold','Platinum');
CREATE TYPE mitra_staff_role  AS ENUM ('SA-Mitra','Admin-Mitra','Mechanic');
CREATE TYPE transmission      AS ENUM ('AT','MT','CVT');
CREATE TYPE fuel_type         AS ENUM ('Bensin','Diesel','Electric','Hybrid');
CREATE TYPE part_category     AS ENUM ('Oli','Rem','Filter','Jasa','Electrical','Suspension','Body','Coolant','Tire','Battery');
CREATE TYPE rfid_status       AS ENUM ('In_Warehouse','In_Transit','Installed','Scrapped');
CREATE TYPE service_channel   AS ENUM ('Oto-Home','Oto-Drop','SOS','POS','B2B');
CREATE TYPE order_status      AS ENUM ('Booking','Accepted','Ongoing','Quality_Check','Done','Canceled','Disputed');
CREATE TYPE tx_direction      AS ENUM ('credit','debit');
CREATE TYPE wallet_tx_type    AS ENUM ('Income','Commission','Withdrawal','Procurement','Refund','EscrowRelease');
CREATE TYPE withdrawal_status AS ENUM ('Pending','Approved','Processing','Transferred','Rejected');
CREATE TYPE warranty_status   AS ENUM ('Active','Expiring','Expired','Claimed');
CREATE TYPE reminder_severity AS ENUM ('info','warning','critical');
CREATE TYPE dispute_status    AS ENUM ('Open','Investigating','Resolved','Rejected');

-- ============================================================
-- IDENTITY & AUTH
-- ============================================================
CREATE TABLE users (
    id         UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    phone      VARCHAR(20) UNIQUE,
    name       VARCHAR(150),
    email      VARCHAR(255) UNIQUE,
    role       user_role   NOT NULL DEFAULT 'Customer',
    avatar_url TEXT,
    is_active  BOOLEAN     NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

CREATE TABLE otp_sessions (
    id         UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    phone      VARCHAR(20),
    email      VARCHAR(255),
    otp_code   VARCHAR(6)   NOT NULL,
    expires_at TIMESTAMPTZ  NOT NULL,
    used       BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE refresh_tokens (
    id         UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id    UUID        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token_hash VARCHAR(255) NOT NULL UNIQUE,
    expires_at TIMESTAMPTZ NOT NULL,
    revoked    BOOLEAN     NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- PARTNER (MITRA)
-- ============================================================
CREATE TABLE mitras (
    id              UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_user_id   UUID           NOT NULL REFERENCES users(id),
    name            VARCHAR(200)   NOT NULL,
    status          mitra_status   NOT NULL DEFAULT 'Pending',
    tier            mitra_tier     NOT NULL DEFAULT 'Silver',
    address         TEXT,
    city            VARCHAR(100),
    lat             DECIMAL(10,8),
    lng             DECIMAL(11,8),
    phone           VARCHAR(20),
    commission_rate DECIMAL(5,4)   NOT NULL DEFAULT 0.0500,
    rating          DECIMAL(3,2)   DEFAULT 0,
    total_reviews   INT            NOT NULL DEFAULT 0,
    created_at      TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
    deleted_at      TIMESTAMPTZ
);

CREATE TABLE mitra_documents (
    id         UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    mitra_id   UUID        NOT NULL REFERENCES mitras(id) ON DELETE CASCADE,
    doc_type   VARCHAR(50) NOT NULL,
    file_url   TEXT        NOT NULL,
    verified   BOOLEAN     NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE mitra_staff (
    id         UUID             PRIMARY KEY DEFAULT gen_random_uuid(),
    mitra_id   UUID             NOT NULL REFERENCES mitras(id) ON DELETE CASCADE,
    user_id    UUID             NOT NULL REFERENCES users(id),
    role       mitra_staff_role NOT NULL DEFAULT 'Mechanic',
    is_active  BOOLEAN          NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ      NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

CREATE TABLE service_pits (
    id          UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    mitra_id    UUID        NOT NULL REFERENCES mitras(id) ON DELETE CASCADE,
    name        VARCHAR(100) NOT NULL,
    is_active   BOOLEAN     NOT NULL DEFAULT TRUE,
    is_occupied BOOLEAN     NOT NULL DEFAULT FALSE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- VEHICLES
-- ============================================================
CREATE TABLE vehicle_brands (
    id         UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    name       VARCHAR(100) NOT NULL UNIQUE,
    logo_url   TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE vehicle_models (
    id           UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    brand_id     UUID         NOT NULL REFERENCES vehicle_brands(id),
    name         VARCHAR(150) NOT NULL,
    year_from    SMALLINT,
    year_to      SMALLINT,
    transmission transmission,
    fuel_type    fuel_type,
    created_at   TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE customer_vehicles (
    id               UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_user_id UUID        NOT NULL REFERENCES users(id),
    brand            VARCHAR(100) NOT NULL,
    model_name       VARCHAR(150) NOT NULL,
    year             SMALLINT    NOT NULL,
    plate            VARCHAR(20) NOT NULL UNIQUE,
    fuel_type        fuel_type,
    current_mileage  INT         NOT NULL DEFAULT 0,
    oil_life_pct     SMALLINT    DEFAULT 100,
    tire_wear_pct    SMALLINT    DEFAULT 100,
    brake_wear_pct   SMALLINT    DEFAULT 100,
    is_primary       BOOLEAN     NOT NULL DEFAULT FALSE,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at       TIMESTAMPTZ
);

-- ============================================================
-- PARTS & INVENTORY
-- ============================================================
CREATE TABLE skus (
    id          UUID          PRIMARY KEY DEFAULT gen_random_uuid(),
    sku_code    VARCHAR(50)   NOT NULL UNIQUE,
    name        VARCHAR(200)  NOT NULL,
    category    part_category NOT NULL,
    unit        VARCHAR(20)   NOT NULL DEFAULT 'pcs',
    base_price  BIGINT        NOT NULL DEFAULT 0,
    description TEXT,
    is_active   BOOLEAN       NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

CREATE TABLE sku_compatibility (
    id         UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    sku_id     UUID        NOT NULL REFERENCES skus(id) ON DELETE CASCADE,
    brand      VARCHAR(100),
    model_name VARCHAR(150),
    year_from  SMALLINT,
    year_to    SMALLINT,
    notes      TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE mitra_inventory (
    id           UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    mitra_id     UUID        NOT NULL REFERENCES mitras(id) ON DELETE CASCADE,
    sku_id       UUID        NOT NULL REFERENCES skus(id),
    qty          INT         NOT NULL DEFAULT 0,
    retail_price BIGINT      NOT NULL DEFAULT 0,
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(mitra_id, sku_id)
);

CREATE TABLE rfid_batches (
    id         UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    sku_id     UUID        NOT NULL REFERENCES skus(id),
    qty        INT         NOT NULL,
    supplier   VARCHAR(200),
    notes      TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE rfid_tags (
    rfid_uid           VARCHAR(50)  PRIMARY KEY,
    batch_id           UUID         NOT NULL REFERENCES rfid_batches(id),
    sku_id             UUID         NOT NULL REFERENCES skus(id),
    status             rfid_status  NOT NULL DEFAULT 'In_Warehouse',
    vehicle_plate      VARCHAR(20),
    installed_at       TIMESTAMPTZ,
    installed_order_id UUID,
    registered_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE b2b_catalog (
    id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    sku_id          UUID        NOT NULL REFERENCES skus(id),
    wholesale_price BIGINT      NOT NULL,
    min_qty         INT         NOT NULL DEFAULT 1,
    is_active       BOOLEAN     NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE procurement_orders (
    id           UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    mitra_id     UUID        NOT NULL REFERENCES mitras(id),
    status       VARCHAR(30) NOT NULL DEFAULT 'Pending',
    total_amount BIGINT      NOT NULL DEFAULT 0,
    notes        TEXT,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE procurement_order_items (
    id                   UUID   PRIMARY KEY DEFAULT gen_random_uuid(),
    procurement_order_id UUID   NOT NULL REFERENCES procurement_orders(id) ON DELETE CASCADE,
    sku_id               UUID   NOT NULL REFERENCES skus(id),
    qty                  INT    NOT NULL,
    unit_price           BIGINT NOT NULL,
    subtotal             BIGINT NOT NULL
);

-- ============================================================
-- SERVICE PACKAGES
-- ============================================================
CREATE TABLE service_packages (
    id           UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    mitra_id     UUID        NOT NULL REFERENCES mitras(id) ON DELETE CASCADE,
    name         VARCHAR(200) NOT NULL,
    description  TEXT,
    price        BIGINT      NOT NULL,
    duration_min INT,
    is_active    BOOLEAN     NOT NULL DEFAULT TRUE,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- ORDERS
-- ============================================================
CREATE TABLE orders (
    id                UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    order_number      VARCHAR(30)     NOT NULL UNIQUE,
    customer_user_id  UUID            NOT NULL REFERENCES users(id),
    mitra_id          UUID            REFERENCES mitras(id),
    mechanic_staff_id UUID            REFERENCES mitra_staff(id),
    vehicle_id        UUID            REFERENCES customer_vehicles(id),
    vehicle_plate     VARCHAR(20),
    service_channel   service_channel NOT NULL,
    status            order_status    NOT NULL DEFAULT 'Booking',
    scheduled_at      TIMESTAMPTZ,
    completed_at      TIMESTAMPTZ,
    customer_address  TEXT,
    subtotal          BIGINT          NOT NULL DEFAULT 0,
    tax_amount        BIGINT          NOT NULL DEFAULT 0,
    discount_amount   BIGINT          NOT NULL DEFAULT 0,
    total_amount      BIGINT          NOT NULL DEFAULT 0,
    pit_id            UUID            REFERENCES service_pits(id),
    created_at        TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at        TIMESTAMPTZ     NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_orders_mitra_status   ON orders (mitra_id, status, created_at DESC);
CREATE INDEX idx_orders_customer_date  ON orders (customer_user_id, created_at DESC);

CREATE TABLE order_items (
    id         UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id   UUID        NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    sku_id     UUID        REFERENCES skus(id),
    part_name  VARCHAR(200) NOT NULL,
    qty        INT         NOT NULL DEFAULT 1,
    unit_price BIGINT      NOT NULL,
    subtotal   BIGINT      NOT NULL,
    rfid_uid   VARCHAR(50),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE order_inspections (
    id          UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id    UUID        NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    mechanic_id UUID        REFERENCES mitra_staff(id),
    notes       TEXT,
    photos      JSONB       DEFAULT '[]',
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE order_ratings (
    id         UUID     PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id   UUID     NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    rating     SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment    TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- SERVICE RECORDS
-- ============================================================
CREATE TABLE service_records (
    id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id      UUID        NOT NULL REFERENCES orders(id),
    vehicle_plate VARCHAR(20) NOT NULL,
    mileage_in    INT,
    mileage_out   INT,
    notes         TEXT,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- FINANCE
-- ============================================================
CREATE TABLE wallets (
    id                UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_id          UUID        NOT NULL UNIQUE,
    owner_type        VARCHAR(20) NOT NULL DEFAULT 'mitra',
    available_balance BIGINT      NOT NULL DEFAULT 0,
    holding_balance   BIGINT      NOT NULL DEFAULT 0,
    created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE ledger_entries (
    id          UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    tx_group_id UUID           NOT NULL,
    account     VARCHAR(50)    NOT NULL,
    direction   tx_direction   NOT NULL,
    amount      BIGINT         NOT NULL,
    tx_type     wallet_tx_type NOT NULL,
    order_id    UUID           REFERENCES orders(id),
    wallet_id   UUID           REFERENCES wallets(id),
    created_at  TIMESTAMPTZ    NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_ledger_account    ON ledger_entries (account, created_at DESC);
CREATE INDEX idx_ledger_order      ON ledger_entries (order_id);
CREATE INDEX idx_ledger_tx_group   ON ledger_entries (tx_group_id);

CREATE TABLE wallet_transactions (
    id            UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    wallet_id     UUID           NOT NULL REFERENCES wallets(id),
    tx_type       wallet_tx_type NOT NULL,
    direction     tx_direction   NOT NULL,
    amount        BIGINT         NOT NULL,
    balance_after BIGINT         NOT NULL,
    description   TEXT,
    order_id      UUID           REFERENCES orders(id),
    created_at    TIMESTAMPTZ    NOT NULL DEFAULT NOW()
);

CREATE TABLE withdrawal_requests (
    id           UUID              PRIMARY KEY DEFAULT gen_random_uuid(),
    wallet_id    UUID              NOT NULL REFERENCES wallets(id),
    mitra_id     UUID              NOT NULL REFERENCES mitras(id),
    amount       BIGINT            NOT NULL,
    status       withdrawal_status NOT NULL DEFAULT 'Pending',
    bank_name    VARCHAR(100),
    account_no   VARCHAR(50),
    account_name VARCHAR(150),
    notes        TEXT,
    processed_at TIMESTAMPTZ,
    created_at   TIMESTAMPTZ       NOT NULL DEFAULT NOW(),
    updated_at   TIMESTAMPTZ       NOT NULL DEFAULT NOW()
);

-- ============================================================
-- SUPPORT
-- ============================================================
CREATE TABLE warranties (
    id               UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id         UUID            NOT NULL REFERENCES orders(id),
    order_item_id    UUID            REFERENCES order_items(id),
    customer_user_id UUID            NOT NULL REFERENCES users(id),
    vehicle_plate    VARCHAR(20),
    status           warranty_status NOT NULL DEFAULT 'Active',
    expires_at       TIMESTAMPTZ     NOT NULL,
    description      TEXT,
    claimed_at       TIMESTAMPTZ,
    created_at       TIMESTAMPTZ     NOT NULL DEFAULT NOW()
);

CREATE TABLE reminders (
    id               UUID              PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_user_id UUID              NOT NULL REFERENCES users(id),
    vehicle_id       UUID              REFERENCES customer_vehicles(id),
    category         VARCHAR(100)      NOT NULL,
    title            VARCHAR(200)      NOT NULL,
    message          TEXT,
    severity         reminder_severity NOT NULL DEFAULT 'info',
    is_dismissed     BOOLEAN           NOT NULL DEFAULT FALSE,
    scheduled_at     TIMESTAMPTZ,
    created_at       TIMESTAMPTZ       NOT NULL DEFAULT NOW()
);

CREATE TABLE disputes (
    id               UUID           PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id         UUID           NOT NULL REFERENCES orders(id),
    customer_user_id UUID           NOT NULL REFERENCES users(id),
    mitra_id         UUID           REFERENCES mitras(id),
    status           dispute_status NOT NULL DEFAULT 'Open',
    category         VARCHAR(100)   NOT NULL,
    description      TEXT,
    resolution       TEXT,
    resolved_at      TIMESTAMPTZ,
    created_at       TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMPTZ    NOT NULL DEFAULT NOW()
);

-- ============================================================
-- DEFERRED FK (rfid_tags -> orders)
-- ============================================================
ALTER TABLE rfid_tags ADD CONSTRAINT fk_rfid_tags_order
    FOREIGN KEY (installed_order_id) REFERENCES orders(id);

-- ============================================================
-- SEED DATA (minimal bootstrap)
-- ============================================================
INSERT INTO vehicle_brands (name) VALUES
    ('Toyota'),('Honda'),('Suzuki'),('Daihatsu'),('Mitsubishi'),
    ('Nissan'),('Mazda'),('Isuzu'),('Hyundai'),('Kia');

-- ============================================================
-- ACTIVITY LOGS
-- ============================================================
CREATE TABLE activity_logs (
    id               UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id          UUID            REFERENCES users(id) ON DELETE SET NULL,
    method           VARCHAR(10)     NOT NULL,
    path             TEXT            NOT NULL,
    query_params     JSONB,
    request_payload  JSONB,
    response_payload JSONB,
    status_code      INTEGER         NOT NULL,
    duration_ms      INTEGER         NOT NULL,
    tag              VARCHAR(20)     NOT NULL,  -- AUTH | TRANSACTION | CRUD | ERROR | SYSTEM
    error_detail     TEXT,
    ip_address       VARCHAR(45),
    user_agent       TEXT,
    created_at       TIMESTAMPTZ     NOT NULL DEFAULT now()
);
CREATE INDEX idx_activity_logs_user_id    ON activity_logs(user_id);
CREATE INDEX idx_activity_logs_created_at ON activity_logs(created_at DESC);
CREATE INDEX idx_activity_logs_tag        ON activity_logs(tag);

