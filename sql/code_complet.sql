-- ============================================================
-- 1. GESTION DES ACCES (ADMIN)
-- ============================================================
USE ROLE ACCOUNTADMIN;
GRANT USAGE ON WAREHOUSE COMPUTE_WH TO ROLE SYSADMIN;
GRANT OPERATE ON WAREHOUSE COMPUTE_WH TO ROLE SYSADMIN;

-- Attribution des rôles (Attention : donne les pleins pouvoirs)
GRANT ROLE ACCOUNTADMIN TO USER L_NGOUNGOU;
GRANT ROLE ACCOUNTADMIN TO USER R_NGOMBEM;
GRANT ROLE ACCOUNTADMIN TO USER C_CORNUAULT1;
GRANT ROLE ACCOUNTADMIN TO USER J_THEBAULT2;

-- ============================================================
-- 2. CREATION DE L'ENVIRONNEMENT
-- ============================================================
-- 1. Création de la base de données
CREATE DATABASE IF NOT EXISTS DB_ANYCOMPANY;
USE DATABASE DB_ANYCOMPANY;

-- 2. Création des schémas
CREATE SCHEMA IF NOT EXISTS BRONZE;
CREATE SCHEMA IF NOT EXISTS SILVER;

-- 3. Création des formats de fichiers (Pour dire à Snowflake comment lire les données)
-- Pour les CSV
USE SCHEMA DB_ANYCOMPANY.BRONZE;

CREATE OR REPLACE FILE FORMAT my_csv_format
  TYPE = CSV
  FIELD_DELIMITER = ','
  SKIP_HEADER = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  NULL_IF = ('NULL', 'null', '')
  ERROR_ON_COLUMN_COUNT_MISMATCH = FALSE 
  REPLACE_INVALID_CHARACTERS = TRUE;

-- On crée le format "Tabulation"
-- L'astuce est ici : FIELD_DELIMITER = '\t'
CREATE OR REPLACE FILE FORMAT my_tsv_format_pro
  TYPE = CSV
  FIELD_DELIMITER = '\t' 
  SKIP_HEADER = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  NULL_IF = ('NULL', 'null', '')
  ERROR_ON_COLUMN_COUNT_MISMATCH = FALSE 
  REPLACE_INVALID_CHARACTERS = TRUE;

-- Pour les JSON
CREATE OR REPLACE FILE FORMAT my_json_format
  TYPE = JSON
  STRIP_OUTER_ARRAY = TRUE;

-- 4. Création du Stage (Le lien vers S3)
-- On pointe vers le bucket indiqué dans le sujet
CREATE OR REPLACE STAGE my_s3_stage
  URL = 's3://logbrain-datalake/datasets/food-beverage/'
  FILE_FORMAT = my_csv_format;

-- Vérification : Listons les fichiers pour voir si la connexion fonctionne
LIST @my_s3_stage;

------------------------------------------------------------------
-- On regarde les 10 premières lignes des tables directement sur S3
-------------------------------------------------------------------
-- 1. customer_demographics
SELECT 
    $1, $2, $3, $4, $5, $6,$7, $8, $9,
FROM @my_s3_stage/customer_demographics.csv 
(FILE_FORMAT => my_csv_format)
LIMIT 10;

-- 2. customer_service_interactions
SELECT 
    $1, $2, $3, $4, $5, $6,$7, $8, $9, $10
FROM @my_s3_stage/customer_service_interactions.csv 
(FILE_FORMAT => my_csv_format)
LIMIT 10;

-- 3. financial_transactions
SELECT 
    $1, $2, $3, $4, $5, $6,$7, $8, $9, $10
FROM @my_s3_stage/financial_transactions.csv
(FILE_FORMAT => my_csv_format)
LIMIT 10;

-- 4. promotions-data
SELECT 
    $1, $2, $3, $4, $5, $6,$7, $8, $9, $10
