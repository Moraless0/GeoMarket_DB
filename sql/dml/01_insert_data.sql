-- Insercion de datos de prueba

BEGIN;

-- Ciudades
INSERT INTO ciudades (id, nombre, departamento) VALUES
    (1, 'Guatemala',     'Guatemala'),
    (2, 'Mixco',         'Guatemala'),
    (3, 'Quetzaltenango', 'Quetzaltenango'),
    (4, 'Coban',         'Alta Verapaz');

-- Categorias
INSERT INTO categorias (id, nombre, descripcion) VALUES
    (1, 'Abarrotes',          'Productos de consumo basico y granos'),
    (2, 'Frutas y Verduras',  'Productos frescos de origen agricola'),
    (3, 'Lacteos y Huevo',    'Leches, quesos, cremas y huevos'),
    (4, 'Panaderia',          'Pan, bollos y reposteria'),
    (5, 'Limpieza del Hogar', 'Detergentes, jabones y articulos de aseo'),
    (6, 'Bebidas',            'Gaseosas, jugos, refrescos y aguas');

-- Clientes
INSERT INTO clientes
    (id, nombres, apellidos, email, ciudad_id, fecha_registro, activo, contacto)
VALUES
    (1,  'Maria Fernanda', 'García López',   'maria.garcia@mail.com',   1, '2025-01-15', TRUE,
     ROW('5025551234', 'maria.garcia@mail.com', '5025559876')::contacto_info),
    (2,  'Jorge Luis',     'Mendoza Paz',    'jorge.mendoza@mail.com',  1, '2025-02-03', TRUE,
     ROW('5025552234', 'jorge.mendoza@mail.com', '5025558876')::contacto_info),
    (3,  'Ana Lucía',      'Chávez Reyes',   'ana.chavez@mail.com',     1, '2025-02-20', TRUE,
     ROW('5025553234', 'ana.chavez@mail.com', NULL)::contacto_info),
    (4,  'Carlos Alberto', 'Ramírez Soto',   'carlos.ramirez@mail.com', 2, '2025-03-08', TRUE,
     ROW('5025554234', 'carlos.ramirez@mail.com', '5025557876')::contacto_info),
    (5,  'Rosa Elena',     'Castro Díaz',    'rosa.castro@mail.com',    2, '2025-03-25', TRUE,
     ROW('5025555234', 'rosa.castro@mail.com', '5025556876')::contacto_info),
    (6,  'Luis Fernando',  'Morales Tún',    'luis.morales@mail.com',   2, '2025-04-11', TRUE,
     ROW('5025556234', 'luis.morales@mail.com', NULL)::contacto_info),
    (7,  'Karla Jimena',   'López Paredes',  'karla.lopez@mail.com',    3, '2025-05-02', TRUE,
     ROW('5025557234', 'karla.lopez@mail.com', '5025555876')::contacto_info),
    (8,  'Diego Armando',  'Soto Mazariegos','diego.soto@mail.com',     3, '2025-05-19', TRUE,
     ROW('5025558234', 'diego.soto@mail.com', NULL)::contacto_info),
    (9,  'Patricia',       'Caal Choc',      'patricia.caal@mail.com',  4, '2025-06-07', TRUE,
     ROW('5025559234', 'patricia.caal@mail.com', '5025554876')::contacto_info),
    (10, 'Oscar Antonio',  'Cobox Umul',     'oscar.cobox@mail.com',    4, '2025-06-30', FALSE,
     ROW('5025550334', 'oscar.cobox@mail.com', '5025553876')::contacto_info);

-- Establecimientos (POINT = longitud, latitud)
INSERT INTO establecimientos
    (id, nombre, ciudad_id, direccion, ubicacion, zona_cobertura,
     dias_atencion, configuracion, contacto)
