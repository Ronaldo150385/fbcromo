CREATE OR REPLACE VIEW MEGA.CCS_VW_ESTAT_MET_APT AS
/*--------------------------------------------------------------------------
  [2026-12-01 - RONALDO FAJAN] Estatisticas por Setor > Metalizacao: apontamentos de quantidade, um por linha.
  Decisao do usuario (01/12): as outras etapas da cadeia (verniz base, verniz top, desmontagem, desgalho...)
  aparecem na grade "Por etapa", em pecas.
  [2026-12-02 - RONALDO FAJAN] filtro da OPERACAO alem do CT (pedido do usuario).
  [2026-12-02 - RONALDO FAJAN] v2 (pedido do usuario): o realizado da Metalizacao passa a ser o apontamento da
  1a PESAGEM (op. 204, CT 20202) das ordens metalizadas, e nao a pesagem da expedicao (op. 205) nem a
  metalizacao (op. 107). Ciclos = pecas / fator da METALIZACAO (op. 107) da ordem (o fator da 204 e 1 em
  cerca de metade das ordens). So ordens com op. 107 (fator > 1).
--------------------------------------------------------------------------*/
SELECT X.ORG, X.SEQ, X.ORD, X.PLF, X.MAQ, X.DT, TRUNC(X.DT) DIA, X.QTD, X.FAT, X.QTD / X.FAT CIC
FROM  (SELECT AP.ORG_IN_CODIGO      ORG,
              AP.ORD_SEQ_IN_CODIGO  SEQ,
              AP.ORD_IN_CODIGO      ORD,
              AP.PLF_IN_SQOPERACAO  PLF,
              AP.MAQ_IN_CODIGO      MAQ,
              AP.APO_DT_APONTAMENTO DT,
              AP.APO_RE_QUANTIDADE  QTD,
              (SELECT MAX(P7.TMP_RE_FATOREXEC)
               FROM   MEGA.PRO_PROG_ORDEM P7
               WHERE  P7.ORG_IN_CODIGO     = AP.ORG_IN_CODIGO
                 AND  P7.ORD_TAB_IN_CODIGO = 218
                 AND  P7.ORD_SEQ_IN_CODIGO = AP.ORD_SEQ_IN_CODIGO
                 AND  P7.ORD_IN_CODIGO     = AP.ORD_IN_CODIGO
                 AND  P7.OPR_IN_CODIGO     = 107) FAT
       FROM   MEGA.PRO_APONTAORDEM AP, MEGA.PRO_PROG_ORDEM PP
       WHERE  AP.FIL_IN_CODIGO            = 900
         AND  NVL(AP.APO_RE_QUANTIDADE,0) > 0
         AND  AP.MAQ_TAB_IN_CODIGO        = 207
         AND  AP.MAQ_PAD_IN_CODIGO        = 1
         AND  AP.MAQ_IN_CODIGO            = 20202
         AND  PP.ORG_IN_CODIGO            = AP.ORG_IN_CODIGO
         AND  PP.ORD_SEQ_IN_CODIGO        = AP.ORD_SEQ_IN_CODIGO
         AND  PP.ORD_IN_CODIGO            = AP.ORD_IN_CODIGO
         AND  PP.PLF_IN_SQOPERACAO        = AP.PLF_IN_SQOPERACAO
         AND  PP.OPR_IN_CODIGO            = 204) X
WHERE  X.FAT > 1
/

