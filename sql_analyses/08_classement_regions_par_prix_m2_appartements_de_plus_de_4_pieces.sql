/* ============================================================================
   08. Classement des régions par prix au m² (appartements de plus de 4 pièces)
   Choix technique : Filtrage préalable dans WHERE (type_local, total_piece > 4,
   surface_carrez > 0) avant l'agrégation GROUP BY pour optimiser le plan d'exécution.
   Résultat attendu : 15 régions (Ile-de-France : 8 770,44 €/m² -> Martinique : 573,48 €/m²)
   ============================================================================ */

SELECT r.nom_region,
       ROUND(AVG(v.valeur_fonciere / b.surface_carrez), 2) AS prix_m2
FROM ventes v
JOIN biens b ON v.id_bien = b.id_bien
JOIN communes c ON b.id_codedep_codecommune = c.id_codedep_codecommune
JOIN regions r ON c.id_region = r.id_region
WHERE b.type_local = 'Appartement'
  AND b.total_piece > 4
  AND b.surface_carrez > 0
GROUP BY r.id_region, r.nom_region
ORDER BY prix_m2 DESC;
