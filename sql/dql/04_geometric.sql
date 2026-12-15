-- Consultas sobre tipos geometricos nativos (POINT y POLYGON)

-- 4.1 Coordenadas (longitud y latitud) de cada establecimiento
SELECT id,
       nombre,
       ubicacion,
       ubicacion[0] AS longitud,
       ubicacion[1] AS latitud
FROM   establecimientos
ORDER  BY id;

-- 4.2 Distancia euclidiana aproximada (en grados) entre establecimientos de la misma ciudad
SELECT a.nombre AS establecimiento_a,
       b.nombre AS establecimiento_b,
       ROUND(SQRT(POWER(a.ubicacion[0] - b.ubicacion[0], 2)
                + POWER(a.ubicacion[1] - b.ubicacion[1], 2))::numeric, 4)
           AS distancia_grados
FROM   establecimientos a
JOIN   establecimientos b
       ON a.id < b.id
      AND a.ciudad_id = b.ciudad_id
ORDER  BY a.ciudad_id, distancia_grados;

-- 4.3 Establecimientos cuya ubicacion cae dentro de la cobertura de otro negocio (<@)
SELECT a.nombre AS establecimiento,
       a.ubicacion AS su_ubicacion,
       b.nombre   AS dentro_de_la_cobertura_de
FROM   establecimientos a
JOIN   establecimientos b
       ON a.id <> b.id
      AND a.ubicacion <@ b.zona_cobertura
ORDER  BY a.id;

-- Verificar que cada establecimiento esta dentro de su propia zona
SELECT id, nombre,
       ubicacion <@ zona_cobertura AS ubicacion_dentro_de_su_zona
FROM   establecimientos
ORDER  BY id;

-- 4.3b Establecimientos ubicados dentro de una zona de cobertura definida con POLYGON
SELECT id, nombre, ubicacion
FROM   establecimientos
WHERE  ubicacion <@ POLYGON '((-90.63,14.61),(-90.58,14.61),(-90.58,14.66),(-90.63,14.66),(-90.63,14.61))'
ORDER  BY id;

-- 4.4 Zonas de cobertura que se traslapan entre establecimientos (&&)
SELECT a.nombre AS zona_a, b.nombre AS zona_b
FROM   establecimientos a
JOIN   establecimientos b
       ON a.id < b.id
      AND a.zona_cobertura && b.zona_cobertura
ORDER  BY a.id;

-- 4.5 Establecimientos ubicados al oeste de la coordenada de referencia (<<)
SELECT id, nombre, ubicacion
FROM   establecimientos
WHERE  ubicacion << point(-90.52, 14.63)
ORDER  BY ubicacion[0], ubicacion[1];

-- 4.6 Area aproximada de la caja delimitadora y numero de vertices de cada zona
SELECT id, nombre,
       ROUND(area(box(zona_cobertura))::numeric, 6) AS area_caja_grados2,
       npoints(zona_cobertura)                     AS vertices_poligono
FROM   establecimientos
ORDER  BY area_caja_grados2 DESC;
