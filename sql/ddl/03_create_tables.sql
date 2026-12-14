-- Tablas principales de GeoMarket
-- Las restricciones PK, FK, UNIQUE, CHECK y NOT NULL se agregan en 04_constraints.sql

CREATE TABLE ciudades (
    id           BIGSERIAL,
    nombre       VARCHAR(100),
    departamento VARCHAR(100),
    created_at   TIMESTAMP DEFAULT now()
);

CREATE TABLE categorias (
    id          BIGSERIAL,
    nombre      VARCHAR(100),
    descripcion TEXT
);

CREATE TABLE clientes (
    id             BIGSERIAL,
    nombres        VARCHAR(100),
    apellidos      VARCHAR(100),
    email          VARCHAR(150),
    ciudad_id      BIGINT,
    fecha_registro DATE,
    activo         BOOLEAN DEFAULT TRUE,
    contacto       contacto_info
);

CREATE TABLE establecimientos (
    id             BIGSERIAL,
    nombre         VARCHAR(150),
    ciudad_id      BIGINT,
    direccion      TEXT,
    ubicacion      POINT,
    zona_cobertura POLYGON,
    dias_atencion  TEXT[],
    configuracion  JSONB,
    contacto       contacto_info,
    activo         BOOLEAN DEFAULT TRUE,
    created_at     TIMESTAMP DEFAULT now()
);

CREATE TABLE servicios (
    id          BIGSERIAL,
    nombre      VARCHAR(100),
    descripcion TEXT
);

-- Relacion N:M entre establecimientos y servicios
CREATE TABLE establecimiento_servicios (
    establecimiento_id BIGINT,
    servicio_id        BIGINT
);

CREATE TABLE productos (
    id                      BIGSERIAL,
    establecimiento_id      BIGINT,
    categoria_id            BIGINT,
    nombre                  VARCHAR(150),
    descripcion             TEXT,
    precio_actual           NUMERIC(10, 2),
    etiquetas               TEXT[],
    caracteristicas         TEXT[],
    informacion_nutricional JSONB,
    ficha_tecnica           XML,
    created_at              TIMESTAMP DEFAULT now()
);

-- Registro de cambios de precio por producto
CREATE TABLE historial_precios (
    id              BIGSERIAL,
    producto_id     BIGINT,
    precio_anterior NUMERIC(10, 2),
    precio_nuevo    NUMERIC(10, 2),
    fecha_cambio    TIMESTAMP DEFAULT now()
);

CREATE TABLE pedidos (
    id                 BIGSERIAL,
    cliente_id         BIGINT,
    establecimiento_id BIGINT,
    estado             estado_pedido DEFAULT 'PENDIENTE',
    fecha_pedido       TIMESTAMP DEFAULT now(),
    fecha_entrega      TIMESTAMP,
    direccion_entrega  TEXT,
    descuento          NUMERIC(5, 2) DEFAULT 0,
    notas              TEXT
);

-- precio_unitario guarda el precio al momento de la compra
CREATE TABLE detalle_pedido (
    id              BIGSERIAL,
    pedido_id       BIGINT,
    producto_id     BIGINT,
    cantidad        INTEGER,
    precio_unitario NUMERIC(10, 2),
    subtotal        NUMERIC(10, 2) GENERATED ALWAYS AS (cantidad * precio_unitario) STORED
);
