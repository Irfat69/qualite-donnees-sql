-- 06 · Dates : trois formats coexistent, conversion en un seul TIMESTAMP

-- Repérage des formats (4 357 standard, 157 DD-MM-YYYY, 207 MM/DD/YYYY HH:MI, 329 NULL)
SELECT CASE
        WHEN incident_datetime IS NULL                                                       THEN '(NULL)'
        WHEN incident_datetime ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$'  THEN 'YYYY-MM-DD HH:MI:SS'
        WHEN incident_datetime ~ '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'                              THEN 'DD-MM-YYYY'
        WHEN incident_datetime ~ '^[0-9]{2}/[0-9]{2}/[0-9]{4} [0-9]{2}:[0-9]{2}$'            THEN 'MM/DD/YYYY HH:MI'
        ELSE 'Autre'
    END AS format_date,
    COUNT(*) AS occurrences
FROM public.incidents
GROUP BY 1 ORDER BY 2 DESC;

-- Jour ou mois en premier ? Un mois ne dépasse jamais 12 :
-- le premier nombre vaut au plus 12 avec « / » (donc mois) et monte jusqu'à 31 avec « - » (donc jour).
SELECT
    MAX(SPLIT_PART(incident_datetime, '/', 1)::INT) FILTER (WHERE incident_datetime ~ '^[0-9]{2}/') AS max_premier_nombre_slash,
    MAX(SPLIT_PART(incident_datetime, '-', 1)::INT) FILTER (WHERE incident_datetime ~ '^[0-9]{2}-') AS max_premier_nombre_tiret
FROM public.incidents;

-- Contrôle calendaire (jours par mois, années bissextiles) : 0 date invalide attendue
WITH dates_iso AS (
    SELECT CASE
        WHEN incident_datetime ~ '^[0-9]{4}-' THEN LEFT(incident_datetime, 10)
        WHEN incident_datetime ~ '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
            THEN SUBSTRING(incident_datetime, 7, 4) || '-' || SUBSTRING(incident_datetime, 4, 2) || '-' || LEFT(incident_datetime, 2)
        WHEN incident_datetime ~ '^[0-9]{2}/'
            THEN SUBSTRING(incident_datetime, 7, 4) || '-' || LEFT(incident_datetime, 2) || '-' || SUBSTRING(incident_datetime, 4, 2)
    END AS d
    FROM public.incidents
), parties AS (
    SELECT SUBSTRING(d, 1, 4)::INT AS annee, SUBSTRING(d, 6, 2)::INT AS mois, SUBSTRING(d, 9, 2)::INT AS jour
    FROM dates_iso WHERE d IS NOT NULL
)
SELECT COUNT(*) AS dates_calendaires_invalides
FROM parties
WHERE mois NOT BETWEEN 1 AND 12
   OR jour < 1
   OR jour > CASE
        WHEN mois IN (1,3,5,7,8,10,12) THEN 31
        WHEN mois IN (4,6,9,11)        THEN 30
        WHEN annee % 400 = 0 OR (annee % 4 = 0 AND annee % 100 <> 0) THEN 29
        ELSE 28
      END;

-- Conversion. Les dates sans heure sont placées à minuit : heure inconnue, pas heure réelle.
ALTER TABLE public.incidents
ALTER COLUMN incident_datetime TYPE TIMESTAMP USING CASE
    WHEN incident_datetime ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$'
        THEN incident_datetime::TIMESTAMP
    WHEN incident_datetime ~ '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
        THEN TO_DATE(incident_datetime, 'DD-MM-YYYY')::TIMESTAMP
    WHEN incident_datetime ~ '^[0-9]{2}/[0-9]{2}/[0-9]{4} [0-9]{2}:[0-9]{2}$'
        THEN TO_DATE(SPLIT_PART(incident_datetime, ' ', 1), 'MM/DD/YYYY') + SPLIT_PART(incident_datetime, ' ', 2)::TIME
END;
