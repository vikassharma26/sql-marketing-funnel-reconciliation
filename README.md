# Multi-Channel Marketing Funnel & Partner Reconciliation Pipeline (SQL)

## 📌 Project Overview
In many data-driven organizations, affiliate and cost-per-click (CPC) marketing metrics are fragmented across multiple transactional tables (leads, application details, approvals, and financial funding tables). Directly querying these relationships without handling distinct stage event-dates leads to severe data duplication and incorrect conversion tracking.

This project delivers a **production-ready SQL script** that extracts, cleans, and structures an **Activity Funnel Report** at the monthly level. It matches internal business events (submits, approvals, and actual fundings) with external partner-reported reconciliation metrics side-by-side, without duplicating metrics.

---

## 🛠️ Key Technical Challenges Solved

### 1. Granularity Alignment & Deduplication
Instead of executing standard transactional joins that lead to fan-out issues, this model uses structured **Common Table Expressions (CTEs)** to aggregate each distinct event (lead submissions, duduplicated approval processes, and final fundings) by its own event date before executing the joining phase.

### 2. Conversions & Row-to-Column Pivoting
By using conditional aggregations (`COUNT(CASE WHEN...)` and `SUM(CASE WHEN...)`), the query dynamically pivots transactional records into clean, partner-specific metrics columns for reporting.

### 3. Native Date Join Optimization
To ensure maximum query optimizer speed in the data warehouse, the pipeline aggregates and joins on native data types (`DATE_TRUNC('month', date)::DATE`) rather than converting them to strings beforehand. String formatting (`TO_CHAR`) is strictly reserved for the final output layer to maximize query execution performance.

### 4. Data Safety & Standardization
Defensive design patterns like `LOWER(TRIM(source_name))` are actively implemented across CTEs to eliminate mismatch issues stemming from inconsistent source name data logging across multiple channels.

---

## 📂 Database Schema Mapping (Anonymized)
* **`marketing_dw.fact_leads`**: Main transactional table for inbound leads and submits.
* **`marketing_dw.fact_approvals_deduped`**: Structured table monitoring customer approvals without case duplication.
* **`marketing_dw.fact_funded`**: Log of successful transactional disbursements.
* **`marketing_dw.vw_partner_performance_reconciliation`**: View aggregating external partner-reported events.

---

## 🚀 Query Structure (Modular Breakdown)
1. **`submits`**: Aggregates customer lead submissions by month.
2. **`dedupe_detail`**: Filters and counts deduplicated approved cases and approval volumes.
3. **`funded`**: Isolates final paid-out funded volumes and counts.
4. **`partner_reconciliation`**: Groups partner reported submission counts and High-Value Segment (HVS) tracking.
5. **`approvals_reconciliation`**: Tracks partner-side verification of approved counts.
6. **`Final Select`**: Aggregates all pipelines with clean `LEFT JOIN` operations using a native date timeline spine.

---

## 📈 Impact
This analytical dataset allows marketing coordinators and finance teams to identify disparities between internal records and partner invoices instantly, helping to recover over-billed expenditures and accurately attribute CPA/CPC marketing spend.

---
*Developed as a portfolio demonstration of intermediate to advanced SQL querying capabilities (Modular CTE architecture, analytical aggregations, and performance-tuning).*
