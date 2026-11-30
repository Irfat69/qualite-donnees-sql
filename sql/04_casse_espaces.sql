-- 04 · Casse et espaces (INITCAP + TRIM)

SELECT
    COUNT(*) FILTER (WHERE city               IS DISTINCT FROM INITCAP(TRIM(city)))               AS city,
    COUNT(*) FILTER (WHERE district           IS DISTINCT FROM INITCAP(TRIM(district)))           AS district,
    COUNT(*) FILTER (WHERE officer_first_name IS DISTINCT FROM INITCAP(TRIM(officer_first_name))) AS officer_first,
    COUNT(*) FILTER (WHERE officer_last_name  IS DISTINCT FROM INITCAP(TRIM(officer_last_name)))  AS officer_last,
    COUNT(*) FILTER (WHERE suspect_first_name IS DISTINCT FROM INITCAP(TRIM(suspect_first_name))) AS suspect_first,
    COUNT(*) FILTER (WHERE suspect_last_name  IS DISTINCT FROM INITCAP(TRIM(suspect_last_name)))  AS suspect_last,
    COUNT(*) FILTER (WHERE victim_first_name  IS DISTINCT FROM INITCAP(TRIM(victim_first_name)))  AS victim_first,
    COUNT(*) FILTER (WHERE victim_last_name   IS DISTINCT FROM INITCAP(TRIM(victim_last_name)))   AS victim_last
FROM public.incidents;

-- Seules ces deux colonnes avaient des valeurs à corriger
UPDATE public.incidents
SET district = INITCAP(TRIM(district))
WHERE district IS DISTINCT FROM INITCAP(TRIM(district));

UPDATE public.incidents
SET officer_first_name = INITCAP(TRIM(officer_first_name))
WHERE officer_first_name IS DISTINCT FROM INITCAP(TRIM(officer_first_name));
