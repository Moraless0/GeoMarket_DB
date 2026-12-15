-- Consultas basicas: operadores aritmeticos, de comparacion y logicos

-- 1.1 Total de cada detalle de pedido (cantidad * precio unitario)
SELECT dp.id          AS detalle_id,
       p.nombre       AS producto,
       dp.cantidad,
       dp.precio_unitario,
       dp.cantidad * dp.precio_unitario AS total_linea
FROM   detalle_pedido dp
JOIN   productos p ON p.id = dp.producto_id
ORDER  BY dp.id;

-- 1.2 Valor total bruto de cada pedido
SELECT pd.id AS pedido_id,
       pd.cliente_id,
       pd.estado,
       SUM(dp.cantidad * dp.precio_unitario) AS total_bruto
FROM   pedidos pd
JOIN   detalle_pedido dp ON dp.pedido_id = pd.id
GROUP  BY pd.id
ORDER  BY total_bruto DESC;

-- 1.3 Simular incremento del 10% en precios sin modificar la tabla
SELECT id,
       nombre,
       precio_actual,
       ROUND(precio_actual * 1.10, 2) AS precio_con_incremento
FROM   productos
ORDER  BY precio_actual DESC;

-- 1.4 Total de cada pedido aplicando su porcentaje de descuento
SELECT pd.id AS pedido_id,
       SUM(dp.cantidad * dp.precio_unitario) AS total_bruto,
       pd.descuento,
       ROUND(SUM(dp.cantidad * dp.precio_unitario)
             * (1 - pd.descuento / 100.0), 2) AS total_con_descuento
FROM   pedidos pd
JOIN   detalle_pedido dp ON dp.pedido_id = pd.id
GROUP  BY pd.id, pd.descuento
ORDER  BY pd.id;

-- 1.5 Productos con precio entre Q10.00 y Q20.00 (>= y <=)
SELECT id, nombre, precio_actual
FROM   productos
WHERE  precio_actual >= 10
  AND  precio_actual <= 20
ORDER  BY precio_actual;

-- 1.6 Pedidos sin descuento con al menos 5 unidades compradas (= y >=)
SELECT pd.id AS pedido_id,
       pd.estado,
       pd.descuento,
       SUM(dp.cantidad) AS total_unidades
FROM   pedidos pd
JOIN   detalle_pedido dp ON dp.pedido_id = pd.id
WHERE  pd.descuento = 0
GROUP  BY pd.id, pd.estado, pd.descuento
HAVING SUM(dp.cantidad) >= 5
ORDER  BY total_unidades DESC;

-- 1.7 Establecimientos activos fuera de ciudad 1 que atienden hasta 6 dias (=, <>, <=)
SELECT id,
       nombre,
       ciudad_id,
       cardinality(dias_atencion) AS dias_por_semana
FROM   establecimientos
WHERE  activo = TRUE
  AND  ciudad_id <> 1
  AND  cardinality(dias_atencion) <= 6
ORDER  BY id;

-- 1.8 Productos menores a Q10 de categorias 1 o 2, excluyendo bebidas (AND, OR, <, <>)
SELECT p.id, p.nombre, c.nombre AS categoria, p.precio_actual
FROM   productos p
JOIN   categorias c ON c.id = p.categoria_id
WHERE  p.precio_actual < 10
  AND  (c.id = 1 OR c.id = 2)
  AND  c.id <> 6
ORDER  BY p.precio_actual;

-- 1.9 Clientes activos que no pertenecen a la ciudad 1 (AND, NOT)
SELECT id, nombres, apellidos, ciudad_id
FROM   clientes
WHERE  activo = TRUE
  AND  NOT (ciudad_id = 1)
ORDER  BY apellidos;
