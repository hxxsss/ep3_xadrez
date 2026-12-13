-- =====================================================================
-- RESTRIÇÕES DE INTEGRIDADE IMPLEMENTADAS COM TRIGGERS
-- R6 e R7 são declarativas (schema.sql); R1 é parte declarativa, parte trigger
-- =====================================================================

-- ---------------------------------------------------------------------
-- R1: todo jogo tem exatamente dois jogadores
-- O máximo (2) já é garantido pelo UNIQUE (CodJogo, Cor).
-- O mínimo só pode ser checado no COMMIT: o jogo é criado antes dos jogadores.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_verifica_dois_jogadores(p_cod_jogo INTEGER) RETURNS void AS $$
DECLARE
    v_qtd INTEGER;
BEGIN
    -- jogo removido na mesma transação: nada a verificar
    IF NOT EXISTS (SELECT 1 FROM Jogo WHERE CodJogo = p_cod_jogo) THEN
        RETURN;
    END IF;

    SELECT COUNT(*) INTO v_qtd FROM Joga WHERE CodJogo = p_cod_jogo;

    IF v_qtd <> 2 THEN
        RAISE EXCEPTION 'R1: o jogo % tem % jogador(es), deveria ter 2', p_cod_jogo, v_qtd;
    END IF;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION fn_jogo_dois_jogadores() RETURNS trigger AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        PERFORM fn_verifica_dois_jogadores(OLD.CodJogo);
    ELSE
        PERFORM fn_verifica_dois_jogadores(NEW.CodJogo);
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE CONSTRAINT TRIGGER trg_jogo_dois_jogadores
AFTER INSERT ON Jogo
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION fn_jogo_dois_jogadores();

CREATE CONSTRAINT TRIGGER trg_joga_dois_jogadores
AFTER DELETE ON Joga
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION fn_jogo_dois_jogadores();

-- ---------------------------------------------------------------------
-- R2: árbitro não pode arbitrar jogo de jogador do mesmo país
-- Dois pontos de entrada: ao colocar um jogador no jogo e ao trocar o árbitro
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_joga_pais_arbitro() RETURNS trigger AS $$
BEGIN
    IF EXISTS (SELECT 1
               FROM Jogo j
               JOIN Participante arb ON arb.NumAssoc = j.NumArb
               JOIN Participante jog ON jog.NumAssoc = NEW.NumJogador
               WHERE j.CodJogo = NEW.CodJogo
                 AND arb.CodPais = jog.CodPais) THEN
        RAISE EXCEPTION 'R2: o jogador % é do mesmo país do árbitro do jogo %',
                        NEW.NumJogador, NEW.CodJogo;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_joga_pais_arbitro
BEFORE INSERT OR UPDATE ON Joga
FOR EACH ROW EXECUTE FUNCTION fn_joga_pais_arbitro();

CREATE OR REPLACE FUNCTION fn_jogo_pais_arbitro() RETURNS trigger AS $$
BEGIN
    IF EXISTS (SELECT 1
               FROM Joga jg
               JOIN Participante jog ON jog.NumAssoc = jg.NumJogador
               JOIN Participante arb ON arb.NumAssoc = NEW.NumArb
               WHERE jg.CodJogo = NEW.CodJogo
                 AND arb.CodPais = jog.CodPais) THEN
        RAISE EXCEPTION 'R2: o árbitro % é do mesmo país de um jogador do jogo %',
                        NEW.NumArb, NEW.CodJogo;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_jogo_pais_arbitro
BEFORE UPDATE OF NumArb ON Jogo
FOR EACH ROW EXECUTE FUNCTION fn_jogo_pais_arbitro();

