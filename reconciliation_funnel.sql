-- ==============================================================================
-- Title: Multi-Channel Affiliate Performance & Funnel Reconciliation Report
-- Author: Vikash Sharma
-- Description: Aggregates and aligns marketing funnel metrics (Submits, 
--              Approvals, and Fundings) across distinct partner channels 
--              on a monthly activity basis to eliminate data duplication.
-- ==============================================================================

WITH submits AS (
    SELECT 
        DATE_TRUNC('month', l."submit_date")::DATE AS month_date, 
        -- Partner A
        COUNT(CASE WHEN l.parent_affiliate_name = 'Partner A' THEN l."submit_date" END) AS partner_a_submits,
        -- Partner B
        COUNT(CASE WHEN l.parent_affiliate_name = 'Partner B' THEN l."submit_date" END) AS partner_b_submits,
        -- Partner C
        COUNT(CASE WHEN l.parent_affiliate_name = 'Partner C' THEN l."submit_date" END) AS partner_c_submits,
        -- Partner D
        COUNT(CASE WHEN l.parent_affiliate_name = 'Partner D' THEN l."submit_date" END) AS partner_d_submits,
        -- Partner E
        COUNT(CASE WHEN l.parent_affiliate_name = 'Partner E' THEN l."submit_date" END) AS partner_e_submits,
        -- Partner F
        COUNT(CASE WHEN l.parent_affiliate_name = 'Partner F' THEN l."submit_date" END) AS partner_f_submits
    FROM marketing_dw.fact_leads l
    WHERE l.partner_type = 'Affiliate (CPC)' 
      AND l.customer_segment = 'New'
      AND l."submit_date" >= '2025-09-01'
    GROUP BY 1
),

dedupe_detail AS (
    SELECT 
        DATE_TRUNC('month', app."first_approved_date")::DATE AS month_date,
        
        -- Partner A
        COUNT(CASE WHEN fl.parent_affiliate_name = 'Partner A' THEN app."first_approved_date" END) AS partner_a_approved_cases,
        ROUND(SUM(CASE WHEN fl.parent_affiliate_name = 'Partner A' THEN app."first_approved_amount" END), 2) AS partner_a_approved_amount,
        
        -- Partner B
        COUNT(CASE WHEN fl.parent_affiliate_name = 'Partner B' THEN app."first_approved_date" END) AS partner_b_approved_cases,
        ROUND(SUM(CASE WHEN fl.parent_affiliate_name = 'Partner B' THEN app."first_approved_amount" END), 2) AS partner_b_approved_amount,
        
        -- Partner C
        COUNT(CASE WHEN fl.parent_affiliate_name = 'Partner C' THEN app."first_approved_date" END) AS partner_c_approved_cases,
        ROUND(SUM(CASE WHEN fl.parent_affiliate_name = 'Partner C' THEN app."first_approved_amount" END), 2) AS partner_c_approved_amount,
        
        -- Partner D
        COUNT(CASE WHEN fl.parent_affiliate_name = 'Partner D' THEN app."first_approved_date" END) AS partner_d_approved_cases,
        ROUND(SUM(CASE WHEN fl.parent_affiliate_name = 'Partner D' THEN app."first_approved_amount" END), 2) AS partner_d_approved_amount,
        
        -- Partner E
        COUNT(CASE WHEN fl.parent_affiliate_name = 'Partner E' THEN app."first_approved_date" END) AS partner_e_approved_cases,
        ROUND(SUM(CASE WHEN fl.parent_affiliate_name = 'Partner E' THEN app."first_approved_amount" END), 2) AS partner_e_approved_amount,
        
        -- Partner F
        COUNT(CASE WHEN fl.parent_affiliate_name = 'Partner F' THEN app."first_approved_date" END) AS partner_f_approved_cases,
        ROUND(SUM(CASE WHEN fl.parent_affiliate_name = 'Partner F' THEN app."first_approved_amount" END), 2) AS partner_f_approved_amount

    FROM marketing_dw.fact_approvals_deduped app
    INNER JOIN marketing_dw.fact_leads fl ON fl.application_id = app.app_id
    WHERE fl.partner_type = 'Affiliate (CPC)'
      AND fl.customer_segment = 'New' 
      AND app."first_approved_date" >= '2025-09-01'
    GROUP BY 1 
),