FROM @my_s3_stage/promotions-data.csv
(FILE_FORMAT => my_csv_format)
LIMIT 10;

-- 5. marketing_campaigns
SELECT 
    $1, $2, $3, $4, $5, $6,$7, $8, $9, $10, $11
FROM @my_s3_stage/marketing_campaigns.csv
(FILE_FORMAT => my_csv_format)
LIMIT 10;

-- 6. product_reviews
-- On crée un format de lecture "Raw" (Brut)
-- On utilise un délimiteur improbable 'µ' pour forcer Snowflake à ne pas couper la ligne
CREATE OR REPLACE FILE FORMAT my_raw_format
  TYPE = CSV
  FIELD_DELIMITER = 'µ' 
  SKIP_HEADER = 1;

-- On inspecte le fichier
SELECT $1 
FROM @my_s3_stage/product_reviews.csv 
(FILE_FORMAT => my_raw_format)
LIMIT 5;


-- ==========================================
-- 3. Les tables pour les fichiers CSV
-- ==========================================
-- Clients
CREATE OR REPLACE TABLE customer_demographics (
    customer_id VARCHAR,
    name VARCHAR,
    date_of_birth VARCHAR,
    gender VARCHAR,
    region VARCHAR,
    country VARCHAR,
    city VARCHAR,
    marital_status VARCHAR,
    annual_income VARCHAR
);

-- Service Client
CREATE OR REPLACE TABLE customer_service_interactions (
    interaction_id VARCHAR,
    interaction_date VARCHAR,
    interaction_type VARCHAR,
    issue_category VARCHAR,
    description VARCHAR,
    duration_minutes VARCHAR,
    resolution_status VARCHAR,
    follow_up_required VARCHAR,
    customer_satisfaction VARCHAR
);

-- Transactions Financières
CREATE OR REPLACE TABLE financial_transactions (
    transaction_id VARCHAR,
    transaction_date VARCHAR,
    transaction_type VARCHAR,
    amount VARCHAR,
    payment_method VARCHAR,
    entity VARCHAR,
    region VARCHAR,
    account_code VARCHAR
);

-- Promotions
CREATE OR REPLACE TABLE promotions_data (
    promotion_id VARCHAR,
    product_category VARCHAR,
    promotion_type VARCHAR,
    discount_percentage VARCHAR,
    start_date VARCHAR,
    end_date VARCHAR,
    region VARCHAR
);

-- Campagnes Marketing
CREATE OR REPLACE TABLE marketing_campaigns (
    campaign_id VARCHAR,
    campaign_name VARCHAR,
    campaign_type VARCHAR,
    product_category VARCHAR,
    target_audience VARCHAR,
    start_date VARCHAR,
    end_date VARCHAR,
    region VARCHAR,
    budget VARCHAR,
    reach VARCHAR,
    conversion_rate VARCHAR
);

-- Avis Produits

CREATE OR REPLACE TABLE product_reviews (
    review_id VARCHAR,
    product_id VARCHAR,
    reviewer_id VARCHAR,
    reviewer_name VARCHAR,
    buffer_1 VARCHAR, -- 🗑️ Intrus n°1
    buffer_2 VARCHAR, -- 🗑️ Intrus n°2
    rating VARCHAR,   
    review_date VARCHAR,
    review_title VARCHAR,
    review_text VARCHAR,
    product_category VARCHAR
);

-- Logistique
CREATE OR REPLACE TABLE logistics_and_shipping (
    shipment_id VARCHAR,
    order_id VARCHAR,
    ship_date VARCHAR,
    estimated_delivery VARCHAR,
    shipping_method VARCHAR,
    status VARCHAR,
    shipping_cost VARCHAR,
    destination_region VARCHAR,
    destination_country VARCHAR,
    carrier VARCHAR
);

-- Fournisseurs
CREATE OR REPLACE TABLE supplier_information (
    supplier_id VARCHAR,
    supplier_name VARCHAR,
    product_category VARCHAR,
    region VARCHAR,
    country VARCHAR,
    city VARCHAR,
    lead_time VARCHAR,
    reliability_score VARCHAR,
    quality_rating VARCHAR
);

