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