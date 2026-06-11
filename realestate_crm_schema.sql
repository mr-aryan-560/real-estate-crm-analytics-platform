-- =====================================================================
--  ENTERPRISE REAL ESTATE CRM + DATA WAREHOUSE  —  PostgreSQL Schema
--  Portfolio: Antara · Avirat · Dream Homes 2 · Singar City
--  Scope: Multi-business-unit · Multi-city · Multi-project
--  Build-ready DDL for direct handover to CRM / BI developers.
--
--  Conventions
--    * Surrogate PKs: BIGINT GENERATED ALWAYS AS IDENTITY
--    * Business codes: human-readable UNIQUE columns (e.g. project_code 'ANT')
--    * Lookups: lkp_* tables seed all standardized picklists (no free text)
--    * Audit: created_at / updated_at on every transactional table
--    * Money: NUMERIC(15,2) in INR; areas in sq.ft NUMERIC(10,2)
--    * Analytics: vw_* views expose the star schema to Power BI
-- =====================================================================

BEGIN;

CREATE SCHEMA IF NOT EXISTS crm;
SET search_path TO crm, public;

-- =====================================================================
--  SECTION 1  —  STANDARDIZED PICKLISTS (LOOKUP TABLES)
--  Enforce referential integrity on every categorical field.
-- =====================================================================

