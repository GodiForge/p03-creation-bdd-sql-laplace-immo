# P03 — Création et exploitation d'une base de données immobilière SQL (`Laplace Immo`)

> **Projet Data Engineer — OpenClassrooms (P3 : Entraînez-vous avec SQL et créez votre base de données)**  
> **Auteur :** Mikael Godinho  
> **Stack technique :** PostgreSQL • Python (Pandas, NumPy, OpenPyXL) • DBeaver • Modélisation 3NF (Draw.io / SQL Power Architect)

---

## 📋 Sommaire

1. [Présentation générale & Arborescence du dépôt](#-présentation-générale--arborescence-du-dépôt)
2. [Modèle conceptuel & Schéma relationnel (3NF)](#-modèle-conceptuel--schéma-relationnel-3nf)
3. [Résumé complet du support de présentation final (`.pptx` — 23 diapositives)](#-résumé-complet-du-support-de-présentation-final-pptx--23-diapositives)
   - [1. Contexte & Objectifs métier (Slides 1–2)](#1-contexte--objectifs-métier-slides-12)
   - [2. Stratégie de sauvegarde & Conformité RGPD (Slide 3)](#2-stratégie-de-sauvegarde--conformité-rgpd-slide-3)
   - [3. Données initiales & Plan d'action ETL (Slides 4–5)](#3-données-initiales--plan-daction-etl-slides-45)
   - [4. Dictionnaire complet des données & Ajustements DDL (Slides 5–7)](#4-dictionnaire-complet-des-données--ajustements-ddl-slides-57)
   - [5. Validation du chargement & Contrôle d'intégrité croisée (Slides 8–9)](#5-validation-du-chargement--contrôle-dintégrité-croisée-slides-89)
   - [6. Synthèse des 12 requêtes SQL analytiques, justifications & résultats (Slides 10–23)](#6-synthèse-des-12-requêtes-sql-analytiques-justifications--résultats-slides-1023)
   - [7. Lexique SQL & Auto-évaluation](#7-lexique-sql--auto-évaluation)
4. [MODOP — Processus complet de déploiement (`00` → `05`)](#-modop--processus-complet-de-déploiement-00--05)
   - [Prérequis](#prérequis)
   - [Étape 0 — Cloner le dépôt, créer l'environnement Python et la base PostgreSQL](#étape-0--cloner-le-dépôt-créer-lenvironnement-python-et-la-base-postgresql)
   - [Étape 1 — Créer les tables 3NF, contraintes et index (`01_creation_tables_postgres.sql`)](#étape-1--créer-les-tables-3nf-contraintes-et-index-01_creation_tables_postgressql)
   - [Étape 2 — Exécuter le pipeline ETL Python (`02_etl_excel_to_csv.py`)](#étape-2--exécuter-le-pipeline-etl-python-02_etl_excel_to_csvpy)
   - [Étape 3 — Importer les CSV dans PostgreSQL (`03_import_donnees_postgres.sql` ou DBeaver)](#étape-3--importer-les-csv-dans-postgresql-03_import_donnees_postgressql-ou-dbeaver)
   - [Étape 4 — Contrôler la volumétrie et l'intégrité référentielle (`04_verification_integrite_donnees.sql`)](#étape-4--contrôler-la-volumétrie-et-lintégrité-référentielle-04_verification_integrite_donneessql)
   - [Étape 5 — Exécuter les 12 requêtes d'analyse métier (`05_execution_toutes_analyses.sql`)](#étape-5--exécuter-les-12-requêtes-danalyse-métier-05_execution_toutes_analysessql)
5. [Points de vigilance techniques & Dépannage](#-points-de-vigilance-techniques--dépannage)

---

## 📁 Présentation générale & Arborescence du dépôt

Ce dépôt contient l'ensemble des scripts ordonnés (`00` → `05`), dépendances, données sources/normalisées et requêtes analytiques (`01` → `12`) permettant de **concevoir, déployer, alimenter et exploiter** la base de données relationnelle **Laplace Immo** sous **PostgreSQL**.

> **Note :** Le répertoire local `docs/` (contenant les livrables bureautiques `.pptx`, `.pdf`, `.xlsx`, `.docx`, `.drawio`, `.jpg` et `.architect`) est volontairement **exclu du suivi Git via `.gitignore`**. L'intégralité du contenu du schéma `.drawio`, du dictionnaire de données, de la présentation finale `.pptx` et des justifications de soutenance est directement restituée dans ce `README.md`.

```text
p03-creation-bdd-sql-laplace-immo/
├── .gitignore                                        # Exclut docs/, .venv/, __pycache__/, *.db, .env et fichiers OS
├── README.md                                         # Documentation complète, schéma, résumé PPTX & MODOP détaillé
├── requirements.txt                                  # Dépendances Python du pipeline ETL (pandas, numpy, openpyxl)
│
├── data/
│   ├── raw/                                          # 3 fichiers sources Open Data (Excel)
│   │   ├── Valeurs-foncières.xlsx                    # 46 colonnes brutes (transactions immobilières S1 2020)
│   │   ├── donnees_communes.xlsx                     # 9 colonnes brutes (communes & populations INSEE)
│   │   └── fr-esr-referentiel-geographique.xlsx      # 37 colonnes brutes (référentiel administratif des régions)
│   └── processed/                                    # 4 CSV normalisés 3NF générés par l'étape 02
│       ├── regions.csv                               # 19 lignes
│       ├── communes.csv                              # 34 991 lignes
│       ├── biens.csv                                 # 34 169 lignes
│       └── ventes.csv                                # 34 151 lignes
│
├── docs/                                             # [LOCAL UNIQUEMENT — ignoré par .gitignore]
│   ├── livrables/
│   │   ├── Mikael_Godinho_01_fiche_auto_eval_072026.pdf
│   │   ├── Mikael_Godinho_02_presentation_projet_072026.pptx
│   │   └── Template_dico_donnees.xlsx
│   ├── modelisation/
│   │   ├── diagramme_bdd_laplace_immo.drawio
│   │   ├── diagramme_bdd_laplace_immo.jpg
│   │   └── laplace_immo.architect
│   └── soutenance/
│       ├── CR_reunion_validation.pdf
│       ├── Laplace_Immo_Requetes_Lexique_v2.pdf
│       └── explication_requetes_et_lexique.docx
│
├── scripts/                                          # Scripts de déploiement ordonnés étape par étape (00 -> 05)
│   ├── 00_creation_base_postgres.sql                 # Étape 0 : Création de la BDD PostgreSQL `laplace_immo` (UTF-8)
│   ├── 01_creation_tables_postgres.sql               # Étape 1 : DDL 3NF (4 tables, PK/FK, CHECK, index & commentaires)
│   ├── 02_etl_excel_to_csv.py                        # Étape 2 : Pipeline ETL Python (Excel -> CSV + audits intégrité/RGPD)
│   ├── 03_import_donnees_postgres.sql                # Étape 3 : Import CSV ordonné via psql (\copy) + ANALYZE
│   ├── 04_verification_integrite_donnees.sql         # Étape 4 : Audits volumétrie, FK orphelines, période et qualité
│   └── 05_execution_toutes_analyses.sql              # Étape 5 : Exécution séquentielle des 12 requêtes métier (\i)
│
└── sql_analyses/                                     # Les 12 requêtes SQL analytiques commentées et numérotées
    ├── 01_nb_appartements_vendus_1er_semestre_2020.sql
    ├── 02_nb_ventes_appartement_par_region_1er_semestre_2020.sql
    ├── 03_proportion_ventes_appartements_par_nb_pieces.sql
    ├── 04_liste_top10_dep_ou_prix_au_m2_plus_eleve.sql
    ├── 05_prix_moyen_m2_maison_en_idf.sql
    ├── 06_top10_appartements_plus_chers_avec_region_et_nb_m2.sql
    ├── 07_tx_evol_du_nb_ventes_entre_1er_et_2nd_trimestre_2020.sql
    ├── 08_classement_regions_par_prix_m2_appartements_de_plus_de_4_pieces.sql
    ├── 09_liste_des_communes_avec_au_moins_50_ventes_au_1er_trimestre.sql
    ├── 10_diff_en_pourcent_du_prix_au_m2_entre_un_T2_et_T3_appartements.sql
    ├── 11_moyenne_des_valeurs_foncieres_top_3_des_communes_des_dep_06_13_33_59_69.sql
    └── 12_top20_communes_plus_10k_habitants_transactions_pour_1k_habitants.sql
```

---

## 🗂️ Modèle conceptuel & Schéma relationnel (3NF)

Le schéma relationnel normalisé en **3e Forme Normale (3NF)** modélisé dans `diagramme_bdd_laplace_immo.drawio` s'articule autour de **4 entités** reliées par des cardinalités `1..N` (`||--o{`) :
- Une **région** `"contient"` zéro ou plusieurs **communes** (`regions` → `communes`).
- Une **commune** `"localise"` zéro ou plusieurs **biens** (`communes` → `biens`).
- Un **bien** `"concerne"` zéro ou plusieurs **ventes** (`biens` → `ventes`).

### Diagramme Entité-Relation (rendu natif GitHub Mermaid)

```mermaid
erDiagram
    regions ||--o{ communes : contient
    communes ||--o{ biens : localise
    biens ||--o{ ventes : concerne

    regions {
        varchar id_region PK
        varchar nom_groupe_region
        varchar nom_region
    }
    communes {
        varchar id_codedep_codecommune PK
        varchar code_departement
        varchar code_commune
        varchar nom_commune
        integer population_totale
        varchar id_region FK
    }
    biens {
        integer id_bien PK
        varchar id_codedep_codecommune FK
        integer no_voie
        varchar btq
        varchar type_de_voie
        varchar voie
        integer total_piece
        numeric surface_carrez
        integer surface_local
        varchar type_local
    }
    ventes {
        integer id_vente PK
        integer id_bien FK
        date date
        numeric valeur_fonciere
    }
```

### Source PlantUML exacte extraite de `diagramme_bdd_laplace_immo.drawio`

<details>
<summary>Afficher la définition PlantUML d'origine du fichier Draw.io</summary>

```plantuml
@startuml
skinparam classAttributeIconSize 0
hide circle

entity "regions" {
  * id_region : VARCHAR(2) <<PK>>
  --
  nom_groupe_region : VARCHAR(50)
  nom_region : VARCHAR(100)
}

entity "communes" {
  * id_codedep_codecommune : VARCHAR(10) <<PK>>
  --
  code_departement : VARCHAR(3)
  code_commune : VARCHAR(3)
  nom_commune : VARCHAR(100)
  population_totale : INTEGER
  id_region : VARCHAR(2) <<FK>>
}

entity "biens" {
  * id_bien : INTEGER <<PK>>
  --
  id_codedep_codecommune : VARCHAR(10) <<FK>>
  no_voie : INTEGER
  btq : VARCHAR(5)
  type_de_voie : VARCHAR(20)
  voie : VARCHAR(100)
  total_piece : INTEGER
  surface_carrez : NUMERIC(6,2)
  surface_local : INTEGER
  type_local : VARCHAR(50)
}

entity "ventes" {
  * id_vente : INTEGER <<PK>>
  --
  id_bien : INTEGER <<FK>>
  date : DATE
  valeur_fonciere : NUMERIC(12,2)
}

regions ||--o{ communes : "contient"
communes ||--o{ biens : "localise"
biens ||--o{ ventes : "concerne"
@enduml
```

</details>

### Justification des choix d'architecture & de modélisation

- **Choix du SGBD PostgreSQL vs SQLite POC :** Bien que le compte-rendu initial (`CR_reunion_validation.pdf`) et l'ébauche `laplace_immo.architect` aient évoqué SQLite pour un démarrage rapide, **PostgreSQL** (administré via **DBeaver 26.1.4**) a été retenu pour la livraison finale : il garantit un typage décimal exact (`NUMERIC(12,2)` et `NUMERIC(6,2)`) indispensable aux données financières et surfaces (évitant les erreurs d'arrondi de `REAL` sous SQLite) ainsi que le support natif des fonctions de fenêtrage et du cast `::numeric`.
- **Justification des clés primaires (PK) :**
  - `regions(id_region)` : Code officiel INSEE unique à 2 caractères (`'00'`, `'01'`…`'94'`).
  - `communes(id_codedep_codecommune)` : Clé naturelle concaténée (`code_departement + code_commune`), garantissant l'unicité nationale (ex. `34172` pour Montpellier, `2A004` pour Ajaccio, ou codes DOM à 6 caractères) et évitant les collisions d'homonymie entre communes.
  - `biens(id_bien)` & `ventes(id_vente)` : Clés artificielles séquentielles (`INTEGER`) générées par l'ETL, car les données DVF brutes ne fournissent pas d'identifiant unique stable couvrant tous les lots filtrés.
- **Cohérence entre maquettes et DDL final ([`scripts/01_creation_tables_postgres.sql`](scripts/01_creation_tables_postgres.sql)) :**
  - `id_codedep_codecommune` est harmonisé à `VARCHAR(6)` (au lieu de `5` dans l'onglet `biens` du dictionnaire Excel ou `10` dans le `.drawio`), couvrant exactement les codes métropolitains (5 car.) et ultramarins (6 car., ex. `971101`).
  - `btq` (`VARCHAR(5)`) et `type_de_voie` (`VARCHAR(20)`) conservent la marge du schéma `.drawio` par rapport aux longueurs initiales (`1` et `10`).

---

## 📊 Résumé complet du support de présentation final (`.pptx` — 23 diapositives)

Cette section restitue de manière structurée l'ensemble des **23 diapositives** de la soutenance finale (`Mikael_Godinho_02_presentation_projet_072026.pptx`), complétée par les justifications analytiques de soutenance (`Laplace_Immo_Requetes_Lexique_v2.pdf` et `explication_requetes_et_lexique.docx`).

### 1. Contexte & Objectifs métier *(Slides 1–2)*
- **Client :** **Laplace Immo**, réseau national d'agences immobilières souhaitant valoriser la Data pour se démarquer de la concurrence.
- **Validation métier (`CR_reunion_validation.pdf`) :** Réunion avec **François Lapeyre (Directeur Général)**, **Clara Daucourt (CTO)** et l'équipe projet **DATAImmo** validant le MPD normalisé, le dictionnaire et les **12 besoins d'analyse**.
- **Périmètre POC (Proof of Concept) :** Exploitation des transactions immobilières françaises du **1er semestre 2020** (`2020-01-02` → `2020-06-30`) avant une éventuelle extension aux années précédentes.

### 2. Stratégie de sauvegarde & Conformité RGPD *(Slide 3)*
- **Anonymisation totale :** La base ne contient **aucune donnée à caractère personnel** (aucun nom d'acheteur ou vendeur, téléphone, e-mail ou identifiant fiscal nominatif). En particulier, la colonne nominative **`Nom de l'acquereur`** présente dans le fichier source `Valeurs-foncières.xlsx` est **intégralement écartée** par le pipeline ETL.
- **Minimisation des données (Article 5 du RGPD) :** Sur les **46 colonnes** de `Valeurs-foncières.xlsx`, **37 colonnes** de `fr-esr-referentiel-geographique.xlsx` et **9 colonnes** de `donnees_communes.xlsx`, seuls les attributs strictement nécessaires aux analyses immobilières et démographiques sont conservés (articles CGI, références cadastrales complexes, lots secondaires et libellés redondants exclus).
- **Contrôle automatisé :** Le script [`scripts/02_etl_excel_to_csv.py`](scripts/02_etl_excel_to_csv.py) bloque l'export si une colonne nominative interdite venait à subsister dans les tables générées.

### 3. Données initiales & Plan d'action ETL *(Slides 4–5)*
- **3 sources Open Data Excel (`data/raw/`) :**
  1. `Valeurs-foncières.xlsx` *(46 col.)* — Historique des mutations immobilières.
  2. `donnees_communes.xlsx` *(9 col.)* — Référentiel des communes et populations INSEE.
  3. `fr-esr-referentiel-geographique.xlsx` *(37 col.)* — Référentiel des régions administratives.
- **Problématiques identifiées sur les sources brutes :**
  - Fichiers plats dénormalisés générant de fortes redondances sans clés relationnelles (`PK`/`FK`) ;
  - Colonnes superflues hors périmètre métier ;
  - Non-respect de la **1NF** (données non atomiques) et risques de perte des zéros initiaux (`01` → `1`) ou de dates hétérogènes (numéros de série Excel / format français `JJ/MM/AAAA`).
- **Plan d'action appliqué :**
  - Suppression des colonnes superflues (minimisation RGPD) ;
  - Découpage atomique en **4 entités 3NF** (`regions`, `communes`, `biens`, `ventes`) ;
  - Chargement pur en texte (`dtype=str`), préservation des zéros initiaux (`zfill`), filtrage sur `Appartement` et `Maison`, suppression des transactions sans montant/date valide et typage SQL strict.

### 4. Dictionnaire complet des données & Ajustements DDL *(Slides 5–7)*

#### Table `regions` *(Source : `fr-esr-referentiel-geographique.xlsx`)*
| Source | Colonne SQL | Signification | Type SQL | Longueur | Nature | Règle de gestion / Calcul |
| :--- | :--- | :--- | :--- | :---: | :--- | :--- |
| `reg_code` | `id_region` | Code unique de la région | `VARCHAR` | 2 | Élémentaire **(PK)** | Identifiant officiel unique et non nul |
| `regrgp_nom` *(noté `reg_groupe` dans le dico)* | `nom_groupe_region` | Regroupement territorial | `VARCHAR` | 50 | Élémentaire | Zone territoriale (`IdF`, `Province`, `DROM-COM`) |
| `reg_nom` | `nom_region` | Nom de la région | `VARCHAR` | 100 | Élémentaire | Libellé officiel unique non nul |

#### Table `communes` *(Source : `donnees_communes.xlsx`)*
| Source | Colonne SQL | Signification | Type SQL | Longueur | Nature | Règle de gestion / Calcul |
| :--- | :--- | :--- | :--- | :---: | :--- | :--- |
| `CODDEP` & `CODCOM` | `id_codedep_codecommune` | Code unique de la commune | `VARCHAR` | 6 | Concaténée **(PK)** | `code_departement + code_commune` (non nul) |
| `CODDEP` | `code_departement` | Code officiel du département | `VARCHAR` | 3 | Élémentaire | Texte obligatoire (`zfill(2)`), gère `2A`/`2B` et DOM |
| `CODCOM` | `code_commune` | Code INSEE de la commune | `VARCHAR` | 3 | Élémentaire | Code INSEE sur 3 caractères (`zfill(3)`) |
| `COM` | `nom_commune` | Nom officiel de la commune | `VARCHAR` | 100 | Élémentaire | Libellé officiel non nul |
| `PTOT` | `population_totale` | Population totale | `INTEGER` | 10 | Élémentaire | Entier positif ou nul (`>= 0`) |
| `CODREG` | `id_region` | Identifiant de la région | `VARCHAR` | 2 | Élémentaire **(FK)** | Obligatoire → `regions(id_region)` |

#### Table `biens` *(Source : `Valeurs-foncières.xlsx`)*
| Source | Colonne SQL | Signification | Type SQL | Longueur | Nature | Règle de gestion / Calcul |
| :--- | :--- | :--- | :--- | :---: | :--- | :--- |
| *Généré* | `id_bien` | Identifiant unique du bien | `INTEGER` | 10 | Élémentaire **(PK)** | Séquentiel unique et non nul (`1..34169`) |
| `Code departement` + `Code commune` | `id_codedep_codecommune` | Identifiant de la commune | `VARCHAR` | 6 | Concaténée **(FK)** | Obligatoire → `communes(id_codedep_codecommune)` |
| `No voie` | `no_voie` | Numéro de voie | `INTEGER` | 4 | Élémentaire | Numéro entier positif (`> 0` si renseigné) |
| `B/T/Q` | `btq` | Indice de répétition | `VARCHAR` | 5 | Élémentaire | Optionnel (`B`, `T`, `Q`…) |
| `Type de voie` | `type_de_voie` | Type de voie | `VARCHAR` | 20 | Élémentaire | Libellé abrégé (`RUE`, `BD`, `AV`…) |
| `Voie` | `voie` | Nom de la voie | `VARCHAR` | 100 | Élémentaire | Libellé officiel de la voie |
| `Nombre pieces principales` | `total_piece` | Nombre de pièces | `INTEGER` | 3 | Élémentaire | Entier positif ou nul (`>= 0`) |
| `Surface Carrez du 1er lot` | `surface_carrez` | Surface Carrez en m² | `NUMERIC` | 6,2 | Élémentaire | Décimal exact (`> 0`), évite les erreurs flottantes |
| `Surface reelle bati` | `surface_local` | Surface réelle bâtie en m² | `INTEGER` | 6 | Élémentaire | Entier strictement positif (`> 0`) |
| `Type local` | `type_local` | Catégorie du bien | `VARCHAR` | 50 | Élémentaire | Obligatoire — filtré sur `Appartement` et `Maison` |

#### Table `ventes` *(Source : `Valeurs-foncières.xlsx`)*
| Source | Colonne SQL | Signification | Type SQL | Longueur | Nature | Règle de gestion / Calcul |
| :--- | :--- | :--- | :--- | :---: | :--- | :--- |
| *Généré* | `id_vente` | Identifiant unique de vente | `INTEGER` | 10 | Élémentaire **(PK)** | Séquentiel unique et non nul |
| *Généré* | `id_bien` | Identifiant du bien vendu | `INTEGER` | 10 | Élémentaire **(FK)** | Obligatoire → `biens(id_bien)` |
| `Date mutation` | `date` | Date de la transaction | `DATE` | 10 | Élémentaire | Obligatoire au format ISO `AAAA-MM-JJ` |
| `Valeur fonciere` | `valeur_fonciere` | Montant de la vente (€) | `NUMERIC` | 12,2 | Élémentaire | Obligatoire et strictement positif (`> 0`) |

### 5. Validation du chargement & Contrôle d'intégrité croisée *(Slides 8–9)*
Le déploiement suit le processus présenté en diapositive 8 (**1. Création des tables SQL → 2. Génération des CSV depuis Excel → 3. Import CSV en base via DBeaver / `psql`**) et vérifie la **concordance exacte** entre les Tableaux Croisés Dynamiques (TCD) Excel, les CSV générés et la base PostgreSQL :

| Table | Contrôle TCD Excel (sources) | CSV (`data/processed/`) | PostgreSQL (`COUNT(*)`) | Statut |
| :--- | :--- | :---: | :---: | :---: |
| **`regions`** | `Nb (non vides) reg_nom` = **19** | **19** | **19** | ✅ Exact |
| **`communes`** | `Nombre de CODCOM` = **34 991** | **34 991** | **34 991** | ✅ Exact |
| **`biens`** | `Nombre de Type local` = **34 169** *(31 378 Appart. / 2 791 Maisons)* | **34 169** | **34 169** | ✅ Exact |
| **`ventes`** | `Nombre de Valeur fonciere` = **34 151** *(18 lignes sans prix écartées)* | **34 151** | **34 151** | ✅ Exact |

### 6. Synthèse des 12 requêtes SQL analytiques, justifications & résultats *(Slides 10–23)*

*(Résultats issus des captures PostgreSQL / DBeaver de la présentation finale et validés sur les CSV normalisés)*

| N° | Demande métier & Script SQL | Choix technique clé | Résultat vérifié |
| :---: | :--- | :--- | :--- |
| **01** | Nombre total d'appartements vendus au 1er semestre 2020<br>[`01_nb_appartements_vendus_1er_semestre_2020.sql`](sql_analyses/01_nb_appartements_vendus_1er_semestre_2020.sql) | `COUNT(*)` direct avec `WHERE` (pas de `GROUP BY` inutile pour un scalaire global) | **31 362** appartements vendus |
| **02** | Nombre de ventes d'appartement par région au S1 2020<br>[`02_nb_ventes_appartement_par_region_1er_semestre_2020.sql`](sql_analyses/02_nb_ventes_appartement_par_region_1er_semestre_2020.sql) | 3 `JOIN` en cascade (optimisés sur PK/FK) + `GROUP BY (id_region, nom_region)` | **17 régions** — Top 3 : `Ile-de-France` (**13 989**), `PACA` (**3 645**), `Auvergne-Rhône-Alpes` (**3 253**) ; min : `Guadeloupe` (**2**) |
| **03** | Proportion des ventes d'appartements par nombre de pièces<br>[`03_proportion_ventes_appartements_par_nb_pieces.sql`](sql_analyses/03_proportion_ventes_appartements_par_nb_pieces.sql) | Fenêtrage `SUM(COUNT(...)) OVER()` + `* 100.0` (évite sous-requête et division entière) | **12 classes (0 à 11 pièces)** — Dominants : **T2** (**31,16 %**, 9 773), **T3** (**28,59 %**, 8 966), **T1** (**21,48 %**, 6 736), **T4** (**14,21 %**, 4 458) |
| **04** | Top 10 des départements au prix au m² le plus élevé<br>[`04_liste_top10_dep_ou_prix_au_m2_plus_eleve.sql`](sql_analyses/04_liste_top10_dep_ou_prix_au_m2_plus_eleve.sql) | Moyenne pondérée `SUM(valeur)/SUM(surface)` avec `::numeric` (lisse les micro-biens atypiques) | **75** (`11 912,44 €/m²`), **92** (`7 238,19 €/m²`), **94** (`4 832,75 €/m²`), **06** (`4 591,13 €/m²`), **74** (`4 159,22 €/m²`), **93** (`4 074,47 €/m²`), **78** (`4 002,16 €/m²`), **69** (`3 893,50 €/m²`), **2A** (`3 764,55 €/m²`), **33** (`3 567,93 €/m²`) |
| **05** | Prix moyen du m² d'une maison en Île-de-France<br>[`05_prix_moyen_m2_maison_en_idf.sql`](sql_analyses/05_prix_moyen_m2_maison_en_idf.sql) | `AVG(valeur/surface)` (approche micro par transaction) + garde `surface_carrez > 0` | **3 745,09 €/m²** |
| **06** | Top 10 des appartements les plus chers (id, région, surface, prix)<br>[`06_top10_appartements_plus_chers_avec_region_et_nb_m2.sql`](sql_analyses/06_top10_appartements_plus_chers_avec_region_et_nb_m2.sql) | Ajout volontaire de `b.id_bien` pour l'audit métier d'outliers | **10 biens en Île-de-France** — de **9 000 000 €** (`id_bien = 30603`, `9,10 m²`) et **8 600 000 €** (`5261`, `64,00 m²`) jusqu'à **6 600 000 €** (`19161`, `79,38 m²`) |
| **07** | Taux d'évolution du nombre de ventes entre le T1 et le T2 2020<br>[`07_tx_evol_du_nb_ventes_entre_1er_et_2nd_trimestre_2020.sql`](sql_analyses/07_tx_evol_du_nb_ventes_entre_1er_et_2nd_trimestre_2020.sql) | Double CTE (`WITH Ventes_T1`, `Ventes_T2`) modulaire et lisible | **+3,66 %** (`16 769` ventes au T1 → `17 382` ventes au T2) |
| **08** | Classement des régions par prix au m² (appartements > 4 pièces)<br>[`08_classement_regions_par_prix_m2_appartements_de_plus_de_4_pieces.sql`](sql_analyses/08_classement_regions_par_prix_m2_appartements_de_plus_de_4_pieces.sql) | Filtrage `total_piece > 4` dans `WHERE` avant `GROUP BY` (optimisation mémoire) | **15 régions** — Top 3 : `Ile-de-France` (**8 770,44 €/m²**), `La Réunion` (**3 641,81 €/m²**), `PACA` (**3 587,65 €/m²**) ; dernier : `Martinique` (**573,48 €/m²**) |
| **09** | Communes ayant enregistré au moins 50 ventes au T1 2020<br>[`09_liste_des_communes_avec_au_moins_50_ventes_au_1er_trimestre.sql`](sql_analyses/09_liste_des_communes_avec_au_moins_50_ventes_au_1er_trimestre.sql) | `WHERE` pour la date (avant agrégation) + `HAVING COUNT(...) >= 50` (après agrégation) | **48 communes** — En tête : `Paris 17e` (**228**), `Paris 15e` (**215**), `Paris 18e` (**209**), `Nice` (**173**), `Paris 11e` (**169**) |
| **10** | Différence en % du prix au m² entre un T2 et un T3 (appartements)<br>[`10_diff_en_pourcent_du_prix_au_m2_entre_un_T2_et_T3_appartements.sql`](sql_analyses/10_diff_en_pourcent_du_prix_au_m2_entre_un_T2_et_T3_appartements.sql) | Double CTE (`Prix_2P`, `Prix_3P`) évitant un Self-Join coûteux | **-12,40 %** (`4 908,57 €/m²` pour un T2 vs `4 299,88 €/m²` pour un T3) *(la slide 20 du PPTX comporte une coquille sur son titre texte, mais la capture SQL porte bien sur T2 vs T3)* |
| **11** | Moyenne des valeurs foncières du top 3 communes (déps `06, 13, 33, 59, 69`)<br>[`11_moyenne_des_valeurs_foncieres_top_3_des_communes_des_dep_06_13_33_59_69.sql`](sql_analyses/11_moyenne_des_valeurs_foncieres_top_3_des_communes_des_dep_06_13_33_59_69.sql) | Fenêtrage `ROW_NUMBER() OVER(PARTITION BY c.code_departement ...)` pour un Top 3 par catégorie | **15 lignes (3 × 5 déps)** — **06 :** `Saint-Jean-Cap-Ferrat` (`968 750 €`) • **13 :** `Gignac-la-Nerthe` (`330 000 €`) • **33 :** `Lège-Cap-Ferret` (`549 500,64 €`) • **59 :** `Bersée` (`433 202 €`) • **69 :** `Ville-sur-Jarnioux` (`485 300 €`) |
| **12** | Top 20 des communes (> 10 000 hab.) en transactions pour 1 000 hab.<br>[`12_top20_communes_plus_10k_habitants_transactions_pour_1k_habitants.sql`](sql_analyses/12_top20_communes_plus_10k_habitants_transactions_pour_1k_habitants.sql) | Croisement ventes / population INSEE + filtre `population_totale > 10000` contre les biais de petits villages | **20 communes** — Top 5 : `Paris 2e` (**5,84**), `Paris 1er` (**4,86**), `Paris 3e` (**4,69**), `Arcachon` (**4,62**), `La Baule-Escoublac` (**4,58**) ; 20e : `Vincennes` (**2,81**) |

<details>
<summary>Afficher les résultats complets détaillés des requêtes multi-lignes (Q02, Q03, Q06, Q08, Q11, Q12)</summary>

- **Q02 — Ventes d'appartements par région (17 régions) :** `Ile-de-France` (13 989), `Provence-Alpes-Côte d'Azur` (3 645), `Auvergne-Rhône-Alpes` (3 253), `Nouvelle-Aquitaine` (1 931), `Occitanie` (1 640), `Pays de la Loire` (1 357), `Hauts-de-France` (1 252), `Grand Est` (984), `Bretagne` (983), `Normandie` (861), `Centre-Val de Loire` (695), `Bourgogne-Franche-Comté` (376), `Corse` (222), `Martinique` (94), `La Réunion` (44), `Guyane` (34), `Guadeloupe` (2).
- **Q03 — Répartition par nombre de pièces :** 0 p. : 30 (0,10 %) • 1 p. : 6 736 (21,48 %) • 2 p. : 9 773 (31,16 %) • 3 p. : 8 966 (28,59 %) • 4 p. : 4 458 (14,21 %) • 5 p. : 1 114 (3,55 %) • 6 p. : 203 (0,65 %) • 7 p. : 54 (0,17 %) • 8 p. : 17 (0,05 %) • 9 p. : 8 (0,03 %) • 10 p. : 2 (0,01 %) • 11 p. : 1 (0,00 %).
- **Q06 — Top 10 appartements les plus chers :** `30603` (9,10 m² — 9 000 000 €), `5261` (64,00 m² — 8 600 000 €), `3625` (20,55 m² — 8 577 713 €), `7602` (42,77 m² — 7 620 000 €), `9988` (253,30 m² — 7 600 000 €), `17823` (139,90 m² — 7 535 000 €), `410` (360,95 m² — 7 420 000 €), `16357` (595,00 m² — 7 200 000 €), `1924` (122,56 m² — 7 050 000 €), `19161` (79,38 m² — 6 600 000 €).
- **Q08 — Prix moyen au m² par région (appartements > 4 pièces) :** `Ile-de-France` (8 770,44 €/m²), `La Réunion` (3 641,81 €/m²), `PACA` (3 587,65 €/m²), `Corse` (3 104,88 €/m²), `Auvergne-Rhône-Alpes` (2 891,38 €/m²), `Nouvelle-Aquitaine` (2 465,48 €/m²), `Bretagne` (2 412,05 €/m²), `Pays de la Loire` (2 315,76 €/m²), `Hauts-de-France` (2 189,93 €/m²), `Occitanie` (2 097,23 €/m²), `Normandie` (2 015,77 €/m²), `Grand Est` (1 540,89 €/m²), `Centre-Val de Loire` (1 453,11 €/m²), `Bourgogne-Franche-Comté` (1 251,19 €/m²), `Martinique` (573,48 €/m²).
- **Q11 — Top 3 communes par valeur foncière (déps 06, 13, 33, 59, 69) :**
  - `06` : Saint-Jean-Cap-Ferrat (`968 750,00 €`), Eze (`655 000,00 €`), Mouans-Sartoux (`476 898,10 €`)
  - `13` : Gignac-la-Nerthe (`330 000,00 €`), Saint-Savournin (`314 425,00 €`), Cassis (`313 416,88 €`)
  - `33` : Lège-Cap-Ferret (`549 500,64 €`), Vayres (`335 000,00 €`), Arcachon (`307 435,93 €`)
  - `59` : Bersée (`433 202,00 €`), Cysoing (`408 550,00 €`), Halluin (`322 250,00 €`)
  - `69` : Ville-sur-Jarnioux (`485 300,00 €`), Lyon 2e (`455 217,27 €`), Lyon 6e (`426 968,25 €`)
- **Q12 — Top 20 communes (> 10 000 hab.) pour 1 000 hab. :** `Paris 2e` (5,84), `Paris 1er` (4,86), `Paris 3e` (4,69), `Arcachon` (4,62), `La Baule-Escoublac` (4,58), `Paris 4e` (4,05), `Roquebrune-Cap-Martin` (3,99), `Paris 8e` (3,83), `Sanary-sur-Mer` (3,50), `Paris 9e` (3,43), `La Londe-les-Maures` (3,43), `Paris 6e` (3,38), `Saint-Cyr-sur-Mer` (3,16), `Chantilly` (3,13), `Pornichet` (3,06), `Saint-Mandé` (3,06), `Paris 10e` (3,04), `Menton` (2,94), `Saint-Hilaire-de-Riez` (2,87), `Vincennes` (2,81).

</details>

### 7. Lexique SQL & Auto-évaluation
- **Notions SQL mobilisées :** Clauses de liaison (`FROM`, `JOIN`, `ON`), filtrage amont/aval (`WHERE` vs `HAVING`), agrégations (`COUNT`, `SUM`, `AVG`, `ROUND`), modularité via CTE (`WITH`), et fonctions de fenêtrage (`SUM(...) OVER()`, `ROW_NUMBER() OVER(PARTITION BY ...)`).
- **Auto-évaluation (`Mikael_Godinho_01_fiche_auto_eval_072026.pdf`) :** Ensemble des critères validés sur les 3 parties (*Dictionnaire 4 tables à la norme 3NF*, *RGPD respecté*, *Requêtes optimisées*).

---

## 🚀 MODOP — Processus complet de déploiement (`00` → `05`)

Tous les scripts de `scripts/` sont numérotés **dans l'ordre exact d'exécution** (`00` → `05`), suivis des requêtes analytiques (`sql_analyses/01` → `12`).

### Prérequis
| Outil | Version conseillée | Rôle |
| :--- | :--- | :--- |
| **PostgreSQL** | `>= 14` | Hébergement de la base `laplace_immo` (port `5432`) |
| **Python** | `>= 3.9` | Exécution du pipeline ETL (`pandas`, `numpy`, `openpyxl`) |
| **DBeaver** et/ou **`psql`** | DBeaver `>= 24` / `psql` | Administration BDD, import CSV et exécution SQL |

---

### Étape 0 — Cloner le dépôt, créer l'environnement Python et la base PostgreSQL

1. **Cloner et se placer à la racine du dépôt :**
   ```bash
   git clone <url-du-depot>
   cd p03-creation-bdd-sql-laplace-immo
   ```

2. **Créer l'environnement Python virtuel et installer [`requirements.txt`](requirements.txt) :**
   - **Windows (PowerShell) :**
     ```powershell
     python -m venv .venv
     .\.venv\Scripts\Activate.ps1
     pip install -r requirements.txt
     ```
   - **Linux / macOS (Bash) :**
     ```bash
     python3 -m venv .venv
     source .venv/bin/activate
     pip install -r requirements.txt
     ```

3. **Créer la base cible `laplace_immo` ([`scripts/00_creation_base_postgres.sql`](scripts/00_creation_base_postgres.sql)) :**
   - *Via `psql` :*
     ```bash
     psql -U postgres -d postgres -f scripts/00_creation_base_postgres.sql
     ```
   - *Via DBeaver :* Clic droit sur *Bases de données* → *Créer* → *Base de données* → nom `laplace_immo`, encodage `UTF8`.

---

### Étape 1 — Créer les tables 3NF, contraintes et index (`01_creation_tables_postgres.sql`)

Exécutez [`scripts/01_creation_tables_postgres.sql`](scripts/01_creation_tables_postgres.sql) sur la base `laplace_immo` :

- *Via `psql` :*
  ```bash
  psql -U postgres -d laplace_immo -f scripts/01_creation_tables_postgres.sql
  ```
- *Via DBeaver :* Ouvrir [`scripts/01_creation_tables_postgres.sql`](scripts/01_creation_tables_postgres.sql) sur la connexion `laplace_immo` et exécuter tout le script (`Alt+X`).

> Ce script est idempotent : il supprime les anciennes tables dans l'ordre inverse des dépendances (`ventes` → `biens` → `communes` → `regions`), crée les 4 tables avec leurs `PK`, `FK`, contraintes `NOT NULL` et `CHECK` métier, ajoute 6 index B-tree sur les clés étrangères/filtres et renseigne les commentaires SQL du catalogue.

---

### Étape 2 — Exécuter le pipeline ETL Python (`02_etl_excel_to_csv.py`)

Les 4 CSV normalisés sont déjà fournis dans `data/processed/`, mais vous pouvez les régénérer à tout moment depuis les fichiers Excel bruts de `data/raw/` :

```bash
python scripts/02_etl_excel_to_csv.py
```
*(Option `--no-bom` disponible pour générer des fichiers UTF-8 sans BOM.)*

**Opérations effectuées par [`scripts/02_etl_excel_to_csv.py`](scripts/02_etl_excel_to_csv.py) :**
1. Chargement pur en texte (`dtype=str`) des 3 classeurs Excel de `data/raw/`.
2. Construction de `regions.csv` (dédoublonnage et tri sur `id_region`).
3. Construction de `communes.csv` (`zfill(2)` sur `CODDEP`, `zfill(3)` sur `CODCOM`, concaténation `id_codedep_codecommune`).
4. Filtrage de `Valeurs-foncières.xlsx` sur `Appartement` et `Maison`, exclusion RGPD des colonnes nominatives (`Nom de l'acquereur`), nettoyage des textes d'adresse et génération séquentielle de `id_bien` et `id_vente`.
5. Suppression des ventes sans montant (`valeur_fonciere`) ou sans date valide, parsing multi-format (`AAAA-MM-JJ` puis `JJ/MM/AAAA`) et formatage SQL `AAAA-MM-JJ`.
6. Exécution d'un audit automatique en mémoire (`verify_integrity`) vérifiant l'unicité des PK, l'absence de FK orphelines et l'absence de colonnes RGPD interdites avant export dans `data/processed/`.

**Sortie attendue en console :**
```text
📊 Table REGIONS  :     19 lignes -> .../data/processed/regions.csv
📊 Table COMMUNES :  34991 lignes -> .../data/processed/communes.csv
📊 Table BIENS    :  34169 lignes -> .../data/processed/biens.csv
📊 Table VENTES   :  34151 lignes -> .../data/processed/ventes.csv
```

---

### Étape 3 — Importer les CSV dans PostgreSQL (`03_import_donnees_postgres.sql` ou DBeaver)

> ⚠️ **Ordre d'import impératif (intégrité des clés étrangères) :**  
> **`1. regions` → `2. communes` → `3. biens` → `4. ventes`**

#### Option A — Import automatisé via CLI `psql`
Depuis la racine `p03-creation-bdd-sql-laplace-immo/`, exécutez [`scripts/03_import_donnees_postgres.sql`](scripts/03_import_donnees_postgres.sql) :

```bash
psql -U postgres -d laplace_immo -f scripts/03_import_donnees_postgres.sql
```

*(Utilise `\copy` côté client avec chemins relatifs + `ANALYZE` final pour actualiser les statistiques de l'optimiseur PostgreSQL.)*

#### Option B — Import graphique via DBeaver (méthode présentée en soutenance)
Pour chacune des 4 tables dans l'ordre (`regions` → `communes` → `biens` → `ventes`) :
1. Clic droit sur la table dans `laplace_immo > Schémas > public > Tables` → **Importer des données** → **CSV**.
2. Sélectionner le fichier correspondant dans `data/processed/`.
3. Configurer : **Séparateur** `,` (virgule) • **Encodage** `UTF-8` • **En-tête** activé (*top*).
4. Vérifier le mapping des colonnes et lancer le chargement.

---

### Étape 4 — Contrôler la volumétrie et l'intégrité référentielle (`04_verification_integrite_donnees.sql`)

Exécutez [`scripts/04_verification_integrite_donnees.sql`](scripts/04_verification_integrite_donnees.sql) :

```bash
psql -U postgres -d laplace_immo -f scripts/04_verification_integrite_donnees.sql
```

**Critères de validation attendus :**
1. **Volumétrie :** `Regions = 19`, `Communes = 34 991`, `Biens = 34 169`, `Ventes = 34 151`.
2. **Intégrité référentielle :** `0` anomalie (`Communes sans région`, `Biens sans commune`, `Ventes sans bien`).
3. **Fenêtre temporelle :** `date_debut = 2020-01-02`, `date_fin = 2020-06-30`, `nb_total_ventes = 34 151`.
4. **Répartition par type :** `Appartement` (`31 378` biens / `31 362` ventes), `Maison` (`2 791` biens / `2 789` ventes).
5. **Qualité métier :** Communes de Corse (`2A`/`2B`) et département `01` correctement conservés en texte ; `0` montant ou surface `<= 0`.

---

### Étape 5 — Exécuter les 12 requêtes d'analyse métier (`05_execution_toutes_analyses.sql`)

- **Toutes les requêtes en une commande via `psql` :**
  ```bash
  psql -U postgres -d laplace_immo -f scripts/05_execution_toutes_analyses.sql
  ```
- **Requête unitaire via `psql` :**
  ```bash
  psql -U postgres -d laplace_immo -f sql_analyses/01_nb_appartements_vendus_1er_semestre_2020.sql
  ```
- **Ou en boucle (Windows PowerShell / Linux-macOS Bash) :**
  ```powershell
  Get-ChildItem sql_analyses\*.sql | Sort-Object Name | ForEach-Object {
      Write-Host "=== $($_.Name) ===" -ForegroundColor Cyan
      psql -U postgres -d laplace_immo -f $_.FullName
  }
  ```
  ```bash
  for f in sql_analyses/*.sql; do
      echo "=== $f ==="
      psql -U postgres -d laplace_immo -f "$f"
  done
  ```
- **Ouverture individuelle dans DBeaver :** ouvrir n'importe quel script de `sql_analyses/` sur la connexion `laplace_immo` et exécuter (`Ctrl+Entrée`).

---

## 🛠️ Points de vigilance techniques & Dépannage

- **Violation de clé étrangère lors de l'import :** Vérifiez strictement l'ordre `regions` → `communes` → `biens` → `ventes`. En cas d'import partiel, relancez [`scripts/01_creation_tables_postgres.sql`](scripts/01_creation_tables_postgres.sql) pour repartir sur des tables propres.
- **Ne pas ré-enregistrer les CSV avec Microsoft Excel :** Excel supprime les zéros initiaux des codes communes (`01001` → `1001`) et altère le format ISO des dates. Utilisez exclusivement les CSV produits par [`scripts/02_etl_excel_to_csv.py`](scripts/02_etl_excel_to_csv.py).
- **Encodage UTF-8 avec BOM (`utf-8-sig`) :** Les CSV par défaut incluent un BOM UTF-8 pour faciliter l'ouverture sous Excel/DBeaver ; sous PostgreSQL, la commande `\copy ... WITH (FORMAT csv, HEADER true, ...)` ignore la ligne d'en-tête et absorbe donc le BOM proprement (n'utilisez pas `HEADER MATCH` sans l'option `--no-bom` lors de l'ETL).
- **Codes corses (`2A`, `2B`) et DROM-COM (6 caractères) :** Les colonnes `code_departement` (`VARCHAR(3)`) et `id_codedep_codecommune` (`VARCHAR(6)`) doivent impérativement rester manipulées en texte (ex. `'06'`, `'2A'`, `'971101'`).
- **Divisions SQL sous PostgreSQL :** Toujours utiliser `::numeric` (Requête 04) ou `* 100.0` (Requêtes 03, 07, 10, 12) pour éviter la division entière qui tronque à `0`, et filtrer `surface_carrez > 0` avant toute division par la surface.
- **Chemins relatifs avec `\copy` et `\i` :** Toujours exécuter `psql -f scripts/03_import_donnees_postgres.sql` et `psql -f scripts/05_execution_toutes_analyses.sql` depuis la racine du dépôt `p03-creation-bdd-sql-laplace-immo/`.