CREATE OR REPLACE VIEW MEGA.CCS_VW_ESTAT_MET_OPER AS
/*--------------------------------------------------------------------------
  [2026-12-01 - RONALDO FAJAN] Estatisticas por Setor > Metalizacao: operacoes das ordens ja LIBERADAS pela montagem.
  [2026-12-02 - RONALDO FAJAN] v2: a operacao medida e a 1a PESAGEM (op. 204, CT 20202) da ordem metalizada
  (pedido do usuario); necessario/real/refugo da 204, ciclos pelo fator da METALIZACAO (op. 107).
  LIBERACAO (DT_PCP aqui) = dia em que a MONTAGEM da ordem terminou: decisao do usuario (01/12) - a
  metalizacao nao tem Data PCP propria, o "programado" dela e o que a montagem liberou.
  Montagem terminada = op. 103 encerrada (EN) ou real + refugo >= necessario; dia = ultimo apontamento
  de quantidade da op. 103. Busca por chave (a v1 agregava todos os apontamentos da montagem: 16 s).
  Ordens encerradas ha mais de 400 dias ficam de fora (o filtro da tela e de no maximo 93 dias).
  Colunas iguais as da CCS_VW_ESTAT_INJ_OPER; calendario/media pelo setor 'MET'.
--------------------------------------------------------------------------*/
SELECT V.ORG, V.FIL, V.SEQ, V.ORD, V.PLF, V.SIT, V.SIT_OPR, V.MAQ, V.MAQ_NOME, V.FAT, V.NEC, V.RQ, V.RF,
       V.DT_PCP, V.ALTERNATIVO, V.DESCRICAO, V.PRIOR_SEQ,
       V.NEC / V.FAT                       CIC_NEC,
       LEAST(V.RQ, V.NEC) / V.FAT          CIC_FEITO,
       CASE WHEN V.SIT = 'EN' OR NVL(V.SIT_OPR,'X') IN ('EN','CA') THEN 0
            ELSE GREATEST(V.NEC - GREATEST(V.RQ, V.RQ205) - V.RF, 0) / V.FAT END  CIC_SALDO,
       CASE WHEN V.SIT = 'EN' OR NVL(V.SIT_OPR,'X') IN ('EN','CA') THEN 0
            ELSE GREATEST(V.NEC - GREATEST(V.RQ, V.RQ205) - V.RF, 0) END          PECAS_SALDO,
       R.MEDIA                                                 MEDIA_MAQ,
       CASE WHEN R.MEDIA > 0
            THEN MEGA.CCS_PCK_ESTAT_SETOR.F_DATA_FIM(V.DT_PCP, (V.NEC / V.FAT) / R.MEDIA, 'MET')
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
              P7.TMP_RE_FATOREXEC  FAT,
              NVL(P.POD_RE_QTDENECESSARIA, 0) NEC,
              GREATEST(NVL(P.POD_RE_QTDEREAL, 0),
                       NVL((SELECT SUM(A.APO_RE_QUANTIDADE)
                            FROM   MEGA.PRO_APONTAORDEM A
                            WHERE  A.ORG_IN_CODIGO     = P.ORG_IN_CODIGO
                              AND  A.ORD_SEQ_IN_CODIGO = P.ORD_SEQ_IN_CODIGO
                              AND  A.ORD_IN_CODIGO     = P.ORD_IN_CODIGO
                              AND  A.PLF_IN_SQOPERACAO = P.PLF_IN_SQOPERACAO), 0)) RQ,
              NVL(P.POD_RE_QTDEREFUGADA, 0) RF,
              --[2026-12-02] ja pesada na expedicao (op. 205) sem passar pela 204: sai do saldo (nao fica pendente para sempre);
              --o REALIZADO continua sendo so a 1a pesagem (CCS_VW_ESTAT_MET_APT)
              NVL((SELECT MAX(P5.POD_RE_QTDEREAL)
                   FROM   MEGA.PRO_PROG_ORDEM P5
                   WHERE  P5.ORG_IN_CODIGO     = P.ORG_IN_CODIGO
                     AND  P5.ORD_TAB_IN_CODIGO = 218
                     AND  P5.ORD_SEQ_IN_CODIGO = P.ORD_SEQ_IN_CODIGO
                     AND  P5.ORD_IN_CODIGO     = P.ORD_IN_CODIGO
                     AND  P5.OPR_IN_CODIGO     = 205), 0) RQ205,
              (SELECT TRUNC(MAX(A.APO_DT_APONTAMENTO))
               FROM   MEGA.PRO_APONTAORDEM A
               WHERE  A.ORG_IN_CODIGO     = P3.ORG_IN_CODIGO
                 AND  A.ORD_SEQ_IN_CODIGO = P3.ORD_SEQ_IN_CODIGO
                 AND  A.ORD_IN_CODIGO     = P3.ORD_IN_CODIGO
                 AND  A.PLF_IN_SQOPERACAO = P3.PLF_IN_SQOPERACAO
                 AND  NVL(A.APO_RE_QUANTIDADE, 0) > 0) DT_PCP,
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
       FROM   MEGA.PRO_PROG_ORDEM P,
              MEGA.PRO_PROG_ORDEM P3,
              MEGA.PRO_PROG_ORDEM P7,
              MEGA.PRO_ORDENS     O,
              MEGA.PRO_MAQUINA    M,
              MEGA.EST_PRODUTOS   PR
       WHERE  P.OPR_IN_CODIGO      = 204
         AND  P.MAQ_IN_CODIGO      = 20202
         AND  P7.ORG_IN_CODIGO     = P.ORG_IN_CODIGO
         AND  P7.FIL_IN_CODIGO     = P.FIL_IN_CODIGO
         AND  P7.ORD_TAB_IN_CODIGO = P.ORD_TAB_IN_CODIGO
         AND  P7.ORD_SEQ_IN_CODIGO = P.ORD_SEQ_IN_CODIGO
         AND  P7.ORD_IN_CODIGO     = P.ORD_IN_CODIGO
         AND  P7.OPR_IN_CODIGO     = 107
         AND  P7.TMP_RE_FATOREXEC  > 1
         AND  P3.ORG_IN_CODIGO     = P.ORG_IN_CODIGO
         AND  P3.FIL_IN_CODIGO     = P.FIL_IN_CODIGO
         AND  P3.ORD_TAB_IN_CODIGO = P.ORD_TAB_IN_CODIGO
         AND  P3.ORD_SEQ_IN_CODIGO = P.ORD_SEQ_IN_CODIGO
         AND  P3.ORD_IN_CODIGO     = P.ORD_IN_CODIGO
         AND  P3.OPR_IN_CODIGO     = 103
         AND  (P3.POD_ST_SITUACAO = 'EN'
               OR NVL(P3.POD_RE_QTDEREAL, 0) + NVL(P3.POD_RE_QTDEREFUGADA, 0) >= NVL(P3.POD_RE_QTDENECESSARIA, 0))
         AND  O.ORG_IN_CODIGO      = P.ORG_IN_CODIGO
         AND  O.ORD_TAB_IN_CODIGO  = P.ORD_TAB_IN_CODIGO
         AND  O.ORD_SEQ_IN_CODIGO  = P.ORD_SEQ_IN_CODIGO
         AND  O.ORD_IN_CODIGO      = P.ORD_IN_CODIGO
         AND  O.ORD_ST_SITUACAO   <> 'CA'
         AND  NVL(O.ORD_DT_ENCERRAMENTO_REAL, SYSDATE) >= TRUNC(SYSDATE) - 400
         AND  M.MAQ_TAB_IN_CODIGO  = P.MAQ_TAB_IN_CODIGO
         AND  M.MAQ_PAD_IN_CODIGO  = P.MAQ_PAD_IN_CODIGO
         AND  M.MAQ_IN_CODIGO      = P.MAQ_IN_CODIGO
         AND  PR.PRO_TAB_IN_CODIGO = O.PRO_TAB_IN_CODIGO
         AND  PR.PRO_PAD_IN_CODIGO = O.PRO_PAD_IN_CODIGO
         AND  PR.PRO_IN_CODIGO     = O.PRO_IN_CODIGO) V,
      (SELECT A.MAQ, SUM(A.CIC) / COUNT(DISTINCT A.DIA) MEDIA
       FROM   MEGA.CCS_VW_ESTAT_MET_APT A
       WHERE  A.DT >= TRUNC(SYSDATE) - 30
         AND  A.DT <  TRUNC(SYSDATE)
       GROUP BY A.MAQ) R
