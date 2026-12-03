CREATE OR REPLACE VIEW MEGA.CCS_VW_ESTAT_INJ_APT AS
/*--------------------------------------------------------------------------
  [2026-12-01 - RONALDO FAJAN] Estatisticas por Setor > Injecao: apontamentos de quantidade
  do setor Injecao (CEL 101), um por linha. Mesma regra do realizado do painel Acompanhamento
  Producao e da aba Ordens Apontadas: so CT com ciclos (MAQ_BO_CICLOS = 'S') e fator > 1;
  ciclos (injetadas) = quantidade / fator (TMP_RE_FATOREXEC) da operacao apontada.
  Quem usa filtra DT (data/hora do apontamento).
  [2026-12-02 - RONALDO FAJAN] filtro da OPERACAO 102 (INJECAO) alem do CT (pedido do usuario): entravam
  op. 102 apontada no CT 1020101 (Montagem) e op. 103 apontada na Injetora 101 (Injecao).
  [2026-12-02 - RONALDO FAJAN] MOLDE FAMILIA (decisao do usuario: ciclos da MAQUINA contados uma vez): apontamento em
  grupo (MEGA.CCS_TB_INJ_APT_FAMILIA, N ordens na mesma injecao) = pecas / fator / N.
--------------------------------------------------------------------------*/
SELECT X.ORG, X.SEQ, X.ORD, X.PLF, X.MAQ, X.DT, TRUNC(X.DT) DIA, X.QTD, X.FAT,
       X.QTD / X.FAT / NVL((SELECT F.FAM_IN_N FROM MEGA.CCS_TB_INJ_APT_FAMILIA F WHERE F.APO_IN_SEQUENCIA = X.SQ), 1) CIC
FROM  (SELECT AP.ORG_IN_CODIGO      ORG,
              AP.ORD_SEQ_IN_CODIGO  SEQ,
              AP.ORD_IN_CODIGO      ORD,
              AP.PLF_IN_SQOPERACAO  PLF,
              AP.APO_IN_SEQUENCIA   SQ,
              AP.MAQ_IN_CODIGO      MAQ,
              AP.APO_DT_APONTAMENTO DT,
              AP.APO_RE_QUANTIDADE  QTD,
              (SELECT MAX(PO.TMP_RE_FATOREXEC)
               FROM   MEGA.PRO_PROG_ORDEM PO
               WHERE  PO.ORG_IN_CODIGO     = AP.ORG_IN_CODIGO
                 AND  PO.ORD_SEQ_IN_CODIGO = AP.ORD_SEQ_IN_CODIGO
                 AND  PO.ORD_IN_CODIGO     = AP.ORD_IN_CODIGO
                 AND  PO.PLF_IN_SQOPERACAO = AP.PLF_IN_SQOPERACAO) FAT,
              (SELECT MAX(PO.OPR_IN_CODIGO)
               FROM   MEGA.PRO_PROG_ORDEM PO
               WHERE  PO.ORG_IN_CODIGO     = AP.ORG_IN_CODIGO
                 AND  PO.ORD_SEQ_IN_CODIGO = AP.ORD_SEQ_IN_CODIGO
                 AND  PO.ORD_IN_CODIGO     = AP.ORD_IN_CODIGO
                 AND  PO.PLF_IN_SQOPERACAO = AP.PLF_IN_SQOPERACAO) OPR
       FROM   MEGA.PRO_APONTAORDEM   AP,
              MEGA.PRO_MAQUINA       M,
              MEGA.PRO_MAQUINACMPESP C
       WHERE  AP.FIL_IN_CODIGO           = 900
         AND  NVL(AP.APO_RE_QUANTIDADE,0) > 0
         AND  M.MAQ_TAB_IN_CODIGO        = AP.MAQ_TAB_IN_CODIGO
         AND  M.MAQ_PAD_IN_CODIGO        = AP.MAQ_PAD_IN_CODIGO
         AND  M.MAQ_IN_CODIGO            = AP.MAQ_IN_CODIGO
         AND  M.CEL_IN_CODIGO            = 101
         AND  C.MAQ_TAB_IN_CODIGO        = M.MAQ_TAB_IN_CODIGO
         AND  C.MAQ_PAD_IN_CODIGO        = M.MAQ_PAD_IN_CODIGO
         AND  C.MAQ_IN_CODIGO            = M.MAQ_IN_CODIGO
         AND  C.MAQ_BO_CICLOS            = 'S') X
