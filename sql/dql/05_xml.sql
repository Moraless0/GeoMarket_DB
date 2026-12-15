-- Consultas sobre el tipo nativo XML (xpath devuelve xml[])

-- 5.1 Extraer nombre y peso desde la ficha tecnica XML de cada producto
SELECT pr.id,
       pr.nombre AS producto_en_tabla,
       (xpath('//producto/text()', pr.ficha_tecnica))[1] AS producto_xml,
       (xpath('//peso/text()',     pr.ficha_tecnica))[1] AS peso_xml
FROM   productos pr
WHERE  pr.ficha_tecnica IS NOT NULL
ORDER  BY pr.id;

-- 5.2 Productos que incluyen certificaciones en su ficha XML
SELECT id, nombre
FROM   productos
WHERE  xmlexists('//certificaciones/certificacion'
                 PASSING ficha_tecnica);

-- 5.3 Productos que declaran origen o pais de origen en el XML
SELECT pr.id, pr.nombre,
       (xpath('//origen/text()',      pr.ficha_tecnica))[1] AS origen,
       (xpath('//pais_origen/text()', pr.ficha_tecnica))[1] AS pais_origen
FROM   productos pr
WHERE  pr.ficha_tecnica IS NOT NULL
  AND  (
           (xpath('//origen/text()',      pr.ficha_tecnica))[1] IS NOT NULL
        OR (xpath('//pais_origen/text()', pr.ficha_tecnica))[1] IS NOT NULL
       )
ORDER  BY pr.id;

-- 5.4 Extraer volumen y unidades de empaque desde la ficha XML
SELECT pr.id, pr.nombre,
       (xpath('//volumen/text()',  pr.ficha_tecnica))[1] AS volumen_ml,
       (xpath('//unidades/text()', pr.ficha_tecnica))[1] AS unidades
FROM   productos pr
WHERE  pr.ficha_tecnica IS NOT NULL
ORDER  BY pr.id;