VALUES
    (1, 'Mercado El Paraiso', 1,
     'Zona 1, 6a avenida 12-34',
     POINT(-90.5140, 14.6400),
     POLYGON '((-90.52,14.635),(-90.508,14.635),(-90.508,14.648),(-90.52,14.648),(-90.52,14.635))',
     ARRAY['Lunes','Martes','Miercoles','Jueves','Viernes','Sabado'],
     '{"zona_delivery_km": 3, "metodos_pago": ["efectivo", "tarjeta"], "horario": {"apertura": "06:00", "cierre": "19:00"}, "promocion": {"nombre": "2x1 en frutas", "dias": ["miercoles"]}}'::jsonb,
     ROW('5022201234', 'contacto@mercadoelparaiso.com.gt', '5022209876')::contacto_info),

    (2, 'Abarrotes La Bendicion', 2,
     'Barrio San Antonio, calle principal 3-45',
     POINT(-90.6100, 14.6280),
     POLYGON '((-90.618,14.62),(-90.602,14.62),(-90.602,14.636),(-90.618,14.636),(-90.618,14.62))',
     ARRAY['Lunes','Miercoles','Viernes','Sabado','Domingo'],
     '{"zona_delivery_km": 2, "metodos_pago": ["efectivo"], "horario": {"apertura": "07:00", "cierre": "18:30"}}'::jsonb,
     ROW('5023201234', 'labendicion.mixco@mail.com', NULL)::contacto_info),

    (3, 'Lacteos y Quesos del Valle', 3,
     'Zona 3, 6a calle 15-20',
     POINT(-91.5200, 14.8350),
     POLYGON '((-91.53,14.828),(-91.51,14.828),(-91.51,14.844),(-91.53,14.844),(-91.53,14.828))',
     ARRAY['Martes','Miercoles','Jueves','Viernes','Sabado'],
     '{"zona_delivery_km": 4, "metodos_pago": ["efectivo", "transferencia"], "horario": {"apertura": "06:30", "cierre": "17:00"}, "origen_productos": {"quesos": "Sacatepequez", "leche": "Quetzaltenango"}}'::jsonb,
     ROW('5024201234', 'lacteosvalle@mail.com', '5024209876')::contacto_info),

    (4, 'Panaderia La Espiga', 4,
     'Barrio el Centro, avenida principal 2-10',
     POINT(-90.3750, 15.3970),
     POLYGON '((-90.385,15.39),(-90.365,15.39),(-90.365,15.404),(-90.385,15.404),(-90.385,15.39))',
     ARRAY['Lunes','Martes','Miercoles','Jueves','Viernes','Sabado','Domingo'],
     '{"zona_delivery_km": 2, "metodos_pago": ["efectivo", "tarjeta"], "horario": {"apertura": "05:30", "cierre": "20:00"}, "horneado_diario": "05:00"}'::jsonb,
     ROW('5025201234', 'laespiga.coban@mail.com', NULL)::contacto_info),

    (5, 'Frutas y Verduras El Roble', 1,
     'Zona 10, 19 avenida 5-12',
     POINT(-90.5430, 14.6150),
     POLYGON '((-90.555,14.605),(-90.531,14.605),(-90.531,14.626),(-90.555,14.626),(-90.555,14.605))',
     ARRAY['Lunes','Martes','Miercoles','Jueves','Viernes','Sabado'],
     '{"zona_delivery_km": 5, "metodos_pago": ["efectivo", "tarjeta"], "horario": {"apertura": "06:00", "cierre": "18:00"}, "productos_frescos": {"frecuencia_reposicion": "diaria", "origen": "Tiendas de la capital"}}'::jsonb,
     ROW('5026201234', 'elroble.frutas@mail.com', '5026209876')::contacto_info),

    (6, 'Limpieza Total', 2,
     'Colonia Santa Elena, 5a calle 8-20',
     POINT(-90.5950, 14.6400),
     POLYGON '((-90.612,14.625),(-90.585,14.625),(-90.585,14.65),(-90.612,14.65),(-90.612,14.625))',
     ARRAY['Lunes','Martes','Miercoles','Jueves','Viernes'],
     '{"zona_delivery_km": 3, "metodos_pago": ["efectivo", "tarjeta", "transferencia"], "horario": {"apertura": "08:00", "cierre": "17:30"}, "inventario": {"rotacion": "semanal"}}'::jsonb,
     ROW('5027201234', 'limpietotal@mail.com', NULL)::contacto_info);

-- Servicios y relacion N:M con establecimientos
INSERT INTO servicios (id, nombre, descripcion) VALUES
    (1, 'Entrega a domicilio', 'Reparto del pedido en la zona de cobertura'),
    (2, 'Retiro en tienda',    'El cliente recoge el pedido en el establecimiento'),
    (3, 'Pago con tarjeta',   'Se aceptan pagos con tarjeta de debito o credito'),
    (4, 'Estacionamiento',    'El establecimiento cuenta con parqueo para clientes');

INSERT INTO establecimiento_servicios (establecimiento_id, servicio_id) VALUES
    (1, 1), (1, 2), (1, 3),
    (2, 1), (2, 2),
    (3, 1), (3, 2), (3, 3), (3, 4),
    (4, 1), (4, 2), (4, 3), (4, 4),
    (5, 1), (5, 3),
    (6, 1), (6, 2), (6, 3);

