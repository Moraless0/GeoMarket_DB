-- Restricciones de integridad (PK, FK, UNIQUE, CHECK y NOT NULL)

BEGIN;

ALTER TABLE ciudades
    ADD CONSTRAINT pk_ciudades PRIMARY KEY (id),
    ADD CONSTRAINT uq_ciudades_nombre UNIQUE (nombre),
    ALTER COLUMN nombre SET NOT NULL,
    ALTER COLUMN departamento SET NOT NULL;

ALTER TABLE categorias
    ADD CONSTRAINT pk_categorias PRIMARY KEY (id),
    ADD CONSTRAINT uq_categorias_nombre UNIQUE (nombre),
    ALTER COLUMN nombre SET NOT NULL;

ALTER TABLE clientes
    ADD CONSTRAINT pk_clientes PRIMARY KEY (id),
    ADD CONSTRAINT uq_clientes_email UNIQUE (email),
    ADD CONSTRAINT fk_clientes_ciudad FOREIGN KEY (ciudad_id)
        REFERENCES ciudades (id) ON DELETE RESTRICT,
    ALTER COLUMN nombres SET NOT NULL,
    ALTER COLUMN apellidos SET NOT NULL,
    ALTER COLUMN email SET NOT NULL,
    ALTER COLUMN ciudad_id SET NOT NULL,
    ALTER COLUMN fecha_registro SET NOT NULL,
    ALTER COLUMN contacto SET NOT NULL;

ALTER TABLE establecimientos
    ADD CONSTRAINT pk_establecimientos PRIMARY KEY (id),
    ADD CONSTRAINT uq_establecimientos_nombre UNIQUE (nombre),
    ADD CONSTRAINT fk_establecimientos_ciudad FOREIGN KEY (ciudad_id)
        REFERENCES ciudades (id) ON DELETE RESTRICT,
    ALTER COLUMN nombre SET NOT NULL,
    ALTER COLUMN ciudad_id SET NOT NULL,
    ALTER COLUMN direccion SET NOT NULL,
    ALTER COLUMN ubicacion SET NOT NULL,
    ALTER COLUMN zona_cobertura SET NOT NULL,
    ALTER COLUMN dias_atencion SET NOT NULL,
    ALTER COLUMN contacto SET NOT NULL;

ALTER TABLE servicios
    ADD CONSTRAINT pk_servicios PRIMARY KEY (id),
    ADD CONSTRAINT uq_servicios_nombre UNIQUE (nombre),
    ALTER COLUMN nombre SET NOT NULL;

ALTER TABLE establecimiento_servicios
    ADD CONSTRAINT pk_establecimiento_servicios PRIMARY KEY (establecimiento_id, servicio_id),
    ADD CONSTRAINT fk_es_establecimiento FOREIGN KEY (establecimiento_id)
        REFERENCES establecimientos (id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_es_servicio FOREIGN KEY (servicio_id)
        REFERENCES servicios (id) ON DELETE RESTRICT;

ALTER TABLE productos
    ADD CONSTRAINT pk_productos PRIMARY KEY (id),
    ADD CONSTRAINT fk_productos_establecimiento FOREIGN KEY (establecimiento_id)
        REFERENCES establecimientos (id) ON DELETE RESTRICT,
    ADD CONSTRAINT fk_productos_categoria FOREIGN KEY (categoria_id)
        REFERENCES categorias (id) ON DELETE RESTRICT,
    ADD CONSTRAINT ck_productos_precio_positivo CHECK (precio_actual > 0),
    ALTER COLUMN establecimiento_id SET NOT NULL,
    ALTER COLUMN categoria_id SET NOT NULL,
    ALTER COLUMN nombre SET NOT NULL,
    ALTER COLUMN precio_actual SET NOT NULL,
    ALTER COLUMN etiquetas SET NOT NULL,
    ALTER COLUMN caracteristicas SET NOT NULL;

ALTER TABLE historial_precios
    ADD CONSTRAINT pk_historial_precios PRIMARY KEY (id),
    ADD CONSTRAINT fk_historial_producto FOREIGN KEY (producto_id)
        REFERENCES productos (id) ON DELETE CASCADE,
    ADD CONSTRAINT ck_historial_precio_positivo CHECK (precio_anterior > 0 AND precio_nuevo > 0),
    ALTER COLUMN producto_id SET NOT NULL,
    ALTER COLUMN precio_anterior SET NOT NULL,
    ALTER COLUMN precio_nuevo SET NOT NULL;

ALTER TABLE pedidos
    ADD CONSTRAINT pk_pedidos PRIMARY KEY (id),
    ADD CONSTRAINT fk_pedidos_cliente FOREIGN KEY (cliente_id)
        REFERENCES clientes (id) ON DELETE RESTRICT,
    ADD CONSTRAINT fk_pedidos_establecimiento FOREIGN KEY (establecimiento_id)
        REFERENCES establecimientos (id) ON DELETE RESTRICT,
    ADD CONSTRAINT ck_pedidos_descuento CHECK (descuento >= 0 AND descuento <= 100),
    ADD CONSTRAINT ck_pedidos_fechas CHECK (fecha_entrega IS NULL OR fecha_entrega >= fecha_pedido),
    ALTER COLUMN cliente_id SET NOT NULL,
    ALTER COLUMN establecimiento_id SET NOT NULL,
    ALTER COLUMN estado SET NOT NULL;

ALTER TABLE detalle_pedido
    ADD CONSTRAINT pk_detalle_pedido PRIMARY KEY (id),
    ADD CONSTRAINT fk_detalle_pedido FOREIGN KEY (pedido_id)
        REFERENCES pedidos (id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_detalle_producto FOREIGN KEY (producto_id)
        REFERENCES productos (id) ON DELETE RESTRICT,
    ADD CONSTRAINT ck_detalle_cantidad_positiva CHECK (cantidad > 0),
    ADD CONSTRAINT ck_detalle_precio_positivo CHECK (precio_unitario > 0),
    ALTER COLUMN pedido_id SET NOT NULL,
    ALTER COLUMN producto_id SET NOT NULL,
    ALTER COLUMN cantidad SET NOT NULL,
    ALTER COLUMN precio_unitario SET NOT NULL;

COMMIT;
