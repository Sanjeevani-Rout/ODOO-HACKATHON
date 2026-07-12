
-- ============================
-- MASTER DATA TABLES
-- ============================

CREATE TABLE department (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    code VARCHAR(20) UNIQUE NOT NULL,
    head VARCHAR(100),
    parent_department_id INTEGER REFERENCES department(id),
    employee_count INTEGER DEFAULT 0,
    status VARCHAR(20) DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE category (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    type VARCHAR(20) CHECK (type IN ('CSR Activity', 'Challenge')) NOT NULL,
    status VARCHAR(20) DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE emission_factor (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    source_type VARCHAR(50),         -- e.g. Purchase, Manufacturing, Expense, Fleet
    unit VARCHAR(30),                -- e.g. kg CO2 per liter
    value NUMERIC(12,4) NOT NULL,
    status VARCHAR(20) DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE product_esg_profile (
    id SERIAL PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    carbon_footprint NUMERIC(12,4),
    sustainability_notes TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE environmental_goal (
    id SERIAL PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    target_value NUMERIC(12,4),
    current_value NUMERIC(12,4) DEFAULT 0,
    department_id INTEGER REFERENCES department(id),
    deadline DATE,
    status VARCHAR(20) DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE esg_policy (
    id SERIAL PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    category VARCHAR(20) CHECK (category IN ('Environmental','Social','Governance')),
    version VARCHAR(20) DEFAULT '1.0',
    status VARCHAR(20) DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE badge (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    unlock_rule TEXT NOT NULL,      -- e.g. "XP >= 500" or "completed_challenges >= 5"
    icon VARCHAR(255),
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE reward (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    points_required INTEGER NOT NULL,
    stock INTEGER DEFAULT 0,
    status VARCHAR(20) DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT NOW()
);

-- ============================
-- EMPLOYEE TABLE (needed for FKs; used by Participation/Acknowledgement)
-- ============================

CREATE TABLE employee (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    department_id INTEGER REFERENCES department(id),
    role VARCHAR(50) DEFAULT 'Employee',   -- Employee / Manager / Admin
    xp INTEGER DEFAULT 0,
    points INTEGER DEFAULT 0,
    status VARCHAR(20) DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT NOW()
);

-- ============================
-- TRANSACTIONAL DATA TABLES
-- ============================

CREATE TABLE carbon_transaction (
    id SERIAL PRIMARY KEY,
    department_id INTEGER REFERENCES department(id),
    emission_factor_id INTEGER REFERENCES emission_factor(id),
    source_type VARCHAR(50),        -- Purchase / Manufacturing / Expense / Fleet
    source_reference VARCHAR(150),  -- linked record reference
    quantity NUMERIC(12,4) NOT NULL,
    calculated_emission NUMERIC(12,4) NOT NULL,
    transaction_date DATE DEFAULT CURRENT_DATE,
    auto_calculated BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE csr_activity (
    id SERIAL PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    category_id INTEGER REFERENCES category(id),
    description TEXT,
    department_id INTEGER REFERENCES department(id),
    start_date DATE,
    end_date DATE,
    status VARCHAR(20) DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE employee_participation (
    id SERIAL PRIMARY KEY,
    employee_id INTEGER REFERENCES employee(id),
    csr_activity_id INTEGER REFERENCES csr_activity(id),
    proof VARCHAR(255),
    approval_status VARCHAR(20) DEFAULT 'Pending', -- Pending/Approved/Rejected
    points_earned INTEGER DEFAULT 0,
    completion_date DATE,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE challenge (
    id SERIAL PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    category_id INTEGER REFERENCES category(id),
    description TEXT,
    xp INTEGER DEFAULT 0,
    difficulty VARCHAR(20),          -- Easy/Medium/Hard
    evidence_required BOOLEAN DEFAULT false,
    deadline DATE,
    status VARCHAR(20) DEFAULT 'Draft', -- Draft/Active/Under Review/Completed/Archived
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE challenge_participation (
    id SERIAL PRIMARY KEY,
    challenge_id INTEGER REFERENCES challenge(id),
    employee_id INTEGER REFERENCES employee(id),
    progress NUMERIC(5,2) DEFAULT 0,  -- percentage
    proof VARCHAR(255),
    approval_status VARCHAR(20) DEFAULT 'Pending',
    xp_awarded INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE policy_acknowledgement (
    id SERIAL PRIMARY KEY,
    policy_id INTEGER REFERENCES esg_policy(id),
    employee_id INTEGER REFERENCES employee(id),
    acknowledged BOOLEAN DEFAULT false,
    acknowledged_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE audit (
    id SERIAL PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    department_id INTEGER REFERENCES department(id),
    audit_date DATE,
    auditor VARCHAR(100),
    status VARCHAR(20) DEFAULT 'Scheduled', -- Scheduled/In Progress/Completed
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE compliance_issue (
    id SERIAL PRIMARY KEY,
    audit_id INTEGER REFERENCES audit(id),
    severity VARCHAR(20) CHECK (severity IN ('Low','Medium','High','Critical')),
    description TEXT,
    owner_id INTEGER REFERENCES employee(id),
    due_date DATE NOT NULL,
    status VARCHAR(20) DEFAULT 'Open', -- Open/In Progress/Resolved
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE department_score (
    id SERIAL PRIMARY KEY,
    department_id INTEGER REFERENCES department(id),
    environmental_score NUMERIC(5,2) DEFAULT 0,
    social_score NUMERIC(5,2) DEFAULT 0,
    governance_score NUMERIC(5,2) DEFAULT 0,
    total_score NUMERIC(5,2) DEFAULT 0,
    score_date DATE DEFAULT CURRENT_DATE,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE employee_badge (
    id SERIAL PRIMARY KEY,
    employee_id INTEGER REFERENCES employee(id),
    badge_id INTEGER REFERENCES badge(id),
    awarded_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE reward_redemption (
    id SERIAL PRIMARY KEY,
    employee_id INTEGER REFERENCES employee(id),
    reward_id INTEGER REFERENCES reward(id),
    points_deducted INTEGER NOT NULL,
    redeemed_at TIMESTAMP DEFAULT NOW()
);