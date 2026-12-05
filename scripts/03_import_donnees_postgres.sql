-- ============================================================================
-- ÉTAPE 3 : IMPORT DES DONNÉES CSV DANS POSTGRESQL (VIA PSQL)
-- À exécuter impérativement depuis la racine du dépôt :
--   psql -U postgres -d laplace_immo -f scripts/03_import_donnees_postgres.sql
--
-- Alternative graphique : import manuel dans DBeaver ("Transfert de données")
-- en respectant strictement l'ordre des dépendances (PK -> FK) :
--   1. regions -> 2. communes -> 3. biens -> 4. ventes
-- ============================================================================

\set ON_ERROR_STOP on
\timing on

\echo '==> [1/4] Chargement de la table regions...'
\copy regions (id_region, nom_groupe_region, nom_region) FROM 'data/processed/regions.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

\echo '==> [2/4] Chargement de la table communes...'
\copy communes (id_codedep_codecommune, code_departement, code_commune, nom_commune, population_totale, id_region) FROM 'data/processed/communes.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

\echo '==> [3/4] Chargement de la table biens...'
\copy biens (id_bien, id_codedep_codecommune, no_voie, btq, type_de_voie, voie, total_piece, surface_carrez, surface_local, type_local) FROM 'data/processed/biens.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

\echo '==> [4/4] Chargement de la table ventes...'
\copy ventes (id_vente, id_bien, date, valeur_fonciere) FROM 'data/processed/ventes.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

\echo '==> Mise à jour des statistiques optimiseur PostgreSQL (ANALYZE)...'
ANALYZE regions;
ANALYZE communes;
ANALYZE biens;
ANALYZE ventes;
