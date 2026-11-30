-- 08 · Nouvelles variables

ALTER TABLE public.incidents
    ADD COLUMN officer_full_name       VARCHAR(101),
    ADD COLUMN suspect_full_name       VARCHAR(101),
    ADD COLUMN victim_full_name        VARCHAR(101),
    ADD COLUMN victim_age_group        VARCHAR(10),
    ADD COLUMN crime_type_standardized VARCHAR(50);

-- NULLIF : prénom et nom tous deux NULL -> NULL plutôt qu'une chaîne vide
UPDATE public.incidents
SET officer_full_name = NULLIF(CONCAT_WS(' ', officer_first_name, officer_last_name), ''),
    suspect_full_name = NULLIF(CONCAT_WS(' ', suspect_first_name, suspect_last_name), ''),
    victim_full_name  = NULLIF(CONCAT_WS(' ', victim_first_name,  victim_last_name),  '');

UPDATE public.incidents
SET victim_age_group = CASE
    WHEN victim_age IS NULL THEN 'Unknown'
    WHEN victim_age < 18    THEN 'Minor'
    WHEN victim_age < 65    THEN 'Adult'
    ELSE 'Senior'
END;

-- Fautes de frappe et synonymes regroupés ; les espaces multiples sont réduits avant comparaison.
UPDATE public.incidents
SET crime_type_standardized = CASE
    WHEN REGEXP_REPLACE(LOWER(TRIM(crime_type)), '\s+', ' ', 'g') IN
         ('burglary', 'breaking and entering', 'breaking & entering', 'b&e', 'burglry') THEN 'Burglary'
    WHEN REGEXP_REPLACE(LOWER(TRIM(crime_type)), '\s+', ' ', 'g') IN
         ('robbery', 'armed robbery', 'roberry', 'robbry')                             THEN 'Robbery'
    WHEN REGEXP_REPLACE(LOWER(TRIM(crime_type)), '\s+', ' ', 'g') IN
         ('assault', 'physical assault', 'asslt')                                      THEN 'Assault'
    ELSE TRIM(crime_type)
END;
