
import streamlit as st
import pandas as pd
import plotly.express as px
import sys
from pathlib import Path

# Chemin du projet
BASE_DIR = Path(__file__).resolve().parent
sys.path.insert(0, str(BASE_DIR / "python"))

from connection import get_connection

# Configuration de la page
st.set_page_config(
    page_title="Oracle Multitenant - Manufacturing",
    page_icon="🏭",
    layout="wide"
)

# Applications et tables
applications = {
    "HR": {
        "pdb": "PDB_HR",
        "name": "Ressources humaines",
        "tables": ["DEPARTMENTS", "EMPLOYEES"]
    },
    "PROD": {
        "pdb": "PDB_PROD",
        "name": "Production",
        "tables": ["MACHINES", "PRODUCTION_ORDERS"]
    },
    "STOCK": {
        "pdb": "PDB_STOCK",
        "name": "Stock",
        "tables": ["SUPPLIERS", "PRODUCTS"]
    }
}

# Menu latéral
st.sidebar.title("🏭 Manufacturing")

page = st.sidebar.radio(
    "Navigation",
    [
        "Vue globale",
        "Ressources humaines",
        "Production",
        "Stock",
        "Validation de migration"
    ]
)

st.sidebar.markdown("---")
st.sidebar.info(
    "Oracle 19c\n\n"
    "CDB : ORCL\n\n"
    "Port : 1522\n\n"
    "Architecture : Multitenant"
)

st.sidebar.button("🔄 Actualiser les données")

# Récupération des données Oracle
def collect_data():
    rows = []
    connections = []

    for app, config in applications.items():
        try:
            with get_connection(app, target=True) as conn:
                with conn.cursor() as cursor:

                    cursor.execute(
                        "SELECT SYS_CONTEXT("
                        "'USERENV', 'CON_NAME') FROM DUAL"
                    )
                    pdb_name = cursor.fetchone()[0]

                    connections.append({
                        "Application": app,
                        "PDB": pdb_name,
                        "Statut": "Connected"
                    })

                    for table in config["tables"]:
                        try:
                            cursor.execute(
                                f"SELECT COUNT(*) FROM {table}"
                            )
                            count = cursor.fetchone()[0]

                            rows.append({
                                "Application": config["name"],
                                "PDB": pdb_name,
                                "Table": table,
                                "Lignes": count
                            })
                        except Exception as e:
                            st.warning(f"{table} : {e}")

        except Exception as e:
            connections.append({
                "Application": app,
                "PDB": config["pdb"],
                "Statut": "Disconnected"
            })
            st.warning(f"Connexion {app} : {e}")

    return (
        pd.DataFrame(
            rows,
            columns=["Application", "PDB", "Table", "Lignes"]
        ),
        pd.DataFrame(connections)
    )


df, connections = collect_data()

# PAGE 1 : Vue globale
if page == "Vue globale":

    st.title("🏭 Oracle Multitenant — Manufacturing")
    st.caption(
        "Modernisation et consolidation des bases Oracle"
    )

    connected = (
        connections["Statut"] == "Connected"
    ).sum()

    col1, col2, col3, col4 = st.columns(4)

    col1.metric("PDB applicatives", len(applications))
    col2.metric("Tables accessibles", len(df))
    col3.metric("Lignes accessibles", int(df["Lignes"].sum()))
    col4.metric("Connexions actives", f"{connected}/3")

    st.divider()

    if not df.empty:

        left, right = st.columns(2)

        with left:
            st.subheader("Répartition des données")

            summary = df.groupby(
                "Application", as_index=False
            )["Lignes"].sum()

            fig = px.bar(
                summary,
                x="Application",
                y="Lignes",
                color="Application",
                text="Lignes"
            )

            st.plotly_chart(fig, use_container_width=True)

        with right:
            st.subheader("Distribution des données")

            fig = px.pie(
                summary,
                names="Application",
                values="Lignes",
                hole=0.45
            )

            st.plotly_chart(fig, use_container_width=True)

    st.subheader("État des connexions Oracle")

    for _, row in connections.iterrows():

        if row["Statut"] == "Connected":
            st.success(f"{row['PDB']} — Connected")
        else:
            st.error(f"{row['PDB']} — Disconnected")

    st.subheader("Inventaire des tables")

    st.dataframe(
        df,
        use_container_width=True,
        hide_index=True
    )

# PAGES DES APPLICATIONS
elif page in ["Ressources humaines", "Production", "Stock"]:

    st.title(page)

    filtered = df[df["Application"] == page]

    col1, col2 = st.columns(2)

    col1.metric("Tables accessibles", len(filtered))
    col2.metric("Nombre de lignes", int(filtered["Lignes"].sum()))

    if not filtered.empty:

        st.subheader("Tables de l'application")

        st.dataframe(
            filtered,
            use_container_width=True,
            hide_index=True
        )

        fig = px.bar(
            filtered,
            x="Table",
            y="Lignes",
            color="Table",
            text="Lignes"
        )

        st.plotly_chart(fig, use_container_width=True)

        # Consultation des données
        st.subheader("Consulter les données")

        table = st.selectbox(
            "Sélectionner une table",
            filtered["Table"].tolist()
        )

        app = next(
            key for key, value in applications.items()
            if value["name"] == page
        )

        limit = st.slider(
            "Nombre maximum de lignes",
            10, 100, 20
        )

        try:
            with get_connection(app, target=True) as conn:
                with conn.cursor() as cursor:

                    cursor.execute(
                        f"SELECT * FROM {table} "
                        f"FETCH FIRST {limit} ROWS ONLY"
                    )

                    columns = [
                        col[0] for col in cursor.description
                    ]

                    data = pd.DataFrame(
                        cursor.fetchall(),
                        columns=columns
                    )

                    st.dataframe(
                        data,
                        use_container_width=True,
                        hide_index=True
                    )

        except Exception as e:
            st.error(str(e))

    else:
        st.warning("Aucune donnée accessible.")

# PAGE VALIDATION
elif page == "Validation de migration":

    st.title("Validation de la migration")

    report = BASE_DIR / "reports" / "validation_report.csv"

    if report.exists():

        validation = pd.read_csv(report)

        passed = (
            validation["status"] == "PASS"
        ).sum()

        failed = (
            validation["status"] == "FAIL"
        ).sum()

        col1, col2, col3 = st.columns(3)

        col1.metric("Tables testées", len(validation))
        col2.metric("Tests réussis", int(passed))
        col3.metric("Tests échoués", int(failed))

        st.dataframe(
            validation,
            use_container_width=True,
            hide_index=True
        )

        if (
            len(validation) == 6
            and passed == len(validation)
        ):
            st.success(
                "Migration validée : les six tables "
                "sont conformes au rapport."
            )
        else:
            st.warning(
                "La validation est incomplète "
                "ou contient des anomalies."
            )

        st.download_button(
            "📥 Télécharger le rapport CSV",
            data=report.read_bytes(),
            file_name="validation_report.csv",
            mime="text/csv"
        )

    else:
        st.warning(
            "Exécutez d'abord python/validate_data.py"
        )

st.divider()

st.caption(
    "Projet 18 | Oracle Database Multitenant | "
    "Manufacturing Case Study"
)