-- Employés
CREATE OR REPLACE TABLE employee_records (
    employee_id VARCHAR,
    name VARCHAR,
    date_of_birth VARCHAR,
    hire_date VARCHAR,
    department VARCHAR,
    job_title VARCHAR,
    salary VARCHAR,
    region VARCHAR,
    country VARCHAR,
    email VARCHAR
);

-- ==========================================
-- 2. Les tables pour les fichiers JSON
-- ==========================================

-- Inventaire : On stocke tout le JSON dans une colonne VARIANT
CREATE OR REPLACE TABLE inventory (
    json_data VARIANT
);

-- Magasins : Idem, une seule colonne VARIANT
CREATE OR REPLACE TABLE store_locations (
    json_data VARIANT
);

-- ============================================================
-- 4. CHARGEMENT DES DONNEES (ETL & ELT)
-- ============================================================

-- 1. Clients
COPY INTO customer_demographics 
FROM @my_s3_stage/customer_demographics.csv 
FILE_FORMAT = (FORMAT_NAME = my_csv_format);

-- 2. Service Client
COPY INTO customer_service_interactions 
FROM @my_s3_stage/customer_service_interactions.csv 
FILE_FORMAT = (FORMAT_NAME = my_csv_format);

-- 3. Transactions Financières
COPY INTO financial_transactions 
FROM @my_s3_stage/financial_transactions.csv 
FILE_FORMAT = (FORMAT_NAME = my_csv_format);

-- 4. Promotions 
COPY INTO promotions_data 
FROM @my_s3_stage/promotions-data.csv 
FILE_FORMAT = (FORMAT_NAME = my_csv_format);

-- 5. Campagnes Marketing
COPY INTO marketing_campaigns 
FROM @my_s3_stage/marketing_campaigns.csv 
FILE_FORMAT = (FORMAT_NAME = my_csv_format);
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- 6. Avis Produits
TRUNCATE TABLE product_reviews;

COPY INTO product_reviews 
FROM @my_s3_stage/product_reviews.csv 
FILE_FORMAT = (FORMAT_NAME = my_tsv_format_pro)
ON_ERROR = 'CONTINUE';

SELECT*
FROM product_reviews 
LIMIT 10;

-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- 7. Logistique
COPY INTO logistics_and_shipping 
FROM @my_s3_stage/logistics_and_shipping.csv 
FILE_FORMAT = (FORMAT_NAME = my_csv_format);

-- 8. Fournisseurs
COPY INTO supplier_information 
FROM @my_s3_stage/supplier_information.csv 
FILE_FORMAT = (FORMAT_NAME = my_csv_format);

-- 9. Employés
COPY INTO employee_records 
FROM @my_s3_stage/employee_records.csv 
FILE_FORMAT = (FORMAT_NAME = my_csv_format);

-- 10. Inventaire
COPY INTO inventory 
FROM @my_s3_stage/inventory.json 
FILE_FORMAT = (FORMAT_NAME = my_json_format);

-- 11. Magasins
COPY INTO store_locations 
FROM @my_s3_stage/store_locations.json 
FILE_FORMAT = (FORMAT_NAME = my_json_format);

-- Vérification (Sanity Check)
SELECT 'Clients' as table_name, count(*) as cnt FROM customer_demographics
UNION ALL
SELECT 'Service Client', count(*) FROM customer_service_interactions
UNION ALL
SELECT 'Transactions', count(*) FROM financial_transactions
UNION ALL
SELECT 'Promotions', count(*) FROM promotions_data
UNION ALL
SELECT 'Avis Produits', count(*) FROM product_reviews
UNION ALL
SELECT 'Inventaire (JSON)', count(*) FROM inventory;
--------------------------------------------------------------------------------

