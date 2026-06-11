<div align="center">

# 🏢 EstateCRM

### Enterprise Real-Estate CRM, Data Warehouse & Business-Intelligence Platform

*A custom, multi-project CRM that turns raw real-estate operations data into decisions — from lead capture to booking, collections and management dashboards.*

![Status](https://img.shields.io/badge/status-V1%20frozen-success)
![Database](https://img.shields.io/badge/database-PostgreSQL%2015%2B-336791)
![Backend](https://img.shields.io/badge/backend-NestJS-E0234E)
![Frontend](https://img.shields.io/badge/frontend-React%20%2B%20MUI-007FFF)
![BI](https://img.shields.io/badge/analytics-Power%20BI-F2C811)
![API](https://img.shields.io/badge/API-OpenAPI%203.0.3-6BA539)
![License](https://img.shields.io/badge/license-Proprietary-lightgrey)

</div>

---

## 📑 Table of Contents

1. [Project Overview](#-project-overview)
2. [Business Problem](#-business-problem)
3. [Solution Architecture](#-solution-architecture)
4. [CRM Modules](#-crm-modules)
5. [Database Design](#-database-design)
6. [KPI Framework](#-kpi-framework)
7. [API Architecture](#-api-architecture)
8. [Dashboard Design](#-dashboard-design)
9. [Prototype Screens](#-prototype-screens)
10. [Future Roadmap](#-future-roadmap)
11. [Technology Stack](#-technology-stack)
12. [Repository Structure](#-repository-structure)
13. [Getting Started](#-getting-started)

---

## 🎯 Project Overview

**EstateCRM** is an end-to-end operating system for a real-estate developer running multiple projects. It unifies marketing, sales, inventory, collections, channel-partner management and management reporting onto **one PostgreSQL database**, exposed through a **NestJS REST API** and consumed by a **React + Material UI** web app, with **Power BI** for analytics and **WhatsApp Business API** for customer engagement.

| | |
|---|---|
| **Portfolio** | Antara · Avirat · Dream Homes 2 *(Balaghat, MP)* · Singar City *(Raipur, CG)* |
| **Architecture** | Multi-business-unit · Multi-city · Multi-project |
| **Modules** | 26 functional modules |
| **Scope** | Version 1 — **frozen**. Schema, API and KPI logic are the contract. |
| **Design goal** | Capture data once → model it → deliver insight → drive action |

> **Why "data once, decisions everywhere"?** Every metric on every screen and dashboard traces back to exactly one governed field, so numbers always reconcile.

---

## 💡 Business Problem

Before EstateCRM, operations data lived in disconnected silos — **Excel, Google Sheets, WhatsApp, Meta Ads and Google Ads** — with no single source of truth.

| Pain point | Impact | How EstateCRM solves it |
|---|---|---|
| Leads tracked in sheets & WhatsApp | Leads go cold; no response-time visibility | Timestamped lead lifecycle, SLA & follow-up tracking |
| Ad platforms reported separately | True CPL / CAC / ROAS unknown | Ad spend joined to leads & bookings |
| Manual booking sheets | Funnel conversion & velocity invisible | One funnel with stage-by-stage conversion |
| Project-specific inventory files | No live absorption or sell-out view | Live unit-status model + absorption analytics |
| Collections handled offline | Receivables & efficiency not visible | Collection schedule + ledger + aging |

**Result:** numbers took days to assemble, rarely reconciled, and decisions were made on gut feel. EstateCRM replaces that with a governed model and a daily → weekly → monthly review rhythm.

---

## 🏗 Solution Architecture

A layered architecture — data is captured once, flows into the warehouse, is modelled for analytics, and is delivered to users, dashboards and automations.

```mermaid
flowchart LR
    subgraph Clients
        UI[React + MUI SPA]
        WA[WhatsApp]
    end
    subgraph Application
        API[NestJS REST API<br/>JWT · RBAC]
        JOBS[BullMQ Workers<br/>SLA · reminders · expiry]
    end
    subgraph Integrations
        META[Meta Lead Ads]
        WABA[WhatsApp Business API]
    end
    subgraph Data
        DB[(PostgreSQL<br/>OLTP — frozen schema)]
        VIEWS[(vw_fact_* views)]
        OBJ[(Object Storage<br/>documents)]
    end
    BI[Power BI]

    UI --> API
    META --> API
    API --> DB
    API --> JOBS
    JOBS --> WABA --> WA
    DB --> VIEWS --> BI
    API --> OBJ
```

| Layer | Responsibility | Technology |
|---|---|---|
| Clients | UI & engagement | React + MUI · WhatsApp · email/SMS |
| Application | Business logic, validation, RBAC | NestJS (modular monolith) + Passport JWT |
| Async / Jobs | Timers, reminders, escalations | BullMQ + Redis |
| Integrations | External systems | WhatsApp Business, Meta Lead Ads, Power BI |
| Operational DB | System of record | PostgreSQL (frozen schema) |
| Warehouse / BI | Analytics | PostgreSQL reporting views → Power BI |

---

## 🧩 CRM Modules

26 modules on one integrated dataset:

**Core (1–16):** Project Management · Inventory · Lead Management · Sales Funnel · Site Visit · Booking · Collection · Customer Lifecycle · Channel Partner · Marketing · WhatsApp · Construction Tracking · Sales Team · Customer Support · Financial Tracking · Reporting & Analytics

**Phase 2 (17–26):** Customer Master · Follow-up · Telecalling · Reservation · Document · HR & Incentive · Legal & Registration · Collection Ledger · Channel Partner CRM · Inventory Analytics

| Domain | Key modules |
|---|---|
| 🎯 **Marketing & Lead** | Lead Management, Marketing, WhatsApp, Telecalling, Follow-up |
| 💼 **Sales** | Sales Funnel, Site Visit, Reservation, Booking, Customer 360 |
| 🏠 **Inventory** | Inventory Management, Inventory Analytics, Construction Tracking |
| 💰 **Finance** | Collection, Collection Ledger, Financial Tracking, HR & Incentive |
| 🤝 **Partners & Legal** | Channel Partner CRM, Legal & Registration, Document Management |
| 📊 **Intelligence** | Reporting & Analytics, Dashboard / KPI engine |

---

## 🗄 Database Design

- **Engine:** PostgreSQL 15+ · **31 entity tables** + **46 standardized lookup (`lkp_*`) tables**
- **Keys:** surrogate `BIGINT` identity PKs + human-readable business codes (`project_code`, `unit_code`, `lead_code`)
- **Integrity:** foreign keys everywhere · `CHECK` constraints (phone, email, price, %) · phone-based lead dedup
- **Automation:** triggers auto-stamp first response and flip unit status on booking/cancel
- **Warehouse:** star-schema `vw_fact_*` / `vw_inventory_*` views for Power BI

```mermaid
erDiagram
    project ||--o{ unit : contains
    project ||--o{ lead : generates
    lead ||--o{ site_visit : visits
    lead ||--o{ follow_up : scheduled
    lead ||--o{ reservation : reserves
    unit ||--o{ reservation : held_by
    lead ||--o{ booking : converts
    unit ||--o{ booking : sold_as
    booking ||--o{ payment_schedule : schedules
    booking ||--o{ collection_ledger : ledger
    booking ||--o{ legal_registration : tracks
    lead ||--o{ customer : becomes
    channel_partner ||--o{ booking : credited
```

📂 **Full schema:** [`realestate_crm_schema_v2.sql`](realestate_crm_schema_v2.sql) · **Data dictionary (176 fields):** [`RealEstate_CRM_DataModel_KPI_v2.xlsx`](RealEstate_CRM_DataModel_KPI_v2.xlsx) · **Diagram:** [`crm_erd.svg`](crm_erd.svg) / [`crm_erd.mermaid`](crm_erd.mermaid)

---

## 📈 KPI Framework

**71 KPIs** defined once in the semantic layer so the same number means the same thing everywhere. Headline metrics:

| Domain | KPI | Formula | Benchmark |
|---|---|---|---|
| Marketing | **CPL** | Ad spend ÷ Leads | calibrate |
| Marketing | **ROAS** | Booking value ÷ Ad spend | > 20–40× |
| Sales | **Lead → Booking %** | Net bookings ÷ Leads | ~1.5–4% |
| Sales | **SV → Booking %** | Bookings ÷ Completed SV | ~20–35% |
| CRM | **First Response Time** | avg(first contact − created) | < 15 min |
| CRM | **Follow-up Adherence %** | Done ÷ (Done+Overdue+Missed) | > 85% |
| Telecalling | **Connect Rate %** | Connected ÷ Total calls | > 50–60% |
| Inventory | **Absorption %** | Sold units ÷ Total units | vs plan |
| Collections | **Collection Efficiency %** | Received ÷ Demand due-to-date | > 90% |

> ✅ The KPI engine was validated against a labeled prototype dataset with **zero formula errors** — every metric reconciles across sheets.

📂 **Catalog:** [`RealEstate_CRM_DataModel_KPI_v2.xlsx`](RealEstate_CRM_DataModel_KPI_v2.xlsx) (tab *KPI Catalog*)

---

## 🔌 API Architecture

REST + JSON · **JWT bearer auth** · paginated & filterable list endpoints · consistent error envelope `{ statusCode, error, message, details[] }`. Full machine-readable contract: **[`openapi.yaml`](openapi.yaml)** (OpenAPI 3.0.3 — **36 endpoints, 26 schemas**, importable into Swagger / Postman / codegen).

| Group | Base path | Key endpoints |
|---|---|---|
| Auth | `/auth` | `login` · `refresh` · `logout` · `me` |
| Leads | `/leads` | list · create *(dedup)* · `/stage` · `/assign` · `/activities` |
| Follow-ups | `/follow-ups` | list · `/overdue` · `/{id}/complete` |
| Site Visits | `/site-visits` | list · create · `/{id}/status` |
| Bookings | `/bookings` | create · `/{id}/status` · `/{id}/payments` · `/{id}/ledger` |
| Customers | `/customers` | list · `/{id}` · `/{id}/documents` |
| Inventory | `/units` · `/reservations` | units · `inventory-summary` · reservations CRUD |
| Collections | `/collections` | list · `/overdue` · `/{id}/receipt` |
| Channel Partners | `/channel-partners` | list · `/{id}/performance` |
| Dashboard | `/dashboards/{board}` | executive · marketing · sales · crm · inventory · collections |

**Security:** access token (15 min) + rotating refresh token (7 d) · argon2/bcrypt hashing · per-route `@Roles()` RBAC.

---

## 📊 Dashboard Design

Ten Power BI dashboards, each filtering by project & date — so the same pages serve one project or the consolidated portfolio.

| # | Dashboard | Audience | Headline KPIs |
|---|---|---|---|
| 1 | Executive | Owner / Directors | Funnel · Net Bookings · Value · Collection % · ROAS |
| 2 | Marketing | Marketing team | Spend · CPL · CAC · ROAS · Source mix |
| 3 | Sales & Funnel | Sales Head | Conversions · Velocity · Agent leaderboard |
| 4 | CRM / Lead Quality | Sales Head / Tele-calling | Response time · SLA % · Follow-up % |
| 5 | Inventory | Owner / Sales Head | Status matrix · Absorption · Sell-out forecast |
| 6 | Collections | Finance / CRM | Efficiency · Receivables aging · Overdue |
| 7 | Channel Partner | Sales Head | CP leads · bookings · commission |
| 8 | Construction | Projects | % complete · planned vs actual |
| 9 | Finance | Owner / CFO | Revenue · cash-flow forecast · ROI |
| 10 | Telecalling / Legal | Ops | Connect rate · registration pipeline |

> Power BI connects via a **read-only reporting role** to the `vw_fact_*` views only — never to base tables — so analytics never contend with transactional writes.

---

## 🖼 Prototype Screens

High-fidelity designs (light + dark, Material UI) and a clickable React + MUI prototype.

| Artifact | Description |
|---|---|
| 🎨 **Hi-fi designs** | 7 screens × light/dark SVG → `hifi_svg/` *(Dashboard, Lead List, Lead Detail, Customer 360, Inventory, Booking, Collections)* |
| 📐 **Wireframes** | 14 screens × desktop/mobile SVG → `wireframes_svg/` |
| ⚡ **Clickable prototype** | [`EstateCRM_Prototype.html`](EstateCRM_Prototype.html) — React + MUI, dark theme, light/dark toggle, full flow |
| 📘 **Design system** | [`EstateCRM_HiFi_Design_System.docx`](EstateCRM_HiFi_Design_System.docx) — colors, typography, spacing, components |

**Core flow:** `Dashboard → Leads → Lead Detail → Site Visit → Reservation → Booking → Customer 360 → Collections`

**Brand:** deep estate-navy `#15314B` + warm gold `#C8A24C` · modern SaaS · responsive · light & dark.

---

## 🚀 Future Roadmap

| Phase | Focus | Highlights |
|---|---|---|
| **V1** ✅ | Frozen scope | 26 modules · schema · API · KPIs · UI · prototype |
| **V1.1** | Build-out | Vite + MUI app · NestJS services · Power BI live · WhatsApp templates |
| **V2** | Intelligence | Lead scoring & forecasting models · AI-assisted follow-ups · attribution |
| **V2.1** | Scale | Mobile app · channel-partner self-serve portal · advanced incentive engine |
| **V3** | Expansion | Multi-developer / white-label · marketplace integrations · customer self-service |

> Any change that alters the frozen schema, API or KPI definitions is logged into the **V2 backlog** — V1 is the contract.

---

## 🛠 Technology Stack

| Layer | Technology |
|---|---|
| **Database** | PostgreSQL 15+ |
| **Backend** | Node.js 20 · NestJS · TypeScript · TypeORM/Prisma · Passport JWT |
| **Frontend** | React 18 · Vite · Material UI v5 · React Hook Form + Zod · TanStack Query |
| **Async / Queue** | BullMQ + Redis |
| **Analytics / BI** | Power BI (over `vw_fact_*` views) |
| **Integrations** | WhatsApp Business (Cloud API) · Meta Lead Ads |
| **Infra** | Docker · Nginx · S3-compatible object storage |
| **API Spec** | OpenAPI 3.0.3 |

---

## 📁 Repository Structure

```
EstateCRM/
├── README.md
├── db/
│   ├── realestate_crm_schema_v2.sql        # Run-ready PostgreSQL schema
│   └── table_creation_order.md             # Dependency-ordered build sequence
├── docs/
│   ├── EstateCRM_Developer_Handoff_Package.docx   # 23-section master handoff
│   ├── crm_erd.svg / .mermaid / .png              # Entity relationship diagram
│   ├── RealEstate_CRM_DataModel_KPI_v2.xlsx        # Data dictionary + KPI catalog
│   ├── RealEstate_Prototype_Dataset_v2.xlsx        # Labeled prototype dataset
│   ├── EstateCRM_HiFi_Design_System.docx           # Visual design system
│   └── RealEstate_CRM_UIUX_Wireframes.docx         # Wireframe specifications
├── api/
│   └── openapi.yaml                        # OpenAPI 3.0.3 contract
├── design/
│   ├── hifi_svg/                           # Hi-fi screens (light/dark)
│   └── wireframes_svg/                     # Wireframes (desktop/mobile)
└── prototype/
    └── EstateCRM_Prototype.html            # Clickable React + MUI prototype
```

*(File names above match the artifacts in this project folder; arrange into folders when committing.)*

---

## ⚡ Getting Started

```bash
# 1) Database
createdb estatecrm
psql -d estatecrm -f db/realestate_crm_schema_v2.sql     # seeds lookups, tables, triggers, views

# 2) API (NestJS) — once scaffolded
cd api && npm install && npm run start:dev               # build against openapi.yaml

# 3) Frontend (React + MUI) — once scaffolded
cd web && npm install && npm run dev

# 4) Explore the design
#    open prototype/EstateCRM_Prototype.html in a browser (light/dark toggle, full flow)
#    import openapi.yaml into Swagger UI / Postman
#    import design/*.svg into Figma
```

**Roles to create:** an application role (read/write on `crm.*`) and a read-only reporting role (`SELECT` on `vw_*` only) for Power BI.

---

<div align="center">

**EstateCRM** — *Transforming real-estate operations data into decisions.*

Built for Antara · Avirat · Dream Homes 2 · Singar City · Version 1 (frozen)

</div>
