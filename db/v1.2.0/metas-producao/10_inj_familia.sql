/*--------------------------------------------------------------------------
  [2026-12-02 - RONALDO FAJAN] Injecao: MOLDE FAMILIA / injecao repartida entre ordens (decisao do usuario: contar
  os ciclos da MAQUINA uma vez so, na Estatisticas por Setor e na Metas da Injecao).
  Achado em 02/12: a Injetora 05 apontou as ordens 114045 (ENFEITE EM V DIREITO) e 114047 (ENFEITE EM V ESQUERDO)
  sempre juntas, no mesmo minuto e com os mesmos ciclos: uma injecao, duas ordens. Somava 2.851 ciclos onde a
  maquina fez ~1.426. Tambem acontece com ordens irmas do mesmo item (ex.: 108385/87/89/91 PINGENTE).
  O Mega nao guarda o molde na ordem, entao a identificacao e pelo apontamento:
    mesma injetora, ordens de PRODUTOS DIFERENTES, apontadas com ate 3 minutos de diferenca e ciclos parecidos (+-10%),
    e o PAR se repete (pelo menos 2 apontamentos juntos em 120 dias)
    => uma injecao so; N = quantidade de ordens do grupo; ciclos da maquina = pecas / fator / N.
  A 1a carga (sem as duas travas) achou 1.200 apontamentos "em grupo": a maioria era coincidencia (corridas seguidas
  apontadas juntas no fim do turno) ou a mesma corrida do MESMO produto repartida entre ordens (ai a maquina fez a
  soma: nao pode dividir). Os pares que se repetem sao moldes familia de verdade: Inj. 06 99198/99200 (Enfeite em V
  direito/esquerdo, 25 vezes), Inj. 09 59388-59394 (Suporte de placa solar 01-04), Inj. 05 114045/114047, Inj. 03.
  CCS_TB_INJ_APT_FAMILIA  = por apontamento (realizado): so os apontamentos em grupo (N > 1).
  CCS_TB_INJ_OPER_FAMILIA = por operacao (necessario/saldo): N da operacao quando pelo menos metade das pecas dela
                            foi apontada em grupo (uma coincidencia isolada nao corta o saldo de ordem normal).
  Atualizadas por MEGA.CCS_P_INJ_FAMILIA_ATUALIZA (job CCS_JOB_META_PRODUCAO, 1 dia para tras, a cada minuto).
--------------------------------------------------------------------------*/
CREATE TABLE MEGA.CCS_TB_INJ_APT_FAMILIA (
  APO_IN_SEQUENCIA   NUMBER       NOT NULL,
  ORG_IN_CODIGO      NUMBER       NOT NULL,
  ORD_SEQ_IN_CODIGO  NUMBER       NOT NULL,
  ORD_IN_CODIGO      NUMBER       NOT NULL,
  PLF_IN_SQOPERACAO  NUMBER       NOT NULL,
  MAQ_IN_CODIGO      NUMBER       NOT NULL,
  APO_DT_APONTAMENTO DATE         NOT NULL,
  APO_RE_QUANTIDADE  NUMBER       NOT NULL,
  FAM_IN_N           NUMBER       NOT NULL,
  FAM_DT_CALC        DATE         DEFAULT SYSDATE NOT NULL,
  CONSTRAINT CCS_PK_INJ_APT_FAMILIA PRIMARY KEY (APO_IN_SEQUENCIA)
)
/
CREATE INDEX MEGA.CCS_IX_INJ_APT_FAMILIA_DT ON MEGA.CCS_TB_INJ_APT_FAMILIA (APO_DT_APONTAMENTO)
/
CREATE TABLE MEGA.CCS_TB_INJ_OPER_FAMILIA (
  ORG_IN_CODIGO      NUMBER       NOT NULL,
  ORD_SEQ_IN_CODIGO  NUMBER       NOT NULL,
  ORD_IN_CODIGO      NUMBER       NOT NULL,
  PLF_IN_SQOPERACAO  NUMBER       NOT NULL,
  FAM_IN_N           NUMBER       NOT NULL,
  FAM_RE_QTD_GRUPO   NUMBER,
  FAM_RE_QTD_TOTAL   NUMBER,
  FAM_DT_CALC        DATE         DEFAULT SYSDATE NOT NULL,
  CONSTRAINT CCS_PK_INJ_OPER_FAMILIA PRIMARY KEY (ORD_IN_CODIGO, PLF_IN_SQOPERACAO, ORG_IN_CODIGO, ORD_SEQ_IN_CODIGO)
)
/
CREATE OR REPLACE PROCEDURE MEGA.CCS_P_INJ_FAMILIA_ATUALIZA(pDIAS NUMBER DEFAULT 1, pFIM DATE DEFAULT NULL) IS
/*--------------------------------------------------------------------------
  [2026-12-02 - RONALDO FAJAN] Recalcula os grupos de injecao (molde familia) dos apontamentos da janela
  [pFIM - pDIAS, pFIM) (pFIM vazio = agora) e o N das operacoes apontadas nela. Ver 10_inj_familia.sql.
--------------------------------------------------------------------------*/
  cHIST CONSTANT NUMBER := 120;   --dias para contar a repeticao do par
  vFIM DATE := NVL(pFIM, SYSDATE + 1 / 1440);
  vINI DATE := NVL(pFIM, SYSDATE + 1 / 1440) - pDIAS;
