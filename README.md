# Credit Risk Portfolio Segmentation & Recovery Framework (PostgreSQL)

## 📌 Overview
A multi-dimensional PostgreSQL segmentation model categorizing a consumer and commercial loan book across **Product Type**, **Ticket Size** (`< ₦100k`, `₦100k–₦500k`, `≥ ₦500k`), and **Delinquency Stage** (`0 DPD` through `181+ DPD`) to evaluate recovery efficiency, litigation exposure, and write-off concentration.

## 🛠️ How the SQL Pipeline Works (`segmentation_framework.sql`)

- **1. `framework_calculations`:** Joins `credit.loans` with `reference.products` to classify loans into 3 ticket-size tiers and dynamically compute `days_past_due` from `maturity_date`.
- **2. `segmented_portfolio`:** Maps each loan into 5 operational collections stages—from `0. Performing Portfolio` to `Stage 4: Legal & Write-off (181+ DPD)`.
- **3. Final Aggregation & Recovery Economics:** Left-joins `recovery.recoveries`, `recovery.legal_cases`, and `recovery.write_offs` using `COALESCE(..., 0)` and custom `CASE WHEN` product ordering to measure exposure alongside actual cash recovered, operational recovery costs, litigation volume, and write-offs.

## 📊 Key Portfolio Insights & Action Items

- **High-Ticket Concentration in Stage 4:** Within `DIGITAL_PERSONAL`, **High Ticket (`≥ ₦500k`) Stage 4 (181+ DPD)** accounts for **₦13.40B** in portfolio exposure across **2,588 loans**, generating **₦202.71M** in recoveries against **₦4.22M** in operational recovery costs and **₦127.59M** in active litigation.
- **Commercial Exposure:** `SALARY_LOAN` High Ticket Stage 4 represents **₦7.72B** (1,477 loans), while `MERCHANT_FINANCE` High Ticket Stage 4 holds **₦5.76B** (1,094 loans).
- **Recommended Action:** Prioritize dedicated legal and field-recovery workflows on High Ticket (`≥ ₦500k`) Stage 2–3 accounts before they roll into Stage 4 write-offs, while automating low-cost digital reminders for Low Ticket (`< ₦100k`) accounts where manual recovery costs erode net yield.

