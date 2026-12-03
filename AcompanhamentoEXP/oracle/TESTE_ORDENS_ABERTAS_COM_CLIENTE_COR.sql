-- =============================================================================
-- TESTE: P_GET_ORDENS_ABERTAS com campos "Cliente" e "Cor Produto"
-- Valores chumbados para validacao
-- =============================================================================

SELECT
     D.ORD_IN_CODIGO            AS "Ordem",
     NVL(D.PRO_ST_NARRATIVA, D.PRO_ST_DESCRICAO)         AS "Descricao",
     D.PRO_ST_ALTERNATIVO       AS "Alternativo",

     D.ORD_RE_QTDE_ORDEM        AS "Qtde",
     D.APO_RE_QUANTIDADE        AS "Qtde Apontada",
     D.ORD_RE_QTDE_ORDEM
     -
     D.APO_RE_QUANTIDADE        AS "Qtde Restante",
     D.APO_RE_QUANTIDADE_REF    AS "Qtde Refugo",

     D.PRO_IN_CODIGO            AS "Id Prod",
     D.ORD_IN_PRIORIDADE        AS "Prioridade",
     D.ord_dt_abertura_real     AS "Dt. Abertura",
     TRUNC(SYSDATE)
     - TRUNC(D.ord_dt_abertura_real) AS "Dias em aberto",

     -- PEDIDOS VINCULADOS
      (
         SELECT LISTAGG(DISTINCT O.PED_IN_CODIGO || '(' || O.ORI_RE_QUANTIDADE || ')', '/')
         FROM PRO_ORIGEM O
         WHERE O.ORD_IN_CODIGO = D.ORD_IN_CODIGO
         AND  O.PED_IN_CODIGO IS NOT NULL
      ) "Pedidos",

     -- NOVO: NOME DO CLIENTE
     (SELECT SUBSTR(AGN.AGN_ST_FANTASIA, 1, 40)
        FROM MEGA.PRO_ORIGEM O, MEGA.GLO_AGENTES AGN
       WHERE O.ORD_IN_CODIGO      = D.ORD_IN_CODIGO
         AND O.AGN_TAB_IN_CODIGO  = AGN.AGN_TAB_IN_CODIGO
         AND O.AGN_PAD_IN_CODIGO  = AGN.AGN_PAD_IN_CODIGO
         AND O.AGN_IN_CODIGO      = AGN.AGN_IN_CODIGO
         AND O.PED_IN_CODIGO IS NOT NULL
         AND ROWNUM = 1
     ) AS "Cliente",

     -- NOVO: COR DO PRODUTO (acabamento - apenas 1 linha)
     D.PRO_ST_DESCRICAO_COR     AS "Cor Produto",

      D.OPD_IN_CODIGO,

     D.ORG_IN_CODIGO,
     D.ORD_IN_CODIGO,
     D.FIL_IN_CODIGO,
     D.ORD_SEQ_IN_CODIGO,
     D.PLF_IN_SQOPERACAO,

     CASE WHEN D.POD_RE_QTDE_SALDO_APO > 0 THEN
       'V'
     ELSE
       ''
     END COR,

     D.OPR_BO_APT_INIFIM,
     D.POD_RE_QTDE_CICLO,
     D.PRO_ST_NARRATIVA,
     D.MAQ_IN_CODIGO,
     D.OPR_IN_CODIGO,
     D.POD_ST_SITUACAO


    FROM(
      SELECT DISTINCT

         A.ORD_IN_PRIORIDADE,
         A.ORD_RE_QTDE_ORDEM,
         NVL(
                (
                  SELECT
                  SUM(E.APO_RE_QUANTIDADE)
                  FROM PRO_APONTAORDEM E
                  WHERE E.ORD_IN_CODIGO   = A.ORD_IN_CODIGO
                  AND E.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
                )
            ,0) APO_RE_QUANTIDADE,
          NVL(
                (
                  SELECT
                  SUM(E.APO_RE_QUANTIDADEREF)
                  FROM MEGA.PRO_APONTAORDEM E
                  WHERE E.ORD_IN_CODIGO   = A.ORD_IN_CODIGO
                  AND E.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
                )
            ,0) APO_RE_QUANTIDADE_REF,
         NVL(
                (
                  SELECT
                  SUM(E.APO_RE_QUANTIDADE)
                  FROM PRO_APONTAORDEM E
                  WHERE E.ORD_IN_CODIGO   = A.ORD_IN_CODIGO
                  AND E.PLF_IN_SQOPERACAO =
                      (SELECT NVL(MAX(PG.PLF_IN_SQOPERACAO),0)
                        FROM PRO_PROG_ORDEM PG
                        WHERE PG.ORD_IN_CODIGO = A.ORD_IN_CODIGO
                        AND PG.PLF_IN_SQOPERACAO < PR.PLF_IN_SQOPERACAO
                      )
                )
            ,0) APO_RE_QUANTIDADE_ANT,

         P.PRO_ST_ALTERNATIVO,
         P.PRO_ST_DESCRICAO,
         P.PRO_ST_NARRATIVA,
         A.PRO_IN_CODIGO,
         A.ORG_IN_CODIGO,
         A.ORD_IN_CODIGO,
         A.FIL_IN_CODIGO,
         A.ORD_SEQ_IN_CODIGO,
         PR.PLF_IN_SQOPERACAO,
         A.ORD_DT_ABERTURA_REAL,

      0 AS OPD_IN_CODIGO,
      V.OPR_BO_APT_INIFIM,
      V.POD_RE_QTDE_SALDO_APO,
      V.OPR_BO_CONTROLASALDO,
      V.POD_RE_QTDE_CICLO,
      V.POD_IN_PRIORIDADE_CRP,
      PR.MAQ_IN_CODIGO,
      PR.OPR_IN_CODIGO,
      PR.POD_ST_SITUACAO,

      -- NOVO: COR via subquery (garante 1 linha)
      (SELECT ACA.PRO_ST_DESCRICAO
         FROM MEGA.EST_PRODUTOSCMPESP PCE,
              MEGA.EST_PRODUTOS       ACA
        WHERE PCE.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO
          AND PCE.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO
          AND PCE.PRO_IN_CODIGO     = P.PRO_IN_CODIGO
          AND PCE.PRO_TAB_IN_CODIGO = ACA.PRO_TAB_IN_CODIGO
          AND PCE.PRO_PAD_IN_CODIGO = ACA.PRO_PAD_IN_CODIGO
          AND PCE.CFG_IN_ACABAMENTO = ACA.PRO_IN_CODIGO
          AND ROWNUM = 1
      ) AS PRO_ST_DESCRICAO_COR

    FROM MEGA.PRO_ORDENS                  A,
         MEGA.PRO_PROG_ORDEM              PR,
         MEGA.EST_PRODUTOS                P,
         MEGA.CCS_VW_SALDO_PROG_ORDEM_APO V

   WHERE 1=1
     AND A.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO
     AND A.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO
     AND A.PRO_IN_CODIGO     = P.PRO_IN_CODIGO
     AND A.ORD_ST_SITUACAO   = 'AB'

     AND A.ORG_TAB_IN_CODIGO  =  PR.ORG_TAB_IN_CODIGO
     AND A.ORG_PAD_IN_CODIGO  =  PR.ORG_PAD_IN_CODIGO
     AND A.ORG_IN_CODIGO      =  PR.ORG_IN_CODIGO
     AND A.ORG_TAU_ST_CODIGO  =  PR.ORG_TAU_ST_CODIGO
     AND A.ORD_TAB_IN_CODIGO  =  PR.ORD_TAB_IN_CODIGO
     AND A.ORD_SEQ_IN_CODIGO  =  PR.ORD_SEQ_IN_CODIGO
     AND A.ORD_IN_CODIGO      =  PR.ORD_IN_CODIGO

     AND PR.ORG_TAB_IN_CODIGO  = V.ORG_TAB_IN_CODIGO
     AND PR.ORG_PAD_IN_CODIGO  = V.ORG_PAD_IN_CODIGO
     AND PR.ORG_IN_CODIGO      = V.ORG_IN_CODIGO
     AND PR.ORG_TAU_ST_CODIGO  = V.ORG_TAU_ST_CODIGO
     AND PR.ORD_TAB_IN_CODIGO  = V.ORD_TAB_IN_CODIGO
     AND PR.ORD_SEQ_IN_CODIGO  = V.ORD_SEQ_IN_CODIGO
     AND PR.ORD_IN_CODIGO      = V.ORD_IN_CODIGO
     AND PR.PLF_IN_SQOPERACAO  = V.PLF_IN_SQOPERACAO

     AND PR.MAQ_TAB_IN_CODIGO = 207
     AND PR.MAQ_PAD_IN_CODIGO = 1
     AND PR.MAQ_IN_CODIGO     = 20101
     AND PR.OPR_IN_CODIGO     = 201
     AND PR.POD_ST_SITUACAO NOT IN ('EN')
     AND A.ORD_IN_CODIGO      = 3302

   ORDER BY  V.POD_IN_PRIORIDADE_CRP, A.ORD_IN_PRIORIDADE, A.ORD_IN_CODIGO, A.PRO_IN_CODIGO
   ) D
   WHERE 0=0
;