BEGIN
  DELETE FROM MEGA.CCS_TB_INJ_APT_FAMILIA F
   WHERE F.APO_DT_APONTAMENTO >= vINI
     AND F.APO_DT_APONTAMENTO <  vFIM;

  INSERT INTO MEGA.CCS_TB_INJ_APT_FAMILIA
        (APO_IN_SEQUENCIA, ORG_IN_CODIGO, ORD_SEQ_IN_CODIGO, ORD_IN_CODIGO, PLF_IN_SQOPERACAO, MAQ_IN_CODIGO,
         APO_DT_APONTAMENTO, APO_RE_QUANTIDADE, FAM_IN_N, FAM_DT_CALC)
  WITH B AS (
    SELECT /*+ MATERIALIZE */ AP.APO_IN_SEQUENCIA SQ, AP.ORG_IN_CODIGO ORG, AP.ORD_SEQ_IN_CODIGO SEQ,
           AP.ORD_IN_CODIGO ORD, AP.PLF_IN_SQOPERACAO PLF, AP.MAQ_IN_CODIGO MAQ, AP.APO_DT_APONTAMENTO DT,
           AP.APO_RE_QUANTIDADE QTD, AP.APO_RE_QUANTIDADE / PP.TMP_RE_FATOREXEC CIC, O.PRO_IN_CODIGO PRO
    FROM   MEGA.PRO_APONTAORDEM   AP,
           MEGA.PRO_PROG_ORDEM    PP,
           MEGA.PRO_ORDENS        O,
           MEGA.PRO_MAQUINA       MQ,
           MEGA.PRO_MAQUINACMPESP MC
    WHERE  AP.APO_DT_APONTAMENTO      >= LEAST(vINI, vFIM - cHIST) - 3 / 1440
      AND  O.ORG_IN_CODIGO             = AP.ORG_IN_CODIGO
      AND  O.ORD_SEQ_IN_CODIGO         = AP.ORD_SEQ_IN_CODIGO
      AND  O.ORD_IN_CODIGO             = AP.ORD_IN_CODIGO
      AND  AP.APO_DT_APONTAMENTO      <  vFIM + 3 / 1440
      AND  AP.FIL_IN_CODIGO            = 900
      AND  NVL(AP.APO_RE_QUANTIDADE,0) > 0
      AND  AP.MAQ_TAB_IN_CODIGO        = 207
      AND  AP.MAQ_PAD_IN_CODIGO        = 1
      AND  PP.ORG_IN_CODIGO            = AP.ORG_IN_CODIGO
      AND  PP.ORD_SEQ_IN_CODIGO        = AP.ORD_SEQ_IN_CODIGO
      AND  PP.ORD_IN_CODIGO            = AP.ORD_IN_CODIGO
      AND  PP.PLF_IN_SQOPERACAO        = AP.PLF_IN_SQOPERACAO
      AND  PP.OPR_IN_CODIGO            = 102
      AND  PP.TMP_RE_FATOREXEC         > 1
      AND  MQ.MAQ_TAB_IN_CODIGO        = AP.MAQ_TAB_IN_CODIGO
      AND  MQ.MAQ_PAD_IN_CODIGO        = AP.MAQ_PAD_IN_CODIGO
      AND  MQ.MAQ_IN_CODIGO            = AP.MAQ_IN_CODIGO
      AND  MQ.CEL_IN_CODIGO            = 101
      AND  MC.MAQ_TAB_IN_CODIGO        = MQ.MAQ_TAB_IN_CODIGO
      AND  MC.MAQ_PAD_IN_CODIGO        = MQ.MAQ_PAD_IN_CODIGO
      AND  MC.MAQ_IN_CODIGO            = MQ.MAQ_IN_CODIGO
      AND  MC.MAQ_BO_CICLOS            = 'S'
  ),
  --apontamento + ordem parceira (outro produto, mesma injetora, ate 3 min, ciclos +-10%)
  P AS (
    SELECT /*+ MATERIALIZE */ A.SQ, A.ORG, A.SEQ, A.ORD, A.PLF, A.MAQ, A.DT, A.QTD, G.ORD GORD
    FROM   B A, B G
    WHERE  G.MAQ  = A.MAQ
      AND  G.ORD <> A.ORD
      AND  G.PRO <> A.PRO
      AND  G.DT BETWEEN A.DT - 3 / 1440 AND A.DT + 3 / 1440
      AND  G.CIC BETWEEN A.CIC * 0.9 AND A.CIC * 1.1
  ),
  --par que se repete (2 ou mais apontamentos juntos): molde familia
  R AS (
    SELECT P.ORD, P.GORD FROM P GROUP BY P.ORD, P.GORD HAVING COUNT(DISTINCT P.SQ) >= 2
  )
  SELECT P.SQ, P.ORG, P.SEQ, P.ORD, P.PLF, P.MAQ, P.DT, P.QTD, 1 + COUNT(DISTINCT P.GORD), SYSDATE
  FROM   P, R
  WHERE  P.DT  >= vINI
    AND  P.DT  <  vFIM
    AND  R.ORD  = P.ORD
    AND  R.GORD = P.GORD
  GROUP BY P.SQ, P.ORG, P.SEQ, P.ORD, P.PLF, P.MAQ, P.DT, P.QTD;

  --N da operacao: so quando pelo menos metade das pecas apontadas nela foi em grupo
  MERGE INTO MEGA.CCS_TB_INJ_OPER_FAMILIA T
  USING (SELECT K.ORG, K.SEQ, K.ORD, K.PLF, K.NMAX, K.QGRUPO,
                (SELECT NVL(SUM(AP.APO_RE_QUANTIDADE), 0)
                 FROM   MEGA.PRO_APONTAORDEM AP
                 WHERE  AP.ORD_IN_CODIGO     = K.ORD
                   AND  AP.ORG_IN_CODIGO     = K.ORG
                   AND  AP.ORD_SEQ_IN_CODIGO = K.SEQ
                   AND  AP.PLF_IN_SQOPERACAO = K.PLF
                   AND  AP.FIL_IN_CODIGO     = 900
                   AND  NVL(AP.APO_RE_QUANTIDADE, 0) > 0) QTOTAL
         FROM  (SELECT F.ORG_IN_CODIGO ORG, F.ORD_SEQ_IN_CODIGO SEQ, F.ORD_IN_CODIGO ORD, F.PLF_IN_SQOPERACAO PLF,
                       MAX(F.FAM_IN_N) NMAX, SUM(F.APO_RE_QUANTIDADE) QGRUPO
                FROM   MEGA.CCS_TB_INJ_APT_FAMILIA F
                WHERE  (F.ORD_IN_CODIGO, F.PLF_IN_SQOPERACAO) IN
                       (SELECT X.ORD_IN_CODIGO, X.PLF_IN_SQOPERACAO
                        FROM   MEGA.CCS_TB_INJ_APT_FAMILIA X
                        WHERE  X.APO_DT_APONTAMENTO >= vINI AND X.APO_DT_APONTAMENTO < vFIM)
                GROUP BY F.ORG_IN_CODIGO, F.ORD_SEQ_IN_CODIGO, F.ORD_IN_CODIGO, F.PLF_IN_SQOPERACAO) K) S
  ON (T.ORD_IN_CODIGO = S.ORD AND T.PLF_IN_SQOPERACAO = S.PLF AND T.ORG_IN_CODIGO = S.ORG AND T.ORD_SEQ_IN_CODIGO = S.SEQ)
  WHEN MATCHED THEN UPDATE SET
       T.FAM_IN_N         = CASE WHEN S.QGRUPO >= 0.5 * S.QTOTAL THEN S.NMAX ELSE 1 END,
       T.FAM_RE_QTD_GRUPO = S.QGRUPO,
       T.FAM_RE_QTD_TOTAL = S.QTOTAL,
       T.FAM_DT_CALC      = SYSDATE
  WHEN NOT MATCHED THEN INSERT (ORG_IN_CODIGO, ORD_SEQ_IN_CODIGO, ORD_IN_CODIGO, PLF_IN_SQOPERACAO, FAM_IN_N,
                                FAM_RE_QTD_GRUPO, FAM_RE_QTD_TOTAL, FAM_DT_CALC)
       VALUES (S.ORG, S.SEQ, S.ORD, S.PLF, CASE WHEN S.QGRUPO >= 0.5 * S.QTOTAL THEN S.NMAX ELSE 1 END,
               S.QGRUPO, S.QTOTAL, SYSDATE);
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    RAISE;
END CCS_P_INJ_FAMILIA_ATUALIZA;
/
