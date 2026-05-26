# ============================================
# PASSO 1 - Prima cosa ho esplorato la tabella
# prodotti per vedere com'è fatta
# ============================================
SELECT * FROM dimproduct;

# ============================================
# PASSO 2 - Ho selezionato solo le colonne
# che mi interessavano e le ho rinominate
# in italiano con gli alias
# ============================================
SELECT 
    ProductKey AS 'Codice Prodotto',
    ProductAlternateKey AS 'Modello',
    EnglishProductName AS 'Nome Prodotto',
    Color AS 'Colore',
    StandardCost AS 'Costo Standard',
    FinishedGoodsFlag AS 'Prodotto Finito'
FROM dimproduct;

# ============================================
# PASSO 3 - Ho filtrato i risultati mostrando
# solo i prodotti finiti, cioè quelli con
# FinishedGoodsFlag uguale a 1
# ============================================
SELECT 
    ProductKey AS 'Codice Prodotto',
    ProductAlternateKey AS 'Modello',
    EnglishProductName AS 'Nome Prodotto',
    Color AS 'Colore',
    StandardCost AS 'Costo Standard',
    FinishedGoodsFlag AS 'Prodotto Finito'
FROM dimproduct
WHERE FinishedGoodsFlag = 1;

# ============================================
# PASSO 4 - Ho filtrato i prodotti il cui
# codice modello inizia con FR oppure BK
# usando LIKE con il carattere jolly %
# ============================================
SELECT 
    ProductKey AS 'Codice Prodotto',
    ProductAlternateKey AS 'Modello',
    EnglishProductName AS 'Nome Prodotto',
    StandardCost AS 'Costo Standard',
    ListPrice AS 'Prezzo Listino'
FROM dimproduct
WHERE ProductAlternateKey LIKE 'FR%' 
   OR ProductAlternateKey LIKE 'BK%';

# ============================================
# PASSO 5 - Ho arricchito la query precedente
# aggiungendo il Markup, calcolato come
# differenza tra ListPrice e StandardCost
# ============================================
SELECT 
    ProductKey AS 'Codice Prodotto',
    ProductAlternateKey AS 'Modello',
    EnglishProductName AS 'Nome Prodotto',
    StandardCost AS 'Costo Standard',
    ListPrice AS 'Prezzo Listino',
    ListPrice - StandardCost AS 'Markup'
FROM dimproduct
WHERE ProductAlternateKey LIKE 'FR%' 
   OR ProductAlternateKey LIKE 'BK%';

# ============================================
# PASSO 6 - Ho cercato i prodotti finiti
# con prezzo di listino compreso tra
# 1000 e 2000, usando BETWEEN
# ============================================
SELECT 
    ProductKey AS 'Codice Prodotto',
    EnglishProductName AS 'Nome Prodotto',
    ListPrice AS 'Prezzo Listino',
    FinishedGoodsFlag AS 'Prodotto Finito'
FROM dimproduct
WHERE FinishedGoodsFlag = 1
  AND ListPrice BETWEEN 1000 AND 2000;

# ============================================
# PASSO 7 - Ho esplorato la tabella degli
# impiegati aziendali per vedere com'è fatta
# ============================================
SELECT * FROM dimemployee;

# ============================================
# PASSO 8 - Ho filtrato solo gli agenti,
# cioè i dipendenti con SalesPersonFlag = 1
# ============================================
SELECT 
    EmployeeKey AS 'Codice Impiegato',
    FirstName AS 'Nome',
    LastName AS 'Cognome',
    Title AS 'Ruolo',
    SalesPersonFlag AS 'Agente'
FROM dimemployee
WHERE SalesPersonFlag = 1;

# ============================================
# PASSO 9 - Ho interrogato la tabella vendite
# filtrando le transazioni dal 1 gennaio 2020
# solo per i prodotti 597, 598, 477 e 214
# e ho calcolato il profitto per ogni
# transazione come SalesAmount - TotalProductCost
# ============================================
SELECT 
    ProductKey AS 'Codice Prodotto',
    OrderDate AS 'Data Ordine',
    SalesAmount AS 'Vendite',
    TotalProductCost AS 'Costo',
    SalesAmount - TotalProductCost AS 'Profitto'
FROM factresellersales
WHERE OrderDate >= '2020-01-01'
  AND ProductKey IN (597, 598, 477, 214);