-- ---------------------------------------------------------------------
-- R3: todo participante participa de pelo menos um jogo
-- (como jogador em Joga ou como árbitro em Jogo). Checada no COMMIT.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_verifica_participante_jogo(p_num_assoc INTEGER) RETURNS void AS $$
BEGIN
    -- participante removido na mesma transação: nada a verificar
    IF NOT EXISTS (SELECT 1 FROM Participante WHERE NumAssoc = p_num_assoc) THEN
        RETURN;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM Joga WHERE NumJogador = p_num_assoc)
       AND NOT EXISTS (SELECT 1 FROM Jogo WHERE NumArb = p_num_assoc) THEN
        RAISE EXCEPTION 'R3: o participante % não participa de nenhum jogo', p_num_assoc;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- ao cadastrar um participante
CREATE OR REPLACE FUNCTION fn_participante_tem_jogo() RETURNS trigger AS $$
BEGIN
    PERFORM fn_verifica_participante_jogo(NEW.NumAssoc);
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE CONSTRAINT TRIGGER trg_participante_tem_jogo
AFTER INSERT ON Participante
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION fn_participante_tem_jogo();

-- ao tirar um jogador de um jogo
CREATE OR REPLACE FUNCTION fn_joga_mantem_participante() RETURNS trigger AS $$
BEGIN
    PERFORM fn_verifica_participante_jogo(OLD.NumJogador);
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE CONSTRAINT TRIGGER trg_joga_mantem_participante
AFTER UPDATE OR DELETE ON Joga
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION fn_joga_mantem_participante();

-- ao trocar o árbitro ou remover um jogo
CREATE OR REPLACE FUNCTION fn_jogo_mantem_arbitro() RETURNS trigger AS $$
BEGIN
    PERFORM fn_verifica_participante_jogo(OLD.NumArb);
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE CONSTRAINT TRIGGER trg_jogo_mantem_arbitro
AFTER UPDATE OR DELETE ON Jogo
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION fn_jogo_mantem_arbitro();

-- ---------------------------------------------------------------------
-- R4: entradas vendidas não podem passar da capacidade do salão
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_entradas_capacidade() RETURNS trigger AS $$
DECLARE
    v_capacidade INTEGER;
BEGIN
    SELECT Capacidade INTO v_capacidade FROM Salao WHERE IdSal = NEW.IdSal;

    IF NEW.EntrVend > v_capacidade THEN
        RAISE EXCEPTION 'R4: % entradas vendidas, mas o salão % comporta só %',
                        NEW.EntrVend, NEW.IdSal, v_capacidade;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_entradas_capacidade
BEFORE INSERT OR UPDATE ON Jogo
FOR EACH ROW EXECUTE FUNCTION fn_entradas_capacidade();

-- se diminuírem a capacidade do salão, os jogos já marcados continuam valendo
CREATE OR REPLACE FUNCTION fn_salao_capacidade() RETURNS trigger AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM Jogo WHERE IdSal = NEW.IdSal AND EntrVend > NEW.Capacidade) THEN
        RAISE EXCEPTION 'R4: já existem jogos no salão % com mais de % entradas vendidas',
                        NEW.IdSal, NEW.Capacidade;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_salao_capacidade
BEFORE UPDATE OF Capacidade ON Salao
FOR EACH ROW EXECUTE FUNCTION fn_salao_capacidade();

-- ---------------------------------------------------------------------
-- R5: todo jogo tem pelo menos um movimento. Checada no COMMIT.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_verifica_movimento(p_cod_jogo INTEGER) RETURNS void AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Jogo WHERE CodJogo = p_cod_jogo) THEN
        RETURN;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM Movimento WHERE CodJogo = p_cod_jogo) THEN
        RAISE EXCEPTION 'R5: o jogo % não tem nenhum movimento', p_cod_jogo;
    END IF;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION fn_jogo_tem_movimento() RETURNS trigger AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        PERFORM fn_verifica_movimento(OLD.CodJogo);
    ELSE
        PERFORM fn_verifica_movimento(NEW.CodJogo);
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE CONSTRAINT TRIGGER trg_jogo_tem_movimento
AFTER INSERT ON Jogo
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION fn_jogo_tem_movimento();

CREATE CONSTRAINT TRIGGER trg_movimento_delete
AFTER DELETE ON Movimento
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION fn_jogo_tem_movimento();
