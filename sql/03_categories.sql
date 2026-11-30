-- 03 · Standardisation des valeurs catégorielles (valeur non reconnue -> NULL)

UPDATE public.incidents
SET severity = CASE
    WHEN LOWER(TRIM(severity)) IN ('high', 'high severity')             THEN 'High'
    WHEN LOWER(TRIM(severity)) IN ('medium', 'med', 'medium severity')  THEN 'Medium'
    WHEN LOWER(TRIM(severity)) IN ('low', 'low severity')               THEN 'Low'
    ELSE NULL
END;

-- « Investigation » seul n'est pas assimilé à Pending : le sujet n'autorise que « under investigation ».
UPDATE public.incidents
SET case_status = CASE
    WHEN LOWER(TRIM(case_status)) IN ('open', 'opened', 'active')                        THEN 'Open'
    WHEN LOWER(TRIM(case_status)) IN ('closed', 'close', 'resolved')                     THEN 'Closed'
    WHEN LOWER(TRIM(case_status)) IN ('pending', 'in progress', 'under investigation')  THEN 'Pending'
    ELSE NULL
END;

UPDATE public.incidents
SET reported_online = CASE
    WHEN LOWER(TRIM(reported_online)) IN ('yes', 'y', 'true', '1')  THEN 'Yes'
    WHEN LOWER(TRIM(reported_online)) IN ('no', 'n', 'false', '0')  THEN 'No'
    ELSE NULL
END;

SELECT severity, COUNT(*) FROM public.incidents GROUP BY severity ORDER BY severity;
