-- 3. Jogadores que jogaram somente em jogos localizados no hotel
--    onde estavam acomodados na data do jogo
SELECT DISTINCT p.NomeAssoc AS jogador
FROM Participante p
JOIN Joga jg ON jg.NumJogador = p.NumAssoc
WHERE NOT EXISTS (
    -- algum jogo dele em que não estava acomodado no hotel do salão naquela data
    SELECT 1
    FROM Joga jg2
    JOIN Jogo j ON j.CodJogo = jg2.CodJogo
    JOIN Salao s ON s.IdSal = j.IdSal
    WHERE jg2.NumJogador = p.NumAssoc
      AND NOT EXISTS (
          SELECT 1
          FROM Acomoda a
          WHERE a.NumAssoc = p.NumAssoc
            AND a.NomeHotel = s.NomeHotel
            AND make_date(j.AnoJorn, j.MesJorn, j.DiaJorn)
                BETWEEN a.DataEntrada AND a.DataSaida
      )
)
ORDER BY p.NomeAssoc;