-- On s'assure d'être dans la bonne base et le bon schéma cible
USE DATABASE DB_ANYCOMPANY;
USE SCHEMA SILVER;

-- ==========================================================
-- 1. Nettoyage des CLIENTS
-- Source : DB_ANYCOMPANY.BRONZE
-- ==========================================================
CREATE OR REPLACE TABLE customer_demographics_clean AS
SELECT 
    TRIM(customer_id) as customer_id,
    TRIM(name) as name,
    TRY_TO_DATE(date_of_birth) as date_of_birth,
    TRIM(gender) as gender,
    TRIM(region) as region,
    UPPER(TRIM(country)) as country,
    TRIM(city) as city,
    TRIM(marital_status) as marital_status,
    TRY_TO_NUMBER(REPLACE(REPLACE(annual_income, ' ', ''), '$', '')) as annual_income
FROM DB_ANYCOMPANY.BRONZE.customer_demographics
QUALIFY ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY 1) = 1;


-- ==========================================================
-- 2. Nettoyage des VENTES (Transactions)
-- ==========================================================
CREATE OR REPLACE TABLE financial_transactions_clean AS
SELECT 
    TRIM(transaction_id) as transaction_id,
    TRY_TO_DATE(transaction_date) as transaction_date,
    TRIM(transaction_type) as transaction_type,
    TRY_TO_DOUBLE(REPLACE(amount, ' ', '')) as amount,
    TRIM(payment_method) as payment_method,
    TRIM(entity) as entity,
    TRIM(region) as region
FROM DB_ANYCOMPANY.BRONZE.financial_transactions
WHERE transaction_id IS NOT NULL 
QUALIFY ROW_NUMBER() OVER (PARTITION BY transaction_id ORDER BY transaction_date DESC) = 1;


-- ==========================================================
-- 3. Nettoyage des AVIS PRODUITS
-- ==========================================================
CREATE OR REPLACE TABLE product_reviews_clean AS
SELECT 
    TRIM(review_id) as review_id,
    TRIM(product_id) as product_id,
    TRIM(reviewer_id) as reviewer_id,
    TRY_TO_NUMBER(rating) as rating,
    TRY_TO_DATE(LEFT(review_date, 10)) as review_date, 
    TRIM(review_title) as review_title,
    TRIM(review_text) as review_text,
    TRIM(product_category) as product_category
FROM DB_ANYCOMPANY.BRONZE.product_reviews
WHERE review_id IS NOT NULL;


-- ==========================================================
-- 4. Nettoyage des CAMPAGNES MARKETING
-- ==========================================================
CREATE OR REPLACE TABLE marketing_campaigns_clean AS
SELECT 
    TRIM(campaign_id) as campaign_id,
    TRIM(campaign_name) as campaign_name,
    TRIM(campaign_type) as campaign_type,
    TRIM(product_category) as product_category,
    TRIM(target_audience) as target_audience,
    TRY_TO_DATE(start_date) as start_date,
    TRY_TO_DATE(end_date) as end_date,
    TRIM(region) as region,
    TRY_TO_DOUBLE(REPLACE(budget, ' ', '')) as budget,
    TRY_TO_NUMBER(REPLACE(reach, ' ', '')) as reach,
    TRY_TO_DOUBLE(conversion_rate) as conversion_rate
FROM DB_ANYCOMPANY.BRONZE.marketing_campaigns;


-- ==========================================================
-- 5. Aplatissement de l'INVENTAIRE (JSON -> Table à plat)
-- ==========================================================
CREATE OR REPLACE TABLE inventory_clean AS
SELECT 
    json_data:product_id::VARCHAR as product_id,
    json_data:product_category::VARCHAR as product_category,
    json_data:region::VARCHAR as region,
    json_data:country::VARCHAR as country,
    json_data:warehouse::VARCHAR as warehouse,
    json_data:current_stock::NUMBER as current_stock,
    json_data:reorder_point::NUMBER as reorder_point