CREATE TABLE lkp_business_unit_type (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_project_type   (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_project_stage  (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_project_status (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_configuration  (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_unit_status    (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL, sort_order SMALLINT);
CREATE TABLE lkp_lead_source    (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL, is_paid BOOLEAN DEFAULT FALSE);
CREATE TABLE lkp_lead_stage     (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL, funnel_order SMALLINT NOT NULL);
CREATE TABLE lkp_lead_status    (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_lead_score     (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_lost_reason    (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_budget_range   (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_activity_type  (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_activity_outcome (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_sitevisit_status (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_booking_status (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_payment_plan   (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_payment_status (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_payment_mode   (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_customer_category (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_agent_role     (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_cp_role        (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_cp_status      (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_ad_platform    (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_campaign_type  (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_wa_msg_type    (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_wa_status      (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_ticket_category (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_ticket_status  (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_construction_status (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);
CREATE TABLE lkp_target_metric  (id SMALLINT PRIMARY KEY, code VARCHAR(30) UNIQUE NOT NULL, label VARCHAR(60) NOT NULL);

-- ---- Seed the standardized picklists --------------------------------
INSERT INTO lkp_business_unit_type VALUES (1,'RESIDENTIAL','Residential'),(2,'COMMERCIAL','Commercial'),(3,'PLOTTED','Plotted Development'),(4,'MIXED','Mixed Use');
INSERT INTO lkp_project_type VALUES (1,'APARTMENT','Apartment'),(2,'VILLA','Villa'),(3,'PLOT','Plotted'),(4,'COMMERCIAL','Commercial'),(5,'MIXED','Mixed Use');
INSERT INTO lkp_project_stage VALUES (1,'PRELAUNCH','Pre-launch'),(2,'LAUNCH','New Launch'),(3,'UC','Under Construction'),(4,'RTM','Ready to Move'),(5,'COMPLETED','Completed');
INSERT INTO lkp_project_status VALUES (1,'ACTIVE','Active'),(2,'ONHOLD','On Hold'),(3,'SOLDOUT','Sold Out'),(4,'CLOSED','Closed');
INSERT INTO lkp_configuration VALUES (1,'1BHK','1 BHK'),(2,'2BHK','2 BHK'),(3,'3BHK','3 BHK'),(4,'4BHK','4 BHK'),(5,'PLOT','Plot'),(6,'VILLA','Villa'),(7,'SHOP','Shop / Commercial');
INSERT INTO lkp_unit_status VALUES (1,'AVAILABLE','Available',1),(2,'BLOCKED','Blocked',2),(3,'HOLD','Hold',3),(4,'BOOKED','Booked',4),(5,'SOLD','Sold',5),(6,'REGISTERED','Registered',6);
INSERT INTO lkp_lead_source VALUES (1,'META','Meta Ads',TRUE),(2,'GOOGLE','Google Ads',TRUE),(3,'WHATSAPP','WhatsApp',FALSE),(4,'CP','Channel Partner',FALSE),(5,'WALKIN','Walk-in',FALSE),(6,'REFERRAL','Referral',FALSE),(7,'PORTAL','Property Portal',TRUE),(8,'WEBSITE','Website',FALSE),(9,'OFFLINE','Hoarding/Offline',TRUE),(10,'OTHER','Other',FALSE);
INSERT INTO lkp_lead_stage VALUES (1,'NEW','New',1),(2,'CONTACTED','Contacted',2),(3,'QUALIFIED','Qualified',3),(4,'SV_SCHEDULED','Site Visit Scheduled',4),(5,'SV_DONE','Site Visit Done',5),(6,'NEGOTIATION','Negotiation',6),(7,'BOOKED','Booked',7),(8,'LOST','Lost',99);
INSERT INTO lkp_lead_status VALUES (1,'OPEN','Open'),(2,'WON','Won'),(3,'LOST','Lost'),(4,'JUNK','Junk'),(5,'DUPLICATE','Duplicate');
INSERT INTO lkp_lead_score VALUES (1,'HOT','Hot'),(2,'WARM','Warm'),(3,'COLD','Cold');
INSERT INTO lkp_lost_reason VALUES (1,'BUDGET','Budget mismatch'),(2,'LOCATION','Location'),(3,'LOAN','Loan rejected'),(4,'COMPETITOR','Bought elsewhere'),(5,'NOTINT','Not interested'),(6,'JUNK','Junk/Invalid'),(7,'UNREACH','Unreachable'),(8,'POSTPONED','Postponed');
INSERT INTO lkp_budget_range VALUES (1,'B0','<50L'),(2,'B1','50-75L'),(3,'B2','75L-1Cr'),(4,'B3','1-1.5Cr'),(5,'B4','1.5Cr+');
INSERT INTO lkp_activity_type VALUES (1,'CALL','Call'),(2,'WHATSAPP','WhatsApp'),(3,'EMAIL','Email'),(4,'MEETING','Meeting'),(5,'SITEVISIT','Site Visit'),(6,'NOTE','Note');
INSERT INTO lkp_activity_outcome VALUES (1,'CONNECTED','Connected'),(2,'NOANSWER','No answer'),(3,'BUSY','Busy'),(4,'SWITCHEDOFF','Switched off'),(5,'INTERESTED','Interested'),(6,'NOTINT','Not interested'),(7,'CALLBACK','Callback scheduled');
INSERT INTO lkp_sitevisit_status VALUES (1,'SCHEDULED','Scheduled'),(2,'COMPLETED','Completed'),(3,'NOSHOW','No-show'),(4,'RESCHEDULED','Rescheduled'),(5,'CANCELLED','Cancelled');
INSERT INTO lkp_booking_status VALUES (1,'BOOKED','Booked'),(2,'AGREEMENT','Agreement'),(3,'REGISTERED','Registered'),(4,'CANCELLED','Cancelled');
INSERT INTO lkp_payment_plan VALUES (1,'CLP','Construction Linked Plan'),(2,'DP','Down Payment'),(3,'FLEXI','Flexi'),(4,'SUBVENTION','Subvention');
INSERT INTO lkp_payment_status VALUES (1,'DUE','Due'),(2,'RECEIVED','Received'),(3,'PARTIAL','Partial'),(4,'OVERDUE','Overdue');
INSERT INTO lkp_payment_mode VALUES (1,'CHEQUE','Cheque'),(2,'NEFT','NEFT/RTGS'),(3,'UPI','UPI'),(4,'LOAN','Loan disbursement'),(5,'CASH','Cash');
INSERT INTO lkp_customer_category VALUES (1,'ENDUSER','End User'),(2,'INVESTOR','Investor'),(3,'NRI','NRI'),(4,'HNI','HNI');
INSERT INTO lkp_agent_role VALUES (1,'PRESALES','Pre-sales'),(2,'CLOSING','Closing'),(3,'MANAGER','Sales Manager'),(4,'HEAD','Sales Head'),(5,'CRM','CRM/Collections');
INSERT INTO lkp_cp_role VALUES (1,'BROKER','Broker'),(2,'SUBBROKER','Sub-broker'),(3,'AGGREGATOR','Aggregator');
INSERT INTO lkp_cp_status VALUES (1,'ACTIVE','Active'),(2,'INACTIVE','Inactive'),(3,'BLACKLISTED','Blacklisted');
INSERT INTO lkp_ad_platform VALUES (1,'META','Meta'),(2,'GOOGLE','Google');
INSERT INTO lkp_campaign_type VALUES (1,'LEADGEN','Lead Generation'),(2,'TRAFFIC','Traffic'),(3,'AWARENESS','Awareness'),(4,'CALLS','Calls'),(5,'RETARGET','Retargeting');
INSERT INTO lkp_wa_msg_type VALUES (1,'WELCOME','New Lead Welcome'),(2,'FOLLOWUP','Follow-up'),(3,'SV_CONFIRM','Site Visit Confirmation'),(4,'SV_REMINDER','Site Visit Reminder'),(5,'BOOKING','Booking Confirmation'),(6,'PAYMENT','Payment Reminder'),(7,'COLLECTION','Collection Follow-up'),(8,'SUPPORT','Customer Support');
INSERT INTO lkp_wa_status VALUES (1,'SENT','Sent'),(2,'DELIVERED','Delivered'),(3,'READ','Read'),(4,'REPLIED','Replied'),(5,'FAILED','Failed');
INSERT INTO lkp_ticket_category VALUES (1,'DOCS','Documentation'),(2,'PAYMENT','Payment/Finance'),(3,'CONSTRUCTION','Construction/Handover'),(4,'COMPLAINT','Complaint'),(5,'OTHER','Other');
INSERT INTO lkp_ticket_status VALUES (1,'OPEN','Open'),(2,'INPROGRESS','In Progress'),(3,'RESOLVED','Resolved'),(4,'CLOSED','Closed'),(5,'ESCALATED','Escalated');
INSERT INTO lkp_construction_status VALUES (1,'NOTSTARTED','Not Started'),(2,'INPROGRESS','In Progress'),(3,'COMPLETED','Completed'),(4,'DELAYED','Delayed');
INSERT INTO lkp_target_metric VALUES (1,'LEADS','Leads'),(2,'SITEVISITS','Site Visits'),(3,'BOOKINGS','Bookings'),(4,'REVENUE','Revenue'),(5,'COLLECTION','Collection');

-- =====================================================================
--  SECTION 2  —  MODULE 1: PROJECT MANAGEMENT (org & project hierarchy)
-- =====================================================================

CREATE TABLE business_unit (
  business_unit_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  bu_code      VARCHAR(20) UNIQUE NOT NULL,
  bu_name      VARCHAR(120) NOT NULL,
  bu_type_id   SMALLINT NOT NULL REFERENCES lkp_business_unit_type(id),
  is_active    BOOLEAN DEFAULT TRUE,
  created_at   TIMESTAMPTZ DEFAULT now()
);
COMMENT ON TABLE business_unit IS 'Top-level entity. Supports multi-business-unit operation.';

CREATE TABLE city (
  city_id   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  city_name VARCHAR(80) NOT NULL,
  state     VARCHAR(80),
  UNIQUE (city_name, state)
);

CREATE TABLE project (
  project_id      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  project_code    VARCHAR(20) UNIQUE NOT NULL,            -- e.g. 'ANT','AVR','DH2','SGC'
  project_name    VARCHAR(120) NOT NULL,
  business_unit_id BIGINT NOT NULL REFERENCES business_unit(business_unit_id),
  city_id         BIGINT NOT NULL REFERENCES city(city_id),
  project_type_id SMALLINT NOT NULL REFERENCES lkp_project_type(id),
  stage_id        SMALLINT NOT NULL REFERENCES lkp_project_stage(id),
  status_id       SMALLINT NOT NULL REFERENCES lkp_project_status(id),
  rera_no         VARCHAR(40),
  launch_date     DATE,
  possession_date DATE,
  total_units     INTEGER NOT NULL CHECK (total_units > 0),
  total_saleable_area NUMERIC(12,2),
  total_inventory_value NUMERIC(18,2),
  created_at      TIMESTAMPTZ DEFAULT now(),
  updated_at      TIMESTAMPTZ DEFAULT now()
);
COMMENT ON TABLE project IS 'Master project record. Spine of the whole model (every fact carries project_id).';

CREATE TABLE tower_phase (
  tower_id     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  project_id   BIGINT NOT NULL REFERENCES project(project_id),
  tower_code   VARCHAR(30) NOT NULL,
  tower_name   VARCHAR(80),
  total_floors SMALLINT,
  total_units  INTEGER,
  UNIQUE (project_id, tower_code)
);

-- =====================================================================
--  SECTION 3  —  MODULE 2: INVENTORY MANAGEMENT
-- =====================================================================

CREATE TABLE unit (
  unit_id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  unit_code      VARCHAR(40) UNIQUE NOT NULL,             -- e.g. 'ANT-A-1203'
  project_id     BIGINT NOT NULL REFERENCES project(project_id),
  tower_id       BIGINT REFERENCES tower_phase(tower_id),
  unit_no        VARCHAR(30) NOT NULL,
  floor_no       SMALLINT,
  config_id      SMALLINT NOT NULL REFERENCES lkp_configuration(id),
  facing         VARCHAR(10),
  carpet_area    NUMERIC(10,2) NOT NULL CHECK (carpet_area > 0),
  saleable_area  NUMERIC(10,2),
  base_price     NUMERIC(15,2) NOT NULL CHECK (base_price >= 0),
  plc            NUMERIC(15,2) DEFAULT 0,
  total_price    NUMERIC(15,2) NOT NULL CHECK (total_price >= 0),
  status_id      SMALLINT NOT NULL REFERENCES lkp_unit_status(id) DEFAULT 1,
  hold_until     TIMESTAMPTZ,
  updated_at     TIMESTAMPTZ DEFAULT now()
);
CREATE INDEX idx_unit_project_status ON unit(project_id, status_id);
COMMENT ON COLUMN unit.status_id IS 'Single live status. Flipped to BOOKED/SOLD by booking workflow.';

-- =====================================================================
--  SECTION 4  —  MODULE 13: SALES TEAM  &  MODULE 9: CHANNEL PARTNERS
-- =====================================================================

CREATE TABLE team (
  team_id   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  team_name VARCHAR(80) NOT NULL,
  project_id BIGINT REFERENCES project(project_id)
);

CREATE TABLE agent (
  agent_id    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  agent_code  VARCHAR(20) UNIQUE NOT NULL,
  full_name   VARCHAR(120) NOT NULL,
  role_id     SMALLINT NOT NULL REFERENCES lkp_agent_role(id),
  team_id     BIGINT REFERENCES team(team_id),
  project_id  BIGINT REFERENCES project(project_id),
  phone       VARCHAR(15),
  email       VARCHAR(120),
  join_date   DATE,
  is_active   BOOLEAN DEFAULT TRUE,
  CONSTRAINT chk_agent_email CHECK (email IS NULL OR email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$')
);

CREATE TABLE channel_partner (
  cp_id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  cp_code      VARCHAR(20) UNIQUE NOT NULL,
  cp_name      VARCHAR(120) NOT NULL,
  firm_name    VARCHAR(120),
  role_id      SMALLINT REFERENCES lkp_cp_role(id),
  phone        VARCHAR(15) NOT NULL,
  email        VARCHAR(120),
  rera_no      VARCHAR(40),
  commission_pct NUMERIC(5,2) DEFAULT 2.00 CHECK (commission_pct >= 0),
  status_id    SMALLINT NOT NULL REFERENCES lkp_cp_status(id) DEFAULT 1,
  registration_date DATE DEFAULT CURRENT_DATE
);

-- =====================================================================
--  SECTION 5  —  MODULE 10: MARKETING MANAGEMENT
-- =====================================================================

CREATE TABLE campaign (
  campaign_id   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  campaign_code VARCHAR(60) UNIQUE NOT NULL,
  project_id    BIGINT NOT NULL REFERENCES project(project_id),
  platform_id   SMALLINT NOT NULL REFERENCES lkp_ad_platform(id),
  campaign_type_id SMALLINT REFERENCES lkp_campaign_type(id),
  campaign_name VARCHAR(160) NOT NULL,
  start_date    DATE,
  end_date      DATE,
  budget        NUMERIC(15,2),
  is_active     BOOLEAN DEFAULT TRUE,
  CONSTRAINT chk_campaign_dates CHECK (end_date IS NULL OR end_date >= start_date)
);

CREATE TABLE ad_spend_daily (
  spend_id     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  campaign_id  BIGINT NOT NULL REFERENCES campaign(campaign_id),
  project_id   BIGINT NOT NULL REFERENCES project(project_id),
  platform_id  SMALLINT NOT NULL REFERENCES lkp_ad_platform(id),
  spend_date   DATE NOT NULL,
  spend        NUMERIC(12,2) NOT NULL CHECK (spend >= 0),
  impressions  INTEGER DEFAULT 0,
  clicks       INTEGER DEFAULT 0,
  leads_generated INTEGER DEFAULT 0,
  UNIQUE (campaign_id, spend_date)
);
CREATE INDEX idx_adspend_date ON ad_spend_daily(spend_date, project_id);

-- =====================================================================
--  SECTION 6  —  MODULE 3: LEAD MANAGEMENT  &  MODULE 4: SALES FUNNEL
-- =====================================================================

CREATE TABLE lead (
  lead_id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  lead_code      VARCHAR(20) UNIQUE NOT NULL,
  lead_dt        TIMESTAMPTZ NOT NULL DEFAULT now(),
  project_id     BIGINT NOT NULL REFERENCES project(project_id),
  full_name      VARCHAR(120) NOT NULL,
  phone          VARCHAR(15) NOT NULL,                    -- DEDUP KEY
  email          VARCHAR(120),
  city           VARCHAR(80),
  source_id      SMALLINT NOT NULL REFERENCES lkp_lead_source(id),
  campaign_id    BIGINT REFERENCES campaign(campaign_id),
  cp_id          BIGINT REFERENCES channel_partner(cp_id),
  budget_id      SMALLINT REFERENCES lkp_budget_range(id),
  config_interest_id SMALLINT REFERENCES lkp_configuration(id),
  stage_id       SMALLINT NOT NULL REFERENCES lkp_lead_stage(id) DEFAULT 1,
  status_id      SMALLINT NOT NULL REFERENCES lkp_lead_status(id) DEFAULT 1,
  score_id       SMALLINT REFERENCES lkp_lead_score(id),
  assigned_agent_id BIGINT REFERENCES agent(agent_id),
  first_response_dt TIMESTAMPTZ,
  last_activity_dt  TIMESTAMPTZ,
  lost_reason_id SMALLINT REFERENCES lkp_lost_reason(id),
  created_at     TIMESTAMPTZ DEFAULT now(),
  updated_at     TIMESTAMPTZ DEFAULT now(),
  CONSTRAINT chk_lead_phone CHECK (phone ~ '^[0-9]{10}$'),
  CONSTRAINT chk_lead_email CHECK (email IS NULL OR email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$')
);
CREATE INDEX idx_lead_phone ON lead(phone);                 -- dedup lookups
CREATE INDEX idx_lead_project_stage ON lead(project_id, stage_id);
CREATE INDEX idx_lead_assigned ON lead(assigned_agent_id);
COMMENT ON TABLE lead IS 'Funnel spine. One row per enquiry. Dedup on phone before insert.';

-- Funnel audit trail: every stage change (Lead->Qualified->...->Booked)
CREATE TABLE lead_stage_history (
  history_id   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  lead_id      BIGINT NOT NULL REFERENCES lead(lead_id),
  from_stage_id SMALLINT REFERENCES lkp_lead_stage(id),
  to_stage_id  SMALLINT NOT NULL REFERENCES lkp_lead_stage(id),
  changed_by   BIGINT REFERENCES agent(agent_id),
  changed_at   TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE lead_activity (
  activity_id  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  lead_id      BIGINT NOT NULL REFERENCES lead(lead_id),
  agent_id     BIGINT REFERENCES agent(agent_id),
  activity_type_id SMALLINT NOT NULL REFERENCES lkp_activity_type(id),
  activity_dt  TIMESTAMPTZ NOT NULL DEFAULT now(),
  outcome_id   SMALLINT REFERENCES lkp_activity_outcome(id),
  next_followup_date DATE,
  notes        TEXT
);
CREATE INDEX idx_activity_lead ON lead_activity(lead_id, activity_dt);

-- =====================================================================
--  SECTION 7  —  MODULE 5: SITE VISIT MANAGEMENT
-- =====================================================================

CREATE TABLE site_visit (
  site_visit_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  sv_code       VARCHAR(20) UNIQUE NOT NULL,
  lead_id       BIGINT NOT NULL REFERENCES lead(lead_id),
  project_id    BIGINT NOT NULL REFERENCES project(project_id),
  scheduled_date DATE NOT NULL,
  actual_date   DATE,
  status_id     SMALLINT NOT NULL REFERENCES lkp_sitevisit_status(id) DEFAULT 1,
  host_agent_id BIGINT REFERENCES agent(agent_id),
  cp_id         BIGINT REFERENCES channel_partner(cp_id),
  is_revisit    BOOLEAN DEFAULT FALSE,
  feedback      TEXT,
  created_at    TIMESTAMPTZ DEFAULT now()
);
CREATE INDEX idx_sv_project_date ON site_visit(project_id, scheduled_date);

-- =====================================================================
--  SECTION 8  —  MODULE 6: BOOKING  &  MODULE 8: CUSTOMER LIFECYCLE
-- =====================================================================

CREATE TABLE customer (
  customer_id  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_code VARCHAR(20) UNIQUE NOT NULL,
  full_name    VARCHAR(120) NOT NULL,
  phone        VARCHAR(15) NOT NULL,
  email        VARCHAR(120),
  category_id  SMALLINT REFERENCES lkp_customer_category(id),
  source_lead_id BIGINT REFERENCES lead(lead_id),
  created_at   TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE booking (
  booking_id    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  booking_code  VARCHAR(20) UNIQUE NOT NULL,
  lead_id       BIGINT REFERENCES lead(lead_id),
  customer_id   BIGINT REFERENCES customer(customer_id),
  unit_id       BIGINT NOT NULL REFERENCES unit(unit_id),
  project_id    BIGINT NOT NULL REFERENCES project(project_id),
  booking_date  DATE NOT NULL,
  booking_amount NUMERIC(15,2) NOT NULL CHECK (booking_amount >= 0),
  agreement_value NUMERIC(15,2) NOT NULL CHECK (agreement_value > 0),
  discount_amount NUMERIC(15,2) DEFAULT 0 CHECK (discount_amount >= 0),
  payment_plan_id SMALLINT REFERENCES lkp_payment_plan(id),
  sales_agent_id BIGINT REFERENCES agent(agent_id),
  cp_id         BIGINT REFERENCES channel_partner(cp_id),
  status_id     SMALLINT NOT NULL REFERENCES lkp_booking_status(id) DEFAULT 1,
  cancellation_date DATE,
  cancellation_reason VARCHAR(120),
  created_at    TIMESTAMPTZ DEFAULT now(),
  CONSTRAINT chk_cancel CHECK (status_id <> 4 OR cancellation_date IS NOT NULL)
);
CREATE INDEX idx_booking_project_date ON booking(project_id, booking_date);
COMMENT ON CONSTRAINT chk_cancel ON booking IS 'Cancelled bookings must carry a cancellation date.';

-- =====================================================================
--  SECTION 9  —  MODULE 7: COLLECTION MANAGEMENT  &  MODULE 15: FINANCE
-- =====================================================================

CREATE TABLE payment_schedule (
  payment_id     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  booking_id     BIGINT NOT NULL REFERENCES booking(booking_id),
  milestone_name VARCHAR(80) NOT NULL,
  milestone_pct  NUMERIC(5,2),
  demand_raised_date DATE,
  due_date       DATE NOT NULL,
  due_amount     NUMERIC(15,2) NOT NULL CHECK (due_amount >= 0),
  received_date  DATE,
  received_amount NUMERIC(15,2) DEFAULT 0 CHECK (received_amount >= 0),
  mode_id        SMALLINT REFERENCES lkp_payment_mode(id),
  status_id      SMALLINT NOT NULL REFERENCES lkp_payment_status(id) DEFAULT 1
);
CREATE INDEX idx_payment_booking ON payment_schedule(booking_id);
CREATE INDEX idx_payment_due ON payment_schedule(due_date, status_id);

CREATE TABLE project_finance (
  finance_id   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  project_id   BIGINT NOT NULL REFERENCES project(project_id),
  period_month CHAR(7) NOT NULL,                           -- 'YYYY-MM'
  budgeted_cost NUMERIC(18,2),
  actual_cost   NUMERIC(18,2),
  revenue_recognized NUMERIC(18,2),
  UNIQUE (project_id, period_month)
);

-- =====================================================================
--  SECTION 10  —  MODULE 11: WHATSAPP MANAGEMENT
-- =====================================================================

CREATE TABLE whatsapp_activity (
  wa_id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  lead_id      BIGINT REFERENCES lead(lead_id),
  customer_id  BIGINT REFERENCES customer(customer_id),
  project_id   BIGINT REFERENCES project(project_id),
  msg_type_id  SMALLINT NOT NULL REFERENCES lkp_wa_msg_type(id),
  direction    VARCHAR(8) NOT NULL CHECK (direction IN ('OUTBOUND','INBOUND')),
  template_name VARCHAR(80),
  sent_dt      TIMESTAMPTZ NOT NULL DEFAULT now(),
  status_id    SMALLINT REFERENCES lkp_wa_status(id),
  is_automated BOOLEAN DEFAULT TRUE
);
CREATE INDEX idx_wa_lead ON whatsapp_activity(lead_id);

-- =====================================================================
--  SECTION 11  —  MODULE 12: CONSTRUCTION PROGRESS TRACKING
-- =====================================================================

CREATE TABLE construction_milestone (
  milestone_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  project_id   BIGINT NOT NULL REFERENCES project(project_id),
  tower_id     BIGINT REFERENCES tower_phase(tower_id),
  milestone_name VARCHAR(120) NOT NULL,
  planned_date DATE,
  actual_date  DATE,
  pct_complete NUMERIC(5,2) DEFAULT 0 CHECK (pct_complete BETWEEN 0 AND 100),
  status_id    SMALLINT NOT NULL REFERENCES lkp_construction_status(id) DEFAULT 1,
  updated_at   TIMESTAMPTZ DEFAULT now()
);

-- =====================================================================
--  SECTION 12  —  MODULE 14: CUSTOMER SUPPORT MANAGEMENT
-- =====================================================================

CREATE TABLE support_ticket (
  ticket_id    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  ticket_code  VARCHAR(20) UNIQUE NOT NULL,
  customer_id  BIGINT REFERENCES customer(customer_id),
  project_id   BIGINT REFERENCES project(project_id),
  category_id  SMALLINT NOT NULL REFERENCES lkp_ticket_category(id),
  status_id    SMALLINT NOT NULL REFERENCES lkp_ticket_status(id) DEFAULT 1,
  priority     VARCHAR(10) CHECK (priority IN ('LOW','MEDIUM','HIGH','URGENT')),
  assigned_agent_id BIGINT REFERENCES agent(agent_id),
  raised_dt    TIMESTAMPTZ DEFAULT now(),
  resolved_dt  TIMESTAMPTZ,
  description  TEXT
);

-- =====================================================================
--  SECTION 13  —  TARGETS (drives KPI vs actual everywhere)
-- =====================================================================

CREATE TABLE target (
  target_id    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  project_id   BIGINT NOT NULL REFERENCES project(project_id),
  agent_id     BIGINT REFERENCES agent(agent_id),
  period_month CHAR(7) NOT NULL,
  metric_id    SMALLINT NOT NULL REFERENCES lkp_target_metric(id),
  target_value NUMERIC(18,2) NOT NULL,
  UNIQUE (project_id, agent_id, period_month, metric_id)
);

-- =====================================================================
--  SECTION 14  —  BUSINESS-RULE TRIGGERS (illustrative)
--  Auto-stamp first response; auto-flip unit to BOOKED on booking.
-- =====================================================================

CREATE OR REPLACE FUNCTION fn_set_first_response() RETURNS TRIGGER AS $$
BEGIN
  UPDATE lead
     SET first_response_dt = COALESCE(first_response_dt, NEW.activity_dt),
         last_activity_dt  = NEW.activity_dt,
         updated_at = now()
   WHERE lead_id = NEW.lead_id;
  RETURN NEW;
END; $$ LANGUAGE plpgsql;

CREATE TRIGGER trg_first_response
AFTER INSERT ON lead_activity
FOR EACH ROW EXECUTE FUNCTION fn_set_first_response();

CREATE OR REPLACE FUNCTION fn_book_unit() RETURNS TRIGGER AS $$
BEGIN
  IF NEW.status_id IN (1,2,3) THEN          -- Booked/Agreement/Registered
    UPDATE unit SET status_id = 4, updated_at = now() WHERE unit_id = NEW.unit_id;
  ELSIF NEW.status_id = 4 THEN              -- Cancelled -> release unit
    UPDATE unit SET status_id = 1, updated_at = now() WHERE unit_id = NEW.unit_id;
  END IF;
  RETURN NEW;
END; $$ LANGUAGE plpgsql;

CREATE TRIGGER trg_book_unit
AFTER INSERT OR UPDATE OF status_id ON booking
FOR EACH ROW EXECUTE FUNCTION fn_book_unit();

-- =====================================================================
--  SECTION 15  —  DATA WAREHOUSE / BI LAYER (analytics views)
--  Star-schema-friendly views Power BI connects to directly.
-- =====================================================================

-- Lead funnel fact (one row per lead, denormalized labels)
CREATE OR REPLACE VIEW vw_fact_lead AS
SELECT l.lead_id, l.lead_code, l.lead_dt::date AS lead_date,
       p.project_code, p.project_name,
       src.label AS source, stg.label AS stage, st.label AS status,
       sc.label AS score, a.full_name AS agent, cp.cp_name AS channel_partner,
       l.first_response_dt,
       EXTRACT(EPOCH FROM (l.first_response_dt - l.lead_dt))/60 AS first_response_min,
       CASE WHEN stg.funnel_order >= 3 THEN 1 ELSE 0 END AS is_qualified
FROM lead l
JOIN project p ON p.project_id = l.project_id
JOIN lkp_lead_source src ON src.id = l.source_id
JOIN lkp_lead_stage  stg ON stg.id = l.stage_id
JOIN lkp_lead_status st  ON st.id = l.status_id
LEFT JOIN lkp_lead_score sc ON sc.id = l.score_id
LEFT JOIN agent a ON a.agent_id = l.assigned_agent_id
LEFT JOIN channel_partner cp ON cp.cp_id = l.cp_id;

-- Marketing performance fact (CPL etc. computed in BI)
CREATE OR REPLACE VIEW vw_fact_marketing AS
SELECT s.spend_date, p.project_code, pl.label AS platform, c.campaign_name,
       SUM(s.spend) AS spend, SUM(s.impressions) AS impressions,
       SUM(s.clicks) AS clicks, SUM(s.leads_generated) AS leads
FROM ad_spend_daily s
JOIN project p ON p.project_id = s.project_id
JOIN lkp_ad_platform pl ON pl.id = s.platform_id
JOIN campaign c ON c.campaign_id = s.campaign_id
GROUP BY s.spend_date, p.project_code, pl.label, c.campaign_name;

-- Booking fact
CREATE OR REPLACE VIEW vw_fact_booking AS
SELECT b.booking_id, b.booking_code, b.booking_date, p.project_code,
       u.unit_code, cfg.label AS configuration, b.agreement_value,
       b.discount_amount, bs.label AS booking_status,
       a.full_name AS sales_agent, cp.cp_name AS channel_partner
FROM booking b
JOIN project p ON p.project_id = b.project_id
JOIN unit u ON u.unit_id = b.unit_id
JOIN lkp_configuration cfg ON cfg.id = u.config_id
JOIN lkp_booking_status bs ON bs.id = b.status_id
LEFT JOIN agent a ON a.agent_id = b.sales_agent_id
LEFT JOIN channel_partner cp ON cp.cp_id = b.cp_id;

-- Collection efficiency fact
CREATE OR REPLACE VIEW vw_fact_collection AS
SELECT ps.payment_id, b.project_id, p.project_code, ps.due_date, ps.due_amount,
       ps.received_amount, ps.received_date,
       ps.due_amount - ps.received_amount AS outstanding,
       CASE WHEN ps.due_date < CURRENT_DATE AND ps.received_amount < ps.due_amount
            THEN ps.due_amount - ps.received_amount ELSE 0 END AS overdue_amount,
       pst.label AS payment_status
FROM payment_schedule ps
JOIN booking b ON b.booking_id = ps.booking_id
JOIN project p ON p.project_id = b.project_id
JOIN lkp_payment_status pst ON pst.id = ps.status_id;

-- Inventory absorption fact
CREATE OR REPLACE VIEW vw_fact_inventory AS
SELECT p.project_code, cfg.label AS configuration, us.label AS unit_status,
       COUNT(*) AS units, SUM(u.total_price) AS inventory_value
FROM unit u
JOIN project p ON p.project_id = u.project_id
JOIN lkp_configuration cfg ON cfg.id = u.config_id
JOIN lkp_unit_status us ON us.id = u.status_id
GROUP BY p.project_code, cfg.label, us.label;

COMMIT;

-- =====================================================================
--  END OF SCHEMA
--  Next steps for developers:
--   1. Load master data: business_unit, city, project (4), tower, unit.
--   2. Wire automations (Section 16 of the spec doc): lead assignment,
--      SLA escalation, follow-up & collection reminders, WhatsApp triggers.
--   3. Point Power BI at the vw_fact_* views; build the 10 dashboards.
-- =====================================================================
