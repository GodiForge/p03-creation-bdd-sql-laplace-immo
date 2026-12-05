# -*- coding: utf-8 -*-
"""Étape 2 : Pipeline ETL Excel -> CSV normalisés (modèle 3NF Laplace Immo).

Lit les trois fichiers sources Open Data depuis ``data/raw/``, applique les
règles de nettoyage, de typage, de normalisation 3NF et de minimisation RGPD
(exclusion de toute donnée nominative telle que ``Nom de l'acquereur``),
contrôle l'intégrité référentielle en mémoire, puis exporte les 4 tables CSV
normalisées dans ``data/processed/`` prêtes pour l'import PostgreSQL.
"""

import argparse
import sys
import unicodedata
from pathlib import Path

import numpy as np
import pandas as pd

if sys.platform.startswith("win"):
    sys.stdout.reconfigure(encoding="utf-8")

PROJECT_ROOT = Path(__file__).resolve().parent.parent
RAW_DIR = PROJECT_ROOT / "data" / "raw"
OUTPUT_DIR = PROJECT_ROOT / "data" / "processed"

FORBIDDEN_RGPD_COLUMNS = {
    "nom de l'acquereur",
    "nom_acquereur",
    "acquereur",
    "vendeur",
    "telephone",
    "email",
}


def normalize_text(value: str) -> str:
    """Supprime les accents et met en minuscules pour une recherche robuste multi-OS."""
    decomposed = unicodedata.normalize("NFKD", value)
    return "".join(ch for ch in decomposed if not unicodedata.combining(ch)).lower()


def find_excel_file(keyword: str) -> Path:
    """Localise un fichier .xlsx contenant ``keyword`` dans ``data/raw/``."""
    normalized_kw = normalize_text(keyword)
    search_dir = RAW_DIR if RAW_DIR.exists() else PROJECT_ROOT
    matches = [
        p
        for p in sorted(search_dir.rglob("*.xlsx"))
        if normalized_kw in normalize_text(p.name)
    ]
    if not matches:
        raise FileNotFoundError(
            f"❌ Fichier introuvable contenant '{keyword}' dans {search_dir}."
        )
    return matches[0]


def build_regions(df_ref_geo: pd.DataFrame) -> pd.DataFrame:
    """Construit la table normalisée REGIONS à partir du référentiel géographique."""
    df_regions = df_ref_geo[["reg_code", "regrgp_nom", "reg_nom"]].copy()
    df_regions.rename(
        columns={
            "reg_code": "id_region",
            "regrgp_nom": "nom_groupe_region",
            "reg_nom": "nom_region",
        },
        inplace=True,
    )
    df_regions.dropna(subset=["id_region"], inplace=True)
    df_regions.drop_duplicates(subset=["id_region"], inplace=True)
    df_regions.sort_values(by="id_region", inplace=True)
    return df_regions


def build_communes(df_pop: pd.DataFrame) -> pd.DataFrame:
    """Construit la table normalisée COMMUNES (préservation des zéros initiaux)."""
    df_communes = df_pop.copy()
    df_communes["CODDEP"] = df_communes["CODDEP"].str.strip().str.zfill(2)
    df_communes["CODCOM"] = df_communes["CODCOM"].str.strip().str.zfill(3)
    df_communes["id_codedep_codecommune"] = df_communes["CODDEP"] + df_communes["CODCOM"]

    df_communes.rename(
        columns={
            "CODDEP": "code_departement",
            "CODCOM": "code_commune",
            "COM": "nom_commune",
            "PTOT": "population_totale",
            "CODREG": "id_region",
        },
        inplace=True,
    )
    df_communes.dropna(subset=["id_codedep_codecommune", "id_region"], inplace=True)
    df_communes.drop_duplicates(subset=["id_codedep_codecommune"], inplace=True)

    return df_communes[
        [
            "id_codedep_codecommune",
            "code_departement",
            "code_commune",
            "nom_commune",
            "population_totale",
            "id_region",
        ]
    ]


