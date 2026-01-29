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