WHERE  R.MAQ (+) = V.MAQ
  AND  V.DT_PCP IS NOT NULL
/

CREATE OR REPLACE VIEW MEGA.CCS_VW_ESTAT_SETOR_APT AS
/*--------------------------------------------------------------------------
  [2026-12-01 - RONALDO FAJAN] Apontamentos por setor (SETOR = 'INJ' injecao / 'MON' montagem /
  'MET' metalizacao) para o MEGA.CCS_PCK_ESTAT_SETOR. Quem usa filtra SETOR.
--------------------------------------------------------------------------*/
SELECT 'INJ' SETOR, A.ORG, A.SEQ, A.ORD, A.PLF, A.MAQ, A.DT, A.DIA, A.QTD, A.FAT, A.CIC FROM MEGA.CCS_VW_ESTAT_INJ_APT A
--[2026-12-02 - RONALDO FAJAN] Injecao FB (IFB) x Injecao MB (IMB, injetoras da CCS_TB_INJ_GRUPO com grupo MB)
UNION ALL
SELECT 'IFB' SETOR, A.ORG, A.SEQ, A.ORD, A.PLF, A.MAQ, A.DT, A.DIA, A.QTD, A.FAT, A.CIC FROM MEGA.CCS_VW_ESTAT_INJ_APT A
WHERE  A.MAQ NOT IN (SELECT G.MAQ_IN_CODIGO FROM MEGA.CCS_TB_INJ_GRUPO G WHERE G.GRU_ST_GRUPO = 'MB')
UNION ALL
SELECT 'IMB' SETOR, A.ORG, A.SEQ, A.ORD, A.PLF, A.MAQ, A.DT, A.DIA, A.QTD, A.FAT, A.CIC FROM MEGA.CCS_VW_ESTAT_INJ_APT A
WHERE  A.MAQ IN (SELECT G.MAQ_IN_CODIGO FROM MEGA.CCS_TB_INJ_GRUPO G WHERE G.GRU_ST_GRUPO = 'MB')
UNION ALL
SELECT 'MON' SETOR, A.ORG, A.SEQ, A.ORD, A.PLF, A.MAQ, A.DT, A.DIA, A.QTD, A.FAT, A.CIC FROM MEGA.CCS_VW_ESTAT_MON_APT A
UNION ALL
SELECT 'MET' SETOR, A.ORG, A.SEQ, A.ORD, A.PLF, A.MAQ, A.DT, A.DIA, A.QTD, A.FAT, A.CIC FROM MEGA.CCS_VW_ESTAT_MET_APT A
/

