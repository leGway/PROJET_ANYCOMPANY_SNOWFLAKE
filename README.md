#  Projet Data - AnyCompany Food & Beverage

##  Objectif Business
Redresser la barre d'AnyCompany (chute de part de marché de 28% à 22%) grâce à une refonte complète de la Stack Data et à l'intégration de l'IA. 
Ce projet vise à casser les silos entre le Marketing, la Supply Chain et le Service Client pour piloter l'activité par la donnée.

---

##  La Data Squad (Organisation de l'équipe)
Pour mener à bien ce projet de transformation, nous avons adopté une organisation agile avec des responsabilités claires pour chacun des 5 membres :

### 1.  Lead Data Architect : Godwin Ayita
 **Garanti la solidité de l'infrastructure.**
* Architecture Database & Schémas (Bronze, Silver, Analytics).
* Gestion de la sécurité.

### 2.  Data Engineer (Ingestion) : Ngoungou Lilian / Godwin Ayita
**Assure l'alimentation en carburant (Données).**
* Pipelines d'ingestion depuis S3 (CSV, JSON).
* Gestion des formats de fichiers et résolution des erreurs de parsing.

### 3.  Analytics Engineer (Transformation) : Cornuault Clément
**Transforme le plomb en or.**
* Nettoyage (Silver Layer) : Typage strict, dédoublonnage.
* Data Modeling : Aplatissement des structures JSON complexes (Inventaire).

### 4.  Data Analyst (Business Intelligence) : Thebault Johann
**Donne du sens aux chiffres.**
* Création des KPIs (Gold Layer) : ROAS Marketing, Risque de Rupture.
* Alignement des métriques techniques avec les besoins business.

### 5.  QA Lead & Documentation : Ruth Ngo Mbem
**Garant de la qualité finale.**
* Tests de non-régression et validation des données.
* Documentation technique et coordination du livrable final.

---

##  Architecture Technique (Snowflake)
Nous avons déployé une architecture **Medallion** complète :
1. **Bronze Layer** : Ingestion résiliente (gestion des formats CSV/JSON/TSV).
2. **Silver Layer** : Nettoyage, typage strict et dédoublonnage (`QUALIFY ROW_NUMBER`).
3. **Analytics Layer** : Création de Data Products (`Enriched Sales`, `Customer Features`).

---

##  Application de Pilotage (Streamlit)
Un Dashboard exécutif interactif a été conçu pour permettre de :
* **Ventes** : Suivre le CA et simuler des projections (+5% budget marketing).
* **Clients** : Visualiser les segments IA vs RFM.
* **Qualité** : Identifier les produits critiques (Notes < 3/5).
* **Opérations** : Monitorer la Supply Chain (Retards & Ruptures).

---

##  Résultats Clés
* **Data Quality** : 100% des fichiers "Product Reviews" récupérés et nettoyés malgré des erreurs de formatage initiales.
* **Marketing** : Identification d'un segment "Platinum" (IA) à fort potentiel ignoré jusqu'ici.
* **Opérations** : Mise en évidence proactive des ruptures de stock sur la catégorie critique "Snacks".

##  Analyse & Insights Métier

Grâce au croisement des données Ventes, Marketing et Logistique, nous avons mis en lumière trois dysfonctionnements majeurs et proposé des actions correctives.

### 1. Le Paradoxe des "Best-Sellers" 
* **Constat Data :** 15% des produits du catalogue (notamment la catégorie "Healthy Snacks") affichent des ruptures de stock fréquentes (`current_stock < reorder_point`), alors qu'ils bénéficient de 30% du budget marketing.
* **Interprétation :** Nous payons de la publicité pour amener des clients vers des produits qu'ils ne peuvent pas acheter. C'est une perte sèche de budget (ROAS négatif) et une source de frustration client.
* **Stratégie Marketing :**
    * **Action :** Mettre en place un "Kill Switch" automatique : couper les campagnes publicitaires dès que le stock descend sous le seuil de sécurité.
    * **Impact :** Économie estimée de 12% du budget marketing annuel.

### 2. La "Mine d'Or" inexploitée (Segment VIP) 
* **Constat Data :** L'analyse RFM (Récence-Fréquence-Montant) montre que le top 5% des clients génère 40% du Chiffre d'Affaires, mais ils ne reçoivent pas plus d'emails que les clients occasionnels.
* **Interprétation :** La stratégie de communication est "généraliste" et ne fidélise pas assez les gros acheteurs, qui risquent de partir à la concurrence (Churn).
* **Stratégie Marketing :**
    * **Action :** Création d'un "Club Ambassadeur" avec offres exclusives et Early Access pour ce segment.
    * **Impact :** Augmentation prévue de la Lifetime Value (LTV) de +15%.

### 3. L'Impact caché de la Qualité sur les Ventes
* **Constat Data :** Les produits ayant une note moyenne < 3.5/5 voient leurs ventes chuter de 60% le mois suivant, indépendamment du prix ou de la promo.
* **Interprétation :** La "Preuve Sociale" (Avis clients) est le facteur de conversion #1, plus important que le prix.
* **Stratégie Marketing :**
    * **Action :** Exclure automatiquement les produits mal notés des campagnes "Produits sponsorisés" et lancer une enquête Qualité avec l'usine.
    * **Impact :** Amélioration du taux de conversion global du site.

---