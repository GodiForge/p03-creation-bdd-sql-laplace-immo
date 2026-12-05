/* ============================================================================
   07. Taux d'évolution du nombre de ventes entre le 1er et le 2nd trimestre 2020
   Choix technique : Double CTE (WITH Ventes_T1, Ventes_T2) structurant de façon
   modulaire les deux trimestres avant le calcul de variation en pourcentage.
   Résultat attendu : +3,66 % (16 769 ventes au T1 -> 17 382 ventes au T2)
   ============================================================================ */

WITH Ventes_T1 AS (
    SELECT COUNT(id_vente) AS total_t1
    FROM ventes
    WHERE date BETWEEN '2020-01-01' AND '2020-03-31'
),
Ventes_T2 AS (
    SELECT COUNT(id_vente) AS total_t2
    FROM ventes
    WHERE date BETWEEN '2020-04-01' AND '2020-06-30'
)
SELECT
    total_t1,
    total_t2,
    ROUND(((total_t2 - total_t1) * 100.0 / total_t1), 2) AS taux_evolution_pourcentage
FROM Ventes_T1, Ventes_T2;
