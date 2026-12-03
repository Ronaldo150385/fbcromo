CREATE OR REPLACE VIEW MEGA.CCS_VW_ESTAT_EXP_PES AS
/*--------------------------------------------------------------------------
  [2026-12-01 - RONALDO FAJAN] Estatisticas por Setor > Expedicao (v2, pedido do usuario): indicador "o que
  foi PESADO na expedicao (virou produto acabado) foi FATURADO?", por ITEM acabado, sem valores.
  Uma linha por apontamento da PESAGEM - EXPEDICAO (op. 205, CT 20202), em pecas, com o item do pedido da
  ordem (PRO_ORIGEM vinculo 'F'; cada ordem tem no maximo 1 item). SER/PED/ITP nulos = sem pedido.
  So conta o ITEM ACABADO: a ordem cujo produto e o produto do item do pedido. No conjunto (CJ) as ordens
  dos semis (enfeite, pedra...) ficam ligadas ao mesmo item e tambem passam na pesagem 205, mas quem e
  faturado e o conjunto (ex.: pedido 3820/1 - 20 mil CJ e 120 mil pecas pesadas na familia).
  Sem pedido: so a ordem principal da familia (sem PAI).
  RID = desempate estavel da fila (FIFO) dentro do mesmo instante.
--------------------------------------------------------------------------*/
SELECT Y.ORG, Y.SEQ, Y.ORD, Y.PLF, Y.DT, TRUNC(Y.DT) DIA, Y.QTD, Y.RID, Y.PRO,
       Y.SER, Y.PED, Y.ITP, Y.PRO_TAB, Y.PRO_PAD
FROM  (SELECT X.*, O.PRO_IN_CODIGO PRO, O.PRO_TAB_IN_CODIGO PRO_TAB, O.PRO_PAD_IN_CODIGO PRO_PAD, C.ORD_IN_CODIGO_PAI PAI,
              ORI.PED_SER_ST_CODIGO SER, ORI.PED_IN_CODIGO PED, ORI.ITP_IN_SEQUENCIA ITP,
              I.PRO_IN_CODIGO PRO_ITEM
       FROM  (SELECT AP.ORG_IN_CODIGO      ORG,
                     AP.ORD_SEQ_IN_CODIGO  SEQ,
                     AP.ORD_IN_CODIGO      ORD,
                     AP.PLF_IN_SQOPERACAO  PLF,
                     AP.APO_DT_APONTAMENTO DT,
                     AP.APO_RE_QUANTIDADE  QTD,
                     ROWIDTOCHAR(AP.ROWID) RID
              FROM   MEGA.PRO_APONTAORDEM AP, MEGA.PRO_PROG_ORDEM PP
              WHERE  AP.FIL_IN_CODIGO            = 900
                AND  AP.MAQ_TAB_IN_CODIGO        = 207
                AND  AP.MAQ_PAD_IN_CODIGO        = 1
                AND  AP.MAQ_IN_CODIGO            = 20202
                AND  NVL(AP.APO_RE_QUANTIDADE, 0) > 0
                AND  PP.ORG_IN_CODIGO            = AP.ORG_IN_CODIGO
                AND  PP.ORD_SEQ_IN_CODIGO        = AP.ORD_SEQ_IN_CODIGO
                AND  PP.ORD_IN_CODIGO            = AP.ORD_IN_CODIGO
                AND  PP.PLF_IN_SQOPERACAO        = AP.PLF_IN_SQOPERACAO
                AND  PP.OPR_IN_CODIGO            = 205) X,
              MEGA.PRO_ORDENS          O,
              MEGA.PRO_ORDENSCMPESP    C,
              MEGA.PRO_ORIGEM          ORI,
              MEGA.VEN_ITEMPEDIDOVENDA I
       WHERE  O.ORG_IN_CODIGO          = X.ORG
         AND  O.ORD_TAB_IN_CODIGO      = 218
         AND  O.ORD_SEQ_IN_CODIGO      = X.SEQ
         AND  O.ORD_IN_CODIGO          = X.ORD
         AND  C.ORG_IN_CODIGO      (+) = O.ORG_IN_CODIGO
         AND  C.ORD_TAB_IN_CODIGO  (+) = O.ORD_TAB_IN_CODIGO
         AND  C.ORD_SEQ_IN_CODIGO  (+) = O.ORD_SEQ_IN_CODIGO
         AND  C.ORD_IN_CODIGO      (+) = O.ORD_IN_CODIGO
         AND  ORI.ORG_TAB_IN_CODIGO  (+) = 53
         AND  ORI.ORG_PAD_IN_CODIGO  (+) = 1
         AND  ORI.ORG_IN_CODIGO      (+) = X.ORG
         AND  ORI.ORG_TAU_ST_CODIGO  (+) = 'G'
         AND  ORI.ORD_TAB_IN_CODIGO  (+) = 218
         AND  ORI.ORD_SEQ_IN_CODIGO  (+) = X.SEQ
         AND  ORI.ORD_IN_CODIGO      (+) = X.ORD
         AND  ORI.ORI_BO_TIPOVINCULO (+) = 'F'
         AND  ORI.PED_IN_CODIGO      (+) > 0
         AND  I.ORG_TAB_IN_CODIGO  (+) = ORI.ORG_TAB_IN_CODIGO
         AND  I.ORG_PAD_IN_CODIGO  (+) = ORI.ORG_PAD_IN_CODIGO
         AND  I.ORG_IN_CODIGO      (+) = ORI.ORG_IN_CODIGO
         AND  I.ORG_TAU_ST_CODIGO  (+) = ORI.ORG_TAU_ST_CODIGO
         AND  I.SER_ST_CODIGO      (+) = ORI.PED_SER_ST_CODIGO
         AND  I.PED_IN_CODIGO      (+) = ORI.PED_IN_CODIGO
         AND  I.ITP_IN_SEQUENCIA   (+) = ORI.ITP_IN_SEQUENCIA) Y
WHERE  (Y.PED IS NOT NULL AND Y.PRO_ITEM = Y.PRO)
    OR (Y.PED IS NULL AND Y.PAI IS NULL)
/