-- Productos (arreglos, JSONB y XML)
INSERT INTO productos
    (id, establecimiento_id, categoria_id, nombre, descripcion, precio_actual,
     etiquetas, caracteristicas, informacion_nutricional, ficha_tecnica)
VALUES
    (1, 1, 1, 'Arroz extra 5lb', 'Arroz blanco de grano largo, empaque sellado', 18.50,
     ARRAY['basico','grano','5lb'],
     ARRAY['empaque plastico','marca nacional'],
     '{"porcion": "100g", "calorias": 365, "proteinas_g": 7.1, "grasa_g": 0.6, "carbohidratos_g": 80.0, "alergenos": []}'::jsonb,
     '<ficha><producto>Arroz extra</producto><marca>El MILAGRO</marca><peso>2.27 kg</peso><pais_origen>Guatemala</pais_origen><certificaciones><certificacion>Inab</certificacion></certificaciones></ficha>'::xml),

    (2, 1, 1, 'Frijol negro 1lb', 'Frijol negro entero para sopas y guisos', 8.75,
     ARRAY['leguminosa','basico'],
     ARRAY['seleccion manual','suelto'],
     '{"porcion": "100g cocido", "calorias": 132, "proteinas_g": 8.9, "grasa_g": 0.5, "carbohidratos_g": 23.7}'::jsonb,
     '<ficha><producto>Frijol negro</producto><peso>454 g</peso><pais_origen>Alta Verapaz</pais_origen></ficha>'::xml),

    (3, 1, 2, 'Platano macho 1 libra', 'Platano verde para madurar en casa', 4.50,
     ARRAY['fresco','platano'],
     ARRAY['vendido por peso'],
     '{"porcion": "100g", "calorias": 122, "proteinas_g": 1.1, "grasa_g": 0.3, "carbohidratos_g": 31.9, "vitaminas": {"C_mg": 18.4, "B6_mg": 0.4}}'::jsonb,
     '<ficha><producto>Platano macho</producto><unidad_venta>libra</unidad_venta><origen>Verapaces</origen></ficha>'::xml),

    (4, 1, 2, 'Tomate 1 libra', 'Tomate organico de temporada', 6.25,
     ARRAY['fresco','organico'],
     ARRAY['vendido por peso','sin ripeness garantizada'],
     '{"porcion": "100g", "calorias": 18, "proteinas_g": 0.9, "grasa_g": 0.2, "carbohidratos_g": 3.9, "vitaminas": {"C_mg": 13.7, "A_ug": 42}}'::jsonb,
     '<ficha><producto>Tomate organico</producto><certificaciones><certificacion>Orgánico certificado</certificacion></certificaciones><pais_origen>Chimaltenango</pais_origen></ficha>'::xml),

    (5, 1, 6, 'Gaseosa cola 3L', 'Botella familiar de gaseosa cola', 16.00,
     ARRAY['gaseosa','familiar'],
     ARRAY['botella plastico PET','3 litros'],
     '{"porcion": "100ml", "calorias": 42, "azucares_g": 10.6, "cafeina_mg": 10, "tipo": "carbonatada"}'::jsonb,
     '<ficha><producto>Gaseosa cola 3L</producto><volumen>3000 ml</volumen><material>PET</material></ficha>'::xml),

    (6, 2, 1, 'Azucar 1lb', 'Azucar refinada empacada', 7.25,
     ARRAY['basico','endulzante'],
     ARRAY['empacada al vacio'],
     '{"porcion": "100g", "calorias": 387, "azucares_g": 99.8, "tipo": "sacarosa"}'::jsonb,
     '<ficha><producto>Azucar refinada</producto><peso>454 g</peso></ficha>'::xml),

    (7, 2, 1, 'Aceite vegetal 1L', 'Aceite de soya para cocinar', 22.00,
     ARRAY['cocina','1L'],
     ARRAY['botella plastico'],
     '{"porcion": "15ml", "calorias": 120, "grasa_total_g": 13.5, "grasa_saturada_g": 1.9}'::jsonb,
     '<ficha><producto>Aceite vegetal</producto><volumen>1000 ml</volumen></ficha>'::xml),

    (8, 2, 2, 'Cebolla blanca 1lb', 'Cebolla blanca para condimentar', 5.50,
     ARRAY['fresco','condimento'],
     ARRAY['vendido por peso'],
     '{"porcion": "100g", "calorias": 40, "proteinas_g": 1.1, "carbohidratos_g": 9.3}'::jsonb,
     '<ficha><producto>Cebolla blanca</producto><unidad_venta>libra</unidad_venta></ficha>'::xml),

    (9, 2, 6, 'Refresco en polvo 400g', 'Polvo para preparar bebida sabor frutilla', 12.00,
     ARRAY['refresco','en polvo'],
     ARRAY['sobre individual x 10'],
     '{"porcion": "8g", "calorias": 30, "azucares_g": 7.5, "sabor": "frutilla", "rendimiento": "10 vasos"}'::jsonb,
     '<ficha><producto>Refresco en polvo</producto><peso>400 g</peso><unidades>10 sobres</unidades></ficha>'::xml),

    (10, 3, 3, 'Queso fresco 1lb', 'Queso fresco guatemalteco, no madurado', 28.00,
     ARRAY['fresco','artesanal'],
     ARRAY['hecho localmente','refrigerar'],
     '{"porcion": "100g", "calorias": 98, "proteinas_g": 11.1, "grasa_g": 4.3, "calcio_mg": 493}'::jsonb,
     '<ficha><producto>Queso fresco</producto><origen>Sacatepequez</origen><peso>454 g</peso></ficha>'::xml),

    (11, 3, 3, 'Crema 200ml', 'Crema liquida para cocina y reposteria', 15.50,
     ARRAY['crema','cocina'],
     ARRAY['refrigerar','no congelar'],
     '{"porcion": "15ml", "calorias": 52, "grasa_total_g": 5.6, "grasa_saturada_g": 3.5}'::jsonb,
     '<ficha><producto>Crema 200ml</producto><volumen>200 ml</volumen></ficha>'::xml),

    (12, 3, 3, 'Leche entera 1L', 'Leche pasteurizada de vaca', 9.75,
     ARRAY['leche','1L'],
     ARRAY['pasteurizada','refrigerar'],
     '{"porcion": "100ml", "calorias": 61, "proteinas_g": 3.2, "calcio_mg": 113, "vitamina_D_ug": 1.0}'::jsonb,
     '<ficha><producto>Leche entera</producto><volumen>1000 ml</volumen><tratamiento>pasteurizada</tratamiento></ficha>'::xml),

    (13, 4, 4, 'Pan de molde', 'Rebanadas de pan blanco suave', 14.00,
     ARRAY['pan','molde'],
     ARRAY['paquete x 20 rebanadas','horneado diario'],
     '{"porcion": "30g", "calorias": 78, "proteinas_g": 2.7, "carbohidratos_g": 14.8}'::jsonb,
     '<ficha><producto>Pan de molde</producto><unidades>20 rebanadas</unidades><horneado>05:00</horneado></ficha>'::xml),

    (14, 4, 4, 'Pan dulce surtido', 'Selección de bollos y pastelitos del dia', 7.50,
     ARRAY['pan dulce','artesanal'],
     ARRAY['variedad diaria','vendido por unidad'],
     '{"porcion": "50g", "calorias": 220, "variantes": ["bolla", "cobaya", "calabaza", "chepil"]}'::jsonb,
     '<ficha><producto>Pan dulce</producto><tipo>artesanal</tipo><variantes>4 variedades</variantes></ficha>'::xml),

    (15, 5, 2, 'Aguacate 1 unidad', 'Aguacate hass listo para consumo', 8.00,
     ARRAY['fresco','aguacate'],
     ARRAY['vendido por unidad'],
     '{"porcion": "100g", "calorias": 160, "grasa_saludable_g": 14.7, "potasio_mg": 485}'::jsonb,
     '<ficha><producto>Aguacate hass</producto><variedad>Hass</variedad></ficha>'::xml),

    (16, 5, 2, 'Zanahoria 1lb', 'Zanahoria fresca para ensaladas y jugos', 5.00,
     ARRAY['fresco','zanahoria'],
     ARRAY['vendido por peso'],
     '{"porcion": "100g", "calorias": 41, "vitamina_A_ug": 835, "fibra_g": 2.8}'::jsonb,
     '<ficha><producto>Zanahoria</producto><unidad_venta>libra</unidad_venta></ficha>'::xml),

    (17, 5, 2, 'Lechuga 1 unidad', 'Lechuga crespa fresca', 4.25,
     ARRAY['fresco','lechuga'],
     ARRAY['vendido por unidad','refrigerar'],
     '{"porcion": "100g", "calorias": 15, "vitamina_K_ug": 126, "folato_ug": 38}'::jsonb,
     '<ficha><producto>Lechuga crespa</producto><unidad_venta>unidad</unidad_venta></ficha>'::xml),

    (18, 6, 5, 'Jabon en polvo 900g', 'Jabon en polvo con aroma floral', 19.50,
     ARRAY['limpieza','ropa'],
     ARRAY['caja cartón','fragancia floral'],
     '{"rendimiento": "30 lavados", "tipo": "polvo", "fragancia": "floral", "uso": "lavadora o mano"}'::jsonb,
     '<ficha><producto>Jabon en polvo</producto><peso>900 g</peso><rendimiento>30 lavados</rendimiento></ficha>'::xml),

    (19, 6, 5, 'Detergente liquido 1L', 'Detergente liquido multiusos', 13.75,
     ARRAY['limpieza','multiusos'],
     ARRAY['botella plastico','para platos y ropa'],
     '{"volumen": "1L", "tipo": "liquido", "usos": ["platos", "ropa", "superficies"], "dilucion": "1:10"}'::jsonb,
     '<ficha><producto>Detergente liquido</producto><volumen>1000 ml</volumen></ficha>'::xml);

