<#
.SYNOPSIS
    Déploiement automatisé de bout en bout de la base Laplace Immo (PostgreSQL).
.DESCRIPTION
    Exécute dans l'ordre les étapes 00 à 05 :
      00 - Création de la base PostgreSQL (si absente)
      01 - Création des 4 tables 3NF, contraintes et index
      02 - Exécution optionnelle du pipeline ETL Python (-RunEtl)
      03 - Import des 4 CSV normalisés via \copy
      04 - Contrôle volumétrique et audit d'intégrité référentielle
      05 - Exécution optionnelle des 12 requêtes d'analyse (-RunAnalyses)
.EXAMPLE
    .\scripts\deploy_postgres.ps1
    .\scripts\deploy_postgres.ps1 -RunEtl -RunAnalyses -PgUser postgres -PgHost localhost
#>

[CmdletBinding()]
param(
    [string]$PgHost = $(if ($env:PGHOST) { $env:PGHOST } else { "localhost" }),
    [int]$PgPort = $(if ($env:PGPORT) { [int]$env:PGPORT } else { 5432 }),
    [string]$PgUser = $(if ($env:PGUSER) { $env:PGUSER } else { "postgres" }),
    [string]$PgDb = $(if ($env:PGDATABASE) { $env:PGDATABASE } else { "laplace_immo" }),
    [switch]$RunEtl,
    [switch]$RunAnalyses
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot

if (-not (Get-Command psql -ErrorAction SilentlyContinue)) {
    throw "L'outil CLI 'psql' est introuvable dans le PATH. Installez PostgreSQL ou ajoutez son dossier bin au PATH."
}

Push-Location $RepoRoot
try {
    Write-Host "=== [00] Vérification / Création de la base '$PgDb' ===" -ForegroundColor Cyan
    $dbExists = psql -h $PgHost -p $PgPort -U $PgUser -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname = '$PgDb';"
    if ($dbExists -ne "1") {
        psql -h $PgHost -p $PgPort -U $PgUser -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE $PgDb WITH ENCODING 'UTF8';"
    } else {
        Write-Host "Base '$PgDb' déjà existante — étape ignorée." -ForegroundColor Yellow
    }

    Write-Host "=== [01] Création du schéma relationnel 3NF ===" -ForegroundColor Cyan
    psql -h $PgHost -p $PgPort -U $PgUser -d $PgDb -v ON_ERROR_STOP=1 -f "scripts/01_creation_tables_postgres.sql"

    if ($RunEtl) {
        Write-Host "=== [02] Exécution du pipeline ETL Python (Excel -> CSV) ===" -ForegroundColor Cyan
        $pythonExe = if (Test-Path ".venv\Scripts\python.exe") { ".venv\Scripts\python.exe" } else { "python" }
        & $pythonExe "scripts/02_etl_excel_to_csv.py"
        if ($LASTEXITCODE -ne 0) { throw "Échec du pipeline ETL Python." }
    } else {
        Write-Host "=== [02] ETL ignoré (utilisation des CSV prêts dans data/processed/) ===" -ForegroundColor DarkGray
    }

    Write-Host "=== [03] Import des CSV dans PostgreSQL ===" -ForegroundColor Cyan
    psql -h $PgHost -p $PgPort -U $PgUser -d $PgDb -f "scripts/03_import_donnees_postgres.sql"

    Write-Host "=== [04] Vérification volumétrique & intégrité ===" -ForegroundColor Cyan
    psql -h $PgHost -p $PgPort -U $PgUser -d $PgDb -v ON_ERROR_STOP=1 -f "scripts/04_verification_integrite_donnees.sql"

    if ($RunAnalyses) {
        Write-Host "=== [05] Exécution des 12 requêtes métier ===" -ForegroundColor Cyan
        psql -h $PgHost -p $PgPort -U $PgUser -d $PgDb -f "scripts/05_execution_toutes_analyses.sql"
    }

    Write-Host "`nDéploiement terminé avec succès !" -ForegroundColor Green
}
finally {
    Pop-Location
}

