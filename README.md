# 🍫 Charlie's Chocolate Factory — Omnichannel Retail Data Platform

**A data engineering portfolio project for retail and e-commerce analytics**

Charlie's Chocolate Factory is a fictional Canadian chocolate retailer with a Lovable online store, a POS simulator, and a shared product catalog. The project uses Python, PostgreSQL, and Kestra to bring online CSV exports and Square Sandbox data into BigQuery. dbt transforms warehouse data into analytics-ready models, and Google Data Studio (formerly Looker Studio) presents online, in-store, and cross-channel retail insights.

**Current milestone (December 1, 2026): V1 complete.** The end-to-end data pipeline, Online and POS ingestion, dbt analytical models, seven-page BI report, and portfolio presentation have reached the V1 portfolio milestone. V2 will extend the business scope and introduce a more agent-driven engineering workflow.

[Project walkthrough](https://chocolate-commerce-v0-1-en.vercel.app/) · [Integrated analytics dashboard](https://datastudio.google.com/u/0/reporting/21ef132e-65f7-4ea7-a45a-7dfe39c5d727/page/p_9a4uc9pt9d) · [Portfolio PowerPoint](https://docs.google.com/presentation/d/10MhdGfXEm0RGOn59qJTu5c5enGqzYqhf/edit) · [V1 completion record](docs/milestones/V1_COMPLETION.md)

This independent project uses synthetic data and Square Developer Sandbox. It draws inspiration from omnichannel chocolate retailers such as Purdys Chocolatier and has no affiliation with them.

## 🏁 V1 milestone

| Metric | V1 |
|---|---|
| Project start | September 9, 2026 |
| Completion milestone | December 1, 2026 |
| Calendar duration | 84 days (12 weeks, inclusive) |
| Active project days | Approximately 51 days (estimated) |
| Sales channels | Online and Retail (POS) |
| Raw warehouse tables | 9 |
| BI report pages | 7 |
| Development approach | Developer-led, AI-assisted development with ChatGPT |

Active project days are a retrospective estimate based on project records, ChatGPT discussions, and the developer's recollection. They include development, learning, testing, documentation, and portfolio preparation; they are not measured working hours. V1 completion refers to the portfolio scope, not production readiness or full reconciliation of every source record. See [V1_COMPLETION.md](docs/milestones/V1_COMPLETION.md) for the detailed milestone and V2 comparison baseline. The `v1.0.0` Git tag/release is planned; its creation has not been verified.

## 🎞️ Portfolio presentation and live demos

The 89-slide presentation follows the project from the retail business question and synthetic transaction design through Python ingestion, PostgreSQL and BigQuery raw layers, Kestra orchestration, dbt modeling, and Online and POS analytics. It includes code excerpts, dated validation results, data-scope decisions, and the V2 roadmap.

| Deliverable | Link |
|---|---|
| Online storefront | [chocoflavor.dev](https://chocoflavor.dev/) |
| POS simulator | [Open POS demo](https://chocoflavor.dev/pos) |
| Web portfolio | [Project walkthrough](https://chocolate-commerce-v0-1-en.vercel.app/) |
| BI report | [Chocolate Commerce — Omnichannel Retail Analytics V1](https://datastudio.google.com/u/0/reporting/21ef132e-65f7-4ea7-a45a-7dfe39c5d727/page/p_9a4uc9pt9d) |
| Presentation | [Portfolio PowerPoint](https://docs.google.com/presentation/d/10MhdGfXEm0RGOn59qJTu5c5enGqzYqhf/edit) |
| Presentation board | [Project presentation board](https://purdys-presentation-board.packedoasis9.chatgpt.site/) |

Links reflect recorded project deliverables; current access permissions and deployed versions may vary.

## 🏗️ Architecture

```mermaid
flowchart TD
    A["Lovable online store / CSV exports"] --> C["Python ingestion"]
    P["Lovable POS simulator"] --> M["CSV / Python filtering and mapping"]
    M --> B["Square Sandbox APIs"]
    B --> C
    K["Kestra orchestration"] -.-> C
    K -.-> E
    K -.-> F
    C --> D["PostgreSQL raw schemas"]
    D --> E["Google Cloud Storage CSV snapshots"]
    E --> F["BigQuery raw datasets"]
    F --> G["dbt Online and Square staging"]
    G --> I["dbt intermediate models / facts / marts"]
    I --> H["Google Data Studio: Online, POS and omnichannel BI"]
```

The Lovable POS simulator generates synthetic retail records. Python filters and prepares Square payloads and maps products, stores, customers, and orders. The analytics pipeline reads retail orders from Square and online orders from CSV exports. The unified reporting approach uses one analytical source per channel to avoid counting the same retail order twice.

| Source channel | Analytics feed | Warehouse dataset |
|---|---|---|
| `ONLINE` | Lovable CSV exports filtered to online orders and related records | `raw_online` |
| `RETAIL` (POS) | Square Sandbox Catalog, Customers, Locations, and Orders APIs | `raw_square` |

The simulated store network includes Downtown Vancouver (`VAN001`), Burnaby (`BUR001`), and Richmond (`RIC001`). The Square Locations snapshot contains five records; the retail simulation targets the three named stores.

## 📍 Project status

| Phase | V1 delivered scope | Remaining work / V2 direction |
|---|---|---|
| Source simulation | Online storefront and POS simulator; 400 completed synthetic retail purchases in the application database | Extend payments, promotions, and loyalty |
| Local storage | Online CSV and Square API ingestion into separate PostgreSQL schemas | Improve recovery, source validation, and reconciliation |
| Orchestration | Kestra table flows and parent flows for Online and Square | Automate order completion and strengthen monitoring and rerun checks |
| Cloud ingestion | PostgreSQL → GCS → BigQuery loads for five Online and four Square tables | Evaluate incremental ingestion and stronger completeness checks |
| dbt modeling | Online and Square staging, unified orders, analytical facts and marts, and data tests | Expand payment/refund modeling and validate customer identity coverage |
| Reporting | Seven-page report covering Online, POS, channels, stores, products, customers, and cohorts | Reconcile metric differences and extend advanced analytics |
| Documentation | Web portfolio, presentation, and V1 milestone record | Record release and prepare V2 handover |

[Kestra orchestration](https://smmhk21.atlassian.net/browse/CHOC-20) · [dbt analytics](https://smmhk21.atlassian.net/browse/CHOC-22) · [Pipeline refactoring](https://smmhk21.atlassian.net/browse/CHOC-28)

## ✅ Validation evidence

These are dated results from project worklogs and the V1 completion and presentation records, not freshly executed database queries.

| Date | Check | Recorded result |
|---|---|---|
| November 10, 2026 | Compare Online Products GCS CSV with BigQuery | 15 rows on each side, 19 columns compared, zero mismatches |
| November 16, 2026 | Run the Online dbt staging build | Five views and 20 data tests; all 25 steps passed |
| November 17, 2026 | Validate enriched Online order items | All 1,544 source line items preserved; model and four tests passed |
| November 17, 2026 | Reconcile Online daily sales mart to source statuses | 580 completed Online orders totaling CAD 48,728.15 (historical snapshot) |
| November 29, 2026 | Persist final POS simulation dataset | 400 unique completed retail purchases with corresponding completed payment records in the application database |
| November 30, 2026 | Complete selected Square orders | 223 OPEN orders converted to COMPLETED; all 339 orders completed; zero remaining OPEN |
| November 30, 2026 | Test Square staging | `stg_square_orders` tests reported passing |
| December 1, 2026 | Record final raw warehouse snapshot | Five Online and four Square tables; counts below |
| December 1, 2026 | Record integrated dashboard metrics | 919 completed orders and CAD 56,541.66 in product revenue for the reported Executive Overview scope |

The November 30 dbt inventory reported 9 models, 45 data tests, and 9 sources at that point in development. This is not a final model inventory or evidence that the entire V1 test suite passed.

[Cloud ingestion and Products validation](docs/phase-4-gcs-bigquery-dbt-ko.md) · [Online staging build](docs/dbt_worklogs/chocolate_online_staging_v1_learning_note_2026-11-16.md) · [Intermediate and marts worklog](docs/dbt_worklogs/2026-11-17_online_intermediate_marts_analysis_learning_notes.md)

## 📊 Omnichannel retail analytics — V1

The integrated [BI report](https://datastudio.google.com/u/0/reporting/21ef132e-65f7-4ea7-a45a-7dfe39c5d727/page/p_9a4uc9pt9d) extends the original Online sales demo to POS and cross-channel reporting. It uses synthetic data and dbt analytical models in BigQuery.

### Executive Overview snapshot

Completed purchases in the documented business-date window of January 1, 2025 to October 31, 2026 (America/Vancouver):

| Channel | Completed orders | Product revenue (CAD) |
|---|---:|---:|
| Online | 580 | 43,593.98 |
| Retail (POS) | 339 | 12,947.68 |
| **Total** | **919** | **56,541.66** |

Product revenue excludes tax and shipping. The total is the sum of the two channel values (CAD 43,593.98 + CAD 12,947.68); it is not the same as gross order totals, net payment revenue, or profit. The separate Online Sales Overview reported 581 completed orders and CAD 48,800.57 in order amounts. Its order count differs by one from the unified Executive Overview. The difference in count and the exact reconciliation between the two reporting scopes remain open; do not combine these metrics as if they used identical definitions.

### Report coverage

| Report view | Analytical focus |
|---|---|
| Executive Overview | Completed orders, product revenue, and channel-level summary |
| Channel & Store Performance | Online vs. POS and retail store comparisons |
| Product Performance | Cross-channel product performance |
| Customer Analytics | Customer purchasing behavior and RFM exploration |
| Cohort & Retention | Repeat purchasing and cohort-based retention |
| Online Sales Overview | Online order counts, order amounts, and sales trends |
| Online Product Performance | Online product units sold and category performance |

The table lists the seven documented report views, not their verified navigation order. RFM (recency, frequency, monetary value) and cohort views are exploratory V1 analytics; customer identity and advanced retention validation remain improvement areas. Report styling was updated in V1, but full date-control and filter behavior was not independently revalidated.

### dbt modeling and metric grain

```mermaid
flowchart LR
    A["Online staging"] --> C["int_unified_orders"]
    B["stg_square_orders"] --> C
    C --> D["fct_orders: order grain"]
    D --> E["mart_daily_sales"]
    F["fct_sales: item grain"] --> G["Product / store-product reporting"]
```

This is a simplified analytical lineage from the documented V1 presentation, not an exhaustive dbt DAG. `mart_daily_sales` aggregates completed orders and `product_revenue` by `business_order_date` and `channel`. Order counts belong at order grain; units and product-level revenue belong at item grain. Both unified facts use the documented completed-order cohort.

The original Online sales overview uses `mart_online_daily_sales`; the product view uses `mart_online_product_sales`. The [Online product mart SQL](chocolate_dbt/models/marts/mart_online_product_sales.sql) groups by `order_date` and `product_id`. The November 17 historical analysis used one row per product; date-control and chart aggregation behavior should be checked against the deployed model.

A historical walkthrough example uses storefront order `CCF-WEB-000014`, recorded as `COMPLETED` with an order total of CAD 80.72. A separate dbt query illustrates product quantities for September 8, 2026. Order totals and product quantities are different-grain measures.

## 🔎 Warehouse snapshot and data quality

### Raw BigQuery tables — December 1, 2026

| `raw_online` table | Rows | `raw_square` table | Rows |
|---|---:|---|---:|
| `orders` | 601 | `orders` | 339 |
| `order_items` | 1,547 | `catalog_objects` | 15 |
| `products` | 15 | `customers` | 177 |
| `customers` | 90 | `locations` | 5 |
| `customer_addresses` | 88 | | |

Counts are reported historical snapshots and may change with subsequent loads.

### POS source scope vs. analytical scope

| Metric | Recorded result |
|---|---:|
| Completed POS purchases in Lovable application DB | 400 |
| Cancelled POS orders | 9 |
| Refunded POS orders | 9 |
| Total POS orders in application DB | 418 |
| Completed purchases — VAN001 | 160 |
| Completed purchases — BUR001 | 119 |
| Completed purchases — RIC001 | 121 |
| Completed Square orders in V1 warehouse | 339 |
| Remaining Square OPEN orders | 0 |
| Completed Square order totals (CAD) | 13,595.22 |

V1 deferred promotion/discount integration. Project documentation describes the 61-order gap (400 − 339) as the discounted orders excluded from the V1 Square load. The source and warehouse populations have not been fully reconciled by original order ID in this milestone record, so the reported exclusion is not proof of end-to-end completeness. The store counts describe the application population, not the 339-order analytical subset. The Square order total is a different metric from the CAD 12,947.68 POS product revenue shown in the unified dashboard.

### Data quality findings

- **Online join keys (November 15 snapshot).** All 1,544 Online line items matched orders via business `order_id` and products via `product_id`. All 88 address rows matched their customer by `customers.id`.
- **Square line-item grain (initial sample).** All 47 sampled lines matched nested Catalog Item Variation IDs; `(square_order_id, line_item_uid)` was unique across those lines.
- **Customer identity (historical investigation).** Of 600 Online orders, 278 matched the Online customer table directly, 262 referenced registered customer IDs missing from that table, and 60 were guest orders. All 78 distinct missing IDs were found in Square customer `reference_id`. These findings support explicit source-ID mapping, but do not establish complete customer reconciliation for the final warehouse snapshot.
- **POS sales eligibility.** The selected 339 Square orders were reported COMPLETED after status conversion. Simulated business dates should be used for sales analysis rather than assuming API processing timestamps represent transaction dates.

[Customer identity investigation](https://smmhk21.atlassian.net/browse/CHOC-41) · [Customer synchronization follow-up](https://smmhk21.atlassian.net/browse/CHOC-42)

## ⚙️ Pipeline and tooling

| Layer | Tools and implementation |
|---|---|
| Source preparation | Lovable / Supabase, Square Developer Sandbox, Python payload mapping |
| Local ingestion | Python, Pandas, SQLAlchemy, Docker, PostgreSQL |
| Orchestration | Kestra parent and table-level flows for each source |
| Cloud ingestion | Google Cloud Storage CSV snapshots and BigQuery raw tables |
| Transformation | dbt with the BigQuery adapter |
| Reporting | Google Data Studio |
| Project tracking | Git, GitHub, Jira |
| AI collaboration | ChatGPT for learning, design, debugging, implementation support, and documentation |

The Online loader replaces each selected table's rows within a PostgreSQL transaction. The raw layer retains source identifiers and records load metadata such as `ingested_at`, `orchestrator`, and `pipeline_run_id` to trace a run. Validation compares GCS CSV snapshots with BigQuery targets. Profiling checks the keys and relationships needed for dbt modeling.

The documented Kestra parent flows are `chocolate.online_raw_ingestion` and `chocolate.square_raw_ingestion`. Their child flows handle table-specific export, upload, load, and validation. Source CSV freshness and downstream analytics runs are separate from raw ingestion. Date-parameterized CSV workflows were introduced during V1; consult the actual flow definitions for current IDs and parameters.

## 📁 Repository structure

| Path | Responsibility |
|---|---|
| `src/clients/square/` | Square API client and authentication configuration |
| `src/pipelines/source_to_square/` | Prepare synthetic retail data in Square Sandbox |
| `src/pipelines/ingestion/` | Load Online CSV and Square API data into PostgreSQL |
| `src/pipelines/export/` | Export PostgreSQL snapshots for downstream loading |
| `src/pipelines/validation/` | Compare GCS CSV snapshots with BigQuery tables |
| `src/snapshots/` | Shared snapshot and reconciliation logic |
| `chocolate_dbt/` | dbt project |
| `scripts/`, `tests/` | Inspection scripts and automated checks |
| `data/sample/`, `sql/`, `docs/` | Shareable samples, schema and migrations, and documentation |
| `docs/milestones/V1_COMPLETION.md` | Recommended location for the V1 completion record |

See the [repository structure guide](docs/REPOSITORY_STRUCTURE_KO.md) and [project progress notes](docs/PROJECT_PROGRESS_KO.md) for additional implementation detail. The milestone link assumes the accompanying `V1_COMPLETION.md` is placed at the recommended path.

## ▶️ Reproduce a verified step

For local Online ingestion, start the project services with Docker Compose, apply the PostgreSQL schema and migrations, and make the five source CSVs available. Configure database credentials through local environment variables or an untracked `.env` file.

```bash
python -m pip install -r requirements.txt
python -m src.pipelines.ingestion.online.load_tables_to_postgres --tables products
```

This command replaces the current rows in the selected PostgreSQL target. The loader reads all five CSV inputs even when only products are selected. Use a development database.

To reproduce the first documented dbt model, use a Python environment with the BigQuery adapter installed, Google Cloud application default credentials, and the local dbt profile for the BigQuery project. The documented development target is `dbt_dev` in `us-east1`. Use the repository's compatible dependency versions if pinned.

```bash
python -m pip install dbt-bigquery
gcloud auth application-default login
cd chocolate_dbt
dbt debug
dbt run --select stg_online_orders
```

These are previously documented reproduction steps; they were not rerun for this README update. Keep the Square Sandbox token, database password, and Google Cloud credentials in local configuration. Shareable synthetic samples belong in `data/sample/`.

## 🚧 V1 limitations and follow-up

- V1 uses synthetic data, sandbox APIs, and a portfolio-scale dataset; no production SLA or live customer data is implied.
- Payments, promotions, refund-adjusted revenue, cost and profit modeling are outside the delivered V1 analytical scope.
- Reconcile the 400 completed source POS purchases with the 339 completed Square orders, and resolve the Online versus unified dashboard count discrepancy.
- Investigate the reported missing `CCF-WEB-000016` in PostgreSQL, North American phone-number validation, and mapping loss when CSV exports are overwritten.
- Expand full-suite dbt testing, rerun/recovery checks, and BI date/filter validation before making stronger reliability claims.

## 🎯 V2 roadmap — planned

V2 will build on the V1 foundation rather than replace it. The goal is to expand the retail business domain while moving from developer-led AI-assisted development toward an agent-assisted workflow with human oversight.

| Workstream | Planned scope |
|---|---|
| Business integration | Payments, promotions and discounts, refunds, loyalty points, and automated order completion |
| Data engineering | Stronger source-to-target reconciliation, persistent mappings, source validation, rerun/recovery checks, and operational monitoring |
| Advanced analytics | Extend and validate customer identity, RFM, cohorts, customer lifetime value (CLV), payment and promotion analysis, and AI-assisted BI |
| AI engineering | Claude-led assistance, GitHub MCP, evaluation of supported API/MCP integrations, agent-assisted testing, debugging, documentation, and maintenance |

V2 capabilities are planned, not implemented. AI agents will operate with scoped permissions, human approval for sensitive changes, and explicit verification before completion. V2 will track active days, working hours, AI-delegated tasks, human interventions, and verification/rework outcomes against the V1 baseline. V1 has no measured total working hours or verified AI productivity savings.

---

**V1 completed on December 1, 2026.** A documented foundation for the next stage of omnichannel retail data engineering and AI-assisted development.