funded AS (
    SELECT 
        DATE_TRUNC('month', f.funded_date)::DATE AS month_date, 
        
        -- Partner A
        COUNT(CASE WHEN h.parent_affiliate_name = 'Partner A' THEN f.funded_amount END) AS partner_a_funded_count,
        CAST(SUM(CASE WHEN h.parent_affiliate_name = 'Partner A' THEN f.funded_amount ELSE 0 END) AS NUMERIC(18, 2)) AS partner_a_funded,
        
        -- Partner B
        COUNT(CASE WHEN h.parent_affiliate_name = 'Partner B' THEN f.funded_amount END) AS partner_b_funded_count,
        CAST(SUM(CASE WHEN h.parent_affiliate_name = 'Partner B' THEN f.funded_amount ELSE 0 END) AS NUMERIC(18, 2)) AS partner_b_funded,
        
        -- Partner C
        COUNT(CASE WHEN h.parent_affiliate_name = 'Partner C' THEN f.funded_amount END) AS partner_c_funded_count,
        CAST(SUM(CASE WHEN h.parent_affiliate_name = 'Partner C' THEN f.funded_amount ELSE 0 END) AS NUMERIC(18, 2)) AS partner_c_funded,
        
        -- Partner D
        COUNT(CASE WHEN h.parent_affiliate_name = 'Partner D' THEN f.funded_amount END) AS partner_d_funded_count,
        CAST(SUM(CASE WHEN h.parent_affiliate_name = 'Partner D' THEN f.funded_amount ELSE 0 END) AS NUMERIC(18, 2)) AS partner_d_funded,
        
        -- Partner E
        COUNT(CASE WHEN h.parent_affiliate_name = 'Partner E' THEN f.funded_amount END) AS partner_e_funded_count,
        CAST(SUM(CASE WHEN h.parent_affiliate_name = 'Partner E' THEN f.funded_amount ELSE 0 END) AS NUMERIC(18, 2)) AS partner_e_funded,
        
        -- Partner F
        COUNT(CASE WHEN h.parent_affiliate_name = 'Partner F' THEN f.funded_amount END) AS partner_f_funded_count,
        CAST(SUM(CASE WHEN h.parent_affiliate_name = 'Partner F' THEN f.funded_amount ELSE 0 END) AS NUMERIC(18, 2)) AS partner_f_funded

    FROM marketing_dw.fact_funded f
    INNER JOIN marketing_dw.dim_channel_hierarchy h ON h.application_id = f.app_id
    INNER JOIN marketing_dw.dim_customer_segments c ON c.customer_id = f.app_id
    WHERE h.channel_partner_type = 'Affiliate (CPC)'
      AND f.funded_date >= CAST('2025-09-01' AS DATE)
      AND c.customer_segment = 'New'
      AND f.is_resale IS NULL
    GROUP BY 1
),

