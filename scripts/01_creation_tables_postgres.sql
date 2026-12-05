-- ============================================================================
-- ÉTAPE 1 : CRÉATION DU SCHÉMA RELATIONNEL 3NF (POSTGRESQL)
-- Projet : Laplace Immo - Centralisation des transactions immobilières (S1 2020)
-- Base cible : laplace_immo (schéma public)
-- Commande : psql -U postgres -d laplace_immo -f scripts/01_creation_tables_postgres.sql
-- ============================================================================

-- Suppression préalable dans l'ordre inverse des dépendances (FK -> PK)
DROP TABLE IF EXISTS ventes;
DROP TABLE IF EXISTS biens;
DROP TABLE IF EXISTS communes;
DROP TABLE IF EXISTS regions;

-- 1. Table REGIONS (Référentiel administratif des régions)
CREATE TABLE regions (
    id_region VARCHAR(2) NOT NULL,
    nom_groupe_region VARCHAR(50),
    nom_region VARCHAR(100) NOT NULL,
    CONSTRAINT pk_regions PRIMARY KEY (id_region)
);

-- 2. Table COMMUNES (Référentiel INSEE des communes et populations)
CREATE TABLE communes (
    id_codedep_codecommune VARCHAR(6) NOT NULL,
    code_departement VARCHAR(3) NOT NULL,
    code_commune VARCHAR(3) NOT NULL,
    nom_commune VARCHAR(100) NOT NULL,
    population_totale INTEGER,
    id_region VARCHAR(2) NOT NULL,
    CONSTRAINT pk_communes PRIMARY KEY (id_codedep_codecommune),
    CONSTRAINT fk_communes_region FOREIGN KEY (id_region) REFERENCES regions(id_region),
    CONSTRAINT chk_communes_population CHECK (population_totale IS NULL OR population_totale >= 0)
);

-- 3. Table BIENS (Caractéristiques des logements : Appartements & Maisons)
CREATE TABLE biens (
    id_bien INTEGER NOT NULL,
    id_codedep_codecommune VARCHAR(6) NOT NULL,
    no_voie INTEGER,
    btq VARCHAR(5),
    type_de_voie VARCHAR(20),
    voie VARCHAR(100),
    total_piece INTEGER,
    surface_carrez NUMERIC(6,2),
    surface_local INTEGER,
    type_local VARCHAR(50) NOT NULL,
    CONSTRAINT pk_biens PRIMARY KEY (id_bien),
    CONSTRAINT fk_biens_commune FOREIGN KEY (id_codedep_codecommune) REFERENCES communes(id_codedep_codecommune),
    CONSTRAINT chk_biens_no_voie CHECK (no_voie IS NULL OR no_voie > 0),
    CONSTRAINT chk_biens_total_piece CHECK (total_piece IS NULL OR total_piece >= 0),
    CONSTRAINT chk_biens_surface_carrez CHECK (surface_carrez IS NULL OR surface_carrez > 0),
    CONSTRAINT chk_biens_surface_local CHECK (surface_local IS NULL OR surface_local > 0),
    CONSTRAINT chk_biens_type_local CHECK (type_local IN ('Appartement', 'Maison'))
);

-- 4. Table VENTES (Historique des mutations immobilières - S1 2020)
CREATE TABLE ventes (
    id_vente INTEGER NOT NULL,
    id_bien INTEGER NOT NULL,
    date DATE NOT NULL,
    valeur_fonciere NUMERIC(12,2) NOT NULL,
    CONSTRAINT pk_ventes PRIMARY KEY (id_vente),
    CONSTRAINT fk_ventes_bien FOREIGN KEY (id_bien) REFERENCES biens(id_bien),
    CONSTRAINT chk_ventes_valeur_fonciere CHECK (valeur_fonciere > 0)
);

-- Index d'optimisation sur les clés étrangères et colonnes fréquemment filtrées
CREATE INDEX idx_communes_id_region ON communes (id_region);
CREATE INDEX idx_communes_code_departement ON communes (code_departement);
CREATE INDEX idx_biens_commune ON biens (id_codedep_codecommune);
CREATE INDEX idx_biens_type_local ON biens (type_local);
CREATE INDEX idx_ventes_id_bien ON ventes (id_bien);
CREATE INDEX idx_ventes_date ON ventes (date);

-- Documentation intégrée dans le catalogue PostgreSQL (visible dans DBeaver)
COMMENT ON TABLE regions IS 'Référentiel administratif des 19 régions françaises (Métropole + DROM-COM).';
COMMENT ON TABLE communes IS 'Référentiel INSEE des 34 991 communes avec population totale.';
COMMENT ON TABLE biens IS 'Caractéristiques des logements (Appartements et Maisons uniquement, conforme RGPD).';
COMMENT ON TABLE ventes IS 'Mutations foncières validées sur le 1er semestre 2020 (POC Laplace Immo).';
COMMENT ON COLUMN communes.id_codedep_codecommune IS 'Clé primaire concaténée code_departement + code_commune (5 car. Métropole, 6 car. DOM).';
COMMENT ON COLUMN biens.surface_carrez IS 'Surface Carrez du 1er lot en m² (NUMERIC(6,2) pour précision exacte).';
COMMENT ON COLUMN ventes.valeur_fonciere IS 'Montant de la transaction en euros (NUMERIC(12,2) pour éviter les erreurs d''arrondi).';