-- Historial de precios
INSERT INTO historial_precios (id, producto_id, precio_anterior, precio_nuevo, fecha_cambio) VALUES
    (1, 1, 17.00, 18.50, '2025-09-01 08:00:00'),
    (2, 5, 15.00, 16.00, '2025-09-15 09:30:00'),
    (3, 10, 26.50, 28.00, '2025-10-05 10:00:00'),
    (4, 13, 13.00, 14.00, '2025-10-20 07:45:00');

-- Pedidos (cubre los 6 estados del ENUM)
INSERT INTO pedidos
    (id, cliente_id, establecimiento_id, estado, fecha_pedido, fecha_entrega,
     direccion_entrega, descuento, notas)
VALUES
    (1,  1, 1, 'ENTREGADO',      '2025-11-02 09:15:00', '2025-11-02 12:30:00', '6a avenida 12-34 zona 1', 0,    'Entregar en porteria'),
    (2,  2, 1, 'ENTREGADO',      '2025-11-05 18:40:00', '2025-11-06 10:00:00', '7a calle 45-12 zona 1',   5,    NULL),
    (3,  4, 2, 'ENTREGADO',      '2025-11-08 11:00:00', '2025-11-08 15:20:00', 'calle principal San Antonio', 0, 'Dejar con el vigilante'),
    (4,  7, 3, 'EN_CAMINO',      '2025-11-20 16:30:00', NULL,                        '6a calle 15-20 zona 3',   10,   'Cliente trabaja hasta las 6'),
    (5,  9, 4, 'ENTREGADO',      '2025-11-22 08:00:00', '2025-11-22 09:45:00', 'avenida principal Coban', 0,    NULL),
    (6,  1, 5, 'EN_PREPARACION', '2025-12-01 17:10:00', NULL,                        '19 avenida 5-12 zona 10', 0,    'Frutas muy maduras, revisar'),
    (7,  3, 5, 'CONFIRMADO',     '2025-12-02 10:25:00', NULL,                        '21 avenida 8-44 zona 10', 0,    NULL),
    (8,  5, 2, 'PENDIENTE',      '2025-12-03 14:50:00', NULL,                        '3a calle Mixco centro',   0,    'Confirmar disponibilidad de azucar'),
    (9,  6, 6, 'PENDIENTE',      '2025-12-04 09:05:00', NULL,                        '5a calle Santa Elena',    0,    NULL),
    (10, 8, 3, 'EN_PREPARACION', '2025-12-05 12:40:00', NULL,                        '8a calle zona 3 Xela',    5,    'Queso para evento familiar'),
    (11, 10,4, 'CANCELADO',      '2025-12-06 19:00:00', NULL,                        'avenida principal Coban', 0,    'Cliente cancelo por viaje'),
    (12, 2, 1, 'EN_CAMINO',      '2025-12-07 13:15:00', NULL,                        '8a avenida zona 1',       0,    NULL),
    (13, 4, 2, 'CONFIRMADO',     '2025-12-08 08:30:00', NULL,                        'calle 2 Mixco',           0,    NULL),
    (14, 7, 5, 'EN_CAMINO',      '2025-12-09 15:45:00', NULL,                        '22 avenida zona 10',      10,   NULL),
    (15, 9, 4, 'CONFIRMADO',     '2025-12-10 07:20:00', NULL,                        'avenida 3 Coban',         0,    'Pan dulce para desayuno'),
    (16, 3, 1, 'ENTREGADO',      '2025-12-11 10:15:00', '2025-12-11 11:40:00',       '12 calle 4-15 zona 1',    5,    'Entregar antes del mediodia');

