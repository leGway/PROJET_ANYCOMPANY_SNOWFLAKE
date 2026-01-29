import streamlit as st
import pandas as pd
import altair as alt
from snowflake.snowpark.context import get_active_session

# -----------------------------------------------------------
# 1. CONFIGURATION INITIALE
# -----------------------------------------------------------
st.set_page_config(layout="wide", page_title="AnyCompany 360", page_icon="🍔")
session = get_active_session()

# -----------------------------------------------------------
# 2. GESTION DES THEMES (CSS DYNAMIQUE)
# -----------------------------------------------------------
if 'theme' not in st.session_state:
    st.session_state.theme = 'Sombre 🌙'

def get_css(theme_name):
    # CSS pour harmoniser la hauteur des KPIs (Min-height 140px)
    metric_css = """
    div[data-testid="stMetric"] {
        min-height: 140px;
        display: flex;
        flex-direction: column;
        justify-content: center;
    }
    """

    if theme_name == 'Sombre 🌙':
        return f"""
        <style>
            .stApp {{ background-color: #0E1117; color: #FAFAFA; }}
            .css-card {{ background-color: #262730; padding: 20px; border-radius: 12px; border: 1px solid #414141; }}
            
            /* KPIs Sombres */
            div[data-testid="stMetric"] {{ 
                background-color: #262730; 
                border-left: 5px solid #FF4B4B; 
                box-shadow: 0 4px 6px rgba(0,0,0,0.3); 
                {metric_css.split('{')[1].split('}')[0]} 
            }}
            
            div[data-testid="stMetricLabel"] > div {{ color: #A0A0A0 !important; }}
            div[data-testid="stMetricValue"] > div {{ color: #FFFFFF !important; }}
            section[data-testid="stSidebar"] {{ background-color: #161B22; border-right: 1px solid #30363D; }}
            h1, h2, h3 {{ color: #FFFFFF !important; font-family: 'Inter', sans-serif; }}
            .stTabs [data-baseweb="tab"] {{ background-color: #161B22; color: white; }}
            .stTabs [aria-selected="true"] {{ background-color: #FF4B4B !important; color: white !important; }}
        </style>
        """
    else: # Mode Clair
        return f"""
        <style>
            .stApp {{ background-color: #F0F2F6; color: #31333F; }}
            .css-card {{ background-color: #FFFFFF; padding: 20px; border-radius: 12px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }}
            
            /* KPIs Clairs */
            div[data-testid="stMetric"] {{ 
                background-color: #FFFFFF; 
                border-left: 5px solid #3b82f6; 
                box-shadow: 0 2px 4px rgba(0,0,0,0.1); 
                {metric_css.split('{')[1].split('}')[0]}
            }}
            
            section[data-testid="stSidebar"] {{ background-color: #FFFFFF; border-right: 1px solid #E6EAF1; }}
            h1, h2, h3 {{ color: #31333F !important; font-family: 'Inter', sans-serif; }}
            .stTabs [data-baseweb="tab"] {{ background-color: #FFFFFF; color: #31333F; }}
            .stTabs [aria-selected="true"] {{ background-color: #3b82f6 !important; color: white !important; }}
        </style>
        """

# -----------------------------------------------------------
# 3. SIDEBAR : FILTRES & OPTIONS
# -----------------------------------------------------------
with st.sidebar:
    st.image("https://cdn-icons-png.flaticon.com/512/2920/2920329.png", width=50)
    st.title("Paramètres")
    
    # --- SELECTEUR DE THEME ---
    st.markdown("###  Apparence")
    selected_theme = st.radio("Mode d'affichage", ['Sombre 🌙', 'Clair ☀️'], index=0 if st.session_state.theme == 'Sombre 🌙' else 1)
    st.session_state.theme = selected_theme
    # Injection du CSS dynamique
    st.markdown(get_css(st.session_state.theme), unsafe_allow_html=True)
    
    st.divider()
    
    # --- FILTRES DONNEES ---
    st.markdown("###  Filtres Données")
    regions_df = session.sql("SELECT DISTINCT region FROM DB_ANYCOMPANY.ANALYTICS.ENRICHED_SALES ORDER BY 1").to_pandas()
    all_regions = regions_df['REGION'].tolist()
    
    selected_regions = st.multiselect("Périmètre Géographique", all_regions, default=all_regions)
    if not selected_regions: selected_regions = all_regions
    regions_sql = "'" + "','".join(selected_regions) + "'"

# -----------------------------------------------------------
# 4. EN-TÊTE & KPI
# -----------------------------------------------------------
st.title(" AnyCompany Food & Beverage")
st.markdown(f"**Vue Exécutive consolidée** | Période : 2023-2025 | Régions : {len(selected_regions)} actives")

