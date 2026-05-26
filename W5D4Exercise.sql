-- ============================================
-- Ho eliminato il database se esisteva già
-- per ripartire da zero ogni volta
-- ============================================
DROP DATABASE IF EXISTS fumetteria;

-- ============================================
-- Ho creato il database fumetteria
-- ============================================
CREATE DATABASE IF NOT EXISTS fumetteria;
USE fumetteria;

-- ============================================
-- Ho creato prima le tabelle senza FK
-- per evitare errori di dipendenza
-- ============================================

-- Ho creato la tabella Editore con
-- codice, ragione sociale e paese
CREATE TABLE Editore (
    cod_editore     INT           AUTO_INCREMENT PRIMARY KEY,
    ragione_sociale VARCHAR(100)  NOT NULL,
    paese           VARCHAR(50)
);

-- Ho creato la tabella Genere con
-- codice e nome del genere
CREATE TABLE Genere (
    cod_genere  INT         AUTO_INCREMENT PRIMARY KEY,
    nome        VARCHAR(50) NOT NULL
);

-- Ho creato la tabella Cliente con
-- codice, nome, indirizzo, telefono ed email
CREATE TABLE Cliente (
    cod_cliente INT          AUTO_INCREMENT PRIMARY KEY,
    nome        VARCHAR(100) NOT NULL,
    indirizzo   VARCHAR(150),
    tel         VARCHAR(20),
    email       VARCHAR(100)
);

-- ============================================
-- Ho creato la tabella Manga collegata
-- a Editore tramite FK
-- ============================================
CREATE TABLE Manga (
    cod_manga   INT          AUTO_INCREMENT PRIMARY KEY,
    titolo      VARCHAR(150) NOT NULL,
    prezzo      DECIMAL(6,2) NOT NULL,
    cod_editore INT          NOT NULL,
    FOREIGN KEY (cod_editore) REFERENCES Editore(cod_editore)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- ============================================
-- Ho creato le tabelle specializzate
-- Comics e ActionFigure che condividono
-- la PK con Manga (ereditarietà)
-- ============================================
CREATE TABLE Comics (
    cod_manga  INT PRIMARY KEY,
    num_pagine INT,
    FOREIGN KEY (cod_manga) REFERENCES Manga(cod_manga)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE ActionFigure (
    cod_manga INT PRIMARY KEY,
    scala     VARCHAR(20),
    materiale VARCHAR(50),
    FOREIGN KEY (cod_manga) REFERENCES Manga(cod_manga)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- ============================================
-- Ho creato la tabella ponte Manga - Genere
-- per gestire la relazione molti a molti
-- ============================================
CREATE TABLE Manga_Genere (
    cod_manga  INT NOT NULL,
    cod_genere INT NOT NULL,
    PRIMARY KEY (cod_manga, cod_genere),
    FOREIGN KEY (cod_manga)  REFERENCES Manga(cod_manga)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (cod_genere) REFERENCES Genere(cod_genere)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- ============================================
-- Ho creato la tabella Ordine collegata
-- a Cliente tramite FK
-- ============================================
CREATE TABLE Ordine (
    cod_ordine  INT          AUTO_INCREMENT PRIMARY KEY,
    data        DATE         NOT NULL,
    tot_ordine  DECIMAL(8,2),
    cod_cliente INT          NOT NULL,
    FOREIGN KEY (cod_cliente) REFERENCES Cliente(cod_cliente)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- ============================================
-- Ho creato la tabella ponte Ordine - Manga
-- per gestire la relazione molti a molti
-- con quantità e prezzo unitario
-- ============================================
CREATE TABLE Ordine_Manga (
    cod_ordine INT          NOT NULL,
    cod_manga  INT          NOT NULL,
    quantita   INT          NOT NULL DEFAULT 1,
    prezzo_uni DECIMAL(6,2) NOT NULL,
    PRIMARY KEY (cod_ordine, cod_manga),
    FOREIGN KEY (cod_ordine) REFERENCES Ordine(cod_ordine)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (cod_manga)  REFERENCES Manga(cod_manga)
        ON DELETE RESTRICT ON UPDATE CASCADE
);
-- ============================================
-- Ho popolato le tabelle con i dati di test
-- ============================================

-- Ho inserito 3 editori
INSERT INTO Editore (ragione_sociale, paese) VALUES
    ('Panini Comics', 'Italia'),
    ('Star Comics',   'Italia'),
    ('Shueisha',      'Giappone');

-- Ho inserito 3 generi
INSERT INTO Genere (nome) VALUES
    ('Shonen'),
    ('Seinen'),
    ('Fantasy');

-- Ho inserito 3 clienti
INSERT INTO Cliente (nome, indirizzo, tel, email) VALUES
    ('Mario Rossi',   'Via Roma 1, Milano',   '333-1111111', 'mario@email.it'),
    ('Lucia Bianchi', 'Corso Italia 5, Roma', '333-2222222', 'lucia@email.it'),
    ('Dario Verdi',   'Via Po 10, Torino',    '333-3333333', 'dario@email.it');

-- Ho inserito 4 prodotti manga
INSERT INTO Manga (titolo, prezzo, cod_editore) VALUES
    ('One Piece Vol.1',    5.90,  1),
    ('Berserk Vol.1',      7.50,  2),
    ('Demon Slayer Vol.1', 5.90,  3),
    ('Action Fig. Luffy',  29.90, 1);

-- Ho specificato che i primi 3 sono Comics
INSERT INTO Comics (cod_manga, num_pagine) VALUES
    (1, 200),
    (2, 240),
    (3, 192);

-- Ho specificato che il 4° è una Action Figure
INSERT INTO ActionFigure (cod_manga, scala, materiale) VALUES
    (4, '1:6', 'PVC');

-- Ho collegato i manga ai loro generi
INSERT INTO Manga_Genere (cod_manga, cod_genere) VALUES
    (1, 1),  -- One Piece → Shonen
    (2, 2),  -- Berserk   → Seinen
    (2, 3),  -- Berserk   → Fantasy
    (3, 1);  -- Demon Slayer → Shonen

-- Ho inserito 2 ordini
INSERT INTO Ordine (data, tot_ordine, cod_cliente) VALUES
    ('2025-05-01', 17.30, 1),
    ('2025-05-10', 35.40, 2);

-- Ho inserito i dettagli degli ordini
INSERT INTO Ordine_Manga (cod_ordine, cod_manga, quantita, prezzo_uni) VALUES
    (1, 1, 2, 5.90),   -- Ordine 1: 2x One Piece
    (1, 2, 1, 5.50),   -- Ordine 1: 1x Berserk
    (2, 3, 2, 5.90),   -- Ordine 2: 2x Demon Slayer
    (2, 4, 1, 29.90);  -- Ordine 2: 1x Action Figure

-- ============================================
-- Ho verificato il risultato finale con una
-- JOIN tra tutte le tabelle principali
-- ============================================
SELECT o.cod_ordine, c.nome, o.data, m.titolo, om.quantita
FROM Ordine o
JOIN Cliente c  ON o.cod_cliente = c.cod_cliente
JOIN Ordine_Manga om ON o.cod_ordine = om.cod_ordine
JOIN Manga m    ON om.cod_manga = m.cod_manga;