/* ============================================================================
   03. Proportion des ventes d'appartements par le nombre de pièces
   Choix technique : Fonction de fenêtrage SUM(COUNT(...)) OVER() pour obtenir
   le total global sans sous-requête redondante, avec * 100.0 pour forcer la
   division décimale sous PostgreSQL.
   Résultat attendu : 12 lignes (0 à 11 pièces ; 2 pièces dominant à 31,16 %)
   ============================================================================ */

SELECT
    b.total_piece,
    COUNT(v.id_vente) AS nb_ventes,
    ROUND(COUNT(v.id_vente) * 100.0 / SUM(COUNT(v.id_vente)) OVER(), 2) AS proportion_pourcentage
FROM ventes v
JOIN biens b ON v.id_bien = b.id_bien
WHERE b.type_local = 'Appartement'
GROUP BY b.total_piece
ORDER BY b.total_piece;
