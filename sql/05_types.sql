-- 05 · Conversion des types (après traitement des valeurs incompatibles)

-- Âges hors [0 ; 120] et arrestations négatives -> NULL (impossible de reconstituer la vraie valeur)
UPDATE public.incidents SET suspect_age = NULL WHERE suspect_age < 0 OR suspect_age > 120;
UPDATE public.incidents SET victim_age  = NULL WHERE victim_age  < 0 OR victim_age  > 120;
UPDATE public.incidents SET num_arrests = NULL WHERE num_arrests < 0;

-- Contrôle : aucune décimale réelle (51.0 -> 51) avant de passer en INTEGER
SELECT COUNT(*) AS ages_decimaux
FROM public.incidents
WHERE suspect_age <> ROUND(suspect_age) OR victim_age <> ROUND(victim_age) OR num_arrests <> ROUND(num_arrests);

ALTER TABLE public.incidents
    ALTER COLUMN suspect_age TYPE INTEGER USING ROUND(suspect_age)::INTEGER,
    ALTER COLUMN victim_age  TYPE INTEGER USING ROUND(victim_age)::INTEGER,
    ALTER COLUMN num_arrests TYPE INTEGER USING ROUND(num_arrests)::INTEGER;

-- property_loss_usd : 136 montants au format « 6674.17.0 », réparables en retirant le « .0 » final
SELECT COUNT(*) AS formats_invalides
FROM public.incidents
WHERE property_loss_usd !~ '^[+-]?[0-9]+([.][0-9]+)?$';

UPDATE public.incidents
SET property_loss_usd = REGEXP_REPLACE(property_loss_usd, '\.0$', '')
WHERE property_loss_usd ~ '^[+-]?[0-9]+\.[0-9]+\.0$';

-- 195 pertes négatives -> NULL
UPDATE public.incidents SET property_loss_usd = NULL WHERE property_loss_usd::NUMERIC < 0;

ALTER TABLE public.incidents
    ALTER COLUMN property_loss_usd TYPE NUMERIC(12,2) USING property_loss_usd::NUMERIC(12,2);

ALTER TABLE public.incidents
    ALTER COLUMN reported_online TYPE BOOLEAN USING CASE
        WHEN reported_online = 'Yes' THEN TRUE
        WHEN reported_online = 'No'  THEN FALSE
    END;
