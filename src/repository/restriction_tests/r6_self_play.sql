-- R6: Carlos Mendes de brancas e de pretas no mesmo jogo -> chave primária de Joga bloqueia
INSERT INTO Jogo (CodJogo, NumArb, IdSal, EntrVend, DiaJorn, MesJorn, AnoJorn)
VALUES (11, 9, 2, 10, 20, 11, 2026);
INSERT INTO Joga (CodJogo, NumJogador, Cor) VALUES (11, 1, 'brancas'), (11, 1, 'pretas');
