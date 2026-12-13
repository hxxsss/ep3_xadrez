-- R1: jogo novo com só um jogador -> trigger adiado bloqueia no COMMIT
INSERT INTO Jogo (CodJogo, NumArb, IdSal, EntrVend, DiaJorn, MesJorn, AnoJorn)
VALUES (11, 9, 2, 10, 20, 11, 2026);
INSERT INTO Joga (CodJogo, NumJogador, Cor) VALUES (11, 1, 'brancas');
INSERT INTO Movimento (CodJogo, IdMov, Jogada) VALUES (11, 1, 'e4');
-- força a checagem agora, como se fosse o COMMIT
SET CONSTRAINTS ALL IMMEDIATE;
