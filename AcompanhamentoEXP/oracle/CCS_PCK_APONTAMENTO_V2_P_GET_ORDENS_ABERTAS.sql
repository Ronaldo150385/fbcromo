-- =============================================================================
-- VERSAO MODIFICADA DE P_GET_ORDENS_ABERTAS
-- Novos campos: "Cliente" e "Cor Produto"
-- Ambos como subquery no SELECT externo (garante 1 valor por linha)
-- =============================================================================

  PROCEDURE P_GET_ORDENS_ABERTAS(pCENTRO NUMBER, pOPERACAO NUMBER, pORDEM NUMBER, pPRODUTO VARCHAR2,
    pCOR VARCHAR2, -- alterado para numero do pedido
    pRESULT OUT SYS_REFCURSOR) IS

     vPEDIDO VARCHAR2(4000):= pCOR;
  BEGIN
    OPEN pRESULT FOR
    SELECT
     D.ORD_IN_CODIGO            AS "Ordem",
     NVL(D.PRO_ST_NARRATIVA, D.PRO_ST_DESCRICAO)         AS "Descrição",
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

     -- NOVO: NOME DO CLIENTE (primeiro pedido vinculado)
     (SELECT SUBSTR(AGN.AGN_ST_FANTASIA, 1, 40)
        FROM MEGA.PRO_ORIGEM O, MEGA.GLO_AGENTES AGN
       WHERE O.ORD_IN_CODIGO      = D.ORD_IN_CODIGO
         AND O.AGN_TAB_IN_CODIGO  = AGN.AGN_TAB_IN_CODIGO
         AND O.AGN_PAD_IN_CODIGO  = AGN.AGN_PAD_IN_CODIGO
         AND O.AGN_IN_CODIGO      = AGN.AGN_IN_CODIGO
         AND O.PED_IN_CODIGO IS NOT NULL
         AND ROWNUM = 1
     ) AS "Cliente",

     -- NOVO: COR / ACABAMENTO DO PRODUTO (primeira cor encontrada)
     (SELECT ACA.PRO_ST_DESCRICAO
        FROM MEGA.EST_PRODUTOSCMPESP PCE,
             MEGA.EST_PRODUTOS       ACA
       WHERE PCE.PRO_TAB_IN_CODIGO = D.PRO_TAB_IN_CODIGO
         AND PCE.PRO_PAD_IN_CODIGO = D.PRO_PAD_IN_CODIGO
         AND PCE.PRO_IN_CODIGO     = D.PRO_IN_CODIGO
         AND PCE.PRO_TAB_IN_CODIGO = ACA.PRO_TAB_IN_CODIGO
         AND PCE.PRO_PAD_IN_CODIGO = ACA.PRO_PAD_IN_CODIGO
         AND PCE.CFG_IN_ACABAMENTO = ACA.PRO_IN_CODIGO
         AND ROWNUM = 1
     ) AS "Cor Produto",

     -- D.INICIO_PROD "Início Prod",
    --  D.FIM_PROD "Fim Prod",
     -- A.OPD_ST_DESCRICAO "Operador",
      D.OPD_IN_CODIGO,

     D.ORG_IN_CODIGO,
     D.ORD_IN_CODIGO,
     D.FIL_IN_CODIGO,
     D.ORD_SEQ_IN_CODIGO,
     D.PLF_IN_SQOPERACAO,

    -- CASE WHEN D.APO_RE_QUANTIDADE_ANT > D.APO_RE_QUANTIDADE THEN
     CASE WHEN D.POD_RE_QTDE_SALDO_APO > 0 THEN
       'V'
     ELSE
       ''
     END COR,

     D.OPR_BO_APT_INIFIM,
     D.POD_RE_QTDE_CICLO,
     D.PRO_ST_NARRATIVA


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
                --  AND E.ATI_IN_CODIGO     IN 10
                 /* AND E.MAQ_TAB_IN_CODIGO = PR.MAQ_TAB_IN_CODIGO
                  AND E.MAQ_PAD_IN_CODIGO = PR.MAQ_PAD_IN_CODIGO
                  AND E.MAQ_IN_CODIGO     = PR.MAQ_IN_CODIGO*/
                )
            ,0) APO_RE_QUANTIDADE,
          NVL(
                (
                  SELECT
                  SUM(E.APO_RE_QUANTIDADEREF)
                  FROM MEGA.PRO_APONTAORDEM E
                  WHERE E.ORD_IN_CODIGO   = A.ORD_IN_CODIGO
                  AND E.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
                --  AND E.ATI_IN_CODIGO     IN 10
                 /* AND E.MAQ_TAB_IN_CODIGO = PR.MAQ_TAB_IN_CODIGO
                  AND E.MAQ_PAD_IN_CODIGO = PR.MAQ_PAD_IN_CODIGO
                  AND E.MAQ_IN_CODIGO     = PR.MAQ_IN_CODIGO*/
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
                --  AND E.ATI_IN_CODIGO     = 10
                 /* AND E.MAQ_TAB_IN_CODIGO = PR.MAQ_TAB_IN_CODIGO
                  AND E.MAQ_PAD_IN_CODIGO = PR.MAQ_PAD_IN_CODIGO
                  AND E.MAQ_IN_CODIGO     = PR.MAQ_IN_CODIGO*/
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

         -- NOVO: chaves do produto para subquery da cor no SELECT externo
         P.PRO_TAB_IN_CODIGO,
         P.PRO_PAD_IN_CODIGO,

       -- RECUPERA QUANTIDADE PARA KIT
      /* 0 QTDE_KIT,

       (
        SELECT TO_CHAR(MAX(APT.APO_DT_APONTAMENTO), 'DD/MM/YYYY HH24:MI:SS')
        FROM PRO_APONTAORDEM APT
        WHERE 0=0
         AND PR.ORG_TAB_IN_CODIGO  = APT.ORG_TAB_IN_CODIGO
         AND PR.ORG_PAD_IN_CODIGO  = APT.ORG_PAD_IN_CODIGO
         AND PR.ORG_IN_CODIGO      = APT.ORG_IN_CODIGO
         AND PR.ORG_TAU_ST_CODIGO  = APT.ORG_TAU_ST_CODIGO
         AND PR.ORD_TAB_IN_CODIGO  = APT.ORD_TAB_IN_CODIGO
         AND PR.ORD_SEQ_IN_CODIGO  = APT.ORD_SEQ_IN_CODIGO
         AND PR.ORD_IN_CODIGO      = APT.ORD_IN_CODIGO
         and APT.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
         AND APT.ATI_IN_CODIGO     = 1
      ) INICIO_PROD,

     (
        SELECT TO_CHAR(MIN(APT.APO_DT_APONTAMENTO), 'DD/MM/YYYY HH24:MI:SS')
        FROM PRO_APONTAORDEM APT
        WHERE 0=0
         AND PR.ORG_TAB_IN_CODIGO  = APT.ORG_TAB_IN_CODIGO
         AND PR.ORG_PAD_IN_CODIGO  = APT.ORG_PAD_IN_CODIGO
         AND PR.ORG_IN_CODIGO      = APT.ORG_IN_CODIGO
         AND PR.ORG_TAU_ST_CODIGO  = APT.ORG_TAU_ST_CODIGO
         AND PR.ORD_TAB_IN_CODIGO  = APT.ORD_TAB_IN_CODIGO
         AND PR.ORD_SEQ_IN_CODIGO  = APT.ORD_SEQ_IN_CODIGO
         AND PR.ORD_IN_CODIGO      = APT.ORD_IN_CODIGO
         and APT.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
         AND APT.ATI_IN_CODIGO = 108
         AND APT.APO_IN_SEQUENCIA >
         (

             SELECT MAX(INI.APO_IN_SEQUENCIA)
             FROM PRO_APONTAORDEM INI
             WHERE 0=0
             AND INI.ORG_TAB_IN_CODIGO  = PR.ORG_TAB_IN_CODIGO
             AND INI.ORG_PAD_IN_CODIGO  = PR.ORG_PAD_IN_CODIGO
             AND INI.ORG_IN_CODIGO      = PR.ORG_IN_CODIGO
             AND INI.ORG_TAU_ST_CODIGO  = PR.ORG_TAU_ST_CODIGO
             AND INI.ORD_TAB_IN_CODIGO  = PR.ORD_TAB_IN_CODIGO
             AND INI.ORD_SEQ_IN_CODIGO  = PR.ORD_SEQ_IN_CODIGO
             AND INI.ORD_IN_CODIGO      = PR.ORD_IN_CODIGO
             and INI.PLF_IN_SQOPERACAO  = PR.PLF_IN_SQOPERACAO
             AND INI.ATI_IN_CODIGO      = 107

         )

      ) FIM_PROD,

      (
         SELECT APT.OPD_IN_CODIGO FROM (
            SELECT APT.OPD_IN_CODIGO,

                   (
                     SELECT MIN(FIM.APO_DT_APONTAMENTO)
                     FROM PRO_APONTAORDEM FIM
                     WHERE 0=0
                     AND APT.ORG_TAB_IN_CODIGO  = FIM.ORG_TAB_IN_CODIGO
                     AND APT.ORG_PAD_IN_CODIGO  = FIM.ORG_PAD_IN_CODIGO
                     AND APT.ORG_IN_CODIGO      = FIM.ORG_IN_CODIGO
                     AND APT.ORG_TAU_ST_CODIGO  = FIM.ORG_TAU_ST_CODIGO
                     AND APT.ORD_TAB_IN_CODIGO  = FIM.ORD_TAB_IN_CODIGO
                     AND APT.ORD_SEQ_IN_CODIGO  = FIM.ORD_SEQ_IN_CODIGO
                     AND APT.ORD_IN_CODIGO      = FIM.ORD_IN_CODIGO
                     and APT.PLF_IN_SQOPERACAO  = FIM.PLF_IN_SQOPERACAO
                     AND FIM.APO_DT_APONTAMENTO >= APT.APO_DT_APONTAMENTO
                     AND FIM.ATI_IN_CODIGO = 108
                   ) FIM

            FROM PRO_APONTAORDEM APT
            WHERE 0=0
             AND PR.ORG_TAB_IN_CODIGO  = APT.ORG_TAB_IN_CODIGO
             AND PR.ORG_PAD_IN_CODIGO  = APT.ORG_PAD_IN_CODIGO
             AND PR.ORG_IN_CODIGO      = APT.ORG_IN_CODIGO
             AND PR.ORG_TAU_ST_CODIGO  = APT.ORG_TAU_ST_CODIGO
             AND PR.ORD_TAB_IN_CODIGO  = APT.ORD_TAB_IN_CODIGO
             AND PR.ORD_SEQ_IN_CODIGO  = APT.ORD_SEQ_IN_CODIGO
             AND PR.ORD_IN_CODIGO      = APT.ORD_IN_CODIGO
             and APT.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
             AND APT.ATI_IN_CODIGO     = 107
             ORDER BY APT.APO_IN_SEQUENCIA DESC
         ) APT WHERE APT.FIM IS NULL AND ROWNUM = 1
      ) OPD_IN_CODIGO*/

      0 AS OPD_IN_CODIGO,
      V.OPR_BO_APT_INIFIM,
      V.POD_RE_QTDE_SALDO_APO,
      V.OPR_BO_CONTROLASALDO,
      V.POD_RE_QTDE_CICLO,
      V.POD_IN_PRIORIDADE_CRP

    FROM MEGA.PRO_ORDENS                  A,
         MEGA.PRO_PROG_ORDEM              PR,
         MEGA.EST_PRODUTOS                P,
         MEGA.CCS_VW_SALDO_PROG_ORDEM_APO V

   WHERE 1=1
     AND A.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO
     AND A.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO
     AND A.PRO_IN_CODIGO     = P.PRO_IN_CODIGO
     AND A.ORD_ST_SITUACAO   = 'AB'
     --AND A.TPO_ST_CODIGO_TIPO = 'OP001'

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
     AND PR.MAQ_IN_CODIGO = pCENTRO
     AND PR.OPR_IN_CODIGO = pOPERACAO
     AND PR.POD_ST_SITUACAO NOT IN ('EN')
     AND A.ORD_IN_CODIGO = NVL(pORDEM, A.ORD_IN_CODIGO)
     AND (P.PRO_ST_DESCRICAO LIKE '%' || pPRODUTO || '%'
       OR P.PRO_ST_ALTERNATIVO LIKE '%' ||pPRODUTO || '%'
       OR TO_CHAR(P.PRO_IN_CODIGO) = pPRODUTO
     )

    -- FILTRO DO PEDIDO
    AND (vPEDIDO IS NULL
         OR EXISTS(
                   SELECT NULL FROM MEGA.PRO_ORIGEM ORI
                   WHERE ORI.PED_IN_CODIGO = TO_NUMBER(vPEDIDO)
                     AND ORI.ORG_TAB_IN_CODIGO      =  A.ORG_TAB_IN_CODIGO
                     AND ORI.ORG_PAD_IN_CODIGO      =  A.ORG_PAD_IN_CODIGO
                     AND ORI.ORG_IN_CODIGO          =  A.ORG_IN_CODIGO
                     AND ORI.ORG_TAU_ST_CODIGO      =  A.ORG_TAU_ST_CODIGO
                     AND ORI.ORD_TAB_IN_CODIGO      =  A.ORD_TAB_IN_CODIGO
                     AND ORI.ORD_SEQ_IN_CODIGO      =  A.ORD_SEQ_IN_CODIGO
                     AND ORI.ORD_IN_CODIGO          =  A.ORD_IN_CODIGO
                  )
        )
   ORDER BY  V.POD_IN_PRIORIDADE_CRP, A.ORD_IN_PRIORIDADE, A.ORD_IN_CODIGO, A.PRO_IN_CODIGO
   -- AVALIAR ORDENACAO
   ) D
   WHERE 0=0
   --AND D.APO_RE_QUANTIDADE_ANT > D.APO_RE_QUANTIDADE
   ;
  END;
