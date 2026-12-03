-- =============================================================================
-- DECORIDEA - CORRECAO DO RELATORIO DE REFUGO
-- Banco: OCPDB1019
-- Data: 02/04/2026
-- Backups salvos em:
--   CCS_F_QTDE_APONT_TURNO_BKP_20260402.sql
--   CCS_F_QTDE_APONT_REF_BKP_20260402.sql
--   CCS_PCK_CONSULTA_SQL_SCRIPTS_BODY_BKP_20260402.sql
-- =============================================================================

-- 1. FUNCAO CCS_F_QTDE_APONT_TURNO
-- Correcao: TRUNC na data + LEFT JOIN no turno + filtro P_TURNO=0 traz todos
CREATE OR REPLACE FUNCTION MEGA.CCS_F_QTDE_APONT_TURNO (
    P_ORDEM     IN NUMBER,
    P_TURNO     IN NUMBER,
    P_OPERACAO  IN NUMBER,
    P_DATA      IN DATE
) RETURN NUMBER
IS
    V_QTDE NUMBER := 0;
BEGIN
    SELECT NVL(SUM(R.APO_RE_QUANTIDADE), 0)
      INTO V_QTDE
      FROM MEGA.PRO_APONTAORDEM R,
           MEGA.GLO_GRUPO_USUARIOCMPESP USU
     WHERE R.USU_IN_APONTA       = USU.GRU_IN_CODIGO (+)
       AND R.ORD_IN_CODIGO       = P_ORDEM
       AND R.PLF_IN_SQOPERACAO   = P_OPERACAO
       AND TRUNC(R.APO_DT_APONTAMENTO) = TRUNC(P_DATA)
       AND (NVL(USU.GRU_IN_TURNO, 0) = P_TURNO OR P_TURNO = 0);

    RETURN V_QTDE;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
    WHEN OTHERS THEN
        RETURN 0;
END;
/

-- 2. FUNCAO CCS_F_QTDE_APONT_REF
-- Mesma correcao
CREATE OR REPLACE FUNCTION MEGA.CCS_F_QTDE_APONT_REF (
    P_ORDEM     IN NUMBER,
    P_TURNO     IN NUMBER,
    P_OPERACAO  IN NUMBER,
    P_DATA      IN DATE
) RETURN NUMBER
IS
    V_QTDE NUMBER := 0;
BEGIN
    SELECT NVL(SUM(R.APO_RE_QUANTIDADEREF), 0)
      INTO V_QTDE
      FROM MEGA.PRO_APONTAORDEM R,
           MEGA.GLO_GRUPO_USUARIOCMPESP USU
     WHERE R.USU_IN_APONTA       = USU.GRU_IN_CODIGO (+)
       AND R.ORD_IN_CODIGO       = P_ORDEM
       AND R.PLF_IN_SQOPERACAO   = P_OPERACAO
       AND TRUNC(R.APO_DT_APONTAMENTO) = TRUNC(P_DATA)
       AND (NVL(USU.GRU_IN_TURNO, 0) = P_TURNO OR P_TURNO = 0);

    RETURN V_QTDE;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
    WHEN OTHERS THEN
        RETURN 0;
END;
/

-- 3. PACKAGE BODY - PROCEDURE CCS_P_REL_REFUGO_DECOR
-- Correcao: TRUNC na data, LEFT JOIN (+) no turno, coluna SEM_TURNO
CREATE OR REPLACE PACKAGE BODY MEGA.CCS_PCK_CONSULTA_SQL_SCRIPTS IS


--**********************************************************************--
PROCEDURE CCS_P_DUAL(P_CR_RESULTADO OUT SYS_REFCURSOR) IS

BEGIN

  OPEN P_CR_RESULTADO FOR SELECT * FROM DUAL;

