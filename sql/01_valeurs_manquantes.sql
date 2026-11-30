-- 01 · Valeurs manquantes : NULL, chaînes vides, décision d'imputation

-- Comptage des NULL colonne par colonne (colonnes non nulles : latitude 258, longitude 289,
-- badge_number 312, suspect_age 1 097, victim_age 562, num_arrests 333)
SELECT
    COUNT(*) FILTER (WHERE latitude     IS NULL) AS latitude_null,
    COUNT(*) FILTER (WHERE longitude    IS NULL) AS longitude_null,
    COUNT(*) FILTER (WHERE badge_number IS NULL) AS badge_number_null,
    COUNT(*) FILTER (WHERE suspect_age  IS NULL) AS suspect_age_null,
    COUNT(*) FILTER (WHERE victim_age   IS NULL) AS victim_age_null,
    COUNT(*) FILTER (WHERE num_arrests  IS NULL) AS num_arrests_null
FROM public.incidents;

-- Chaînes vides ou composées uniquement d'espaces
SELECT
    COUNT(*) FILTER (WHERE TRIM(incident_datetime) = '') AS incident_datetime_empty,
    COUNT(*) FILTER (WHERE TRIM(suspect_race)      = '') AS suspect_race_empty,
    COUNT(*) FILTER (WHERE TRIM(severity)          = '') AS severity_empty,
    COUNT(*) FILTER (WHERE TRIM(property_loss_usd) = '') AS property_loss_usd_empty,
    COUNT(*) FILTER (WHERE TRIM(reported_online)   = '') AS reported_online_empty,
    COUNT(*) FILTER (WHERE TRIM(notes)             = '') AS notes_empty
FROM public.incidents;

-- Chaîne vide -> NULL (et suppression des espaces en bordure)
UPDATE public.incidents
SET
    incident_datetime  = NULLIF(TRIM(incident_datetime), ''),
    suspect_id         = NULLIF(TRIM(suspect_id), ''),
    suspect_first_name = NULLIF(TRIM(suspect_first_name), ''),
    suspect_last_name  = NULLIF(TRIM(suspect_last_name), ''),
    suspect_gender     = NULLIF(TRIM(suspect_gender), ''),
    suspect_race       = NULLIF(TRIM(suspect_race), ''),
    victim_id          = NULLIF(TRIM(victim_id), ''),
    victim_first_name  = NULLIF(TRIM(victim_first_name), ''),
    victim_last_name   = NULLIF(TRIM(victim_last_name), ''),
    victim_gender      = NULLIF(TRIM(victim_gender), ''),
    victim_phone       = NULLIF(TRIM(victim_phone), ''),
    weapon_used        = NULLIF(TRIM(weapon_used), ''),
    severity           = NULLIF(TRIM(severity), ''),
    case_status        = NULLIF(TRIM(case_status), ''),
    resolution         = NULLIF(TRIM(resolution), ''),
    property_loss_usd  = NULLIF(TRIM(property_loss_usd), ''),
    reported_online    = NULLIF(TRIM(reported_online), ''),
    notes              = NULLIF(TRIM(notes), '');

-- Pas d'imputation : la médiane (2) est calculée sur des données contenant des valeurs négatives,
-- donc peu fiable. Les valeurs numériques inconnues restent NULL.
SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY num_arrests) AS mediane_arrestations
FROM public.incidents;
