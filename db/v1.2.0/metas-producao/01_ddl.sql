--****************************************************************************************************--
--[2026-12-02 - RONALDO FAJAN] METAS DE PRODUCAO (relogios do app de apontamento, aba "Metas")
--  Pedido do usuario (02/12): meta diaria em CICLOS por setor, analise crua (ciclos realizados no dia contra
--  a meta, indiferente de programado/atrasado/adiantado, sem horario). Setores fixos:
--    INJ Injecao (meta unica; realizado = PESAGEM - INJECAO 20201, op. 204, em ciclos pelo fator da injecao,
--        com a participacao de cada injetora = C.T. da op. 102 da ordem)
--    MON Montagem (1020101/10201, op. 103) | MET Metalizacao (10203, op. 107) | DES Desgalho (10206, op. 105)
--  Cadastro no form "Metas de producao" (Manufatura > Customizacoes > Fila da Montagem).
--  Historico automatico (trigger): a meta de um dia passado e a que valia naquele dia.
--  Separador de comandos: linha com "/".
--****************************************************************************************************--
CREATE TABLE MEGA.CCS_TB_META_PRODUCAO
( MTA_IN_ID          NUMBER        NOT NULL
, MTA_ST_SETOR       VARCHAR2(3)   NOT NULL
, MTA_ST_NOME        VARCHAR2(40)  NOT NULL
, MAQ_IN_CODIGO      NUMBER
, MTA_RE_META        NUMBER
, MTA_BO_ATIVO       VARCHAR2(1)   DEFAULT 'S' NOT NULL
, MTA_IN_ORDEM       NUMBER
, MTA_ST_OBS         VARCHAR2(250)
, MTA_DT_ALTERACAO   DATE
, CONSTRAINT CCS_PK_META_PRODUCAO PRIMARY KEY (MTA_IN_ID)
, CONSTRAINT CCS_UK_META_PRODUCAO_SETOR UNIQUE (MTA_ST_SETOR)
, CONSTRAINT CCS_CK_META_PRODUCAO_SETOR CHECK (MTA_ST_SETOR IN ('INJ', 'MON', 'MET', 'DES'))
, CONSTRAINT CCS_CK_META_PRODUCAO_META CHECK (MTA_RE_META IS NULL OR MTA_RE_META >= 0)
)
/
CREATE TABLE MEGA.CCS_TB_META_PRODUCAO_HIST
( MTH_IN_ID          NUMBER        NOT NULL
, MTA_ST_SETOR       VARCHAR2(3)   NOT NULL
, MAQ_IN_CODIGO      NUMBER
, MTA_RE_META        NUMBER
, MTA_BO_ATIVO       VARCHAR2(1)
, MTH_DT_INICIO      DATE          NOT NULL
, CONSTRAINT CCS_PK_META_PRODUCAO_HIST PRIMARY KEY (MTH_IN_ID)
)
/
CREATE INDEX MEGA.CCS_IX_META_PRODUCAO_HIST ON MEGA.CCS_TB_META_PRODUCAO_HIST (MTA_ST_SETOR, MTH_DT_INICIO)
/
CREATE SEQUENCE MEGA.CCS_SEQ_META_PRODUCAO START WITH 1 INCREMENT BY 1 NOCACHE
/
COMMENT ON TABLE MEGA.CCS_TB_META_PRODUCAO IS 'Meta diaria de producao em ciclos por setor (INJ/MON/MET/DES) - relogios do app de apontamento. [2026-12-02 - RONALDO FAJAN]'
/
COMMENT ON TABLE MEGA.CCS_TB_META_PRODUCAO_HIST IS 'Historico das metas (trigger CCS_T_META_PRODUCAO_HIST): meta do dia D = ultima linha com MTH_DT_INICIO < D + 1'
/
CREATE OR REPLACE TRIGGER MEGA.CCS_T_META_PRODUCAO_BIU
BEFORE INSERT OR UPDATE ON MEGA.CCS_TB_META_PRODUCAO
FOR EACH ROW
--[2026-12-02 - RONALDO FAJAN] metas de producao: id, data da alteracao e ativo padrao
BEGIN
  IF :NEW.MTA_IN_ID IS NULL THEN
     :NEW.MTA_IN_ID := MEGA.CCS_SEQ_META_PRODUCAO.NEXTVAL;
  END IF;
  :NEW.MTA_BO_ATIVO     := NVL(:NEW.MTA_BO_ATIVO, 'S');
  :NEW.MTA_DT_ALTERACAO := SYSDATE;
END;
/
CREATE OR REPLACE TRIGGER MEGA.CCS_T_META_PRODUCAO_HIST
AFTER INSERT OR UPDATE OF MTA_RE_META, MTA_BO_ATIVO, MAQ_IN_CODIGO ON MEGA.CCS_TB_META_PRODUCAO
FOR EACH ROW
--[2026-12-02 - RONALDO FAJAN] guarda cada versao da meta: o relogio de um dia passado usa a meta daquele dia
BEGIN
  IF INSERTING
     OR NVL(:OLD.MTA_RE_META, -1) <> NVL(:NEW.MTA_RE_META, -1)
     OR NVL(:OLD.MTA_BO_ATIVO, '-') <> NVL(:NEW.MTA_BO_ATIVO, '-')
     OR NVL(:OLD.MAQ_IN_CODIGO, -1) <> NVL(:NEW.MAQ_IN_CODIGO, -1) THEN
     INSERT INTO MEGA.CCS_TB_META_PRODUCAO_HIST (MTH_IN_ID, MTA_ST_SETOR, MAQ_IN_CODIGO, MTA_RE_META, MTA_BO_ATIVO, MTH_DT_INICIO)
     VALUES (MEGA.CCS_SEQ_META_PRODUCAO.NEXTVAL, :NEW.MTA_ST_SETOR, :NEW.MAQ_IN_CODIGO, :NEW.MTA_RE_META, :NEW.MTA_BO_ATIVO, SYSDATE);
  END IF;
END;
/
