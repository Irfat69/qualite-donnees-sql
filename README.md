# Qualité des données en SQL : nettoyage d'une table d'incidents

Projet universitaire de l'UE *Intégration et qualité des données* (Master 2 Data Science, Université Lyon 1).
On part d'une table de **5 250 incidents criminels simulés**, volontairement abîmée (doublons, formats de date mélangés, valeurs impossibles, libellés incohérents). L'objectif est d'en faire une table fiable, **uniquement en SQL sous PostgreSQL**.

**Principe suivi :** une valeur inconnue reste `NULL`. On corrige ce qui peut l'être de façon certaine, on n'invente aucune valeur et chaque décision irréversible est justifiée.

## Avant / après

| Indicateur | Avant | Après |
|---|---:|---:|
| Lignes | 5 250 | **5 050** |
| Doublons exacts | 200 | 0 (clé primaire ajoutée) |
| Formats de date | 3 formats + texte | 1 `TIMESTAMP` |
| Âges hors [0 ; 120] (suspects / victimes) | 323 / 389 | 0 / 0 |
| Arrestations négatives | 175 | 0 |
| Pertes financières négatives | 195 | 0 |
| Montants mal formés (`6674.17.0`) | 136 | 0 |
| Latitudes hors [-90 ; 90] | 176 | 0 |
| `severity` hors référentiel | nombreuses variantes | `High` / `Medium` / `Low` / `NULL` |
| Colonnes | 33 | 38 (5 variables dérivées) |

## Les étapes

| Script | Étape | Points clés |
|---|---|---|
| [`00_creation_import.sql`](sql/00_creation_import.sql) | Import | Table brute en `TEXT`, `\copy` du CSV, copie de sauvegarde |
| [`01_valeurs_manquantes.sql`](sql/01_valeurs_manquantes.sql) | Valeurs manquantes | `COUNT(*) FILTER`, chaînes vides → `NULL` avec `NULLIF(TRIM(...), '')`, pas d'imputation |
| [`02_doublons.sql`](sql/02_doublons.sql) | Doublons | `ROW_NUMBER() OVER (PARTITION BY ROW(t.*))`, suppression par `ctid`, `PRIMARY KEY` |
| [`03_categories.sql`](sql/03_categories.sql) | Catégories | `CASE WHEN` sur `LOWER(TRIM(...))` pour `severity`, `case_status` et `reported_online` |
| [`04_casse_espaces.sql`](sql/04_casse_espaces.sql) | Casse | `IS DISTINCT FROM INITCAP(TRIM(...))` |
| [`05_types.sql`](sql/05_types.sql) | Types | `INTEGER`, `NUMERIC(12,2)` et `BOOLEAN`, après neutralisation des valeurs incompatibles |
| [`06_dates.sql`](sql/06_dates.sql) | Dates | 3 formats détectés par regex, contrôle calendaire (années bissextiles), conversion en `TIMESTAMP` |
| [`07_aberrantes.sql`](sql/07_aberrantes.sql) | Aberrantes | Latitudes impossibles → `NULL` (pas d'inversion devinée) |
| [`08_variables_derivees.sql`](sql/08_variables_derivees.sql) | Nouvelles variables | Noms complets, tranche d'âge, type de crime harmonisé (fautes de frappe regroupées) |
| [`09_validation.sql`](sql/09_validation.sql) | Validation | Tous les compteurs d'anomalies doivent valoir 0 |

### Exemple : jour ou mois en premier ?

Les dates arrivent sous trois formes : `2024-01-25 14:30:00`, `11/15/2020 19:01` et `15-06-2024`. Pour savoir si le premier nombre est le jour ou le mois, on regarde sa valeur maximale : avec `/`, il ne dépasse jamais 12 (c'est donc le mois, format US) ; avec `-`, il monte jusqu'à 31 (c'est donc le jour).

```sql
ALTER TABLE incidents ALTER COLUMN incident_datetime TYPE TIMESTAMP USING CASE
    WHEN incident_datetime ~ '^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$' THEN incident_datetime::TIMESTAMP
    WHEN incident_datetime ~ '^\d{2}-\d{2}-\d{4}$'                  THEN TO_DATE(incident_datetime, 'DD-MM-YYYY')::TIMESTAMP
    WHEN incident_datetime ~ '^\d{2}/\d{2}/\d{4} \d{2}:\d{2}$'       THEN TO_DATE(SPLIT_PART(incident_datetime, ' ', 1), 'MM/DD/YYYY')
                                                                        + SPLIT_PART(incident_datetime, ' ', 2)::TIME
END;
```

Résultat : 4 721 dates converties et 329 restées `NULL`.

## Rejouer le nettoyage

Il faut PostgreSQL 14 ou plus récent. Depuis la racine du dépôt :

```bash
createdb incidents
for f in sql/*.sql; do psql -v ON_ERROR_STOP=1 -d incidents -f "$f"; done
```

Avec **DBeaver**, importez `data/incidents.csv` dans la table créée par le script `00` (clic droit > *Importer des données*), puis exécutez les scripts `01` à `09` dans l'ordre (`Alt+X`).

Les scripts ont été vérifiés de bout en bout sur PostgreSQL 16 et retrouvent tous les chiffres ci-dessus.

## Limites

- Les dates sans heure sont placées à `00:00` : il faut lire « heure inconnue », pas « minuit ».
- L'harmonisation de `crime_type` est volontairement partielle (vols, cambriolages et agressions uniquement).
- Les latitudes impossibles ne sont pas réparées : une inversion latitude/longitude n'était pas systématiquement plausible.

**Stack :** PostgreSQL 16, DBeaver, SQL (regex, fonctions de fenêtrage, `FILTER`, `ALTER TYPE ... USING`).