-- Detalle de pedidos
INSERT INTO detalle_pedido
    (id, pedido_id, producto_id, cantidad, precio_unitario)
VALUES
    -- Pedido 1: Maria - Mercado El Paraiso
    (1,  1, 1,  2, 18.50),
    (2,  1, 3,  3,  4.50),
    (3,  1, 5,  1, 16.00),
    -- Pedido 2: Jorge - Mercado El Paraiso
    (4,  2, 1,  1, 18.50),
    (5,  2, 2,  4,  8.75),
    (6,  2, 4,  2,  6.25),
    -- Pedido 3: Carlos - Abarrotes La Bendicion
    (7,  3, 6,  2,  7.25),
    (8,  3, 7,  1, 22.00),
    (9,  3, 8,  3,  5.50),
    -- Pedido 4: Karla - Lacteos del Valle
    (10, 4, 10, 1, 28.00),
    (11, 4, 11, 2, 15.50),
    (12, 4, 12, 2,  9.75),
    -- Pedido 5: Patricia - Panaderia La Espiga
    (13, 5, 13, 1, 14.00),
    (14, 5, 14, 6,  7.50),
    -- Pedido 6: Maria - Frutas El Roble
    (15, 6, 15, 5,  8.00),
    (16, 6, 16, 2,  5.00),
    (17, 6, 17, 1,  4.25),
    -- Pedido 7: Ana - Frutas El Roble
    (18, 7, 3,  4,  4.50),
    (19, 7, 15, 3,  8.00),
    -- Pedido 8: Rosa - Abarrotes La Bendicion
    (20, 8, 6,  1,  7.25),
    (21, 8, 9,  2, 12.00),
    -- Pedido 9: Luis - Limpieza Total
    (22, 9, 18, 1, 19.50),
    (23, 9, 19, 2, 13.75),
    -- Pedido 10: Diego - Lacteos del Valle
    (24,10, 10, 2, 28.00),
    (25,10, 12, 3,  9.75),
    -- Pedido 11: Oscar - Panaderia La Espiga (cancelado)
    (26,11, 13, 2, 14.00),
    (27,11, 14, 3,  7.50),
    -- Pedido 12: Jorge - Mercado El Paraiso
    (28,12, 2,  3,  8.75),
    (29,12, 4,  1,  6.25),
    (30,12, 7,  1, 22.00),
    -- Pedido 13: Carlos - Abarrotes La Bendicion
    (31,13, 8,  2,  5.50),
    (32,13, 9,  1, 12.00),
    -- Pedido 14: Karla - Frutas El Roble
    (33,14, 15, 4,  8.00),
    (34,14, 16, 3,  5.00),
    (35,14, 17, 2,  4.25),
    -- Pedido 15: Patricia - Panaderia La Espiga
    (36,15, 13, 2, 14.00),
    (37,15, 14, 4,  7.50),
    -- Pedido 16: Ana - Mercado El Paraiso
    (38,16,  2, 2,  8.75),
    (39,16,  4, 3,  6.25);

-- Actualizar secuencias BIGSERIAL despues de insertar ids explicitos
SELECT setval(pg_get_serial_sequence('ciudades', 'id'), (SELECT MAX(id) FROM ciudades));
SELECT setval(pg_get_serial_sequence('categorias', 'id'), (SELECT MAX(id) FROM categorias));
SELECT setval(pg_get_serial_sequence('clientes', 'id'), (SELECT MAX(id) FROM clientes));
SELECT setval(pg_get_serial_sequence('establecimientos', 'id'), (SELECT MAX(id) FROM establecimientos));
SELECT setval(pg_get_serial_sequence('servicios', 'id'), (SELECT MAX(id) FROM servicios));
SELECT setval(pg_get_serial_sequence('productos', 'id'), (SELECT MAX(id) FROM productos));
SELECT setval(pg_get_serial_sequence('historial_precios', 'id'), (SELECT MAX(id) FROM historial_precios));
SELECT setval(pg_get_serial_sequence('pedidos', 'id'), (SELECT MAX(id) FROM pedidos));
SELECT setval(pg_get_serial_sequence('detalle_pedido', 'id'), (SELECT MAX(id) FROM detalle_pedido));

COMMIT;
