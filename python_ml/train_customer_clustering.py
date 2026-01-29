# Import des librairies nécessaires
import snowflake.snowpark.functions as F
from snowflake.snowpark.version import VERSION
from sklearn.cluster import KMeans
from sklearn.preprocessing import StandardScaler
import pandas as pd

def main(session):
    # ==========================================
    # 1. CHARGEMENT DES DONNÉES
    # ==========================================
    # On charge la table RFM 
    input_table = "DB_ANYCOMPANY.ANALYTICS.CUSTOMER_SEGMENTATION_RFM"
    df_rfm = session.table(input_table).to_pandas()
    
    # Sécurité : Si la table est vide, on arrête
    if df_rfm.empty:
        return session.create_dataframe([["Erreur: Table vide"]], schema=["Message"])

    # On garde seulement les chiffres pour l'IA
    features = ['MONETARY', 'R_SCORE', 'F_SCORE', 'M_SCORE']
    X = df_rfm[features]
    
    # ==========================================
    # 2. PRÉPARATION (SCALING)
    # ==========================================
    # On met tout sur une échelle de 0 à 1 pour aider l'algo
    scaler = StandardScaler()
    X_scaled = scaler.fit_transform(X)
    
    # ==========================================
    # 3. INTELLIGENCE ARTIFICIELLE (K-MEANS)
    # ==========================================
    # On demande de trouver 4 groupes de clients
    kmeans = KMeans(n_clusters=4, random_state=42)
    df_rfm['ML_CLUSTER'] = kmeans.fit_predict(X_scaled)
    
    # ==========================================
    # 4. TRADUCTION BUSINESS
    # ==========================================
    # On nomme les clusters automatiquement selon la dépense moyenne
    summary = df_rfm.groupby('ML_CLUSTER')['MONETARY'].mean().sort_values(ascending=False)
    
    cluster_names = {}
    labels = ['💎 Platinum (IA)', '🥇 Gold (IA)', '🥈 Silver (IA)', '🥉 Bronze (IA)']
    
    for i, cluster_id in enumerate(summary.index):
        if i < len(labels):
            cluster_names[cluster_id] = labels[i]
        else:
            cluster_names[cluster_id] = f'Segment {i}'
            
    df_rfm['CLUSTER_NAME'] = df_rfm['ML_CLUSTER'].map(cluster_names)
    
    # ==========================================
    # 5. SAUVEGARDE ET RETOUR
    # ==========================================
    # Conversion en Snowpark DataFrame
    final_df = session.create_dataframe(df_rfm)
    
    # Sauvegarde dans la table finale
    final_df.write.mode("overwrite").save_as_table("DB_ANYCOMPANY.ANALYTICS.CUSTOMER_CLUSTERS_ML")
    
    # IMPORTANT : On retourne le tableau pour voir le résultat s'afficher en bas
    return final_df