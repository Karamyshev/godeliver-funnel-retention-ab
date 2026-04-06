# 📊 GoDeliver: User Funnel, Retention & A/B Test Analysis

> **How a food delivery app loses 8,500 potential customers between "browsing the menu" and "placing an order" — and what to do about it.**

---

## 📌 Project Overview

GoDeliver is an on-demand food delivery app operating in 3 cities (Kyiv, Warsaw, Berlin) across 6 months (Jan–Jun 2024). The product team noticed that most new users never complete their first order and wanted to understand **where**, **why**, and **for whom** the user journey breaks down.

This project is a full-cycle product analytics case study:

- **EDA & Data Cleaning** — 31 types of data quality issues identified and resolved
- **Funnel Analysis** — 7-stage conversion funnel with segment breakdowns
- **Retention & Cohort Analysis** — D1/D7/D30 retention with cohort heatmaps *(in progress)*
- **A/B Test** — statistical evaluation of a new onboarding flow *(in progress)*

---

## 🎯 Business Problem

The product team observed that **~70% of new users never complete their first order** after signing up. Before investing in new features, they need answers to three questions:

1. **Where exactly do users drop off** in the journey from download to repeat order?
2. **Which user segments** (platform, channel, age, city) convert better — and where should marketing invest?
3. **Does the new onboarding flow (variant B)** actually improve conversion, or is it just noise?

---

## 📁 Dataset Description

Synthetic dataset designed with realistic business patterns and **31 intentional data quality issues** for EDA practice.

| Table | Rows | Columns | Description |
|-------|------|---------|-------------|
| `users` | 20,160 | 11 | User profiles, signup info, A/B group assignment |
| `events` | 136,422 | 5 | User actions: download, signup, search, order, payment |
| `orders` | 14,824 | 8 | Order details: amount, status, delivery fee, promo |
| `payments` | 14,824 | 8 | Payment records: amount, method, status |
| `experiments` | 1 | 6 | A/B test metadata |

**Key dimensions:** 3 cities × 4 acquisition channels × 4 age groups × 2 platforms × 2 A/B groups

**Why synthetic data?** No public dataset covers all required dimensions (funnel events + retention + A/B groups + user segments) simultaneously. Generating data with controlled business patterns allows demonstrating the full analytics workflow, including realistic data quality challenges.

---

## 🔍 Data Quality & Cleaning

Raw data contained **31 types of data quality issues** across all 4 tables — duplicates, NULL values, inconsistent formats, orphan foreign keys, temporal violations, and structural problems.

### Issues Found

| Category | Examples | Count |
|----------|----------|-------|
| **Duplicates** | Full duplicate rows, partial duplicates (same user_id, different data) | ~460 rows |
| **Missing values** | NULL in acquisition_channel (3%), age_group (2%), city (1%), event_ts (2%) | ~3,700 cells |
| **Inconsistent format** | Mixed case (`ios`/`iOS`/`IOS`), whitespace in city names, typos in channels | ~1,200 rows |
| **Invalid values** | Negative order amounts, future dates (2025), age_group = `0-17` | ~100 rows |
| **Referential integrity** | Orphan user_ids in events (50), orphan order_ids in payments (20) | ~70 rows |
| **Structural** | Extra garbage column `test_col`, mixed date formats (YYYY-MM-DD vs DD/MM/YYYY) | ~170 rows |

### Cleaning Decisions

Each issue required a deliberate decision, not just mechanical removal:

| Decision | Reasoning |
|----------|-----------|
| `abs()` for negative amounts (not delete) | Likely a sign-flip bug in ETL, the magnitude is valid |
| Typos → mapping dict (not regex) | Finite set of known typos, mapping is explicit and auditable |
| NULL channel → `'unknown'` (not drop row) | 3% is too many to lose; they can form their own segment |
| City NULL → infer from country | One-to-one mapping (UA→Kyiv, PL→Warsaw, DE→Berlin) |
| Future dates → delete | Cannot be fixed — no way to know the real date |
| `delivery_fee` string → extract number | Parse `'3.99 USD'` → `3.99`, keep the data |

### Cleaning Result

