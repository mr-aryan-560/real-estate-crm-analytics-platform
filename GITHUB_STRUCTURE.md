# 📁 GITHUB_STRUCTURE.md — Repository Packaging Guide

How to organise the EstateCRM artifacts into a clean, professional GitHub repository. The files currently sit **flat** in one folder; this guide maps each into a conventional structure and lists the small packaging files to add.

---

## 1. Recommended repository layout

```
estatecrm/
├── README.md                         # Project overview (already written)
├── LICENSE                           # ➕ add (e.g. MIT or Proprietary)
├── .gitignore                        # ➕ add
├── PROJECT_STATUS.md                 # Architecture audit
├── RELEASE_NOTES_V1.md               # V1 release notes
├── CHANGELOG.md                      # ➕ optional (mirror release notes going forward)
│
├── db/
│   ├── realestate_crm_schema_v2.sql  # CANONICAL schema
│   └── table_creation_order.md
│
├── api/
│   └── openapi.yaml                  # OpenAPI 3.0.3 contract
│
├── docs/
│   ├── EstateCRM_Developer_Handoff_Package.docx   # Canonical 23-section handoff
│   ├── RealEstate_CRM_BI_Platform_Spec_V2.docx
│   ├── RealEstate_CRM_DataModel_KPI_v2.xlsx
│   ├── RealEstate_Prototype_Dataset_v2.xlsx
│   ├── RealEstate_CRM_UIUX_Wireframes.docx
│   ├── EstateCRM_HiFi_Design_System.docx
│   └── erd/
│       ├── crm_erd.mermaid           # version-controlled source
│       ├── crm_erd.svg
│       └── crm_erd.png
│
├── design/
│   ├── hifi/                         # 14 hi-fi SVGs (from hifi_svg/)
│   └── wireframes/                   # 28 wireframe SVGs (from wireframes_svg/)
│
├── prototype/
│   └── EstateCRM_Prototype.html      # Clickable React + MUI demo
│
└── archive/                          # superseded V1 artifacts (kept for history)
    ├── RealEstate_Analytics_CRM_Blueprint.docx
    ├── RealEstate_CRM_BI_Platform_Spec.docx          # V1 (16-module)
    ├── RealEstate_CRM_Developer_Handoff.docx         # V1
    ├── RealEstate_CRM_DataModel_KPI.xlsx             # V1
    ├── RealEstate_Prototype_Dataset.xlsx             # V1
    └── realestate_crm_schema.sql                     # V1
```

> **Canonical vs archived:** keep only the **V2** schema, dataset, KPI workbook, spec and handoff in active folders. Move the older V1 copies to `/archive` so contributors are never confused about the source of truth.

---

## 2. File-move map (current → target)

| Current (flat) | Move to |
|---|---|
| `realestate_crm_schema_v2.sql` | `db/` |
| `table_creation_order.md` | `db/` |
| `openapi.yaml` | `api/` |
| `EstateCRM_Developer_Handoff_Package.docx` | `docs/` |
| `RealEstate_CRM_BI_Platform_Spec_V2.docx` | `docs/` |
| `RealEstate_CRM_DataModel_KPI_v2.xlsx` | `docs/` |
| `RealEstate_Prototype_Dataset_v2.xlsx` | `docs/` |
| `RealEstate_CRM_UIUX_Wireframes.docx` | `docs/` |
| `EstateCRM_HiFi_Design_System.docx` | `docs/` |
| `crm_erd.*` | `docs/erd/` |
| `hifi_svg/*` | `design/hifi/` |
| `wireframes_svg/*` | `design/wireframes/` |
| `EstateCRM_Prototype.html` | `prototype/` |
| `*_v1 / non-v2 duplicates*` | `archive/` |
| `*.zip` (SVG bundles) | drop (folders replace them) |

---

## 3. Packaging files to add

### `.gitignore`
```gitignore
# OS / editor
.DS_Store
Thumbs.db
*.swp
.idea/
.vscode/

# Node (for the future app)
node_modules/
dist/
build/
.env
.env.*

# Office temp
~$*.docx
~$*.xlsx

# Logs
*.log
```

### `LICENSE`
Choose one and add at root:
- **Proprietary** (recommended for a client product) — "All rights reserved."
- **MIT** (if you want it as an open portfolio piece).

### `CHANGELOG.md`
Seed it from `RELEASE_NOTES_V1.md` and append every release going forward (Keep-a-Changelog format).

### `CONTRIBUTING.md` *(optional, if a team will collaborate)*
Branching model, commit conventions, how to run the schema and prototype.

---

## 4. Suggested repo metadata

| Field | Value |
|---|---|
| **Repo name** | `estatecrm` |
| **Description** | Enterprise real-estate CRM + BI platform — schema, API, KPIs, UI & prototype (V1 design/handoff) |
| **Topics / tags** | `crm` · `real-estate` · `postgresql` · `nestjs` · `react` · `material-ui` · `power-bi` · `openapi` · `business-intelligence` |
| **Default branch** | `main` |
| **First tag** | `v1.0` (annotate with `RELEASE_NOTES_V1.md`) |

---

## 5. Recommended README enhancements for the portfolio

- Embed 1–2 hi-fi PNGs (e.g. `design/hifi/dashboard_dark.svg`) near the top for instant visual impact.
- Add shields for the tag (`v1.0`) and "design complete" status.
- Link `PROJECT_STATUS.md` and `RELEASE_NOTES_V1.md` from the README header.

---

## 6. Suggested commit & tag sequence

```bash
git init
git add .
git commit -m "chore: EstateCRM V1.0 — design & developer-handoff package"
git branch -M main
git tag -a v1.0 -m "EstateCRM V1.0 (frozen design & handoff)"
git remote add origin <your-repo-url>
git push -u origin main --tags
```

---
*Packaging only — no architecture changes. Once foldered, update the README's repository-structure section to match (it currently shows this exact layout).*
