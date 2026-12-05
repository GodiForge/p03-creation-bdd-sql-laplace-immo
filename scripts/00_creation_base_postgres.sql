-- ============================================================================
-- ÉTAPE 0 : CRÉATION DE LA BASE DE DONNÉES POSTGRESQL (LAPLACE IMMO)
-- À exécuter en étant connecté à la base de maintenance `postgres` :
--   psql -U postgres -d postgres -f scripts/00_creation_base_postgres.sql
--
-- Alternative DBeaver :
--   Clic droit sur "Bases de données" -> Créer -> Base de données -> laplace_immo (UTF8)
-- ============================================================================

CREATE DATABASE laplace_immo
    WITH
    ENCODING = 'UTF8';

