CREATE OR REPLACE VIEW MEGA.CCS_VW_META_APT AS
/*--------------------------------------------------------------------------
  [2026-12-02 - RONALDO FAJAN] Metas de producao: realizado em CICLOS por setor, um apontamento por linha.
  Quem usa filtra DT (data/hora do apontamento) - o dia da meta e o dia do apontamento.
  v3 (02/12, pedido do usuario): a INJECAO sai em dois setores - IFB (Injecao FB) e IMB (Injecao MB, CCS_TB_INJ_GRUPO).
  v2 (02/12, pedido do usuario): a INJECAO passa a ser medida no APONTAMENTO DA INJETORA (antes: pesagem
  da injecao 20201/op. 204). Cada setor = CT + OPERACAO do setor (a v1 herdava as views da Estatisticas por
  Setor, que filtram so o CT: entravam op. 102 apontada no 1020101 e op. 103 apontada na Injetora 101).
    INJ: injetoras = CT da celula 101 com MAQ_BO_CICLOS = 'S', op. 102 (INJECAO); MAQ = a propria injetora.
    MON: CTs 10201 (MONTAGEM REPRESENTATIVO) e 1020101 (MONTAGEM), op. 103 (MONTAGEM).
    MET: CT 10203 (METALIZACAO), op. 107.
    DES: CT 10206 (DESGALHO), op. 105.
  Ciclos = pecas / fator (TMP_RE_FATOREXEC) da operacao apontada; no DESGALHO o fator proprio quase sempre e 1,
  entao usa o fator da MONTAGEM (op. 103) da ordem. Fator <= 1 fica fora (sem conversao confiavel).
  [2026-12-02 - RONALDO FAJAN] v4: MOLDE FAMILIA na injecao (decisao do usuario: ciclos da MAQUINA contados uma vez):
  apontamento em grupo (MEGA.CCS_TB_INJ_APT_FAMILIA, N ordens na mesma injecao) = pecas / fator / N.
--------------------------------------------------------------------------*/
SELECT X.SETOR, X.ORG, X.SEQ, X.ORD, X.MAQ, X.DT, X.QTD,
       X.QTD / X.FAT / NVL((SELECT F.FAM_IN_N FROM MEGA.CCS_TB_INJ_APT_FAMILIA F WHERE F.APO_IN_SEQUENCIA = X.SQ), 1) CIC
FROM  (SELECT CASE WHEN PP.OPR_IN_CODIGO = 102
                   --[2026-12-02] Injecao MB = injetoras do grupo MB (CCS_TB_INJ_GRUPO: 201 e 202); as demais = Injecao FB
                   THEN CASE WHEN AP.MAQ_IN_CODIGO IN (SELECT G.MAQ_IN_CODIGO FROM MEGA.CCS_TB_INJ_GRUPO G WHERE G.GRU_ST_GRUPO = 'MB')
                             THEN 'IMB' ELSE 'IFB' END
                   WHEN PP.OPR_IN_CODIGO = 103 THEN 'MON'
                   WHEN PP.OPR_IN_CODIGO = 107 THEN 'MET'
                   WHEN PP.OPR_IN_CODIGO = 105 THEN 'DES' END SETOR,
              AP.ORG_IN_CODIGO      ORG,
              AP.ORD_SEQ_IN_CODIGO  SEQ,
              AP.ORD_IN_CODIGO      ORD,
              AP.APO_IN_SEQUENCIA   SQ,
              AP.MAQ_IN_CODIGO      MAQ,
              AP.APO_DT_APONTAMENTO DT,
              AP.APO_RE_QUANTIDADE  QTD,
              CASE WHEN PP.OPR_IN_CODIGO = 105 THEN
                        (SELECT MAX(M.TMP_RE_FATOREXEC)
                         FROM   MEGA.PRO_PROG_ORDEM M
                         WHERE  M.ORG_IN_CODIGO     = AP.ORG_IN_CODIGO
                           AND  M.ORD_TAB_IN_CODIGO = 218
                           AND  M.ORD_SEQ_IN_CODIGO = AP.ORD_SEQ_IN_CODIGO
                           AND  M.ORD_IN_CODIGO     = AP.ORD_IN_CODIGO
                           AND  M.OPR_IN_CODIGO     = 103)
                   ELSE PP.TMP_RE_FATOREXEC END FAT
       FROM   MEGA.PRO_APONTAORDEM   AP,
              MEGA.PRO_PROG_ORDEM    PP,
              MEGA.PRO_MAQUINA       MQ,
              MEGA.PRO_MAQUINACMPESP MC
       WHERE  AP.FIL_IN_CODIGO            = 900
         AND  NVL(AP.APO_RE_QUANTIDADE,0) > 0
         AND  AP.MAQ_TAB_IN_CODIGO        = 207
         AND  AP.MAQ_PAD_IN_CODIGO        = 1
         AND  PP.ORG_IN_CODIGO            = AP.ORG_IN_CODIGO
         AND  PP.ORD_SEQ_IN_CODIGO        = AP.ORD_SEQ_IN_CODIGO
         AND  PP.ORD_IN_CODIGO            = AP.ORD_IN_CODIGO
         AND  PP.PLF_IN_SQOPERACAO        = AP.PLF_IN_SQOPERACAO
         AND  MQ.MAQ_TAB_IN_CODIGO        = AP.MAQ_TAB_IN_CODIGO
         AND  MQ.MAQ_PAD_IN_CODIGO        = AP.MAQ_PAD_IN_CODIGO
         AND  MQ.MAQ_IN_CODIGO            = AP.MAQ_IN_CODIGO
         AND  MC.MAQ_TAB_IN_CODIGO (+)    = MQ.MAQ_TAB_IN_CODIGO
         AND  MC.MAQ_PAD_IN_CODIGO (+)    = MQ.MAQ_PAD_IN_CODIGO
         AND  MC.MAQ_IN_CODIGO     (+)    = MQ.MAQ_IN_CODIGO
         AND (   (PP.OPR_IN_CODIGO = 102 AND MQ.CEL_IN_CODIGO = 101 AND MC.MAQ_BO_CICLOS = 'S')
              OR (PP.OPR_IN_CODIGO = 103 AND AP.MAQ_IN_CODIGO IN (10201, 1020101))
              OR (PP.OPR_IN_CODIGO = 107 AND AP.MAQ_IN_CODIGO = 10203)
              OR (PP.OPR_IN_CODIGO = 105 AND AP.MAQ_IN_CODIGO = 10206))) X
WHERE  X.FAT > 1
/
