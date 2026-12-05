/* ============================================================================
   02. Nombre de ventes d'appartement par région pour le 1er semestre 2020
   Choix technique : Jointures internes en cascade sur les PK/FK du modèle 3NF
   (ventes -> biens -> communes -> regions) et GROUP BY sur (id_region, nom_region)
   pour éviter tout risque d'homonymie.
   Résultat attendu : 17 régions (Ile-de-France en tête avec 13 989 ventes)
   ============================================================================ */

SELECT r.nom_region,
       COUNT(v.id_vente) AS nb_ventes
FROM ventes v
JOIN biens b ON v.id_bien = b.id_bien
JOIN communes c ON b.id_codedep_codecommune = c.id_codedep_codecommune
JOIN regions r ON c.id_region = r.id_region
WHERE b.type_local = 'Appartement'
  AND v.date BETWEEN '2020-01-01' AND '2020-06-30'
GROUP BY r.id_region, r.nom_region
ORDER BY nb_ventes DESC;
