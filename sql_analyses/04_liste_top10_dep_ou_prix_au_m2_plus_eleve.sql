/* ============================================================================
   04. Liste des 10 départements où le prix du mètre carré est le plus élevé
   Choix technique : Moyenne pondérée SUM(valeur_fonciere) / SUM(surface_carrez)
   (avec cast ::numeric) plutôt que AVG(prix/surface), afin d'éviter qu'un
   micro-bien atypique ne biaise le classement macro-économique départemental.
   Résultat attendu : Top 10 dominé par 75 (11 912,44 €/m²) et 92 (7 238,19 €/m²)
   ============================================================================ */

SELECT
    c.code_departement,
    ROUND(SUM(v.valeur_fonciere)::numeric / SUM(b.surface_carrez)::numeric, 2) AS prix_moyen_m2
FROM ventes v
JOIN biens b ON v.id_bien = b.id_bien
JOIN communes c ON b.id_codedep_codecommune = c.id_codedep_codecommune
WHERE b.surface_carrez IS NOT NULL
  AND b.surface_carrez > 0
GROUP BY c.code_departement
ORDER BY prix_moyen_m2 DESC
LIMIT 10;