WHERE  X.FAT > 1
  AND  X.OPR = 102   --[2026-12-02 - RONALDO FAJAN] so a operacao do setor (INJECAO): o CT sozinho trazia apontamento de outra operacao
/

CREATE OR REPLACE VIEW MEGA.CCS_VW_ESTAT_INJ_OPER AS
/*--------------------------------------------------------------------------
  [2026-12-01 - RONALDO FAJAN] Estatisticas por Setor > Injecao: operacoes de injecao
  (op. 102 com CT atual no setor Injecao) programadas pelo PCP, pela regra unica da
  MEGA.CCS_VW_PCP_OPERACAO_CICLO (Data Prevista PCP = ultima troca com destino = CT atual;
  devolvida ao 10101 nao conta). So fator > 1 (ciclo configurado).
    CIC_NEC   = necessario / fator
    CIC_FEITO = real (maior entre POD real e soma dos apontamentos), limitado ao necessario / fator
    CIC_SALDO = (necessario - real - refugo) / fator; 0 se a ordem ou a operacao estiver encerrada
  [2026-12-02 - RONALDO FAJAN] MOLDE FAMILIA (decisao do usuario): operacao em grupo (MEGA.CCS_TB_INJ_OPER_FAMILIA,
  N ordens na mesma injecao) divide os ciclos por N (FAT_CIC = fator x N); FAT e PECAS seguem os da ordem.
--------------------------------------------------------------------------*/
SELECT V.ORG_IN_CODIGO      ORG,
       V.FIL_IN_CODIGO      FIL,
       V.ORD_SEQ_IN_CODIGO  SEQ,
       V.ORD_IN_CODIGO      ORD,
       V.PLF_IN_SQOPERACAO  PLF,
       V.SIT,
       V.SIT_OPR,
       V.MAQ,
       M.MAQ_ST_NOME        MAQ_NOME,
       V.FAT,
       V.NEC,
       V.RQ,
       V.RF,
       TRUNC(V.DT_PCP)      DT_PCP,
       P.PRO_ST_ALTERNATIVO ALTERNATIVO,
       P.PRO_ST_DESCRICAO   DESCRICAO,
       (SELECT MAX(E.POD_IN_PRIORIDADE_CRP)
        FROM   MEGA.PRO_PROG_ORDEMCMPESP E
        WHERE  E.ORG_IN_CODIGO     = V.ORG_IN_CODIGO
          AND  E.FIL_IN_CODIGO     = V.FIL_IN_CODIGO
          AND  E.ORD_TAB_IN_CODIGO = 218
          AND  E.ORD_SEQ_IN_CODIGO = V.ORD_SEQ_IN_CODIGO
          AND  E.ORD_IN_CODIGO     = V.ORD_IN_CODIGO
          AND  E.PLF_IN_SQOPERACAO = V.PLF_IN_SQOPERACAO
          AND  E.MAQ_IN_CODIGO     = V.MAQ) PRIOR_SEQ,
       V.NEC / (V.FAT * NVL(FN.FAM_IN_N, 1))                   CIC_NEC,
       LEAST(V.RQ, V.NEC) / (V.FAT * NVL(FN.FAM_IN_N, 1))      CIC_FEITO,
       CASE WHEN V.SIT = 'EN' OR NVL(V.SIT_OPR,'X') IN ('EN','CA') THEN 0
            ELSE GREATEST(V.NEC - V.RQ - V.RF, 0) / (V.FAT * NVL(FN.FAM_IN_N, 1)) END  CIC_SALDO,
       CASE WHEN V.SIT = 'EN' OR NVL(V.SIT_OPR,'X') IN ('EN','CA') THEN 0
            ELSE GREATEST(V.NEC - V.RQ - V.RF, 0) END          PECAS_SALDO,
       -- [2026-12-01] media da injetora (30 dias) e fim planejado = Data PCP + dias necessarios
       R.MEDIA                                                 MEDIA_MAQ,
       CASE WHEN R.MEDIA > 0
            THEN MEGA.CCS_PCK_ESTAT_SETOR.F_DATA_FIM(TRUNC(V.DT_PCP), (V.NEC / V.FAT) / R.MEDIA)
            ELSE TRUNC(V.DT_PCP) END                           FIM_PLAN
