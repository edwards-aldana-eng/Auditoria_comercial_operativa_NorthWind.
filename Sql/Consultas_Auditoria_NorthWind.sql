-- ============================================================================
-- PROYECTO: Auditoría Comercial y Operativa - Northwind Traders (2012 - 2023)
-- AUTOR: Ing. Edwards Aldana
-- MOTOR SQL: SQLite (Compatible con sintaxis estándar ANSI)
-- DESCRIPCIÓN: Extracción, limpieza y análisis de inventario, ventas, 
--              retención de clientes (churn) y tiempos logísticos.
-- ============================================================================


-- ============================================================================
-- ÁREA 1: RENDIMIENTO DE CATÁLOGO Y SALUD DEL INVENTARIO
-- ============================================================================

-- 1.1 Top 10 Categorías más rentables (Ingresos netos tras descuentos)
SELECT 
    p.CategoryID,
    c.CategoryName,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS ingresos_netos,
    MIN(o.OrderDate) AS fecha_minima,
    MAX(o.OrderDate) AS fecha_maxima
FROM Products AS p
INNER JOIN Categories AS c ON c.CategoryID = p.CategoryID
INNER JOIN "Order Details" AS od ON od.ProductID = p.ProductID
INNER JOIN Orders AS o ON od.OrderID = o.OrderID
WHERE o.OrderDate >= '2012-01-01' 
  AND o.OrderDate < '2023-01-01'
GROUP BY p.CategoryID, c.CategoryName
ORDER BY ingresos_netos DESC
LIMIT 10;


-- 1.2 Top 10 Productos más rentables
SELECT 
    p.CategoryID,
    c.CategoryName,
    p.ProductName,
    p.UnitsInStock,
    p.Discontinued,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS ingresos_netos,
    MIN(o.OrderDate) AS fecha_minima,
    MAX(o.OrderDate) AS fecha_maxima
FROM Products AS p
INNER JOIN Categories AS c ON c.CategoryID = p.CategoryID
INNER JOIN "Order Details" AS od ON od.ProductID = p.ProductID
INNER JOIN Orders AS o ON od.OrderID = o.OrderID
WHERE o.OrderDate >= '2012-01-01' 
  AND o.OrderDate < '2023-01-01'
GROUP BY p.CategoryID, c.CategoryName, p.ProductName, p.UnitsInStock, p.Discontinued
ORDER BY ingresos_netos DESC
LIMIT 10;


-- 1.3 Auditoría de inventario estancado y productos descatalogados
-- Objetivo: Detectar referencias con alto stock y baja rotación comercial.
SELECT 
    p.CategoryID,
    c.CategoryName,
    p.ProductName,
    p.UnitsInStock,
    p.Discontinued,
    COALESCE(ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2), 0) AS ingresos_netos,
    COUNT(DISTINCT o.OrderID) AS tickets
FROM Products AS p
LEFT JOIN Categories AS c ON c.CategoryID = p.CategoryID
LEFT JOIN "Order Details" AS od ON od.ProductID = p.ProductID
LEFT JOIN Orders AS o ON od.OrderID = o.OrderID
                     AND o.OrderDate >= '2012-01-01'
                     AND o.OrderDate < '2023-01-01'
GROUP BY p.CategoryID, c.CategoryName, p.ProductName, p.UnitsInStock, p.Discontinued
ORDER BY ingresos_netos ASC;


-- 1.4 Salud del almacén y riesgo de rotura de stock
-- Objetivo: Identificar productos bajo punto de pedido y stock muerto descatalogado.
SELECT 
    p.ProductName,
    p.UnitsInStock,
    p.Discontinued,
    p.ReorderLevel,
    p.UnitsOnOrder
FROM Products AS p
WHERE p.UnitsInStock >= 0
ORDER BY p.UnitsInStock ASC;


-- ============================================================================
-- ÁREA 2: DESEMPEÑO DEL EQUIPO COMERCIAL
-- ============================================================================

-- 2.1 Ranking de vendedores por ingresos netos, pedidos y política de descuentos
-- Nota de Calidad de Datos: Se excluye CompanyName = 'IT' por ser registros de prueba.
SELECT 
    e.EmployeeID,
    e.FirstName || ' ' || e.LastName AS vendedor,
    e.City,
    e.Region,
    e.Country,
    COUNT(DISTINCT o.OrderID) AS cantidad_pedidos,
    ROUND(AVG(od.Discount) * 100, 2) AS descuento_promedio_pct,
    ROUND(SUM(od.UnitPrice * od.Quantity * od.Discount), 2) AS total_descontado,
    ROUND(SUM(od.UnitPrice * od.Quantity), 2) AS ingresos_brutos,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS ingresos_generados
