-- Consultas sobre arreglos (TEXT[]) y JSONB

-- 3.1 Establecimientos que atienden los domingos y productos con etiqueta "fresco" (@>)
SELECT id, nombre, dias_atencion
FROM   establecimientos
WHERE  dias_atencion @> ARRAY['Domingo'];

SELECT id, nombre, etiquetas
FROM   productos
WHERE  etiquetas @> ARRAY['fresco'];

-- 3.2 Productos y establecimientos que comparten elementos con otro arreglo (&&)
SELECT id, nombre, etiquetas
FROM   productos
WHERE  etiquetas && ARRAY['fresco', 'artesanal']
ORDER  BY id;

SELECT e.id, e.nombre
FROM   establecimientos e
WHERE  e.id <> 1
  AND  e.dias_atencion && (SELECT dias_atencion FROM establecimientos WHERE id = 1);

-- 3.3 Cantidad de elementos almacenados en dias_atencion y etiquetas
SELECT id, nombre, cardinality(dias_atencion) AS dias_de_atencion
FROM   establecimientos
ORDER  BY dias_de_atencion DESC;

SELECT id, nombre, array_length(etiquetas, 1) AS num_etiquetas
FROM   productos
WHERE  array_length(etiquetas, 1) >= 2
ORDER  BY num_etiquetas DESC;

-- 3.4 Productos que contienen una etiqueta especifica usando = ANY
SELECT id, nombre
FROM   productos
WHERE  'organico' = ANY(etiquetas);

-- 3.5 Horario de cada establecimiento como objeto JSONB (->)
SELECT id, nombre, configuracion -> 'horario' AS horario_json
FROM   establecimientos
ORDER  BY id;

-- 3.6 Radio de delivery y calorias extraidos como texto (->>)
SELECT id, nombre,
       configuracion ->> 'zona_delivery_km' AS cobertura_km
FROM   establecimientos
ORDER  BY id;

SELECT id, nombre,
       informacion_nutricional ->> 'calorias' AS calorias
FROM   productos
WHERE  categoria_id IN (SELECT id FROM categorias WHERE nombre IN ('Frutas y Verduras','Lacteos y Huevo'))
ORDER  BY id;

-- 3.7 Establecimientos que aceptan tarjeta y productos con vitaminas o certificacion (?)
SELECT id, nombre
FROM   establecimientos
WHERE  configuracion -> 'metodos_pago' ? 'tarjeta';

SELECT id, nombre
FROM   productos
WHERE  informacion_nutricional ? 'vitaminas';

SELECT id, nombre,
       informacion_nutricional ->> 'certificacion' AS certificacion
FROM   productos
WHERE  informacion_nutricional ? 'certificacion';

-- 3.8 Productos que coinciden con un valor especifico en JSONB (@>)
SELECT id, nombre
FROM   productos
WHERE  informacion_nutricional @> '{"azucares_g": 10.6}'::jsonb;
