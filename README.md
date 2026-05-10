# SQL Window Functions - E-commerce Analysis

Proyecto realizado como parte de mi formación en Ingeniería de Datos en Ian Saura.

El objetivo fue practicar el uso de Window Functions en SQL utilizando un dataset de e-commerce cargado en SQLite mediante DBeaver.

## Objetivo del proyecto

Analizar ventas de e-commerce aplicando funciones de ventana para responder preguntas de negocio como:

- ¿Cuáles son los productos más vendidos por categoría?
- ¿Cómo evolucionan las ventas mes a mes?
- ¿Qué meses tuvieron crecimiento o caída respecto al mes anterior?
- ¿Cómo se acumulan los ingresos a lo largo del tiempo?
- ¿Quiénes son los principales clientes dentro de cada segmento?

## Herramientas utilizadas

- DBeaver
- SQLite
- SQL
- CSV como fuente de datos
- Git y GitHub

## Dataset

El proyecto usa un dataset de e-commerce compuesto por las siguientes tablas:

- ecommerce_brands
- ecommerce_categories
- ecommerce_customers
- ecommerce_inventory
- ecommerce_order_items
- ecommerce_orders
- ecommerce_products
- ecommerce_promotions
- ecommerce_reviews
- ecommerce_suppliers
- ecommerce_warehouses

Los archivos CSV fueron importados manualmente en DBeaver dentro de una base SQLite llamada:

```text
ecommerce_window_functions.sqlite
```

## Consultas desarrolladas

El archivo principal del proyecto es:

```text
window_functions_analysis.sql
```

Incluye las siguientes consultas:

1. Validación de tablas importadas y cantidad de registros.
2. Ranking de productos por categoría usando `ROW_NUMBER()`, `RANK()` y `DENSE_RANK()`.
3. Comparación de ventas mensuales usando `LAG()`.
4. Running total mensual usando `SUM() OVER()`.
5. Ranking de clientes por segmento usando `RANK()` y `SUM() OVER(PARTITION BY)`.

## Conceptos practicados

### PARTITION BY

Permite dividir los datos en grupos sin perder el detalle de cada fila. En este proyecto se usó para calcular rankings por categoría y por segmento.

### ORDER BY dentro de OVER

Define el orden dentro de cada ventana. Es clave para rankings, comparaciones temporales y acumulados.

### ROW_NUMBER, RANK y DENSE_RANK

Se usaron para comparar productos dentro de cada categoría:

- `ROW_NUMBER()` asigna una posición única a cada fila.
- `RANK()` permite empates y deja saltos en la numeración.
- `DENSE_RANK()` permite empates sin dejar saltos.

### LAG y LEAD

Permiten comparar una fila con una fila anterior o posterior. En este proyecto se usó `LAG()` para comparar ventas mensuales contra el mes anterior.

### Running Total

Se calculó el acumulado de ingresos mes a mes usando:

```sql
SUM(monthly_revenue) OVER (
    ORDER BY order_month
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
)
```

## Cómo ejecutar el proyecto

1. Abrir DBeaver.
2. Crear una conexión SQLite.
3. Crear o seleccionar la base `ecommerce_window_functions.sqlite`.
4. Importar los CSV como tablas.
5. Abrir el archivo `window_functions_analysis.sql`.
6. Seleccionar cada query completa y ejecutarla con `Ctrl + Enter`.

Nota: DBeaver puede subrayar algunas CTEs como si fueran errores, por ejemplo `monthly_sales` o `ranked_customers`. Si se ejecuta el bloque completo desde `WITH` hasta el `SELECT` final, la consulta corre correctamente.

## Principales aprendizajes

Este proyecto me ayudó a entender cómo las Window Functions permiten hacer análisis avanzados sin perder granularidad. A diferencia de un `GROUP BY`, que resume filas, las funciones de ventana permiten calcular rankings, comparaciones y acumulados manteniendo el detalle necesario para analizar cada categoría, cliente o período.

## Historia para entrevista

En este proyecto trabajé con datos de e-commerce importados desde CSV a SQLite usando DBeaver. Primero validé la carga de datos y entendí las relaciones entre órdenes, productos, categorías y clientes. Luego desarrollé consultas con Window Functions para rankear productos por categoría, comparar ventas mensuales con `LAG()`, calcular acumulados con `SUM() OVER()` y detectar los mejores clientes por segmento.

El resultado fue un análisis SQL reutilizable que demuestra manejo de CTEs, joins, agregaciones y funciones de ventana aplicadas a preguntas reales de negocio.
