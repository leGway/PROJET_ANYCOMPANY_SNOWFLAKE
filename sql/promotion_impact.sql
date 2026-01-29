USE SCHEMA DB_ANYCOMPANY.SILVER;

-- Résumé des promotions
SELECT 
    'Promotions' as type,
    COUNT(*) as nombre_promotions,
    MIN(start_date) as date_debut,
    MAX(end_date) as date_fin
FROM promotions_clean;