-- Eliminaciones (DELETE) e integridad referencial

BEGIN;

-- 1. Prueba de RESTRICT al intentar borrar una ciudad con clientes y establecimientos
DO $$
BEGIN
    DELETE FROM ciudades WHERE id = 4;
    RAISE NOTICE 'La ciudad se elimino';
EXCEPTION
    WHEN foreign_key_violation THEN
        RAISE NOTICE 'DELETE rechazado por FK: la ciudad tiene registros relacionados (RESTRICT).';
END $$;

-- 2. Prueba de RESTRICT al intentar borrar un producto presente en pedidos
DO $$
BEGIN
    DELETE FROM productos WHERE id = 1;
    RAISE NOTICE 'El producto se elimino';
EXCEPTION
    WHEN foreign_key_violation THEN
        RAISE NOTICE 'DELETE rechazado por FK: el producto tiene detalles de pedido (RESTRICT).';
END $$;

-- 3. Borrar un pedido cancelado (elimina sus detalles por ON DELETE CASCADE)
DELETE FROM pedidos WHERE id = 11;

-- 4. Quitar un servicio borrando primero sus filas en la tabla intermedia
DELETE FROM establecimiento_servicios WHERE servicio_id = 4;
DELETE FROM servicios WHERE id = 4;

-- 5. Eliminar un registro antiguo del historial de precios
DELETE FROM historial_precios WHERE id = 4;

COMMIT;
