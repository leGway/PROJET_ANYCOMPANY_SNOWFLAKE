USE SCHEMA DB_ANYCOMPANY.SILVER;

-- Classement des campagnes marketing par budget
SELECT 
    campaign_name,
    budget,
    conversion_rate
FROM marketing_campaigns_clean
ORDER BY budget DESC 
LIMIT 5;

-- Résumé global Campagnes Marketing
SELECT 
    'Campagnes Marketing' as source,
    COUNT(*) as total,
    MIN(start_date) as debut,
    MAX(end_date) as fin,
    SUM(budget) as budget_total
FROM marketing_campaigns_clean;