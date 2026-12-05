-- ============================================================================
-- ÉTAPE 5 : EXÉCUTION SÉQUENTIELLE DES 12 REQUÊTES ANALYTIQUES (VIA PSQL)
-- À exécuter impérativement depuis la racine du dépôt :
--   psql -U postgres -d laplace_immo -f scripts/05_execution_toutes_analyses.sql
-- ============================================================================

\set ON_ERROR_STOP on
\pset pager off

\echo '=== [01/12] Nombre total d''appartements vendus au S1 2020 ==='
\i sql_analyses/01_nb_appartements_vendus_1er_semestre_2020.sql

\echo '=== [02/12] Nombre de ventes d''appartements par région (S1 2020) ==='
\i sql_analyses/02_nb_ventes_appartement_par_region_1er_semestre_2020.sql

\echo '=== [03/12] Proportion des ventes d''appartements par nombre de pièces ==='
\i sql_analyses/03_proportion_ventes_appartements_par_nb_pieces.sql

\echo '=== [04/12] Top 10 départements par prix moyen au m² ==='
\i sql_analyses/04_liste_top10_dep_ou_prix_au_m2_plus_eleve.sql

\echo '=== [05/12] Prix moyen au m² d''une maison en Île-de-France ==='
\i sql_analyses/05_prix_moyen_m2_maison_en_idf.sql

\echo '=== [06/12] Top 10 des appartements les plus chers ==='
\i sql_analyses/06_top10_appartements_plus_chers_avec_region_et_nb_m2.sql

\echo '=== [07/12] Taux d''évolution des ventes entre T1 et T2 2020 ==='
\i sql_analyses/07_tx_evol_du_nb_ventes_entre_1er_et_2nd_trimestre_2020.sql

\echo '=== [08/12] Classement des régions par prix au m² (appartements > 4 pièces) ==='
\i sql_analyses/08_classement_regions_par_prix_m2_appartements_de_plus_de_4_pieces.sql

\echo '=== [09/12] Communes avec au moins 50 ventes au T1 2020 ==='
\i sql_analyses/09_liste_des_communes_avec_au_moins_50_ventes_au_1er_trimestre.sql

\echo '=== [10/12] Différence en % du prix au m² entre un T2 et un T3 ==='
\i sql_analyses/10_diff_en_pourcent_du_prix_au_m2_entre_un_T2_et_T3_appartements.sql

\echo '=== [11/12] Top 3 communes par valeur foncière (déps 06, 13, 33, 59, 69) ==='
\i sql_analyses/11_moyenne_des_valeurs_foncieres_top_3_des_communes_des_dep_06_13_33_59_69.sql

\echo '=== [12/12] Top 20 communes (> 10k hab.) en transactions pour 1 000 hab. ==='
\i sql_analyses/12_top20_communes_plus_10k_habitants_transactions_pour_1k_habitants.sql

