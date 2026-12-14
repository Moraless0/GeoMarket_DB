-- Tipos personalizados de GeoMarket (ejecutar en geomarket_db)

-- Estados del ciclo de vida del pedido
CREATE TYPE estado_pedido AS ENUM (
    'PENDIENTE',
    'CONFIRMADO',
    'EN_PREPARACION',
    'EN_CAMINO',
    'ENTREGADO',
    'CANCELADO'
);

-- Informacion de contacto reutilizable
CREATE TYPE contacto_info AS (
    telefono_principal   TEXT,
    correo_electronico   TEXT,
    telefono_alternativo TEXT
);