FROM Employees AS e
INNER JOIN Orders AS o ON o.EmployeeID = e.EmployeeID
INNER JOIN "Order Details" AS od ON od.OrderID = o.OrderID
INNER JOIN Customers AS c ON o.CustomerID = c.CustomerID
WHERE o.OrderDate >= '2012-01-01' 
  AND o.OrderDate < '2023-01-01' 
  AND c.CompanyName <> 'IT'
GROUP BY e.EmployeeID, e.FirstName, e.LastName, e.City, e.Region, e.Country
ORDER BY ingresos_generados DESC, cantidad_pedidos DESC;


-- ============================================================================
-- ÁREA 3: CARTERA DE CLIENTES, MERCADOS Y RETENCIÓN (CHURN)
-- ============================================================================

-- 3.1 Top 5 mercados (países y regiones) por facturación neta
SELECT 
    c.Region,
    c.Country,
    COUNT(DISTINCT o.OrderID) AS total_pedidos,
    COALESCE(ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2), 0) AS facturacion_total
FROM Customers AS c
INNER JOIN Orders AS o ON o.CustomerID = c.CustomerID
INNER JOIN "Order Details" AS od ON od.OrderID = o.OrderID
WHERE c.CompanyName <> 'IT' 
  AND o.OrderDate >= '2012-01-01' 
  AND o.OrderDate < '2023-01-01'
GROUP BY c.Region, c.Country
ORDER BY facturacion_total DESC
LIMIT 5;


-- 3.2 Top 5 clientes principales por facturación neta
SELECT 
    c.CustomerID,
    c.CompanyName,
    c.City,
    c.Region,
    c.Country,
    COUNT(DISTINCT o.OrderID) AS total_pedidos,
    COALESCE(ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2), 0) AS facturacion_total
FROM Customers AS c
INNER JOIN Orders AS o ON o.CustomerID = c.CustomerID
INNER JOIN "Order Details" AS od ON od.OrderID = o.OrderID
WHERE c.CompanyName <> 'IT' 
  AND o.OrderDate >= '2012-01-01' 
  AND o.OrderDate < '2023-01-01'
GROUP BY c.CustomerID, c.CompanyName, c.City, c.Region, c.Country
ORDER BY facturacion_total DESC
LIMIT 5;


-- 3.3 Detección de clientes frecuentes en riesgo de fuga (Análisis RFM)
-- Objetivo: Identificar cuentas valiosas cuya última compra supera la ventana habitual.
SELECT 
    c.CustomerID,
    c.CompanyName,
    c.City,
    c.Region,
    c.Country,
    COUNT(DISTINCT o.OrderID) AS total_pedidos,
    COALESCE(ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2), 0) AS facturacion_total,
    MAX(o.OrderDate) AS ultima_compra
FROM Customers AS c
INNER JOIN Orders AS o ON o.CustomerID = c.CustomerID
INNER JOIN "Order Details" AS od ON od.OrderID = o.OrderID
WHERE c.CompanyName <> 'IT'
GROUP BY c.CustomerID, c.CompanyName, c.City, c.Region, c.Country
ORDER BY ultima_compra ASC, total_pedidos DESC, facturacion_total DESC;


-- ============================================================================
-- ÁREA 4: LOGÍSTICA Y CUMPLIMIENTO DE ENTREGAS
-- ============================================================================

-- 4.1 Tasa global de retrasos y promedio de días de demora por transportista
SELECT 
    s.ShipperID,
    s.CompanyName AS transportista,
    COUNT(o.OrderID) AS total_envios,
    SUM(CASE WHEN o.ShippedDate > o.RequiredDate THEN 1 ELSE 0 END) AS envios_retrasados,
    ROUND(
        (SUM(CASE WHEN o.ShippedDate > o.RequiredDate THEN 1.0 ELSE 0 END) / COUNT(o.OrderID)) * 100, 
        2
    ) AS porcentaje_retraso,
    ROUND(
        AVG(CASE WHEN o.ShippedDate > o.RequiredDate THEN JULIANDAY(o.ShippedDate) - JULIANDAY(o.RequiredDate) END), 
        1
    ) AS promedio_dias_retraso
FROM Shippers AS s
INNER JOIN Orders AS o ON o.ShipVia = s.ShipperID
WHERE o.ShippedDate IS NOT NULL
GROUP BY s.ShipperID, s.CompanyName
ORDER BY porcentaje_retraso ASC;


-- 4.2 Ranking de volumen de pedidos retrasados por transportista
SELECT 
    s.ShipperID, 
    s.CompanyName AS transportista, 
    COUNT(o.OrderID) AS total_pedidos_retrasados,
    ROUND(AVG(JULIANDAY(o.ShippedDate) - JULIANDAY(o.RequiredDate)), 1) AS promedio_dias_retraso
FROM Shippers AS s 
INNER JOIN Orders AS o ON o.ShipVia = s.ShipperID
WHERE o.ShippedDate > o.RequiredDate 
GROUP BY s.ShipperID, s.CompanyName
ORDER BY total_pedidos_retrasados DESC;