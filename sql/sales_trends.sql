-- ==========================================================
-- Phase 2 : Exploration & Analyses Business !
-- ==========================================================
USE SCHEMA ANYCOMPANY_LAB.SILVER;

-- Résumé des périodes et volumes pour les tables critiques
SELECT 
    'Transactions' as source,
    COUNT(*) as total_lignes,
    MIN(transaction_date) as date_debut,
    MAX(transaction_date) as date_fin,
    SUM(amount) as total_montant
FROM financial_transactions_clean
UNION ALL
SELECT 
    'Campagnes Marketing',
    COUNT(*),
    MIN(start_date),
    MAX(end_date),
    SUM(budget)
FROM marketing_campaigns_clean
UNION ALL
SELECT 
    'Promotions',
    COUNT(*),
    MIN(start_date),
    MAX(end_date),
    NULL 
FROM promotions_clean;

-- Évolution du Chiffre d'Affaires (CA) mensuel
SELECT 
    DATE_TRUNC('month', transaction_date) as mois,
    SUM(amount) as chiffre_affaires,
    COUNT(DISTINCT transaction_id) as nombre_ventes,
    -- Calcul de la variation par rapport au mois précédent (Growth Rate)
    (SUM(amount) - LAG(SUM(amount)) OVER (ORDER BY mois)) / NULLIF(LAG(SUM(amount)) OVER (ORDER BY mois), 0) * 100 as evolution_pourcentage
FROM financial_transactions_clean
WHERE transaction_type = 'Sale' -- Important : on ne veut pas compter les 'Refund' (remboursements) ou 'Tax'
GROUP BY 1
ORDER BY 1 DESC; 

-- Performance par Région sur les 12 derniers mois
SELECT 
    region,
    SUM(amount) as total_ventes,
    COUNT(*) as nombre_transactions,
    AVG(amount) as panier_moyen
FROM financial_transactions_clean
WHERE transaction_type = 'Sale'
  AND transaction_date >= DATEADD('month', -12, (SELECT MAX(transaction_date) FROM financial_transactions_clean)) -- Les 12 derniers mois glissants
GROUP BY region
ORDER BY total_ventes DESC;

-- les campagnes marketing
SELECT 
    campaign_name,
    budget,
    conversion_rate
FROM marketing_campaigns_clean
ORDER BY budget DESC 
LIMIT 5;
