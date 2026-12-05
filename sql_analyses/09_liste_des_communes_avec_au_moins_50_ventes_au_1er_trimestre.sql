/* ============================================================================
   09. Liste des communes ayant eu au moins 50 ventes au 1er trimestre 2020
   Choix technique : Distinction WHERE (filtre de date T1 avant agrégation) et
   HAVING COUNT(v.id_vente) >= 50 (filtre post-agrégation), avec GROUP BY incluant
   la PK id_codedep_codecommune pour éviter les collisions d'homonymes.
   Résultat attendu : 48 communes (Paris 17e en tête avec 228 ventes)
   ============================================================================ */

SELECT c.nom_commune,
       c.code_departement,
       COUNT(v.id_vente) AS nb_ventes
FROM ventes v
JOIN biens b ON v.id_bien = b.id_bien
JOIN communes c ON b.id_codedep_codecommune = c.id_codedep_codecommune
WHERE v.date BETWEEN '2020-01-01' AND '2020-03-31'
GROUP BY c.id_codedep_codecommune, c.nom_commune, c.code_departement
HAVING COUNT(v.id_vente) >= 50
ORDER BY nb_ventes DESC;
