-- 02 · Doublons

-- 200 identifiants apparaissent deux fois
SELECT COUNT(*) AS identifiants_dupliques
FROM (SELECT incident_id FROM public.incidents GROUP BY incident_id HAVING COUNT(*) > 1) d;

-- ... et ces 200 copies sont identiques sur les 33 colonnes : on peut en garder une seule
SELECT COUNT(*) AS lignes_identiques
FROM (
    SELECT ROW_NUMBER() OVER (PARTITION BY ROW(incidents.*) ORDER BY incident_id) AS rn
    FROM public.incidents
) d
WHERE rn > 1;

-- Suppression des copies (ctid sert uniquement à départager des lignes identiques)
DELETE FROM public.incidents a
USING public.incidents b
WHERE a.incident_id = b.incident_id
  AND a.ctid > b.ctid;

SELECT COUNT(*) AS total_apres_dedoublonnage FROM public.incidents;  -- 5 050

-- Empêcher de futurs doublons
ALTER TABLE public.incidents ADD CONSTRAINT incidents_pkey PRIMARY KEY (incident_id);
