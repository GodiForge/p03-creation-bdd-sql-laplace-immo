# P03 — Base de données immobilière SQL (`Laplace Immo`)

> **Projet Data Engineer — OpenClassrooms (P3)**  
> **Auteur :** Mikael Godinho  
> **Stack :** PostgreSQL • Python (Pandas, NumPy, OpenPyXL) • DBeaver • Modélisation 3NF

---

## 📋 Sommaire

1. [Présentation & Structure du dépôt](#-présentation--structure-du-dépôt)
2. [Modèle relationnel (3NF)](#-modèle-relationnel-3nf)
3. [Pipeline ETL, RGPD & Dictionnaire des données](#-pipeline-etl-rgpd--dictionnaire-des-données)
4. [Les 12 requêtes SQL analytiques](#-les-12-requêtes-sql-analytiques)
5. [Déploiement & Exécution (`00` → `05`)](#-déploiement--exécution-00--05)
6. [Points de vigilance](#-points-de-vigilance)

---

## 📁 Présentation & Structure du dépôt

Ce dépôt contient le pipeline ETL Python, le schéma DDL **PostgreSQL** en **3e Forme Normale (3NF)**, les données normalisées (1er semestre 2020 : `2020-01-02` → `2020-06-30`) et les **12 requêtes SQL analytiques** de la base **Laplace Immo**.

```text
p03-creation-bdd-sql-laplace-immo/
├── .gitignore
├── README.md
├── requirements.txt
├── data/
│   ├── raw/                        # 3 sources Open Data Excel
│   │   ├── Valeurs-foncières.xlsx
│   │   ├── donnees_communes.xlsx
│   │   └── fr-esr-referentiel-geographique.xlsx
│   └── processed/                  # 4 CSV normalisés 3NF
│       ├── regions.csv             # 19 lignes
│       ├── communes.csv            # 34 991 lignes
│       ├── biens.csv               # 34 169 lignes
│       └── ventes.csv              # 34 151 lignes
├── scripts/                        # Ordre d'exécution : 00 -> 05
│   ├── 00_creation_base_postgres.sql
│   ├── 01_creation_tables_postgres.sql
│   ├── 02_etl_excel_to_csv.py
│   ├── 03_import_donnees_postgres.sql
│   ├── 04_verification_integrite_donnees.sql
│   └── 05_execution_toutes_analyses.sql
└── sql_analyses/                   # 12 requêtes métier (01 -> 12)
```

---

## 🗂️ Modèle relationnel (3NF)

Le schéma s'articule autour de **4 tables** reliées par des cardinalités `1..N` : `regions` → `communes` → `biens` → `ventes`.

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

### Choix d'architecture clés
- **PostgreSQL (via DBeaver / `psql`) :** choisi pour le typage décimal exact (`NUMERIC(12,2)` et `NUMERIC(6,2)`), évitant les erreurs d'arrondi flottant, ainsi que le support natif des fonctions de fenêtrage.
- **Clés primaires :**
  - `regions(id_region)` : code officiel INSEE sur 2 caractères.
  - `communes(id_codedep_codecommune)` : clé naturelle concaténée (`code_departement + code_commune`) harmonisée en `VARCHAR(6)` pour couvrir la Métropole (5 car., dont `2A`/`2B`) et les DROM-COM (6 car.).
  - `biens(id_bien)` & `ventes(id_vente)` : identifiants entiers séquentiels générés par l'ETL.

---

## 🛡️ Pipeline ETL, RGPD & Dictionnaire des données

### Conformité RGPD & Nettoyage ([`02_etl_excel_to_csv.py`](scripts/02_etl_excel_to_csv.py))
- **Anonymisation & Minimisation :** aucune donnée personnelle en base ; la colonne `Nom de l'acquereur` présente dans le fichier brut est exclue et un contrôle bloquant (`verify_integrity`) vérifie l'absence de toute colonne nominative avant export.
- **Normalisation texte & dates :** lecture brute en texte (`dtype=str`), préservation des zéros initiaux (`zfill`), filtrage sur `Appartement` et `Maison`, suppression des ventes sans montant ou sans date valide, format ISO `AAAA-MM-JJ`.

### Dictionnaire des données ([`01_creation_tables_postgres.sql`](scripts/01_creation_tables_postgres.sql))

<details>
<summary>Afficher le détail des colonnes et contraintes des 4 tables</summary>

#### `regions` *(source : `fr-esr-referentiel-geographique.xlsx`)*
| Colonne | Type SQL | Clé / Contrainte | Source / Règle |
| :--- | :--- | :--- | :--- |
| `id_region` | `VARCHAR(2)` | **PK**, `NOT NULL` | `reg_code` (unique) |
| `nom_groupe_region` | `VARCHAR(50)` | — | `regrgp_nom` (`IdF`, `Province`, `DROM-COM`) |
| `nom_region` | `VARCHAR(100)` | `NOT NULL` | `reg_nom` |

#### `communes` *(source : `donnees_communes.xlsx`)*
| Colonne | Type SQL | Clé / Contrainte | Source / Règle |
| :--- | :--- | :--- | :--- |
| `id_codedep_codecommune` | `VARCHAR(6)` | **PK**, `NOT NULL` | `CODDEP + CODCOM` |
| `code_departement` | `VARCHAR(3)` | `NOT NULL` | `CODDEP` (`zfill(2)`, gère `2A`/`2B` et DOM) |
| `code_commune` | `VARCHAR(3)` | `NOT NULL` | `CODCOM` (`zfill(3)`) |
| `nom_commune` | `VARCHAR(100)` | `NOT NULL` | `COM` |
| `population_totale` | `INTEGER` | `>= 0` | `PTOT` |
| `id_region` | `VARCHAR(2)` | **FK**, `NOT NULL` | `CODREG` → `regions(id_region)` |

#### `biens` *(source : `Valeurs-foncières.xlsx`)*
| Colonne | Type SQL | Clé / Contrainte | Source / Règle |
| :--- | :--- | :--- | :--- |
| `id_bien` | `INTEGER` | **PK**, `NOT NULL` | Séquence générée (`1..34169`) |
| `id_codedep_codecommune` | `VARCHAR(6)` | **FK**, `NOT NULL` | `Code departement + Code commune` |
| `no_voie` | `INTEGER` | `> 0` | `No voie` |
| `btq` | `VARCHAR(5)` | — | `B/T/Q` (`B`, `T`, `Q`…) |
| `type_de_voie` | `VARCHAR(20)` | — | `Type de voie` (`RUE`, `BD`, `AV`…) |
| `voie` | `VARCHAR(100)` | — | `Voie` |
| `total_piece` | `INTEGER` | `>= 0` | `Nombre pieces principales` |
| `surface_carrez` | `NUMERIC(6,2)` | `> 0` | `Surface Carrez du 1er lot` |
| `surface_local` | `INTEGER` | `> 0` | `Surface reelle bati` |
| `type_local` | `VARCHAR(50)` | `NOT NULL` | `Appartement` ou `Maison` uniquement |

#### `ventes` *(source : `Valeurs-foncières.xlsx`)*
| Colonne | Type SQL | Clé / Contrainte | Source / Règle |
| :--- | :--- | :--- | :--- |
| `id_vente` | `INTEGER` | **PK**, `NOT NULL` | Séquence générée |
| `id_bien` | `INTEGER` | **FK**, `NOT NULL` | → `biens(id_bien)` |
| `date` | `DATE` | `NOT NULL` | `Date mutation` (`AAAA-MM-JJ`) |
| `valeur_fonciere` | `NUMERIC(12,2)` | `NOT NULL`, `> 0` | `Valeur fonciere` (en €) |

</details>

### Volumétrie & Contrôle d'intégrité
| Table | Lignes | Répartition / Remarque |
| :--- | :---: | :--- |
| `regions` | **19** | Métropole + DROM-COM |
| `communes` | **34 991** | `0` orphelin, `0` perte de zéro initial |
| `biens` | **34 169** | `31 378` Appartements • `2 791` Maisons |
| `ventes` | **34 151** | `31 362` Appart. • `2 789` Maisons *(18 lignes sans prix écartées)* |

---

## 📊 Les 12 requêtes SQL analytiques

| # | Besoin métier & Script | Technique clé | Résultat principal |
| :---: | :--- | :--- | :--- |
| **01** | Appartements vendus au S1 2020 ([SQL](sql_analyses/01_nb_appartements_vendus_1er_semestre_2020.sql)) | `COUNT(*)` + `WHERE` direct | **31 362** ventes |
| **02** | Ventes d'appartements par région ([SQL](sql_analyses/02_nb_ventes_appartement_par_region_1er_semestre_2020.sql)) | 3 `JOIN` PK/FK + `GROUP BY` | **17 régions** (`IdF` : 13 989) |
| **03** | Répartition par nb de pièces ([SQL](sql_analyses/03_proportion_ventes_appartements_par_nb_pieces.sql)) | `SUM(COUNT(...)) OVER()` | T2 **31,16 %**, T3 **28,59 %** |
| **04** | Top 10 départements (prix/m²) ([SQL](sql_analyses/04_liste_top10_dep_ou_prix_au_m2_plus_eleve.sql)) | Moyenne pondérée `SUM/SUM` | **75** (`11 912,44 €/m²`), **92** (`7 238,19`) |
| **05** | Prix moyen au m² maison en IdF ([SQL](sql_analyses/05_prix_moyen_m2_maison_en_idf.sql)) | `AVG` + garde `surface_carrez > 0` | **3 745,09 €/m²** |
| **06** | Top 10 appartements les plus chers ([SQL](sql_analyses/06_top10_appartements_plus_chers_avec_region_et_nb_m2.sql)) | Audit outliers via `id_bien` | **10 en IdF** (`9,0 M€` → `6,6 M€`) |
| **07** | Évolution des ventes T1 → T2 2020 ([SQL](sql_analyses/07_tx_evol_du_nb_ventes_entre_1er_et_2nd_trimestre_2020.sql)) | Double CTE `T1` / `T2` | **+3,66 %** (`16 769` → `17 382`) |
| **08** | Prix/m² par région (appart. > 4 p.) ([SQL](sql_analyses/08_classement_regions_par_prix_m2_appartements_de_plus_de_4_pieces.sql)) | `WHERE total_piece > 4` amont | **15 régions** (`IdF` : `8 770,44 €/m²`) |
| **09** | Communes ≥ 50 ventes au T1 2020 ([SQL](sql_analyses/09_liste_des_communes_avec_au_moins_50_ventes_au_1er_trimestre.sql)) | `WHERE` (date) + `HAVING` (seuil) | **48 communes** (`Paris 17e` : 228) |
| **10** | Écart prix/m² entre T2 et T3 ([SQL](sql_analyses/10_diff_en_pourcent_du_prix_au_m2_entre_un_T2_et_T3_appartements.sql)) | Double CTE `Prix_2P` / `Prix_3P` | **-12,40 %** (`4 908,57` vs `4 299,88`) |
| **11** | Top 3 communes (06, 13, 33, 59, 69) ([SQL](sql_analyses/11_moyenne_des_valeurs_foncieres_top_3_des_communes_des_dep_06_13_33_59_69.sql)) | `ROW_NUMBER() OVER(PARTITION BY)` | **15 lignes** (3 par département) |
| **12** | Top 20 (> 10k hab.) ventes / 1 000 hab. ([SQL](sql_analyses/12_top20_communes_plus_10k_habitants_transactions_pour_1k_habitants.sql)) | Filtre `population_totale > 10000` | **20 communes** (`Paris 2e` : 5,84) |

<details>
<summary>Afficher les résultats détaillés des requêtes multi-lignes (Q02, Q03, Q04, Q06, Q08, Q11, Q12)</summary>

- **Q02 (17 régions) :** `Ile-de-France` (13 989), `PACA` (3 645), `Auvergne-Rhône-Alpes` (3 253), `Nouvelle-Aquitaine` (1 931), `Occitanie` (1 640), `Pays de la Loire` (1 357), `Hauts-de-France` (1 252), `Grand Est` (984), `Bretagne` (983), `Normandie` (861), `Centre-Val de Loire` (695), `Bourgogne-Franche-Comté` (376), `Corse` (222), `Martinique` (94), `La Réunion` (44), `Guyane` (34), `Guadeloupe` (2).
- **Q03 (pièces) :** `0p` 30 (0,10 %), `1p` 6 736 (21,48 %), `2p` 9 773 (31,16 %), `3p` 8 966 (28,59 %), `4p` 4 458 (14,21 %), `5p` 1 114 (3,55 %), `6p` 203 (0,65 %), `7p` 54 (0,17 %), `8p` 17 (0,05 %), `9p` 8 (0,03 %), `10p` 2 (0,01 %), `11p` 1 (0,00 %).
- **Q04 (Top 10 déps) :** `75` (11 912,44), `92` (7 238,19), `94` (4 832,75), `06` (4 591,13), `74` (4 159,22), `93` (4 074,47), `78` (4 002,16), `69` (3 893,50), `2A` (3 764,55), `33` (3 567,93 €/m²).
- **Q06 (Top 10 prix) :** `30603` (9,10 m² — 9 000 000 €), `5261` (64,00 m² — 8 600 000 €), `3625` (20,55 m² — 8 577 713 €), `7602` (42,77 m² — 7 620 000 €), `9988` (253,30 m² — 7 600 000 €), `17823` (139,90 m² — 7 535 000 €), `410` (360,95 m² — 7 420 000 €), `16357` (595,00 m² — 7 200 000 €), `1924` (122,56 m² — 7 050 000 €), `19161` (79,38 m² — 6 600 000 €).
- **Q08 (> 4 pièces) :** `Ile-de-France` (8 770,44), `La Réunion` (3 641,81), `PACA` (3 587,65), `Corse` (3 104,88), `Auvergne-Rhône-Alpes` (2 891,38), `Nouvelle-Aquitaine` (2 465,48), `Bretagne` (2 412,05), `Pays de la Loire` (2 315,76), `Hauts-de-France` (2 189,93), `Occitanie` (2 097,23), `Normandie` (2 015,77), `Grand Est` (1 540,89), `Centre-Val de Loire` (1 453,11), `Bourgogne-Franche-Comté` (1 251,19), `Martinique` (573,48 €/m²).
- **Q11 (Top 3 par dép.) :**
  - `06` : Saint-Jean-Cap-Ferrat (968 750 €), Eze (655 000 €), Mouans-Sartoux (476 898,10 €)
  - `13` : Gignac-la-Nerthe (330 000 €), Saint-Savournin (314 425 €), Cassis (313 416,88 €)
  - `33` : Lège-Cap-Ferret (549 500,64 €), Vayres (335 000 €), Arcachon (307 435,93 €)
  - `59` : Bersée (433 202 €), Cysoing (408 550 €), Halluin (322 250 €)
  - `69` : Ville-sur-Jarnioux (485 300 €), Lyon 2e (455 217,27 €), Lyon 6e (426 968,25 €)
- **Q12 (Top 20 pour 1 000 hab.) :** `Paris 2e` (5,84), `Paris 1er` (4,86), `Paris 3e` (4,69), `Arcachon` (4,62), `La Baule-Escoublac` (4,58), `Paris 4e` (4,05), `Roquebrune-Cap-Martin` (3,99), `Paris 8e` (3,83), `Sanary-sur-Mer` (3,50), `Paris 9e` (3,43), `La Londe-les-Maures` (3,43), `Paris 6e` (3,38), `Saint-Cyr-sur-Mer` (3,16), `Chantilly` (3,13), `Pornichet` (3,06), `Saint-Mandé` (3,06), `Paris 10e` (3,04), `Menton` (2,94), `Saint-Hilaire-de-Riez` (2,87), `Vincennes` (2,81).

</details>

---

## 🚀 Déploiement & Exécution (`00` → `05`)

### Prérequis
| Outil | Version | Rôle |
| :--- | :--- | :--- |
| **PostgreSQL** | `>= 14` | Base `laplace_immo` |
| **Python** | `>= 3.9` | Pipeline ETL ([`requirements.txt`](requirements.txt)) |
| **DBeaver** ou **`psql`** | `>= 24` / CLI | Import CSV et requêtes SQL |

### Étape 0 — Environnement Python & base PostgreSQL
Exécutez toutes les commandes depuis la racine du dépôt :

```powershell
# Windows (PowerShell)
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

```bash
# Linux / macOS
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

Créer la base cible `laplace_immo` ([`00_creation_base_postgres.sql`](scripts/00_creation_base_postgres.sql)) :
```bash
psql -U postgres -d postgres -f scripts/00_creation_base_postgres.sql
```
*(Alternative DBeaver : clic droit sur Bases de données → Créer → `laplace_immo`, encodage `UTF8`.)*

### Étape 1 — Créer les tables 3NF ([`01_creation_tables_postgres.sql`](scripts/01_creation_tables_postgres.sql))
```bash
psql -U postgres -d laplace_immo -f scripts/01_creation_tables_postgres.sql
```

### Étape 2 — Régénérer les CSV *(optionnel)* ([`02_etl_excel_to_csv.py`](scripts/02_etl_excel_to_csv.py))
Les 4 CSV normalisés sont déjà présents dans `data/processed/`. Pour les régénérer depuis `data/raw/` :
```bash
python scripts/02_etl_excel_to_csv.py
```
*(Option `--no-bom` pour générer de l'UTF-8 sans BOM.)*

### Étape 3 — Importer les CSV ([`03_import_donnees_postgres.sql`](scripts/03_import_donnees_postgres.sql))
> Ordre obligatoire : **`regions` → `communes` → `biens` → `ventes`**.

```bash
psql -U postgres -d laplace_immo -f scripts/03_import_donnees_postgres.sql
```
*(Via DBeaver : sur chaque table dans l'ordre, Importer des données → CSV, séparateur `,`, encodage `UTF-8`, en-tête activé.)*

### Étape 4 — Contrôler l'intégrité ([`04_verification_integrite_donnees.sql`](scripts/04_verification_integrite_donnees.sql))
```bash
psql -U postgres -d laplace_immo -f scripts/04_verification_integrite_donnees.sql
```
Attendu : `19 / 34 991 / 34 169 / 34 151` lignes, `0` orphelin FK, période `2020-01-02` → `2020-06-30`.

### Étape 5 — Exécuter les analyses ([`05_execution_toutes_analyses.sql`](scripts/05_execution_toutes_analyses.sql))
```bash
# Toutes les 12 requêtes d'un coup
psql -U postgres -d laplace_immo -f scripts/05_execution_toutes_analyses.sql

# Ou une requête unitaire
psql -U postgres -d laplace_immo -f sql_analyses/<nom_requete>.sql
```

---

## 🛠️ Points de vigilance

- **Ne pas ré-enregistrer les CSV sous Excel :** Excel supprime les zéros initiaux (`01001` → `1001`) et altère les dates ISO.
- **Encodage UTF-8 avec BOM :** `\copy` absorbe le BOM sur la ligne d'en-tête avec `HEADER true` ; ne pas utiliser `HEADER MATCH` sans `--no-bom`.
- **Divisions SQL :** conserver `::numeric` ou `* 100.0` et `surface_carrez > 0` pour éviter la division entière sous PostgreSQL.
- **Chemins relatifs :** exécuter `03_import_donnees_postgres.sql` et `05_execution_toutes_analyses.sql` depuis la racine du dépôt.
