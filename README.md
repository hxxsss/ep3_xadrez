# Campeonato de Xadrez: PostgreSQL + Python

O banco segue o esquema relacional da solução do trabalho 2 (Hotel, Participante, Jogador, Arbitro, CampPart, Pais, Acomoda, Salao, MedioSal, Jogo, Joga, Movimento).

## Como rodar

1. Crie o banco: `createdb chess_championship`
2. Instale a dependência: `pip install -r requirements.txt`
3. Se necessário, ajuste a conexão por variáveis de ambiente (`DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`). O padrão é `localhost:5432`, usuário `postgres`, senha `postgres`.
4. Rode `python src/main.py` a partir da raiz e escolha a opção `0` para criar as tabelas, as restrições e os dados de teste.

Os scripts também podem ser rodados direto no DBeaver/psql, nesta ordem: `schema.sql`, `constraints.sql`, `seed.sql`. Rode o `seed.sql` inteiro numa transação só, porque as restrições R1, R3 e R5 são verificadas no COMMIT.

## Restrições

| # | Restrição | Como foi implementada |
|---|---|---|
| 1 | Exatamente dois jogadores por jogo | Máximo: `UNIQUE (CodJogo, Cor)` em Joga (só há duas cores). Mínimo: constraint trigger **adiado** em Jogo (insert) e Joga (delete) |
| 2 | Árbitro não arbitra jogador do mesmo país | Trigger em Joga (ao incluir um jogador) e em Jogo (ao trocar o árbitro) |
| 3 | Todo participante em pelo menos um jogo | Constraint trigger **adiado** em Participante (insert), Joga e Jogo (update/delete) |
| 4 | Entradas vendidas ≤ capacidade do salão | Trigger em Jogo e em Salao (quando a capacidade é reduzida) |
| 5 | Todo jogo tem pelo menos um movimento | Constraint trigger **adiado** em Jogo (insert) e Movimento (delete) |
| 6 | Jogador não joga contra si mesmo | Chave primária `(CodJogo, NumJogador)` em Joga |
| 7 | Um jogo por salão por dia | `UNIQUE (IdSal, AnoJorn, MesJorn, DiaJorn)` em Jogo |

**Por que R1, R3 e R5 são adiadas:** existe uma dependência circular entre as tabelas. O jogo precisa existir antes dos jogadores (Joga) e dos movimentos, e o participante precisa existir antes do jogo. Com um trigger comum, que verifica cada linha na hora, nenhum cadastro seria possível. Com `DEFERRABLE INITIALLY DEFERRED`, a verificação acontece no COMMIT, quando a transação já inseriu tudo.

## Consultas e parâmetros

- C2: país dos jogadores (X), padrão Brasil
- C3: considera que o jogador estava acomodado no hotel do salão **na data do jogo** (DataEntrada a DataSaida)
- C4: usa o histórico de CampPart, pois "um árbitro pode ter sido jogador antes"
- C5: nome do hotel (Y), opcional. Mostra uma linha por jogador, com a cor das peças. O esquema não tem nome de salão, então a ordenação é por hotel, data e IdSal

No menu, as opções R1 a R7 executam uma operação inválida, mostram se o banco a bloqueou e desfazem a operação no final.
