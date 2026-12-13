-- 5. Programação dos jogos por hotel, ordenada por data e nome do salão
-- Filtro opcional por hotel (Y); NULL lista todos.
-- Uma linha por jogador: cada jogo aparece duas vezes (brancas e pretas)
SELECT s.NomeHotel AS hotel,
       make_date(j.AnoJorn, j.MesJorn, j.DiaJorn) AS data,
       j.IdSal AS salao,
       j.CodJogo AS jogo,
       jog.NomeAssoc AS jogador,
       pj.NomePais AS pais_jogador,
       jg.Cor AS cor,
       arb.NomeAssoc AS arbitro,
       pa.NomePais AS pais_arbitro
FROM Jogo j
JOIN Salao s ON s.IdSal = j.IdSal
JOIN Joga jg ON jg.CodJogo = j.CodJogo
JOIN Participante jog ON jog.NumAssoc = jg.NumJogador
JOIN Pais pj ON pj.NumPais = jog.CodPais
JOIN Participante arb ON arb.NumAssoc = j.NumArb
JOIN Pais pa ON pa.NumPais = arb.CodPais
WHERE %(hotel)s::VARCHAR IS NULL OR s.NomeHotel = %(hotel)s::VARCHAR
ORDER BY s.NomeHotel, data, j.IdSal, jg.Cor;
