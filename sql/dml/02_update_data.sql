-- Actualizaciones de prueba (UPDATE)

BEGIN;

-- 1. Cambio de precio del arroz y registro en historial
UPDATE productos
SET    precio_actual = 19.75
WHERE  id = 1;

INSERT INTO historial_precios (producto_id, precio_anterior, precio_nuevo)
VALUES (1, 18.50, 19.75);

-- 2. Cambio de estado en varios pedidos
UPDATE pedidos SET estado = 'EN_CAMINO'      WHERE id = 6;
UPDATE pedidos SET estado = 'CONFIRMADO'     WHERE id = 8;
UPDATE pedidos SET estado = 'EN_PREPARACION' WHERE id = 13;
UPDATE pedidos
SET    estado = 'ENTREGADO',
       fecha_entrega = '2025-12-10 18:30:00'
WHERE  id = 14;

-- 3. Cambio de direccion y hora de cierre (JSONB) de un establecimiento
UPDATE establecimientos
SET    direccion = 'Zona 1, 6a avenida 12-40 (local nuevo)',
       configuracion = jsonb_set(
                          configuracion,
                          '{horario,cierre}',
                          '"20:00"'::jsonb)
WHERE  id = 1;

-- 4. Agregar un dia al arreglo dias_atencion
UPDATE establecimientos
SET    dias_atencion = array_append(dias_atencion, 'Martes')
WHERE  id = 2;

-- 5. Agregar propiedad dentro del JSONB del producto 4
UPDATE productos
SET    informacion_nutricional =
           jsonb_set(informacion_nutricional,
                     '{certificacion}',
                     '"organico certificado"'::jsonb)
WHERE  id = 4;

-- 6. Reemplazar arreglo de etiquetas del pan dulce
UPDATE productos
SET    etiquetas = ARRAY['pan dulce', 'artesanal', 'semana santa']
WHERE  id = 14;

COMMIT;
