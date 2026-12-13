-- =====================================================================
-- DADOS DE TESTE
-- Rodar numa única transação: R1, R3 e R5 só são checadas no COMMIT
-- =====================================================================

-- numerados em ordem alfabética
INSERT INTO Pais (NumPais, NomePais, NumClubes) VALUES
    (1, 'Argentina', 120), (2, 'Brasil', 340), (3, 'Espanha', 410),
    (4, 'Estados Unidos', 900), (5, 'França', 380), (6, 'Índia', 650),
    (7, 'Portugal', 90), (8, 'Rússia', 1200);

INSERT INTO Participante (NumAssoc, NomeAssoc, Endereco, TelContato, CodPais, TipoPart) VALUES
    (1,  'Carlos Mendes',   'Rua A, 10',    '11 9000-0001',  2, 'J'),
    (2,  'Ana Ribeiro',     'Rua B, 20',    '11 9000-0002',  2, 'J'),
    (3,  'Diego Fernández', 'Calle C, 30',  '54 1100-0003',  1, 'J'),
    (4,  'João Silva',      'Rua D, 40',    '351 900-0004',  7, 'J'),
    (5,  'Pablo Ortega',    'Calle E, 50',  '34 600-0005',   3, 'J'),
    (6,  'Ivan Petrov',     'Ulitsa F, 60', '7 900-0006',    8, 'J'),
    (7,  'Arjun Rao',       'Road G, 70',   '91 98000-0007', 6, 'J'),
    (8,  'John Carter',     'Street H, 80', '1 555-0008',    4, 'J'),
    (9,  'Marie Dubois',    'Rue I, 90',    '33 600-0009',   5, 'A'),
    (10, 'Luis Gómez',      'Calle J, 100', '54 1100-0010',  1, 'A'),
    (11, 'Sofia Costa',     'Rua K, 110',   '351 900-0011',  7, 'A'),
    (12, 'Pedro Almeida',   'Rua L, 120',   '21 9000-0012',  2, 'A');

INSERT INTO Jogador (NumAssoc, Nivel) VALUES
    (1, 8), (2, 7), (3, 9), (4, 6), (5, 7), (6, 10), (7, 9), (8, 8);

INSERT INTO Arbitro (NumAssoc) VALUES (9), (10), (11), (12);

-- campeonato atual + histórico: Luis e Sofia já foram jogadores (consulta 4)
INSERT INTO CampPart (NumAssoc, NomeCamp, TipoParticip)
SELECT NumAssoc, 'Mundial São Paulo 2026', TipoPart FROM Participante;

INSERT INTO CampPart (NumAssoc, NomeCamp, TipoParticip) VALUES
    (10, 'Mundial Buenos Aires 2018', 'J'),
    (11, 'Mundial Lisboa 2022', 'J'),
    (6,  'Mundial Lisboa 2022', 'J'),
    (1,  'Mundial Lisboa 2022', 'J');

INSERT INTO Hotel (NomeHotel, EndHotel, Telefone) VALUES
    ('Hotel Atlântico',      'Av. Beira-Mar, 1000', '11 3000-1000'),
    ('Grand Hotel Paulista', 'Av. Paulista, 2000',  '11 3000-2000'),
    ('Hotel Mirante',        'Rua do Alto, 300',    '11 3000-3000');

INSERT INTO Salao (IdSal, NomeHotel, Capacidade) VALUES
    (1, 'Hotel Atlântico',      100),
    (2, 'Hotel Atlântico',       50),
    (3, 'Grand Hotel Paulista', 200),
    (4, 'Hotel Mirante',         80);

INSERT INTO MedioSal (IdSal, Medio) VALUES
    (1, 'Televisão'), (1, 'Rádio'), (2, 'Vídeo'),
    (3, 'Televisão'), (3, 'Rádio'), (3, 'Vídeo'), (4, 'Rádio');

