USE SCHEMA DB_ANYCOMPANY.SILVER;

-- Produits les plus critiqués (Qualité)
SELECT product_category, ROUND(AVG(rating), 2) as note_moyenne, COUNT(*) as nombre_avis
FROM product_reviews_clean
GROUP BY product_category HAVING count(*) > 5 
ORDER BY note_moyenne ASC LIMIT 10;

-- Efficacité Opérationnelle (Retards Livraison)
SELECT shipping_method, carrier, COUNT(*) as total_livraisons,
    SUM(CASE WHEN ship_date > estimated_delivery THEN 1 ELSE 0 END) as nombre_retards,
    ROUND((SUM(CASE WHEN ship_date > estimated_delivery THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) as taux_retard_pourcentage
FROM logistics_and_shipping_clean
WHERE status IN ('Delivered', 'Shipped')
GROUP BY shipping_method, carrier
ORDER BY taux_retard_pourcentage DESC;

-- Analyse Ruptures de Stock
SELECT product_category, warehouse, country,
    SUM(current_stock) as stock_actuel, SUM(reorder_point) as seuil_critique,
    SUM(current_stock) - SUM(reorder_point) as marge_securite
FROM inventory_clean
GROUP BY product_category, warehouse, country
HAVING marge_securite < 0 ORDER BY marge_securite ASC LIMIT 10;