<div align="center">

# 🍫 Charlie’s Chocolate Factory

### From chocolate orders to data — and now, AI-ready commerce!

An independent retail & e-commerce data engineering portfolio by Mandy Shin.

🟢 **V1 complete · Dec 1, 2026** &nbsp;|&nbsp; 🌱 **V2 in planning**

[🛍️ Online Shop](https://chocoflavor.dev/) · [🧾 POS Demo](https://chocoflavor.dev/pos) · [📊 Dashboard](https://datastudio.google.com/u/0/reporting/21ef132e-65f7-4ea7-a45a-7dfe39c5d727/page/p_9a4uc9pt9d) · [🌐 Portfolio](https://chocolate-commerce-v0-1-en.vercel.app/) · [🎞️ Presentation](https://docs.google.com/presentation/d/10MhdGfXEm0RGOn59qJTu5c5enGqzYqhf/edit)

</div>

## 🍬 A little story behind this project

I used to work on e-commerce backend systems, where I helped build the journey **up to the order**. This time, I wanted to explore what happens **after the order** — all the way to a dashboard.

So I built a fictional Canadian chocolate shop with an online store and three simulated retail locations. It became my little playground for learning data engineering, one chocolate order at a time. 🍫

Now I’m exploring what happens when the next shopper is an AI agent.

## 🎉 V1 — From Chocolate to Data

**September 9 – December 1, 2026** · 84 calendar days · ~51 active days (estimated)

| 🛒 Sales channels | 📦 Raw warehouse tables | 📊 BI report pages |
| :---: | :---: | :---: |
| **2** | **9** | **7** |

I built an end-to-end pipeline for online and in-store orders, with three simulated retail locations: Vancouver, Burnaby and Richmond.

### 🏗️ Follow a chocolate order

```mermaid
flowchart TD
    A["🛍️ Online shop<br/>CSV exports"] --> C["🐍 Python ingestion"]
    P["🏪 POS simulator"] --> M["CSV / Python mapping"] --> S["Square Sandbox APIs"] --> C
    C --> D["🐘 PostgreSQL<br/>Separate raw schemas"] --> E["☁️ GCS snapshots"] --> F["BigQuery<br/>raw_online & raw_square"]
    F --> G["🧱 dbt staging · facts · marts"] --> H["📊 Looker Studio"]
    K["⚙️ Kestra"] -.-> C
    K -.-> E
    K -.-> F
    classDef cocoa fill:#76513E,stroke:#54392B,color:#FFFFFF;
    classDef caramel fill:#F5D7AE,stroke:#B88758,color:#422C20;
    classDef cream fill:#FFF4E4,stroke:#C7A37E,color:#422C20;
    class A,P,S cocoa;
    class M,C,D,E,F caramel;
    class G,H,K cream;
```

Online data comes from CSV exports, while retail data comes from Square Sandbox. I use one analytical source per channel to avoid counting the same retail order twice.

### 📊 A little taste of the results

| Channel | Completed orders | Product revenue (CAD) |
| :--- | ---: | ---: |
| 🛍️ Online | 580 | $43,593.98 |
| 🏪 Retail POS | 339 | $12,947.68 |
| 🍫 **Total** | **919** | **$56,541.66** |

*Historical V1 Executive Overview, Jan 1, 2025–Oct 31, 2026 (Vancouver business dates). Synthetic data; product revenue excludes tax and shipping and is not profit. Reconciliation gaps remain open.*

**A few wins I’m proud of:**
- ✅ Built two ingestion paths and loaded nine raw tables into BigQuery.
- ✅ Connected Kestra workflows, run metadata and source-to-target checks.
- ✅ Built dbt staging, unified facts and marts, and a seven-page BI report.
- ✅ Documented the project in an 89-slide presentation, with code and dated test results.

[📊 Explore the dashboard](https://datastudio.google.com/u/0/reporting/21ef132e-65f7-4ea7-a45a-7dfe39c5d727/page/p_9a4uc9pt9d) · [📖 V1 completion record](docs/milestones/V1_COMPLETION.md)

## 🌱 V2 — AI-Ready Omnichannel Commerce & Data Platform

*Direction agreed · Detailed design and implementation pending*

> What changes when my next customer is shopping with an AI agent?

Instead of building another AI shopping assistant, I want to make my existing chocolate shop ready for the ones already out there — and rethink the way the shop operates, not just add an AI checkout.

The starting assumption is simple: **an external shopping agent (like Dot) has already chosen Chocolate.** I’ll start with a simulated, authorized request and follow the order all the way to a verified report. Brand comparison and selection stay outside this project.

```mermaid
flowchart TD
    A["🤖 External shopping AI<br/>Chocolate already selected"] -. simulated request .-> C
    B["🛍️ Human online shopper"] --> C["🍫 AI-ready commerce<br/>Products · Offers · Loyalty · Orders"]
    P["🏪 Retail POS"] --> C
    C --> D["💳 Authorized order & sandbox payment"]
    D --> E["📦 Data platform<br/>Python · PostgreSQL · Kestra<br/>GCS · BigQuery"]
    E --> F["🧱 dbt models & quality checks"] --> G["📊 Verified BI report"]
    J["✨ AI-assisted workflow<br/>Jira & human review"] -.-> E
    J -.-> F
    G --> R["🔗 Report + run ID + validation evidence"]
    classDef cocoa fill:#76513E,stroke:#54392B,color:#FFFFFF;
    classDef caramel fill:#F5D7AE,stroke:#B88758,color:#422C20;
    classDef cream fill:#FFF4E4,stroke:#C7A37E,color:#422C20;
    classDef berry fill:#F3DCE6,stroke:#AC6A88,color:#542C40;
    class A,J berry;
    class C,D cocoa;
    class E,F caramel;
    class B,P,G,R cream;
```

*This is the planned V2 design, not a live integration. Brand selection happens outside this project.*

### 🍪 Three things I want to build

| | What I'm exploring |
| :--- | :--- |
| 🛍️ **AI-ready commerce** | Clear product data, channel-specific offers and authorized orders. Keep purchase-based points and make balances and benefits accessible to authorized agents. Protect trust by avoiding automatic rewards for low-value reviews. |
| 🧱 **Data engineering** | Extend existing pipelines and dbt models for orders, discounts, payments, refunds and loyalty. Track purchase actor separately from sales channel, and reconcile the numbers. |
| ✨ **AI-assisted analytics** | Turn a Jira request into a verified report, with links to the approved dbt model, Kestra run and validation evidence. |

My approach: **Learn → compare with V1 → choose what matters → build → test.** I’ll study real industry examples and official specifications module by module: product, offers, membership, loyalty, order, payment, POS and trust. Then I’ll choose only the changes worth building. Ideas for being selected by AI are hypotheses, not measured improvements.

### 🧪 My first end-to-end goal

- [ ] Review and approve the necessary commerce policies and security changes.
- [ ] Process one simulated AI order with eligible offers, points and an authorized sandbox payment.
- [ ] Retry the request without creating a duplicate order or reward; test rejected approvals and failed payments.
- [ ] Reconcile the transaction from source to warehouse and validate the dbt results.
- [ ] Produce a V1-style BI report with AI assistance; link the Jira issue, approved model, Kestra run and validation evidence.
- [ ] Record actual AI contributions, measured vs. estimated time, and errors found and corrected.

*Pricing, payment, points and metric calculations stay rule-based. AI supports the work; human approval and evidence still matter.*

## 🌿 One repository, two milestones

I’m keeping V2 in this repository so the project grows from its V1 foundation rather than starting over.

| Git reference | Purpose |
| :--- | :--- |
| `main` | Stable, reviewed code and the project’s front-page README |
| `v1.0.0` | Preserve the V1 completion baseline |
| `develop/v2` | V2 integration and testing |
| `feature/*` | Small, reviewable changes for each module |
| `v2.0.0` | Final release after V2 acceptance |

*The V1 baseline is preserved at [v1.0.0](https://github.com/smmhk/chocolate-commerce-data-platform/tree/v1.0.0). The existing V2 report pilot is separate from the integrated implementation. The V2 release remains planned.*

## 🧰 What's in my toolbox?

| | Tools |
| :--- | :--- |
| 🛍️ Source systems | Lovable / Supabase · Square Sandbox |
| 🐍 Ingestion | Python · Pandas · SQLAlchemy · PostgreSQL · Docker |
| ☁️ Orchestration & cloud | Kestra · Google Cloud Storage · BigQuery |
| 🧱 Modeling & BI | dbt · Looker Studio |
| ✨ Collaboration | Git · GitHub · Jira · AI tools |

## 📚 Want to dive a little deeper?

[📖 V1 milestone](docs/milestones/V1_COMPLETION.md) · [📁 Repository structure (KO)](docs/REPOSITORY_STRUCTURE_KO.md) · [⚙️ Kestra notes](docs/phase-3-kestra-orchestration-ko.md) · [☁️ Cloud & validation](docs/phase-4-gcs-bigquery-dbt-ko.md) · [🧱 dbt worklog](docs/dbt_worklogs/2026-11-17_online_intermediate_marts_analysis_learning_notes.md) · [🎞️ Presentation board](https://purdys-presentation-board.packedoasis9.chatgpt.site/)

<details>
<summary>🧪 V1 validation evidence and warehouse snapshots</summary>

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

</details>

<details>
<summary>📈 V1 reporting, dbt lineage and metric definitions</summary>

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
    classDef cocoa fill:#76513E,stroke:#54392B,color:#FFFFFF;
    classDef caramel fill:#F5D7AE,stroke:#B88758,color:#422C20;
    classDef cream fill:#FFF4E4,stroke:#C7A37E,color:#422C20;
    class A,B cocoa;
    class C,D,F caramel;
    class E,G cream;
```

This is a simplified analytical lineage from the documented V1 presentation, not an exhaustive dbt DAG. `mart_daily_sales` aggregates completed orders and `product_revenue` by `business_order_date` and `channel`. Order counts belong at order grain; units and product-level revenue belong at item grain. Both unified facts use the documented completed-order cohort.

The original Online sales overview uses `mart_online_daily_sales`; the product view uses `mart_online_product_sales`. The [Online product mart SQL](chocolate_dbt/models/marts/mart_online_product_sales.sql) groups by `order_date` and `product_id`. The November 17 historical analysis used one row per product; date-control and chart aggregation behavior should be checked against the deployed model.

A historical walkthrough example uses storefront order `CCF-WEB-000014`, recorded as `COMPLETED` with an order total of CAD 80.72. A separate dbt query illustrates product quantities for September 8, 2026. Order totals and product quantities are different-grain measures.

</details>

<details>
<summary>🔧 Reproduce a documented V1 step</summary>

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

</details>

<details>
<summary>🔍 Open items and known limitations</summary>

- V1 uses synthetic data, sandbox APIs, and a portfolio-scale dataset; no production SLA or live customer data is implied.
- Payments, promotions, refund-adjusted revenue, cost and profit modeling are outside the delivered V1 analytical scope.
- Reconcile the 400 completed source POS purchases with the 339 completed Square orders, and resolve the Online versus unified dashboard count discrepancy.
- Investigate the reported missing `CCF-WEB-000016` in PostgreSQL, North American phone-number validation, and mapping loss when CSV exports are overwritten.
- Expand full-suite dbt testing, rerun/recovery checks, and BI date/filter validation before making stronger reliability claims.
- V2's detailed business rules and security changes still require approval. Actual Dot integration is unverified.

</details>

---

<div align="center">

🍫 **One chocolate order at a time.**

*Inspired by omnichannel chocolate retail, including Purdys Chocolatier. This is an independent portfolio project using synthetic data and sandbox services, with no affiliation. AI assists my learning, development and analysis; I define the requirements, review the results and own the decisions. V1 working hours and AI time savings were not measured. V2 is a plan, not a claim of live agent integration or production readiness.*

</div>