def parse_dates_robust(raw_dates: pd.Series) -> pd.Series:
    """Parse des dates au format ISO (AAAA-MM-JJ) ou français (JJ/MM/AAAA) sans avertissement."""
    cleaned = raw_dates.astype(str).str.strip().str.replace(" 00:00:00", "", regex=False)
    parsed = pd.to_datetime(cleaned, format="%Y-%m-%d", errors="coerce")

    missing = parsed.isna()
    if missing.any():
        parsed.loc[missing] = pd.to_datetime(
            cleaned[missing], format="%d/%m/%Y", errors="coerce"
        )

    still_missing = parsed.isna()
    if still_missing.any():
        parsed.loc[still_missing] = pd.to_datetime(
            cleaned[still_missing], dayfirst=True, errors="coerce"
        )

    return parsed


def build_biens_and_ventes(df_dvf: pd.DataFrame) -> tuple[pd.DataFrame, pd.DataFrame]:
    """Construit les tables BIENS et VENTES avec minimisation RGPD et parsing de dates."""
    df_immo = df_dvf[df_dvf["Type local"].isin(["Appartement", "Maison"])].copy()

    # Clé étrangère commune avec préservation des zéros initiaux (ex: 01 + 001 -> 01001)
    df_immo["Code departement"] = (
        df_immo["Code departement"].fillna("").str.strip().str.zfill(2)
    )
    df_immo["Code commune"] = (
        df_immo["Code commune"].fillna("").str.strip().str.zfill(3)
    )
    df_immo["id_codedep_codecommune"] = (
        df_immo["Code departement"] + df_immo["Code commune"]
    )

    # Nettoyage minimal des champs textuels d'adresse pour éviter d'écrire "nan"
    for col in ["No voie", "B/T/Q", "Type de voie", "Voie"]:
        df_immo[col] = (
            df_immo[col].fillna("").astype(str).str.replace(r"^nan$", "", regex=True)
        )

    # Identifiants séquentiels uniques
    df_immo["id_bien"] = np.arange(1, len(df_immo) + 1)
    df_immo["id_vente"] = np.arange(1, len(df_immo) + 1)

    df_biens = df_immo[
        [
            "id_bien",
            "id_codedep_codecommune",
            "No voie",
            "B/T/Q",
            "Type de voie",
            "Voie",
            "Nombre pieces principales",
            "Surface Carrez du 1er lot",
            "Surface reelle bati",
            "Type local",
        ]
    ].copy()
    df_biens.rename(
        columns={
            "No voie": "no_voie",
            "B/T/Q": "btq",
            "Type de voie": "type_de_voie",
            "Voie": "voie",
            "Nombre pieces principales": "total_piece",
            "Surface Carrez du 1er lot": "surface_carrez",
            "Surface reelle bati": "surface_local",
            "Type local": "type_local",
        },
        inplace=True,
    )

    df_ventes = df_immo[
        ["id_vente", "id_bien", "Date mutation", "Valeur fonciere"]
    ].copy()
    df_ventes.rename(
        columns={"Date mutation": "date", "Valeur fonciere": "valeur_fonciere"},
        inplace=True,
    )

    # Filtrage des transactions sans valeur foncière
    print("🧹 Filtrage des ventes sans montant...")
    df_ventes.dropna(subset=["valeur_fonciere"], inplace=True)

    # Parsing multi-format des dates
    print("📅 Nettoyage et conversion des dates...")
    parsed_dates = parse_dates_robust(df_ventes["date"])
    lignes_vides = parsed_dates.isna()
    if lignes_vides.any():
        exemples_erreurs = df_ventes.loc[lignes_vides, "date"].astype(str).unique()[:10]
        print(
            f"\n⚠️ DÉTECTEUR : {lignes_vides.sum()} dates sont vides ou illisibles "
            f"dans le fichier source ! Exemples : {exemples_erreurs}\n"
        )

    print("🧹 Filtrage des ventes sans date valide...")
    df_ventes["date"] = parsed_dates
    df_ventes.dropna(subset=["date"], inplace=True)
    df_ventes["date"] = df_ventes["date"].dt.strftime("%Y-%m-%d")

    return df_biens, df_ventes