kpi_df = session.sql(f"""
    SELECT 
        SUM(amount) as CA_TOTAL,
        COUNT(DISTINCT transaction_id) as NB_VENTES,
        AVG(amount) as PANIER_MOYEN
    FROM DB_ANYCOMPANY.ANALYTICS.ENRICHED_SALES
    WHERE region IN ({regions_sql})
""").to_pandas()

col1, col2, col3 = st.columns(3)
col1.metric("💰 Chiffre d'Affaires", f"${kpi_df['CA_TOTAL'][0]:,.0f}", "+4.2% vs N-1")
col2.metric("📦 Volume Ventes", f"{kpi_df['NB_VENTES'][0]:,.0f}")
col3.metric("💳 Panier Moyen", f"${kpi_df['PANIER_MOYEN'][0]:,.2f}")

st.markdown("---")

# -----------------------------------------------------------
# 5. CONTENU PRINCIPAL (4 ONGLETS)
# -----------------------------------------------------------
tab1, tab2, tab3, tab4 = st.tabs([" VENTES & MARKETING", " CLIENTS (IA)", " QUALITÉ", " OPÉRATIONS"])

# --- TAB 1 : VENTES, PROMO & MARKETING (Tout-en-un) ---
with tab1:
    st.subheader("Dynamique Commerciale")
    
    # 1. GRAPHIQUE TENDANCE (Sales Dashboard)
    sales_trend = session.sql(f"""
        SELECT mois, region, SUM(amount) as CA 
        FROM DB_ANYCOMPANY.ANALYTICS.ENRICHED_SALES 
        WHERE region IN ({regions_sql}) 
        GROUP BY mois, region ORDER BY mois
    """).to_pandas()

    chart_trend = alt.Chart(sales_trend).mark_area(opacity=0.7).encode(
        x=alt.X('MOIS:O', title=None),
        y=alt.Y('CA', title="CA ($)"),
        color=alt.Color('REGION', scale=alt.Scale(scheme='dark2' if 'Sombre' in st.session_state.theme else 'tableau10')),
        tooltip=['REGION', 'MOIS', 'CA']
    ).properties(height=300, title="Évolution du CA par Région")
    st.altair_chart(chart_trend, use_container_width=True)

    st.divider()
    col_kpi_1, col_kpi_2 = st.columns(2)

    # 2. ANALYSE PROMOTIONS (Promotion Analysis)
    with col_kpi_1:
        st.markdown("####  Impact Promotions")
        promo_df = session.sql(f"""
            SELECT is_promotion_active, AVG(amount) as PANIER_MOYEN
            FROM DB_ANYCOMPANY.ANALYTICS.ENRICHED_SALES
            WHERE region IN ({regions_sql})
            GROUP BY 1
        """).to_pandas()
        promo_df['Type'] = promo_df['IS_PROMOTION_ACTIVE'].map({True: 'Avec Promo', False: 'Standard'})
        
        bar_promo = alt.Chart(promo_df).mark_bar().encode(
            x=alt.X('Type:N', title=None),
            y=alt.Y('PANIER_MOYEN:Q', title="Panier Moyen ($)"),
            color=alt.Color('Type', scale=alt.Scale(range=['#3b82f6', '#FF4B4B'])),
            tooltip=['Type', 'PANIER_MOYEN']
        ).properties(height=250)
        st.altair_chart(bar_promo, use_container_width=True)

    # 3. ANALYSE ROI MARKETING (Marketing ROI)
    with col_kpi_2:
        st.markdown("####  Performance Campagnes")
        marketing_df = session.sql(f"""
            SELECT campaign_type, SUM(amount) as CA_GENERE
            FROM DB_ANYCOMPANY.ANALYTICS.ENRICHED_SALES
            WHERE region IN ({regions_sql}) AND is_marketing_active = TRUE
            GROUP BY 1
        """).to_pandas()
        
        bar_marketing = alt.Chart(marketing_df).mark_bar().encode(
            x=alt.X('CA_GENERE:Q', title="CA Généré ($)"),
            y=alt.Y('CAMPAIGN_TYPE:N', sort='-x', title=None),
            color=alt.Color('CAMPAIGN_TYPE', legend=None),
            tooltip=['CAMPAIGN_TYPE', 'CA_GENERE']
        ).properties(height=250)
        st.altair_chart(bar_marketing, use_container_width=True)

    with st.expander("🔍 Voir les données brutes"):
        st.dataframe(sales_trend, use_container_width=True)

