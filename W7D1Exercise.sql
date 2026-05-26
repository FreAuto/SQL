USE AdventureWorksDW;

-- ============================================================
-- ESERCIZIO 1
-- Verificare che ProductKey sia una chiave primaria in dimproduct
-- Per verificare che un campo sia PK devo controllare due cose:
-- 1. Non ci sono valori NULL
-- 2. Non ci sono valori duplicati
-- Se entrambi i conteggi restituiscono 0, allora è una PK
-- ============================================================

-- Controllo valori NULL
SELECT COUNT(*) AS ValoriNull
FROM dimproduct
WHERE ProductKey IS NULL;

-- Controllo valori duplicati
-- Se MAX(conteggio) = 1 significa che ogni valore compare una sola volta
SELECT ProductKey, COUNT(*) AS Conteggio
FROM dimproduct
GROUP BY ProductKey
HAVING COUNT(*) > 1;

-- In alternativa, confronto il totale righe con i valori distinti:
-- Se sono uguali, non ci sono duplicati
SELECT 
    COUNT(*) AS TotaleRighe,
    COUNT(DISTINCT ProductKey) AS ValoriDistinti
FROM dimproduct;


-- ============================================================
-- ESERCIZIO 2
-- Verificare che la combinazione SalesOrderNumber + SalesOrderLineNumber
-- sia una chiave primaria in factresellersales
-- La logica è la stessa: cerco combinazioni duplicate
-- Se la query non restituisce righe, la combinazione è una PK
-- ============================================================

-- Controllo combinazioni duplicate
SELECT 
    SalesOrderNumber,
    SalesOrderLineNumber,
    COUNT(*) AS Conteggio
FROM factresellersales
GROUP BY SalesOrderNumber, SalesOrderLineNumber
HAVING COUNT(*) > 1;

-- Confronto totale righe con combinazioni distinte
SELECT 
    COUNT(*) AS TotaleRighe,
    COUNT(DISTINCT CONCAT(SalesOrderNumber, '-', SalesOrderLineNumber)) AS CombinazioniDistinte
FROM factresellersales;


-- ============================================================
-- ESERCIZIO 3
-- Contare il numero di transazioni realizzate ogni giorno
-- a partire dal 1 Gennaio 2020
-- Raggruppo per OrderDate e conto le righe (ogni riga = una transazione)
-- ============================================================

SELECT 
    f.OrderDate                     AS Data,
    COUNT(f.SalesOrderLineNumber)   AS NumeroTransazioni
FROM factresellersales f
WHERE f.OrderDate >= '2020-01-01'
GROUP BY f.OrderDate
ORDER BY f.OrderDate;


-- ============================================================
-- ESERCIZIO 4
-- Calcolare fatturato totale, quantità totale venduta e prezzo medio
-- per prodotto, a partire dal 1 Gennaio 2020
-- Unisco factresellersales con dimproduct per avere il nome del prodotto
-- Raggruppo per prodotto e applico le funzioni di aggregazione
-- ============================================================

SELECT 
    p.EnglishProductName            AS NomeProdotto,
    SUM(f.SalesAmount)              AS FatturatoTotale,
    SUM(f.OrderQuantity)            AS QuantitaTotaleVenduta,
    AVG(f.UnitPrice)                AS PrezzoMedioVendita
FROM factresellersales f
JOIN dimproduct p 
    ON f.ProductKey = p.ProductKey
WHERE f.OrderDate >= '2020-01-01'
GROUP BY p.EnglishProductName
ORDER BY FatturatoTotale DESC;


-- ============================================================
-- ESERCIZIO 5
-- Calcolare fatturato totale e quantità totale venduta per categoria
-- Devo collegare factresellersales → dimproduct → dimproductsubcategory → dimproductcategory
-- Raggruppo per nome categoria
-- ============================================================

SELECT 
    c.EnglishProductCategoryName    AS Categoria,
    SUM(f.SalesAmount)              AS FatturatoTotale,
    SUM(f.OrderQuantity)            AS QuantitaTotaleVenduta
FROM factresellersales f
JOIN dimproduct p 
    ON f.ProductKey = p.ProductKey
JOIN dimproductsubcategory s 
    ON p.ProductSubcategoryKey = s.ProductSubcategoryKey
JOIN dimproductcategory c 
    ON s.ProductCategoryKey = c.ProductCategoryKey
GROUP BY c.EnglishProductCategoryName
ORDER BY FatturatoTotale DESC;
-- ============================================================
-- ESERCIZIO 6
-- Calcolare il fatturato totale per città a partire dal 1 Gennaio 2020
-- Mostro solo le città con fatturato superiore a 60.000
-- Devo collegare factresellersales → dimreseller → dimgeography
-- Uso HAVING per filtrare i gruppi dopo l'aggregazione
-- (non posso usare WHERE perché il filtro riguarda un valore aggregato)
-- ============================================================

SELECT 
    g.City                          AS Citta,
    SUM(f.SalesAmount)              AS FatturatoTotale
FROM factresellersales f
JOIN dimreseller r 
    ON f.ResellerKey = r.ResellerKey
JOIN dimgeography g 
    ON r.GeographyKey = g.GeographyKey
WHERE f.OrderDate >= '2020-01-01'
GROUP BY g.City
HAVING SUM(f.SalesAmount) > 60000
ORDER BY FatturatoTotale DESC;