def verify_integrity(
    df_regions: pd.DataFrame,
    df_communes: pd.DataFrame,
    df_biens: pd.DataFrame,
    df_ventes: pd.DataFrame,
) -> None:
    """Vérifie l'unicité des PK, l'intégrité référentielle et la conformité RGPD avant export."""
    assert df_regions["id_region"].is_unique, "Doublon PK détecté dans regions."
    assert df_communes["id_codedep_codecommune"].is_unique, "Doublon PK détecté dans communes."
    assert df_biens["id_bien"].is_unique, "Doublon PK détecté dans biens."
    assert df_ventes["id_vente"].is_unique, "Doublon PK détecté dans ventes."

    orphan_communes = set(df_communes["id_region"]) - set(df_regions["id_region"])
    orphan_biens = set(df_biens["id_codedep_codecommune"]) - set(df_communes["id_codedep_codecommune"])
    orphan_ventes = set(df_ventes["id_bien"]) - set(df_biens["id_bien"])

    assert not orphan_communes, f"Communes orphelines détectées : {len(orphan_communes)}"
    assert not orphan_biens, f"Biens orphelins détectés : {len(orphan_biens)}"
    assert not orphan_ventes, f"Ventes orphelines détectées : {len(orphan_ventes)}"

    for name, df in [
        ("regions", df_regions),
        ("communes", df_communes),
        ("biens", df_biens),
        ("ventes", df_ventes),
    ]:
        cols_norm = {normalize_text(c) for c in df.columns}
        leaked = cols_norm & FORBIDDEN_RGPD_COLUMNS
        assert not leaked, f"Violation RGPD dans {name} : {leaked}"


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Pipeline ETL Excel -> CSV normalisés 3NF (Laplace Immo)."
    )
    parser.add_argument(
        "--no-bom",
        action="store_true",
        help="Exporte les CSV en UTF-8 sans BOM (par défaut : utf-8-sig compatible Excel/DBeaver).",
    )
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    csv_encoding = "utf-8" if args.no_bom else "utf-8-sig"

    print("🚀 Démarrage du pipeline ETL Laplace Immo...")
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    path_ref_geo = find_excel_file("referentiel-geographique")
    path_pop = find_excel_file("donnees_communes")
    path_dvf = find_excel_file("valeurs-foncieres")

    print("📥 Chargement des fichiers Excel en mémoire (Mode Texte Pur)...")
    df_ref_geo = pd.read_excel(path_ref_geo, dtype=str)
    df_pop = pd.read_excel(path_pop, dtype=str)
    df_dvf = pd.read_excel(path_dvf, dtype=str)

    print("⚙️ Transformation des 4 tables normalisées...")
    df_regions = build_regions(df_ref_geo)
    df_communes = build_communes(df_pop)
    df_biens, df_ventes = build_biens_and_ventes(df_dvf)

    print("🛡️ Contrôle d'intégrité référentielle et conformité RGPD...")
    verify_integrity(df_regions, df_communes, df_biens, df_ventes)

    print(f"💾 Exportation des CSV ({csv_encoding})...")
    df_regions.to_csv(OUTPUT_DIR / "regions.csv", index=False, encoding=csv_encoding)
    df_communes.to_csv(OUTPUT_DIR / "communes.csv", index=False, encoding=csv_encoding)
    df_biens.to_csv(OUTPUT_DIR / "biens.csv", index=False, encoding=csv_encoding)
    df_ventes.to_csv(OUTPUT_DIR / "ventes.csv", index=False, encoding=csv_encoding)

    print("\n✅ PIPELINE TERMINÉ AVEC SUCCÈS !")
    print("-" * 65)
    print(f"📊 Table REGIONS  : {len(df_regions):>6} lignes -> {OUTPUT_DIR / 'regions.csv'}")
    print(f"📊 Table COMMUNES : {len(df_communes):>6} lignes -> {OUTPUT_DIR / 'communes.csv'}")
    print(f"📊 Table BIENS    : {len(df_biens):>6} lignes -> {OUTPUT_DIR / 'biens.csv'}")
    print(f"📊 Table VENTES   : {len(df_ventes):>6} lignes -> {OUTPUT_DIR / 'ventes.csv'}")
    print("-" * 65)


if __name__ == "__main__":
    main()