CREATE OR REPLACE VIEW MEGA.CCS_VW_ESTAT_SETOR_OPER AS
/*--------------------------------------------------------------------------
  [2026-12-01 - RONALDO FAJAN] Operacoes programadas por setor (SETOR = 'INJ' / 'MON' / 'MET') para o
  MEGA.CCS_PCK_ESTAT_SETOR. Quem usa filtra SETOR.
--------------------------------------------------------------------------*/
SELECT 'INJ' SETOR, O.ORG, O.FIL, O.SEQ, O.ORD, O.PLF, O.SIT, O.SIT_OPR, O.MAQ, O.MAQ_NOME, O.FAT, O.NEC, O.RQ, O.RF,
       O.DT_PCP, O.ALTERNATIVO, O.DESCRICAO, O.PRIOR_SEQ, O.CIC_NEC, O.CIC_FEITO, O.CIC_SALDO, O.PECAS_SALDO,
       O.MEDIA_MAQ, O.FIM_PLAN
FROM  (SELECT /*+ NO_MERGE */ * FROM MEGA.CCS_VW_ESTAT_INJ_OPER) O   --[2026-12-03] monta a view antes do filtro (plano estavel)
--[2026-12-02 - RONALDO FAJAN] Injecao FB (IFB, inclui o representativo 10101) x Injecao MB (IMB)
UNION ALL
SELECT 'IFB' SETOR, O.ORG, O.FIL, O.SEQ, O.ORD, O.PLF, O.SIT, O.SIT_OPR, O.MAQ, O.MAQ_NOME, O.FAT, O.NEC, O.RQ, O.RF,
       O.DT_PCP, O.ALTERNATIVO, O.DESCRICAO, O.PRIOR_SEQ, O.CIC_NEC, O.CIC_FEITO, O.CIC_SALDO, O.PECAS_SALDO,
       O.MEDIA_MAQ, O.FIM_PLAN
