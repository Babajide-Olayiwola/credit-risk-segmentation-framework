WITH framework_calculations AS (
         SELECT l.loan_id,
            l.principal_amount,
            l.total_contractual_amount,
            l.loan_status,
            p.product_type,
                CASE
                    WHEN l.principal_amount < 100000::numeric THEN '1. Low Ticket (< ₦100k)'::text
                    WHEN l.principal_amount >= 100000::numeric AND l.principal_amount <= 499999::numeric THEN '2. Mid Ticket (₦100k - ₦500k)'::text
                    ELSE '3. High Ticket / Commercial (≥ ₦500k)'::text
                END AS ticket_size,
                CASE
                    WHEN CURRENT_DATE <= l.maturity_date THEN 0
                    ELSE CURRENT_DATE - l.maturity_date
                END AS days_past_due
           FROM credit.loans l
             JOIN reference.products p ON l.product_id = p.product_id
        ), segmented_portfolio AS (
         SELECT fc.loan_id,
            fc.principal_amount,
            fc.total_contractual_amount,
            fc.loan_status,
            fc.product_type,
            fc.ticket_size,
            fc.days_past_due,
                CASE
                    WHEN fc.days_past_due = 0 THEN '0. Performing Portfolio'::text
                    WHEN fc.days_past_due >= 1 AND fc.days_past_due <= 30 THEN 'Stage 1: Soft Collections (1-30 DPD)'::text
                    WHEN fc.days_past_due >= 31 AND fc.days_past_due <= 90 THEN 'Stage 2: Mid-Stage Recovery (31-90 DPD)'::text
                    WHEN fc.days_past_due >= 91 AND fc.days_past_due <= 180 THEN 'Stage 3: Hardcore Recovery (91-180 DPD)'::text
                    ELSE 'Stage 4: Legal & Write-off (181+ DPD)'::text
                END AS delinquency_stage
           FROM framework_calculations fc
        )
 SELECT s.product_type,
    s.ticket_size,
    s.delinquency_stage,
    count(DISTINCT s.loan_id) AS outstanding_loan_count,
    sum(s.total_contractual_amount) AS total_portfolio_exposure,
    COALESCE(sum(rec.amount_recovered), 0::numeric) AS actual_recovered_amount,
    COALESCE(sum(rec.recovery_cost), 0::numeric) AS total_operational_expense,
    COALESCE(sum(lc.exposure_at_referral), 0::numeric) AS dynamic_litigation_volume,
    COALESCE(sum(wo.amount_written_off), 0::numeric) AS terminated_write_off_balance
   FROM segmented_portfolio s
     LEFT JOIN recovery.recoveries rec ON s.loan_id = rec.loan_id
     LEFT JOIN recovery.legal_cases lc ON s.loan_id = lc.loan_id
     LEFT JOIN recovery.write_offs wo ON s.loan_id = wo.loan_id
  GROUP BY s.product_type, s.ticket_size, s.delinquency_stage
  ORDER BY (
        CASE s.product_type
            WHEN 'DIGITAL_PERSONAL'::text THEN 1
            WHEN 'REPEAT_BORROWER'::text THEN 2
            WHEN 'SALARY_LOAN'::text THEN 3
            WHEN 'MERCHANT_FINANCE'::text THEN 4
            WHEN 'SME_WORKING_CAPITAL'::text THEN 5
            ELSE 6
        END), s.ticket_size, s.delinquency_stage;