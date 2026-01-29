#  Analyse des Modèles Machine Learning

## Méthodologie
Nous avons utilisé un algorithme de **K-Means Clustering** (via Scikit-Learn dans Snowpark) pour segmenter la base client sans a priori.
* **Features utilisées** : Récence, Fréquence, Montant (RFM).
* **Pré-traitement** : Scaling (StandardScaler) pour normaliser les données.

## Résultats des Clusters (Interprétation)
L'algorithme a identifié 4 groupes distincts :

1. **💎 Platinum (Champions)**
   * *Profil* : Achats récents, fréquents et paniers très élevés.
   * *Action* : Programme de fidélité VIP, avant-premières.

2. **🥇 Gold (Fidèles)**
   * *Profil* : Bon montant global, fréquence régulière.
   * *Action* : Cross-selling pour augmenter le panier moyen.

3. **🥈 Silver (Occasionnels)**
   * *Profil* : Récence moyenne, fréquence faible.
   * *Action* : Emails de relance, offres promotionnelles ciblées.

4. **🥉 Bronze (Inactifs/Faibles)**
   * *Profil* : Anciens clients ou très petits paniers.
   * *Action* : Campagnes de réactivation automatiques ou exclusion des ciblages coûteux.

## Valeur Ajoutée vs RFM Classique
L'approche IA permet une segmentation plus fine et dynamique qui s'adapte automatiquement aux évolutions des comportements d'achat, contrairement aux règles RFM statiques.