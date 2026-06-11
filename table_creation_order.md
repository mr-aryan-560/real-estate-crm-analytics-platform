# PostgreSQL Table Creation Order — Real Estate CRM (frozen V1)

Create objects in the tier order below. A parent must exist before any table that
references it (foreign keys). This order matches `realestate_crm_schema_v2.sql` when run
top-to-bottom; use this as the dependency map for migrations, seed scripts and ORM sync.

> Rule of thumb: **lookups → root masters → masters → leads/funnel → sales → finance → triggers → views.**

---

## Tier 0 — Lookup / picklist tables (no dependencies — create first)

All `lkp_*` tables (46 total). They have no FKs and every categorical column references one of them.

```
lkp_business_unit_type, lkp_project_type, lkp_project_stage, lkp_project_status,
lkp_configuration, lkp_unit_status, lkp_lead_source, lkp_lead_stage, lkp_lead_status,
lkp_lead_score, lkp_lost_reason, lkp_budget_range, lkp_activity_type, lkp_activity_outcome,
lkp_sitevisit_status, lkp_booking_status, lkp_payment_plan, lkp_payment_status,
lkp_payment_mode, lkp_customer_category, lkp_agent_role, lkp_cp_role, lkp_cp_status,
lkp_ad_platform, lkp_campaign_type, lkp_wa_msg_type, lkp_wa_status, lkp_ticket_category,
lkp_ticket_status, lkp_construction_status, lkp_target_metric,
-- Phase 2 additions:
lkp_kyc_status, lkp_followup_mode, lkp_followup_status, lkp_call_type, lkp_call_disposition,
lkp_reservation_status, lkp_document_type, lkp_document_status, lkp_legal_stage,
lkp_legal_status, lkp_incentive_type, lkp_payout_status, lkp_ledger_entry_type,
lkp_department, lkp_cp_tier
```
Seed each lookup immediately after creation (INSERTs are in the schema).

## Tier 1 — Root masters
| Order | Table | Depends on |
|------:|-------|-----------|
| 1 | `business_unit` | lkp_business_unit_type |
| 2 | `city` | — |

## Tier 2 — Project
| Order | Table | Depends on |
|------:|-------|-----------|
| 3 | `project` | business_unit, city, lkp_project_type/stage/status |

## Tier 3 — Project children & independent masters
| Order | Table | Depends on |
|------:|-------|-----------|
| 4 | `tower_phase` | project |
| 5 | `team` | project |
| 6 | `campaign` | project, lkp_ad_platform, lkp_campaign_type |
| 7 | `incentive_plan` | lkp_incentive_type, lkp_department |

## Tier 4 — People & inventory (note: agent before channel_partner)
| Order | Table | Depends on |
|------:|-------|-----------|
| 8 | `agent` | team, project, lkp_agent_role |
| 9 | `employee` | lkp_department, agent, employee (self-ref manager) |
| 10 | `channel_partner` | lkp_cp_role/status/tier, **agent** (relationship_mgr_id) |
| 11 | `unit` | project, tower_phase, lkp_configuration, lkp_unit_status |
| 12 | `ad_spend_daily` | campaign, project, lkp_ad_platform |
| 13 | `construction_milestone` | project, tower_phase, lkp_construction_status |
| 14 | `project_finance` | project |
| 15 | `target` | project, agent, lkp_target_metric |
| 16 | `cp_engagement` | channel_partner, agent |

## Tier 5 — Lead (funnel spine)
| Order | Table | Depends on |
|------:|-------|-----------|
| 17 | `lead` | project, campaign, channel_partner, agent, + lead lookups |

## Tier 6 — Lead children & customer
| Order | Table | Depends on |
|------:|-------|-----------|
| 18 | `lead_stage_history` | lead, agent, lkp_lead_stage |
| 19 | `lead_activity` | lead, agent, lkp_activity_type/outcome |
| 20 | `follow_up` | lead, agent, lkp_followup_mode/status |
| 21 | `call_log` | lead, agent, lkp_call_type/disposition |
| 22 | `site_visit` | lead, project, agent, channel_partner, lkp_sitevisit_status |
| 23 | `customer` | lead (source_lead_id), lkp_customer_category, lkp_kyc_status |

## Tier 7 — Booking (needs lead, customer, unit)
| Order | Table | Depends on |
|------:|-------|-----------|
| 24 | `booking` | lead, customer, unit, project, agent, channel_partner, lkp_booking_status, lkp_payment_plan |

## Tier 8 — Booking children (note: reservation needs booking for converted_booking_id)
| Order | Table | Depends on |
|------:|-------|-----------|
| 25 | `reservation` | unit, lead, customer, agent, **booking**, lkp_reservation_status |
| 26 | `payment_schedule` | booking, lkp_payment_status, lkp_payment_mode |
| 27 | `legal_registration` | booking, agent, lkp_legal_stage/status |
| 28 | `incentive_payout` | employee, agent, booking, incentive_plan, lkp_payout_status |
| 29 | `support_ticket` | customer, project, agent, lkp_ticket_category/status |
| 30 | `whatsapp_activity` | lead, customer, project, lkp_wa_msg_type/status |
| 31 | `document` | (polymorphic — no hard FK; create after referenced entities), lkp_document_type/status |

## Tier 9 — Ledger (needs booking + payment_schedule)
| Order | Table | Depends on |
|------:|-------|-----------|
| 32 | `collection_ledger` | booking, payment_schedule, lkp_ledger_entry_type, lkp_payment_mode |

## Tier 10 — Functions & triggers
```
fn_set_first_response()  ->  trigger trg_first_response ON lead_activity
fn_book_unit()           ->  trigger trg_book_unit ON booking
```

## Tier 11 — Analytics views (depend on many tables — create last)
```
vw_fact_lead, vw_fact_marketing, vw_fact_booking, vw_fact_collection, vw_fact_inventory,
vw_inventory_analytics, vw_inventory_absorption, vw_fact_followup, vw_fact_calls, vw_fact_ledger
```

---

### Drop order (for teardown)
Reverse the above: **views → triggers/functions → tier 9 → … → tier 1 → lookups.**
Or use `DROP SCHEMA crm CASCADE;` in non-production environments.

### Notes for the migration tooling
- If using TypeORM / Prisma `synchronize`, disable auto-sync in production and use the
  provided SQL as the source of truth; the ORM's FK ordering will otherwise differ.
- `document.entity_id` is a **polymorphic** reference (meaning set by `entity_type`); enforce
  its integrity in the application layer, not via a database FK.
- `employee.manager_emp_id` is a **self-reference**; allow NULL for top-of-tree records.
