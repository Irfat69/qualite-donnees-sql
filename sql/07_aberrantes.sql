-- 07 · Valeurs aberrantes géographiques

SELECT
    COUNT(*) FILTER (WHERE latitude  NOT BETWEEN -90  AND 90)  AS latitude_invalide,   -- 176 (ex. 170.28)
    COUNT(*) FILTER (WHERE longitude NOT BETWEEN -180 AND 180) AS longitude_invalide   -- 0
FROM public.incidents;

-- Une inversion latitude/longitude n'est pas systématiquement plausible : on ne devine pas, on met NULL.
UPDATE public.incidents SET latitude = NULL WHERE latitude NOT BETWEEN -90 AND 90;
