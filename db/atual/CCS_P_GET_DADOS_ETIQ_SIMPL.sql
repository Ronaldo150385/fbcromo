CREATE OR REPLACE PROCEDURE MEGA.CCS_P_GET_DADOS_ETIQ_SIMPL(pORD_IN_CODIGO IN NUMBER,
                                                          pRESULT        OUT SYS_REFCURSOR) IS
  --[2026-10-21 - RONALDO FAJAN] Dados da ETIQUETA SIMPLIFICADA do app de apontamento (menu das
  --ordens abertas). Ordem pai = PRO_ORDENSCMPESP.ORD_IN_CODIGO_PRINC, mesma regra da coluna
  --"Ordem Pai" da grade (CCS_PCK_APONTAMENTO.P_GET_ORDENS_ABERTAS_INT); sem pai, a propria ordem.
  --  Referencia: item da propria ordem. [2026-11-30 - RONALDO FAJAN] antes era o da pai.
  --  Referencia Acabado: item da ordem pai (PA). [2026-11-30 - RONALDO FAJAN] coluna nova, no fim.
  --  Narrativa: item da ordem pai (PA).
  --  Satelite: EST_PRODUTOSCMPESP.PRO_ST_TIPOSAT do item da pai; vazio (ex.: conjunto CJ, em que o
  --            satelite fica no componente), o do item da propria ordem.
  --  Qtde: total da propria ordem (filha).
  --  Pedido/Cliente: PRO_ORIGEM da propria ordem ou da pai (uma ordem tem um so pedido).
