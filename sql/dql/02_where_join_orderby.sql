-- Consultas con WHERE, JOIN y ORDER BY

-- 2.1 Pedidos de un cliente especifico (valor exacto)
SELECT id, estado, fecha_pedido
FROM   pedidos
WHERE  cliente_id = 1
ORDER  BY fecha_pedido;

-- 2.2 Productos en un rango numerico de precios (Q20.00 a Q30.00)
SELECT id, nombre, precio_actual
FROM   productos
WHERE  precio_actual BETWEEN 20 AND 30
ORDER  BY precio_actual;

-- 2.3 Pedidos realizados durante diciembre de 2025 (comparacion de fechas)
SELECT id, cliente_id, estado, fecha_pedido
FROM   pedidos
WHERE  fecha_pedido >= '2025-12-01'
  AND  fecha_pedido <  '2026-01-01'
ORDER  BY fecha_pedido;

-- 2.4 Clientes activos de Mixco registrados antes de abril de 2025
SELECT id, nombres, apellidos, fecha_registro
FROM   clientes
WHERE  ciudad_id = 2
  AND  activo = TRUE
  AND  fecha_registro < '2025-04-01'
ORDER  BY fecha_registro;

-- 2.5 Pedidos segun estado del ciclo de vida (EN_CAMINO o EN_PREPARACION)
SELECT id, cliente_id, establecimiento_id, estado, fecha_pedido
FROM   pedidos
WHERE  estado IN ('EN_CAMINO', 'EN_PREPARACION')
ORDER  BY fecha_pedido;

-- 2.6 Establecimientos cuyo nombre contiene "mercado" o "abarrotes"
SELECT id, nombre, ciudad_id
FROM   establecimientos
WHERE  nombre ILIKE '%mercado%' OR nombre ILIKE '%abarrotes%';

-- 2.7 Pedidos junto con el nombre del cliente (INNER JOIN de 2 tablas)
SELECT pd.id AS pedido_id,
       cl.nombres || ' ' || cl.apellidos AS cliente,
       pd.estado,
       pd.fecha_pedido
FROM   pedidos pd
JOIN   clientes cl ON cl.id = pd.cliente_id
ORDER  BY pd.id;

-- 2.8 Pedidos con cliente, establecimiento y ciudad (INNER JOIN de 4 tablas)
SELECT pd.id AS pedido_id,
       cl.nombres || ' ' || cl.apellidos AS cliente,
       e.nombre                            AS establecimiento,
       ci.nombre                           AS ciudad,
       pd.estado
FROM   pedidos pd
JOIN   clientes cl        ON cl.id = pd.cliente_id
JOIN   establecimientos e ON e.id = pd.establecimiento_id
JOIN   ciudades ci        ON ci.id = e.ciudad_id
ORDER  BY pd.id;

-- 2.9 Productos con su categoria, establecimiento y ciudad
SELECT pr.id, pr.nombre AS producto, ca.nombre AS categoria,
       e.nombre AS establecimiento, ci.nombre AS ciudad
FROM   productos pr
JOIN   categorias ca       ON ca.id = pr.categoria_id
JOIN   establecimientos e ON e.id = pr.establecimiento_id
JOIN   ciudades ci         ON ci.id = e.ciudad_id
ORDER  BY pr.id;

-- 2.10 Detalle de un pedido con nombre del producto, cantidad y precio de compra
SELECT pd.id AS pedido_id,
       pr.nombre AS producto,
       dp.cantidad,
       dp.precio_unitario,
       dp.cantidad * dp.precio_unitario AS subtotal
FROM   detalle_pedido dp
JOIN   pedidos pd   ON pd.id = dp.pedido_id
JOIN   productos pr ON pr.id = dp.producto_id
WHERE  pd.id = 1
ORDER  BY dp.id;

-- 2.11 Cantidad de productos por establecimiento (LEFT JOIN)
SELECT e.id, e.nombre,
       COUNT(pr.id) AS total_productos
FROM   establecimientos e
LEFT   JOIN productos pr ON pr.establecimiento_id = e.id
GROUP  BY e.id, e.nombre
ORDER  BY total_productos DESC;

-- 2.12 Productos ordenados del mas caro al mas barato (DESC)
SELECT id, nombre, precio_actual
FROM   productos
ORDER  BY precio_actual DESC;

-- 2.13 Categorias ordenadas alfabeticamente (ASC)
SELECT id, nombre
FROM   categorias
ORDER  BY nombre ASC;

-- 2.14 Pedidos ordenados por estado y fecha mas reciente (multiples columnas)
SELECT id, estado, fecha_pedido
FROM   pedidos
ORDER  BY estado ASC, fecha_pedido DESC;

-- 2.15 Clientes ordenados por nombre completo (campo calculado) y datos de contacto
SELECT id,
       nombres || ' ' || apellidos AS nombre_completo,
       (contacto).telefono_principal AS telefono,
       (contacto).telefono_alternativo AS telefono_alt,
       ciudad_id
FROM   clientes
ORDER  BY nombre_completo ASC;

-- 2.16 Detalles de pedido ordenados por subtotal calculado de mayor a menor
SELECT dp.pedido_id,
       pr.nombre AS producto,
       dp.cantidad,
       dp.precio_unitario,
       (dp.cantidad * dp.precio_unitario) AS total_linea
FROM   detalle_pedido dp
JOIN   productos pr ON pr.id = dp.producto_id
ORDER  BY (dp.cantidad * dp.precio_unitario) DESC;
