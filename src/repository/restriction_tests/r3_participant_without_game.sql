-- R3: participante novo sem nenhum jogo -> trigger adiado bloqueia no COMMIT
INSERT INTO Participante (NumAssoc, NomeAssoc, CodPais, TipoPart)
VALUES (13, 'Participante Sem Jogo', 2, 'J');
SET CONSTRAINTS ALL IMMEDIATE;
