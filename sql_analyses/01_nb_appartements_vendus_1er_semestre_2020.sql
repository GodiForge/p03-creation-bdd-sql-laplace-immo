/* ============================================================================
   01. Nombre total d'appartements vendus au 1er semestre 2020
   Choix technique : Agrégation globale COUNT(*) sans GROUP BY avec filtre
   WHERE direct sur le type de bien et la fenêtre temporelle S1 2020.
   Résultat attendu : 31 362 appartements vendus
   ============================================================================ */

SELECT COUNT(*) AS nb_appartements_vendus
FROM ventes v
JOIN biens b ON v.id_bien = b.id_bien
WHERE b.type_local = 'Appartement'
  AND v.date BETWEEN '2020-01-01' AND '2020-06-30';