BEGIN
  OPEN pRESULT FOR
    SELECT X.ORD_IN_CODIGO AS "Ordem",
           X.ORD_PAI AS "Ordem Pai",
           X.ORD_RE_QTDE_ORDEM AS "Qtde",
           (SELECT MIN(O.PED_IN_CODIGO)
              FROM MEGA.PRO_ORIGEM O
             WHERE O.ORD_IN_CODIGO IN (X.ORD_IN_CODIGO, X.ORD_PAI)
               AND O.PED_IN_CODIGO IS NOT NULL) AS "Pedido",
           (SELECT MIN(SUBSTR(NVL(AGN.AGN_ST_FANTASIA, AGN.AGN_ST_NOME), 1, 40))
              FROM MEGA.PRO_ORIGEM O, MEGA.GLO_AGENTES AGN
             WHERE O.ORD_IN_CODIGO IN (X.ORD_IN_CODIGO, X.ORD_PAI)
               AND O.PED_IN_CODIGO IS NOT NULL
               AND AGN.AGN_TAB_IN_CODIGO = O.AGN_TAB_IN_CODIGO
               AND AGN.AGN_PAD_IN_CODIGO = O.AGN_PAD_IN_CODIGO
               AND AGN.AGN_IN_CODIGO = O.AGN_IN_CODIGO) AS "Cliente",
           PF.PRO_ST_ALTERNATIVO AS "Referencia",
           NVL(CPP.PRO_ST_TIPOSAT, CPF.PRO_ST_TIPOSAT) AS "Satelite",
           NVL(PP.PRO_ST_NARRATIVA, PF.PRO_ST_NARRATIVA) AS "Narrativa",
           NVL(PP.PRO_ST_ALTERNATIVO, PF.PRO_ST_ALTERNATIVO) AS "Referencia Acabado"
      FROM (SELECT F.ORG_TAB_IN_CODIGO,
                   F.ORG_PAD_IN_CODIGO,
                   F.ORG_IN_CODIGO,
                   F.ORG_TAU_ST_CODIGO,
                   F.FIL_IN_CODIGO,
                   F.ORD_TAB_IN_CODIGO,
                   F.ORD_SEQ_IN_CODIGO,
                   F.ORD_IN_CODIGO,
                   F.ORD_RE_QTDE_ORDEM,
                   F.PRO_TAB_IN_CODIGO,
                   F.PRO_PAD_IN_CODIGO,
                   F.PRO_IN_CODIGO,
                   NVL((SELECT CASE
                                 WHEN OCE.ORD_IN_CODIGO_PRINC > 0 AND OCE.ORD_IN_CODIGO_PRINC <> F.ORD_IN_CODIGO
                                 THEN OCE.ORD_IN_CODIGO_PRINC
                               END
                          FROM MEGA.PRO_ORDENSCMPESP OCE
                         WHERE OCE.ORG_TAB_IN_CODIGO = F.ORG_TAB_IN_CODIGO
                           AND OCE.ORG_PAD_IN_CODIGO = F.ORG_PAD_IN_CODIGO
                           AND OCE.ORG_IN_CODIGO     = F.ORG_IN_CODIGO
                           AND OCE.ORG_TAU_ST_CODIGO = F.ORG_TAU_ST_CODIGO
                           AND OCE.ORD_TAB_IN_CODIGO = F.ORD_TAB_IN_CODIGO
                           AND OCE.ORD_SEQ_IN_CODIGO = F.ORD_SEQ_IN_CODIGO
                           AND OCE.ORD_IN_CODIGO     = F.ORD_IN_CODIGO), F.ORD_IN_CODIGO) ORD_PAI
              FROM MEGA.PRO_ORDENS F
             WHERE F.ORD_IN_CODIGO = pORD_IN_CODIGO
               AND F.ORD_ST_SITUACAO = 'AB') X,
           MEGA.PRO_ORDENS OP,
           MEGA.EST_PRODUTOS PF,
           MEGA.EST_PRODUTOSCMPESP CPF,
           MEGA.EST_PRODUTOS PP,
           MEGA.EST_PRODUTOSCMPESP CPP
     WHERE OP.ORG_TAB_IN_CODIGO (+) = X.ORG_TAB_IN_CODIGO
       AND OP.ORG_PAD_IN_CODIGO (+) = X.ORG_PAD_IN_CODIGO
       AND OP.ORG_IN_CODIGO (+)     = X.ORG_IN_CODIGO
       AND OP.ORG_TAU_ST_CODIGO (+) = X.ORG_TAU_ST_CODIGO
       AND OP.FIL_IN_CODIGO (+)     = X.FIL_IN_CODIGO
       AND OP.ORD_TAB_IN_CODIGO (+) = X.ORD_TAB_IN_CODIGO
       AND OP.ORD_SEQ_IN_CODIGO (+) = X.ORD_SEQ_IN_CODIGO
       AND OP.ORD_IN_CODIGO (+)     = X.ORD_PAI
       AND PF.PRO_TAB_IN_CODIGO = X.PRO_TAB_IN_CODIGO
       AND PF.PRO_PAD_IN_CODIGO = X.PRO_PAD_IN_CODIGO
       AND PF.PRO_IN_CODIGO     = X.PRO_IN_CODIGO
       AND CPF.PRO_TAB_IN_CODIGO (+) = PF.PRO_TAB_IN_CODIGO
       AND CPF.PRO_PAD_IN_CODIGO (+) = PF.PRO_PAD_IN_CODIGO
       AND CPF.PRO_IN_CODIGO (+)     = PF.PRO_IN_CODIGO
       AND PP.PRO_TAB_IN_CODIGO (+) = OP.PRO_TAB_IN_CODIGO
       AND PP.PRO_PAD_IN_CODIGO (+) = OP.PRO_PAD_IN_CODIGO
       AND PP.PRO_IN_CODIGO (+)     = OP.PRO_IN_CODIGO
       AND CPP.PRO_TAB_IN_CODIGO (+) = PP.PRO_TAB_IN_CODIGO
       AND CPP.PRO_PAD_IN_CODIGO (+) = PP.PRO_PAD_IN_CODIGO
       AND CPP.PRO_IN_CODIGO (+)     = PP.PRO_IN_CODIGO;
END;
