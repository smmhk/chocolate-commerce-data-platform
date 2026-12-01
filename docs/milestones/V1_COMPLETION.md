# Chocolate Commerce — V1 Completion Record

> **Milestone date:** December 1, 2026  
> **Project:** Charlie’s Chocolate Factory — Omnichannel Retail Data Platform  
> **Version:** V1  
> **Development approach:** AI-assisted development  
> **Status:** V1 milestone reached; known limitations documented for V2

## 1. Project Timeline

| Metric | V1 |
| --- | --- |
| Project start | September 9, 2026 |
| V1 completion milestone | December 1, 2026 |
| Calendar duration | 84 days (12 weeks, inclusive) |
| Estimated active project days | Approximately 51 days |
| Estimated active-day ratio | 60.7% |
| Primary AI collaborator | ChatGPT |

The active-day estimate includes development, architecture design, technical learning, troubleshooting, synthetic data preparation, pipeline validation, analytics, documentation, presentation preparation, and web portfolio development. Multiple activities on the same calendar date count as one active day.

**Measurement note:** The 51-day estimate is carried forward from the project retrospective and the developer’s recollection. It is not an independently audited count of the complete ChatGPT conversation history, nor a measurement of hours worked. The calendar duration is calculated inclusively (22 days in September + 31 in October + 30 in November + 1 in December = 84 days). The estimated activity ratio is 51 / 84 × 100 = 60.7%. Dates use the Vancouver local calendar.

## 2. Project Objective

Build an end-to-end data platform for a fictional chocolate retailer, inspired by the business challenges of omnichannel retail. Integrate online commerce and in-store POS data, deliver a reproducible ingestion and transformation workflow, and produce unified business analytics.

This is an independent portfolio project using synthetic business data and a Square sandbox environment. It is not a production system or an implementation commissioned by Purdys Chocolatier.

## 3. V1 Architecture

```mermaid
flowchart LR
    A[Lovable online store] --> C[CSV exports / Python ingestion]
    B[Lovable POS simulation] --> D[Python mapping and Square API]
    D --> E[Square Sandbox]
    E --> F[Square API extraction]
    C --> G[PostgreSQL raw layer]
    F --> G
    G --> H[Google Cloud Storage]
    H --> I[BigQuery raw datasets]
    I --> J[dbt staging and analytics models]
    J --> K[Looker Studio dashboards]
    L[Kestra orchestration] -.-> C
    L -.-> F
    L -.-> G
    L -.-> H
    L -.-> I
```

The diagram summarizes the V1 logical data flow. It is not intended as an exhaustive specification of individual flows, dependencies, or deployment infrastructure.

## 4. Delivered Scope

- [x] Built a fictional online storefront and POS simulation.
- [x] Designed synthetic retail datasets for business analysis.
- [x] Integrated source data with the Square Sandbox using API-based workflows.
- [x] Implemented Python-based extraction, transformation, mapping, and ingestion.
- [x] Established PostgreSQL raw schemas and cloud storage / warehouse layers.
- [x] Implemented Kestra orchestration and pipeline execution metadata.
- [x] Developed data validation and reconciliation workflows.
- [x] Introduced dbt models and data tests in BigQuery.
- [x] Developed BI reporting for online and in-store sales analysis.
- [x] Prepared project presentation and web portfolio materials.

These items describe the V1 scope reported in the project discussions; they do not imply that every production-readiness requirement or every possible data test has been satisfied.

## 5. Data Milestone and Validation Snapshot

The following figures were reported during the November 29–December 1 project work. They are historical milestone snapshots, not newly executed database queries.

### Raw BigQuery datasets

| Dataset | Table | Reported rows |
| --- | --- | ---: |
| `raw_online` | `products` | 15 |
| `raw_online` | `customers` | 90 |
| `raw_online` | `customer_addresses` | 88 |
| `raw_online` | `orders` | 601 |
| `raw_online` | `order_items` | 1,547 |
| `raw_square` | `catalog_objects` | 15 |
| `raw_square` | `customers` | 177 |
| `raw_square` | `locations` | 5 |
| `raw_square` | `orders` | 339 |

### POS simulation and Square Sandbox

| Metric | Reported result |
| --- | ---: |
| Completed retail purchases in the application database | 400 |
| Cancelled retail orders in the application database | 9 |
| Refunded retail orders in the application database | 9 |
| Total retail orders in the application database | 418 |
| Completed purchases — VAN001 | 160 |
| Completed purchases — BUR001 | 119 |
| Completed purchases — RIC001 | 121 |
| Square orders represented in the warehouse snapshot | 339 |
| Square orders converted from OPEN to COMPLETED | 223 |
| Square orders remaining OPEN after conversion | 0 |
| Reported total of completed Square orders | CAD 13,595.22 |

The 400 completed purchases in the source application and the 339 orders in the Square warehouse snapshot represent different scopes. They must not be treated as equivalent populations or evidence of complete source-to-Square reconciliation. The difference requires documented scope and reconciliation before any completeness claim is made.

### Validation capabilities demonstrated

