/* ============================================================================
   11. Moyenne des valeurs foncières pour le top 3 des communes des déps 06, 13, 33, 59 et 69
   Choix technique : CTE combinée à la fonction de fenêtrage
   ROW_NUMBER() OVER (PARTITION BY c.code_departement ORDER BY AVG(...) DESC)
   pour calculer un Top 3 indépendant par département en une seule passe.
   Résultat attendu : 15 lignes (3 communes x 5 départements)
   ============================================================================ */

WITH MoyennesCommunes AS (
    SELECT c.code_departement,
           c.nom_commune,
           AVG(v.valeur_fonciere) AS moyenne_valeur,
           ROW_NUMBER() OVER(PARTITION BY c.code_departement ORDER BY AVG(v.valeur_fonciere) DESC) AS rang
    FROM ventes v
    JOIN biens b ON v.id_bien = b.id_bien
    JOIN communes c ON b.id_codedep_codecommune = c.id_codedep_codecommune
    WHERE c.code_departement IN ('06', '13', '33', '59', '69')
    GROUP BY c.code_departement, c.id_codedep_codecommune, c.nom_commune
)
SELECT code_departement,
       nom_commune,
       ROUND(moyenne_valeur, 2) AS moyenne_valeur_fonciere
FROM MoyennesCommunes
WHERE rang <= 3
ORDER BY code_departement, rang;
