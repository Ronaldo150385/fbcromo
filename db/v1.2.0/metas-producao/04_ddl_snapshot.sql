--****************************************************************************************************--
--[2026-12-02 - RONALDO FAJAN] METAS DE PRODUCAO - FOTO PRONTA (snapshot) PARA AS TELAS/TVs
--  Pedido do usuario: atualizar a tela automaticamente sem pesar na API/banco ("o mais importante e nao parar
--  o apontamento"). O job MEGA.CCS_JOB_META_PRODUCAO (1/min, 05h-22h) calcula os relogios uma vez e grava aqui;
--  as telas so leem (milissegundos), qualquer que seja o numero de TVs. Trigger no apontamento foi descartada:
--  rodaria dentro da transacao do apontamento. Se a foto estiver velha (job parado), a propria consulta
--  regera (no maximo 1 vez a cada 2 min para hoje; 30 min para dia passado), serializada pela linha de controle.
--****************************************************************************************************--
CREATE TABLE MEGA.CCS_TB_META_SNAP_CTRL
( DIA          DATE    NOT NULL
, DT_GERACAO   DATE
, MS_GERACAO   NUMBER
, CONSTRAINT CCS_PK_META_SNAP_CTRL PRIMARY KEY (DIA)
)
/
CREATE TABLE MEGA.CCS_TB_META_SNAP_SETOR
( DIA                 DATE NOT NULL
, SETOR               VARCHAR2(3)
, NOME                VARCHAR2(40)
, CT                  NUMBER
, CT_NOME             VARCHAR2(100)
, ORDEM               NUMBER
, META                NUMBER
, REALIZADO           NUMBER
, PECAS               NUMBER
, ORDENS              NUMBER
, PERC                NUMBER
, FALTA               NUMBER
, EXCEDENTE           NUMBER
, ULTIMO_APONTAMENTO  VARCHAR2(5)
)
/
CREATE INDEX MEGA.CCS_IX_META_SNAP_SETOR ON MEGA.CCS_TB_META_SNAP_SETOR (DIA)
/
CREATE TABLE MEGA.CCS_TB_META_SNAP_INJ
( DIA        DATE NOT NULL
, SEQ        NUMBER
, MAQ        NUMBER
, NOME       VARCHAR2(100)
, CICLOS     NUMBER
, PECAS      NUMBER
, ORDENS     NUMBER
, PART_PERC  NUMBER
, META_PERC  NUMBER
)
/
CREATE INDEX MEGA.CCS_IX_META_SNAP_INJ ON MEGA.CCS_TB_META_SNAP_INJ (DIA)
/
CREATE TABLE MEGA.CCS_TB_META_SNAP_HIST
( DIA_REF    DATE NOT NULL
, DIA        DATE
, SETOR      VARCHAR2(3)
, ORDEM      NUMBER
, META       NUMBER
, REALIZADO  NUMBER
, PERC       NUMBER
)
/
CREATE INDEX MEGA.CCS_IX_META_SNAP_HIST ON MEGA.CCS_TB_META_SNAP_HIST (DIA_REF)
/
