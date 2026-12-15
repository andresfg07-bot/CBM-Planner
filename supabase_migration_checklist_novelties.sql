-- ======================================================================================
-- MIGRACIÓN: Novedades independientes del checklist de llegada (pendientes por revisar)
-- Ejecutar en Supabase → SQL Editor (primero en STAGING si tienes uno)
-- ======================================================================================
--
-- Cada novedad (un ítem dañado, perdido u otra novedad) es una fila de inventory_incidents
-- con su propio ciclo de vida:
--
--     reportada → en_soporte → por_probar → cerrada
--
-- Cualquier analista puede avanzar el estado; `history` guarda quién y cuándo en cada paso.
-- Las filas antiguas del inventario quedan con status NULL y no aparecen como pendientes.
-- La novedad queda abierta mientras resolved_at sea NULL (igual que los incidentes del inventario).
-- ======================================================================================

-- 1. Una novedad puede no estar ligada a un ítem del inventario (ej. una extensión eléctrica)
ALTER TABLE public.inventory_incidents ALTER COLUMN item_id DROP NOT NULL;

-- 2. Nuevo tipo "otro" (además de dañado / perdido)
ALTER TABLE public.inventory_incidents DROP CONSTRAINT IF EXISTS inventory_incidents_type_check;
ALTER TABLE public.inventory_incidents
    ADD CONSTRAINT inventory_incidents_type_check CHECK (type IN ('dañado', 'perdido', 'otro'));

-- 3. Vínculo con la gestión, título del ítem, estado y bitácora de cambios
ALTER TABLE public.inventory_incidents
    ADD COLUMN IF NOT EXISTS task_id    TEXT,
    ADD COLUMN IF NOT EXISTS task_label TEXT,
    ADD COLUMN IF NOT EXISTS title      TEXT,
    ADD COLUMN IF NOT EXISTS status     TEXT,
    ADD COLUMN IF NOT EXISTS history    JSONB NOT NULL DEFAULT '[]'::jsonb;

ALTER TABLE public.inventory_incidents DROP CONSTRAINT IF EXISTS inventory_incidents_status_check;
ALTER TABLE public.inventory_incidents
    ADD CONSTRAINT inventory_incidents_status_check
    CHECK (status IS NULL OR status IN ('reportada', 'en_soporte', 'por_probar', 'cerrada'));

CREATE INDEX IF NOT EXISTS idx_inventory_incidents_task ON public.inventory_incidents(task_id);
CREATE INDEX IF NOT EXISTS idx_inventory_incidents_status_open
    ON public.inventory_incidents(status) WHERE resolved_at IS NULL AND status IS NOT NULL;

-- Las políticas existentes ya permiten a cualquier usuario autenticado leer, reportar y resolver.

-- Verificación:
-- SELECT id, title, type, status, task_id, reported_by, resolved_at FROM public.inventory_incidents WHERE status IS NOT NULL;
