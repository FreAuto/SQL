USE AdventureWorksDW;

-- ============================================================
-- ESERCIZIO 1
-- Anagrafica prodotti con sottocategoria
-- ============================================================

-- Versione con JOIN
SELECT 
    p.ProductKey,
    p.EnglishProductName,
    p.Color,
    s.EnglishProductSubcategoryName
FROM dimproduct p
JOIN dimproductsubcategory s 
    ON p.ProductSubcategoryKey = s.ProductSubcategoryKey;

-- Versione con SUBQUERY
SELECT 
    p.ProductKey,
    p.EnglishProductName,
    p.Color,
    (SELECT s.EnglishProductSubcategoryName 
     FROM dimproductsubcategory s 
     WHERE s.ProductSubcategoryKey = p.ProductSubcategoryKey) AS EnglishProductSubcategoryName
FROM dimproduct p;


-- ============================================================
-- ESERCIZIO 2
-- Anagrafica prodotti con sottocategoria e categoria
-- ============================================================

-- Versione con JOIN
SELECT 
    p.ProductKey,
    p.EnglishProductName,
    s.EnglishProductSubcategoryName,
    c.EnglishProductCategoryName
FROM dimproduct p
JOIN dimproductsubcategory s 
    ON p.ProductSubcategoryKey = s.ProductSubcategoryKey
JOIN dimproductcategory c 
    ON s.ProductCategoryKey = c.ProductCategoryKey;

-- Versione con SUBQUERY
SELECT 
    p.ProductKey,
    p.EnglishProductName,
    (SELECT s.EnglishProductSubcategoryName 
     FROM dimproductsubcategory s 
     WHERE s.ProductSubcategoryKey = p.ProductSubcategoryKey) AS Sottocategoria,
    (SELECT c.EnglishProductCategoryName 
     FROM dimproductcategory c 
     JOIN dimproductsubcategory s 
         ON c.ProductCategoryKey = s.ProductCategoryKey
     WHERE s.ProductSubcategoryKey = p.ProductSubcategoryKey) AS Categoria
FROM dimproduct p;


-- ============================================================
-- ESERCIZIO 3
-- Elenco dei soli prodotti venduti
-- ============================================================

-- Versione con JOIN
SELECT DISTINCT
    p.ProductKey,
    p.EnglishProductName
FROM dimproduct p
JOIN factresellersales f 
    ON p.ProductKey = f.ProductKey;

-- Versione con SUBQUERY (IN)
SELECT 
    p.ProductKey,
    p.EnglishProductName
FROM dimproduct p
WHERE p.ProductKey IN (
    SELECT f.ProductKey 
    FROM factresellersales f
);


-- ============================================================
-- ESERCIZIO 4
-- Elenco prodotti NON venduti (solo prodotti finiti)
-- ============================================================

-- Versione con LEFT JOIN
SELECT 
    p.ProductKey,
    p.EnglishProductName
FROM dimproduct p
LEFT JOIN factresellersales f 
    ON p.ProductKey = f.ProductKey
WHERE f.ProductKey IS NULL
  AND p.FinishedGoodsFlag = 1;

-- Versione con SUBQUERY (NOT IN)
SELECT 
    p.ProductKey,
    p.EnglishProductName
FROM dimproduct p
WHERE p.ProductKey NOT IN (
    SELECT f.ProductKey 
    FROM factresellersales f
)
AND p.FinishedGoodsFlag = 1;


-- ============================================================
-- ESERCIZIO 5
-- Transazioni di vendita con nome prodotto
-- ============================================================

-- Versione con JOIN
SELECT 
    f.SalesOrderNumber,
    f.SalesOrderLineNumber,
    f.OrderDate,
    f.UnitPrice,
    f.OrderQuantity,
    f.TotalProductCost,
    p.EnglishProductName
FROM factresellersales f
JOIN dimproduct p 
    ON f.ProductKey = p.ProductKey;

-- Versione con SUBQUERY
SELECT 
    f.SalesOrderNumber,
    f.SalesOrderLineNumber,
    f.OrderDate,
    f.UnitPrice,
    f.OrderQuantity,
    f.TotalProductCost,
    (SELECT p.EnglishProductName 
     FROM dimproduct p 
     WHERE p.ProductKey = f.ProductKey) AS EnglishProductName
FROM factresellersales f;


-- ============================================================
-- ESERCIZIO 6
-- Transazioni di vendita con categoria prodotto
-- ============================================================
-- Versione con JOIN
SELECT 
    f.SalesOrderNumber,
    f.SalesOrderLineNumber,
    p.EnglishProductName,
    c.EnglishProductCategoryName
FROM factresellersales f
JOIN dimproduct p 
    ON f.ProductKey = p.ProductKey
JOIN dimproductsubcategory s 
    ON p.ProductSubcategoryKey = s.ProductSubcategoryKey
JOIN dimproductcategory c 
    ON s.ProductCategoryKey = c.ProductCategoryKey;


-- ============================================================
-- ESERCIZIO 7
-- Elenco reseller con area geografica
-- ============================================================

-- Versione con JOIN
SELECT 
    r.ResellerKey,
    r.ResellerName,
    r.BusinessType,
    g.City,
    g.StateProvinceName,
    g.EnglishCountryRegionName
FROM dimreseller r
JOIN dimgeography g 
    ON r.GeographyKey = g.GeographyKey;

-- Versione con SUBQUERY
SELECT 
    r.ResellerKey,
    r.ResellerName,
    r.BusinessType,
    (SELECT g.City 
     FROM dimgeography g 
     WHERE g.GeographyKey = r.GeographyKey) AS City,
    (SELECT g.EnglishCountryRegionName 
     FROM dimgeography g 
     WHERE g.GeographyKey = r.GeographyKey) AS Paese
FROM dimreseller r;


-- ============================================================
-- ESERCIZIO 8
-- Transazioni complete: vendite + prodotto + categoria + reseller + geografia
-- ============================================================

-- Versione con JOIN
SELECT 
    f.SalesOrderNumber,
    f.SalesOrderLineNumber,
    f.OrderDate,
    f.UnitPrice,
    f.OrderQuantity          AS Quantity,
    f.TotalProductCost,
    p.EnglishProductName     AS NomeProdotto,
    c.EnglishProductCategoryName AS Categoria,
    r.ResellerName           AS NomeReseller,
    g.City                   AS Citta,
    g.StateProvinceName      AS Regione,
    g.EnglishCountryRegionName AS Paese
FROM factresellersales f
JOIN dimproduct p 
    ON f.ProductKey = p.ProductKey
JOIN dimproductsubcategory s 
    ON p.ProductSubcategoryKey = s.ProductSubcategoryKey
JOIN dimproductcategory c 
    ON s.ProductCategoryKey = c.ProductCategoryKey
JOIN dimreseller r 
    ON f.ResellerKey = r.ResellerKey
JOIN dimgeography g 
    ON r.GeographyKey = g.GeographyKey;
    