FROM   MEGA.CCS_VW_PCP_OPERACAO_CICLO V,
       -- [2026-12-03] juncao externa simples (a subconsulta em volta da view de base impedia o merge: a grade Por ordem passou de 90 s)
       MEGA.CCS_TB_INJ_OPER_FAMILIA   FN,
       (SELECT A.MAQ, SUM(A.CIC) / COUNT(DISTINCT A.DIA) MEDIA
        FROM   MEGA.CCS_VW_ESTAT_INJ_APT A
        WHERE  A.DT >= TRUNC(SYSDATE) - 30
          AND  A.DT <  TRUNC(SYSDATE)
        GROUP BY A.MAQ) R,
       MEGA.PRO_ORDENS                O,
       MEGA.EST_PRODUTOS              P,
       MEGA.PRO_MAQUINA               M
WHERE  V.OPR                = 102
  AND  V.FAT                > 1
  AND  O.ORG_IN_CODIGO      = V.ORG_IN_CODIGO
  AND  O.FIL_IN_CODIGO      = V.FIL_IN_CODIGO
  AND  O.ORD_TAB_IN_CODIGO  = 218
  AND  O.ORD_SEQ_IN_CODIGO  = V.ORD_SEQ_IN_CODIGO
  AND  O.ORD_IN_CODIGO      = V.ORD_IN_CODIGO
  AND  P.PRO_TAB_IN_CODIGO  = O.PRO_TAB_IN_CODIGO
  AND  P.PRO_PAD_IN_CODIGO  = O.PRO_PAD_IN_CODIGO
  AND  P.PRO_IN_CODIGO      = O.PRO_IN_CODIGO
  AND  M.MAQ_TAB_IN_CODIGO  = 207
  AND  M.MAQ_PAD_IN_CODIGO  = 1
  AND  M.MAQ_IN_CODIGO      = V.MAQ
  AND  R.MAQ (+)            = V.MAQ
  AND  FN.ORD_IN_CODIGO (+)     = V.ORD_IN_CODIGO
  AND  FN.PLF_IN_SQOPERACAO (+) = V.PLF_IN_SQOPERACAO
  AND  FN.ORG_IN_CODIGO (+)     = V.ORG_IN_CODIGO
  AND  FN.ORD_SEQ_IN_CODIGO (+) = V.ORD_SEQ_IN_CODIGO
/

CREATE OR REPLACE VIEW MEGA.CCS_VW_ESTAT_INJ_APT_PCP AS
/*--------------------------------------------------------------------------
  [2026-12-01 - RONALDO FAJAN] Apontamentos da Injecao (CCS_VW_ESTAT_INJ_APT) com a Data Prevista
  PCP e o fim planejado da operacao apontada (CCS_VW_ESTAT_INJ_OPER) e a classe do apontamento em
  relacao ao dia em que foi feito - separa o desempenho do dia do que veio de dias anteriores:
    D = do dia         (Data PCP = dia do apontamento)
    E = em andamento   (Data PCP anterior, dia ainda dentro do fim planejado da operacao)
    A = atrasada       (dia depois do fim planejado)
    F = adiantada      (Data PCP posterior)
    S = sem Data PCP   (operacao nunca programada pelo PCP ou devolvida ao representativo)
--------------------------------------------------------------------------*/
SELECT A.*,
       T.DT_PCP,
       T.FIM_PLAN,
       CASE WHEN T.DT_PCP IS NULL     THEN 'S'
            WHEN T.DT_PCP = A.DIA     THEN 'D'
            WHEN T.DT_PCP > A.DIA     THEN 'F'
            WHEN A.DIA <= T.FIM_PLAN  THEN 'E'
            ELSE 'A' END CLASSE
FROM   MEGA.CCS_VW_ESTAT_INJ_APT A,
       (SELECT O.ORG, O.SEQ, O.ORD, O.PLF, MAX(O.DT_PCP) DT_PCP, MAX(O.FIM_PLAN) FIM_PLAN
        FROM   MEGA.CCS_VW_ESTAT_INJ_OPER O
        GROUP BY O.ORG, O.SEQ, O.ORD, O.PLF) T
WHERE  T.ORG (+) = A.ORG
  AND  T.SEQ (+) = A.SEQ
  AND  T.ORD (+) = A.ORD
  AND  T.PLF (+) = A.PLF
/
