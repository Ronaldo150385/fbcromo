--****************************************************************************************************--
--[2026-12-02 - RONALDO FAJAN] META DA INJECAO POR INJETORA, POR DIA (pedido do usuario)
--  - capacidade diaria por injetora = PRO_MAQUINACMPESP.MAQ_RE_CAP_CICLOS_DIA (form 901039, "Capacidade
--    (ciclos/dia)"); vazio = 1.200 ciclos (acordado com o usuario);
--  - meta inicial = PROGRAMACAO do PCP (Sequenciamento): saldo das ordens de injecao (op. 102) de cada injetora, na
--    ordem Data PCP > Prior. Seq. > ordem, ate a capacidade do dia; o que passa da capacidade acumula no dia seguinte
--    da mesma injetora, ate o total caber (CCS_PCK_META_PRODUCAO.P_GERA_META_INJ);
--  - editavel no Mega (form "Metas da Injecao (por injetora)"); dia encerrado travado; log de alteracao;
--  - meta da Injecao FB / MB = soma das injetoras do grupo (CCS_TB_INJ_GRUPO).
--  Separador de comandos: linha com "/".
--****************************************************************************************************--
CREATE TABLE MEGA.CCS_TB_META_INJ_DIA
( MTI_IN_ID           NUMBER        NOT NULL
, MTI_DT_DIA          DATE          NOT NULL
, MAQ_IN_CODIGO       NUMBER        NOT NULL
, MTI_RE_CAPACIDADE   NUMBER
, MTI_RE_PROGRAMADO   NUMBER
, MTI_RE_META         NUMBER
, MTI_ST_ORIGEM       VARCHAR2(12)
, MTI_ST_OBS          VARCHAR2(250)
, MTI_DT_GERACAO      DATE
, MTI_DT_ALTERACAO    DATE
, CONSTRAINT CCS_PK_META_INJ_DIA PRIMARY KEY (MTI_IN_ID)
, CONSTRAINT CCS_UK_META_INJ_DIA UNIQUE (MTI_DT_DIA, MAQ_IN_CODIGO)
, CONSTRAINT CCS_CK_META_INJ_DIA CHECK (NVL(MTI_RE_META, 0) >= 0)
)
/
COMMENT ON TABLE MEGA.CCS_TB_META_INJ_DIA IS 'Meta diaria da injecao por injetora (ciclos). Inicial = programacao do PCP ate a capacidade, excedente no dia seguinte. [2026-12-02 - RONALDO FAJAN]'
/
COMMENT ON COLUMN MEGA.CCS_TB_META_INJ_DIA.MTI_RE_PROGRAMADO IS 'Ciclos da programacao do PCP alocados no dia pela capacidade (calculado)'
/
COMMENT ON COLUMN MEGA.CCS_TB_META_INJ_DIA.MTI_ST_ORIGEM IS 'PROGRAMACAO = gerada da programacao do PCP (recalculada para os proximos dias); MANUAL = alterada no form (nao e recalculada)'
/
ALTER TABLE MEGA.CCS_TB_META_DIA_LOG ADD (MAQ_IN_CODIGO NUMBER)
/
CREATE OR REPLACE TRIGGER MEGA.CCS_T_META_INJ_DIA_BIUD
BEFORE INSERT OR UPDATE OR DELETE ON MEGA.CCS_TB_META_INJ_DIA
FOR EACH ROW
--[2026-12-02 - RONALDO FAJAN] meta da injecao por injetora: dia ENCERRADO travado; so a geracao/carga (CLIENT_INFO =
--CCS_META_CARGA) grava dia passado e mantem a origem PROGRAMACAO
DECLARE
  vCARGA BOOLEAN := NVL(SYS_CONTEXT('USERENV', 'CLIENT_INFO'), '-') = 'CCS_META_CARGA';
BEGIN
  IF DELETING THEN
     IF :OLD.MTI_DT_DIA < TRUNC(SYSDATE) AND NOT vCARGA THEN
        RAISE_APPLICATION_ERROR(-20120, 'O dia ' || TO_CHAR(:OLD.MTI_DT_DIA, 'DD/MM/YYYY') || ' ja foi encerrado: a meta esta travada e nao pode ser excluida.');
     END IF;
     RETURN;
  END IF;
  IF INSERTING THEN
     IF :NEW.MTI_IN_ID IS NULL THEN
        :NEW.MTI_IN_ID := MEGA.CCS_SEQ_META_PRODUCAO.NEXTVAL;
     END IF;
     :NEW.MTI_DT_DIA := TRUNC(:NEW.MTI_DT_DIA);
     IF :NEW.MTI_DT_DIA < TRUNC(SYSDATE) AND NOT vCARGA THEN
        RAISE_APPLICATION_ERROR(-20120, 'O dia ' || TO_CHAR(:NEW.MTI_DT_DIA, 'DD/MM/YYYY') || ' ja foi encerrado: nao e possivel lancar meta.');
     END IF;
     :NEW.MTI_ST_ORIGEM := NVL(:NEW.MTI_ST_ORIGEM, 'MANUAL');
  ELSE
     IF TRUNC(:NEW.MTI_DT_DIA) <> :OLD.MTI_DT_DIA OR :NEW.MAQ_IN_CODIGO <> :OLD.MAQ_IN_CODIGO THEN
        RAISE_APPLICATION_ERROR(-20121, 'O dia e a injetora da meta nao podem ser alterados.');
     END IF;
     IF :OLD.MTI_DT_DIA < TRUNC(SYSDATE) AND NOT vCARGA
        AND (NVL(:OLD.MTI_RE_META, -1) <> NVL(:NEW.MTI_RE_META, -1) OR NVL(:OLD.MTI_ST_OBS, '-') <> NVL(:NEW.MTI_ST_OBS, '-')) THEN
        RAISE_APPLICATION_ERROR(-20120, 'O dia ' || TO_CHAR(:OLD.MTI_DT_DIA, 'DD/MM/YYYY') || ' ja foi encerrado: a meta esta travada.');
     END IF;
     IF NOT vCARGA AND NVL(:OLD.MTI_RE_META, -1) <> NVL(:NEW.MTI_RE_META, -1) THEN
        :NEW.MTI_ST_ORIGEM := 'MANUAL';
     END IF;
  END IF;
  :NEW.MTI_DT_ALTERACAO := SYSDATE;
END;
/
CREATE OR REPLACE TRIGGER MEGA.CCS_T_META_INJ_DIA_LOG
AFTER INSERT OR UPDATE OR DELETE ON MEGA.CCS_TB_META_INJ_DIA
FOR EACH ROW
--[2026-12-02 - RONALDO FAJAN] log da meta por injetora (so alteracao feita fora da geracao automatica)
DECLARE
  vOP VARCHAR2(10) := CASE WHEN INSERTING THEN 'INCLUSAO' WHEN UPDATING THEN 'ALTERACAO' ELSE 'EXCLUSAO' END;
BEGIN
  IF NVL(SYS_CONTEXT('USERENV', 'CLIENT_INFO'), '-') = 'CCS_META_CARGA' THEN
     RETURN;
  END IF;
  IF DELETING OR NVL(:OLD.MTI_RE_META, -1) <> NVL(:NEW.MTI_RE_META, -1) OR NVL(:OLD.MTI_ST_OBS, '-') <> NVL(:NEW.MTI_ST_OBS, '-') THEN
     INSERT INTO MEGA.CCS_TB_META_DIA_LOG (LOG_IN_ID, MTD_DT_DIA, LOG_ST_SETOR, MAQ_IN_CODIGO, LOG_RE_DE, LOG_RE_PARA, LOG_ST_OBS_DE, LOG_ST_OBS_PARA,
                                           LOG_ST_OPERACAO, LOG_DT_ALTERACAO, LOG_ST_OSUSER, LOG_ST_MAQUINA, LOG_ST_MODULO)
     VALUES (MEGA.CCS_SEQ_META_PRODUCAO.NEXTVAL, NVL(:NEW.MTI_DT_DIA, :OLD.MTI_DT_DIA), 'INJ', NVL(:NEW.MAQ_IN_CODIGO, :OLD.MAQ_IN_CODIGO),
             :OLD.MTI_RE_META, :NEW.MTI_RE_META, :OLD.MTI_ST_OBS, :NEW.MTI_ST_OBS,
             vOP, SYSDATE,
             SUBSTR(SYS_CONTEXT('USERENV', 'OS_USER'), 1, 100), SUBSTR(SYS_CONTEXT('USERENV', 'HOST'), 1, 100),
             SUBSTR(SYS_CONTEXT('USERENV', 'MODULE'), 1, 100));
  END IF;
END;
/
ALTER TABLE MEGA.CCS_TB_META_SNAP_INJ ADD (META NUMBER)
/
