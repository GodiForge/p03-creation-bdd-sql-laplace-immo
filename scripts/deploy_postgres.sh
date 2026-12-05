#!/usr/bin/env bash
# ============================================================================
# Déploiement automatisé de bout en bout de la base Laplace Immo (PostgreSQL).
# Usage :
#   ./scripts/deploy_postgres.sh [--run-etl] [--run-analyses]
# Variables d'environnement optionnelles : PGHOST, PGPORT, PGUSER, PGDATABASE
# ============================================================================
set -euo pipefail

PGHOST="${PGHOST:-localhost}"
PGPORT="${PGPORT:-5432}"
PGUSER="${PGUSER:-postgres}"
PGDATABASE="${PGDATABASE:-laplace_immo}"

RUN_ETL=false
RUN_ANALYSES=false

for arg in "$@"; do
    case "$arg" in
        --run-etl) RUN_ETL=true ;;
        --run-analyses) RUN_ANALYSES=true ;;
        *)
            echo "Option inconnue : $arg" >&2
            echo "Usage : $0 [--run-etl] [--run-analyses]" >&2
            exit 1
            ;;
    esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_ROOT"

if ! command -v psql >/dev/null 2>&1; then
    echo "Erreur : 'psql' est introuvable dans le PATH." >&2
    exit 1
fi

echo "=== [00] Vérification / Création de la base '$PGDATABASE' ==="
DB_EXISTS=$(psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname = '$PGDATABASE';")
if [ "$DB_EXISTS" != "1" ]; then
    psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE \"$PGDATABASE\" WITH ENCODING 'UTF8';"
else
    echo "Base '$PGDATABASE' déjà existante — étape ignorée."
fi

echo "=== [01] Création du schéma relationnel 3NF ==="
psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -v ON_ERROR_STOP=1 -f "scripts/01_creation_tables_postgres.sql"

if [ "$RUN_ETL" = true ]; then
    echo "=== [02] Exécution du pipeline ETL Python (Excel -> CSV) ==="
    if [ -x ".venv/bin/python" ]; then
        .venv/bin/python "scripts/02_etl_excel_to_csv.py"
    else
        python3 "scripts/02_etl_excel_to_csv.py"
    fi
else
    echo "=== [02] ETL ignoré (utilisation des CSV prêts dans data/processed/) ==="
fi

echo "=== [03] Import des CSV dans PostgreSQL ==="
psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -f "scripts/03_import_donnees_postgres.sql"

echo "=== [04] Vérification volumétrique & intégrité ==="
psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -v ON_ERROR_STOP=1 -f "scripts/04_verification_integrite_donnees.sql"

if [ "$RUN_ANALYSES" = true ]; then
    echo "=== [05] Exécution des 12 requêtes métier ==="
    psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -f "scripts/05_execution_toutes_analyses.sql"
fi

echo "Déploiement terminé avec succès !"

