-- 1. Hotel onde mais jogos foram realizados e quantos foram
-- (>= ALL devolve todos os hotéis em caso de empate)
SELECT s.NomeHotel AS hotel, COUNT(*) AS total_jogos
FROM Jogo j
JOIN Salao s ON s.IdSal = j.IdSal
GROUP BY s.NomeHotel
HAVING COUNT(*) >= ALL (SELECT COUNT(*)
                        FROM Jogo j2
                        JOIN Salao s2 ON s2.IdSal = j2.IdSal
                        GROUP BY s2.NomeHotel);
