-- R5: jogo com dois jogadores, mas sem movimentos -> trigger adiado bloqueia no COMMIT
INSERT INTO Jogo (CodJogo, NumArb, IdSal, EntrVend, DiaJorn, MesJorn, AnoJorn)
VALUES (11, 9, 2, 10, 20, 11, 2026);
INSERT INTO Joga (CodJogo, NumJogador, Cor) VALUES (11, 1, 'brancas'), (11, 3, 'pretas');
SET CONSTRAINTS ALL IMMEDIATE;