FROM  (SELECT /*+ NO_MERGE */ * FROM MEGA.CCS_VW_ESTAT_INJ_OPER) O   --[2026-12-03] monta a view antes do filtro (plano estavel)
--[2026-12-03 - RONALDO FAJAN] grupo por subconsulta escalar: o NOT IN desmontava a view e a grade Por ordem passava de 100 s
WHERE  NVL((SELECT MAX(G.GRU_ST_GRUPO) FROM MEGA.CCS_TB_INJ_GRUPO G WHERE G.MAQ_IN_CODIGO = O.MAQ), 'FB') <> 'MB'
UNION ALL
SELECT 'IMB' SETOR, O.ORG, O.FIL, O.SEQ, O.ORD, O.PLF, O.SIT, O.SIT_OPR, O.MAQ, O.MAQ_NOME, O.FAT, O.NEC, O.RQ, O.RF,
       O.DT_PCP, O.ALTERNATIVO, O.DESCRICAO, O.PRIOR_SEQ, O.CIC_NEC, O.CIC_FEITO, O.CIC_SALDO, O.PECAS_SALDO,
       O.MEDIA_MAQ, O.FIM_PLAN
FROM  (SELECT /*+ NO_MERGE */ * FROM MEGA.CCS_VW_ESTAT_INJ_OPER) O   --[2026-12-03] monta a view antes do filtro (plano estavel)
WHERE  NVL((SELECT MAX(G.GRU_ST_GRUPO) FROM MEGA.CCS_TB_INJ_GRUPO G WHERE G.MAQ_IN_CODIGO = O.MAQ), 'FB') = 'MB'
UNION ALL
SELECT 'MON' SETOR, O.ORG, O.FIL, O.SEQ, O.ORD, O.PLF, O.SIT, O.SIT_OPR, O.MAQ, O.MAQ_NOME, O.FAT, O.NEC, O.RQ, O.RF,
       O.DT_PCP, O.ALTERNATIVO, O.DESCRICAO, O.PRIOR_SEQ, O.CIC_NEC, O.CIC_FEITO, O.CIC_SALDO, O.PECAS_SALDO,
       O.MEDIA_MAQ, O.FIM_PLAN
FROM   MEGA.CCS_VW_ESTAT_MON_OPER O
UNION ALL
SELECT 'MET' SETOR, O.ORG, O.FIL, O.SEQ, O.ORD, O.PLF, O.SIT, O.SIT_OPR, O.MAQ, O.MAQ_NOME, O.FAT, O.NEC, O.RQ, O.RF,
       O.DT_PCP, O.ALTERNATIVO, O.DESCRICAO, O.PRIOR_SEQ, O.CIC_NEC, O.CIC_FEITO, O.CIC_SALDO, O.PECAS_SALDO,
       O.MEDIA_MAQ, O.FIM_PLAN
FROM   MEGA.CCS_VW_ESTAT_MET_OPER O
/
