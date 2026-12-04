-- ======================================================================================
-- Lista A001: agregar "Arnés" y "ATS" al grupo EPP
-- Ejecutar en Supabase → SQL Editor
-- ======================================================================================
--
-- La app ya trae Arnés y ATS en la lista base. Este script solo hace falta si el admin
-- ya guardó la lista en la base de datos (botón "Guardar lista base y editar"): en ese
-- caso la app usa las filas de checklist_a001_items y no la lista base.
--
--   · Si la tabla está vacía NO inserta nada (se seguiría usando la lista base de la app,
--     que ya incluye ambos elementos; insertar dos filas la ocultaría).
--   · Si "Arnés" o "ATS" ya existen (con cualquier id), no los duplica.
--   · Es seguro correrlo más de una vez.
-- ======================================================================================

WITH base AS (
    SELECT COALESCE(MAX(sort_order), 0) AS max_order, COUNT(*) AS n
    FROM public.checklist_a001_items
)
INSERT INTO public.checklist_a001_items (id, group_name, name, sort_order)
SELECT v.id, 'EPP', v.name, base.max_order + v.ord
FROM base,
     (VALUES ('base_37', 'Arnés', 1), ('base_38', 'ATS', 2)) AS v(id, name, ord)
WHERE base.n > 0
  AND NOT EXISTS (SELECT 1 FROM public.checklist_a001_items x WHERE lower(x.name) = lower(v.name))
ON CONFLICT (id) DO NOTHING;

-- Verificación:
-- SELECT id, group_name, name, sort_order FROM public.checklist_a001_items WHERE group_name = 'EPP' ORDER BY sort_order;
