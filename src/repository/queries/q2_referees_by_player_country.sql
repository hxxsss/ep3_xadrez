-- 2. Árbitros (nome e país) que arbitraram jogos de jogadores do país X
SELECT DISTINCT arb.NomeAssoc AS arbitro, pa.NomePais AS pais_arbitro
FROM Joga jg
JOIN Participante jog ON jog.NumAssoc = jg.NumJogador
JOIN Pais pj ON pj.NumPais = jog.CodPais
JOIN Jogo j ON j.CodJogo = jg.CodJogo
JOIN Participante arb ON arb.NumAssoc = j.NumArb
JOIN Pais pa ON pa.NumPais = arb.CodPais
WHERE pj.NomePais = %(pais)s
ORDER BY arb.NomeAssoc;
