-- =====================================================================
-- BANCO DE DADOS: CAMPEONATO DE XADREZ
-- Baseado no esquema relacional da solução do trabalho 2
-- =====================================================================

DROP TABLE IF EXISTS Movimento, Joga, Jogo, MedioSal, Salao, Acomoda, Hotel,
                     CampPart, Jogador, Arbitro, Participante, Pais CASCADE;

-- Países numerados em ordem alfabética
CREATE TABLE Pais (
    NumPais    INTEGER PRIMARY KEY,
    NomePais   VARCHAR(50) NOT NULL UNIQUE,
    NumClubes  INTEGER NOT NULL CHECK (NumClubes >= 0)
);

-- TipoPart: 'J' = jogador, 'A' = árbitro
CREATE TABLE Participante (
    NumAssoc    INTEGER PRIMARY KEY,
    NomeAssoc   VARCHAR(80) NOT NULL,
    Endereco    VARCHAR(120),
    TelContato  VARCHAR(20),
    CodPais     INTEGER NOT NULL REFERENCES Pais,
    TipoPart    CHAR(1) NOT NULL CHECK (TipoPart IN ('J', 'A'))
);

CREATE TABLE Jogador (
    NumAssoc  INTEGER PRIMARY KEY REFERENCES Participante,
    Nivel     SMALLINT NOT NULL CHECK (Nivel BETWEEN 1 AND 10)
);

CREATE TABLE Arbitro (
    NumAssoc  INTEGER PRIMARY KEY REFERENCES Participante
);

-- Campeonatos em que cada participante já participou e como
CREATE TABLE CampPart (
    NumAssoc      INTEGER REFERENCES Participante,
    NomeCamp      VARCHAR(80),
    TipoParticip  CHAR(1) NOT NULL CHECK (TipoParticip IN ('J', 'A')),
    PRIMARY KEY (NumAssoc, NomeCamp)
);

CREATE TABLE Hotel (
    NomeHotel  VARCHAR(80) PRIMARY KEY,
    EndHotel   VARCHAR(120),
    Telefone   VARCHAR(20)
);

CREATE TABLE Acomoda (
    NomeHotel    VARCHAR(80) REFERENCES Hotel,
    NumAssoc     INTEGER REFERENCES Participante,
    DataEntrada  DATE NOT NULL,
    DataSaida    DATE NOT NULL,
    PRIMARY KEY (NomeHotel, NumAssoc),
    CHECK (DataSaida >= DataEntrada)
);

CREATE TABLE Salao (
    IdSal       INTEGER PRIMARY KEY,
    NomeHotel   VARCHAR(80) NOT NULL REFERENCES Hotel,
    Capacidade  INTEGER NOT NULL CHECK (Capacidade > 0)
);

-- Meios de retransmissão do salão (rádio, TV, vídeo...)
CREATE TABLE MedioSal (
    IdSal  INTEGER REFERENCES Salao,
    Medio  VARCHAR(30),
    PRIMARY KEY (IdSal, Medio)
);

CREATE TABLE Jogo (
    CodJogo   INTEGER PRIMARY KEY,
    NumArb    INTEGER NOT NULL REFERENCES Arbitro,
    IdSal     INTEGER NOT NULL REFERENCES Salao,
    EntrVend  INTEGER NOT NULL DEFAULT 0 CHECK (EntrVend >= 0),
    DiaJorn   SMALLINT NOT NULL,
    MesJorn   SMALLINT NOT NULL,
    AnoJorn   SMALLINT NOT NULL,
    -- garante que a jornada é uma data válida (ex.: não aceita 31/02)
    CHECK (make_date(AnoJorn, MesJorn, DiaJorn) IS NOT NULL),

    -- R7: no máximo um jogo por salão por dia
    CONSTRAINT jogo_um_por_salao_dia UNIQUE (IdSal, AnoJorn, MesJorn, DiaJorn)
);

CREATE TABLE Joga (
    CodJogo     INTEGER REFERENCES Jogo ON DELETE CASCADE,
    NumJogador  INTEGER REFERENCES Jogador,
    Cor         VARCHAR(7) NOT NULL CHECK (Cor IN ('brancas', 'pretas')),
    -- R6: o mesmo jogador não aparece duas vezes no mesmo jogo
    PRIMARY KEY (CodJogo, NumJogador),
    -- R1 (parte do máximo): cada cor só uma vez por jogo -> no máximo 2 jogadores
    CONSTRAINT joga_uma_cor_por_jogo UNIQUE (CodJogo, Cor)
);

CREATE TABLE Movimento (
    CodJogo     INTEGER REFERENCES Jogo ON DELETE CASCADE,
    IdMov       SMALLINT CHECK (IdMov > 0),
    Jogada      VARCHAR(10) NOT NULL,
    Comentario  VARCHAR(200),
    PRIMARY KEY (CodJogo, IdMov)
);
