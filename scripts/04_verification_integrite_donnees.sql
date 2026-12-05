-- ============================================================================
-- ÉTAPE 4 : VÉRIFICATION POST-CHARGEMENT ET INTÉGRITÉ DES DONNÉES
-- Commande : psql -U postgres -d laplace_immo -f scripts/04_verification_integrite_donnees.sql
--
-- Volumétries attendues (concordance exacte TCD Excel / CSV / PostgreSQL) :
--   - Regions  :     19 lignes
--   - Communes : 34 991 lignes
--   - Biens    : 34 169 lignes
--   - Ventes   : 34 151 lignes
-- ============================================================================

-- 1. Contrôle volumétrique par table
SELECT 'Regions' AS "Nom de la table", COUNT(*) AS "Nombre de lignes" FROM regions
UNION ALL
SELECT 'Communes', COUNT(*) FROM communes
UNION ALL
SELECT 'Biens', COUNT(*) FROM biens
UNION ALL
SELECT 'Ventes', COUNT(*) FROM ventes;

-- 2. Contrôle d'intégrité référentielle (doit retourner 0 anomalie sur chaque ligne)
SELECT 'Communes sans région' AS "Contrôle intégrité", COUNT(*) AS "Anomalies"
FROM communes c
LEFT JOIN regions r ON c.id_region = r.id_region
WHERE r.id_region IS NULL
UNION ALL
SELECT 'Biens sans commune', COUNT(*)
FROM biens b
LEFT JOIN communes c ON b.id_codedep_codecommune = c.id_codedep_codecommune
WHERE c.id_codedep_codecommune IS NULL
UNION ALL
SELECT 'Ventes sans bien', COUNT(*)
FROM ventes v
LEFT JOIN biens b ON v.id_bien = b.id_bien
WHERE b.id_bien IS NULL;

-- 3. Contrôle de la période temporelle des transactions (POC S1 2020 : 2020-01-02 -> 2020-06-30)
SELECT
    MIN(date) AS date_debut,
    MAX(date) AS date_fin,
    COUNT(*) AS nb_total_ventes
FROM ventes;

-- 4. Répartition des biens et des ventes par type de local
SELECT
    b.type_local,
    COUNT(DISTINCT b.id_bien) AS nb_biens,
    COUNT(v.id_vente) AS nb_ventes_valides
FROM biens b
LEFT JOIN ventes v ON v.id_bien = b.id_bien
GROUP BY b.type_local
ORDER BY nb_biens DESC;

-- 5. Contrôle qualité : départements corses (2A/2B), zéros initiaux ('01') et valeurs aberrantes
SELECT 'Communes Corse (2A/2B)' AS "Contrôle qualité", COUNT(*) AS "Valeur"
FROM communes
WHERE code_departement IN ('2A', '2B')
UNION ALL
SELECT 'Communes dép. 01 (zéros préservés)', COUNT(*)
FROM communes
WHERE code_departement = '01'
UNION ALL
SELECT 'Anomalies montant <= 0', COUNT(*)
FROM ventes
WHERE valeur_fonciere <= 0 OR valeur_fonciere IS NULL
UNION ALL
SELECT 'Anomalies surface_carrez <= 0', COUNT(*)
FROM biens
WHERE surface_carrez <= 0;
