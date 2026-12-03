/*----------------------------------------------------------------------------
  [2026-11-05 - RONALDO FAJAN] Enviado a Banca (apontamento de terceiros)

  CCS_TB_APT_BANCA_CT : quais centros de trabalho sao REMESSA (S = saida para a
                        banca) e quais sao RETORNO (R). APC_BO_OBRIGATORIO = 'S'
                        faz a V2 recusar remessa sem banca informada; nasce 'N'
                        para nao travar as estacoes que ainda estao com o exe
                        antigo. Ligar depois que todas atualizarem.
  CCS_TB_APT_BANCA    : uma linha por apontamento de remessa/retorno.
                        S = fornecedor informado na saida (gravado pelo app como
                            'P'endente e confirmado 'C' pela V2 na mesma
                            transacao do apontamento).
                        R = conferencia do retorno: copia a banca da remessa.
                        Linha 'P' que sobra = apontamento que nao foi gravado.

  Executado comando a comando pelo gateway SOAP: o mesmo DDL dentro de um bloco
  PL/SQL com EXECUTE IMMEDIATE respondeu OK e nao criou nada.
----------------------------------------------------------------------------*/
CREATE TABLE MEGA.CCS_TB_APT_BANCA_CT (
  MAQ_IN_CODIGO       NUMBER       NOT NULL,
  APC_CH_TIPO         CHAR(1)      NOT NULL,
  APC_BO_OBRIGATORIO  CHAR(1)      DEFAULT 'N' NOT NULL,
  CONSTRAINT PK_CCS_TB_APT_BANCA_CT PRIMARY KEY (MAQ_IN_CODIGO),
  CONSTRAINT CK_CCS_APT_BANCA_CT_TIPO CHECK (APC_CH_TIPO IN ('S','R')),
  CONSTRAINT CK_CCS_APT_BANCA_CT_OBRIG CHECK (APC_BO_OBRIGATORIO IN ('S','N')));

CREATE TABLE MEGA.CCS_TB_APT_BANCA (
  APB_IN_CODIGO          NUMBER         NOT NULL,
  APB_ST_SYSGUID         VARCHAR2(100),
  ORG_IN_CODIGO          NUMBER         NOT NULL,
  FIL_IN_CODIGO          NUMBER         NOT NULL,
  ORD_IN_CODIGO          NUMBER         NOT NULL,
  PLF_IN_SQOPERACAO      NUMBER         NOT NULL,
  MAQ_IN_CODIGO          NUMBER,
  APB_CH_TIPO            CHAR(1)        NOT NULL,
  PLF_IN_SQOPERACAO_REM  NUMBER,
  APB_IN_CODIGO_REM      NUMBER,
  AGN_TAB_IN_CODIGO      NUMBER,
  AGN_PAD_IN_CODIGO      NUMBER,
  AGN_IN_CODIGO          NUMBER,
  APB_RE_QUANTIDADE      NUMBER,
  APB_CH_SITUACAO        CHAR(1)        DEFAULT 'P' NOT NULL,
  USU_IN_CODIGO          NUMBER,
  OPD_IN_CODIGO          NUMBER,
  APB_DT_REGISTRO        DATE           DEFAULT SYSDATE NOT NULL,
  APB_DT_CONFIRMACAO     DATE,
  CONSTRAINT PK_CCS_TB_APT_BANCA PRIMARY KEY (APB_IN_CODIGO),
  CONSTRAINT CK_CCS_APT_BANCA_TIPO CHECK (APB_CH_TIPO IN ('S','R')),
  CONSTRAINT CK_CCS_APT_BANCA_SIT  CHECK (APB_CH_SITUACAO IN ('P','C')));

CREATE INDEX MEGA.IX_CCS_APT_BANCA_ORD  ON MEGA.CCS_TB_APT_BANCA (FIL_IN_CODIGO, ORD_IN_CODIGO, PLF_IN_SQOPERACAO);
CREATE INDEX MEGA.IX_CCS_APT_BANCA_GUID ON MEGA.CCS_TB_APT_BANCA (APB_ST_SYSGUID);
CREATE INDEX MEGA.IX_CCS_APT_BANCA_AGN  ON MEGA.CCS_TB_APT_BANCA (AGN_IN_CODIGO);

CREATE SEQUENCE MEGA.CCS_SEQ_APT_BANCA START WITH 1 INCREMENT BY 1 NOCACHE;

INSERT INTO MEGA.CCS_TB_APT_BANCA_CT (MAQ_IN_CODIGO, APC_CH_TIPO, APC_BO_OBRIGATORIO)
SELECT 30102, 'S', 'N' FROM DUAL UNION ALL
SELECT 30103, 'R', 'N' FROM DUAL;
