-- ==============================================================================
-- AgriLedger — Non-Destructive Incremental Supabase Migration (Safe for Live Data)
-- Run this in Supabase SQL Editor WITHOUT dropping existing tables/data.
-- Fixes:
--   1. Adds missing beneficiaries, contacts, bank_payments tables & RLS policies
--   2. Adds left_date, leave_reason, is_deleted columns to employees
--   3. Widens & updates CHECK constraints on employees.employee_type and transactions.payment_mode
--   4. Adds tables to supabase_realtime publication safely
-- ==============================================================================

-- Ensure updated_at trigger helper exists
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- -----------------------------------------------------------------------------
-- 1. TRANSACTIONS: allow 'credit' & widen payment_mode to VARCHAR(20)
-- -----------------------------------------------------------------------------
ALTER TABLE transactions
    ALTER COLUMN payment_mode TYPE VARCHAR(20);

ALTER TABLE transactions
    DROP CONSTRAINT IF EXISTS transactions_payment_mode_check;

ALTER TABLE transactions
    ADD CONSTRAINT transactions_payment_mode_check
    CHECK (payment_mode IN ('cash', 'upi', 'credit', 'bank_transfer', 'cheque'));

-- -----------------------------------------------------------------------------
-- 2. EMPLOYEES: support 'supervisor', left_date, leave_reason, is_deleted
-- -----------------------------------------------------------------------------
ALTER TABLE employees
    ALTER COLUMN email TYPE VARCHAR(200),
    ALTER COLUMN team_group TYPE VARCHAR(100);

ALTER TABLE employees
    ADD COLUMN IF NOT EXISTS left_date DATE,
    ADD COLUMN IF NOT EXISTS leave_reason VARCHAR(500),
    ADD COLUMN IF NOT EXISTS is_deleted BOOLEAN NOT NULL DEFAULT false;

ALTER TABLE employees
    DROP CONSTRAINT IF EXISTS employees_employee_type_check;

ALTER TABLE employees
    ADD CONSTRAINT employees_employee_type_check
    CHECK (employee_type IN ('labour', 'driver', 'supervisor', 'manager', 'accountant', 'security', 'other'));

CREATE INDEX IF NOT EXISTS idx_employees_is_deleted ON employees(is_deleted);

-- -----------------------------------------------------------------------------
-- 3. BENEFICIARIES
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS beneficiaries (
    id VARCHAR(36) PRIMARY KEY,
    beneficiary_name VARCHAR(200) NOT NULL,
    nick_name VARCHAR(150) NOT NULL,
    account_number VARCHAR(40) NOT NULL,
    ifsc_code VARCHAR(20),
    bank_name VARCHAR(120),
    upi_id VARCHAR(150),
    phone VARCHAR(20),
    linked_party_id VARCHAR(36) REFERENCES parties(id) ON DELETE SET NULL,
    notes VARCHAR(500),
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    is_deleted BOOLEAN NOT NULL DEFAULT false
);

CREATE INDEX IF NOT EXISTS idx_beneficiaries_nick_name ON beneficiaries(nick_name);
CREATE INDEX IF NOT EXISTS idx_beneficiaries_account_number ON beneficiaries(account_number);
CREATE INDEX IF NOT EXISTS idx_beneficiaries_linked_party_id ON beneficiaries(linked_party_id);
CREATE INDEX IF NOT EXISTS idx_beneficiaries_is_deleted ON beneficiaries(is_deleted);
CREATE INDEX IF NOT EXISTS idx_beneficiaries_updated_at ON beneficiaries(updated_at);

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'trg_beneficiaries_updated_at') THEN
        CREATE TRIGGER trg_beneficiaries_updated_at
            BEFORE UPDATE ON beneficiaries
            FOR EACH ROW
            EXECUTE FUNCTION update_updated_at_column();
    END IF;
END $$;

-- -----------------------------------------------------------------------------
-- 4. CONTACTS
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS contacts (
    id VARCHAR(36) PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    alt_phone VARCHAR(20),
    organization VARCHAR(150),
    upi_id VARCHAR(150),
    linked_beneficiary_id VARCHAR(36) REFERENCES beneficiaries(id) ON DELETE SET NULL,
    linked_party_id VARCHAR(36) REFERENCES parties(id) ON DELETE SET NULL,
    notes VARCHAR(500),
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    is_deleted BOOLEAN NOT NULL DEFAULT false
);

CREATE INDEX IF NOT EXISTS idx_contacts_name ON contacts(name);
CREATE INDEX IF NOT EXISTS idx_contacts_phone ON contacts(phone);
CREATE INDEX IF NOT EXISTS idx_contacts_linked_beneficiary_id ON contacts(linked_beneficiary_id);
CREATE INDEX IF NOT EXISTS idx_contacts_linked_party_id ON contacts(linked_party_id);
CREATE INDEX IF NOT EXISTS idx_contacts_is_deleted ON contacts(is_deleted);
CREATE INDEX IF NOT EXISTS idx_contacts_updated_at ON contacts(updated_at);

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'trg_contacts_updated_at') THEN
        CREATE TRIGGER trg_contacts_updated_at
            BEFORE UPDATE ON contacts
            FOR EACH ROW
            EXECUTE FUNCTION update_updated_at_column();
    END IF;
