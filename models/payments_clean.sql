{{ config(materialized='view') }}

SELECT
    id,
    -- Parse dates
    CASE 
        WHEN creation_date ~ '^\d{1,2}/\d{1,2}/\d{4}' 
        THEN TO_TIMESTAMP(creation_date, 'MM/DD/YYYY HH24:MI')
        ELSE NULL 
    END as creation_date,
    
    CASE 
        WHEN scheduled_date ~ '^\d{1,2}/\d{1,2}/\d{4}' 
        THEN TO_TIMESTAMP(scheduled_date, 'MM/DD/YYYY HH24:MI')
        ELSE NULL 
    END as scheduled_date,
    
    -- Parse amounts (remove commas and quotes, convert to numeric)
    CASE 
        WHEN payment_amount IS NOT NULL AND payment_amount != ''
        THEN CAST(REPLACE(REPLACE(payment_amount, ',', ''), '"', '') AS NUMERIC(15,2))
        ELSE 0
    END as payment_amount,
    
    CASE 
        WHEN fee_amount IS NOT NULL AND fee_amount != ''
        THEN CAST(REPLACE(REPLACE(fee_amount, ',', ''), '"', '') AS NUMERIC(15,2))
        ELSE 0
    END as fee_amount,
    
    -- String fields
    customer_name,
    account_number,
    confirmation_no,
    payment_type,
    scheduled_by,
    funding_account_number,
    external_customer_id,
    partner_name,
    transaction_reference_id,
    external_transaction_id,
    customer_email,
    funding_type,
    channel,
    first_name,
    last_name,
    partner_key,
    
    CASE 
        WHEN payment_due_date ~ '^\d{1,2}/\d{1,2}/\d{4}' 
        THEN TO_TIMESTAMP(payment_due_date, 'MM/DD/YYYY')
        ELSE NULL 
    END as payment_due_date,
    
    amount_type,
    access_mode,
    bank_name,
    bank_routing_number,
    name_on_fund_account,
    name_on_loan_account,
    funding_source,
    funding_source_owner_type

FROM {{ source('public', 'payments_data') }}
WHERE payment_amount IS NOT NULL
