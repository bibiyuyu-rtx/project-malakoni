-- ============================================
-- project-malakoni Database Schema
-- PostgreSQL 15 + PostGIS
-- ============================================

-- ============================================
-- EXTENSIONS
-- ============================================
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- ============================================
-- ENUMS
-- ============================================
CREATE TYPE user_role AS ENUM ('SUPER', 'MANAGER', 'ENGINEER');
CREATE TYPE asset_status AS ENUM ('operational', 'standby', 'under_maintenance', 'decommissioned');
CREATE TYPE asset_type AS ENUM ('transformer', 'pole', 'cable', 'switchgear', 'meter', 'substation', 'generator');
CREATE TYPE maintenance_type AS ENUM ('preventive', 'corrective', 'emergency');
CREATE TYPE ticket_status AS ENUM ('pending_approval', 'in_progress', 'approved', 'rejected', 'completed', 'closed');
CREATE TYPE voltage_level AS ENUM ('220', '380', '6600', '20000');
CREATE TYPE installation_type AS ENUM ('conduit', 'direct_burial', 'aerial');

-- ============================================
-- REGIONS TABLE
-- ============================================
CREATE TABLE regions (
    region_code VARCHAR(10) PRIMARY KEY,  -- REGION_A, REGION_B, etc.
    region_name VARCHAR(100) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Insert 10 regions
INSERT INTO regions (region_code, region_name, description) VALUES
('REGION_A', 'Region A', 'Eastern distribution zone'),
('REGION_B', 'Region B', 'Western distribution zone'),
('REGION_C', 'Region C', 'Northern distribution zone'),
('REGION_D', 'Region D', 'Southern distribution zone'),
('REGION_E', 'Region E', 'Central zone'),
('REGION_F', 'Region F', 'Coastal zone'),
('REGION_G', 'Region G', 'Highland zone'),
('REGION_H', 'Region H', 'Industrial zone'),
('REGION_I', 'Region I', 'Commercial zone'),
('REGION_J', 'Region J', 'Residential zone');

-- ============================================
-- USERS TABLE
-- ============================================
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    role user_role NOT NULL DEFAULT 'ENGINEER',
    region_code VARCHAR(10) REFERENCES regions(region_code),
    whatsapp_number VARCHAR(20),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Create SUPER user (change password after first login)
INSERT INTO users (username, email, password_hash, full_name, role, region_code, whatsapp_number)
VALUES (
    'admin',
    'admin@malakoni.local',
    crypt('Malakoni2026!', gen_salt('bf')),
    'System Administrator',
    'SUPER',
    'REGION_A',
    '+6281234567890'
);

-- ============================================
-- ELECTRICAL ASSETS TABLE
-- Main spatial data table (your existing structure)
-- ============================================
CREATE TABLE electrical_assets (
    asset_id VARCHAR(50) PRIMARY KEY,
    asset_name VARCHAR(200) NOT NULL,
    asset_type asset_type NOT NULL,
    location GEOMETRY(POINT, 4326),  -- PostGIS point geometry
    unit_code VARCHAR FROM regions(region_code) NOT NULL,  -- REGION_A to REGION_J
    voltage_level INTEGER,
    installation_date DATE,
    capacity_kva DECIMAL(10,2),
    status asset_status DEFAULT 'operational',
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- ============================================
-- MAINTENANCE LOGS TABLE
-- ============================================
CREATE TABLE maintenance_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    equipment_id VARCHAR(50) REFERENCES electrical_assets(asset_id),
    maintenance_type maintenance_type NOT NULL,
    description TEXT NOT NULL,
    performed_by UUID REFERENCES users(id),
    region_code VARCHAR(10) REFERENCES regions(region_code),
    status ticket_status DEFAULT 'pending_approval',
    approved_by UUID REFERENCES users(id),
    approved_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- ============================================
-- FAULT REPORTS TABLE
-- ============================================
CREATE TABLE fault_reports (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    fault_type VARCHAR(100) NOT NULL,
    location_id VARCHAR(50),
    severity VARCHAR(20) NOT NULL,  -- LOW, MEDIUM, HIGH, CRITICAL
    description TEXT,
    reported_by UUID REFERENCES users(id),
    region_code VARCHAR(10) REFERENCES regions(region_code),
    status ticket_status DEFAULT 'pending_approval',
    approved_by UUID REFERENCES users(id),
    approved_at TIMESTAMP,
    resolved_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- ============================================
-- CABLE CALCULATIONS TABLE
-- ============================================
CREATE TABLE cable_calculations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    load_kw DECIMAL(10,2) NOT NULL,
    voltage VARCHAR(10) NOT NULL,
    distance_m DECIMAL(10,2) NOT NULL,
    installation_type VARCHAR(50) NOT NULL,
    region_code VARCHAR(10) REFERENCES regions(region_code),
    calculated_result JSONB NOT NULL,  -- {cable_size, voltage_drop, recommendation}
    created_by UUID REFERENCES users(id),
    created_at TIMESTAMP DEFAULT NOW()
);

-- ============================================
-- CONSTRUCTION PROJECT REPORTS TABLE
-- ============================================
CREATE TABLE construction_projects (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    project_name VARCHAR(200) NOT NULL,
    project_code VARCHAR(50) UNIQUE NOT NULL,
    location GEOMETRY(POINT, 4326),
    region_code VARCHAR(10) REFERENCES regions(region_code),
    project_type VARCHAR(100),  -- NEW_INSTALLATION, UPGRADE, REPLACEMENT
    estimated_cost DECIMAL(15,2),
    technical_specs JSONB,  -- {load_requirement, voltage_level, capacity}
    economic_analysis JSONB,  -- {roi, payback_period, npv, irr}
    feasibility_status VARCHAR(20) DEFAULT 'draft',  -- draft, under_review, approved, rejected
    created_by UUID REFERENCES users(id),
    approved_by UUID REFERENCES users(id),
    approved_at TIMESTAMP,
    pdf_path VARCHAR(500),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- ============================================
-- APPROVAL QUEUE TABLE
-- For ENGINEER write operations requiring MANAGER approval
-- ============================================
CREATE TABLE approval_queue (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    request_type VARCHAR(50) NOT NULL,  -- maintenance_log, fault_report, asset_update, etc.
    request_id UUID NOT NULL,  -- Reference to the original record
    requested_by UUID REFERENCES users(id),
    region_code VARCHAR(10) REFERENCES regions(region_code),
    old_values JSONB,
    new_values JSONB NOT NULL,
    status ticket_status DEFAULT 'pending_approval',
    reviewed_by UUID REFERENCES users(id),
    reviewed_at TIMESTAMP,
    review_notes TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- ============================================
-- AUDIT LOG TABLE
-- ============================================
CREATE TABLE audit_log (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id),
    action VARCHAR(50) NOT NULL,  -- CREATE, READ, UPDATE, DELETE, APPROVE, REJECT
    table_name VARCHAR(50) NOT NULL,
    record_id UUID,
    old_values JSONB,
    new_values JSONB,
    ip_address VARCHAR(45),
    created_at TIMESTAMP DEFAULT NOW()
);

-- ============================================
-- WHATSAPP SESSIONS TABLE
-- Track notification delivery
-- ============================================
CREATE TABLE whatsapp_sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id),
    message_id VARCHAR(100),
    recipient VARCHAR(20),
    template VARCHAR(100),
    status VARCHAR(20),  -- SENT, DELIVERED, READ, FAILED
    sent_at TIMESTAMP DEFAULT NOW(),
    delivered_at TIMESTAMP,
    error_message TEXT
);

-- ============================================
-- INDEXES
-- ============================================
CREATE INDEX idx_assets_unit_code ON electrical_assets(unit_code);
CREATE INDEX idx_assets_location ON electrical_assets USING GIST(location);
CREATE INDEX idx_assets_type ON electrical_assets(asset_type);
CREATE INDEX idx_maintenance_logs_region ON maintenance_logs(region_code);
CREATE INDEX idx_maintenance_logs_status ON maintenance_logs(status);
CREATE INDEX idx_fault_reports_region ON fault_reports(region_code);
CREATE INDEX idx_fault_reports_status ON fault_reports(status);
CREATE INDEX idx_approval_queue_status ON approval_queue(status);
CREATE INDEX idx_approval_queue_region ON approval_queue(region_code);
CREATE INDEX idx_audit_log_user ON audit_log(user_id);
CREATE INDEX idx_audit_log_created ON audit_log(created_at);

-- ============================================
-- FUNCTIONS & TRIGGERS
-- ============================================

-- Auto-update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply to all tables with updated_at
CREATE TRIGGER update_assets_updated_at BEFORE UPDATE ON electrical_assets
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_maintenance_updated_at BEFORE UPDATE ON maintenance_logs
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_fault_updated_at BEFORE UPDATE ON fault_reports
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_project_updated_at BEFORE UPDATE ON construction_projects
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- Trigger for audit logging (simplified version)
CREATE OR REPLACE FUNCTION audit_trigger()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO audit_log (user_id, action, table_name, record_id, old_values, new_values)
    VALUES (current_setting('app.current_user', true)::UUID, TG_OP, TG_TABLE_NAME, NEW.id, OLD, NEW);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- VIEWS FOR COMMON QUERIES
-- ============================================

-- View: Assets with full region information
CREATE VIEW v_assets_full AS
SELECT 
    a.asset_id,
    a.asset_name,
    a.asset_type,
    ST_X(a.location) as longitude,
    ST_Y(a.location) as latitude,
    a.unit_code,
    r.region_name,
    a.voltage_level,
    a.capacity_kva,
    a.status,
    a.installation_date
FROM electrical_assets a
JOIN regions r ON a.unit_code = r.region_code;

-- View: Pending approvals for managers
CREATE VIEW v_pending_approvals AS
SELECT 
    aq.id,
    aq.request_type,
    aq.created_at,
    u.full_name as requested_by_name,
    u.region_code,
    r.region_name,
    aq.status
FROM approval_queue aq
JOIN users u ON aq.requested_by = u.id
JOIN regions r ON aq.region_code = r.region_code
WHERE aq.status = 'pending_approval';