# --- TAB 2 : CLIENTS (INTEGRATION IA AVEC FALLBACK) ---
with tab2:
    col_g, col_d = st.columns([1, 1])
    
    with col_g:
        try:
            st.subheader("Segmentation IA (K-Means)")
            # On essaie de lire la table ML
            ml_df = session.table("DB_ANYCOMPANY.ANALYTICS.CUSTOMER_CLUSTERS_ML").to_pandas()
            st.success("✅ Modèle IA chargé avec succès.")
            
            stats = ml_df.groupby('CLUSTER_NAME')['MONETARY'].count().reset_index()
            donut = alt.Chart(stats).mark_arc(innerRadius=60).encode(
                theta="MONETARY", 
                color=alt.Color("CLUSTER_NAME", scale=alt.Scale(scheme='turbo')),
                order=alt.Order("MONETARY", sort="descending"), 
                tooltip=["CLUSTER_NAME", "MONETARY"]
            )
            st.altair_chart(donut, use_container_width=True)
            data_source = ml_df 
            
        except Exception:
            # Fallback RFM si pas d'IA
            st.subheader("Segmentation RFM (Règles)")
            st.info("⚠️ Modèle IA non détecté. Affichage mode standard.")
            
            rfm_df = session.sql("SELECT CUSTOMER_SEGMENT, COUNT(*) as NB FROM DB_ANYCOMPANY.ANALYTICS.CUSTOMER_SEGMENTATION_RFM GROUP BY 1").to_pandas()
            donut = alt.Chart(rfm_df).mark_arc(innerRadius=60).encode(
                theta="NB", 
                color=alt.Color("CUSTOMER_SEGMENT", scale=alt.Scale(scheme='plasma')),
                order=alt.Order("NB", sort="descending"), 
                tooltip=["CUSTOMER_SEGMENT", "NB"]
            )
            st.altair_chart(donut, use_container_width=True)
            data_source = rfm_df

    with col_d:
        st.subheader("Détails des Segments")
        st.dataframe(data_source.head(50), use_container_width=True, hide_index=True)

# --- TAB 3 : QUALITÉ ---
with tab3:
    st.subheader("Produits à surveiller")
    reviews_df = session.sql("""
        SELECT PRODUCT_CATEGORY, ROUND(AVG(RATING), 2) as NOTE_MOYENNE, COUNT(*) as NB_AVIS
        FROM DB_ANYCOMPANY.SILVER.PRODUCT_REVIEWS_CLEAN GROUP BY 1 ORDER BY 2 ASC LIMIT 10
    """).to_pandas()
    
    st.dataframe(
        reviews_df,
        column_config={"NOTE_MOYENNE": st.column_config.ProgressColumn("Note", format="%.2f", min_value=0, max_value=5)},
        use_container_width=True, hide_index=True
    )
    
    with st.expander("🔍 Voir tous les avis"):
        raw_reviews = session.sql("SELECT * FROM DB_ANYCOMPANY.SILVER.PRODUCT_REVIEWS_CLEAN LIMIT 100").to_pandas()
        st.dataframe(raw_reviews, use_container_width=True)

# --- TAB 4 : OPÉRATIONS ---
with tab4:
    col_ops_1, col_ops_2 = st.columns(2)
    
    with col_ops_1:
        st.subheader(" Retards de Livraison")
        shipping_df = session.sql("""
            SELECT shipping_method, ROUND((SUM(CASE WHEN ship_date > estimated_delivery THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) as TAUX_RETARD
            FROM DB_ANYCOMPANY.SILVER.LOGISTICS_AND_SHIPPING_CLEAN GROUP BY 1
        """).to_pandas()
        
        bar_ship = alt.Chart(shipping_df).mark_bar(color='#FF4B4B').encode(
            x='TAUX_RETARD:Q', y='SHIPPING_METHOD:N', tooltip=['SHIPPING_METHOD', 'TAUX_RETARD']
        ).properties(title="Taux de retard par méthode (%)")
        st.altair_chart(bar_ship, use_container_width=True)
        
    with col_ops_2:
        st.subheader(" Risques de Rupture (Stock)")
        stock_df = session.sql("""
            SELECT product_category, SUM(current_stock) - SUM(reorder_point) as MARGE_SECURITE
            FROM DB_ANYCOMPANY.SILVER.INVENTORY_CLEAN GROUP BY 1 HAVING MARGE_SECURITE < 0 ORDER BY MARGE_SECURITE ASC LIMIT 5
        """).to_pandas()
        
        bar_stock = alt.Chart(stock_df).mark_bar(color='#FFA500').encode(
            x='MARGE_SECURITE:Q', y='PRODUCT_CATEGORY:N', tooltip=['PRODUCT_CATEGORY', 'MARGE_SECURITE']
        ).properties(title="Marge de Sécurité Négative (Unités)")
        st.altair_chart(bar_stock, use_container_width=True)
    
    with st.expander(" Données Opérationnelles Brutes"):
        st.write("Détail des stocks :")
        st.dataframe(stock_df, use_container_width=True)