
-- Invoicely Lite - Invoice investigation
-- Evidence from the assignment replay environment.

-- 1. Invoice status counts by seller
SELECT
    s.name AS seller_name,
    i.status,
    COUNT(*) AS invoice_count
FROM invoices i
JOIN sellers s ON s.id = i.seller_id
GROUP BY s.name, i.status
ORDER BY s.name, i.status;

-- 2. Inspect invoice records and error details
SELECT *
FROM invoices
WHERE status IN ('Rejected', 'Submitted')
ORDER BY created_at DESC;

-- 3. Inspect import records
SELECT *
FROM imports
ORDER BY created_at DESC;


SELECT
    s.name AS seller_name,
    i.status,
    COUNT(*) AS invoice_count
FROM invoices i
JOIN sellers s ON s.id = i.seller_id
GROUP BY s.name, i.status
ORDER BY s.name, i.status;

SELECT
    invoice_number,
    status,
    rejected_by,
    errors
FROM invoices
WHERE invoice_number LIKE 'ZMS-1207-%'
ORDER BY invoice_number;