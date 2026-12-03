--****************************************************************************************************--
--[2026-12-02 - RONALDO FAJAN] METAS DE PRODUCAO - CALENDARIO (meta DIARIA por setor) + FECHAMENTO
--  Pedido do usuario (02/12): a meta e diaria (dia de carga maior, dia de carga menor), lancada num calendario
--  do mes no Mega, e guardada para consultas de desempenho. Decisoes:
--    - cadastro no Mega (form "Metas - calendario diario"); a meta por setor (CCS_TB_META_PRODUCAO) vira o
--      PADRAO que preenche os dias uteis gerados;
--    - meta de dia ENCERRADO fica TRAVADA (trigger); toda alteracao vai para o log;
--    - FECHAMENTO diario (CCS_TB_META_FECHAMENTO) no fim do dia + RELEITURA na manha seguinte (apontamento
--      lancado atrasado);
--    - nov/dez: dias uteis preenchidos com a meta padrao (retroativa), os demais em branco.
--  Separador de comandos: linha com "/".
--****************************************************************************************************--
CREATE TABLE MEGA.CCS_TB_META_DIA
( MTD_IN_ID          NUMBER        NOT NULL
, MTD_DT_DIA         DATE          NOT NULL
, MTD_RE_INJ         NUMBER
, MTD_RE_MON         NUMBER
, MTD_RE_MET         NUMBER
, MTD_RE_DES         NUMBER
, MTD_ST_OBS         VARCHAR2(250)
, MTD_ST_ORIGEM      VARCHAR2(12)
, MTD_DT_ALTERACAO   DATE
, CONSTRAINT CCS_PK_META_DIA PRIMARY KEY (MTD_IN_ID)
, CONSTRAINT CCS_UK_META_DIA UNIQUE (MTD_DT_DIA)
, CONSTRAINT CCS_CK_META_DIA_VAL CHECK (NVL(MTD_RE_INJ, 0) >= 0 AND NVL(MTD_RE_MON, 0) >= 0 AND NVL(MTD_RE_MET, 0) >= 0 AND NVL(MTD_RE_DES, 0) >= 0)
)
/
COMMENT ON TABLE MEGA.CCS_TB_META_DIA IS 'Meta diaria de producao em ciclos por setor (calendario). Dia encerrado travado (trigger). [2026-12-02 - RONALDO FAJAN]'
/
COMMENT ON COLUMN MEGA.CCS_TB_META_DIA.MTD_ST_ORIGEM IS 'RETROATIVA = carga inicial (meta padrao) de dia ja encerrado; PADRAO = gerado com a meta padrao; MANUAL = lancado/alterado no form'
/
CREATE TABLE MEGA.CCS_TB_META_DIA_LOG
( LOG_IN_ID       NUMBER        NOT NULL
, MTD_DT_DIA      DATE          NOT NULL
, LOG_ST_SETOR    VARCHAR2(3)
, LOG_RE_DE       NUMBER
, LOG_RE_PARA     NUMBER
, LOG_ST_OBS_DE   VARCHAR2(250)
, LOG_ST_OBS_PARA VARCHAR2(250)
, LOG_ST_OPERACAO VARCHAR2(10)
, LOG_DT_ALTERACAO DATE        NOT NULL
, LOG_ST_OSUSER   VARCHAR2(100)
, LOG_ST_MAQUINA  VARCHAR2(100)
, LOG_ST_MODULO   VARCHAR2(100)
, CONSTRAINT CCS_PK_META_DIA_LOG PRIMARY KEY (LOG_IN_ID)
)
/
CREATE INDEX MEGA.CCS_IX_META_DIA_LOG ON MEGA.CCS_TB_META_DIA_LOG (MTD_DT_DIA)
/
CREATE TABLE MEGA.CCS_TB_META_FECHAMENTO
( DIA                DATE         NOT NULL
, SETOR              VARCHAR2(3)  NOT NULL
, META               NUMBER
, REALIZADO_FECH     NUMBER
, PERC_FECH          NUMBER
, DT_FECH            DATE
, REALIZADO_FINAL    NUMBER
, PERC_FINAL         NUMBER
, DT_FINAL           DATE
, FECH_ATRASADO      VARCHAR2(1)
, CONSTRAINT CCS_PK_META_FECHAMENTO PRIMARY KEY (DIA, SETOR)
)
/
COMMENT ON TABLE MEGA.CCS_TB_META_FECHAMENTO IS 'Fechamento diario das metas: FECH = no fim do dia (22h50); FINAL = releitura na manha seguinte (05h). FECH_ATRASADO = S quando o fechamento foi feito depois do dia (job parado ou carga inicial). [2026-12-02 - RONALDO FAJAN]'
/
CREATE TABLE MEGA.CCS_TB_META_SNAP_CAL
( DIA_REF    DATE NOT NULL
, DIA        DATE
, SETOR      VARCHAR2(3)
, ORDEM      NUMBER
, META       NUMBER
, REALIZADO  NUMBER
, PERC       NUMBER
, SITUACAO   VARCHAR2(1)
, OBS        VARCHAR2(250)
)
/
CREATE INDEX MEGA.CCS_IX_META_SNAP_CAL ON MEGA.CCS_TB_META_SNAP_CAL (DIA_REF)
/
CREATE OR REPLACE TRIGGER MEGA.CCS_T_META_DIA_BIUD
BEFORE INSERT OR UPDATE OR DELETE ON MEGA.CCS_TB_META_DIA
FOR EACH ROW
--[2026-12-02 - RONALDO FAJAN] meta diaria: dia ENCERRADO travado (decisao do usuario). So a carga inicial
--(CLIENT_INFO = CCS_META_CARGA, feita pelo deploy) grava dia passado.
DECLARE
  vCARGA BOOLEAN := NVL(SYS_CONTEXT('USERENV', 'CLIENT_INFO'), '-') = 'CCS_META_CARGA';
