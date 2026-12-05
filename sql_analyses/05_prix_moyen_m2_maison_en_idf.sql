/* ============================================================================
   05. Prix moyen du mètre carré d'une maison en Île-de-France
   Choix technique : AVG(valeur_fonciere / surface_carrez) pour mesurer la
   moyenne par transaction individuelle, sécurisée par surface_carrez > 0 et
   IN ('Île-de-France', 'Ile-de-France') contre les variations typographiques.
   Résultat attendu : 3 745,09 €/m²
   ============================================================================ */

SELECT ROUND(AVG(v.valeur_fonciere / b.surface_carrez), 2) AS prix_moyen_m2_idf
FROM ventes v
JOIN biens b ON v.id_bien = b.id_bien
JOIN communes c ON b.id_codedep_codecommune = c.id_codedep_codecommune
JOIN regions r ON c.id_region = r.id_region
WHERE b.type_local = 'Maison'
  AND r.nom_region IN ('Île-de-France', 'Ile-de-France')
  AND b.surface_carrez > 0;
