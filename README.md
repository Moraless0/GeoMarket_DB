# GeoMarket – Plataforma de Gestión de Mercados y Entregas

Base de datos relacional diseñada e implementada en **PostgreSQL 17** para gestionar la operación comercial y logística de **GeoMarket**, integrando modelado relacional estricto, tipos de datos compuestos y enumerados, geometrías nativas y almacenamiento semiestructurado (`ARRAY`, `JSONB`, `XML`).

---

## Tabla de contenido

1. [Nombre y descripción del proyecto](#1-nombre-y-descripción-del-proyecto)
2. [Tecnologías utilizadas](#2-tecnologías-utilizadas)
3. [Modelo de datos](#3-modelo-de-datos)
4. [Tipos de datos implementados](#4-tipos-de-datos-implementados)
5. [Estructura del proyecto](#5-estructura-del-proyecto)
6. [Instrucciones de instalación y ejecución](#6-instrucciones-de-instalación-y-ejecución)
7. [Consultas desarrolladas](#7-consultas-desarrolladas)
8. [Investigación adicional](#8-investigación-adicional)
9. [Evidencias](#9-evidencias)

---

## 1. Nombre y descripción del proyecto

**GeoMarket** es una plataforma orientada a conectar mercados locales y comercios con clientes que realizan pedidos a domicilio en distintas ciudades.

El proyecto resuelve el diseño e implementación de la base de datos que soporta la operación completa de la plataforma:

- **Cobertura geográfica y comercios:** registro de ciudades de operación, establecimientos comerciales, sus coordenadas, zonas de cobertura y servicios disponibles.
- **Catálogo de productos:** clasificación por categorías, precios vigentes, historial de cambios de precio, etiquetas de búsqueda y fichas técnicas o nutricionales con estructuras variables.
- **Gestión de clientes y pedidos:** registro de clientes, seguimiento del ciclo de vida de cada pedido (`PENDIENTE` a `ENTREGADO` o `CANCELADO`) y conservación del precio histórico de venta en el detalle de cada compra.
- **Integridad de negocio:** validación a nivel de motor mediante llaves primarias, foráneas, unicidad, restricciones `CHECK` y valores por defecto.

---

## 2. Tecnologías utilizadas

| Componente | Herramienta / Versión | Uso en el proyecto |
|---|---|---|
| Motor de base de datos | **PostgreSQL 17** | Ejecución de scripts DDL, DML y DQL |
| Administración gráfica | **pgAdmin 4** | Exploración de objetos, diagrama ER y ejecución de consultas |
| Cliente de consola | **psql** | Ejecución ordenada y reproducible de scripts SQL |
| Documentación y diagramas | **pgAdmin ERD / Draw** | Generación de los diagramas entidad-relación y relacional |
| Control de versiones | **Git / GitHub** | Organización y entrega del repositorio |

> Todo el modelo está construido en SQL estándar y funcionalidades nativas de PostgreSQL, sin extensiones externas como PostGIS ni uso de ORM.

---

## 3. Modelo de datos

### Entidades principales y relaciones

| Entidad | Rol en el sistema | Relaciones principales |
|---|---|---|
| `ciudades` | Ciudades donde opera GeoMarket | **1:N** con `clientes` y `establecimientos` |
| `clientes` | Compradores registrados | **N:1** con `ciudades`; **1:N** con `pedidos` |
| `establecimientos` | Comercios con ubicación y zona de entrega | **N:1** con `ciudades`; **1:N** con `productos` y `pedidos`; **N:M** con `servicios` |
| `servicios` | Catálogo de servicios adicionales | **N:M** con `establecimientos` mediante `establecimiento_servicios` |
| `establecimiento_servicios` | Tabla intermedia de servicios por comercio | **N:1** con `establecimientos` y `servicios` |
| `categorias` | Clasificación del catálogo | **1:N** con `productos` |
| `productos` | Artículos ofrecidos por cada establecimiento | **N:1** con `establecimientos` y `categorias`; **1:N** con `detalle_pedido` e `historial_precios` |
| `historial_precios` | Registro histórico de cambios de precio | **N:1** con `productos` |
| `pedidos` | Compras realizadas por los clientes | **N:1** con `clientes` y `establecimientos`; **1:N** con `detalle_pedido` |
| `detalle_pedido` | Líneas de cada pedido (cantidad y precio al comprar) | **N:1** con `pedidos` y `productos` (resuelve la relación **N:M** entre ambos) |

### Decisiones clave de diseño

- **Precio histórico en compras:** `detalle_pedido.precio_unitario` guarda una copia del precio vigente al momento de registrar la compra, evitando que actualizaciones posteriores en `productos.precio_actual` alteren pedidos pasados. Además, `historial_precios` audita las variaciones de precio del catálogo.
- **Columna calculada:** `detalle_pedido.subtotal` se define como `GENERATED ALWAYS AS (cantidad * precio_unitario) STORED` para mantener consistencia automática por línea.
- **Integridad referencial:** las entidades padre (`ciudades`, `clientes`, `establecimientos`, `categorias`, `productos`, `servicios`) usan `ON DELETE RESTRICT`, mientras que las tablas dependientes (`detalle_pedido`, `establecimiento_servicios`, `historial_precios`) usan `ON DELETE CASCADE`.

### Diagramas

#### Diagrama Entidad-Relación
![Modelo Entidad-Relación](docs/Diagrama_ER.png)

#### Diagrama Relacional
![Modelo Relacional](docs/modelo_relacional.svg)

---

## 4. Tipos de datos implementados

### Tipos base del modelo

| Tipo | Dónde se utiliza | Justificación |
|---|---|---|
| `BIGSERIAL` / `BIGINT` / `INTEGER` | Claves primarias, llaves foráneas y `detalle_pedido.cantidad` | Identificadores autoincrementales escalables y cantidades enteras exactas |
| `VARCHAR(n)` / `TEXT` | Nombres, correos, descripciones, direcciones y notas | `VARCHAR` acota campos cortos e indexables; `TEXT` evita truncamientos en descripciones |
| `NUMERIC(10, 2)` / `NUMERIC(5, 2)` | Precios, subtotales y porcentajes de descuento | Precisión decimal exacta para importes monetarios sin errores de redondeo |
| `BOOLEAN` | `clientes.activo`, `establecimientos.activo` | Representación directa de estado activo/inactivo |
| `DATE` / `TIMESTAMP` | `fecha_registro`, `created_at`, `fecha_pedido`, `fecha_entrega`, `fecha_cambio` | Separación entre fechas de calendario (`DATE`) y eventos con hora (`TIMESTAMP`) |

### Tipos especiales de PostgreSQL

| Tipo especial | Ubicación | Para qué se utilizó | Por qué fue apropiado |
|---|---|---|---|
| `contacto_info` (`CREATE TYPE` compuesto) | `clientes.contacto`, `establecimientos.contacto` | Agrupar `telefono_principal`, `correo_electronico` y `telefono_alternativo` | Evita repetir las mismas tres columnas en varias tablas y encapsula la estructura de contacto |
| `estado_pedido` (`CREATE TYPE` ENUM) | `pedidos.estado` | Controlar los 6 estados del ciclo de vida (`PENDIENTE`, `CONFIRMADO`, `EN_PREPARACION`, `EN_CAMINO`, `ENTREGADO`, `CANCELADO`) | Garantiza integridad de dominio directamente en el motor sin requerir una tabla catálogo adicional |
| `POINT` | `establecimientos.ubicacion` | Almacenar las coordenadas `(longitud, latitud)` de cada comercio | Tipo geométrico nativo ligero para representar ubicaciones puntuales sin instalar PostGIS |
| `POLYGON` | `establecimientos.zona_cobertura` | Delimitar el polígono del área de reparto de cada negocio | Permite validar contención (`<@`) y traslape (`&&`) de zonas usando operadores nativos |
| `TEXT[]` (`ARRAY`) | `establecimientos.dias_atencion`, `productos.etiquetas`, `productos.caracteristicas` | Guardar listas de días hábiles, etiquetas y atributos de producto | Simplifica listas cortas sin crear tablas intermedias innecesarias y permite filtros con `@>`, `&&` y `ANY` |
| `JSONB` (variante binaria de `JSON`) | `establecimientos.configuracion`, `productos.informacion_nutricional` | Almacenar horarios, métodos de pago, promociones, vitaminas y alérgenos con esquemas distintos por registro | Se eligió `JSONB` sobre `JSON` porque almacena en binario descompuesto, soporta operadores `?` y `@>`, `jsonb_set()` y evita reparsear en cada lectura |
| `XML` | `productos.ficha_tecnica` | Guardar la ficha técnica jerárquica de cada producto | El motor valida que el documento esté bien formado al insertar y permite extraer nodos con `xpath()` y `xmlexists()` |

---

## 5. Estructura del proyecto

```text
GeoMarket_DB/
├── README.md
├── docs/
│   ├── Diagrama_ER.png                  # Diagrama entidad-relación generado en pgAdmin
│   ├── investigacion.md                 # Investigación de tipos especiales y fuentes
│   └── modelo_relacional.svg            # Diagrama relacional exportado desde draw.io
├── sql/
│   ├── ddl/
│   │   ├── 01_create_database.sql       # Crea la base de datos geomarket_db
│   │   ├── 02_create_types.sql          # Define estado_pedido (ENUM) y contacto_info
│   │   ├── 03_create_tables.sql         # Crea las 10 tablas del modelo y valores DEFAULT
│   │   └── 04_constraints.sql           # Aplica PK, FK, UNIQUE, CHECK y NOT NULL
│   ├── dml/
│   │   ├── 01_insert_data.sql           # Inserta datos de prueba y reajusta secuencias
│   │   ├── 02_update_data.sql           # 9 UPDATE de precios, estados, arreglos y JSONB
│   │   └── 03_delete_data.sql           # Pruebas de RESTRICT, CASCADE y borrado limpio
│   └── dql/
│       ├── 01_basic_queries.sql         # Operadores aritméticos, comparación y lógicos
│       ├── 02_where_join_orderby.sql    # Filtros WHERE, JOIN y ORDER BY
│       ├── 03_arrays_json.sql           # Consultas sobre TEXT[] y JSONB
│       ├── 04_geometric.sql             # Consultas sobre POINT y POLYGON
│       └── 05_xml.sql                   # Consultas sobre XML con xpath() y xmlexists()
└── evidences/
    ├── pgadmin_dashboard.png            # Panel inicial de pgAdmin 4
    ├── tables_created.png               # Las 10 tablas creadas en el explorador
    └── queries_executed.png             # Ejecución de consultas y resultados en Query Tool
```

---

## 6. Instrucciones de instalación y ejecución

### Requisitos previos

- **PostgreSQL 17** (o superior) con acceso a `psql` o **pgAdmin 4**.
- Clonar o descargar este repositorio y ubicarse en la raíz del proyecto.

### Orden de ejecución

#### Paso 1 — Crear la base de datos (conectado a `postgres`)

```bash
psql -U tu_usuario -d postgres -v ON_ERROR_STOP=1 -f sql/ddl/01_create_database.sql
```

> Para reiniciar pruebas desde cero, ejecuta antes `DROP DATABASE IF EXISTS geomarket_db;` conectado a `postgres`.

#### Paso 2 — Crear tipos, tablas y restricciones (en `geomarket_db`)

```bash
psql -U tu_usuario -d geomarket_db -v ON_ERROR_STOP=1 -f sql/ddl/02_create_types.sql
psql -U tu_usuario -d geomarket_db -v ON_ERROR_STOP=1 -f sql/ddl/03_create_tables.sql
psql -U tu_usuario -d geomarket_db -v ON_ERROR_STOP=1 -f sql/ddl/04_constraints.sql
```

#### Paso 3 — Cargar y manipular los datos de prueba (DML)

```bash
psql -U tu_usuario -d geomarket_db -v ON_ERROR_STOP=1 -f sql/dml/01_insert_data.sql
psql -U tu_usuario -d geomarket_db -v ON_ERROR_STOP=1 -f sql/dml/02_update_data.sql
psql -U tu_usuario -d geomarket_db -v ON_ERROR_STOP=1 -f sql/dml/03_delete_data.sql
```

> `03_delete_data.sql` contiene dos bloques `DO` que capturan `foreign_key_violation` para demostrar el comportamiento de `ON DELETE RESTRICT`; los mensajes `NOTICE` en consola son el resultado esperado.

#### Paso 4 — Ejecutar las consultas (DQL)

```bash
psql -U tu_usuario -d geomarket_db -v ON_ERROR_STOP=1 -f sql/dql/01_basic_queries.sql
psql -U tu_usuario -d geomarket_db -v ON_ERROR_STOP=1 -f sql/dql/02_where_join_orderby.sql
psql -U tu_usuario -d geomarket_db -v ON_ERROR_STOP=1 -f sql/dql/03_arrays_json.sql
psql -U tu_usuario -d geomarket_db -v ON_ERROR_STOP=1 -f sql/dql/04_geometric.sql
psql -U tu_usuario -d geomarket_db -v ON_ERROR_STOP=1 -f sql/dql/05_xml.sql
```

#### Paso 5 — Verificar la carga e integridad

Ejecuta en `psql` o en el Query Tool de pgAdmin sobre `geomarket_db`:

```sql
\dt
SELECT 'ciudades' AS tabla, COUNT(*) FROM ciudades
UNION ALL SELECT 'clientes', COUNT(*) FROM clientes
UNION ALL SELECT 'establecimientos', COUNT(*) FROM establecimientos
UNION ALL SELECT 'categorias', COUNT(*) FROM categorias
UNION ALL SELECT 'productos', COUNT(*) FROM productos
UNION ALL SELECT 'pedidos', COUNT(*) FROM pedidos
UNION ALL SELECT 'detalle_pedido', COUNT(*) FROM detalle_pedido;
```

Conteos esperados al finalizar el flujo completo:

| Tabla | Insertados (`01_insert_data.sql`) | Finales (tras `03_delete_data.sql`) |
|---|---:|---:|
| `ciudades` | 4 | 4 |
| `clientes` | 10 | 10 |
| `establecimientos` | 6 | 6 |
| `categorias` | 6 | 6 |
| `productos` | 19 | 19 |
| `pedidos` | 16 | 15 (se elimina el pedido cancelado `11`) |
| `detalle_pedido` | 39 | 37 (eliminados en cascada con el pedido `11`) |

---

## 7. Consultas desarrolladas

| Archivo | Consultas | Necesidad de información que resuelve |
|---|---|---|
| [01_basic_queries.sql](sql/dql/01_basic_queries.sql) | `1.1` – `1.9` | Cálculo de subtotales por línea y totales por pedido (bruto y con descuento), simulación de aumento de precios del 10%, filtrado de productos, pedidos por cantidad y establecimientos mediante operadores `=`, `<>`, `>`, `<`, `>=`, `<=`, `AND`, `OR` y `NOT`. |
| [02_where_join_orderby.sql](sql/dql/02_where_join_orderby.sql) | `2.1` – `2.16` | Filtros por valor exacto, rangos `BETWEEN`, fechas, estado `ENUM` y texto parcial (`ILIKE`); cruces `INNER JOIN` (2, 3 y 4 tablas) y `LEFT JOIN` para consultar pedidos, clientes, establecimientos, productos y precios históricos; lectura de `contacto_info`; ordenamientos `ASC`, `DESC`, multicriterio y por expresiones calculadas. |
| [03_arrays_json.sql](sql/dql/03_arrays_json.sql) | `3.1` – `3.8` | Búsqueda de días de atención y etiquetas en arreglos (`@>`, `&&`, `= ANY`, `cardinality()`, `array_length()`); extracción de propiedades JSONB como objeto (`->`) y texto (`->>`) y filtrado por existencia de claves (`?`) o coincidencia parcial (`@>`). |
| [04_geometric.sql](sql/dql/04_geometric.sql) | `4.1` – `4.6` | Extracción de longitud/latitud desde `POINT`, distancia euclidiana aproximada entre comercios de la misma ciudad, detección de establecimientos dentro de zonas `POLYGON` (`<@`), zonas traslapadas (`&&`), comparación posicional (`<<`) y cálculo de área de caja delimitadora (`area(box())`, `npoints()`). |
| [05_xml.sql](sql/dql/05_xml.sql) | `5.1` – `5.4` | Extracción de nodos de la ficha técnica XML (`producto`, `peso`, `origen`, `pais_origen`, `volumen`, `unidades`) con `xpath()` y filtrado de certificaciones con `xmlexists()`. |

---

## 8. Investigación adicional

El desarrollo completo y las referencias oficiales se encuentran en [docs/investigacion.md](docs/investigacion.md). Resumen de los hallazgos principales:

### Tipos geométricos nativos (`POINT` y `POLYGON`)
- PostgreSQL incluye tipos geométricos nativos sin requerir extensiones: `point`, `line`, `lseg`, `box`, `path`, `polygon` y `circle`.
- Operadores verificados en PostgreSQL 17: `<@` (contenido en), `@>` (contiene), `&&` (traslape) y `<<` / `>>` (izquierda / derecha según caja delimitadora).
- **Limitaciones frente a PostGIS:** las coordenadas se tratan como valores planos abstractos (sin SRID ni proyección geográfica); no existe cálculo nativo de distancia geodésica en km ni `area(polygon)` directo (debe usarse `area(box(polygon))`). Para logística real a escala se requeriría PostGIS.

### Tipo `XML`, funciones y operadores
- A diferencia de `TEXT`, el tipo `XML` valida que el documento esté bien formado al momento de insertarse.
- **`xpath(expresion, campo_xml)`** evalúa expresiones XPath y retorna un arreglo `xml[]` con los nodos coincidentes (p. ej. `(xpath('//peso/text()', ficha_tecnica))[1]`).
- **`xmlexists(expresion PASSING campo_xml)`** devuelve un booleano indicando si la ruta existe en el documento, útil en cláusulas `WHERE`.

### Comparativa JSON / JSONB vs XML

| Criterio | JSON / JSONB | XML |
|---|---|---|
| Formato | Pares clave-valor y arreglos, ligero | Etiquetas jerárquicas, más verboso |
| Consulta en SQL | Operadores nativos `->`, `->>`, `@>`, `?` | Expresiones XPath mediante `xpath()` y `xmlexists()` |
| Validación de estructura | Sintaxis JSON válida; esquema libre | Validación de documento bien formado (y extensible con DTD/XSD) |
| Metadatos | No distingue atributos de elementos | Soporta atributos, namespaces, comentarios y CDATA |
| Uso en GeoMarket | Configuraciones variables e información nutricional (`JSONB`) | Fichas técnicas estructuradas por etiquetas (`XML`) |

### Ventajas y limitaciones generales de los tipos especiales
- **Ventajas:** reducen el número de tablas auxiliares para listas simples (`TEXT[]`) o datos heterogéneos (`JSONB`), garantizan validez de dominio (`ENUM`, `XML`) y encapsulan atributos repetitivos (`contacto_info`).
- **Limitaciones:** sin índices GIN los arreglos y `JSONB` no optimizan búsquedas en grandes volúmenes; además, `JSONB` no impone un esquema fijo de claves obligatorio como sí lo hacen las columnas relacionales tradicionales.

### Fuentes consultadas
- PostgreSQL Official Documentation — [Data Types](https://www.postgresql.org/docs/current/datatype.html)
- PostgreSQL Official Documentation — [Geometric Types](https://www.postgresql.org/docs/current/datatype-geometric.html) y [Geometric Functions and Operators](https://www.postgresql.org/docs/current/functions-geometry.html)
- PostgreSQL Official Documentation — [XML Functions](https://www.postgresql.org/docs/current/functions-xml.html)
- PostgreSQL Official Documentation — [JSON Types](https://www.postgresql.org/docs/current/datatype-json.html) y [JSON Functions and Operators](https://www.postgresql.org/docs/current/functions-json.html)
- PostgreSQL Official Documentation — [CREATE TYPE](https://www.postgresql.org/docs/current/sql-createtype.html)
- PostGIS Documentation — [PostGIS Reference](https://postgis.net/documentation/)

---

## 9. Evidencias

### Entorno de administración (pgAdmin 4)
![Panel principal de pgAdmin 4](evidences/pgadmin_dashboard.png)

### Tablas creadas en `geomarket_db`
![Tablas creadas en el explorador de objetos](evidences/tables_created.png)

### Ejecución y resultados de consultas DQL
![Resultados de consultas en Query Tool](evidences/queries_executed.png)

## Autor

Henry Morales
