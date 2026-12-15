# Investigacion: tipos especiales de PostgreSQL en GeoMarket

Este documento resume lo investigado para implementar los tipos de datos
especiales del proyecto: tipos geometricos nativos, XML, JSON/JSONB,
arreglos y tipos compuestos/enumerados.

Fuentes consultadas:

- Documentacion oficial de PostgreSQL, capitulo "Data Types":
  https://www.postgresql.org/docs/current/datatype.html
- Documentacion oficial, "Geometric Types":
  https://www.postgresql.org/docs/current/datatype-geometric.html
- Documentacion oficial, funciones y operadores geometricos:
  https://www.postgresql.org/docs/current/functions-geometry.html
- Documentacion oficial, "XML Functions":
  https://www.postgresql.org/docs/current/functions-xml.html
- Documentacion oficial, "JSON Types" y "JSON Functions and Operators":
  https://www.postgresql.org/docs/current/datatype-json.html
  https://www.postgresql.org/docs/current/functions-json.html
- Documentacion oficial, "CREATE TYPE":
  https://www.postgresql.org/docs/current/sql-createtype.html
- PostGIS (para comparar con la geometria nativa):
  https://postgis.net/documentation/

## 1. Tipos geometricos nativos (POINT y POLYGON)

PostgreSQL incluye desde siempre un conjunto de tipos geometricos
nativos: `point`, `line`, `lseg`, `box`, `path`, `polygon` y `circle`.
No requieren instalar nada, a diferencia de PostGIS, que agrega el tipo
`geometry`/`geography` con soporte real de coordenadas geograficas,
sistemas de referencia (SRID), indice espacial GiST y cientos de
funciones (`ST_Distance`, `ST_Within`, `ST_Buffer`, etc.).

En GeoMarket se usan:

- `point` en `establecimientos.ubicacion` para guardar las coordenadas
  del negocio. Se inserta como `POINT(-90.514, 14.640)` (x = longitud,
  y = latitud) y se descompone con subindices: `ubicacion[0]` y
  `ubicacion[1]`.
- `polygon` en `establecimientos.zona_cobertura` para delimitar el
  area de entrega. Se inserta con el literal
  `POLYGON '((-90.52,14.635),(-90.508,14.635),...)'` donde cada par
  `(x,y)` es un vertice y el anillo debe cerrarse repitiendo el primer
  punto.

Operadores geometricos que funcionaron en la practica (verificados en
PostgreSQL 17):

| Operador | Significado | Ejemplo usado |
|---|---|---|
| `<@` | contenido en / sobre | `ubicacion <@ zona_cobertura` (point dentro de polygon) |
| `@>` | contiene | `zona_cobertura @> ubicacion` |
| `&&` | traslape (cajas que se cruzan) | `zona_a && zona_b` |
| `<<` / `>>` | estrictamente a la izquierda / derecha | `ubicacion << point(...)` |
| `#` `##` | interseccion de caminos | no usado |

Funciones utiles: `box(geometria)` devuelve la caja delimitadora,
`area(box)` calcula el area de esa caja, `npoints(polygon)` cuenta los
vertices y `center()` devuelve el centro.

Limitaciones encontradas:

- No hay funcion de distancia entre puntos: el operador `|-` existe en
  la documentacion antigua pero en la version probada no aplica a
  `point`. Por eso la consulta 4.2 calcula la distancia euclidiana a
  mano con los subindices del point.
- `area()` no acepta `polygon` directamente; solo `box`, `circle` y
  `path`. Para el area de una zona hay que usar `area(box(polygon))`,
  que es el area de la caja delimitadora y no del poligono real.
- Las coordenadas se guardan como numeros abstractos: PostgreSQL no
  sabe que `-90.5, 14.6` es "longitud, latitud" en Guatemala. No hay
  reproyeccion, ni calculo de distancia en km reales, ni area en km².
  Eso es exactamente lo que PostGIS resuelve con `geography` y SRID.

Conclusion: para el taller los tipos nativos cumplen (representar
puntos y zonas, consultas basicas de contencion y traslape), pero un
sistema de entregas real necesitaria PostGIS.

## 2. Tipo XML y funcion xpath()

El tipo `xml` almacena documentos XML bien formados. A diferencia de
`text`, el motor valida la estructura al insertar: si el documento no
tiene un solo elemento raiz o tiene etiquetas mal cerradas, el INSERT
falla. En `productos.ficha_tecnica` se guardan fichas tecnicas como:

```xml
<ficha>
  <producto>Arroz extra</producto>
  <marca>El MILAGRO</marca>
  <peso>2.27 kg</peso>
  <pais_origen>Guatemala</pais_origen>
</ficha>
```

Para consultar dentro del documento se usa `xpath(expresion, xml)`, que
devuelve un arreglo `xml[]` con los nodos que coinciden. Ejemplos usados
en `sql/dql/05_xml.sql`:

