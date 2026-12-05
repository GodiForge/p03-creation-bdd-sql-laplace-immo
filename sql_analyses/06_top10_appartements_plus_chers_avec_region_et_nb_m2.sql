/* ============================================================================
   06. Liste des 10 appartements les plus chers avec la région et le nombre de m²
   Choix technique : Inclusion volontaire de b.id_bien pour permettre l'audit
   métier des valeurs extrêmes (ex. id_bien = 30603 à 9 000 000 € pour 9,10 m²).
   Résultat attendu : 10 biens en Ile-de-France (de 9 000 000 € à 6 600 000 €)
   ============================================================================ */

SELECT b.id_bien,
       r.nom_region,
       b.surface_carrez,
       v.valeur_fonciere
FROM ventes v
JOIN biens b ON v.id_bien = b.id_bien
JOIN communes c ON b.id_codedep_codecommune = c.id_codedep_codecommune
JOIN regions r ON c.id_region = r.id_region
WHERE b.type_local = 'Appartement'
ORDER BY v.valeur_fonciere DESC
LIMIT 10;
