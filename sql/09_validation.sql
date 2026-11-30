-- 09 · Contrôles finaux : toutes les lignes « invalides » doivent valoir 0

SELECT
    (SELECT COUNT(*) FROM public.incidents)                                                AS total_lignes,          -- 5 050
    (SELECT COUNT(*) - COUNT(DISTINCT incident_id) FROM public.incidents)                  AS doublons,
    COUNT(*) FILTER (WHERE suspect_age NOT BETWEEN 0 AND 120)                              AS suspect_age_invalide,
    COUNT(*) FILTER (WHERE victim_age  NOT BETWEEN 0 AND 120)                              AS victim_age_invalide,
    COUNT(*) FILTER (WHERE latitude    NOT BETWEEN -90  AND 90)                            AS latitude_invalide,
    COUNT(*) FILTER (WHERE longitude   NOT BETWEEN -180 AND 180)                           AS longitude_invalide,
    COUNT(*) FILTER (WHERE num_arrests < 0)                                                AS arrestations_invalides,
    COUNT(*) FILTER (WHERE property_loss_usd < 0)                                          AS pertes_invalides,
    COUNT(*) FILTER (WHERE severity NOT IN ('High', 'Medium', 'Low'))                      AS severity_invalide,
    COUNT(*) FILTER (WHERE case_status NOT IN ('Open', 'Closed', 'Pending'))               AS case_status_invalide
FROM public.incidents;

SELECT reported_online, COUNT(*) FROM public.incidents GROUP BY 1 ORDER BY 1;  -- TRUE 2 263 · FALSE 2 301 · NULL 486

SELECT pg_typeof(incident_datetime) AS type_date,
       COUNT(incident_datetime)     AS dates_renseignees,   -- 4 721
       COUNT(*) - COUNT(incident_datetime) AS dates_null    -- 329
FROM public.incidents
GROUP BY 1;