BEGIN
  IF DELETING THEN
     IF :OLD.MTD_DT_DIA < TRUNC(SYSDATE) AND NOT vCARGA THEN
        RAISE_APPLICATION_ERROR(-20120, 'O dia ' || TO_CHAR(:OLD.MTD_DT_DIA, 'DD/MM/YYYY') || ' ja foi encerrado: a meta esta travada e nao pode ser excluida.');
     END IF;
     RETURN;
  END IF;
  IF INSERTING THEN
     IF :NEW.MTD_IN_ID IS NULL THEN
        :NEW.MTD_IN_ID := MEGA.CCS_SEQ_META_PRODUCAO.NEXTVAL;
     END IF;
     :NEW.MTD_DT_DIA := TRUNC(:NEW.MTD_DT_DIA);
     IF :NEW.MTD_DT_DIA < TRUNC(SYSDATE) AND NOT vCARGA THEN
        RAISE_APPLICATION_ERROR(-20120, 'O dia ' || TO_CHAR(:NEW.MTD_DT_DIA, 'DD/MM/YYYY') || ' ja foi encerrado: nao e possivel lancar meta.');
     END IF;
     :NEW.MTD_ST_ORIGEM := NVL(:NEW.MTD_ST_ORIGEM, 'MANUAL');
  ELSE
     IF TRUNC(:NEW.MTD_DT_DIA) <> :OLD.MTD_DT_DIA THEN
        RAISE_APPLICATION_ERROR(-20121, 'O dia da meta nao pode ser alterado.');
     END IF;
     IF :OLD.MTD_DT_DIA < TRUNC(SYSDATE) AND NOT vCARGA
        AND (   NVL(:OLD.MTD_RE_INJ, -1) <> NVL(:NEW.MTD_RE_INJ, -1)
             OR NVL(:OLD.MTD_RE_MON, -1) <> NVL(:NEW.MTD_RE_MON, -1)
             OR NVL(:OLD.MTD_RE_MET, -1) <> NVL(:NEW.MTD_RE_MET, -1)
             OR NVL(:OLD.MTD_RE_DES, -1) <> NVL(:NEW.MTD_RE_DES, -1)
             OR NVL(:OLD.MTD_RE_IFB, -1) <> NVL(:NEW.MTD_RE_IFB, -1)
             OR NVL(:OLD.MTD_RE_IMB, -1) <> NVL(:NEW.MTD_RE_IMB, -1)
             OR NVL(:OLD.MTD_ST_OBS, '-') <> NVL(:NEW.MTD_ST_OBS, '-')) THEN
        RAISE_APPLICATION_ERROR(-20120, 'O dia ' || TO_CHAR(:OLD.MTD_DT_DIA, 'DD/MM/YYYY') || ' ja foi encerrado: a meta esta travada.');
     END IF;
     IF NOT vCARGA
        AND (   NVL(:OLD.MTD_RE_INJ, -1) <> NVL(:NEW.MTD_RE_INJ, -1)
             OR NVL(:OLD.MTD_RE_MON, -1) <> NVL(:NEW.MTD_RE_MON, -1)
             OR NVL(:OLD.MTD_RE_MET, -1) <> NVL(:NEW.MTD_RE_MET, -1)
             OR NVL(:OLD.MTD_RE_DES, -1) <> NVL(:NEW.MTD_RE_DES, -1)
             OR NVL(:OLD.MTD_RE_IFB, -1) <> NVL(:NEW.MTD_RE_IFB, -1)
             OR NVL(:OLD.MTD_RE_IMB, -1) <> NVL(:NEW.MTD_RE_IMB, -1)) THEN
        :NEW.MTD_ST_ORIGEM := 'MANUAL';
     END IF;
  END IF;
  :NEW.MTD_DT_ALTERACAO := SYSDATE;
