-- 4. Participantes que foram jogadores e árbitros, em todos os campeonatos
SELECT p.NomeAssoc AS participante
FROM Participante p
WHERE p.NumAssoc IN (SELECT NumAssoc FROM CampPart WHERE TipoParticip = 'J')
  AND p.NumAssoc IN (SELECT NumAssoc FROM CampPart WHERE TipoParticip = 'A')
ORDER BY p.NomeAssoc;