```sql
(xpath('//producto/text()', ficha_tecnica))[1]
xmlexists('//certificaciones/certificacion' PASSING ficha_tecnica)
(xpath('//peso/text()', ficha_tecnica))[1]
```

- `//producto` busca el nodo `producto` en cualquier nivel del
documento.
- `/text()` toma el contenido de texto del nodo.
- `[1]` toma el primer elemento del arreglo devuelto.
- `xmlexists` responde solo si/no, util para filtrar productos que
tienen certificaciones.

Tambien existen `query_to_xml`, `table_to_xml` para generar XML desde
tablas, y funciones de mapeo XML (`xmltable`) para convertir nodos en
columnas.

## 3. JSON vs JSONB vs XML

En el proyecto se uso `JSONB` (la variante binaria de JSON):

- `JSON` guarda el texto original y lo vuelve a parsear en cada
  consulta.
- `JSONB` lo guarda en formato binario descompuesto: mas rapido para
  consultar, no conserva el orden ni espacios del documento original,
  y permite indices GIN y operadores como `@>`, `?`, `?|`.

Diferencias practicas JSON vs XML:

| Aspecto | JSON / JSONB | XML |
|---|---|---|
| Estructura | Pares clave-valor y arreglos, ligera | Etiquetas anidadas, verbosa |
| Consulta tipica | `->`, `->>`, `@>`, `?` (muy simple) | `xpath()` con expresiones XPath (mas complejas) |
| Esquema | Libre, no exige estructura | Puede validarse con DTD/XSD y namespaces |
| Metadatos | No tiene atributos ni namespaces | Soporta atributos, namespaces, comentarios, CDATA |
| Caso de uso natural | Datos semi-estructurados de apps web/APIs | Documentos con formato definido (fichas, facturas, SOAP) |
| Lectura humana | Compacta | Autodescriptiva pero verbosa |

En GeoMarket JSONB se uso para `configuracion` (cada establecimiento
tiene llaves distintas: zona_delivery_km, metodos_pago, horario,
promociones) y para `informacion_nutricional` (cada producto tiene
macronutrientes, alergenos, vitaminas segun aplique). XML se reservo
para `ficha_tecnica`, donde el formato de etiquetas es más parecido a
una ficha de producto tradicional.

Ventaja de JSONB: consultar `configuracion ->> 'zona_delivery_km'` es
mucho mas directo que navegar XPath. Desventaja: al no tener esquema,
no hay garantia de que todos los registros tengan las mismas llaves;
por eso se usan los operadores `?` y `@>` para verificar existencia.

## 4. Arreglos (ARRAY)

Los arreglos de PostgreSQL son tipos reales: `TEXT[]` en
`dias_atencion`, `etiquetas` y `caracteristicas`. Operadores usados:

- `@>` contiene: `etiquetas @> ARRAY['fresco']`
- `&&` traslape: registros que comparten al menos un elemento
- `= ANY(array)`: buscar un elemento puntual
- `array_length()` / `cardinality()`: contar elementos
- `array_append()`: agregar un elemento en un UPDATE

Ventaja: una sola columna reemplaza una tabla intermedia cuando la
lista es simple y no necesita atributos propios. Desventaja: no se
pueden indexar facilmente elementos individuales (sin indice GIN) ni
hacer JOIN sobre elementos.

## 5. Tipo compuesto y ENUM (CREATE TYPE)

- `estado_pedido` es un ENUM: PostgreSQL valida que solo existan los 6
  estados y ademas tiene orden interno (sirve para ORDER BY por ciclo
  de vida si se deseara).
- `contacto_info` es un tipo compuesto (como una mini-fila). Se usa en
  `clientes.contacto` y `establecimientos.contacto`, y sus campos se
  acceden con `(contacto).telefono_principal` o
  `contacto.telefono_principal` en consultas.

Ambos se crearon con `CREATE TYPE` en `02_create_types.sql`, tal como
pide el enunciado.

## 6. Resumen de decisiones

| Tipo | Donde se uso | Por que |
|---|---|---|
| `contacto_info` (compuesto) | clientes, establecimientos | Agrupa 3 datos de contacto sin repetir columnas |
| `estado_pedido` (ENUM) | pedidos.estado | Dominio cerrado de estados validados por el motor |
| `point` | establecimientos.ubicacion | Coordenada exacta del negocio (x,y) |
| `polygon` | establecimientos.zona_cobertura | Area de entrega delimitada por vertices |
| `TEXT[]` | dias_atencion, etiquetas, caracteristicas | Listas simples sin tabla extra |
| `JSONB` | configuracion, informacion_nutricional | Estructuras variables por registro, consultas rapidas |
| `XML` | productos.ficha_tecnica | Documento tecnico con formato jerarquico validado |