| Table | Before | After | Removed | % |
|-------|--------|-------|---------|---|
| users | 20,160 | 19,985 | 175 | 0.9% |
| events | 136,422 | 135,801 | 621 | 0.5% |
| orders | 14,824 | 14,729 | 95 | 0.6% |
| payments | 14,824 | 14,719 | 105 | 0.7% |

**All 13 post-cleaning validation checks passed ✅** (unique PKs, valid FKs, correct value ranges, no orphan records).

---

## 📉 Funnel Analysis

### Funnel Stages

```
Download → Sign Up → First Search → First Order → Order Delivered → Payment → Repeat Order
```

### Overall Funnel

| Stage | Users | Step CR | Cumulative CR | Drop-off |
|-------|-------|---------|---------------|----------|
| Download | 19,983 | — | 100% | — |
| Sign Up | 19,798 | 99.1% | 99.1% | 0.9% |
| First Search | 15,067 | 76.1% | 75.4% | 23.9% |
| **First Order** | **6,504** | **43.2%** | **32.5%** | **56.8%** |
| Order Delivered | 5,986 | 92.0% | 30.0% | 8.0% |
| Payment Success | 5,792 | 96.8% | 29.0% | 3.2% |
| Repeat Order | 1,904 | 32.9% | 9.5% | 67.1% |

> 🔴 **Biggest bottleneck: First Search → First Order** — 8,563 users lost (56.8% drop-off).
> Users browse the menu but don't place an order. This is the #1 area for product improvement.

**Why Search → Order, not Payment → Repeat?** Repeat Order has a higher drop-off rate (67.1%), but these are fundamentally different problems:

- **Search → Order is a broken step.** The user showed clear intent — they registered, opened the app, searched for food — but something stopped them: pricing, complex menu, long delivery time. This is fixable with UX improvements.
- **Payment → Repeat is natural behavior.** Not every first-time buyer returns — a 30-35% repeat rate is industry standard for delivery apps. This is a retention challenge, not a conversion bug.
- **The absolute impact is larger.** Search → Order loses 8,563 users vs 3,888 at Repeat. A 5pp improvement at Search → Order yields ~750 extra orders; the same 5pp at Repeat yields ~290. The business ROI of fixing Search → Order is 2.5× higher.

![Funnel Overall](images/funnel_overall.png)

![Step Conversion vs Drop-off](images/funnel_step_conversion.png)

### Funnel by Segment

**Platform:** iOS converts better at every stage (+5-6pp vs Android). Biggest gap at Order Delivered — iOS 94.6% vs Android 89.5%.

![Funnel by Platform](images/funnel_by_platform.png)

**Acquisition Channel:** Referral is the strongest channel with 38.3% full-funnel CR (download → payment), nearly 2× better than paid_meta (20.9%).

| Channel | Download → Payment CR |
|---------|----------------------|
| referral | 38.3% |
| organic | 32.6% |
| paid_google | 24.9% |
| paid_meta | 20.9% |

![Funnel by Channel](images/funnel_by_channel.png)

### Time Between Steps

| Step | Median (hours) | Insight |
|------|---------------|---------|
| Signup → Search | 6.0h | Users explore quickly after registration |
| **Search → Order** | **24.1h** | **Key window for push notification / promo** |
| Order → Delivered | 1.1h | Operations are fast and reliable |
| Delivered → Payment | 0.3h | Payment is seamless |
| Payment → Repeat | 97.2h (~4 days) | Repeat cycle takes about 4 days |

![Time Between Steps](images/funnel_time_between_steps.png)

---

## 🧪 A/B Test Setup

**Experiment:** `onboarding_v2_jan24`

| Parameter | Value |
|-----------|-------|
| Hypothesis | New 3-step onboarding with guided tour + 50% promo on first order reduces signup→first_completed drop-off |
| Control (A) | Standard onboarding — single "Welcome" screen |
| Variant (B) | New onboarding — 3-step tour + promo "-50% first order" |
| Duration | Feb 1 – Mar 31, 2024 (8 weeks) |
| Sample | 6,462 users (3,228 control / 3,234 variant) |
| Primary metric | signup → first_completed conversion rate |
| Method | Two-proportion z-test, α = 0.05 |