-- Carlos troca de hotel no meio do campeonato (testa a consulta 3)
INSERT INTO Acomoda (NomeHotel, NumAssoc, DataEntrada, DataSaida) VALUES
    ('Hotel Atlântico',      1,  '2026-11-02', '2026-11-04'),
    ('Grand Hotel Paulista', 1,  '2026-11-05', '2026-11-07'),
    ('Hotel Atlântico',      2,  '2026-11-02', '2026-11-06'),
    ('Grand Hotel Paulista', 3,  '2026-11-02', '2026-11-05'),
    ('Hotel Atlântico',      4,  '2026-11-03', '2026-11-07'),
    ('Hotel Mirante',        5,  '2026-11-03', '2026-11-06'),
    ('Grand Hotel Paulista', 6,  '2026-11-02', '2026-11-06'),
    ('Hotel Mirante',        7,  '2026-11-06', '2026-11-09'),
    ('Grand Hotel Paulista', 8,  '2026-11-05', '2026-11-09'),
    ('Hotel Atlântico',      9,  '2026-11-02', '2026-11-09'),
    ('Grand Hotel Paulista', 10, '2026-11-02', '2026-11-09'),
    ('Grand Hotel Paulista', 11, '2026-11-02', '2026-11-09'),
    ('Hotel Mirante',        12, '2026-11-02', '2026-11-09');

INSERT INTO Jogo (CodJogo, NumArb, IdSal, EntrVend, DiaJorn, MesJorn, AnoJorn) VALUES
    (1,  9,  1,  90, 3, 11, 2026),
    (2,  11, 3, 150, 3, 11, 2026),
    (3,  10, 1,  80, 4, 11, 2026),
    (4,  12, 4,  70, 4, 11, 2026),
    (5,  10, 2,  45, 5, 11, 2026),
    (6,  12, 3, 180, 5, 11, 2026),
    (7,  9,  1, 100, 6, 11, 2026),
    (8,  11, 3, 120, 6, 11, 2026),
    (9,  10, 4,  60, 7, 11, 2026),
    (10, 9,  4,  75, 8, 11, 2026);

INSERT INTO Joga (CodJogo, NumJogador, Cor) VALUES
    (1, 1, 'brancas'),  (1, 2, 'pretas'),
    (2, 3, 'brancas'),  (2, 6, 'pretas'),
    (3, 4, 'brancas'),  (3, 1, 'pretas'),
    (4, 5, 'brancas'),  (4, 3, 'pretas'),
    (5, 2, 'brancas'),  (5, 4, 'pretas'),
    (6, 6, 'brancas'),  (6, 5, 'pretas'),
    (7, 1, 'brancas'),  (7, 4, 'pretas'),
    (8, 8, 'brancas'),  (8, 1, 'pretas'),
    (9, 7, 'brancas'),  (9, 8, 'pretas'),
    (10, 8, 'brancas'), (10, 7, 'pretas');

INSERT INTO Movimento (CodJogo, IdMov, Jogada, Comentario) VALUES
    (1, 1, 'e4', 'Abertura do peão do rei'), (1, 2, 'e5', NULL), (1, 3, 'Nf3', NULL),
    (2, 1, 'd4', NULL), (2, 2, 'Nf6', NULL), (2, 3, 'c4', 'Gambito da dama'),
    (3, 1, 'e4', NULL), (3, 2, 'c5', 'Defesa siciliana'),
    (4, 1, 'Nf3', NULL), (4, 2, 'd5', NULL),
    (5, 1, 'c4', 'Abertura inglesa'), (5, 2, 'e5', NULL),
    (6, 1, 'e4', NULL), (6, 2, 'e6', 'Defesa francesa'), (6, 3, 'd4', NULL),
    (7, 1, 'd4', NULL), (7, 2, 'd5', NULL),
    (8, 1, 'e4', NULL), (8, 2, 'e5', NULL), (8, 3, 'Bc4', NULL),
    (9, 1, 'g3', NULL),
    (10, 1, 'e4', NULL), (10, 2, 'c6', 'Defesa Caro-Kann');