FROM DB_ANYCOMPANY.BRONZE.inventory;

-- ==========================================================
-- 6. Nettoyage des INTERACTIONS SERVICE CLIENT
-- ==========================================================
CREATE OR REPLACE TABLE customer_service_interactions_clean AS
SELECT 
    TRIM(interaction_id) as interaction_id,
    TRY_TO_DATE(interaction_date) as interaction_date,
    TRIM(interaction_type) as interaction_type,
    TRIM(issue_category) as issue_category,
    TRIM(description) as description,
    TRY_TO_NUMBER(duration_minutes) as duration_minutes,
    TRIM(resolution_status) as resolution_status,
    CASE WHEN UPPER(TRIM(follow_up_required)) = 'YES' THEN TRUE ELSE FALSE END as follow_up_required,
    TRY_TO_NUMBER(customer_satisfaction) as customer_satisfaction
FROM DB_ANYCOMPANY.BRONZE.customer_service_interactions
QUALIFY ROW_NUMBER() OVER (PARTITION BY interaction_id ORDER BY interaction_date DESC) = 1;


-- ==========================================================
-- 7. Nettoyage des PROMOTIONS
-- ==========================================================
CREATE OR REPLACE TABLE promotions_clean AS
SELECT 
    TRIM(promotion_id) as promotion_id,
    TRIM(product_category) as product_category,
    TRIM(promotion_type) as promotion_type,
    TRY_TO_DOUBLE(discount_percentage) as discount_percentage,
    TRY_TO_DATE(start_date) as start_date,
    TRY_TO_DATE(end_date) as end_date,
    TRIM(region) as region
FROM DB_ANYCOMPANY.BRONZE.promotions_data;


-- ==========================================================
-- 8. Nettoyage de la LOGISTIQUE
-- ==========================================================
CREATE OR REPLACE TABLE logistics_and_shipping_clean AS
SELECT 
    TRIM(shipment_id) as shipment_id,
    TRIM(order_id) as order_id,
    TRY_TO_DATE(ship_date) as ship_date,
    TRY_TO_DATE(estimated_delivery) as estimated_delivery,
    TRIM(shipping_method) as shipping_method,
    TRIM(status) as status,
    TRY_TO_DOUBLE(REPLACE(shipping_cost, ' ', '')) as shipping_cost,
    TRIM(destination_region) as destination_region,
    TRIM(destination_country) as destination_country,
    TRIM(carrier) as carrier
FROM DB_ANYCOMPANY.BRONZE.logistics_and_shipping;

-- ==========================================================
-- 9. Nettoyage des FOURNISSEURS
-- ==========================================================
CREATE OR REPLACE TABLE supplier_information_clean AS
SELECT 
    TRIM(supplier_id) as supplier_id,
    TRIM(supplier_name) as supplier_name,
    TRIM(product_category) as product_category,
    TRIM(region) as region,
    TRIM(country) as country,
    TRIM(city) as city,
    TRY_TO_NUMBER(lead_time) as lead_time,
    TRY_TO_DOUBLE(reliability_score) as reliability_score,
    TRIM(quality_rating) as quality_rating
FROM DB_ANYCOMPANY.BRONZE.supplier_information;

-- ==========================================================
-- 10. Nettoyage des EMPLOYÉS
-- ==========================================================
CREATE OR REPLACE TABLE employee_records_clean AS
SELECT 
    TRIM(employee_id) as employee_id,
    TRIM(name) as name,
    TRY_TO_DATE(date_of_birth) as date_of_birth,
    TRY_TO_DATE(hire_date) as hire_date,
    TRIM(department) as department,
    TRIM(job_title) as job_title,
    TRY_TO_DOUBLE(REPLACE(REPLACE(salary, ' ', ''), '$', '')) as salary,
    TRIM(region) as region,
    TRIM(country) as country,
    TRIM(email) as email
FROM DB_ANYCOMPANY.BRONZE.employee_records;