- Source-to-target record counts and CSV-to-BigQuery comparisons.
- Primary/foreign key relationship checks and customer identity mapping through reference IDs.
- Order status reconciliation and completion of the selected Square OPEN orders.
- Pipeline traceability through ingestion timestamps, orchestrator metadata, and pipeline run IDs.
- dbt data tests, including reported passing tests for `stg_square_orders`.

The reported dbt project inventory included 9 models, 45 data tests, and 9 sources. A full-suite pass is not independently established by this milestone record.

## 6. Technology Stack

| Layer | Technologies |
| --- | --- |
| Source applications | Lovable, online commerce, POS simulation |
| Retail integration | Square API, Square Sandbox |
| Data processing | Python, Pandas, SQL |
| Local storage | PostgreSQL, Docker |
| Orchestration | Kestra |
| Cloud storage | Google Cloud Storage |
| Data warehouse | BigQuery |
| Transformation and testing | dbt |
| Business intelligence | Looker Studio / Google Data Studio |
| Version control | Git, GitHub |
| AI collaboration | ChatGPT |

## 7. Learning and Engineering Outcomes

V1 provided practical experience across the complete data lifecycle: understanding source-system business logic, integrating heterogeneous data, designing ingestion pipelines, managing cloud storage and warehouse layers, transforming data for analytics, and communicating the resulting insights.

Key learning areas included API integration, order lifecycle management, schema and identifier mapping, orchestration, data quality, dimensional thinking, dbt transformations, and BI reporting. The project also connected prior e-commerce backend development experience with data engineering and analytics engineering practices.

## 8. AI Collaboration Baseline

V1 followed a developer-led, AI-assisted workflow. The developer defined project goals, selected scope, made design decisions, executed and reviewed implementation work, and used ChatGPT for technical guidance, debugging, learning, documentation, and portfolio development.

This record establishes a baseline for V2, where the intended approach is to delegate more development, testing, troubleshooting, and maintenance tasks to AI agents while retaining human oversight and verification.

No verified total working hours, AI time savings, or autonomous task-completion rates were collected for V1. These metrics should not be inferred from active-day counts.

## 9. Known Limitations and V2 Direction

V1 intentionally prioritizes a working end-to-end demonstration rather than production completeness.

| Area | V1 limitation / V2 direction |
| --- | --- |
| Payments and promotions | Extend payment and discount integration; document reconciliation rules. |
| Loyalty | Expand loyalty points and related transaction handling. |
| Order completion | Automate completion workflows with safeguards and validation. |
| Source-to-target completeness | Reconcile the application POS population against the Square and warehouse populations. |
| Source data integrity | Investigate the reported missing `CCF-WEB-000016` record in PostgreSQL. |
| Phone validation | Apply North American phone-number validation at source entry and integration boundaries. |
| Mapping persistence | Prevent loss of mapping information when export files are overwritten. |
| Advanced analytics | Explore cohort analysis, RFM, customer lifetime value, and AI-assisted BI. |
| Agentic development | Evaluate Claude, GitHub MCP, supported API/MCP integrations, and agent-assisted testing with human review. |

These are planned improvements and open issues, not claims of completed V2 functionality.

## 10. Deliverables

- [Online storefront](https://chocoflavor.dev/)
- [POS simulation](https://chocoflavor.dev/pos)
- [Web portfolio](https://chocolate-commerce-v0-1-en.vercel.app/)
- [Project presentation board](https://purdys-presentation-board.packedoasis9.chatgpt.site/)
- [Portfolio website source repository](https://github.com/smmhk/chocolate-commerce-v0.1-en)

These are previously recorded project links. Their current accessibility and deployed versions have not been independently verified for this document. Some may require authentication.

## 11. V1-to-V2 Comparison Baseline

| Metric | V1 | V2 |
| --- | --- | --- |
| Start date | 2026-09-09 | TBD |
| Completion date | 2026-12-01 | TBD |
| Calendar duration | 84 days | TBD |
| Active project days | ~51 (estimated) | To be tracked |
| Actual work hours | Not measured | To be tracked |
| Primary AI collaborator | ChatGPT | Claude (planned) |
| Development approach | AI-assisted, developer-led | Agent-assisted with increased delegation (planned) |
| AI-delegated tasks | Not systematically measured | To be tracked |
| Human interventions | Not systematically measured | To be tracked |
| Bug-resolution time | Not systematically measured | To be tracked |
| Verification and rework | Not systematically measured | To be tracked |

For V2, maintain a dated activity log and record task scope, work hours, AI delegation, verification outcomes, and rework. Compare like-for-like tasks and account for differences in project scope rather than treating calendar duration alone as a measure of productivity.

## 12. Release and Handover

- Recommended canonical location: `docs/milestones/V1_COMPLETION.md`.
- Planned Git version tag / release: `v1.0.0` (creation not verified).
- Include this record, architecture documentation, pipeline instructions, validation evidence, and the V2 backlog in the V2 handover.
- Keep this milestone snapshot stable; record later corrections explicitly rather than silently replacing historical figures.

---

**Completion statement:** Chocolate Commerce V1 reached its project milestone on December 1, 2026, after 84 calendar days and an estimated 51 active project days. It demonstrates a two-channel retail data platform from source applications through cloud analytics and establishes a documented foundation for V2.
