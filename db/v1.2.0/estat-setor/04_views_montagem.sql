CREATE OR REPLACE VIEW MEGA.CCS_VW_ESTAT_MON_APT AS
/*--------------------------------------------------------------------------
  [2026-12-01 - RONALDO FAJAN] Estatisticas por Setor > Montagem: apontamentos de quantidade nos
  CTs MONTAGEM (1020101) e MONTAGEM REPRESENTATIVO (10201), um por linha (pedido do usuario:
  "apenas os apontamentos do CT Montagem e Montagem Representativo"). Mesma conta da Injecao:
  ciclos = quantidade / fator (TMP_RE_FATOREXEC) da operacao apontada, so fator > 1.
  [2026-12-02 - RONALDO FAJAN] filtro da OPERACAO 103 (MONTAGEM) alem do CT (pedido do usuario): entravam
  op. 102 apontada no CT 1020101 (Montagem) e op. 103 apontada na Injetora 101 (Injecao).
--------------------------------------------------------------------------*/
SELECT X.ORG, X.SEQ, X.ORD, X.PLF, X.MAQ, X.DT, TRUNC(X.DT) DIA, X.QTD, X.FAT, X.QTD / X.FAT CIC
FROM  (SELECT AP.ORG_IN_CODIGO      ORG,
              AP.ORD_SEQ_IN_CODIGO  SEQ,
              AP.ORD_IN_CODIGO      ORD,
              AP.PLF_IN_SQOPERACAO  PLF,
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
       FROM   MEGA.PRO_APONTAORDEM AP
       WHERE  AP.FIL_IN_CODIGO           = 900
         AND  NVL(AP.APO_RE_QUANTIDADE,0) > 0
         AND  AP.MAQ_TAB_IN_CODIGO       = 207
         AND  AP.MAQ_PAD_IN_CODIGO       = 1
         AND  AP.MAQ_IN_CODIGO          IN (10201, 1020101)) X
WHERE  X.FAT > 1
  AND  X.OPR = 103   --[2026-12-02 - RONALDO FAJAN] so a operacao do setor (MONTAGEM): o CT sozinho trazia apontamento de outra operacao
/

CREATE OR REPLACE VIEW MEGA.CCS_VW_ESTAT_MON_OPER AS
/*--------------------------------------------------------------------------
  [2026-12-01 - RONALDO FAJAN] Estatisticas por Setor > Montagem: operacoes de montagem (op. 103 no
  setor 102, CT atual fora do representativo 10201) programadas pelo PCP. Mesma regra da
  MEGA.CCS_VW_PCP_OPERACAO_CICLO (Data PCP = ultima troca com destino = CT atual), mas IGNORANDO a
  reprogramacao automatica da fila (TCT_ST_ORIGEM = 'REPROG_FILA'): a sobra que a fila empurra para o
  dia seguinte mantem a Data PCP original para o KPI de atraso (mesma regra da CCS_PCK_SEQ_FILA).
  v2: troca agregada no FROM, como a view base (a v1, com subconsulta correlacionada da Data PCP,
  travava o plano quando juntada a media por CT). Colunas iguais as da CCS_VW_ESTAT_INJ_OPER.
--------------------------------------------------------------------------*/
SELECT V.ORG, V.FIL, V.SEQ, V.ORD, V.PLF, V.SIT, V.SIT_OPR, V.MAQ, V.MAQ_NOME, V.FAT, V.NEC, V.RQ, V.RF,
       V.DT_PCP, V.ALTERNATIVO, V.DESCRICAO, V.PRIOR_SEQ,
       V.NEC / V.FAT                       CIC_NEC,
       LEAST(V.RQ, V.NEC) / V.FAT          CIC_FEITO,
       CASE WHEN V.SIT = 'EN' OR NVL(V.SIT_OPR,'X') IN ('EN','CA') THEN 0
            ELSE GREATEST(V.NEC - V.RQ - V.RF, 0) / V.FAT END  CIC_SALDO,
       CASE WHEN V.SIT = 'EN' OR NVL(V.SIT_OPR,'X') IN ('EN','CA') THEN 0
            ELSE GREATEST(V.NEC - V.RQ - V.RF, 0) END          PECAS_SALDO,
       R.MEDIA                                                 MEDIA_MAQ,
       CASE WHEN R.MEDIA > 0
            THEN MEGA.CCS_PCK_ESTAT_SETOR.F_DATA_FIM(V.DT_PCP, (V.NEC / V.FAT) / R.MEDIA, 'MON')
            ELSE V.DT_PCP END                                  FIM_PLAN
