/*--------------------------------------------------------------------------
  [2026-12-03 - RONALDO FAJAN] Estatisticas por Setor - FOTO PRONTA (pedido do usuario, apos o timeout de 30 s do app
  em 03/12: a grade Por ordem da Injecao passava de 90 s e a Montagem chegava a 21 s).
  Cada P_GET_<SETOR>_<GRADE> passa por CCS_PCK_ESTAT_SETOR.P_FOTO: devolve a foto gravada (mesmas colunas, mesma ordem,
  mesmos tipos + FOTO_DT) se for recente (periodo com hoje: 12 min; periodo passado: 60 min); senao calcula ao vivo uma
  vez, grava a foto e devolve. O job CCS_JOB_ESTAT_FOTO refaz o periodo padrao do app (hoje) a cada 10 min.
  Resultado guardado celula a celula (linha x coluna), com o tipo: numero / data / texto.
--------------------------------------------------------------------------*/
CREATE SEQUENCE MEGA.CCS_SQ_ESTAT_FOTO START WITH 1 INCREMENT BY 1 NOCACHE
/
CREATE TABLE MEGA.CCS_TB_ESTAT_FOTO (
  FOT_IN_ID        NUMBER         NOT NULL,
  FOT_ST_PROC      VARCHAR2(20)   NOT NULL,
  FOT_ST_SETOR     VARCHAR2(3)    NOT NULL,
  FOT_DT_INI       DATE           NOT NULL,
  FOT_DT_FIM       DATE           NOT NULL,
  FOT_DT_GERACAO   DATE           DEFAULT SYSDATE NOT NULL,
  FOT_RE_SEGUNDOS  NUMBER,
  FOT_IN_LINHAS    NUMBER,
  FOT_ST_ORIGEM    VARCHAR2(10),
  FOT_CL_SQL       CLOB,
  CONSTRAINT CCS_PK_ESTAT_FOTO PRIMARY KEY (FOT_IN_ID)
)
/
CREATE INDEX MEGA.CCS_IX_ESTAT_FOTO_CHAVE ON MEGA.CCS_TB_ESTAT_FOTO (FOT_ST_PROC, FOT_ST_SETOR, FOT_DT_INI, FOT_DT_FIM, FOT_DT_GERACAO)
/
CREATE TABLE MEGA.CCS_TB_ESTAT_FOTO_VAL (
  FOT_IN_ID    NUMBER          NOT NULL,
  VAL_IN_LIN   NUMBER          NOT NULL,
  VAL_IN_COL   NUMBER          NOT NULL,
  VAL_RE_NUM   NUMBER,
  VAL_DT_DATA  DATE,
  VAL_ST_TXT   VARCHAR2(4000),
  CONSTRAINT CCS_PK_ESTAT_FOTO_VAL PRIMARY KEY (FOT_IN_ID, VAL_IN_LIN, VAL_IN_COL)
)
/