**Power analysis:** test is powered to detect ≥4pp uplift (power = 95.1%). Effects smaller than 3pp may not be detectable (power = 77.7% for 3pp MDE).

### Results

![Primary Metric](images/ab_primary_metric.png)

| Metric | Control (A) | Variant (B) | Uplift | p-value | Result |
|--------|------------|-------------|--------|---------|--------|
| **🎯 signup → first_completed** | **30.1%** | **35.1%** | **+5.0pp** | **<0.001** | **✅ Significant** |
| signup → first_order | 32.4% | 38.1% | +5.7pp | <0.001 | ✅ Significant |
| signup → first_search | 74.7% | 79.0% | +4.3pp | <0.001 | ✅ Significant |
| D7 Retention | 37.5% | 43.2% | +5.7pp | <0.001 | ✅ Significant |
| First Order Value | $21.23 | $21.36 | +$0.13 | 0.688 | ❌ Not significant |

**Guardrail metrics:** All stable 🟢 — D30 retention, cancellation rate, and revenue per user showed no degradation.

**Verdict: ✅ SHIP IT** — Roll out variant B to 100% of new users. The new onboarding improves the primary metric by +5pp without harming any guardrail metric.

![Retention A vs B](images/ab_retention_curves.png)

---

## 🔄 Retention & Cohort Analysis

### Overall Retention

| Period | Retention | Interpretation |
|--------|-----------|----------------|
| D1 | 55.1% | More than half return next day |
| D7 | 38.4% | Standard for delivery apps |
| D14 | 29.9% | Steady decline |
| D30 | 23.9% | ~1 in 4 users still active after a month |

![Retention Curve](images/retention_curve_overall.png)

### Cohort Heatmap

![Cohort Heatmap](images/retention_cohort_heatmap.png)

### Key Segment Differences

| Segment | D7 Retention | D30 Retention |
|---------|-------------|---------------|
| iOS | 40.0% | 24.7% |
| Android | 37.1% | 23.2% |
| Referral | 41.8% | 26.2% |
| Organic | 40.2% | 24.7% |
| Paid Meta | 35.1% | 23.1% |

**A/B test retention:** Variant B shows significantly higher D7 retention (43.2% vs 37.5%, p<0.001).

---

## 🛠 Tools Used

| Tool | Purpose |
|------|---------|
| **Python / pandas** | Data loading, cleaning, transformation, mart building |
| **matplotlib / seaborn** | All visualizations (20+ charts) |
| **scipy** | A/B test statistical testing (z-test, t-test, confidence intervals) |
| **SQL (DuckDB)** | Analytical queries, mart building (PostgreSQL-compatible syntax) |
| **Tableau** | Interactive dashboards *(planned)* |

---

## 💡 Key Insights

1. **The biggest leak is Search → Order** (56.8% drop-off, 8,563 users lost). Users see the menu but don't order. Possible causes: pricing, UX complexity, long delivery times.

2. **Operations work well** — Order Delivered (92%) and Payment (96.8%) have low drop-off. The logistics and payment infrastructure are solid.

3. **iOS outperforms Android** at every funnel stage by 5-6pp. Android-specific UX investigation is needed.

4. **Referral is the best channel** — nearly 2× the full-funnel conversion of paid_meta. Referral users are pre-qualified by their friends.

5. **Paid Meta is the weakest channel** — lowest conversion and (expected) lowest retention. Budget reallocation may be warranted.

6. **The 24-hour window** between Search and Order is the optimal time for push notifications or promo offers.

7. **Only 9.5% of users reach Repeat Order** — the app has a retention problem after the first transaction.

---

## 📋 Recommendations

### Product
1. **Optimize the Search → Order step** — run UX research on menu complexity, pricing visibility, and delivery time estimates
2. **Implement push notifications** at the 24-hour mark for users who searched but didn't order
3. **A/B test a simplified menu** with personalized recommendations on the search screen
4. **Build Android-specific onboarding** to close the iOS gap