FROM  (SELECT P.ORG_IN_CODIGO      ORG,
              P.FIL_IN_CODIGO      FIL,
              P.ORD_SEQ_IN_CODIGO  SEQ,
              P.ORD_IN_CODIGO      ORD,
              P.PLF_IN_SQOPERACAO  PLF,
              O.ORD_ST_SITUACAO    SIT,
              P.POD_ST_SITUACAO    SIT_OPR,
              P.MAQ_IN_CODIGO      MAQ,
              M.MAQ_ST_NOME        MAQ_NOME,
              P.TMP_RE_FATOREXEC   FAT,
              NVL(P.POD_RE_QTDENECESSARIA, 0) NEC,
              GREATEST(NVL(P.POD_RE_QTDEREAL, 0),
                       NVL((SELECT SUM(A.APO_RE_QUANTIDADE)
                            FROM   MEGA.PRO_APONTAORDEM A
                            WHERE  A.ORG_IN_CODIGO     = P.ORG_IN_CODIGO
                              AND  A.ORD_SEQ_IN_CODIGO = P.ORD_SEQ_IN_CODIGO
                              AND  A.ORD_IN_CODIGO     = P.ORD_IN_CODIGO
                              AND  A.PLF_IN_SQOPERACAO = P.PLF_IN_SQOPERACAO), 0)) RQ,
              NVL(P.POD_RE_QTDEREFUGADA, 0) RF,
              T.DT_PCP,
              PR.PRO_ST_ALTERNATIVO ALTERNATIVO,
              PR.PRO_ST_DESCRICAO   DESCRICAO,
              (SELECT MAX(E.POD_IN_PRIORIDADE_CRP)
               FROM   MEGA.PRO_PROG_ORDEMCMPESP E
               WHERE  E.ORG_IN_CODIGO     = P.ORG_IN_CODIGO
                 AND  E.FIL_IN_CODIGO     = P.FIL_IN_CODIGO
                 AND  E.ORD_TAB_IN_CODIGO = 218
                 AND  E.ORD_SEQ_IN_CODIGO = P.ORD_SEQ_IN_CODIGO
                 AND  E.ORD_IN_CODIGO     = P.ORD_IN_CODIGO
                 AND  E.PLF_IN_SQOPERACAO = P.PLF_IN_SQOPERACAO
                 AND  E.MAQ_IN_CODIGO     = P.MAQ_IN_CODIGO) PRIOR_SEQ
       FROM  (SELECT TC.ORG_IN_CODIGO, TC.ORD_SEQ_IN_CODIGO, TC.ORD_IN_CODIGO, TC.PLF_IN_SQOPERACAO,
                     TC.UNI_ST_UNIDADE, TC.MAQ_IN_CODIGO_DES,
                     TRUNC(MAX(TC.TCT_DT_PREVISTA_PCP) KEEP (DENSE_RANK LAST ORDER BY TC.TCT_IN_ID)) DT_PCP
              FROM   MEGA.CCS_TB_PROG_ORDEM_TROCA_CT TC
              WHERE  NVL(TC.TCT_ST_ORIGEM, 'X') <> 'REPROG_FILA'
              GROUP BY TC.ORG_IN_CODIGO, TC.ORD_SEQ_IN_CODIGO, TC.ORD_IN_CODIGO, TC.PLF_IN_SQOPERACAO,
                       TC.UNI_ST_UNIDADE, TC.MAQ_IN_CODIGO_DES) T,
              MEGA.PRO_PROG_ORDEM P,
              MEGA.PRO_ORDENS     O,
              MEGA.PRO_MAQUINA    M,
              MEGA.EST_PRODUTOS   PR
       WHERE  P.ORG_IN_CODIGO      = T.ORG_IN_CODIGO
         AND  P.ORD_SEQ_IN_CODIGO  = T.ORD_SEQ_IN_CODIGO
         AND  P.ORD_IN_CODIGO      = T.ORD_IN_CODIGO
         AND  P.PLF_IN_SQOPERACAO  = T.PLF_IN_SQOPERACAO
         AND  P.UNI_ST_UNIDADE     = T.UNI_ST_UNIDADE
         AND  P.MAQ_IN_CODIGO      = T.MAQ_IN_CODIGO_DES
         AND  P.OPR_IN_CODIGO      = 103
         AND  P.TMP_RE_FATOREXEC   > 1
         AND  P.MAQ_IN_CODIGO NOT IN (10101, 10201)
         AND  O.ORG_IN_CODIGO      = P.ORG_IN_CODIGO
         AND  O.ORD_SEQ_IN_CODIGO  = P.ORD_SEQ_IN_CODIGO
         AND  O.ORD_IN_CODIGO      = P.ORD_IN_CODIGO
         AND  O.ORD_ST_SITUACAO   <> 'CA'
         AND  M.MAQ_TAB_IN_CODIGO  = P.MAQ_TAB_IN_CODIGO
         AND  M.MAQ_PAD_IN_CODIGO  = P.MAQ_PAD_IN_CODIGO
         AND  M.MAQ_IN_CODIGO      = P.MAQ_IN_CODIGO
         AND  M.CEL_IN_CODIGO      = 102
         AND  PR.PRO_TAB_IN_CODIGO = O.PRO_TAB_IN_CODIGO
         AND  PR.PRO_PAD_IN_CODIGO = O.PRO_PAD_IN_CODIGO
         AND  PR.PRO_IN_CODIGO     = O.PRO_IN_CODIGO) V,
      (SELECT A.MAQ, SUM(A.CIC) / COUNT(DISTINCT A.DIA) MEDIA
       FROM   MEGA.CCS_VW_ESTAT_MON_APT A
       WHERE  A.DT >= TRUNC(SYSDATE) - 30
         AND  A.DT <  TRUNC(SYSDATE)
       GROUP BY A.MAQ) R
WHERE  R.MAQ (+) = V.MAQ
/

-- [2026-12-01] as uniões por setor (CCS_VW_ESTAT_SETOR_APT / _SETOR_OPER) foram para 05_views_metalizacao.sql (INJ + MON + MET)