END;
--**********************************************************************--
-- PROCEDURE QUE TRATA ANDAMENTO DE OP
PROCEDURE CCS_P_REL_REFUGO_DECOR(PRESULT    OUT SYS_REFCURSOR,
                                  P_ORDEM    IN NUMBER,
                                  P_TURNO    IN NUMBER,
                                  P_DATA_INI IN VARCHAR,
                                  P_DATA_FIN IN VARCHAR) IS
BEGIN

  OPEN PRESULT FOR

    SELECT DISTINCT TRUNC(APT.APO_DT_APONTAMENTO) APO_DT_APONTAMENTO,
                    ORD.ORD_IN_CODIGO ORDEM,
                    PRO.PRO_ST_ALTERNATIVO,
                    PRO.PRO_ST_DESCRICAO,
                    OPE.PLF_IN_SQOPERACAO SEQ,
                    OP.OPR_ST_OPERACAO,
                    OPE.POD_RE_QTDENECESSARIA,

                    MEGA.CCS_F_QTDE_APONT_TURNO(OPE.ORD_IN_CODIGO,
                                                NVL(USU.GRU_IN_TURNO, 0),
                                                OPE.PLF_IN_SQOPERACAO,
                                                APT.APO_DT_APONTAMENTO) QTDE_APONTADA_TURNO,

                    MEGA.CCS_F_QTDE_APONT_REF(OPE.ORD_IN_CODIGO,
                                              NVL(USU.GRU_IN_TURNO, 0),
                                              OPE.PLF_IN_SQOPERACAO,
                                              APT.APO_DT_APONTAMENTO) QTDE_APONTADA_REF,

                    NVL(USU.GRU_IN_TURNO, 0) GRU_IN_TURNO,

                    -- NOVA COLUNA: indica se usuario nao tem turno mapeado
                    CASE WHEN USU.GRU_IN_TURNO IS NULL THEN 'S' ELSE 'N' END SEM_TURNO

      FROM MEGA.PRO_ORDENS              ORD,
           MEGA.PRO_PROG_ORDEM          OPE,
           MEGA.PRO_OPERACOES           OP,
           MEGA.PRO_APONTAORDEM         APT,
           MEGA.EST_PRODUTOS            PRO,
           MEGA.GLO_GRUPO_USUARIOCMPESP USU

     WHERE 1 = 1
       AND ORD.ORD_TAB_IN_CODIGO = OPE.ORD_TAB_IN_CODIGO
       AND ORD.ORD_SEQ_IN_CODIGO = OPE.ORD_SEQ_IN_CODIGO
       AND ORD.ORD_IN_CODIGO = OPE.ORD_IN_CODIGO

       AND ORD.PRO_TAB_IN_CODIGO = PRO.PRO_TAB_IN_CODIGO
       AND ORD.PRO_PAD_IN_CODIGO = PRO.PRO_PAD_IN_CODIGO
       AND ORD.PRO_IN_CODIGO = PRO.PRO_IN_CODIGO

       AND APT.ORG_TAB_IN_CODIGO = ORD.ORG_TAB_IN_CODIGO
       AND APT.ORG_PAD_IN_CODIGO = ORD.ORG_PAD_IN_CODIGO
       AND APT.ORG_IN_CODIGO = ORD.ORG_IN_CODIGO
       AND APT.ORG_TAU_ST_CODIGO = ORD.ORG_TAU_ST_CODIGO
       AND APT.ORD_TAB_IN_CODIGO = ORD.ORD_TAB_IN_CODIGO
       AND APT.ORD_SEQ_IN_CODIGO = ORD.ORD_SEQ_IN_CODIGO
       AND APT.ORD_IN_CODIGO = ORD.ORD_IN_CODIGO

       AND OPE.OPR_TAB_IN_CODIGO = OP.OPR_TAB_IN_CODIGO
       AND OPE.OPR_PAD_IN_CODIGO = OP.OPR_PAD_IN_CODIGO
       AND OPE.OPR_IN_CODIGO = OP.OPR_IN_CODIGO

       -- LEFT JOIN no turno via (+) para incluir usuarios sem turno mapeado
       AND APT.USU_IN_APONTA = USU.GRU_IN_CODIGO (+)

       AND OP.OPR_ST_OPERACAO <> 'SEPARAR MATERIAIS'

       AND (ORD.ORD_IN_CODIGO = P_ORDEM OR P_ORDEM = 0)
       AND (NVL(USU.GRU_IN_TURNO, 0) = P_TURNO OR P_TURNO = 0)
       AND TRUNC(APT.APO_DT_APONTAMENTO) >= TO_DATE(P_DATA_INI, 'DD/MM/YYYY')
       AND TRUNC(APT.APO_DT_APONTAMENTO) <= TO_DATE(P_DATA_FIN, 'DD/MM/YYYY')
       AND MEGA.CCS_F_QTDE_APONT_TURNO(OPE.ORD_IN_CODIGO,
                                        NVL(USU.GRU_IN_TURNO, 0),
                                        OPE.PLF_IN_SQOPERACAO,
                                        APT.APO_DT_APONTAMENTO) > 0

     ORDER BY 1, 5, 10;