END;
/
CREATE OR REPLACE TRIGGER MEGA.CCS_T_META_DIA_LOG
AFTER INSERT OR UPDATE OR DELETE ON MEGA.CCS_TB_META_DIA
FOR EACH ROW
--[2026-12-02 - RONALDO FAJAN] log de toda alteracao da meta diaria (de/para por setor, quem e quando)
DECLARE
  vOP  VARCHAR2(10) := CASE WHEN INSERTING THEN 'INCLUSAO' WHEN UPDATING THEN 'ALTERACAO' ELSE 'EXCLUSAO' END;
  vDIA DATE := NVL(:NEW.MTD_DT_DIA, :OLD.MTD_DT_DIA);
  PROCEDURE GRAVA(pSETOR VARCHAR2, pDE NUMBER, pPARA NUMBER, pODE VARCHAR2, pOPARA VARCHAR2) IS
  BEGIN
    INSERT INTO MEGA.CCS_TB_META_DIA_LOG (LOG_IN_ID, MTD_DT_DIA, LOG_ST_SETOR, LOG_RE_DE, LOG_RE_PARA, LOG_ST_OBS_DE, LOG_ST_OBS_PARA,
                                          LOG_ST_OPERACAO, LOG_DT_ALTERACAO, LOG_ST_OSUSER, LOG_ST_MAQUINA, LOG_ST_MODULO)
    VALUES (MEGA.CCS_SEQ_META_PRODUCAO.NEXTVAL, vDIA, pSETOR, pDE, pPARA, pODE, pOPARA, vOP, SYSDATE,
            SUBSTR(SYS_CONTEXT('USERENV', 'OS_USER'), 1, 100), SUBSTR(SYS_CONTEXT('USERENV', 'HOST'), 1, 100),
            SUBSTR(NVL(SYS_CONTEXT('USERENV', 'CLIENT_INFO'), SYS_CONTEXT('USERENV', 'MODULE')), 1, 100));
  END;
BEGIN
  IF NVL(:OLD.MTD_RE_INJ, -1) <> NVL(:NEW.MTD_RE_INJ, -1) OR DELETING THEN GRAVA('INJ', :OLD.MTD_RE_INJ, :NEW.MTD_RE_INJ, NULL, NULL); END IF;
  IF NVL(:OLD.MTD_RE_MON, -1) <> NVL(:NEW.MTD_RE_MON, -1) OR DELETING THEN GRAVA('MON', :OLD.MTD_RE_MON, :NEW.MTD_RE_MON, NULL, NULL); END IF;
  IF NVL(:OLD.MTD_RE_MET, -1) <> NVL(:NEW.MTD_RE_MET, -1) OR DELETING THEN GRAVA('MET', :OLD.MTD_RE_MET, :NEW.MTD_RE_MET, NULL, NULL); END IF;
  IF NVL(:OLD.MTD_RE_DES, -1) <> NVL(:NEW.MTD_RE_DES, -1) OR DELETING THEN GRAVA('DES', :OLD.MTD_RE_DES, :NEW.MTD_RE_DES, NULL, NULL); END IF;
  --[2026-12-02] Injecao FB / Injecao MB
  IF NVL(:OLD.MTD_RE_IFB, -1) <> NVL(:NEW.MTD_RE_IFB, -1) OR DELETING THEN GRAVA('IFB', :OLD.MTD_RE_IFB, :NEW.MTD_RE_IFB, NULL, NULL); END IF;
  IF NVL(:OLD.MTD_RE_IMB, -1) <> NVL(:NEW.MTD_RE_IMB, -1) OR DELETING THEN GRAVA('IMB', :OLD.MTD_RE_IMB, :NEW.MTD_RE_IMB, NULL, NULL); END IF;
  IF NVL(:OLD.MTD_ST_OBS, '-') <> NVL(:NEW.MTD_ST_OBS, '-') THEN GRAVA(NULL, NULL, NULL, :OLD.MTD_ST_OBS, :NEW.MTD_ST_OBS); END IF;
END;
/
