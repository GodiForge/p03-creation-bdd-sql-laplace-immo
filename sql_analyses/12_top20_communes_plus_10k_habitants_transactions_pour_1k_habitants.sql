/* ============================================================================
   12. Top 20 des communes (+10 000 hab.) avec le plus de transactions pour 1 000 hab.
   Choix technique : Croisement transactions/référentiel démographique avec
   filtre WHERE c.population_totale > 10000 en amont du calcul pour éliminer
   les biais statistiques des très petites communes.
   Résultat attendu : 20 communes (Paris 2e en tête avec 5,84 transactions / 1 000 hab.)
   ============================================================================ */

SELECT c.nom_commune,
       c.code_departement,
       c.population_totale,
       COUNT(v.id_vente) AS nb_transactions,
       ROUND((COUNT(v.id_vente) * 1000.0 / c.population_totale), 2) AS transactions_pour_1000_hab
FROM ventes v
JOIN biens b ON v.id_bien = b.id_bien
JOIN communes c ON b.id_codedep_codecommune = c.id_codedep_codecommune
WHERE c.population_totale > 10000
GROUP BY c.id_codedep_codecommune, c.nom_commune, c.code_departement, c.population_totale
ORDER BY transactions_pour_1000_hab DESC
LIMIT 20;