partner_reconciliation AS (
    SELECT 
        DATE_TRUNC('month', p.submitted_date)::DATE AS month_date,
        
        -- Partner B
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner b' THEN p.total_submit_count ELSE 0 END) AS partner_b_recon_submits,
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner b' THEN p.hvs_premium_count_y ELSE 0 END) AS partner_b_hvs_y,
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner b' THEN p.hvs_premium_count_n ELSE 0 END) AS partner_b_hvs_n,

        -- Partner A
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner a' THEN p.total_submit_count ELSE 0 END) AS partner_a_recon_submits,
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner a' THEN p.hvs_premium_count_y ELSE 0 END) AS partner_a_hvs_y,
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner a' THEN p.hvs_premium_count_n ELSE 0 END) AS partner_a_hvs_n,

        -- Partner E
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner e' THEN p.total_submit_count ELSE 0 END) AS partner_e_recon_submits,
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner e' THEN p.hvs_premium_count_y ELSE 0 END) AS partner_e_hvs_y,
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner e' THEN p.hvs_premium_count_n ELSE 0 END) AS partner_e_hvs_n,

        -- Partner D
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner d' THEN p.total_submit_count ELSE 0 END) AS partner_d_recon_submits,
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner d' THEN p.hvs_premium_count_y ELSE 0 END) AS partner_d_hvs_y,
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner d' THEN p.hvs_premium_count_n ELSE 0 END) AS partner_d_hvs_n,

        -- Partner C
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner c' THEN p.total_submit_count ELSE 0 END) AS partner_c_recon_submits,
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner c' THEN p.hvs_premium_count_y ELSE 0 END) AS partner_c_hvs_y,
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner c' THEN p.hvs_premium_count_n ELSE 0 END) AS partner_c_hvs_n,

        -- Partner F
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner f' THEN p.total_submit_count ELSE 0 END) AS partner_f_recon_submits,
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner f' THEN p.hvs_premium_count_y ELSE 0 END) AS partner_f_hvs_y,
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner f' THEN p.hvs_premium_count_n ELSE 0 END) AS partner_f_hvs_n

    FROM (
        SELECT 
            p.submitted_date,
            p.register_date,
            TRIM(p.source_name) AS source_name,
            COUNT(p.submitted_date) AS total_submit_count,
            SUM(CASE WHEN LOWER(p.annual_revenue_200k_flag) = 'y' THEN 1 ELSE 0 END) AS hvs_premium_count_y,
            SUM(CASE WHEN LOWER(p.annual_revenue_200k_flag) = 'n' THEN 1 ELSE 0 END) AS hvs_premium_count_n
        FROM marketing_dw.vw_partner_performance_reconciliation p
        WHERE LOWER(TRIM(p.source_name)) IN (
            'partner a',
            'partner e',
            'partner b',
            'partner d',
            'partner c',
            'partner f'
          ) 
          AND CAST(p.register_date AS DATE) >= DATEADD('month', -3, DATE_TRUNC('month', CAST(p.submitted_date AS DATE)))
          AND CAST(p.register_date AS DATE) < DATEADD('month', 1, DATE_TRUNC('month', CAST(p.submitted_date AS DATE)))
        GROUP BY p.submitted_date, p.register_date, TRIM(p.source_name)
    ) p
    GROUP BY 1
),

approvals_reconciliation AS (
    SELECT 
        DATE_TRUNC('month', p.first_approved_date)::DATE AS month_date,
        
        -- Partner B
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner b' THEN p.total_approved_count ELSE 0 END) AS partner_b_recon_approved_cases,
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner b' THEN p.approved_amount ELSE 0 END) AS partner_b_recon_approved_amount,

        -- Partner A
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner a' THEN p.total_approved_count ELSE 0 END) AS partner_a_recon_approved_cases,
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner a' THEN p.approved_amount ELSE 0 END) AS partner_a_recon_approved_amount,

        -- Partner E
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner e' THEN p.total_approved_count ELSE 0 END) AS partner_e_recon_approved_cases,
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner e' THEN p.approved_amount ELSE 0 END) AS partner_e_recon_approved_amount,

        -- Partner D
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner d' THEN p.total_approved_count ELSE 0 END) AS partner_d_recon_approved_cases,
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner d' THEN p.approved_amount ELSE 0 END) AS partner_d_recon_approved_amount,

        -- Partner C
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner c' THEN p.total_approved_count ELSE 0 END) AS partner_c_recon_approved_cases,
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner c' THEN p.approved_amount ELSE 0 END) AS partner_c_recon_approved_amount,

        -- Partner F
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner f' THEN p.total_approved_count ELSE 0 END) AS partner_f_recon_approved_cases,
        SUM(CASE WHEN LOWER(TRIM(p.source_name)) = 'partner f' THEN p.approved_amount ELSE 0 END) AS partner_f_recon_approved_amount

    FROM (
        SELECT 
            p.first_approved_date,
            p.register_date,
            TRIM(p.source_name) AS source_name,
            COUNT(*) AS total_approved_count,
            SUM(p.first_approved_amount) AS approved_amount
        FROM marketing_dw.vw_partner_performance_reconciliation p
        WHERE LOWER(TRIM(p.source_name)) IN (
            'partner a',
            'partner e',
            'partner b',
            'partner d',
            'partner c',
            'partner f'
          ) 
          AND CAST(p.register_date AS DATE) >= DATEADD('month', -3, DATE_TRUNC('month', CAST(p.first_approved_date AS DATE)))
          AND CAST(p.register_date AS DATE) < DATEADD('month', 1, DATE_TRUNC('month', CAST(p.first_approved_date AS DATE)))
        GROUP BY p.first_approved_date, p.register_date, TRIM(p.source_name)
    ) p
    GROUP BY 1
)