END;


--**********************************************************************--
--PROCEDURE DE DADOS DE FATURAMENTO E DEVOLUÇÕES
PROCEDURE P_CCS_REL_FATURAMENTO_SQL(P_CR_RESULTADO  OUT SYS_REFCURSOR,
                                    P_DATA_INICIAL  IN DATE,
                                    P_DATA_FINAL    IN DATE) IS
BEGIN


  OPEN P_CR_RESULTADO FOR
      SELECT          'FATURAMENTO'                       TIPO,
                      N.FIL_IN_CODIGO                     EMPRESA,
                      N.NOT_IN_NUMERO                     NOTA_FISCAL,

                      N.NOT_DT_EMISSAO                    EMISSAO,

                      ROM.ROM_DT_EMISSAO                  EXPEDICAO,

                      N.AGN_IN_CODIGO                     COD_CLIENTE,
                      CLI.AGN_ST_NOME                     RAZAO_SOCIAL,
                      CLI.UF_ST_SIGLA                     UF,
                      UPPER(NVL(CAT.CAT_ST_NOME,
                                'NÃO DEFINIDA'))          CATEGORIA,

                      N.REP_IN_CODIGO                     COD_REPRESENTANTE,
                      REP.REP_ST_NOME                     NOME_REPRESENTANTE,
                      REP.SUP_ST_NOME                     NOME_SUPERVISOR,

                      GRU.IDE_ST_NOME                     IDENTIFICADOR,
                      GRU.GRU_ST_NOME_N3                  GRUPO,
                      ITN.PRO_IN_CODIGO                   COD_PRODUTO,
                      PRO.PRO_ST_ALTERNATIVO              COD_ALTERNATIVO,
                      PRO.PRO_ST_DESCRICAO                DESCRICAO,
                      PRO.UNI_ST_UNIDADE                  UNIDADE,

                      ITN.ITN_RE_QTDECONVERTIDA           QUANTIDADE,

                      CASE
                        WHEN ITN.ITN_RE_QTDECONVERTIDA > 0 THEN
                             ITN.ITN_RE_VALORUNITARIO *
                             ITN.ITN_RE_QUANTIDADE / ITN.ITN_RE_QTDECONVERTIDA
                        ELSE ITN.ITN_RE_VALORUNITARIO
                      END                                 VL_UNITARIO,

                      NVL(ITN.ITN_RE_VALORTOTAL,0)      -
                      NVL(ITN.ITN_RE_VALORDESCRATEIO,0) -
                      NVL(ITN.ITN_RE_VALORDESCONTO,0)   -
                      NVL(ITN.ITN_RE_VLSUFRAMA,0)       -
                      NVL(ITN.ITN_RE_VLSUFRAMAPIS,0)    -
                      NVL(ITN.ITN_RE_VLSUFRAMACOFINS,0)   VALOR_TOTAL,

                      NVL(ITN.ITN_RE_VALORMERCADORIA,0) -
                      NVL(ITN.ITN_RE_VALORDESCRATEIO,0) -
                      NVL(ITN.ITN_RE_VLSUFRAMA,0)       -
                      NVL(ITN.ITN_RE_VLSUFRAMAPIS,0)    -
                      NVL(ITN.ITN_RE_VLSUFRAMACOFINS,0)  VALOR_MERCADORIA,

                      --TIPO DEVOLUÇÃO
                      NULL                               TIPO_DEV

        FROM MEGA.VEN_NOTAFISCAL              N,
             MEGA.VEN_ITEMNOTAFISCAL          ITN,
             MEGA.TRF_CFOP                    CFOP,
             MEGA.GLO_ACAO                    ACAO,
             MEGA.CUS_VEN_NOTAFISCAL          CNF,
             MEGA.CUS_ROMANEIO                ROM,
             MEGA.GLO_AGENTES                 CLI,
             MEGA.CCS_VW_RELACAO_REP_SUP      REP,
             MEGA.EST_PRODUTOS                PRO,
             MEGA.CCS_VW_PRODUTO_IDE_GRUPOS   GRU,
             MEGA.GLO_AGENTES_ID              AGN_ID,
             MEGA.GLO_CATEGORIA               CAT

       WHERE N.ORG_TAB_IN_CODIGO = ITN.ORG_TAB_IN_CODIGO
         AND N.ORG_PAD_IN_CODIGO = ITN.ORG_PAD_IN_CODIGO
         AND N.ORG_IN_CODIGO     = ITN.ORG_IN_CODIGO
         AND N.ORG_TAU_ST_CODIGO = ITN.ORG_TAU_ST_CODIGO
         AND N.SEQ_TAB_IN_CODIGO = ITN.SEQ_TAB_IN_CODIGO
         AND N.SEQ_IN_CODIGO     = ITN.SEQ_IN_CODIGO
         AND N.NOT_IN_CODIGO     = ITN.NOT_IN_CODIGO

         AND ITN.PRO_TAB_IN_CODIGO = PRO.PRO_TAB_IN_CODIGO
         AND ITN.PRO_PAD_IN_CODIGO = PRO.PRO_PAD_IN_CODIGO
         AND ITN.PRO_IN_CODIGO     = PRO.PRO_IN_CODIGO

         AND PRO.PRO_TAB_IN_CODIGO = GRU.PRO_TAB_IN_CODIGO (+)
         AND PRO.PRO_PAD_IN_CODIGO = GRU.PRO_PAD_IN_CODIGO (+)
         AND PRO.PRO_IN_CODIGO     = GRU.PRO_IN_CODIGO     (+)

         AND N.AGN_TAB_IN_CODIGO = CLI.AGN_TAB_IN_CODIGO
         AND N.AGN_PAD_IN_CODIGO = CLI.AGN_PAD_IN_CODIGO
         AND N.AGN_IN_CODIGO     = CLI.AGN_IN_CODIGO

         AND N.AGN_TAB_IN_CODIGO = AGN_ID.AGN_TAB_IN_CODIGO
         AND N.AGN_PAD_IN_CODIGO = AGN_ID.AGN_PAD_IN_CODIGO
         AND N.AGN_IN_CODIGO     = AGN_ID.AGN_IN_CODIGO
         AND N.AGN_TAU_ST_CODIGO = AGN_ID.AGN_TAU_ST_CODIGO

         AND AGN_ID.CAT_TAB_IN_CODIGO = CAT.CAT_TAB_IN_CODIGO (+)
         AND AGN_ID.CAT_PAD_IN_CODIGO = CAT.CAT_PAD_IN_CODIGO (+)
         AND AGN_ID.CAT_IDE_ST_CODIGO = CAT.CAT_IDE_ST_CODIGO (+)
         AND AGN_ID.CAT_IN_REDUZIDO   = CAT.CAT_IN_REDUZIDO   (+)

         AND N.REP_TAB_IN_CODIGO = REP.REP_TAB_IN_CODIGO (+)
         AND N.REP_PAD_IN_CODIGO = REP.REP_PAD_IN_CODIGO (+)
         AND N.REP_IN_CODIGO     = REP.REP_IN_CODIGO     (+)

         AND ITN.CFOP_TAB_IN_CODIGO = CFOP.CFOP_TAB_IN_CODIGO
         AND ITN.CFOP_PAD_IN_CODIGO = CFOP.CFOP_PAD_IN_CODIGO
         AND ITN.CFOP_IDE_ST_CODIGO = CFOP.CFOP_IDE_ST_CODIGO
         AND ITN.CFOP_IN_CODIGO     = CFOP.CFOP_IN_CODIGO

         AND N.ACAO_TAB_IN_CODIGO = ACAO.ACAO_TAB_IN_CODIGO
         AND N.ACAO_PAD_IN_CODIGO = ACAO.ACAO_PAD_IN_CODIGO
         AND N.ACAO_IN_CODIGO     = ACAO.ACAO_IN_CODIGO

         AND N.ORG_TAB_IN_CODIGO = CNF.ORG_TAB_IN_CODIGO (+)
         AND N.ORG_PAD_IN_CODIGO = CNF.ORG_PAD_IN_CODIGO (+)
         AND N.ORG_IN_CODIGO     = CNF.ORG_IN_CODIGO     (+)
         AND N.ORG_TAU_ST_CODIGO = CNF.ORG_TAU_ST_CODIGO (+)
         AND N.SEQ_TAB_IN_CODIGO = CNF.SEQ_TAB_IN_CODIGO (+)
         AND N.SEQ_IN_CODIGO     = CNF.SEQ_IN_CODIGO     (+)
         AND N.NOT_IN_CODIGO     = CNF.NOT_IN_CODIGO     (+)

         AND CNF.ROM_PAD_IN_CODIGO = ROM.ROM_PAD_IN_CODIGO (+)
         AND CNF.ROM_IN_CODIGO     = ROM.ROM_IN_CODIGO     (+)

         AND N.NOT_CH_SITUACAO     <> 'C'

         --FILTRO DE DATA
         AND (N.NOT_DT_EMISSAO BETWEEN TO_DATE(P_DATA_INICIAL,'DD/MM/YYYY') AND TO_DATE(P_DATA_FINAL,'DD/MM/YYYY'))

         --APENAS VENDAS
         AND (NVL(ITN.ITN_BO_TOTALIZA, 'N') = 'S' AND NVL(ACAO.ACAO_BO_CREC, 'N') = 'S')

      -- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
      UNION ALL
      -- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

      -- DEVOLUÇÕES
      SELECT
             'DEVOLUÇÃO'                           TIPO,
             X.DEV_FIL_IN_CODIGO                   EMPRESA,
             TO_NUMBER(X.DEV_RCB_ST_NOTA)          NOTA_FISCAL,

             X.DEV_DT_DEVOLUCAO                    EMISSAO,

             X.DEV_DT_DEVOLUCAO                    EXPEDICAO,

             X.DEV_AGN_IN_CODIGO                   COD_CLIENTE,
             CLI.AGN_ST_NOME                       RAZAO_SOCIAL,
             CLI.UF_ST_SIGLA                       UF,
             UPPER(NVL(CAT.CAT_ST_NOME,
                       'NÃO DEFINIDA'))            CATEGORIA,

             X.REP_IN_CODIGO                       COD_REPRESENTANTE,
             REP.REP_ST_NOME                       NOME_REPRESENTANTE,
             REP.SUP_ST_NOME                       NOME_SUPERVISOR,

             GRU.IDE_ST_NOME                       IDENTIFICADOR,
             GRU.GRU_ST_NOME_N3                    GRUPO,
             X.PRO_IN_CODIGO                       COD_PRODUTO,
             PRO.PRO_ST_ALTERNATIVO                COD_ALTERNATIVO,
             PRO.PRO_ST_DESCRICAO                  DESCRICAO,
             PRO.UNI_ST_UNIDADE                    UNIDADE,

             NVL(X.ITN_RE_QTDECONVERTIDA,0)        QUANTIDADE,

             CASE
               WHEN NVL(X.ITN_RE_QTDECONVERTIDA,0) > 0 THEN
                    X.ITN_RE_VALORUNITARIO *
                    X.ITN_RE_QUANTIDADE / X.ITN_RE_QTDECONVERTIDA
               ELSE X.ITN_RE_VALORUNITARIO
             END                                   VL_UNITARIO,

             NVL(X.ITN_RE_VALORTOTAL,0)            VALOR_TOTAL,

             NVL(X.ITN_RE_VALORMERCADORIA,0)       VALOR_MERCADORIA,

            --TIPO DEVOLUÇÃO
            DECODE(X.MODULO,
                   'RCB','CLIENTE',
                   'VEN','PRÓPRIA')                TIPO_DEV

        FROM MEGA.CCS_VW_DEVOLUCAO_VENDAS    X,
             MEGA.GLO_AGENTES                CLI,
             MEGA.CCS_VW_RELACAO_REP_SUP     REP,
             MEGA.EST_PRODUTOS               PRO,
             MEGA.CCS_VW_PRODUTO_IDE_GRUPOS  GRU,
             MEGA.GLO_AGENTES_ID             AGN_ID,
             MEGA.GLO_CATEGORIA              CAT

       WHERE X.PRO_TAB_IN_CODIGO      = PRO.PRO_TAB_IN_CODIGO
         AND X.PRO_PAD_IN_CODIGO      = PRO.PRO_PAD_IN_CODIGO
         AND X.PRO_IN_CODIGO          = PRO.PRO_IN_CODIGO

         AND X.PRO_TAB_IN_CODIGO      = GRU.PRO_TAB_IN_CODIGO (+)
         AND X.PRO_PAD_IN_CODIGO      = GRU.PRO_PAD_IN_CODIGO (+)
         AND X.PRO_IN_CODIGO          = GRU.PRO_IN_CODIGO     (+)

         AND X.DEV_AGN_TAB_IN_CODIGO  = CLI.AGN_TAB_IN_CODIGO
         AND X.DEV_AGN_PAD_IN_CODIGO  = CLI.AGN_PAD_IN_CODIGO
         AND X.DEV_AGN_IN_CODIGO      = CLI.AGN_IN_CODIGO

         AND X.DEV_AGN_TAB_IN_CODIGO  = AGN_ID.AGN_TAB_IN_CODIGO
         AND X.DEV_AGN_PAD_IN_CODIGO  = AGN_ID.AGN_PAD_IN_CODIGO
         AND X.DEV_AGN_IN_CODIGO      = AGN_ID.AGN_IN_CODIGO
         AND X.DEV_AGN_TAU_ST_CODIGO  = AGN_ID.AGN_TAU_ST_CODIGO

         AND AGN_ID.CAT_TAB_IN_CODIGO = CAT.CAT_TAB_IN_CODIGO (+)
         AND AGN_ID.CAT_PAD_IN_CODIGO = CAT.CAT_PAD_IN_CODIGO (+)
         AND AGN_ID.CAT_IDE_ST_CODIGO = CAT.CAT_IDE_ST_CODIGO (+)
         AND AGN_ID.CAT_IN_REDUZIDO   = CAT.CAT_IN_REDUZIDO   (+)

         AND X.REP_TAB_IN_CODIGO      = REP.REP_TAB_IN_CODIGO (+)
         AND X.REP_PAD_IN_CODIGO      = REP.REP_PAD_IN_CODIGO (+)
         AND X.REP_IN_CODIGO          = REP.REP_IN_CODIGO     (+)

         AND (X.DEV_DT_DEVOLUCAO BETWEEN TO_DATE(P_DATA_INICIAL,'DD/MM/YYYY') AND TO_DATE(P_DATA_FINAL,'DD/MM/YYYY'))
    ;

END;
--**********************************************************************--

END;
/