END $$;

-- -----------------------------------------------------------------------------
-- 5. BANK PAYMENTS
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bank_payments (
    id VARCHAR(36) PRIMARY KEY,
    beneficiary_id VARCHAR(36) REFERENCES beneficiaries(id) ON DELETE SET NULL,
    contact_id VARCHAR(36) REFERENCES contacts(id) ON DELETE SET NULL,
    receiver_name VARCHAR(200),
    receiver_mobile VARCHAR(20),
    sender_name VARCHAR(200),
    amount NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
    payment_date DATE NOT NULL DEFAULT CURRENT_DATE,
    payment_time VARCHAR(16),
    status VARCHAR(20) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'done')),
    payment_channel VARCHAR(20) NOT NULL DEFAULT 'upi' CHECK (payment_channel IN ('upi', 'neft', 'rtgs', 'imps', 'bank_transfer', 'cash')),
    source_app VARCHAR(30),
    utr_reference VARCHAR(100),
    upi_id_used VARCHAR(150),
    notes VARCHAR(1000),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    is_deleted BOOLEAN NOT NULL DEFAULT false
);

CREATE INDEX IF NOT EXISTS idx_bank_payments_beneficiary_id ON bank_payments(beneficiary_id);
CREATE INDEX IF NOT EXISTS idx_bank_payments_contact_id ON bank_payments(contact_id);
CREATE INDEX IF NOT EXISTS idx_bank_payments_payment_date ON bank_payments(payment_date);
CREATE INDEX IF NOT EXISTS idx_bank_payments_status ON bank_payments(status);
CREATE INDEX IF NOT EXISTS idx_bank_payments_utr ON bank_payments(utr_reference);
CREATE INDEX IF NOT EXISTS idx_bank_payments_is_deleted ON bank_payments(is_deleted);
CREATE INDEX IF NOT EXISTS idx_bank_payments_updated_at ON bank_payments(updated_at);

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'trg_bank_payments_updated_at') THEN
        CREATE TRIGGER trg_bank_payments_updated_at
            BEFORE UPDATE ON bank_payments
            FOR EACH ROW
            EXECUTE FUNCTION update_updated_at_column();
    END IF;
END $$;

-- -----------------------------------------------------------------------------
-- 6. ROW LEVEL SECURITY POLICIES FOR NEW TABLES
-- -----------------------------------------------------------------------------
ALTER TABLE beneficiaries ENABLE ROW LEVEL SECURITY;
ALTER TABLE contacts ENABLE ROW LEVEL SECURITY;
ALTER TABLE bank_payments ENABLE ROW LEVEL SECURITY;

-- Ensure Data API roles have table access alongside RLS policies
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE beneficiaries, contacts, bank_payments TO anon, authenticated, service_role;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'beneficiaries' AND policyname = 'Allow public read beneficiaries') THEN
        CREATE POLICY "Allow public read beneficiaries" ON beneficiaries FOR SELECT USING (true);
        CREATE POLICY "Allow public insert beneficiaries" ON beneficiaries FOR INSERT WITH CHECK (true);
        CREATE POLICY "Allow public update beneficiaries" ON beneficiaries FOR UPDATE USING (true) WITH CHECK (true);
        CREATE POLICY "Allow public delete beneficiaries" ON beneficiaries FOR DELETE USING (true);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'contacts' AND policyname = 'Allow public read contacts') THEN
        CREATE POLICY "Allow public read contacts" ON contacts FOR SELECT USING (true);
        CREATE POLICY "Allow public insert contacts" ON contacts FOR INSERT WITH CHECK (true);
        CREATE POLICY "Allow public update contacts" ON contacts FOR UPDATE USING (true) WITH CHECK (true);
        CREATE POLICY "Allow public delete contacts" ON contacts FOR DELETE USING (true);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'bank_payments' AND policyname = 'Allow public read bank_payments') THEN
        CREATE POLICY "Allow public read bank_payments" ON bank_payments FOR SELECT USING (true);
        CREATE POLICY "Allow public insert bank_payments" ON bank_payments FOR INSERT WITH CHECK (true);
        CREATE POLICY "Allow public update bank_payments" ON bank_payments FOR UPDATE USING (true) WITH CHECK (true);
        CREATE POLICY "Allow public delete bank_payments" ON bank_payments FOR DELETE USING (true);
    END IF;
END $$;

-- -----------------------------------------------------------------------------
-- 7. ADD NEW TABLES TO SUPABASE REALTIME PUBLICATION
-- -----------------------------------------------------------------------------
DO $$
DECLARE
    tbl TEXT;
BEGIN
    FOREACH tbl IN ARRAY ARRAY['beneficiaries', 'contacts', 'bank_payments'] LOOP
        IF NOT EXISTS (
            SELECT 1 FROM pg_publication_tables
            WHERE pubname = 'supabase_realtime' AND tablename = tbl
        ) THEN
            EXECUTE format('ALTER PUBLICATION supabase_realtime ADD TABLE %I', tbl);
        END IF;
    END LOOP;
EXCEPTION
    WHEN OTHERS THEN
        NULL;
END $$;
