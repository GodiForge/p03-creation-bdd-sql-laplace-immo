/* ============================================================================
   10. Différence en % du prix au m² entre un T2 et un T3 (appartements)
   Choix technique : Double CTE (Prix_2P, Prix_3P) évitant un Self-Join coûteux
   tout en isolant clairement les moyennes de chaque typologie.
   Résultat attendu : -12,40 % (4 908,57 €/m² pour un T2 vs 4 299,88 €/m² pour un T3)
   ============================================================================ */

WITH Prix_2P AS (
    SELECT AVG(v.valeur_fonciere / b.surface_carrez) AS prix_m2_2p
    FROM ventes v
    JOIN biens b ON v.id_bien = b.id_bien
    WHERE b.type_local = 'Appartement'
      AND b.total_piece = 2
      AND b.surface_carrez > 0
),
Prix_3P AS (
    SELECT AVG(v.valeur_fonciere / b.surface_carrez) AS prix_m2_3p
    FROM ventes v
    JOIN biens b ON v.id_bien = b.id_bien
    WHERE b.type_local = 'Appartement'
      AND b.total_piece = 3
      AND b.surface_carrez > 0
)
SELECT
    ROUND(prix_m2_2p, 2) AS prix_moyen_2p,
    ROUND(prix_m2_3p, 2) AS prix_moyen_3p,
    ROUND(((prix_m2_3p - prix_m2_2p) * 100.0 / prix_m2_2p), 2) AS difference_pourcentage
FROM Prix_2P, Prix_3P;
