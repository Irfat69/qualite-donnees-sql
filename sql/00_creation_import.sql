-- 00 · Création de la table brute et import du CSV (à lancer depuis la racine du dépôt)
-- Les colonnes textuelles restent en TEXT : les conversions de type se font après nettoyage (script 05).
DROP TABLE IF EXISTS public.incidents, public.incidents_backup;

CREATE TABLE public.incidents (
    incident_id        TEXT,
    crime_type         TEXT,
    district           TEXT,
    city               TEXT,
    state              TEXT,
    address            TEXT,
    latitude           REAL,
    longitude          REAL,
    incident_datetime  TEXT,
    officer_id         TEXT,
    officer_first_name TEXT,
    officer_last_name  TEXT,
    badge_number       INTEGER,
    suspect_id         TEXT,
    suspect_first_name TEXT,
    suspect_last_name  TEXT,
    suspect_age        DOUBLE PRECISION,
    suspect_gender     TEXT,
    suspect_race       TEXT,
    victim_id          TEXT,
    victim_first_name  TEXT,
    victim_last_name   TEXT,
    victim_age         DOUBLE PRECISION,
    victim_gender      TEXT,
    victim_phone       TEXT,
    weapon_used        TEXT,
    severity           TEXT,
    case_status        TEXT,
    resolution         TEXT,
    num_arrests        DOUBLE PRECISION,
    property_loss_usd  TEXT,
    reported_online    TEXT,
    notes              TEXT
);

-- Dans DBeaver : clic droit sur la table > Importer des données > CSV.
\copy public.incidents FROM 'data/incidents.csv' WITH (FORMAT csv, HEADER true)

SELECT COUNT(*) AS total_initial FROM public.incidents;  -- 5 250

-- Copie de sauvegarde avant toute modification
CREATE TABLE public.incidents_backup AS SELECT * FROM public.incidents;