SELECT 
    TO_CHAR(s.month_date, 'MM-YYYY') AS month_year,
    
    -- 1. Partner B Columns
    pr.partner_b_recon_submits,
    pr.partner_b_hvs_y,
    pr.partner_b_hvs_n,
    ar.partner_b_recon_approved_cases,
    ar.partner_b_recon_approved_amount,
    s.partner_b_submits,
    dd.partner_b_approved_cases,
    dd.partner_b_approved_amount,
    f.partner_b_funded_count,
    f.partner_b_funded,
    
    -- 2. Partner A Columns
    pr.partner_a_recon_submits,
    pr.partner_a_hvs_y,
    pr.partner_a_hvs_n,
    ar.partner_a_recon_approved_cases,
    ar.partner_a_recon_approved_amount,
    s.partner_a_submits,
    dd.partner_a_approved_cases,
    dd.partner_a_approved_amount,
    f.partner_a_funded_count,
    f.partner_a_funded,
    
    -- 3. Partner E Columns
    pr.partner_e_recon_submits,
    pr.partner_e_hvs_y,
    pr.partner_e_hvs_n,
    ar.partner_e_recon_approved_cases,
    ar.partner_e_recon_approved_amount,
    s.partner_e_submits,
    dd.partner_e_approved_cases,
    dd.partner_e_approved_amount,
    f.partner_e_funded_count,
    f.partner_e_funded,
    
    -- 4. Partner D Columns
    pr.partner_d_recon_submits,
    pr.partner_d_hvs_y,
    pr.partner_d_hvs_n,
    ar.partner_d_recon_approved_cases,
    ar.partner_d_recon_approved_amount,
    s.partner_d_submits,
    dd.partner_d_approved_cases,
    dd.partner_d_approved_amount,
    f.partner_d_funded_count,
    f.partner_d_funded,
    
    -- 5. Partner C Columns
    pr.partner_c_recon_submits,
    pr.partner_c_hvs_y,
    pr.partner_c_hvs_n,
    ar.partner_c_recon_approved_cases,
    ar.partner_c_recon_approved_amount,
    s.partner_c_submits,
    dd.partner_c_approved_cases,
    dd.partner_c_approved_amount,
    f.partner_c_funded_count,
    f.partner_c_funded,
    
    -- 6. Partner F Columns
    pr.partner_f_recon_submits, 
    pr.partner_f_hvs_y,
    pr.partner_f_hvs_n,
    ar.partner_f_recon_approved_cases,
    ar.partner_f_recon_approved_amount,
    s.partner_f_submits,
    dd.partner_f_approved_cases,
    dd.partner_f_approved_amount,
    f.partner_f_funded_count,
    f.partner_f_funded

FROM submits s
LEFT JOIN dedupe_detail dd ON dd.month_date = s.month_date
LEFT JOIN funded f ON f.month_date = s.month_date
LEFT JOIN partner_reconciliation pr ON pr.month_date = s.month_date
LEFT JOIN approvals_reconciliation ar ON ar.month_date = s.month_date
ORDER BY s.month_date DESC;