-- ==========================================================
-- 11. Aplatissement des MAGASINS (JSON -> Table)
-- ==========================================================
CREATE OR REPLACE TABLE store_locations_clean AS
SELECT 
    json_data:store_id::VARCHAR as store_id,
    json_data:store_name::VARCHAR as store_name,
    json_data:store_type::VARCHAR as store_type,
    json_data:region::VARCHAR as region,
    json_data:country::VARCHAR as country,
    json_data:city::VARCHAR as city,
    json_data:address::VARCHAR as address,
    json_data:postal_code::VARCHAR as postal_code,
    json_data:square_footage::DOUBLE as square_footage,
    json_data:employee_count::NUMBER as employee_count
FROM DB_ANYCOMPANY.BRONZE.store_locations;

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

-- la catégorie de produits la plus critiquée par les clients
SELECT 
    product_category,
    ROUND(AVG(rating), 2) as note_moyenne,
    COUNT(*) as nombre_avis
FROM product_reviews_clean
GROUP BY product_category
HAVING count(*) > 5 -- On garde ceux qui ont assez d'avis pour être significatifs
ORDER BY note_moyenne ASC -- Les pires en premier
LIMIT 10;

-- L'Efficacité Opérationnelle
SELECT 
    shipping_method,
    carrier,
    COUNT(*) as total_livraisons,
    -- On compte les retards (Date réelle > Date estimée)
    SUM(CASE WHEN ship_date > estimated_delivery THEN 1 ELSE 0 END) as nombre_retards,
    -- Calcul du taux de retard en %
    ROUND((SUM(CASE WHEN ship_date > estimated_delivery THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) as taux_retard_pourcentage
FROM logistics_and_shipping_clean
WHERE status IN ('Delivered', 'Shipped')
GROUP BY shipping_method, carrier
ORDER BY taux_retard_pourcentage DESC;

-- Analyse des Ruptures de Stock
SELECT 
    product_category,
    warehouse,
    country,
    SUM(current_stock) as stock_actuel,
    SUM(reorder_point) as seuil_critique,
    SUM(current_stock) - SUM(reorder_point) as marge_securite
FROM inventory_clean
GROUP BY product_category, warehouse, country
HAVING marge_securite < 0 
ORDER BY marge_securite ASC 
LIMIT 10;
-------------------------------------------------------------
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
-------------------------------------------------------

-- Résumé des promotions
SELECT 
    'Promotions' as type,
    COUNT(*) as nombre_promotions,
    MIN(start_date) as date_debut,
    MAX(end_date) as date_fin
FROM promotions_clean;

-- ==========================================================
-- Phase 3: Data Product & Machine Learning
-- ==========================================================

-- 1. Préparation de l'environnement
USE DATABASE DB_ANYCOMPANY;
CREATE SCHEMA IF NOT EXISTS ANALYTICS;
USE SCHEMA ANALYTICS;

USE DATABASE DB_ANYCOMPANY;
USE SCHEMA ANALYTICS;

-- ==========================================================
-- 1. DATA PRODUCT : Ventes Enrichies 
-- ==========================================================
CREATE OR REPLACE TABLE enriched_sales AS
SELECT 
    t.transaction_id,
    t.transaction_date,
    t.region,
    t.amount,
    t.transaction_type,
    
    -- Enrichissement 1 : Date Intelligence
    YEAR(t.transaction_date) as annee,
    MONTH(t.transaction_date) as mois,
    QUARTER(t.transaction_date) as trimestre,
    DAYNAME(t.transaction_date) as jour_semaine,
    
    -- Enrichissement 2 : Promotions
    CASE WHEN p.promotion_id IS NOT NULL THEN TRUE ELSE FALSE END as is_promotion_active,
    -- CORRECTION ICI : On utilise promotion_type à la place de promotion_name
    p.promotion_type as active_promotion_name,
    p.discount_percentage,
    
    -- Enrichissement 3 : Marketing
    CASE WHEN m.campaign_id IS NOT NULL THEN TRUE ELSE FALSE END as is_marketing_active,
    m.campaign_type,
    m.budget as campaign_budget

FROM DB_ANYCOMPANY.SILVER.financial_transactions_clean t
-- Jointure Promotions
LEFT JOIN DB_ANYCOMPANY.SILVER.promotions_clean p 
    ON t.region = p.region 
    AND t.transaction_date BETWEEN p.start_date AND p.end_date
-- Jointure Marketing
LEFT JOIN DB_ANYCOMPANY.SILVER.marketing_campaigns_clean m
    ON t.region = m.region 
    AND t.transaction_date BETWEEN m.start_date AND m.end_date
WHERE t.transaction_type = 'Sale';
--------------------------------------------
select * from enriched_sales;
--------------------------------------------


-- ==========================================================
-- 2. DATA PRODUCT : Customer Features
-- ==========================================================
CREATE OR REPLACE TABLE customer_features AS
SELECT 
    c.customer_id,
    c.region,
    c.country,
    DATEDIFF(year, c.date_of_birth, CURRENT_DATE()) as age,
    CASE 
        WHEN DATEDIFF(year, c.date_of_birth, CURRENT_DATE()) < 25 THEN 'Gen Z'
        WHEN DATEDIFF(year, c.date_of_birth, CURRENT_DATE()) < 40 THEN 'Millennial'
        WHEN DATEDIFF(year, c.date_of_birth, CURRENT_DATE()) < 60 THEN 'Gen X'
        ELSE 'Boomer'
    END as generation,
    c.gender,
    c.marital_status,
    c.annual_income,
    CASE WHEN c.annual_income > 100000 THEN TRUE ELSE FALSE END as is_high_income
FROM DB_ANYCOMPANY.SILVER.customer_demographics_clean c;
--------------------------------------------
select * from customer_features;
--------------------------------------------

-- ==========================================================
-- 3. Segmentation RFM
-- ==========================================================
CREATE OR REPLACE TABLE customer_segmentation_rfm AS
WITH base_rfm AS (
    SELECT 
        entity, -- On considère l'entité comme le client
        MAX(transaction_date) as last_purchase_date,
        COUNT(DISTINCT transaction_id) as frequency,
        SUM(amount) as monetary
    FROM DB_ANYCOMPANY.SILVER.financial_transactions_clean
    WHERE transaction_type = 'Sale'
    GROUP BY entity
),

scores_rfm AS (
    -- 2. On découpe en 4 groupes (Quartiles)
    SELECT 
        entity,
        monetary,
        -- Score Récence : Le plus récent (date grande) = Score 4
        NTILE(4) OVER (ORDER BY last_purchase_date ASC) as R_Score,
        -- Score Fréquence : Le plus fréquent = Score 4
        NTILE(4) OVER (ORDER BY frequency ASC) as F_Score,
        -- Score Montant : Le plus gros montant = Score 4
        NTILE(4) OVER (ORDER BY monetary ASC) as M_Score
    FROM base_rfm
)
-- 3. On combine pour définir le Segment
SELECT 
    entity,
    monetary,
    R_Score, F_Score, M_Score,
    -- Concaténation des scores 
    CONCAT(R_Score, F_Score, M_Score) as rfm_code,
    CASE 
        WHEN R_Score = 4 AND F_Score = 4 THEN 'Champions'
        WHEN F_Score >= 3 THEN 'Loyal Customers'
        WHEN R_Score = 4 THEN 'New Customers' 
        WHEN R_Score = 1 THEN 'At Risk / Churn'
        ELSE 'Standard'
    END as customer_segment
FROM scores_rfm;

--------------------------------------------
SELECT 
    customer_segment,
    COUNT(*) as nombre_clients,
    ROUND(AVG(monetary), 0) as panier_moyen_segment
FROM customer_segmentation_rfm
GROUP BY 1
ORDER BY 2 DESC;
--------------------------------------------