### Marketing
5. **Invest in referral program** — it delivers 2× better conversion than paid channels
6. **Reduce paid_meta budget** — reallocate to referral incentives and organic content
7. **Launch a repeat-order promo** (e.g., "20% off your second order within 7 days")

### Analytics
8. **Implement event tracking** on micro-steps between first_search and first_order (menu views, item adds, cart abandonment)
9. **Build a predictive churn model** based on first 3 days of behavior
10. **Set up automated retention dashboard** with weekly refresh

---

## 📂 Repository Structure

```
godeliver-funnel-retention-ab/
│
├── README.md                          ← You are here
│
├── data/
│   ├── raw/                           # Raw data with quality issues
│   │   ├── users.csv                  # 20,160 rows
│   │   ├── events.csv                 # 136,422 rows
│   │   ├── orders.csv                 # 14,824 rows
│   │   ├── payments.csv               # 14,824 rows
│   │   └── experiments.csv            # A/B test metadata
│   └── processed/                     # Cleaned data & marts
│       ├── users_clean.csv
│       ├── events_clean.csv
│       ├── orders_clean.csv
│       ├── payments_clean.csv
│       ├── mart_funnel.csv
│       ├── mart_retention.csv
│       └── ab_test_results.csv
│
├── notebooks/
│   ├── 01_data_generation.py          # Synthetic data generator (31 issues)
│   ├── 02_eda_cleaning.py             # EDA + cleaning + validation
│   ├── 03_funnel_analysis.py          # Funnel analysis + segment breakdowns
│   ├── 04_retention_cohort.py         # Retention + cohort heatmaps
│   ├── 05_ab_test.py                  # A/B test + statistics
│   └── 06_sql_marts.py               # SQL analytical marts
│
├── sql/                               # Standalone SQL queries
│   ├── 01_mart_funnel.sql
│   ├── 02_funnel_by_segment.sql
│   ├── 03_mart_cohort.sql
│   ├── 04_mart_ab_test.sql
│   └── 05_window_functions.sql
│
├── reports/
│   └── executive_summary.pdf          # 2-page summary for stakeholders
│
├── images/                            # All visualizations (20+ charts)
│   ├── funnel_overall.png
│   ├── funnel_step_conversion.png
│   ├── funnel_by_platform.png
│   ├── funnel_by_channel.png
│   ├── retention_curve_overall.png
│   ├── retention_cohort_heatmap.png
│   ├── retention_weekly_heatmap.png
│   ├── ab_primary_metric.png
│   ├── ab_retention_curves.png
│   └── ...
│
└── build_executive_summary.py         # Script to regenerate the PDF
```

---

## 🚀 How to Run

```bash
# 1. Clone the repository
git clone https://github.com/Karamyshev/godeliver-funnel-retention-ab.git
cd godeliver-funnel-retention-ab

# 2. Install dependencies
pip install pandas numpy matplotlib seaborn scipy duckdb reportlab

# 3. Generate data (optional — CSVs already included)
python notebooks/01_data_generation.py

# 4. Run EDA & Cleaning
python notebooks/02_eda_cleaning.py

# 5. Run Funnel Analysis
python notebooks/03_funnel_analysis.py

# 6. Run Retention & Cohort Analysis
python notebooks/04_retention_cohort.py

# 7. Run A/B Test Analysis
python notebooks/05_ab_test.py

# 8. Run SQL Marts (requires duckdb)
python notebooks/06_sql_marts.py

# 9. Generate Executive Summary PDF (requires reportlab)
python build_executive_summary.py
```

---

## 📊 Project Status

| Component | Status |
|-----------|--------|
| Data generation (31 quality issues) | ✅ Complete |
| EDA & Data Cleaning | ✅ Complete |
| Funnel Analysis + Segments | ✅ Complete |
| Retention & Cohort Analysis | ✅ Complete |
| A/B Test Statistical Analysis | ✅ Complete |
| SQL Marts (DuckDB) | ✅ Complete |
| Tableau Dashboard | 🔄 Planned |
| Executive Summary (PDF) | ✅ Complete |

---

*Built as a portfolio project demonstrating full-cycle product analytics: from dirty data to actionable business recommendations.*
