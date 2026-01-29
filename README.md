#  Projet Data - AnyCompany Food & Beverage

##  Objectif Business
Redresser la barre d'AnyCompany (chute de PDM de 28% à 22%) grâce à une refonte de la Stack Data et à l'IA.

##  Architecture Technique (Snowflake)
Nous avons déployé une architecture **Medallion** complète :
1. **Bronze Layer** : Ingestion résiliente (gestion des formats CSV/JSON/TSV complexes).
2. **Silver Layer** : Nettoyage, typage strict et dédoublonnage (`QUALIFY ROW_NUMBER`).
3. **Analytics Layer** : Création de Data Products (`Enriched Sales`, `Customer Features`).

##  Application de Pilotage (Streamlit)
Un Dashboard exécutif interactif permettant de :
* **Ventes** : Suivre le CA et simuler des projections (+5% budget marketing).
* **Clients** : Visualiser les segments IA vs RFM.
* **Qualité** : Identifier les produits critiques (Notes < 3/5).
* **Opérations** : Monitorer la Supply Chain (Retards & Ruptures).

##  Résultats Clés
* **Data Quality** : 100% des fichiers "Product Reviews" récupérés malgré des erreurs de formatage.
* **Marketing** : Identification d'un segment "Platinum" (IA) à fort potentiel.
* **Opérations** : Mise en évidence des ruptures de stock critiques sur la catégorie "Snacks".