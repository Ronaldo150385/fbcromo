CREATE OR REPLACE PACKAGE BODY MEGA.CCS_PCK_ESTAT_SETOR IS
/*==============================================================================
  [2026-12-01 - RONALDO FAJAN] App de apontamento - Estatisticas por Setor (ver spec).
  [2026-12-01 - RONALDO FAJAN] Generalizado por setor: P_SETOR_xxx (pSETOR INJ ou MON); publicas P_GET_INJ_xxx e P_GET_MON_xxx.
  [2026-12-01 - RONALDO FAJAN] + Metalizacao ('MET'): programado = liberacao pela montagem; P_GET_MET_ETAPAS.
  [2026-12-01 - RONALDO FAJAN] + Expedicao: P_GET_EXP_RESUMO/DIAS/ITENS/ORDENS (pesado x faturado por item acabado, FIFO, sem valores).
  [2026-12-02 - RONALDO FAJAN] P_PREPARA: media e pesos dos dias da semana so com dias validos (>= 30% da media bruta).
  [2026-12-03 - RONALDO FAJAN] FOTO PRONTA: as P_GET_* leem CCS_TB_ESTAT_FOTO (job CCS_JOB_ESTAT_FOTO a cada 10 min).
  [2026-12-02 - RONALDO FAJAN] Injecao (decisoes do usuario): MOLDE FAMILIA conta os ciclos da maquina uma vez (necessario
  / N da CCS_TB_INJ_OPER_FAMILIA, e as N ordens dividem o ritmo da cota; o fim planejado segue a necessidade original;
  realizado pela CCS_VW_ESTAT_INJ_APT) e o ritmo da cota da injetora com menos de 5 dias
  trabalhados em 30 = capacidade cadastrada (MAQ_RE_CAP_CICLOS_DIA, vazio = 1.200); RATE.MEDIA_HIST = media real (exibicao).
==============================================================================*/

  cUF_FABRICA  CONSTANT VARCHAR2(2) := 'MG';
  cMUN_FABRICA CONSTANT NUMBER      := 909;    -- PARA DE MINAS
  cJANELA      CONSTANT NUMBER      := 30;     -- dias da media

  TYPE tSET  IS TABLE OF NUMBER INDEX BY VARCHAR2(8);
  TYPE tNUMS IS TABLE OF NUMBER INDEX BY VARCHAR2(8);
  TYPE tDATS IS TABLE OF DATE   INDEX BY VARCHAR2(8);

  -- [2026-12-01 - RONALDO FAJAN] estado POR SETOR ('INJ' injecao / 'MON' montagem): cada setor com a sua
  -- media, pesos dos dias da semana e perfil por hora (cache de 5 minutos por sessao e setor)
  gW           tNUMS;     -- peso por dia da semana, chave SETOR || WD (1 = segunda ... 7 = domingo)
  gMEDIA       tNUMS;     -- ciclos por dia trabalhado (30 dias)
  gMEDIA_PECAS tNUMS;     -- pecas por dia trabalhado (30 dias)
  gFRAC        tNUMS;     -- fracao do dia tipicamente ja apontada ate a hora atual
  gCARGA       tDATS;     -- quando as estatisticas do setor foram carregadas
  gFER         tSET;      -- feriados (AAAAMMDD)
  gFERFIX      tSET;      -- feriados de data fixa (DDMM)
  gCARGA_FER   DATE;

  FUNCTION F_SETOR(pSETOR VARCHAR2) RETURN VARCHAR2 IS
  BEGIN
    --[2026-12-02] + Injecao FB (IFB) e Injecao MB (IMB): mesma regra da injecao, com o grupo da injetora (CCS_TB_INJ_GRUPO)
    RETURN CASE WHEN UPPER(pSETOR) IN ('MON', 'MET', 'IFB', 'IMB') THEN UPPER(pSETOR) ELSE 'INJ' END;
  END F_SETOR;

  -- Carrega media, pesos, perfil por hora (do setor) e feriados.
  PROCEDURE P_PREPARA(pSETOR VARCHAR2) IS
    vHOJE  DATE := TRUNC(SYSDATE);
    vS     VARCHAR2(3) := F_SETOR(pSETOR);
    vMED   NUMBER;
    vMEDPC NUMBER;
    vFR    NUMBER;
  BEGIN
    IF gCARGA.EXISTS(vS) AND SYSDATE - gCARGA(vS) < 5 / 1440 AND TRUNC(gCARGA(vS)) = vHOJE THEN
      RETURN;
    END IF;

    FOR i IN 1 .. 7 LOOP
      IF gW.EXISTS(vS || i) THEN
        gW.DELETE(vS || i);
      END IF;
    END LOOP;

    -- [2026-12-02 - RONALDO FAJAN] media e pesos so com DIAS VALIDOS: dia com producao >= 30% da media bruta dos dias
    -- apontados (pedido do usuario). Motivo: em 02/12 o atingimento da Metalizacao deu 3.969,9%, porque a op. 204 quase
    -- nao foi apontada de 09/11 a 22/11 e a unica quarta-feira com apontamento na janela tinha 0,1 ciclo: peso da quarta
    -- 0,0013, cota do dia 3,5 ciclos para 221,5 liberados. Dia de segunda a sexta sem nenhum dia valido na janela fica
    -- com peso 1 (dia normal); sabado/domingo sem dia valido ficam sem peso (0), como antes.
    SELECT SUM(D.CIC) / NULLIF(COUNT(*), 0),
           SUM(D.QTD) / NULLIF(COUNT(*), 0)
      INTO vMED, vMEDPC
      FROM (SELECT A.DIA, SUM(A.CIC) CIC, SUM(A.QTD) QTD, AVG(SUM(A.CIC)) OVER () MED_BRUTA
              FROM MEGA.CCS_VW_ESTAT_SETOR_APT A
             WHERE A.SETOR = vS
               AND A.DT >= vHOJE - cJANELA
               AND A.DT <  vHOJE
             GROUP BY A.DIA) D
     WHERE D.CIC >= 0.3 * D.MED_BRUTA;

    SELECT SUM(CASE WHEN A.DT - A.DIA < SYSDATE - vHOJE THEN A.CIC ELSE 0 END) / NULLIF(SUM(A.CIC), 0)
      INTO vFR
      FROM MEGA.CCS_VW_ESTAT_SETOR_APT A
     WHERE A.SETOR = vS
       AND A.DT >= vHOJE - cJANELA
       AND A.DT <  vHOJE;
    gMEDIA(vS)       := vMED;
    gMEDIA_PECAS(vS) := vMEDPC;
    gFRAC(vS)        := vFR;

    FOR r IN (SELECT D.WD, AVG(D.CIC) MEDIA_WD
                FROM (SELECT A.DIA, A.DIA - TRUNC(A.DIA, 'IW') + 1 WD, SUM(A.CIC) CIC, AVG(SUM(A.CIC)) OVER () MED_BRUTA
                        FROM MEGA.CCS_VW_ESTAT_SETOR_APT A
                       WHERE A.SETOR = vS
                         AND A.DT >= vHOJE - cJANELA
                         AND A.DT <  vHOJE
                       GROUP BY A.DIA) D
               WHERE D.CIC >= 0.3 * D.MED_BRUTA
               GROUP BY D.WD) LOOP
      IF NVL(vMED, 0) > 0 THEN
        gW(vS || r.WD) := r.MEDIA_WD / vMED;
      END IF;
    END LOOP;
    IF NVL(vMED, 0) > 0 THEN
      FOR i IN 1 .. 5 LOOP
        IF NOT gW.EXISTS(vS || i) THEN
          gW(vS || i) := 1;
        END IF;
      END LOOP;
    END IF;

    IF gCARGA_FER IS NULL OR TRUNC(gCARGA_FER) <> vHOJE THEN
      gFER.DELETE;
      gFERFIX.DELETE;
      FOR f IN (SELECT F.FER_DT_FERIADO, F.FER_BO_DATAFIXA
                  FROM MEGA.GLO_FERIADO F
                 WHERE F.FER_CH_TIPO = 'F'
                    OR (F.FER_CH_TIPO = 'E' AND TRIM(F.UF_ST_SIGLA) = cUF_FABRICA)
                    OR (F.FER_CH_TIPO = 'R' AND TRIM(F.UF_ST_SIGLA) = cUF_FABRICA AND F.MUN_IN_CODIGO = cMUN_FABRICA)) LOOP
        IF f.FER_BO_DATAFIXA = 'S' THEN
          gFERFIX(TO_CHAR(f.FER_DT_FERIADO, 'DDMM')) := 1;
        ELSE
          gFER(TO_CHAR(f.FER_DT_FERIADO, 'YYYYMMDD')) := 1;
        END IF;
      END LOOP;
      gCARGA_FER := SYSDATE;
    END IF;

    gCARGA(vS) := SYSDATE;
  END P_PREPARA;

  FUNCTION F_PESO_DIA(pDATA DATE, pSETOR VARCHAR2 DEFAULT 'INJ') RETURN NUMBER IS
    vD  DATE := TRUNC(pDATA);
    vS  VARCHAR2(3) := F_SETOR(pSETOR);
    vWD PLS_INTEGER;
  BEGIN
    P_PREPARA(vS);
    IF gFER.EXISTS(TO_CHAR(vD, 'YYYYMMDD')) OR gFERFIX.EXISTS(TO_CHAR(vD, 'DDMM')) THEN
      RETURN 0;
    END IF;
    vWD := vD - TRUNC(vD, 'IW') + 1;
    IF gW.EXISTS(vS || vWD) THEN
      RETURN gW(vS || vWD);
    END IF;
    RETURN 0;
  END F_PESO_DIA;

  FUNCTION F_DATA_PREVISTA(pDIAS NUMBER, pSETOR VARCHAR2 DEFAULT 'INJ') RETURN DATE IS
    vRESTA NUMBER;
    vD     DATE := TRUNC(SYSDATE);
    vS     VARCHAR2(3) := F_SETOR(pSETOR);
    vCAP   NUMBER;
  BEGIN
    IF pDIAS IS NULL THEN
      RETURN NULL;
    END IF;
    P_PREPARA(vS);
    vRESTA := GREATEST(pDIAS, 0);
    vCAP   := F_PESO_DIA(vD, vS) * (1 - NVL(gFRAC(vS), 0));
    FOR i IN 1 .. 730 LOOP
      IF vRESTA <= vCAP + 0.000001 THEN
        RETURN vD;
      END IF;
      vRESTA := vRESTA - vCAP;
      vD     := vD + 1;
      vCAP   := F_PESO_DIA(vD, vS);
    END LOOP;
    RETURN NULL;
  END F_DATA_PREVISTA;

  FUNCTION F_DATA_FIM(pINICIO DATE, pDIAS NUMBER, pSETOR VARCHAR2 DEFAULT 'INJ') RETURN DATE IS
    vRESTA NUMBER;
    vD     DATE := TRUNC(pINICIO);
    vS     VARCHAR2(3) := F_SETOR(pSETOR);
    vCAP   NUMBER;
  BEGIN
    IF pINICIO IS NULL OR pDIAS IS NULL THEN
      RETURN TRUNC(pINICIO);
    END IF;
    P_PREPARA(vS);
    vRESTA := GREATEST(pDIAS, 0);
    FOR i IN 1 .. 730 LOOP
      vCAP := F_PESO_DIA(vD, vS);
      IF vCAP > 0 AND vRESTA <= vCAP + 0.000001 THEN
        RETURN vD;
      END IF;
      vRESTA := vRESTA - vCAP;
      vD     := vD + 1;
    END LOOP;
    RETURN vD;
  END F_DATA_FIM;

  FUNCTION F_SOMA_PESO(pINI DATE, pFIM DATE, pSETOR VARCHAR2 DEFAULT 'INJ') RETURN NUMBER IS
    vD   DATE := TRUNC(pINI);
    vS   VARCHAR2(3) := F_SETOR(pSETOR);
    vSOM NUMBER := 0;
  BEGIN
    IF pINI IS NULL OR pFIM IS NULL THEN
      RETURN 0;
    END IF;
    WHILE vD <= TRUNC(pFIM) LOOP
      vSOM := vSOM + F_PESO_DIA(vD, vS);
      vD   := vD + 1;
    END LOOP;
    RETURN vSOM;
  END F_SOMA_PESO;

  PROCEDURE P_PERIODO(pDTINI VARCHAR2, pDTFIM VARCHAR2, pINI OUT DATE, pFIM OUT DATE) IS
  BEGIN
    pINI := NVL(TO_DATE(TRIM(pDTINI) DEFAULT NULL ON CONVERSION ERROR, 'DD/MM/YYYY'), TRUNC(SYSDATE));
    pFIM := NVL(TO_DATE(TRIM(pDTFIM) DEFAULT NULL ON CONVERSION ERROR, 'DD/MM/YYYY'), pINI);
    IF pFIM < pINI THEN
      pFIM := pINI;
    END IF;
    IF pFIM - pINI > 92 THEN
      RAISE_APPLICATION_ERROR(-20961, 'Periodo maximo de 93 dias.');
    END IF;
  END P_PERIODO;

  PROCEDURE P_SETOR_RESUMO(pSETOR VARCHAR2, pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
    -- [2026-12-01] parametros do setor
    vOPR       NUMBER := CASE pSETOR WHEN 'MON' THEN 103   WHEN 'MET' THEN 107 ELSE 102   END;   -- operacao do setor
    vCEL       NUMBER := CASE pSETOR WHEN 'MON' THEN 102   WHEN 'MET' THEN 102 ELSE 101   END;   -- celula (setor)
    vREPR      NUMBER := CASE pSETOR WHEN 'MON' THEN 10201 WHEN 'MET' THEN -1  ELSE 10101 END;   -- CT representativo (MET nao tem)
    vINI       DATE;
    vFIM       DATE;
    vHOJE      DATE := TRUNC(SYSDATE);
    vD         DATE;
    vDIAS_REST NUMBER := 0;
    vREAL_HOJE NUMBER;
    vCAP_HOJE  NUMBER;
    vMEDIA     NUMBER;
    vMEDIA_PC  NUMBER;
    vFRAC      NUMBER;
  BEGIN
    P_PERIODO(pDTINI, pDTFIM, vINI, vFIM);
    P_PREPARA(pSETOR);
    vMEDIA    := NVL(gMEDIA(pSETOR), 0);
    vMEDIA_PC := NVL(gMEDIA_PECAS(pSETOR), 0);
    vFRAC     := NVL(gFRAC(pSETOR), 0);

    -- dias "medios" de trabalho que ainda restam no periodo (hoje so o que falta do dia)
    IF vFIM >= vHOJE THEN
      vD := GREATEST(vINI, vHOJE);
      WHILE vD <= vFIM LOOP
        vDIAS_REST := vDIAS_REST + F_PESO_DIA(vD, pSETOR) * CASE WHEN vD = vHOJE THEN 1 - vFRAC ELSE 1 END;
        vD := vD + 1;
      END LOOP;
    END IF;

    SELECT NVL(SUM(A.CIC), 0) INTO vREAL_HOJE
      FROM MEGA.CCS_VW_ESTAT_SETOR_APT A
     WHERE A.SETOR = pSETOR AND A.DT >= vHOJE AND A.DT < vHOJE + 1;
    vCAP_HOJE := vMEDIA * F_PESO_DIA(vHOJE, pSETOR);

    OPEN pRESULT FOR
    WITH OPS AS (
      SELECT /*+ MATERIALIZE */ O.*
      FROM   MEGA.CCS_VW_ESTAT_SETOR_OPER O
      WHERE  O.SETOR = pSETOR
        AND  (O.DT_PCP BETWEEN vINI AND vFIM OR O.CIC_SALDO > 0)
    ),
    -- [2026-12-02 - RONALDO FAJAN] ritmo da maquina: media dos dias trabalhados em 30 dias; na injecao, injetora com
    -- menos de 5 dias trabalhados usa a capacidade cadastrada (pedido do usuario: a Inj. 02 tinha 1 dia e ritmo 240,
    -- a cota do dia ficava 271 para 3.041 apontados). MEDIA = ritmo das contas; MEDIA_HIST = media real (exibicao).
    RATE0 AS (
      SELECT A.MAQ, SUM(A.CIC) / COUNT(DISTINCT A.DIA) MEDIA, COUNT(DISTINCT A.DIA) DIAS
      FROM   MEGA.CCS_VW_ESTAT_SETOR_APT A
      WHERE  A.SETOR = pSETOR AND A.DT >= vHOJE - cJANELA AND A.DT < vHOJE
      GROUP BY A.MAQ
    ),
    RATE AS (
      SELECT R.MAQ, R.MEDIA, R.DIAS, R.MEDIA MEDIA_HIST
      FROM   RATE0 R
      WHERE  pSETOR NOT IN ('INJ', 'IFB', 'IMB') OR R.DIAS >= 5
      UNION ALL
      SELECT C.MAQ_IN_CODIGO, NVL(NULLIF(C.MAQ_RE_CAP_CICLOS_DIA, 0), 1200), NVL(R.DIAS, 0), R.MEDIA
      FROM   MEGA.PRO_MAQUINACMPESP C, MEGA.PRO_MAQUINA M, RATE0 R
      WHERE  pSETOR IN ('INJ', 'IFB', 'IMB')
        AND  C.MAQ_TAB_IN_CODIGO = 207
        AND  C.MAQ_PAD_IN_CODIGO = 1
        AND  C.MAQ_BO_CICLOS     = 'S'
        AND  M.MAQ_TAB_IN_CODIGO = C.MAQ_TAB_IN_CODIGO
        AND  M.MAQ_PAD_IN_CODIGO = C.MAQ_PAD_IN_CODIGO
        AND  M.MAQ_IN_CODIGO     = C.MAQ_IN_CODIGO
        AND  M.CEL_IN_CODIGO     = 101
        AND  R.MAQ (+)           = C.MAQ_IN_CODIGO
        AND  NVL(R.DIAS, 0)      < 5
    ),
    PREV AS (
      SELECT /*+ MATERIALIZE */ F.*,
             CASE WHEN F.MEDIA > 0 THEN MEGA.CCS_PCK_ESTAT_SETOR.F_DATA_PREVISTA(F.CUM / F.MEDIA, pSETOR) END TERMINO
      FROM  (SELECT O.*, R.MEDIA,
                    SUM(O.CIC_SALDO) OVER (PARTITION BY O.MAQ
                                           ORDER BY O.DT_PCP, NVL(O.PRIOR_SEQ, 999999), O.ORD, O.PLF
                                           ROWS UNBOUNDED PRECEDING) CUM
             FROM   OPS O, RATE R
             WHERE  O.CIC_SALDO > 0
               AND  R.MAQ (+) = O.MAQ) F
    ),
    -- [2026-12-01] PROGRAMADO = COTA PELO RITMO DA INJETORA. Operacoes de injecao com Data PCP ate o fim do
    -- periodo (ultimos 90 dias) cuja janela Data PCP..fim planejado cruza o periodo; cota do dia =
    -- media da injetora x peso do dia, ate completar o necessario. Direto das tabelas (rapido).
    PLN0 AS (
      SELECT /*+ MATERIALIZE */ PP.ORG_IN_CODIGO ORG, PP.ORD_SEQ_IN_CODIGO SEQ, PP.ORD_IN_CODIGO ORD,
             PP.PLF_IN_SQOPERACAO PLF, PP.MAQ_IN_CODIGO MAQ,
             NVL(PP.POD_RE_QTDENECESSARIA, 0) / PP.TMP_RE_FATOREXEC / NVL((SELECT F.FAM_IN_N FROM MEGA.CCS_TB_INJ_OPER_FAMILIA F WHERE F.ORD_IN_CODIGO = PP.ORD_IN_CODIGO AND F.PLF_IN_SQOPERACAO = PP.PLF_IN_SQOPERACAO AND F.ORG_IN_CODIGO = PP.ORG_IN_CODIGO AND F.ORD_SEQ_IN_CODIGO = PP.ORD_SEQ_IN_CODIGO), 1) CIC_NEC, NVL((SELECT F.FAM_IN_N FROM MEGA.CCS_TB_INJ_OPER_FAMILIA F WHERE F.ORD_IN_CODIGO = PP.ORD_IN_CODIGO AND F.PLF_IN_SQOPERACAO = PP.PLF_IN_SQOPERACAO AND F.ORG_IN_CODIGO = PP.ORG_IN_CODIGO AND F.ORD_SEQ_IN_CODIGO = PP.ORD_SEQ_IN_CODIGO), 1) FAMN, T.DT_PCP
      FROM  (SELECT TC.ORG_IN_CODIGO, TC.ORD_SEQ_IN_CODIGO, TC.ORD_IN_CODIGO, TC.PLF_IN_SQOPERACAO, TC.MAQ_IN_CODIGO_DES,
                    MAX(TRUNC(TC.TCT_DT_PREVISTA_PCP)) KEEP (DENSE_RANK LAST ORDER BY TC.TCT_IN_ID) DT_PCP
             FROM   MEGA.CCS_TB_PROG_ORDEM_TROCA_CT TC
             WHERE  NVL(TC.TCT_ST_ORIGEM, 'X') <> 'REPROG_FILA'
               AND  (TC.ORG_IN_CODIGO, TC.ORD_SEQ_IN_CODIGO, TC.ORD_IN_CODIGO, TC.PLF_IN_SQOPERACAO) IN
                    (SELECT X.ORG_IN_CODIGO, X.ORD_SEQ_IN_CODIGO, X.ORD_IN_CODIGO, X.PLF_IN_SQOPERACAO
                     FROM   MEGA.CCS_TB_PROG_ORDEM_TROCA_CT X
                     WHERE  X.TCT_DT_PREVISTA_PCP >= vINI - 90
                       AND  X.TCT_DT_PREVISTA_PCP <  vFIM + 1)
             GROUP BY TC.ORG_IN_CODIGO, TC.ORD_SEQ_IN_CODIGO, TC.ORD_IN_CODIGO, TC.PLF_IN_SQOPERACAO, TC.MAQ_IN_CODIGO_DES) T,
             MEGA.PRO_PROG_ORDEM PP, MEGA.PRO_MAQUINA M, MEGA.PRO_ORDENS O
      WHERE  T.DT_PCP BETWEEN vINI - 90 AND vFIM
        AND  PP.ORG_IN_CODIGO     = T.ORG_IN_CODIGO
        AND  PP.ORD_SEQ_IN_CODIGO = T.ORD_SEQ_IN_CODIGO
        AND  PP.ORD_IN_CODIGO     = T.ORD_IN_CODIGO
        AND  PP.PLF_IN_SQOPERACAO = T.PLF_IN_SQOPERACAO
        AND  PP.MAQ_IN_CODIGO     = T.MAQ_IN_CODIGO_DES
        AND  PP.OPR_IN_CODIGO     = vOPR
        AND  PP.TMP_RE_FATOREXEC  > 1
        AND  PP.MAQ_IN_CODIGO NOT IN (10101, 10201)
        AND  M.MAQ_TAB_IN_CODIGO  = PP.MAQ_TAB_IN_CODIGO
        AND  M.MAQ_PAD_IN_CODIGO  = PP.MAQ_PAD_IN_CODIGO
        AND  M.MAQ_IN_CODIGO      = PP.MAQ_IN_CODIGO
        AND  M.CEL_IN_CODIGO      = vCEL
          AND  (pSETOR NOT IN ('IFB', 'IMB')   -- [2026-12-02] grupo da injetora (FB x MB)
                OR pSETOR = CASE WHEN M.MAQ_IN_CODIGO IN (SELECT G.MAQ_IN_CODIGO FROM MEGA.CCS_TB_INJ_GRUPO G WHERE G.GRU_ST_GRUPO = 'MB')
                                 THEN 'IMB' ELSE 'IFB' END)
        AND  O.ORG_IN_CODIGO      = PP.ORG_IN_CODIGO
        AND  O.ORD_SEQ_IN_CODIGO  = PP.ORD_SEQ_IN_CODIGO
        AND  O.ORD_IN_CODIGO      = PP.ORD_IN_CODIGO
        AND  O.ORD_ST_SITUACAO   <> 'CA'
        AND  pSETOR <> 'MET'
      -- [2026-12-01] Metalizacao: "Data PCP" = liberacao pela montagem (CCS_VW_ESTAT_MET_OPER)
      UNION ALL
      SELECT O.ORG, O.SEQ, O.ORD, O.PLF, O.MAQ, O.CIC_NEC, 1 FAMN, O.DT_PCP
      FROM   MEGA.CCS_VW_ESTAT_MET_OPER O
      WHERE  pSETOR = 'MET'
        AND  O.DT_PCP BETWEEN vINI - 90 AND vFIM
    ),
    PLN AS (
      SELECT /*+ MATERIALIZE */ P.*, R.MEDIA / P.FAMN MEDIA,
             CASE WHEN R.MEDIA > 0 THEN MEGA.CCS_PCK_ESTAT_SETOR.F_DATA_FIM(P.DT_PCP, P.CIC_NEC * P.FAMN / R.MEDIA, pSETOR)
                  ELSE P.DT_PCP END FIM_PLAN
      FROM   PLN0 P, RATE R
      WHERE  R.MAQ (+) = P.MAQ
    ),
    DQ AS (
      SELECT vINI + LEVEL - 1 DIA FROM DUAL CONNECT BY LEVEL <= vFIM - vINI + 1
    ),
    QUO AS (
      SELECT /*+ MATERIALIZE */ DQ.DIA, P.ORG, P.SEQ, P.ORD, P.PLF, P.MAQ,
             CASE WHEN P.DT_PCP = DQ.DIA THEN 'N' ELSE 'C' END TIPO,
             CASE WHEN P.MEDIA > 0
                  THEN GREATEST(0, LEAST(P.CIC_NEC - P.MEDIA * MEGA.CCS_PCK_ESTAT_SETOR.F_SOMA_PESO(P.DT_PCP, DQ.DIA - 1, pSETOR),
                                         P.MEDIA * MEGA.CCS_PCK_ESTAT_SETOR.F_PESO_DIA(DQ.DIA, pSETOR)))
                  ELSE P.CIC_NEC END QUOTA
      FROM   PLN P, DQ
      WHERE  DQ.DIA BETWEEN P.DT_PCP AND P.FIM_PLAN
    ),
    -- [2026-12-01] classe do apontamento (D do dia / E em andamento / A atrasada / F adiantada / S sem PCP),
    -- buscando o fim planejado so das operacoes apontadas no periodo (a view CCS_VW_ESTAT_INJ_APT_PCP
    -- calcula para todas as operacoes e fica lenta)
    APT0 AS (
      SELECT /*+ MATERIALIZE */ A.*
      FROM   MEGA.CCS_VW_ESTAT_SETOR_APT A
      WHERE  A.SETOR = pSETOR AND A.DT >= vINI AND A.DT < vFIM + 1
    ),
    -- Data PCP (ultima troca com destino = CT atual) e fim planejado direto das tabelas, so para as
    -- operacoes apontadas no periodo (pela view CCS_VW_ESTAT_INJ_OPER o filtro nao entra: 6 s x 2 s)
    APK AS (
      SELECT /*+ MATERIALIZE */ DISTINCT ORG, SEQ, ORD, PLF FROM APT0
    ),
    OPK AS (
      SELECT /*+ MATERIALIZE */ T.ORG, T.SEQ, T.ORD, T.PLF, T.DT_PCP,
             CASE WHEN R.MEDIA > 0 THEN MEGA.CCS_PCK_ESTAT_SETOR.F_DATA_FIM(T.DT_PCP, T.CIC_NEC / R.MEDIA, pSETOR)
                  ELSE T.DT_PCP END FIM_PLAN
      FROM  (SELECT K.ORG, K.SEQ, K.ORD, K.PLF,
                    MAX(TRUNC(TC.TCT_DT_PREVISTA_PCP)) KEEP (DENSE_RANK LAST ORDER BY TC.TCT_IN_ID) DT_PCP,
                    MAX(PP.POD_RE_QTDENECESSARIA / PP.TMP_RE_FATOREXEC) CIC_NEC,
                    MAX(PP.MAQ_IN_CODIGO) MAQ
             FROM   APK K, MEGA.PRO_PROG_ORDEM PP, MEGA.CCS_TB_PROG_ORDEM_TROCA_CT TC
             WHERE  PP.ORG_IN_CODIGO     = K.ORG
               AND  PP.ORD_SEQ_IN_CODIGO = K.SEQ
               AND  PP.ORD_IN_CODIGO     = K.ORD
               AND  PP.PLF_IN_SQOPERACAO = K.PLF
               AND  PP.OPR_IN_CODIGO     = vOPR
               AND  PP.TMP_RE_FATOREXEC  > 1
               AND  PP.MAQ_IN_CODIGO NOT IN (10101, 10201)
               AND  TC.ORG_IN_CODIGO     = PP.ORG_IN_CODIGO
               AND  TC.ORD_SEQ_IN_CODIGO = PP.ORD_SEQ_IN_CODIGO
               AND  TC.ORD_IN_CODIGO     = PP.ORD_IN_CODIGO
               AND  TC.PLF_IN_SQOPERACAO = PP.PLF_IN_SQOPERACAO
               AND  TC.MAQ_IN_CODIGO_DES = PP.MAQ_IN_CODIGO
               AND  NVL(TC.TCT_ST_ORIGEM, 'X') <> 'REPROG_FILA'
             GROUP BY K.ORG, K.SEQ, K.ORD, K.PLF) T,
            RATE R
      WHERE  R.MAQ (+) = T.MAQ
        AND  pSETOR <> 'MET'
      UNION ALL
      SELECT K.ORG, K.SEQ, K.ORD, K.PLF, O.DT_PCP, O.FIM_PLAN
      FROM   APK K, MEGA.CCS_VW_ESTAT_MET_OPER O
      WHERE  pSETOR = 'MET'
        AND  O.ORG = K.ORG AND O.SEQ = K.SEQ AND O.ORD = K.ORD AND O.PLF = K.PLF
    ),
    APC AS (
      SELECT /*+ MATERIALIZE */ A.*, K.DT_PCP, K.FIM_PLAN,
             CASE WHEN K.DT_PCP IS NULL    THEN 'S'
                  WHEN K.DT_PCP = A.DIA    THEN 'D'
                  WHEN K.DT_PCP > A.DIA    THEN 'F'
                  WHEN A.DIA <= K.FIM_PLAN THEN 'E'
                  ELSE 'A' END CLASSE
      FROM   APT0 A, OPK K
      WHERE  K.ORG (+) = A.ORG AND K.SEQ (+) = A.SEQ AND K.ORD (+) = A.ORD AND K.PLF (+) = A.PLF
    ),
    APER AS (
      SELECT A.* FROM APC A
    ),
    -- [2026-12-01] uma passada por base (antes: ~25 subconsultas escalares, 7-13 s)
    XO AS (
      SELECT NVL(SUM(CASE WHEN O.DT_PCP BETWEEN vINI AND vFIM THEN O.CIC_NEC END), 0)     PROG_INI_CIC,
             NVL(SUM(CASE WHEN O.DT_PCP BETWEEN vINI AND vFIM THEN O.NEC END), 0)         PROG_PECAS,
             COUNT(CASE WHEN O.DT_PCP BETWEEN vINI AND vFIM THEN 1 END)                   PROG_OPS,
             COUNT(DISTINCT CASE WHEN O.DT_PCP BETWEEN vINI AND vFIM THEN O.ORD END)      PROG_ORDENS,
             COUNT(CASE WHEN O.DT_PCP BETWEEN vINI AND vFIM AND O.CIC_SALDO = 0 THEN 1 END) OPS_CONCL,
             NVL(SUM(CASE WHEN O.DT_PCP BETWEEN vINI AND vFIM THEN O.CIC_FEITO END), 0)   FEITO_PROG_CIC,
             NVL(SUM(CASE WHEN O.DT_PCP BETWEEN vINI AND vFIM THEN O.CIC_SALDO END), 0)   SALDO_CIC,
             NVL(SUM(CASE WHEN O.DT_PCP BETWEEN vINI AND vFIM THEN O.PECAS_SALDO END), 0) SALDO_PECAS,
             NVL(SUM(CASE WHEN O.DT_PCP < vINI THEN O.CIC_SALDO END), 0)                  ATRASO_CIC,
             NVL(SUM(CASE WHEN O.DT_PCP < vINI AND O.FIM_PLAN < vINI THEN O.CIC_SALDO END), 0) ATRASO_VENC_CIC,
             COUNT(CASE WHEN O.DT_PCP < vINI AND O.CIC_SALDO > 0 THEN 1 END)              ATRASO_OPS,
             NVL(SUM(O.CIC_SALDO), 0)                                                     CARTEIRA_PROG_CIC,
             -- [2026-12-01] carteira programada: operacoes e o que nunca teve quantidade apontada (fila parada)
             COUNT(CASE WHEN O.CIC_SALDO > 0 THEN 1 END)                                  CARTEIRA_OPS,
             COUNT(DISTINCT CASE WHEN O.CIC_SALDO > 0 THEN O.MAQ END)                     CARTEIRA_MAQS,
             NVL(SUM(CASE WHEN O.CIC_SALDO > 0 AND O.RQ = 0 THEN O.CIC_SALDO END), 0)     CARTEIRA_NINI_CIC
      FROM   OPS O
    ),
    -- [2026-12-01] ciclos SEM PROGRAMACAO = ordens firmes (FP) com injecao (op. 102, setor 101) sem Data PCP valida:
    -- ainda no representativo 10101 ou sem troca de CT para o CT atual (mesma regra do cartao "Nao programadas
    -- pelo PCP" do Acompanhamento Producao). Saldo em injetadas.
    XN AS (
      SELECT NVL(SUM(CEIL(GREATEST(NVL(P.POD_RE_QTDENECESSARIA, 0) - NVL(P.POD_RE_QTDEREAL, 0)
                                   - NVL(P.POD_RE_QTDEREFUGADA, 0), 0) / P.TMP_RE_FATOREXEC)), 0) NPROG_CIC,
             COUNT(DISTINCT P.ORD_IN_CODIGO) NPROG_ORDENS
      FROM   MEGA.PRO_ORDENS O, MEGA.PRO_PROG_ORDEM P, MEGA.PRO_MAQUINA M
      WHERE  O.ORD_ST_SITUACAO   = 'FP'
        AND  P.ORG_IN_CODIGO     = O.ORG_IN_CODIGO
        AND  P.ORD_SEQ_IN_CODIGO = O.ORD_SEQ_IN_CODIGO
        AND  P.ORD_IN_CODIGO     = O.ORD_IN_CODIGO
        AND  P.OPR_IN_CODIGO     = vOPR
        AND  P.TMP_RE_FATOREXEC  > 1
        AND  M.MAQ_TAB_IN_CODIGO = P.MAQ_TAB_IN_CODIGO
        AND  M.MAQ_PAD_IN_CODIGO = P.MAQ_PAD_IN_CODIGO
        AND  M.MAQ_IN_CODIGO     = P.MAQ_IN_CODIGO
        AND  M.CEL_IN_CODIGO     = vCEL
          AND  (pSETOR NOT IN ('IFB', 'IMB')   -- [2026-12-02] grupo da injetora (FB x MB)
                OR pSETOR = CASE WHEN M.MAQ_IN_CODIGO IN (SELECT G.MAQ_IN_CODIGO FROM MEGA.CCS_TB_INJ_GRUPO G WHERE G.GRU_ST_GRUPO = 'MB')
                                 THEN 'IMB' ELSE 'IFB' END)
        AND  (P.MAQ_IN_CODIGO = vREPR
              OR NOT EXISTS (SELECT 1
                             FROM   MEGA.CCS_TB_PROG_ORDEM_TROCA_CT T
                             WHERE  T.ORG_IN_CODIGO     = P.ORG_IN_CODIGO
                               AND  T.ORD_SEQ_IN_CODIGO = P.ORD_SEQ_IN_CODIGO
                               AND  T.ORD_IN_CODIGO     = P.ORD_IN_CODIGO
                               AND  T.PLF_IN_SQOPERACAO = P.PLF_IN_SQOPERACAO
                               AND  T.MAQ_IN_CODIGO_DES = P.MAQ_IN_CODIGO))
        AND  pSETOR <> 'MET'
    ),
    XA AS (
      SELECT NVL(SUM(A.CIC), 0)                                             REAL_CIC,
             NVL(SUM(A.QTD), 0)                                             REAL_PECAS,
             NVL(SUM(CASE WHEN A.CLASSE = 'D' THEN A.CIC END), 0)           REAL_DIA_CIC,
             NVL(SUM(CASE WHEN A.CLASSE = 'D' THEN A.QTD END), 0)           REAL_DIA_PECAS,
             NVL(SUM(CASE WHEN A.CLASSE = 'E' THEN A.CIC END), 0)           REAL_AND_CIC,
             COUNT(DISTINCT CASE WHEN A.CLASSE = 'E' THEN A.ORD END)        REAL_AND_ORDENS,
             NVL(SUM(CASE WHEN A.CLASSE = 'A' THEN A.CIC END), 0)           REAL_ATR_CIC,
             NVL(SUM(CASE WHEN A.CLASSE = 'A' THEN A.QTD END), 0)           REAL_ATR_PECAS,
             COUNT(DISTINCT CASE WHEN A.CLASSE = 'A' THEN A.ORD END)        REAL_ATR_ORDENS,
             NVL(SUM(CASE WHEN A.CLASSE IN ('F', 'S') THEN A.CIC END), 0)   REAL_OUT_CIC
      FROM   APER A
    ),
    XR AS (
      SELECT NVL(SUM(LEAST(A.CIC, O.CIC_NEC)), 0) REAL_PROG_CIC
      FROM   OPS O,
             (SELECT ORG, SEQ, ORD, PLF, SUM(CIC) CIC FROM APER GROUP BY ORG, SEQ, ORD, PLF) A
      WHERE  O.DT_PCP BETWEEN vINI AND vFIM
        AND  A.ORG = O.ORG AND A.SEQ = O.SEQ AND A.ORD = O.ORD AND A.PLF = O.PLF
    ),
    XP AS (
      SELECT COUNT(CASE WHEN P.TERMINO > vFIM THEN 1 END)        OPS_NAO_PRONTAS,
             COUNT(CASE WHEN P.TERMINO IS NULL THEN 1 END)       OPS_SEM_MEDIA,
             COUNT(CASE WHEN P.TERMINO > P.FIM_PLAN THEN 1 END)  OPS_ATRASAM,
             MAX(P.TERMINO)                                      PREV_CONCLUSAO
      FROM   PREV P
      WHERE  P.DT_PCP BETWEEN vINI AND vFIM
    ),
    XQ AS (
      SELECT NVL(SUM(Q.QUOTA), 0)                                   PROG_CIC,
             NVL(SUM(CASE WHEN Q.TIPO = 'N' THEN Q.QUOTA END), 0)   PROG_NOVO_CIC,
             NVL(SUM(CASE WHEN Q.TIPO = 'C' THEN Q.QUOTA END), 0)   PROG_CONT_CIC
      FROM   QUO Q
    ),
    -- [2026-12-01] BANCO NO REPRESENTATIVO (pedido do usuario para o "Total de ciclos"): operacoes de injecao
    -- paradas no CT 10101, ainda nao programadas para uma injetora; independe do periodo.
    XB0 AS (
      SELECT NVL(SUM(CEIL(GREATEST(NVL(P.POD_RE_QTDENECESSARIA, 0) - NVL(P.POD_RE_QTDEREAL, 0)
                                   - NVL(P.POD_RE_QTDEREFUGADA, 0), 0) / P.TMP_RE_FATOREXEC)), 0) REPR_CIC,
             NVL(SUM(GREATEST(NVL(P.POD_RE_QTDENECESSARIA, 0) - NVL(P.POD_RE_QTDEREAL, 0)
                              - NVL(P.POD_RE_QTDEREFUGADA, 0), 0)), 0)                             REPR_PECAS,
             COUNT(DISTINCT P.ORD_IN_CODIGO)                                                         REPR_ORDENS
      FROM   MEGA.PRO_PROG_ORDEM P, MEGA.PRO_ORDENS O
      WHERE  P.MAQ_IN_CODIGO     = vREPR
        AND  pSETOR <> 'IMB'   -- [2026-12-02] o representativo 10101 fica com a Injecao FB
        AND  P.OPR_IN_CODIGO     = vOPR
        AND  P.TMP_RE_FATOREXEC  > 1
        AND  O.ORG_IN_CODIGO     = P.ORG_IN_CODIGO
        AND  O.ORD_SEQ_IN_CODIGO = P.ORD_SEQ_IN_CODIGO
        AND  O.ORD_IN_CODIGO     = P.ORD_IN_CODIGO
        AND  O.ORD_ST_SITUACAO NOT IN ('CA', 'EN')
        AND  NVL(P.POD_RE_QTDENECESSARIA, 0) - NVL(P.POD_RE_QTDEREAL, 0) - NVL(P.POD_RE_QTDEREFUGADA, 0) > 0
        AND  pSETOR <> 'MET'
    ),
    -- [2026-12-01 - RONALDO FAJAN] Metalizacao: o banco antes dela = ordens EM MONTAGEM (op. 103 no CT 1020101,
    -- programada e ainda nao terminada), com o saldo da op. 107 em ciclos
    -- [2026-12-02 - RONALDO FAJAN] v2: saldo da 1a PESAGEM (op. 204, CT 20202), em ciclos pelo fator da op. 107
    XBM AS (
      SELECT NVL(SUM(GREATEST(NVL(P.POD_RE_QTDENECESSARIA, 0) - NVL(P.POD_RE_QTDEREAL, 0)
                              - NVL(P.POD_RE_QTDEREFUGADA, 0), 0) / P7.TMP_RE_FATOREXEC), 0) REPR_CIC,
             NVL(SUM(GREATEST(NVL(P.POD_RE_QTDENECESSARIA, 0) - NVL(P.POD_RE_QTDEREAL, 0)
                              - NVL(P.POD_RE_QTDEREFUGADA, 0), 0)), 0)                     REPR_PECAS,
             COUNT(DISTINCT P.ORD_IN_CODIGO)                                                 REPR_ORDENS
      FROM   MEGA.PRO_PROG_ORDEM P, MEGA.PRO_PROG_ORDEM P3, MEGA.PRO_PROG_ORDEM P7, MEGA.PRO_ORDENS O
      WHERE  pSETOR = 'MET'
        AND  P3.MAQ_IN_CODIGO     = 1020101
        AND  P3.OPR_IN_CODIGO     = 103
        AND  NVL(P3.POD_ST_SITUACAO, 'X') NOT IN ('EN', 'CA')
        AND  NVL(P3.POD_RE_QTDEREAL, 0) + NVL(P3.POD_RE_QTDEREFUGADA, 0) < NVL(P3.POD_RE_QTDENECESSARIA, 0)
        AND  P.ORG_IN_CODIGO      = P3.ORG_IN_CODIGO
        AND  P.FIL_IN_CODIGO      = P3.FIL_IN_CODIGO
        AND  P.ORD_TAB_IN_CODIGO  = P3.ORD_TAB_IN_CODIGO
        AND  P.ORD_SEQ_IN_CODIGO  = P3.ORD_SEQ_IN_CODIGO
        AND  P.ORD_IN_CODIGO      = P3.ORD_IN_CODIGO
        AND  P.OPR_IN_CODIGO      = 204
        AND  P.MAQ_IN_CODIGO      = 20202
        AND  P7.ORG_IN_CODIGO     = P.ORG_IN_CODIGO
        AND  P7.FIL_IN_CODIGO     = P.FIL_IN_CODIGO
        AND  P7.ORD_TAB_IN_CODIGO = P.ORD_TAB_IN_CODIGO
        AND  P7.ORD_SEQ_IN_CODIGO = P.ORD_SEQ_IN_CODIGO
        AND  P7.ORD_IN_CODIGO     = P.ORD_IN_CODIGO
        AND  P7.OPR_IN_CODIGO     = 107
        AND  P7.TMP_RE_FATOREXEC  > 1
        AND  NVL(P.POD_ST_SITUACAO, 'X') NOT IN ('EN', 'CA')
        AND  O.ORG_IN_CODIGO      = P.ORG_IN_CODIGO
        AND  O.ORD_TAB_IN_CODIGO  = P.ORD_TAB_IN_CODIGO
        AND  O.ORD_SEQ_IN_CODIGO  = P.ORD_SEQ_IN_CODIGO
        AND  O.ORD_IN_CODIGO      = P.ORD_IN_CODIGO
        AND  O.ORD_ST_SITUACAO NOT IN ('CA', 'EN')
    ),
    XB AS (
      SELECT XB0.REPR_CIC + XBM.REPR_CIC REPR_CIC, XB0.REPR_PECAS + XBM.REPR_PECAS REPR_PECAS,
             XB0.REPR_ORDENS + XBM.REPR_ORDENS REPR_ORDENS
      FROM   XB0, XBM
    ),
    -- [2026-12-01 - RONALDO FAJAN] GARGALO da carteira: injetora com mais dias de fila (saldo programado nela /
    -- media de 30 dias da propria injetora). A carteira da injecao e presa ao molde/maquina, entao o horizonte
    -- real e o da injetora mais carregada, nao o da media do setor.
    XG AS (
      SELECT MAX(G.DIAS)                                      GARG_DIAS,
             MAX(G.NOME) KEEP (DENSE_RANK LAST ORDER BY G.DIAS) GARG_MAQ_NOME,
             MAX(G.CIC)  KEEP (DENSE_RANK LAST ORDER BY G.DIAS) GARG_CIC
      FROM  (SELECT O.MAQ, MAX(O.MAQ_NOME) NOME, SUM(O.CIC_SALDO) CIC, SUM(O.CIC_SALDO) / MAX(R.MEDIA) DIAS
             FROM   OPS O, RATE R
             WHERE  O.CIC_SALDO > 0
               AND  R.MAQ   = O.MAQ
               AND  R.MEDIA > 0
             GROUP BY O.MAQ) G
    ),
    X AS (
      SELECT XO.*, XA.*, XR.*, XP.*, XQ.*, XN.*, XB.*, XG.* FROM XO, XA, XR, XP, XQ, XN, XB, XG
    )
    SELECT vINI                                                     DT_INICIAL,
           vFIM                                                     DT_FINAL,
           ROUND(X.PROG_CIC, 1) PROG_CIC, ROUND(X.PROG_NOVO_CIC, 1) PROG_NOVO_CIC, ROUND(X.PROG_CONT_CIC, 1) PROG_CONT_CIC,
           ROUND(X.PROG_INI_CIC, 1) PROG_INI_CIC, X.PROG_PECAS, X.PROG_OPS, X.PROG_ORDENS, X.OPS_CONCL,
           ROUND(X.REAL_CIC, 1) REAL_CIC, X.REAL_PECAS, ROUND(X.REAL_PROG_CIC, 1) REAL_PROG_CIC, ROUND(X.FEITO_PROG_CIC, 1) FEITO_PROG_CIC,
           ROUND(X.REAL_DIA_CIC, 1) REAL_DIA_CIC, X.REAL_DIA_PECAS, ROUND(X.REAL_ATR_CIC, 1) REAL_ATR_CIC, X.REAL_ATR_PECAS,
           X.REAL_ATR_ORDENS, ROUND(X.REAL_OUT_CIC, 1) REAL_OUT_CIC,
           ROUND(X.REAL_AND_CIC, 1) REAL_AND_CIC, X.REAL_AND_ORDENS, ROUND(X.ATRASO_VENC_CIC, 1) ATRASO_VENC_CIC,
           -- [2026-12-01] atingimento = so o realizado do proprio dia (Data PCP = dia do apontamento) / programado;
           -- o total (com atrasadas) fica em ATING_TOTAL_PCT
           CASE WHEN X.PROG_CIC > 0 THEN ROUND((X.REAL_DIA_CIC + X.REAL_AND_CIC) / X.PROG_CIC * 100, 1) END ATING_PCT,
           ROUND(X.REAL_DIA_CIC + X.REAL_AND_CIC, 1)                     REAL_DOPROG_CIC,
           ROUND(X.REAL_ATR_CIC + X.REAL_OUT_CIC, 1)                     REAL_NPROG_CIC,
           CASE WHEN X.PROG_CIC > 0 THEN ROUND(X.REAL_CIC       / X.PROG_CIC * 100, 1) END ATING_TOTAL_PCT,
           CASE WHEN X.PROG_INI_CIC > 0 THEN ROUND(X.REAL_PROG_CIC  / X.PROG_INI_CIC * 100, 1) END ADER_PCT,
           CASE WHEN X.PROG_INI_CIC > 0 THEN ROUND(X.FEITO_PROG_CIC / X.PROG_INI_CIC * 100, 1) END CONCL_PCT,
           ROUND(X.CARTEIRA_PROG_CIC, 1) CARTEIRA_PROG_CIC, X.CARTEIRA_OPS, X.CARTEIRA_MAQS,
           ROUND(X.CARTEIRA_NINI_CIC, 1) CARTEIRA_NINI_CIC, X.NPROG_CIC, X.NPROG_ORDENS,
           ROUND(X.CARTEIRA_PROG_CIC + X.NPROG_CIC, 1) CARTEIRA_TOT_CIC,
           ROUND(X.REPR_CIC, 1) REPR_CIC, ROUND(X.REPR_PECAS) REPR_PECAS, X.REPR_ORDENS,
           -- [2026-12-01 - RONALDO FAJAN] carteira geral = programada nas injetoras + banco no representativo;
           -- dias de carteira = carteira geral / media de 30 dias do setor (dias de trabalho) e a data pelo calendario
           ROUND(X.CARTEIRA_PROG_CIC + X.REPR_CIC, 1)               CARTEIRA_GERAL_CIC,
           CASE WHEN vMEDIA > 0 THEN ROUND((X.CARTEIRA_PROG_CIC + X.REPR_CIC) / vMEDIA, 1) END DIAS_CARTEIRA,
           CASE WHEN vMEDIA > 0 AND X.CARTEIRA_PROG_CIC + X.REPR_CIC > 0
                THEN MEGA.CCS_PCK_ESTAT_SETOR.F_DATA_PREVISTA((X.CARTEIRA_PROG_CIC + X.REPR_CIC) / vMEDIA, pSETOR) END DT_FIM_CARTEIRA,
           ROUND(X.GARG_DIAS, 1) GARG_DIAS, X.GARG_MAQ_NOME, ROUND(X.GARG_CIC, 1) GARG_CIC,
           CASE WHEN X.GARG_DIAS > 0 THEN MEGA.CCS_PCK_ESTAT_SETOR.F_DATA_PREVISTA(X.GARG_DIAS, pSETOR) END DT_FIM_GARG,
           ROUND(X.SALDO_CIC, 1) SALDO_CIC, X.SALDO_PECAS, ROUND(X.ATRASO_CIC, 1) ATRASO_CIC, X.ATRASO_OPS,
           ROUND(vMEDIA, 1)                                         MEDIA_30D_CIC,
           ROUND(vMEDIA_PC)                                         MEDIA_30D_PECAS,
           ROUND(vREAL_HOJE, 1)                                     REAL_HOJE_CIC,
           ROUND(vCAP_HOJE, 1)                                      CAP_HOJE_CIC,
           ROUND(vFRAC * 100, 1)                                    FRAC_HOJE_PCT,
           ROUND(vREAL_HOJE + vCAP_HOJE * (1 - vFRAC), 1)           PROJ_HOJE_CIC,
           ROUND(vDIAS_REST * vMEDIA, 1)                            CAP_REST_CIC,
           ROUND(vDIAS_REST, 2)                                     DIAS_REST,
           CASE WHEN vDIAS_REST > 0 THEN ROUND((X.SALDO_CIC + X.ATRASO_CIC) / vDIAS_REST, 1) END RITMO_NEC_CIC,
           CASE WHEN vMEDIA > 0 AND X.SALDO_CIC + X.ATRASO_CIC > 0
                THEN MEGA.CCS_PCK_ESTAT_SETOR.F_DATA_PREVISTA((X.SALDO_CIC + X.ATRASO_CIC) / vMEDIA, pSETOR) END PREV_SETOR,
           X.PREV_CONCLUSAO,
           X.OPS_NAO_PRONTAS, X.OPS_SEM_MEDIA, X.OPS_ATRASAM,
           CASE WHEN X.PROG_OPS = 0                          THEN 'SEM PROGRAMACAO'
                WHEN X.SALDO_CIC = 0                         THEN 'CONCLUIDO'
                WHEN vFIM < vHOJE                            THEN 'NAO CUMPRIDO'
                WHEN X.OPS_NAO_PRONTAS = 0 AND X.OPS_SEM_MEDIA = 0 THEN 'FICA PRONTO'
                WHEN X.OPS_NAO_PRONTAS = 0                   THEN 'FICA PRONTO (EXCETO SEM MEDIA)'
                ELSE 'NAO FICA PRONTO'
           END                                                      STATUS,
           SYSDATE                                                  DT_CALCULO
    FROM   X;
  END P_SETOR_RESUMO;

  PROCEDURE P_SETOR_DIAS(pSETOR VARCHAR2, pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
    -- [2026-12-01] parametros do setor
    vOPR       NUMBER := CASE pSETOR WHEN 'MON' THEN 103   WHEN 'MET' THEN 107 ELSE 102   END;   -- operacao do setor
    vCEL       NUMBER := CASE pSETOR WHEN 'MON' THEN 102   WHEN 'MET' THEN 102 ELSE 101   END;   -- celula (setor)
    vREPR      NUMBER := CASE pSETOR WHEN 'MON' THEN 10201 WHEN 'MET' THEN -1  ELSE 10101 END;   -- CT representativo (MET nao tem)
    vINI   DATE;
    vFIM   DATE;
    vHOJE  DATE := TRUNC(SYSDATE);
    vMEDIA NUMBER;
    vFRAC  NUMBER;
    vCAP_PARAM NUMBER;   -- [2026-12-02] capacidade do C.T. (ciclos/dia) para a linha de capacidade do grafico
  BEGIN
    P_PERIODO(pDTINI, pDTFIM, vINI, vFIM);
    SELECT MAX(C.MAQ_RE_CAP_CICLOS_DIA)
    INTO   vCAP_PARAM
    FROM   MEGA.PRO_MAQUINACMPESP C
    WHERE  C.MAQ_TAB_IN_CODIGO = 207
      AND  C.MAQ_PAD_IN_CODIGO = 1
      AND  C.MAQ_IN_CODIGO     = CASE pSETOR WHEN 'MON' THEN 1020101 WHEN 'MET' THEN 10203 ELSE -1 END;
    P_PREPARA(pSETOR);
    vMEDIA := NVL(gMEDIA(pSETOR), 0);
    vFRAC  := NVL(gFRAC(pSETOR), 0);

    OPEN pRESULT FOR
    WITH D AS (
      SELECT vINI + LEVEL - 1 DIA FROM DUAL CONNECT BY LEVEL <= vFIM - vINI + 1
    ),
    OPS AS (
      SELECT /*+ MATERIALIZE */ O.*
      FROM   MEGA.CCS_VW_ESTAT_SETOR_OPER O
      WHERE  O.SETOR = pSETOR
        AND  (O.DT_PCP BETWEEN vINI AND vFIM OR O.CIC_SALDO > 0)
    ),
    -- [2026-12-02 - RONALDO FAJAN] ritmo da maquina: media dos dias trabalhados em 30 dias; na injecao, injetora com
    -- menos de 5 dias trabalhados usa a capacidade cadastrada (pedido do usuario: a Inj. 02 tinha 1 dia e ritmo 240,
    -- a cota do dia ficava 271 para 3.041 apontados). MEDIA = ritmo das contas; MEDIA_HIST = media real (exibicao).
    RATE0 AS (
      SELECT A.MAQ, SUM(A.CIC) / COUNT(DISTINCT A.DIA) MEDIA, COUNT(DISTINCT A.DIA) DIAS
      FROM   MEGA.CCS_VW_ESTAT_SETOR_APT A
      WHERE  A.SETOR = pSETOR AND A.DT >= vHOJE - cJANELA AND A.DT < vHOJE
      GROUP BY A.MAQ
    ),
    RATE AS (
      SELECT R.MAQ, R.MEDIA, R.DIAS, R.MEDIA MEDIA_HIST
      FROM   RATE0 R
      WHERE  pSETOR NOT IN ('INJ', 'IFB', 'IMB') OR R.DIAS >= 5
      UNION ALL
      SELECT C.MAQ_IN_CODIGO, NVL(NULLIF(C.MAQ_RE_CAP_CICLOS_DIA, 0), 1200), NVL(R.DIAS, 0), R.MEDIA
      FROM   MEGA.PRO_MAQUINACMPESP C, MEGA.PRO_MAQUINA M, RATE0 R
      WHERE  pSETOR IN ('INJ', 'IFB', 'IMB')
        AND  C.MAQ_TAB_IN_CODIGO = 207
        AND  C.MAQ_PAD_IN_CODIGO = 1
        AND  C.MAQ_BO_CICLOS     = 'S'
        AND  M.MAQ_TAB_IN_CODIGO = C.MAQ_TAB_IN_CODIGO
        AND  M.MAQ_PAD_IN_CODIGO = C.MAQ_PAD_IN_CODIGO
        AND  M.MAQ_IN_CODIGO     = C.MAQ_IN_CODIGO
        AND  M.CEL_IN_CODIGO     = 101
        AND  R.MAQ (+)           = C.MAQ_IN_CODIGO
        AND  NVL(R.DIAS, 0)      < 5
    ),
    PREV AS (
      SELECT /*+ MATERIALIZE */ F.*,
             CASE WHEN F.MEDIA > 0 THEN MEGA.CCS_PCK_ESTAT_SETOR.F_DATA_PREVISTA(F.CUM / F.MEDIA, pSETOR) END TERMINO
      FROM  (SELECT O.*, R.MEDIA,
                    SUM(O.CIC_SALDO) OVER (PARTITION BY O.MAQ
                                           ORDER BY O.DT_PCP, NVL(O.PRIOR_SEQ, 999999), O.ORD, O.PLF
                                           ROWS UNBOUNDED PRECEDING) CUM
             FROM   OPS O, RATE R
             WHERE  O.CIC_SALDO > 0
               AND  R.MAQ (+) = O.MAQ) F
    ),
    -- [2026-12-01] PROGRAMADO = COTA PELO RITMO DA INJETORA. Operacoes de injecao com Data PCP ate o fim do
    -- periodo (ultimos 90 dias) cuja janela Data PCP..fim planejado cruza o periodo; cota do dia =
    -- media da injetora x peso do dia, ate completar o necessario. Direto das tabelas (rapido).
    PLN0 AS (
      SELECT /*+ MATERIALIZE */ PP.ORG_IN_CODIGO ORG, PP.ORD_SEQ_IN_CODIGO SEQ, PP.ORD_IN_CODIGO ORD,
             PP.PLF_IN_SQOPERACAO PLF, PP.MAQ_IN_CODIGO MAQ,
             NVL(PP.POD_RE_QTDENECESSARIA, 0) / PP.TMP_RE_FATOREXEC / NVL((SELECT F.FAM_IN_N FROM MEGA.CCS_TB_INJ_OPER_FAMILIA F WHERE F.ORD_IN_CODIGO = PP.ORD_IN_CODIGO AND F.PLF_IN_SQOPERACAO = PP.PLF_IN_SQOPERACAO AND F.ORG_IN_CODIGO = PP.ORG_IN_CODIGO AND F.ORD_SEQ_IN_CODIGO = PP.ORD_SEQ_IN_CODIGO), 1) CIC_NEC, NVL((SELECT F.FAM_IN_N FROM MEGA.CCS_TB_INJ_OPER_FAMILIA F WHERE F.ORD_IN_CODIGO = PP.ORD_IN_CODIGO AND F.PLF_IN_SQOPERACAO = PP.PLF_IN_SQOPERACAO AND F.ORG_IN_CODIGO = PP.ORG_IN_CODIGO AND F.ORD_SEQ_IN_CODIGO = PP.ORD_SEQ_IN_CODIGO), 1) FAMN, T.DT_PCP,
             -- [2026-12-02] dia em que saiu da carteira: ordem encerrada (data real) ou operacao encerrada/cancelada
             -- (ultimo apontamento dela); aberta = nulo
             CASE WHEN O.ORD_ST_SITUACAO = 'EN' THEN TRUNC(NVL(O.ORD_DT_ENCERRAMENTO_REAL, T.DT_PCP))
                  WHEN NVL(PP.POD_ST_SITUACAO, 'X') IN ('EN', 'CA')
                  THEN NVL((SELECT TRUNC(MAX(A.APO_DT_APONTAMENTO)) FROM MEGA.PRO_APONTAORDEM A
                            WHERE  A.ORG_IN_CODIGO = PP.ORG_IN_CODIGO AND A.ORD_SEQ_IN_CODIGO = PP.ORD_SEQ_IN_CODIGO
                              AND  A.ORD_IN_CODIGO = PP.ORD_IN_CODIGO AND A.PLF_IN_SQOPERACAO = PP.PLF_IN_SQOPERACAO), T.DT_PCP)
             END ENC_DT,
             T.ORIGEM
      FROM  (SELECT TC.ORG_IN_CODIGO, TC.ORD_SEQ_IN_CODIGO, TC.ORD_IN_CODIGO, TC.PLF_IN_SQOPERACAO, TC.MAQ_IN_CODIGO_DES,
                    MAX(TRUNC(TC.TCT_DT_PREVISTA_PCP)) KEEP (DENSE_RANK LAST ORDER BY TC.TCT_IN_ID) DT_PCP,
                    MAX(NVL(TC.TCT_ST_ORIGEM, 'MANUAL')) KEEP (DENSE_RANK LAST ORDER BY TC.TCT_IN_ID) ORIGEM
             FROM   MEGA.CCS_TB_PROG_ORDEM_TROCA_CT TC
             WHERE  NVL(TC.TCT_ST_ORIGEM, 'X') <> 'REPROG_FILA'
               AND  (TC.ORG_IN_CODIGO, TC.ORD_SEQ_IN_CODIGO, TC.ORD_IN_CODIGO, TC.PLF_IN_SQOPERACAO) IN
                    (SELECT X.ORG_IN_CODIGO, X.ORD_SEQ_IN_CODIGO, X.ORD_IN_CODIGO, X.PLF_IN_SQOPERACAO
                     FROM   MEGA.CCS_TB_PROG_ORDEM_TROCA_CT X
                     WHERE  X.TCT_DT_PREVISTA_PCP >= vINI - 90
                       AND  X.TCT_DT_PREVISTA_PCP <  vFIM + 1)
             GROUP BY TC.ORG_IN_CODIGO, TC.ORD_SEQ_IN_CODIGO, TC.ORD_IN_CODIGO, TC.PLF_IN_SQOPERACAO, TC.MAQ_IN_CODIGO_DES) T,
             MEGA.PRO_PROG_ORDEM PP, MEGA.PRO_MAQUINA M, MEGA.PRO_ORDENS O
      WHERE  T.DT_PCP BETWEEN vINI - 90 AND vFIM
        AND  PP.ORG_IN_CODIGO     = T.ORG_IN_CODIGO
        AND  PP.ORD_SEQ_IN_CODIGO = T.ORD_SEQ_IN_CODIGO
        AND  PP.ORD_IN_CODIGO     = T.ORD_IN_CODIGO
        AND  PP.PLF_IN_SQOPERACAO = T.PLF_IN_SQOPERACAO
        AND  PP.MAQ_IN_CODIGO     = T.MAQ_IN_CODIGO_DES
        AND  PP.OPR_IN_CODIGO     = vOPR
        AND  PP.TMP_RE_FATOREXEC  > 1
        AND  PP.MAQ_IN_CODIGO NOT IN (10101, 10201)
        AND  M.MAQ_TAB_IN_CODIGO  = PP.MAQ_TAB_IN_CODIGO
        AND  M.MAQ_PAD_IN_CODIGO  = PP.MAQ_PAD_IN_CODIGO
        AND  M.MAQ_IN_CODIGO      = PP.MAQ_IN_CODIGO
        AND  M.CEL_IN_CODIGO      = vCEL
          AND  (pSETOR NOT IN ('IFB', 'IMB')   -- [2026-12-02] grupo da injetora (FB x MB)
                OR pSETOR = CASE WHEN M.MAQ_IN_CODIGO IN (SELECT G.MAQ_IN_CODIGO FROM MEGA.CCS_TB_INJ_GRUPO G WHERE G.GRU_ST_GRUPO = 'MB')
                                 THEN 'IMB' ELSE 'IFB' END)
        AND  O.ORG_IN_CODIGO      = PP.ORG_IN_CODIGO
        AND  O.ORD_SEQ_IN_CODIGO  = PP.ORD_SEQ_IN_CODIGO
        AND  O.ORD_IN_CODIGO      = PP.ORD_IN_CODIGO
        AND  O.ORD_ST_SITUACAO   <> 'CA'
        AND  pSETOR <> 'MET'
      -- [2026-12-01] Metalizacao: "Data PCP" = liberacao pela montagem (CCS_VW_ESTAT_MET_OPER)
      UNION ALL
      SELECT O.ORG, O.SEQ, O.ORD, O.PLF, O.MAQ, O.CIC_NEC, 1 FAMN, O.DT_PCP,
             -- [2026-12-02] saiu do saldo: 1o apontamento da pesagem da expedicao (op. 205) ou operacao/ordem encerrada
             LEAST(NVL((SELECT TRUNC(MIN(A.APO_DT_APONTAMENTO)) FROM MEGA.PRO_APONTAORDEM A, MEGA.PRO_PROG_ORDEM P5
                        WHERE  P5.ORG_IN_CODIGO = O.ORG AND P5.ORD_TAB_IN_CODIGO = 218 AND P5.ORD_SEQ_IN_CODIGO = O.SEQ
                          AND  P5.ORD_IN_CODIGO = O.ORD AND P5.OPR_IN_CODIGO = 205
                          AND  A.ORG_IN_CODIGO = P5.ORG_IN_CODIGO AND A.ORD_SEQ_IN_CODIGO = P5.ORD_SEQ_IN_CODIGO
                          AND  A.ORD_IN_CODIGO = P5.ORD_IN_CODIGO AND A.PLF_IN_SQOPERACAO = P5.PLF_IN_SQOPERACAO
                          AND  NVL(A.APO_RE_QUANTIDADE, 0) > 0), DATE '9999-12-31'),
                   CASE WHEN O.SIT = 'EN' OR NVL(O.SIT_OPR, 'X') IN ('EN', 'CA')
                        THEN NVL((SELECT TRUNC(MAX(A.APO_DT_APONTAMENTO)) FROM MEGA.PRO_APONTAORDEM A
                                  WHERE  A.ORG_IN_CODIGO = O.ORG AND A.ORD_SEQ_IN_CODIGO = O.SEQ
                                    AND  A.ORD_IN_CODIGO = O.ORD AND A.PLF_IN_SQOPERACAO = O.PLF), O.DT_PCP)
                        ELSE DATE '9999-12-31' END) ENC_DT,
             CAST(NULL AS VARCHAR2(30)) ORIGEM
      FROM   MEGA.CCS_VW_ESTAT_MET_OPER O
      WHERE  pSETOR = 'MET'
        AND  O.DT_PCP BETWEEN vINI - 90 AND vFIM
    ),
    PLN AS (
      SELECT /*+ MATERIALIZE */ P.*, R.MEDIA / P.FAMN MEDIA,
             CASE WHEN R.MEDIA > 0 THEN MEGA.CCS_PCK_ESTAT_SETOR.F_DATA_FIM(P.DT_PCP, P.CIC_NEC * P.FAMN / R.MEDIA, pSETOR)
                  ELSE P.DT_PCP END FIM_PLAN
      FROM   PLN0 P, RATE R
      WHERE  R.MAQ (+) = P.MAQ
    ),
    DQ AS (
      SELECT vINI + LEVEL - 1 DIA FROM DUAL CONNECT BY LEVEL <= vFIM - vINI + 1
    ),
    QUO AS (
      SELECT /*+ MATERIALIZE */ DQ.DIA, P.ORG, P.SEQ, P.ORD, P.PLF, P.MAQ, P.ORIGEM, P.ENC_DT,
             CASE WHEN P.DT_PCP = DQ.DIA THEN 'N' ELSE 'C' END TIPO,
             CASE WHEN P.MEDIA > 0
                  THEN GREATEST(0, LEAST(P.CIC_NEC - P.MEDIA * MEGA.CCS_PCK_ESTAT_SETOR.F_SOMA_PESO(P.DT_PCP, DQ.DIA - 1, pSETOR),
                                         P.MEDIA * MEGA.CCS_PCK_ESTAT_SETOR.F_PESO_DIA(DQ.DIA, pSETOR)))
                  ELSE P.CIC_NEC END QUOTA
      FROM   PLN P, DQ
      WHERE  DQ.DIA BETWEEN P.DT_PCP AND P.FIM_PLAN
    ),
    -- [2026-12-02 - RONALDO FAJAN] PROGRAMACAO ATRASADA DO DIA (pedido do usuario: programado do dia = atrasado +
    -- programado do dia). Atrasado na entrada do dia D = saldo, no inicio de D, das operacoes com o fim planejado
    -- vencido (FIM_PLAN < D) e ainda na carteira (nao encerradas antes de D). Montagem: nos dias com plano da fila
    -- automatica (troca CRIA_FILA/REPROG_FILA/CONFIRMA_FILA para o dia), so as atrasadas que a fila colocou
    -- naquele dia - o plano ja vem limitado pela capacidade do C.T. (parametro).
    VENC AS (
      SELECT /*+ MATERIALIZE */ P.ORG, P.SEQ, P.ORD, P.PLF, P.MAQ, P.CIC_NEC, P.FIM_PLAN,
             CASE WHEN P.ENC_DT < DATE '9999-12-31' THEN P.ENC_DT END ENC_DT
      FROM   PLN P
      WHERE  P.FIM_PLAN < vFIM
        AND  NVL(P.ENC_DT, DATE '9999-12-31') >= vINI
    ),
    APH AS (
      SELECT /*+ MATERIALIZE */ A.ORG, A.SEQ, A.ORD, A.PLF, A.DIA, SUM(A.CIC) CIC
      FROM   MEGA.CCS_VW_ESTAT_SETOR_APT A, VENC V
      WHERE  A.SETOR = pSETOR AND A.DT >= vINI - 120 AND A.DT < vFIM
        AND  A.ORG = V.ORG AND A.SEQ = V.SEQ AND A.ORD = V.ORD AND A.PLF = V.PLF
      GROUP BY A.ORG, A.SEQ, A.ORD, A.PLF, A.DIA
    ),
    -- plano do dia D = ultima troca da operacao feita ate o fim de D (dia passado = plano que valia naquele dia;
    -- dia futuro = plano atual). Uma ordem reprogramada varias vezes conta so no dia do plano mais recente.
    FPLAN AS (
      SELECT /*+ MATERIALIZE */ DISTINCT TRUNC(TC.TCT_DT_PREVISTA_PCP) DIA, TC.ORG_IN_CODIGO ORG, TC.ORD_SEQ_IN_CODIGO SEQ,
             TC.ORD_IN_CODIGO ORD, TC.PLF_IN_SQOPERACAO PLF,
             CASE WHEN TC.TCT_ST_ORIGEM IN ('CRIA_FILA', 'REPROG_FILA', 'CONFIRMA_FILA') THEN 'S' ELSE 'N' END DA_FILA
      FROM   MEGA.CCS_TB_PROG_ORDEM_TROCA_CT TC
      WHERE  pSETOR = 'MON'
        AND  TC.MAQ_IN_CODIGO_DES = 1020101
        AND  TC.TCT_DT_PREVISTA_PCP >= vINI
        AND  TC.TCT_DT_PREVISTA_PCP <  vFIM + 1
        AND  NOT EXISTS (SELECT 1 FROM MEGA.CCS_TB_PROG_ORDEM_TROCA_CT T2
                         WHERE  T2.ORG_IN_CODIGO     = TC.ORG_IN_CODIGO
                           AND  T2.ORD_SEQ_IN_CODIGO = TC.ORD_SEQ_IN_CODIGO
                           AND  T2.ORD_IN_CODIGO     = TC.ORD_IN_CODIGO
                           AND  T2.PLF_IN_SQOPERACAO = TC.PLF_IN_SQOPERACAO
                           AND  T2.TCT_IN_ID         > TC.TCT_IN_ID
                           AND  T2.TCT_DT_TROCA      < TRUNC(TC.TCT_DT_PREVISTA_PCP) + 1)
    ),
    ATRD AS (
      SELECT /*+ MATERIALIZE */ DQ.DIA, V.ORD, CASE WHEN pSETOR IN ('INJ', 'IFB', 'IMB') THEN V.MAQ ELSE 0 END MAQ,
             GREATEST(V.CIC_NEC - NVL((SELECT SUM(H.CIC) FROM APH H
                                        WHERE H.ORG = V.ORG AND H.SEQ = V.SEQ AND H.ORD = V.ORD AND H.PLF = V.PLF
                                          AND H.DIA < DQ.DIA), 0), 0) SALDO
      FROM   DQ, VENC V
      WHERE  V.FIM_PLAN < DQ.DIA
        AND  (V.ENC_DT IS NULL OR V.ENC_DT >= DQ.DIA)
        AND  (pSETOR <> 'MON'
              OR NOT EXISTS (SELECT 1 FROM FPLAN F WHERE F.DIA = DQ.DIA AND F.DA_FILA = 'S')
              OR EXISTS (SELECT 1 FROM FPLAN F
                         WHERE F.DIA = DQ.DIA AND F.ORG = V.ORG AND F.SEQ = V.SEQ AND F.ORD = V.ORD AND F.PLF = V.PLF))
    ),
    -- [2026-12-02 - RONALDO FAJAN] "programacao conforme o parametro" (usuario): do atrasado, entra no dia so o que
    -- cabe na FOLGA de capacidade depois do programado do dia - Injecao por injetora (media 30 dias da injetora x
    -- peso do dia), Montagem/Metalizacao pelo parametro do C.T. (dias uteis) ou pela media. Montagem em dia com plano
    -- da fila: a fila ja limitou, entra tudo o que ela colocou. O atrasado total (sem limite) sai a parte.
    ATRM AS (
      SELECT A.DIA, A.MAQ, SUM(A.SALDO) SALDO
      FROM   ATRD A
      GROUP BY A.DIA, A.MAQ
    ),
    QUOM AS (
      SELECT Q.DIA, CASE WHEN pSETOR IN ('INJ', 'IFB', 'IMB') THEN Q.MAQ ELSE 0 END MAQ, SUM(Q.QUOTA) PROG
      FROM   QUO Q
      GROUP BY Q.DIA, CASE WHEN pSETOR IN ('INJ', 'IFB', 'IMB') THEN Q.MAQ ELSE 0 END
    ),
    ATRC AS (
      SELECT /*+ MATERIALIZE */ A.DIA, A.MAQ, A.SALDO,
             CASE WHEN pSETOR = 'MON' AND EXISTS (SELECT 1 FROM FPLAN F WHERE F.DIA = A.DIA AND F.DA_FILA = 'S') THEN A.SALDO
                  ELSE LEAST(A.SALDO, GREATEST(
                         CASE WHEN pSETOR IN ('INJ', 'IFB', 'IMB') THEN NVL(R.MEDIA, 0) * MEGA.CCS_PCK_ESTAT_SETOR.F_PESO_DIA(A.DIA, pSETOR)
                              WHEN vCAP_PARAM > 0 THEN CASE WHEN MEGA.CCS_PCK_SEQ_FILA.F_DIA_UTIL(A.DIA) = 'S' THEN vCAP_PARAM ELSE 0 END
                              ELSE vMEDIA * MEGA.CCS_PCK_ESTAT_SETOR.F_PESO_DIA(A.DIA, pSETOR) END
                         - NVL(Q.PROG, 0), 0)) END ATR_CAP
      FROM   ATRM A, QUOM Q, RATE R
      WHERE  Q.DIA (+) = A.DIA
        AND  Q.MAQ (+) = A.MAQ
        AND  R.MAQ (+) = A.MAQ
    ),
    -- [2026-12-02 - RONALDO FAJAN] Montagem: dia com plano da fila automatica = a ALOCACAO que a fila fez naquele dia
    -- (CCS_TB_SEQ_FILA_DIA_ALOC, geracao real mais recente feita ate o fim do dia que alocou algo nele). Uma ordem
    -- grande comeca num dia e continua no outro: o saldo inteiro no dia do inicio inflava o dia (ex.: 04/12 com 614
    -- no grafico x 331 alocados pela fila). Sobra (FLD_IN_ATRASO 0) = programado atrasado; programada para o dia
    -- ou nova (1/2) = programado do dia. Montadas aguardando metalizacao (situacao M) nao entram (sao da Metalizacao).
    FALOCK AS (
      SELECT /*+ MATERIALIZE */ A.ALC_DT_DIA DIA, A.FLD_IN_GERACAO GER, F.ORG_IN_CODIGO ORG, F.ORD_SEQ_IN_CODIGO SEQ, F.ORD_IN_CODIGO ORD,
             F.PLF_IN_SQOPERACAO PLF, F.FLD_IN_ATRASO ATRASO, A.ALC_RE_CICLOS CIC
      FROM   MEGA.CCS_TB_SEQ_FILA_DIA_ALOC A, MEGA.CCS_TB_SEQ_FILA_DIA F
      WHERE  pSETOR = 'MON'
        AND  A.ALC_DT_DIA BETWEEN vINI AND vFIM
        AND  F.FLD_IN_ID = A.FLD_IN_ID
        AND  F.FLD_CH_SITUACAO <> 'M'
        AND  A.FLD_IN_GERACAO = (SELECT MAX(A2.FLD_IN_GERACAO)
                                 FROM   MEGA.CCS_TB_SEQ_FILA_DIA_ALOC A2, MEGA.CCS_TB_SEQ_FILA_DIA F2
                                 WHERE  A2.ALC_DT_DIA = A.ALC_DT_DIA
                                   AND  F2.FLD_IN_ID  = A2.FLD_IN_ID
                                   AND  F2.MAQ_IN_CODIGO_ORI = 10201
                                   AND  NVL(F2.FLD_BO_SIMULACAO, 'N') = 'N'
                                   AND  F2.FLD_DT_GERACAO < A.ALC_DT_DIA + 1)
    ),
    -- liberacao MANUAL (troca sem origem da fila: PCP/supervisor) com Data PCP no dia e fora do plano da fila
    FMAN AS (
      SELECT Q.DIA, SUM(Q.QUOTA) CIC
      FROM   QUO Q
      WHERE  pSETOR = 'MON'
        AND  Q.TIPO = 'N'
        AND  Q.ORIGEM = 'MANUAL'
        -- ainda na carteira no dia (ex.: 99197/99199 encerradas em 04/11 receberam Data PCP 04/12 a mao)
        AND  (Q.ENC_DT IS NULL OR Q.ENC_DT >= Q.DIA)
        -- e fora do plano da fila usado no dia (em qualquer dia desse plano: nao conta duas vezes)
        AND  NOT EXISTS (SELECT 1
                         FROM   MEGA.CCS_TB_SEQ_FILA_DIA F
                         WHERE  F.FLD_IN_GERACAO IN (SELECT K.GER FROM FALOCK K WHERE K.DIA = Q.DIA)
                           AND  F.ORG_IN_CODIGO = Q.ORG AND F.ORD_SEQ_IN_CODIGO = Q.SEQ
                           AND  F.ORD_IN_CODIGO = Q.ORD AND F.PLF_IN_SQOPERACAO = Q.PLF
                           AND  EXISTS (SELECT 1 FROM MEGA.CCS_TB_SEQ_FILA_DIA_ALOC A WHERE A.FLD_IN_ID = F.FLD_IN_ID))
      GROUP BY Q.DIA
    ),
    FALOC AS (
      SELECT K.DIA,
             NVL(SUM(CASE WHEN K.ATRASO = 0 THEN K.CIC END), 0)
               AS ATR,
             NVL(SUM(CASE WHEN K.ATRASO IN (1, 2) THEN K.CIC END), 0)
               + NVL((SELECT M.CIC FROM FMAN M WHERE M.DIA = K.DIA), 0) AS PROG,
             COUNT(DISTINCT CASE WHEN K.ATRASO = 0 THEN K.ORD END) AS ORDS
      FROM   FALOCK K
      GROUP BY K.DIA
    ),
    -- [2026-12-01] classe do apontamento (D do dia / E em andamento / A atrasada / F adiantada / S sem PCP),
    -- buscando o fim planejado so das operacoes apontadas no periodo (a view CCS_VW_ESTAT_INJ_APT_PCP
    -- calcula para todas as operacoes e fica lenta)
    APT0 AS (
      SELECT /*+ MATERIALIZE */ A.*
      FROM   MEGA.CCS_VW_ESTAT_SETOR_APT A
      WHERE  A.SETOR = pSETOR AND A.DT >= vINI AND A.DT < vFIM + 1
    ),
    -- Data PCP (ultima troca com destino = CT atual) e fim planejado direto das tabelas, so para as
    -- operacoes apontadas no periodo (pela view CCS_VW_ESTAT_INJ_OPER o filtro nao entra: 6 s x 2 s)
    APK AS (
      SELECT /*+ MATERIALIZE */ DISTINCT ORG, SEQ, ORD, PLF FROM APT0
    ),
    OPK AS (
      SELECT /*+ MATERIALIZE */ T.ORG, T.SEQ, T.ORD, T.PLF, T.DT_PCP,
             CASE WHEN R.MEDIA > 0 THEN MEGA.CCS_PCK_ESTAT_SETOR.F_DATA_FIM(T.DT_PCP, T.CIC_NEC / R.MEDIA, pSETOR)
                  ELSE T.DT_PCP END FIM_PLAN
      FROM  (SELECT K.ORG, K.SEQ, K.ORD, K.PLF,
                    MAX(TRUNC(TC.TCT_DT_PREVISTA_PCP)) KEEP (DENSE_RANK LAST ORDER BY TC.TCT_IN_ID) DT_PCP,
                    MAX(PP.POD_RE_QTDENECESSARIA / PP.TMP_RE_FATOREXEC) CIC_NEC,
                    MAX(PP.MAQ_IN_CODIGO) MAQ
             FROM   APK K, MEGA.PRO_PROG_ORDEM PP, MEGA.CCS_TB_PROG_ORDEM_TROCA_CT TC
             WHERE  PP.ORG_IN_CODIGO     = K.ORG
               AND  PP.ORD_SEQ_IN_CODIGO = K.SEQ
               AND  PP.ORD_IN_CODIGO     = K.ORD
               AND  PP.PLF_IN_SQOPERACAO = K.PLF
               AND  PP.OPR_IN_CODIGO     = vOPR
               AND  PP.TMP_RE_FATOREXEC  > 1
               AND  PP.MAQ_IN_CODIGO NOT IN (10101, 10201)
               AND  TC.ORG_IN_CODIGO     = PP.ORG_IN_CODIGO
               AND  TC.ORD_SEQ_IN_CODIGO = PP.ORD_SEQ_IN_CODIGO
               AND  TC.ORD_IN_CODIGO     = PP.ORD_IN_CODIGO
               AND  TC.PLF_IN_SQOPERACAO = PP.PLF_IN_SQOPERACAO
               AND  TC.MAQ_IN_CODIGO_DES = PP.MAQ_IN_CODIGO
               AND  NVL(TC.TCT_ST_ORIGEM, 'X') <> 'REPROG_FILA'
             GROUP BY K.ORG, K.SEQ, K.ORD, K.PLF) T,
            RATE R
      WHERE  R.MAQ (+) = T.MAQ
        AND  pSETOR <> 'MET'
      UNION ALL
      SELECT K.ORG, K.SEQ, K.ORD, K.PLF, O.DT_PCP, O.FIM_PLAN
      FROM   APK K, MEGA.CCS_VW_ESTAT_MET_OPER O
      WHERE  pSETOR = 'MET'
        AND  O.ORG = K.ORG AND O.SEQ = K.SEQ AND O.ORD = K.ORD AND O.PLF = K.PLF
    ),
    APC AS (
      SELECT /*+ MATERIALIZE */ A.*, K.DT_PCP, K.FIM_PLAN,
             CASE WHEN K.DT_PCP IS NULL    THEN 'S'
                  WHEN K.DT_PCP = A.DIA    THEN 'D'
                  WHEN K.DT_PCP > A.DIA    THEN 'F'
                  WHEN A.DIA <= K.FIM_PLAN THEN 'E'
                  ELSE 'A' END CLASSE
      FROM   APT0 A, OPK K
      WHERE  K.ORG (+) = A.ORG AND K.SEQ (+) = A.SEQ AND K.ORD (+) = A.ORD AND K.PLF (+) = A.PLF
    ),
    APOP AS (
      SELECT /*+ MATERIALIZE */ A.DIA, A.ORG, A.SEQ, A.ORD, A.PLF, A.CLASSE, SUM(A.CIC) CIC, SUM(A.QTD) QTD
      FROM   APC A
      GROUP BY A.DIA, A.ORG, A.SEQ, A.ORD, A.PLF, A.CLASSE
    ),
    Y AS (
      SELECT D.DIA,
             -- [2026-12-02] Montagem em dia com plano da fila: o programado do dia e o da fila (FALOC)
             NVL((SELECT F.PROG FROM FALOC F WHERE F.DIA = D.DIA),
                 (SELECT NVL(SUM(Q.QUOTA), 0) FROM QUO Q WHERE Q.DIA = D.DIA)) PROG_CIC,
             NVL((SELECT F.PROG FROM FALOC F WHERE F.DIA = D.DIA),
                 (SELECT NVL(SUM(Q.QUOTA), 0) FROM QUO Q WHERE Q.DIA = D.DIA AND Q.TIPO = 'N')) PROG_NOVO_CIC,
             NVL((SELECT 0 FROM FALOC F WHERE F.DIA = D.DIA),
                 (SELECT NVL(SUM(Q.QUOTA), 0) FROM QUO Q WHERE Q.DIA = D.DIA AND Q.TIPO = 'C')) PROG_CONT_CIC,
             (SELECT NVL(SUM(O.CIC_NEC), 0)   FROM OPS O WHERE O.DT_PCP = D.DIA) PROG_INI_CIC,
             (SELECT NVL(SUM(O.NEC), 0)       FROM OPS O WHERE O.DT_PCP = D.DIA) PROG_PECAS,
             (SELECT COUNT(*)                 FROM OPS O WHERE O.DT_PCP = D.DIA) PROG_OPS,
             (SELECT NVL(SUM(A.CIC), 0)       FROM APOP A WHERE A.DIA = D.DIA) REAL_CIC,
             (SELECT NVL(SUM(A.QTD), 0)       FROM APOP A WHERE A.DIA = D.DIA) REAL_PECAS,
             (SELECT NVL(SUM(A.CIC), 0)       FROM APOP A WHERE A.DIA = D.DIA AND A.CLASSE = 'D') REAL_DIA_CIC,
             (SELECT NVL(SUM(A.CIC), 0)       FROM APOP A WHERE A.DIA = D.DIA AND A.CLASSE = 'E') REAL_AND_CIC,
             (SELECT NVL(SUM(A.CIC), 0)       FROM APOP A WHERE A.DIA = D.DIA AND A.CLASSE = 'A') REAL_ATR_CIC,
             (SELECT COUNT(DISTINCT A.ORD)    FROM APOP A WHERE A.DIA = D.DIA AND A.CLASSE = 'A') REAL_ATR_ORDENS,
             (SELECT NVL(SUM(A.CIC), 0)       FROM APOP A WHERE A.DIA = D.DIA AND A.CLASSE IN ('F', 'S')) REAL_OUT_CIC,
             (SELECT NVL(SUM(LEAST(A.CIC, O.CIC_NEC)), 0)
                FROM OPS O, APOP A
               WHERE O.DT_PCP = D.DIA AND A.DIA = D.DIA
                 AND A.ORG = O.ORG AND A.SEQ = O.SEQ AND A.ORD = O.ORD AND A.PLF = O.PLF) REAL_PROG_CIC,
             (SELECT NVL(SUM(O.CIC_FEITO), 0) FROM OPS O WHERE O.DT_PCP = D.DIA) FEITO_CIC,
             (SELECT NVL(SUM(O.CIC_SALDO), 0) FROM OPS O WHERE O.DT_PCP = D.DIA) SALDO_CIC,
             (SELECT COUNT(*) FROM PREV P WHERE P.DT_PCP = D.DIA AND P.TERMINO > P.FIM_PLAN) OPS_ATRASAM,
             (SELECT MAX(P.TERMINO) FROM PREV P WHERE P.DT_PCP = D.DIA) PREV_TERMINO,
             vMEDIA * MEGA.CCS_PCK_ESTAT_SETOR.F_PESO_DIA(D.DIA, pSETOR) CAP_CIC,
             -- [2026-12-02] programacao atrasada do dia, plano da fila e linha de capacidade
             NVL((SELECT F.ATR FROM FALOC F WHERE F.DIA = D.DIA),
                 (SELECT NVL(SUM(A.ATR_CAP), 0) FROM ATRC A WHERE A.DIA = D.DIA)) PROG_ATR_CIC,
             (SELECT NVL(SUM(A.SALDO), 0)         FROM ATRD A WHERE A.DIA = D.DIA) PROG_ATR_TOT_CIC,
             NVL((SELECT F.ORDS FROM FALOC F WHERE F.DIA = D.DIA),
                 (SELECT COUNT(DISTINCT A.ORD) FROM ATRD A WHERE A.DIA = D.DIA AND A.SALDO > 0)) PROG_ATR_ORDENS,
             (SELECT MAX('S') FROM FALOC F WHERE F.DIA = D.DIA) FILA_DIA,
             CASE WHEN vCAP_PARAM > 0
                  THEN CASE WHEN MEGA.CCS_PCK_SEQ_FILA.F_DIA_UTIL(D.DIA) = 'S' THEN vCAP_PARAM ELSE 0 END
                  ELSE vMEDIA * MEGA.CCS_PCK_ESTAT_SETOR.F_PESO_DIA(D.DIA, pSETOR) END CAP_LINHA_CIC
      FROM   D
    )
    SELECT Y.DIA,
           CASE Y.DIA - TRUNC(Y.DIA, 'IW') WHEN 0 THEN 'SEG' WHEN 1 THEN 'TER' WHEN 2 THEN 'QUA'
                WHEN 3 THEN 'QUI' WHEN 4 THEN 'SEX' WHEN 5 THEN 'SAB' ELSE 'DOM' END DIA_SEMANA,
           Y.PROG_OPS, ROUND(Y.PROG_CIC, 1) PROG_CIC, ROUND(Y.PROG_NOVO_CIC, 1) PROG_NOVO_CIC,
           ROUND(Y.PROG_CONT_CIC, 1) PROG_CONT_CIC, ROUND(Y.PROG_INI_CIC, 1) PROG_INI_CIC, Y.PROG_PECAS,
           ROUND(Y.REAL_CIC, 1) REAL_CIC, Y.REAL_PECAS, ROUND(Y.REAL_PROG_CIC, 1) REAL_PROG_CIC, ROUND(Y.FEITO_CIC, 1) FEITO_CIC, ROUND(Y.SALDO_CIC, 1) SALDO_CIC,
           ROUND(Y.REAL_DIA_CIC, 1) REAL_DIA_CIC, ROUND(Y.REAL_AND_CIC, 1) REAL_AND_CIC, ROUND(Y.REAL_ATR_CIC, 1) REAL_ATR_CIC, Y.REAL_ATR_ORDENS, ROUND(Y.REAL_OUT_CIC, 1) REAL_OUT_CIC,
           CASE WHEN Y.REAL_CIC > 0 THEN ROUND(Y.REAL_ATR_CIC / Y.REAL_CIC * 100, 1) END ATR_PCT,
           CASE WHEN Y.PROG_CIC > 0 THEN ROUND((Y.REAL_DIA_CIC + Y.REAL_AND_CIC) / Y.PROG_CIC * 100, 1) END ATING_PCT,
           ROUND(Y.REAL_DIA_CIC + Y.REAL_AND_CIC, 1) REAL_DOPROG_CIC,
           ROUND(Y.REAL_ATR_CIC + Y.REAL_OUT_CIC, 1) REAL_NPROG_CIC,
           CASE WHEN Y.PROG_CIC > 0 THEN ROUND(Y.REAL_CIC      / Y.PROG_CIC * 100, 1) END ATING_TOTAL_PCT,
           CASE WHEN Y.PROG_INI_CIC > 0 THEN ROUND(Y.REAL_PROG_CIC / Y.PROG_INI_CIC * 100, 1) END ADER_PCT,
           CASE WHEN Y.PROG_INI_CIC > 0 THEN ROUND(Y.FEITO_CIC     / Y.PROG_INI_CIC * 100, 1) END CONCL_PCT,
           ROUND(Y.CAP_CIC, 1) CAP_CIC,
           ROUND(CASE WHEN Y.DIA < vHOJE THEN Y.REAL_CIC
                      WHEN Y.DIA = vHOJE THEN Y.REAL_CIC + Y.CAP_CIC * (1 - vFRAC) END, 1) PROJ_CIC,
           Y.OPS_ATRASAM, Y.PREV_TERMINO,
           -- [2026-12-02] carga do dia = atrasado na entrada + programado do dia (cota); atingimento da carga = total apontado / carga
           ROUND(Y.PROG_ATR_CIC, 1) PROG_ATR_CIC, Y.PROG_ATR_ORDENS, ROUND(Y.PROG_ATR_TOT_CIC, 1) PROG_ATR_TOT_CIC,
           ROUND(Y.PROG_CIC + Y.PROG_ATR_CIC, 1) PROG_TOTAL_CIC,
           CASE WHEN Y.PROG_CIC + Y.PROG_ATR_CIC > 0 THEN ROUND(Y.REAL_CIC / (Y.PROG_CIC + Y.PROG_ATR_CIC) * 100, 1) END ATING_CARGA_PCT,
           NVL(Y.FILA_DIA, 'N') FILA_DIA, ROUND(Y.CAP_LINHA_CIC, 1) CAP_LINHA_CIC,
           CASE WHEN Y.PROG_CIC = 0 THEN 'SEM PROGRAMACAO'
                -- [2026-12-01] desempenho do dia = so o realizado das programadas para o proprio dia
                WHEN Y.DIA < vHOJE THEN CASE WHEN Y.REAL_DIA_CIC + Y.REAL_AND_CIC >= Y.PROG_CIC THEN 'ATINGIU' ELSE 'ABAIXO DO PROGRAMADO' END
                WHEN Y.DIA = vHOJE THEN CASE WHEN Y.REAL_DIA_CIC + Y.REAL_AND_CIC + Y.CAP_CIC * (1 - vFRAC) >= Y.PROG_CIC
                                             THEN 'NO RITMO' ELSE 'ABAIXO DO RITMO' END
                WHEN Y.SALDO_CIC = 0 THEN 'CONCLUIDO'
                WHEN Y.OPS_ATRASAM > 0 THEN 'RISCO - ' || Y.OPS_ATRASAM || ' OP. ATRASAM'
                WHEN Y.PROG_CIC > Y.CAP_CIC THEN 'ACIMA DA CAPACIDADE'
                ELSE 'OK'
           END STATUS
    FROM   Y
    ORDER BY Y.DIA;
  END P_SETOR_DIAS;

  PROCEDURE P_SETOR_MAQUINAS(pSETOR VARCHAR2, pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
    -- [2026-12-01] parametros do setor
    vOPR       NUMBER := CASE pSETOR WHEN 'MON' THEN 103   WHEN 'MET' THEN 107 ELSE 102   END;   -- operacao do setor
    vCEL       NUMBER := CASE pSETOR WHEN 'MON' THEN 102   WHEN 'MET' THEN 102 ELSE 101   END;   -- celula (setor)
    vREPR      NUMBER := CASE pSETOR WHEN 'MON' THEN 10201 WHEN 'MET' THEN -1  ELSE 10101 END;   -- CT representativo (MET nao tem)
    vINI  DATE;
    vFIM  DATE;
    vHOJE DATE := TRUNC(SYSDATE);
  BEGIN
    P_PERIODO(pDTINI, pDTFIM, vINI, vFIM);
    P_PREPARA(pSETOR);

    OPEN pRESULT FOR
    WITH OPS AS (
      SELECT /*+ MATERIALIZE */ O.*
      FROM   MEGA.CCS_VW_ESTAT_SETOR_OPER O
      WHERE  O.SETOR = pSETOR
        AND  (O.DT_PCP BETWEEN vINI AND vFIM OR O.CIC_SALDO > 0)
    ),
    -- [2026-12-02 - RONALDO FAJAN] ritmo da maquina: media dos dias trabalhados em 30 dias; na injecao, injetora com
    -- menos de 5 dias trabalhados usa a capacidade cadastrada (pedido do usuario: a Inj. 02 tinha 1 dia e ritmo 240,
    -- a cota do dia ficava 271 para 3.041 apontados). MEDIA = ritmo das contas; MEDIA_HIST = media real (exibicao).
    RATE0 AS (
      SELECT A.MAQ, SUM(A.CIC) / COUNT(DISTINCT A.DIA) MEDIA, COUNT(DISTINCT A.DIA) DIAS
      FROM   MEGA.CCS_VW_ESTAT_SETOR_APT A
      WHERE  A.SETOR = pSETOR AND A.DT >= vHOJE - cJANELA AND A.DT < vHOJE
      GROUP BY A.MAQ
    ),
    RATE AS (
      SELECT R.MAQ, R.MEDIA, R.DIAS, R.MEDIA MEDIA_HIST
      FROM   RATE0 R
      WHERE  pSETOR NOT IN ('INJ', 'IFB', 'IMB') OR R.DIAS >= 5
      UNION ALL
      SELECT C.MAQ_IN_CODIGO, NVL(NULLIF(C.MAQ_RE_CAP_CICLOS_DIA, 0), 1200), NVL(R.DIAS, 0), R.MEDIA
      FROM   MEGA.PRO_MAQUINACMPESP C, MEGA.PRO_MAQUINA M, RATE0 R
      WHERE  pSETOR IN ('INJ', 'IFB', 'IMB')
        AND  C.MAQ_TAB_IN_CODIGO = 207
        AND  C.MAQ_PAD_IN_CODIGO = 1
        AND  C.MAQ_BO_CICLOS     = 'S'
        AND  M.MAQ_TAB_IN_CODIGO = C.MAQ_TAB_IN_CODIGO
        AND  M.MAQ_PAD_IN_CODIGO = C.MAQ_PAD_IN_CODIGO
        AND  M.MAQ_IN_CODIGO     = C.MAQ_IN_CODIGO
        AND  M.CEL_IN_CODIGO     = 101
        AND  R.MAQ (+)           = C.MAQ_IN_CODIGO
        AND  NVL(R.DIAS, 0)      < 5
    ),
    PREV AS (
      SELECT /*+ MATERIALIZE */ F.*,
             CASE WHEN F.MEDIA > 0 THEN MEGA.CCS_PCK_ESTAT_SETOR.F_DATA_PREVISTA(F.CUM / F.MEDIA, pSETOR) END TERMINO
      FROM  (SELECT O.*, R.MEDIA,
                    SUM(O.CIC_SALDO) OVER (PARTITION BY O.MAQ
                                           ORDER BY O.DT_PCP, NVL(O.PRIOR_SEQ, 999999), O.ORD, O.PLF
                                           ROWS UNBOUNDED PRECEDING) CUM
             FROM   OPS O, RATE R
             WHERE  O.CIC_SALDO > 0
               AND  R.MAQ (+) = O.MAQ) F
    ),
    -- [2026-12-01] PROGRAMADO = COTA PELO RITMO DA INJETORA. Operacoes de injecao com Data PCP ate o fim do
    -- periodo (ultimos 90 dias) cuja janela Data PCP..fim planejado cruza o periodo; cota do dia =
    -- media da injetora x peso do dia, ate completar o necessario. Direto das tabelas (rapido).
    PLN0 AS (
      SELECT /*+ MATERIALIZE */ PP.ORG_IN_CODIGO ORG, PP.ORD_SEQ_IN_CODIGO SEQ, PP.ORD_IN_CODIGO ORD,
             PP.PLF_IN_SQOPERACAO PLF, PP.MAQ_IN_CODIGO MAQ,
             NVL(PP.POD_RE_QTDENECESSARIA, 0) / PP.TMP_RE_FATOREXEC / NVL((SELECT F.FAM_IN_N FROM MEGA.CCS_TB_INJ_OPER_FAMILIA F WHERE F.ORD_IN_CODIGO = PP.ORD_IN_CODIGO AND F.PLF_IN_SQOPERACAO = PP.PLF_IN_SQOPERACAO AND F.ORG_IN_CODIGO = PP.ORG_IN_CODIGO AND F.ORD_SEQ_IN_CODIGO = PP.ORD_SEQ_IN_CODIGO), 1) CIC_NEC, NVL((SELECT F.FAM_IN_N FROM MEGA.CCS_TB_INJ_OPER_FAMILIA F WHERE F.ORD_IN_CODIGO = PP.ORD_IN_CODIGO AND F.PLF_IN_SQOPERACAO = PP.PLF_IN_SQOPERACAO AND F.ORG_IN_CODIGO = PP.ORG_IN_CODIGO AND F.ORD_SEQ_IN_CODIGO = PP.ORD_SEQ_IN_CODIGO), 1) FAMN, T.DT_PCP
      FROM  (SELECT TC.ORG_IN_CODIGO, TC.ORD_SEQ_IN_CODIGO, TC.ORD_IN_CODIGO, TC.PLF_IN_SQOPERACAO, TC.MAQ_IN_CODIGO_DES,
                    MAX(TRUNC(TC.TCT_DT_PREVISTA_PCP)) KEEP (DENSE_RANK LAST ORDER BY TC.TCT_IN_ID) DT_PCP
             FROM   MEGA.CCS_TB_PROG_ORDEM_TROCA_CT TC
             WHERE  NVL(TC.TCT_ST_ORIGEM, 'X') <> 'REPROG_FILA'
               AND  (TC.ORG_IN_CODIGO, TC.ORD_SEQ_IN_CODIGO, TC.ORD_IN_CODIGO, TC.PLF_IN_SQOPERACAO) IN
                    (SELECT X.ORG_IN_CODIGO, X.ORD_SEQ_IN_CODIGO, X.ORD_IN_CODIGO, X.PLF_IN_SQOPERACAO
                     FROM   MEGA.CCS_TB_PROG_ORDEM_TROCA_CT X
                     WHERE  X.TCT_DT_PREVISTA_PCP >= vINI - 90
                       AND  X.TCT_DT_PREVISTA_PCP <  vFIM + 1)
             GROUP BY TC.ORG_IN_CODIGO, TC.ORD_SEQ_IN_CODIGO, TC.ORD_IN_CODIGO, TC.PLF_IN_SQOPERACAO, TC.MAQ_IN_CODIGO_DES) T,
             MEGA.PRO_PROG_ORDEM PP, MEGA.PRO_MAQUINA M, MEGA.PRO_ORDENS O
      WHERE  T.DT_PCP BETWEEN vINI - 90 AND vFIM
        AND  PP.ORG_IN_CODIGO     = T.ORG_IN_CODIGO
        AND  PP.ORD_SEQ_IN_CODIGO = T.ORD_SEQ_IN_CODIGO
        AND  PP.ORD_IN_CODIGO     = T.ORD_IN_CODIGO
        AND  PP.PLF_IN_SQOPERACAO = T.PLF_IN_SQOPERACAO
        AND  PP.MAQ_IN_CODIGO     = T.MAQ_IN_CODIGO_DES
        AND  PP.OPR_IN_CODIGO     = vOPR
        AND  PP.TMP_RE_FATOREXEC  > 1
        AND  PP.MAQ_IN_CODIGO NOT IN (10101, 10201)
        AND  M.MAQ_TAB_IN_CODIGO  = PP.MAQ_TAB_IN_CODIGO
        AND  M.MAQ_PAD_IN_CODIGO  = PP.MAQ_PAD_IN_CODIGO
        AND  M.MAQ_IN_CODIGO      = PP.MAQ_IN_CODIGO
        AND  M.CEL_IN_CODIGO      = vCEL
          AND  (pSETOR NOT IN ('IFB', 'IMB')   -- [2026-12-02] grupo da injetora (FB x MB)
                OR pSETOR = CASE WHEN M.MAQ_IN_CODIGO IN (SELECT G.MAQ_IN_CODIGO FROM MEGA.CCS_TB_INJ_GRUPO G WHERE G.GRU_ST_GRUPO = 'MB')
                                 THEN 'IMB' ELSE 'IFB' END)
        AND  O.ORG_IN_CODIGO      = PP.ORG_IN_CODIGO
        AND  O.ORD_SEQ_IN_CODIGO  = PP.ORD_SEQ_IN_CODIGO
        AND  O.ORD_IN_CODIGO      = PP.ORD_IN_CODIGO
        AND  O.ORD_ST_SITUACAO   <> 'CA'
        AND  pSETOR <> 'MET'
      -- [2026-12-01] Metalizacao: "Data PCP" = liberacao pela montagem (CCS_VW_ESTAT_MET_OPER)
      UNION ALL
      SELECT O.ORG, O.SEQ, O.ORD, O.PLF, O.MAQ, O.CIC_NEC, 1 FAMN, O.DT_PCP
      FROM   MEGA.CCS_VW_ESTAT_MET_OPER O
      WHERE  pSETOR = 'MET'
        AND  O.DT_PCP BETWEEN vINI - 90 AND vFIM
    ),
    PLN AS (
      SELECT /*+ MATERIALIZE */ P.*, R.MEDIA / P.FAMN MEDIA,
             CASE WHEN R.MEDIA > 0 THEN MEGA.CCS_PCK_ESTAT_SETOR.F_DATA_FIM(P.DT_PCP, P.CIC_NEC * P.FAMN / R.MEDIA, pSETOR)
                  ELSE P.DT_PCP END FIM_PLAN
      FROM   PLN0 P, RATE R
      WHERE  R.MAQ (+) = P.MAQ
    ),
    DQ AS (
      SELECT vINI + LEVEL - 1 DIA FROM DUAL CONNECT BY LEVEL <= vFIM - vINI + 1
    ),
    QUO AS (
      SELECT /*+ MATERIALIZE */ DQ.DIA, P.ORG, P.SEQ, P.ORD, P.PLF, P.MAQ,
             CASE WHEN P.DT_PCP = DQ.DIA THEN 'N' ELSE 'C' END TIPO,
             CASE WHEN P.MEDIA > 0
                  THEN GREATEST(0, LEAST(P.CIC_NEC - P.MEDIA * MEGA.CCS_PCK_ESTAT_SETOR.F_SOMA_PESO(P.DT_PCP, DQ.DIA - 1, pSETOR),
                                         P.MEDIA * MEGA.CCS_PCK_ESTAT_SETOR.F_PESO_DIA(DQ.DIA, pSETOR)))
                  ELSE P.CIC_NEC END QUOTA
      FROM   PLN P, DQ
      WHERE  DQ.DIA BETWEEN P.DT_PCP AND P.FIM_PLAN
    ),
    -- [2026-12-01] classe do apontamento (D do dia / E em andamento / A atrasada / F adiantada / S sem PCP),
    -- buscando o fim planejado so das operacoes apontadas no periodo (a view CCS_VW_ESTAT_INJ_APT_PCP
    -- calcula para todas as operacoes e fica lenta)
    APT0 AS (
      SELECT /*+ MATERIALIZE */ A.*
      FROM   MEGA.CCS_VW_ESTAT_SETOR_APT A
      WHERE  A.SETOR = pSETOR AND A.DT >= vINI AND A.DT < vFIM + 1
    ),
    -- Data PCP (ultima troca com destino = CT atual) e fim planejado direto das tabelas, so para as
    -- operacoes apontadas no periodo (pela view CCS_VW_ESTAT_INJ_OPER o filtro nao entra: 6 s x 2 s)
    APK AS (
      SELECT /*+ MATERIALIZE */ DISTINCT ORG, SEQ, ORD, PLF FROM APT0
    ),
    OPK AS (
      SELECT /*+ MATERIALIZE */ T.ORG, T.SEQ, T.ORD, T.PLF, T.DT_PCP,
             CASE WHEN R.MEDIA > 0 THEN MEGA.CCS_PCK_ESTAT_SETOR.F_DATA_FIM(T.DT_PCP, T.CIC_NEC / R.MEDIA, pSETOR)
                  ELSE T.DT_PCP END FIM_PLAN
      FROM  (SELECT K.ORG, K.SEQ, K.ORD, K.PLF,
                    MAX(TRUNC(TC.TCT_DT_PREVISTA_PCP)) KEEP (DENSE_RANK LAST ORDER BY TC.TCT_IN_ID) DT_PCP,
                    MAX(PP.POD_RE_QTDENECESSARIA / PP.TMP_RE_FATOREXEC) CIC_NEC,
                    MAX(PP.MAQ_IN_CODIGO) MAQ
             FROM   APK K, MEGA.PRO_PROG_ORDEM PP, MEGA.CCS_TB_PROG_ORDEM_TROCA_CT TC
             WHERE  PP.ORG_IN_CODIGO     = K.ORG
               AND  PP.ORD_SEQ_IN_CODIGO = K.SEQ
               AND  PP.ORD_IN_CODIGO     = K.ORD
               AND  PP.PLF_IN_SQOPERACAO = K.PLF
               AND  PP.OPR_IN_CODIGO     = vOPR
               AND  PP.TMP_RE_FATOREXEC  > 1
               AND  PP.MAQ_IN_CODIGO NOT IN (10101, 10201)
               AND  TC.ORG_IN_CODIGO     = PP.ORG_IN_CODIGO
               AND  TC.ORD_SEQ_IN_CODIGO = PP.ORD_SEQ_IN_CODIGO
               AND  TC.ORD_IN_CODIGO     = PP.ORD_IN_CODIGO
               AND  TC.PLF_IN_SQOPERACAO = PP.PLF_IN_SQOPERACAO
               AND  TC.MAQ_IN_CODIGO_DES = PP.MAQ_IN_CODIGO
               AND  NVL(TC.TCT_ST_ORIGEM, 'X') <> 'REPROG_FILA'
             GROUP BY K.ORG, K.SEQ, K.ORD, K.PLF) T,
            RATE R
      WHERE  R.MAQ (+) = T.MAQ
        AND  pSETOR <> 'MET'
      UNION ALL
      SELECT K.ORG, K.SEQ, K.ORD, K.PLF, O.DT_PCP, O.FIM_PLAN
      FROM   APK K, MEGA.CCS_VW_ESTAT_MET_OPER O
      WHERE  pSETOR = 'MET'
        AND  O.ORG = K.ORG AND O.SEQ = K.SEQ AND O.ORD = K.ORD AND O.PLF = K.PLF
    ),
    APC AS (
      SELECT /*+ MATERIALIZE */ A.*, K.DT_PCP, K.FIM_PLAN,
             CASE WHEN K.DT_PCP IS NULL    THEN 'S'
                  WHEN K.DT_PCP = A.DIA    THEN 'D'
                  WHEN K.DT_PCP > A.DIA    THEN 'F'
                  WHEN A.DIA <= K.FIM_PLAN THEN 'E'
                  ELSE 'A' END CLASSE
      FROM   APT0 A, OPK K
      WHERE  K.ORG (+) = A.ORG AND K.SEQ (+) = A.SEQ AND K.ORD (+) = A.ORD AND K.PLF (+) = A.PLF
    ),
    APER AS (
      SELECT /*+ MATERIALIZE */ A.MAQ, SUM(A.CIC) CIC, SUM(A.QTD) QTD,
             SUM(CASE WHEN A.CLASSE = 'D' THEN A.CIC ELSE 0 END) CIC_DIA,
             SUM(CASE WHEN A.CLASSE = 'E' THEN A.CIC ELSE 0 END) CIC_AND,
             SUM(CASE WHEN A.CLASSE = 'A' THEN A.CIC ELSE 0 END) CIC_ATR,
             SUM(CASE WHEN A.CLASSE IN ('F', 'S') THEN A.CIC ELSE 0 END) CIC_OUT
      FROM   APC A
      GROUP BY A.MAQ
    ),
    MQ AS (
      SELECT M.MAQ_IN_CODIGO MAQ, M.MAQ_ST_NOME NOME
      FROM   MEGA.PRO_MAQUINA M, MEGA.PRO_MAQUINACMPESP C
      WHERE  M.CEL_IN_CODIGO     = vCEL
        AND  (pSETOR NOT IN ('IFB', 'IMB')   -- [2026-12-02] grupo da injetora (FB x MB)
              OR pSETOR = CASE WHEN M.MAQ_IN_CODIGO IN (SELECT G.MAQ_IN_CODIGO FROM MEGA.CCS_TB_INJ_GRUPO G WHERE G.GRU_ST_GRUPO = 'MB')
                               THEN 'IMB' ELSE 'IFB' END)
        AND  C.MAQ_TAB_IN_CODIGO = M.MAQ_TAB_IN_CODIGO
        AND  C.MAQ_PAD_IN_CODIGO = M.MAQ_PAD_IN_CODIGO
        AND  C.MAQ_IN_CODIGO     = M.MAQ_IN_CODIGO
        AND  C.MAQ_BO_CICLOS     = 'S'
    ),
    -- [2026-12-01] uma passada por base, agrupada por injetora (antes: subconsultas por linha, 8-34 s)
    ZO AS (
      SELECT O.MAQ,
             COUNT(CASE WHEN O.DT_PCP BETWEEN vINI AND vFIM THEN 1 END)                 PROG_OPS,
             NVL(SUM(CASE WHEN O.DT_PCP BETWEEN vINI AND vFIM THEN O.CIC_NEC END), 0)   PROG_INI_CIC,
             NVL(SUM(CASE WHEN O.DT_PCP BETWEEN vINI AND vFIM THEN O.CIC_SALDO END), 0) SALDO_CIC,
             NVL(SUM(CASE WHEN O.DT_PCP < vINI THEN O.CIC_SALDO END), 0)                ATRASO_CIC,
             NVL(SUM(O.CIC_SALDO), 0)                                                   FILA_CIC,
             COUNT(CASE WHEN O.CIC_SALDO > 0 THEN 1 END)                                FILA_OPS
      FROM   OPS O
      GROUP BY O.MAQ
    ),
    ZQ AS (
      SELECT Q.MAQ, SUM(Q.QUOTA) PROG_CIC
      FROM   QUO Q
      GROUP BY Q.MAQ
    ),
    ZP AS (
      SELECT P.MAQ,
             MAX(CASE WHEN P.DT_PCP <= vFIM THEN P.TERMINO END)                                   PREV_FIM_PERIODO,
             MAX(P.TERMINO)                                                                       PREV_FIM_FILA,
             COUNT(CASE WHEN P.DT_PCP BETWEEN vINI AND vFIM AND P.TERMINO > P.FIM_PLAN THEN 1 END) OPS_ATRASAM
      FROM   PREV P
      GROUP BY P.MAQ
    ),
    Z AS (
      SELECT MQ.MAQ, MQ.NOME,
             NVL(ZO.PROG_OPS, 0)   PROG_OPS,
             NVL(ZQ.PROG_CIC, 0)   PROG_CIC,
             NVL(ZO.PROG_INI_CIC, 0) PROG_INI_CIC,
             NVL(AP.CIC, 0)        REAL_CIC,
             NVL(AP.QTD, 0)        REAL_PECAS,
             NVL(AP.CIC_DIA, 0)    REAL_DIA_CIC,
             NVL(AP.CIC_AND, 0)    REAL_AND_CIC,
             NVL(AP.CIC_ATR, 0)    REAL_ATR_CIC,
             NVL(AP.CIC_OUT, 0)    REAL_OUT_CIC,
             NVL(ZO.SALDO_CIC, 0)  SALDO_CIC,
             NVL(ZO.ATRASO_CIC, 0) ATRASO_CIC,
             NVL(ZO.FILA_CIC, 0)   FILA_CIC,
             NVL(ZO.FILA_OPS, 0)   FILA_OPS,
             R.MEDIA_HIST          MEDIA_30D_CIC,
             NVL(R.DIAS, 0)        DIAS_30D,
             ZP.PREV_FIM_PERIODO,
             ZP.PREV_FIM_FILA,
             NVL(ZP.OPS_ATRASAM, 0) OPS_ATRASAM
      FROM   MQ, RATE R, APER AP, ZO, ZP, ZQ
      WHERE  R.MAQ (+)  = MQ.MAQ
        AND  AP.MAQ (+) = MQ.MAQ
        AND  ZO.MAQ (+) = MQ.MAQ
        AND  ZQ.MAQ (+) = MQ.MAQ
        AND  ZP.MAQ (+) = MQ.MAQ
    )
    SELECT Z.MAQ, Z.NOME, Z.PROG_OPS, ROUND(Z.PROG_CIC, 1) PROG_CIC, ROUND(Z.REAL_CIC, 1) REAL_CIC, Z.REAL_PECAS,
           ROUND(Z.REAL_DIA_CIC, 1) REAL_DIA_CIC, ROUND(Z.REAL_AND_CIC, 1) REAL_AND_CIC, ROUND(Z.REAL_ATR_CIC, 1) REAL_ATR_CIC, ROUND(Z.REAL_OUT_CIC, 1) REAL_OUT_CIC,
           CASE WHEN Z.PROG_CIC > 0 THEN ROUND((Z.REAL_DIA_CIC + Z.REAL_AND_CIC) / Z.PROG_CIC * 100, 1) END ATING_PCT,
           ROUND(Z.REAL_DIA_CIC + Z.REAL_AND_CIC, 1) REAL_DOPROG_CIC,
           ROUND(Z.REAL_ATR_CIC + Z.REAL_OUT_CIC, 1) REAL_NPROG_CIC,
           CASE WHEN Z.PROG_CIC > 0 THEN ROUND(Z.REAL_CIC / Z.PROG_CIC * 100, 1) END ATING_TOTAL_PCT,
           ROUND(Z.SALDO_CIC, 1) SALDO_CIC, ROUND(Z.ATRASO_CIC, 1) ATRASO_CIC, Z.FILA_OPS, ROUND(Z.FILA_CIC, 1) FILA_CIC,
           ROUND(Z.MEDIA_30D_CIC, 1) MEDIA_30D_CIC, Z.DIAS_30D,
           CASE WHEN Z.MEDIA_30D_CIC > 0 THEN ROUND(Z.FILA_CIC / Z.MEDIA_30D_CIC, 1) END DIAS_FILA,
           Z.PREV_FIM_PERIODO, Z.PREV_FIM_FILA, Z.OPS_ATRASAM,
           CASE WHEN Z.FILA_CIC = 0 AND Z.PROG_OPS = 0    THEN 'SEM FILA'
                WHEN Z.SALDO_CIC + Z.ATRASO_CIC = 0      THEN 'PERIODO CONCLUIDO'
                WHEN Z.MEDIA_30D_CIC IS NULL             THEN 'SEM MEDIA (30 DIAS)'
                WHEN Z.PREV_FIM_PERIODO <= vFIM          THEN 'FICA PRONTO'
                ELSE 'NAO FICA PRONTO'
           END STATUS
    FROM   Z
    WHERE  Z.PROG_OPS > 0 OR Z.PROG_CIC > 0 OR Z.REAL_CIC > 0 OR Z.FILA_CIC > 0
    ORDER BY Z.MAQ;
  END P_SETOR_MAQUINAS;

  PROCEDURE P_SETOR_ORDENS(pSETOR VARCHAR2, pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
    -- [2026-12-01] parametros do setor
    vOPR       NUMBER := CASE pSETOR WHEN 'MON' THEN 103   WHEN 'MET' THEN 107 ELSE 102   END;   -- operacao do setor
    vCEL       NUMBER := CASE pSETOR WHEN 'MON' THEN 102   WHEN 'MET' THEN 102 ELSE 101   END;   -- celula (setor)
    vREPR      NUMBER := CASE pSETOR WHEN 'MON' THEN 10201 WHEN 'MET' THEN -1  ELSE 10101 END;   -- CT representativo (MET nao tem)
    vINI  DATE;
    vFIM  DATE;
    vHOJE DATE := TRUNC(SYSDATE);
  BEGIN
    P_PERIODO(pDTINI, pDTFIM, vINI, vFIM);
    P_PREPARA(pSETOR);

    OPEN pRESULT FOR
    WITH OPS AS (
      SELECT /*+ MATERIALIZE */ O.*
      FROM   MEGA.CCS_VW_ESTAT_SETOR_OPER O
      WHERE  O.SETOR = pSETOR
        AND  (O.DT_PCP BETWEEN vINI AND vFIM OR O.CIC_SALDO > 0)
    ),
    -- [2026-12-02 - RONALDO FAJAN] ritmo da maquina: media dos dias trabalhados em 30 dias; na injecao, injetora com
    -- menos de 5 dias trabalhados usa a capacidade cadastrada (pedido do usuario: a Inj. 02 tinha 1 dia e ritmo 240,
    -- a cota do dia ficava 271 para 3.041 apontados). MEDIA = ritmo das contas; MEDIA_HIST = media real (exibicao).
    RATE0 AS (
      SELECT A.MAQ, SUM(A.CIC) / COUNT(DISTINCT A.DIA) MEDIA, COUNT(DISTINCT A.DIA) DIAS
      FROM   MEGA.CCS_VW_ESTAT_SETOR_APT A
      WHERE  A.SETOR = pSETOR AND A.DT >= vHOJE - cJANELA AND A.DT < vHOJE
      GROUP BY A.MAQ
    ),
    RATE AS (
      SELECT R.MAQ, R.MEDIA, R.DIAS, R.MEDIA MEDIA_HIST
      FROM   RATE0 R
      WHERE  pSETOR NOT IN ('INJ', 'IFB', 'IMB') OR R.DIAS >= 5
      UNION ALL
      SELECT C.MAQ_IN_CODIGO, NVL(NULLIF(C.MAQ_RE_CAP_CICLOS_DIA, 0), 1200), NVL(R.DIAS, 0), R.MEDIA
      FROM   MEGA.PRO_MAQUINACMPESP C, MEGA.PRO_MAQUINA M, RATE0 R
      WHERE  pSETOR IN ('INJ', 'IFB', 'IMB')
        AND  C.MAQ_TAB_IN_CODIGO = 207
        AND  C.MAQ_PAD_IN_CODIGO = 1
        AND  C.MAQ_BO_CICLOS     = 'S'
        AND  M.MAQ_TAB_IN_CODIGO = C.MAQ_TAB_IN_CODIGO
        AND  M.MAQ_PAD_IN_CODIGO = C.MAQ_PAD_IN_CODIGO
        AND  M.MAQ_IN_CODIGO     = C.MAQ_IN_CODIGO
        AND  M.CEL_IN_CODIGO     = 101
        AND  R.MAQ (+)           = C.MAQ_IN_CODIGO
        AND  NVL(R.DIAS, 0)      < 5
    ),
    PREV AS (
      SELECT /*+ MATERIALIZE */ F.*,
             CASE WHEN F.MEDIA > 0 THEN MEGA.CCS_PCK_ESTAT_SETOR.F_DATA_PREVISTA(F.CUM / F.MEDIA, pSETOR) END TERMINO
      FROM  (SELECT O.ORG, O.SEQ, O.ORD, O.PLF, O.MAQ, O.CIC_SALDO, O.FIM_PLAN, R.MEDIA,
                    SUM(O.CIC_SALDO) OVER (PARTITION BY O.MAQ
                                           ORDER BY O.DT_PCP, NVL(O.PRIOR_SEQ, 999999), O.ORD, O.PLF
                                           ROWS UNBOUNDED PRECEDING) CUM,
                    ROW_NUMBER() OVER (PARTITION BY O.MAQ
                                       ORDER BY O.DT_PCP, NVL(O.PRIOR_SEQ, 999999), O.ORD, O.PLF) POS_FILA
             FROM   OPS O, RATE R
             WHERE  O.CIC_SALDO > 0
               AND  R.MAQ (+) = O.MAQ) F
    ),
    APOP AS (
      SELECT A.ORG, A.SEQ, A.ORD, A.PLF, SUM(A.CIC) CIC
      FROM   MEGA.CCS_VW_ESTAT_SETOR_APT A
      WHERE  A.SETOR = pSETOR AND A.DT >= vINI AND A.DT < vFIM + 1
      GROUP BY A.ORG, A.SEQ, A.ORD, A.PLF
    ),
    -- [2026-12-01] data de entrega UMA vez por ordem listada (chamada direto no SELECT, 3x por linha, a
    -- funcao era reavaliada junto com a view: Montagem passou de 90 s)
    ENT AS (
      SELECT /*+ MATERIALIZE */ K.ORG, K.SEQ, K.ORD,
             MEGA.CCS_PCK_SEQ_FILA.F_DT_ENTREGA(K.ORG, K.SEQ, K.ORD) DT_ENTREGA
      FROM  (SELECT DISTINCT O.ORG, O.SEQ, O.ORD
             FROM   OPS O
             WHERE  O.DT_PCP BETWEEN vINI AND vFIM OR (O.DT_PCP < vINI AND O.CIC_SALDO > 0)) K
    )
    SELECT CASE WHEN O.DT_PCP < vINI THEN 'ANTERIOR' ELSE 'PERIODO' END ORIGEM,
           O.DT_PCP,
           O.FIM_PLAN,
           O.MAQ,
           O.MAQ_NOME,
           O.ORD,
           O.SIT,
           O.ALTERNATIVO,
           O.DESCRICAO,
           O.NEC                         PECAS_NEC,
           LEAST(O.RQ, O.NEC)            PECAS_FEITAS,
           O.PECAS_SALDO,
           O.FAT                         PECAS_CICLO,
           ROUND(O.CIC_NEC, 1)           CIC_NEC,
           ROUND(O.CIC_FEITO, 1)         CIC_FEITO,
           ROUND(NVL(A.CIC, 0), 1)       CIC_PERIODO,
           ROUND(O.CIC_SALDO, 1)         CIC_SALDO,
           CASE WHEN O.CIC_NEC > 0 THEN ROUND(O.CIC_FEITO / O.CIC_NEC * 100, 1) END PCT_CONCL,
           P.POS_FILA,
           ROUND(P.CUM - P.CIC_SALDO, 1) CIC_FILA_ANTES,
           ROUND(P.MEDIA, 1)             MEDIA_MAQ,
           P.TERMINO                     PREV_TERMINO,
           P.TERMINO - O.FIM_PLAN        DIAS_DESVIO,
           -- [2026-12-01] segunda referencia: data de entrega (pedido da ordem ou recebimento da ordem)
           E.DT_ENTREGA,
           CASE WHEN O.CIC_SALDO = 0 THEN NULL
                WHEN P.TERMINO IS NULL OR E.DT_ENTREGA IS NULL THEN NULL
                WHEN P.TERMINO <= E.DT_ENTREGA THEN 'ATENDE'
                ELSE 'NAO ATENDE' END    STATUS_ENTREGA,
           -- [2026-12-01] atrasada = fim planejado (Data PCP + dias necessarios) ja passou
           CASE WHEN O.CIC_SALDO = 0           THEN 'CONCLUIDA'
                WHEN O.FIM_PLAN < vHOJE        THEN 'ATRASADA'
                WHEN P.MEDIA IS NULL           THEN 'SEM MEDIA NA MAQUINA'
                WHEN P.TERMINO > O.FIM_PLAN    THEN 'VAI ATRASAR'
                WHEN O.DT_PCP < vHOJE          THEN 'EM ANDAMENTO'
                ELSE 'NO PRAZO'
           END                           STATUS
    FROM   OPS O, PREV P, APOP A, ENT E
    WHERE  (O.DT_PCP BETWEEN vINI AND vFIM OR (O.DT_PCP < vINI AND O.CIC_SALDO > 0))
      AND  P.ORG (+) = O.ORG AND P.SEQ (+) = O.SEQ AND P.ORD (+) = O.ORD AND P.PLF (+) = O.PLF AND P.MAQ (+) = O.MAQ
      AND  A.ORG (+) = O.ORG AND A.SEQ (+) = O.SEQ AND A.ORD (+) = O.ORD AND A.PLF (+) = O.PLF
      AND  E.ORG (+) = O.ORG AND E.SEQ (+) = O.SEQ AND E.ORD (+) = O.ORD
    ORDER BY O.DT_PCP, O.MAQ, P.POS_FILA NULLS LAST, O.ORD;
  END P_SETOR_ORDENS;

  -- [2026-12-01 - RONALDO FAJAN] Metalizacao "Por etapa" (decisao do usuario): cada CT da cadeia depois da
  -- montagem, em PECAS (o fator de verniz/desgalho costuma ser 1, ciclo nao vale ali):
  --   apontado no periodo, media 30 dias por dia trabalhado do CT e o que esta AGUARDANDO a etapa =
  --   feito na etapa anterior do roteiro da ordem - feito/refugado nesta (ordens abertas).
  --   A desmontagem (op. 104) e opcional e quase nunca apontada: fica fora da cadeia (sem aguardando).
  PROCEDURE P_SETOR_ETAPAS(pSETOR VARCHAR2, pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
    vINI  DATE;
    vFIM  DATE;
    vHOJE DATE := TRUNC(SYSDATE);
  BEGIN
    P_PERIODO(pDTINI, pDTFIM, vINI, vFIM);
    OPEN pRESULT FOR
    WITH ET AS (
      SELECT 0 ETAPA, 1020101 MAQ FROM DUAL UNION ALL
      SELECT 1, 10202 FROM DUAL UNION ALL
      SELECT 2, 10203 FROM DUAL UNION ALL
      SELECT 3, 10204 FROM DUAL UNION ALL
      SELECT 4, 10205 FROM DUAL UNION ALL
      SELECT 5, 10206 FROM DUAL UNION ALL
      SELECT 6, 10207 FROM DUAL UNION ALL
      SELECT 7, 10208 FROM DUAL
    ),
    APP AS (
      SELECT /*+ MATERIALIZE */ AP.MAQ_IN_CODIGO MAQ, SUM(AP.APO_RE_QUANTIDADE) PECAS, COUNT(DISTINCT AP.ORD_IN_CODIGO) ORDENS
      FROM   MEGA.PRO_APONTAORDEM AP
      WHERE  AP.FIL_IN_CODIGO = 900
        AND  AP.MAQ_TAB_IN_CODIGO = 207 AND AP.MAQ_PAD_IN_CODIGO = 1
        AND  AP.MAQ_IN_CODIGO IN (1020101, 10202, 10203, 10204, 10205, 10206, 10207, 10208)
        AND  AP.APO_DT_APONTAMENTO >= vINI AND AP.APO_DT_APONTAMENTO < vFIM + 1
        AND  NVL(AP.APO_RE_QUANTIDADE, 0) > 0
      GROUP BY AP.MAQ_IN_CODIGO
    ),
    A30 AS (
      SELECT /*+ MATERIALIZE */ AP.MAQ_IN_CODIGO MAQ, SUM(AP.APO_RE_QUANTIDADE) / COUNT(DISTINCT TRUNC(AP.APO_DT_APONTAMENTO)) MEDIA,
             COUNT(DISTINCT TRUNC(AP.APO_DT_APONTAMENTO)) DIAS
      FROM   MEGA.PRO_APONTAORDEM AP
      WHERE  AP.FIL_IN_CODIGO = 900
        AND  AP.MAQ_TAB_IN_CODIGO = 207 AND AP.MAQ_PAD_IN_CODIGO = 1
        AND  AP.MAQ_IN_CODIGO IN (1020101, 10202, 10203, 10204, 10205, 10206, 10207, 10208)
        AND  AP.APO_DT_APONTAMENTO >= vHOJE - cJANELA AND AP.APO_DT_APONTAMENTO < vHOJE
        AND  NVL(AP.APO_RE_QUANTIDADE, 0) > 0
      GROUP BY AP.MAQ_IN_CODIGO
    ),
    CH AS (
      SELECT /*+ MATERIALIZE */ PP.ORG_IN_CODIGO ORG, PP.ORD_SEQ_IN_CODIGO SEQ, PP.ORD_IN_CODIGO ORD, PP.PLF_IN_SQOPERACAO PLF,
             PP.MAQ_IN_CODIGO MAQ, NVL(PP.POD_ST_SITUACAO, 'X') SOP,
             NVL(PP.POD_RE_QTDEREAL, 0) RQ, NVL(PP.POD_RE_QTDEREFUGADA, 0) RF
      FROM   MEGA.PRO_ORDENS O, MEGA.PRO_PROG_ORDEM PP
      WHERE  O.ORD_TAB_IN_CODIGO = 218
        AND  O.ORD_ST_SITUACAO NOT IN ('EN', 'CA')
        AND  PP.ORG_IN_CODIGO     = O.ORG_IN_CODIGO
        AND  PP.ORD_TAB_IN_CODIGO = O.ORD_TAB_IN_CODIGO
        AND  PP.ORD_SEQ_IN_CODIGO = O.ORD_SEQ_IN_CODIGO
        AND  PP.ORD_IN_CODIGO     = O.ORD_IN_CODIGO
        AND  PP.MAQ_IN_CODIGO IN (10201, 1020101, 10202, 10203, 10204, 10206, 10207, 10208)
        AND  EXISTS (SELECT 1 FROM MEGA.PRO_PROG_ORDEM P2
                     WHERE P2.ORG_IN_CODIGO = O.ORG_IN_CODIGO AND P2.ORD_TAB_IN_CODIGO = O.ORD_TAB_IN_CODIGO
                       AND P2.ORD_SEQ_IN_CODIGO = O.ORD_SEQ_IN_CODIGO AND P2.ORD_IN_CODIGO = O.ORD_IN_CODIGO
                       AND P2.MAQ_IN_CODIGO = 10203)
    ),
    WIP AS (
      SELECT C.MAQ,
             SUM(GREATEST(C.RQ_ANT - C.RQ - C.RF, 0))                           PECAS,
             COUNT(DISTINCT CASE WHEN C.RQ_ANT - C.RQ - C.RF > 0 THEN C.ORD END) ORDENS
      FROM  (SELECT CH.*, LAG(CH.RQ) OVER (PARTITION BY CH.ORG, CH.SEQ, CH.ORD ORDER BY CH.PLF) RQ_ANT FROM CH) C
      WHERE  C.RQ_ANT IS NOT NULL
        AND  C.SOP NOT IN ('EN', 'CA')
        AND  C.MAQ NOT IN (10201, 1020101)
      GROUP BY C.MAQ
    )
    SELECT ET.ETAPA, ET.MAQ, M.MAQ_ST_NOME NOME,
           NVL(APP.PECAS, 0) REAL_PECAS, NVL(APP.ORDENS, 0) REAL_ORDENS,
           ROUND(A30.MEDIA) MEDIA_30D_PECAS, NVL(A30.DIAS, 0) DIAS_30D,
           CASE WHEN ET.MAQ IN (1020101, 10205) THEN NULL ELSE NVL(W.PECAS, 0) END WIP_PECAS,
           CASE WHEN ET.MAQ IN (1020101, 10205) THEN NULL ELSE NVL(W.ORDENS, 0) END WIP_ORDENS,
           CASE WHEN ET.MAQ NOT IN (1020101, 10205) AND A30.MEDIA > 0 THEN ROUND(NVL(W.PECAS, 0) / A30.MEDIA, 1) END DIAS_FILA,
           CASE WHEN ET.MAQ = 1020101 THEN 'ENTRADA (MONTAGEM)'
                WHEN ET.MAQ = 10205  THEN 'OPCIONAL (SEM FILA)'
                WHEN NVL(W.PECAS, 0) = 0 THEN 'SEM FILA'
                WHEN A30.MEDIA IS NULL THEN 'SEM MEDIA (30 DIAS)'
                WHEN NVL(W.PECAS, 0) / A30.MEDIA > 2 THEN 'ACUMULANDO'
                ELSE 'OK' END STATUS
    FROM   ET, MEGA.PRO_MAQUINA M, APP, A30, WIP W
    WHERE  M.MAQ_TAB_IN_CODIGO = 207 AND M.MAQ_PAD_IN_CODIGO = 1 AND M.MAQ_IN_CODIGO = ET.MAQ
      AND  APP.MAQ (+) = ET.MAQ
      AND  A30.MAQ (+) = ET.MAQ
      AND  W.MAQ (+)   = ET.MAQ
      AND  (ET.MAQ IN (1020101, 10202, 10203, 10204, 10206) OR APP.PECAS > 0 OR A30.MEDIA > 0 OR W.PECAS > 0)
    ORDER BY ET.ETAPA;
  END P_SETOR_ETAPAS;

  -- ================================================================================================
  -- [2026-12-01 - RONALDO FAJAN] EXPEDICAO v2 (pedido do usuario): SEM VALORES. Indicador "o que foi PESADO na
  -- expedicao (virou produto acabado) foi FATURADO?", por ITEM acabado (nao por pedido inteiro).
  --   pesado   = PESAGEM - EXPEDICAO (op. 205, CT 20202) da ordem do item acabado (CCS_VW_ESTAT_EXP_PES);
  --   faturado = notas da filial 900 ligadas ao item do pedido (CCS_VW_ESTAT_EXP_FAT);
  --   FIFO por item: o faturado total do item quita as pesagens mais antigas primeiro. Assim cada pesagem
  --   do periodo sabe quanto dela ja foi faturado, quanto aguarda e quanto passou do pedido (sobra = estoque).
  --   Parado = pesado ha mais de 3 dias e ainda nao faturado.
  -- ================================================================================================
  PROCEDURE P_EXP_RESUMO_V(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
    vINI  DATE;
    vFIM  DATE;
    vHOJE DATE := TRUNC(SYSDATE);
    vBASE DATE;
    vATE  DATE;
  BEGIN
    P_PERIODO(pDTINI, pDTFIM, vINI, vFIM);
    vBASE := LEAST(vINI, vHOJE - 90);
    vATE  := GREATEST(vFIM, vHOJE);
    OPEN pRESULT FOR
    WITH -- itens acabados com pesagem na janela (periodo ou ultimos 90 dias), todas as pesagens deles (FIFO)
    -- pesagens por DATA uma vez so (por chave do item o otimizador ia a 9 s)
    PJ AS (
      SELECT /*+ MATERIALIZE */ P.*
      FROM   MEGA.CCS_VW_ESTAT_EXP_PES P
      WHERE  P.DT >= vBASE - 180 AND P.DT < vATE + 1 AND P.PED IS NOT NULL
    ),
    IT AS (
      SELECT /*+ MATERIALIZE */ DISTINCT PJ.ORG, PJ.SER, PJ.PED, PJ.ITP FROM PJ WHERE PJ.DT >= vBASE
    ),
    PA AS (
      SELECT /*+ MATERIALIZE */ PJ.*
      FROM   PJ, IT
      WHERE  PJ.ORG = IT.ORG AND PJ.SER = IT.SER AND PJ.PED = IT.PED AND PJ.ITP = IT.ITP
    ),
    FJ AS (
      SELECT /*+ MATERIALIZE */ F.ORG, F.SER, F.PED, F.ITP, F.QTD, F.DT
      FROM   MEGA.CCS_VW_ESTAT_EXP_FAT F
      WHERE  F.DT >= vBASE - 400
    ),
    FT AS (
      SELECT /*+ MATERIALIZE */ F.ORG, F.SER, F.PED, F.ITP, SUM(F.QTD) FAT, MAX(F.DT) ULT_FAT
      FROM   FJ F, IT
      WHERE  F.ORG = IT.ORG AND F.SER = IT.SER AND F.PED = IT.PED AND F.ITP = IT.ITP
      GROUP BY F.ORG, F.SER, F.PED, F.ITP
    ),
    IQ AS (
      SELECT /*+ MATERIALIZE */ IT.ORG, IT.SER, IT.PED, IT.ITP, I.ITP_RE_QUANTIDADE QPED, NVL(I.ITP_ST_SITUACAO, 'X') SIT_ITP
      FROM   IT, MEGA.VEN_ITEMPEDIDOVENDA I
      WHERE  I.ORG_IN_CODIGO (+) = IT.ORG AND I.SER_ST_CODIGO (+) = IT.SER
        AND  I.PED_IN_CODIGO (+) = IT.PED AND I.ITP_IN_SEQUENCIA (+) = IT.ITP
    ),
    -- fila do item: o faturado total quita as pesagens mais antigas primeiro
    FI AS (
      SELECT /*+ MATERIALIZE */ PA.*, NVL(FT.FAT, 0) F, NVL(IQ.QPED, 1E12) QPED, IQ.SIT_ITP, FT.ULT_FAT,
             SUM(PA.QTD) OVER (PARTITION BY PA.ORG, PA.SER, PA.PED, PA.ITP
                               ORDER BY PA.DT, PA.ORD, PA.RID ROWS UNBOUNDED PRECEDING) - PA.QTD C0
      FROM   PA, FT, IQ
      WHERE  FT.ORG (+) = PA.ORG AND FT.SER (+) = PA.SER AND FT.PED (+) = PA.PED AND FT.ITP (+) = PA.ITP
        AND  IQ.ORG = PA.ORG AND IQ.SER = PA.SER AND IQ.PED = PA.PED AND IQ.ITP = PA.ITP
    ),
    -- FATP = parte da pesagem ja faturada; EXC = acima do pedido (sobra para estoque) ou item encerrado/cancelado;
    -- AGU = pesado aguardando faturamento
    FX AS (
      SELECT FI.*, LEAST(FI.QTD, GREATEST(FI.F - FI.C0, 0)) FATP,
             GREATEST(FI.C0 + FI.QTD - GREATEST(FI.QPED, FI.F), 0) - GREATEST(FI.C0 - GREATEST(FI.QPED, FI.F), 0) EXC0
      FROM   FI
    ),
    FZ AS (
      SELECT /*+ MATERIALIZE */ FX.*,
             CASE WHEN FX.SIT_ITP IN ('E', 'C') THEN FX.QTD - FX.FATP ELSE FX.EXC0 END EXC,
             CASE WHEN FX.SIT_ITP IN ('E', 'C') THEN 0 ELSE FX.QTD - FX.FATP - FX.EXC0 END AGU
      FROM   FX
    ),
    XP AS (
      SELECT NVL(SUM(Z.QTD), 0) PES_COMPED, NVL(SUM(Z.FATP), 0) FATPES, NVL(SUM(Z.AGU), 0) AGU, NVL(SUM(Z.EXC), 0) EXC,
             COUNT(DISTINCT Z.SER || '-' || Z.PED || '-' || Z.ITP) ITENS, COUNT(DISTINCT Z.ORD) ORDENS,
             COUNT(DISTINCT CASE WHEN Z.AGU > 0 THEN Z.SER || '-' || Z.PED || '-' || Z.ITP END) AGU_ITENS
      FROM   FZ Z
      WHERE  Z.DT >= vINI AND Z.DT < vFIM + 1
    ),
    XS AS (
      SELECT NVL(SUM(P.QTD), 0) PES_SEM, COUNT(DISTINCT P.ORD) SEM_ORDENS
      FROM   MEGA.CCS_VW_ESTAT_EXP_PES P
      WHERE  P.DT >= vINI AND P.DT < vFIM + 1 AND P.PED IS NULL
    ),
    XG AS (
      SELECT NVL(SUM(Z.AGU), 0) PRONTO,
             COUNT(DISTINCT CASE WHEN Z.AGU > 0 THEN Z.SER || '-' || Z.PED || '-' || Z.ITP END) PRONTO_ITENS,
             NVL(SUM(CASE WHEN Z.DIA < vHOJE - 3 THEN Z.AGU END), 0) PARADO,
             COUNT(DISTINCT CASE WHEN Z.AGU > 0 AND Z.DIA < vHOJE - 3 THEN Z.SER || '-' || Z.PED || '-' || Z.ITP END) PARADO_ITENS
      FROM   FZ Z
    ),
    XN AS (
      SELECT NVL(SUM(F.QTD), 0) FAT_PECAS, COUNT(DISTINCT F.NF) FAT_NOTAS, COUNT(DISTINCT F.PED || '-' || F.ITP) FAT_ITENS
      FROM   MEGA.CCS_VW_ESTAT_EXP_FAT F
      WHERE  F.DT >= vINI AND F.DT < vFIM + 1
    ),
    XM AS (
      SELECT SUM(P.QTD) / NULLIF(COUNT(DISTINCT P.DIA), 0) MEDIA_30D_PECAS, COUNT(DISTINCT P.DIA) DIAS_30D
      FROM   MEGA.CCS_VW_ESTAT_EXP_PES P
      WHERE  P.DT >= vHOJE - cJANELA AND P.DT < vHOJE
    )
    SELECT vINI DT_INICIAL, vFIM DT_FINAL,
           ROUND(XP.PES_COMPED + XS.PES_SEM) PES_PECAS, ROUND(XP.PES_COMPED) PES_COMPED, ROUND(XS.PES_SEM) PES_SEM,
           XP.ITENS PES_ITENS, XP.ORDENS + XS.SEM_ORDENS PES_ORDENS,
           ROUND(XP.FATPES) FATPES_PECAS, ROUND(XP.AGU) AGU_PECAS, XP.AGU_ITENS, ROUND(XP.EXC) EXC_PECAS,
           CASE WHEN XP.FATPES + XP.AGU > 0 THEN ROUND(XP.FATPES / (XP.FATPES + XP.AGU) * 100, 1) END FAT_PCT,
           ROUND(XN.FAT_PECAS) FAT_PECAS, XN.FAT_NOTAS, XN.FAT_ITENS,
           ROUND(XM.MEDIA_30D_PECAS) MEDIA_30D_PECAS, XM.DIAS_30D,
           ROUND(XG.PRONTO) PRONTO_PECAS, XG.PRONTO_ITENS, ROUND(XG.PARADO) PARADO_PECAS, XG.PARADO_ITENS,
           SYSDATE DT_CALCULO
    FROM   XP, XS, XG, XN, XM;
  END P_EXP_RESUMO_V;

  PROCEDURE P_EXP_DIAS_V(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
    vINI  DATE;
    vFIM  DATE;
    vHOJE DATE := TRUNC(SYSDATE);
    vBASE DATE;
    vATE  DATE;
  BEGIN
    P_PERIODO(pDTINI, pDTFIM, vINI, vFIM);
    vBASE := LEAST(vINI, vHOJE - 90);
    vATE  := GREATEST(vFIM, vHOJE);
    OPEN pRESULT FOR
    WITH -- itens acabados com pesagem na janela (periodo ou ultimos 90 dias), todas as pesagens deles (FIFO)
    -- pesagens por DATA uma vez so (por chave do item o otimizador ia a 9 s)
    PJ AS (
      SELECT /*+ MATERIALIZE */ P.*
      FROM   MEGA.CCS_VW_ESTAT_EXP_PES P
      WHERE  P.DT >= vBASE - 180 AND P.DT < vATE + 1 AND P.PED IS NOT NULL
    ),
    IT AS (
      SELECT /*+ MATERIALIZE */ DISTINCT PJ.ORG, PJ.SER, PJ.PED, PJ.ITP FROM PJ WHERE PJ.DT >= vBASE
    ),
    PA AS (
      SELECT /*+ MATERIALIZE */ PJ.*
      FROM   PJ, IT
      WHERE  PJ.ORG = IT.ORG AND PJ.SER = IT.SER AND PJ.PED = IT.PED AND PJ.ITP = IT.ITP
    ),
    FJ AS (
      SELECT /*+ MATERIALIZE */ F.ORG, F.SER, F.PED, F.ITP, F.QTD, F.DT
      FROM   MEGA.CCS_VW_ESTAT_EXP_FAT F
      WHERE  F.DT >= vBASE - 400
    ),
    FT AS (
      SELECT /*+ MATERIALIZE */ F.ORG, F.SER, F.PED, F.ITP, SUM(F.QTD) FAT, MAX(F.DT) ULT_FAT
      FROM   FJ F, IT
      WHERE  F.ORG = IT.ORG AND F.SER = IT.SER AND F.PED = IT.PED AND F.ITP = IT.ITP
      GROUP BY F.ORG, F.SER, F.PED, F.ITP
    ),
    IQ AS (
      SELECT /*+ MATERIALIZE */ IT.ORG, IT.SER, IT.PED, IT.ITP, I.ITP_RE_QUANTIDADE QPED, NVL(I.ITP_ST_SITUACAO, 'X') SIT_ITP
      FROM   IT, MEGA.VEN_ITEMPEDIDOVENDA I
      WHERE  I.ORG_IN_CODIGO (+) = IT.ORG AND I.SER_ST_CODIGO (+) = IT.SER
        AND  I.PED_IN_CODIGO (+) = IT.PED AND I.ITP_IN_SEQUENCIA (+) = IT.ITP
    ),
    -- fila do item: o faturado total quita as pesagens mais antigas primeiro
    FI AS (
      SELECT /*+ MATERIALIZE */ PA.*, NVL(FT.FAT, 0) F, NVL(IQ.QPED, 1E12) QPED, IQ.SIT_ITP, FT.ULT_FAT,
             SUM(PA.QTD) OVER (PARTITION BY PA.ORG, PA.SER, PA.PED, PA.ITP
                               ORDER BY PA.DT, PA.ORD, PA.RID ROWS UNBOUNDED PRECEDING) - PA.QTD C0
      FROM   PA, FT, IQ
      WHERE  FT.ORG (+) = PA.ORG AND FT.SER (+) = PA.SER AND FT.PED (+) = PA.PED AND FT.ITP (+) = PA.ITP
        AND  IQ.ORG = PA.ORG AND IQ.SER = PA.SER AND IQ.PED = PA.PED AND IQ.ITP = PA.ITP
    ),
    -- FATP = parte da pesagem ja faturada; EXC = acima do pedido (sobra para estoque) ou item encerrado/cancelado;
    -- AGU = pesado aguardando faturamento
    FX AS (
      SELECT FI.*, LEAST(FI.QTD, GREATEST(FI.F - FI.C0, 0)) FATP,
             GREATEST(FI.C0 + FI.QTD - GREATEST(FI.QPED, FI.F), 0) - GREATEST(FI.C0 - GREATEST(FI.QPED, FI.F), 0) EXC0
      FROM   FI
    ),
    FZ AS (
      SELECT /*+ MATERIALIZE */ FX.*,
             CASE WHEN FX.SIT_ITP IN ('E', 'C') THEN FX.QTD - FX.FATP ELSE FX.EXC0 END EXC,
             CASE WHEN FX.SIT_ITP IN ('E', 'C') THEN 0 ELSE FX.QTD - FX.FATP - FX.EXC0 END AGU
      FROM   FX
    ),
    D AS (
      SELECT vINI + LEVEL - 1 DIA FROM DUAL CONNECT BY LEVEL <= vFIM - vINI + 1
    ),
    ZD AS (
      SELECT Z.DIA, SUM(Z.QTD) PES, SUM(Z.FATP) FATP, SUM(Z.AGU) AGU, SUM(Z.EXC) EXC, COUNT(DISTINCT Z.SER || '-' || Z.PED || '-' || Z.ITP) ITENS
      FROM   FZ Z WHERE Z.DT >= vINI AND Z.DT < vFIM + 1 GROUP BY Z.DIA
    ),
    SD AS (
      SELECT P.DIA, SUM(P.QTD) SEM FROM MEGA.CCS_VW_ESTAT_EXP_PES P
      WHERE  P.DT >= vINI AND P.DT < vFIM + 1 AND P.PED IS NULL GROUP BY P.DIA
    ),
    FD AS (
      SELECT F.DIA, SUM(F.QTD) Q, COUNT(DISTINCT F.NF) NOTAS FROM MEGA.CCS_VW_ESTAT_EXP_FAT F
      WHERE  F.DT >= vINI AND F.DT < vFIM + 1 GROUP BY F.DIA
    ),
    PD AS (
      SELECT TRUNC(E.IPE_DT_DATAENTREGA) DIA, SUM(NVL(E.IPE_RE_QUANTIDADE, 0)) Q
      FROM   MEGA.VEN_PEDPROGENTREGA E, MEGA.VEN_ITEMPEDIDOVENDA I, MEGA.VEN_PEDIDOVENDA PV
      WHERE  E.SER_ST_CODIGO = 'PVPT' AND E.IPE_DT_DATAENTREGA >= vINI AND E.IPE_DT_DATAENTREGA < vFIM + 1
        AND  I.ORG_TAB_IN_CODIGO = E.ORG_TAB_IN_CODIGO AND I.ORG_PAD_IN_CODIGO = E.ORG_PAD_IN_CODIGO
        AND  I.ORG_IN_CODIGO = E.ORG_IN_CODIGO AND I.ORG_TAU_ST_CODIGO = E.ORG_TAU_ST_CODIGO
        AND  I.SER_ST_CODIGO = E.SER_ST_CODIGO AND I.PED_IN_CODIGO = E.PED_IN_CODIGO AND I.ITP_IN_SEQUENCIA = E.ITP_IN_SEQUENCIA
        AND  NVL(I.ITP_ST_SITUACAO, 'X') <> 'C'
        AND  PV.ORG_TAB_IN_CODIGO = I.ORG_TAB_IN_CODIGO AND PV.ORG_PAD_IN_CODIGO = I.ORG_PAD_IN_CODIGO
        AND  PV.ORG_IN_CODIGO = I.ORG_IN_CODIGO AND PV.ORG_TAU_ST_CODIGO = I.ORG_TAU_ST_CODIGO
        AND  PV.SER_ST_CODIGO = I.SER_ST_CODIGO AND PV.PED_IN_CODIGO = I.PED_IN_CODIGO AND PV.PED_CH_SITUACAO <> 'C'
      GROUP BY TRUNC(E.IPE_DT_DATAENTREGA)
    )
    SELECT D.DIA,
           CASE D.DIA - TRUNC(D.DIA, 'IW') WHEN 0 THEN 'SEG' WHEN 1 THEN 'TER' WHEN 2 THEN 'QUA'
                WHEN 3 THEN 'QUI' WHEN 4 THEN 'SEX' WHEN 5 THEN 'SAB' ELSE 'DOM' END DIA_SEMANA,
           ROUND(NVL(ZD.PES, 0) + NVL(SD.SEM, 0)) PES_PECAS, ROUND(NVL(ZD.PES, 0)) PES_COMPED, ROUND(NVL(SD.SEM, 0)) PES_SEM,
           NVL(ZD.ITENS, 0) PES_ITENS,
           ROUND(NVL(ZD.FATP, 0)) FATPES_PECAS, ROUND(NVL(ZD.AGU, 0)) AGU_PECAS, ROUND(NVL(ZD.EXC, 0)) EXC_PECAS,
           CASE WHEN NVL(ZD.FATP, 0) + NVL(ZD.AGU, 0) > 0 THEN ROUND(ZD.FATP / (ZD.FATP + ZD.AGU) * 100, 1) END FAT_PCT,
           ROUND(NVL(FD.Q, 0)) FAT_PECAS, NVL(FD.NOTAS, 0) FAT_NOTAS, ROUND(NVL(PD.Q, 0)) PROG_PECAS,
           CASE WHEN NVL(ZD.PES, 0) + NVL(SD.SEM, 0) = 0 THEN 'SEM PESAGEM'
                WHEN NVL(ZD.AGU, 0) = 0 THEN 'PESADO FATURADO'
                WHEN D.DIA < vHOJE - 3 THEN 'PARADO +3 DIAS'
                ELSE 'AGUARDANDO FATURAMENTO' END STATUS
    FROM   D, ZD, SD, FD, PD
    WHERE  ZD.DIA (+) = D.DIA AND SD.DIA (+) = D.DIA AND FD.DIA (+) = D.DIA AND PD.DIA (+) = D.DIA
    ORDER BY D.DIA;
  END P_EXP_DIAS_V;

  PROCEDURE P_EXP_ITENS_V(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
    vINI  DATE;
    vFIM  DATE;
    vHOJE DATE := TRUNC(SYSDATE);
    vBASE DATE;
    vATE  DATE;
  BEGIN
    P_PERIODO(pDTINI, pDTFIM, vINI, vFIM);
    vBASE := LEAST(vINI, vHOJE - 90);
    vATE  := GREATEST(vFIM, vHOJE);
    OPEN pRESULT FOR
    WITH -- itens acabados com pesagem na janela (periodo ou ultimos 90 dias), todas as pesagens deles (FIFO)
    -- pesagens por DATA uma vez so (por chave do item o otimizador ia a 9 s)
    PJ AS (
      SELECT /*+ MATERIALIZE */ P.*
      FROM   MEGA.CCS_VW_ESTAT_EXP_PES P
      WHERE  P.DT >= vBASE - 180 AND P.DT < vATE + 1 AND P.PED IS NOT NULL
    ),
    IT AS (
      SELECT /*+ MATERIALIZE */ DISTINCT PJ.ORG, PJ.SER, PJ.PED, PJ.ITP FROM PJ WHERE PJ.DT >= vBASE
    ),
    PA AS (
      SELECT /*+ MATERIALIZE */ PJ.*
      FROM   PJ, IT
      WHERE  PJ.ORG = IT.ORG AND PJ.SER = IT.SER AND PJ.PED = IT.PED AND PJ.ITP = IT.ITP
    ),
    FJ AS (
      SELECT /*+ MATERIALIZE */ F.ORG, F.SER, F.PED, F.ITP, F.QTD, F.DT
      FROM   MEGA.CCS_VW_ESTAT_EXP_FAT F
      WHERE  F.DT >= vBASE - 400
    ),
    FT AS (
      SELECT /*+ MATERIALIZE */ F.ORG, F.SER, F.PED, F.ITP, SUM(F.QTD) FAT, MAX(F.DT) ULT_FAT
      FROM   FJ F, IT
      WHERE  F.ORG = IT.ORG AND F.SER = IT.SER AND F.PED = IT.PED AND F.ITP = IT.ITP
      GROUP BY F.ORG, F.SER, F.PED, F.ITP
    ),
    IQ AS (
      SELECT /*+ MATERIALIZE */ IT.ORG, IT.SER, IT.PED, IT.ITP, I.ITP_RE_QUANTIDADE QPED, NVL(I.ITP_ST_SITUACAO, 'X') SIT_ITP
      FROM   IT, MEGA.VEN_ITEMPEDIDOVENDA I
      WHERE  I.ORG_IN_CODIGO (+) = IT.ORG AND I.SER_ST_CODIGO (+) = IT.SER
        AND  I.PED_IN_CODIGO (+) = IT.PED AND I.ITP_IN_SEQUENCIA (+) = IT.ITP
    ),
    -- fila do item: o faturado total quita as pesagens mais antigas primeiro
    FI AS (
      SELECT /*+ MATERIALIZE */ PA.*, NVL(FT.FAT, 0) F, NVL(IQ.QPED, 1E12) QPED, IQ.SIT_ITP, FT.ULT_FAT,
             SUM(PA.QTD) OVER (PARTITION BY PA.ORG, PA.SER, PA.PED, PA.ITP
                               ORDER BY PA.DT, PA.ORD, PA.RID ROWS UNBOUNDED PRECEDING) - PA.QTD C0
      FROM   PA, FT, IQ
      WHERE  FT.ORG (+) = PA.ORG AND FT.SER (+) = PA.SER AND FT.PED (+) = PA.PED AND FT.ITP (+) = PA.ITP
        AND  IQ.ORG = PA.ORG AND IQ.SER = PA.SER AND IQ.PED = PA.PED AND IQ.ITP = PA.ITP
    ),
    -- FATP = parte da pesagem ja faturada; EXC = acima do pedido (sobra para estoque) ou item encerrado/cancelado;
    -- AGU = pesado aguardando faturamento
    FX AS (
      SELECT FI.*, LEAST(FI.QTD, GREATEST(FI.F - FI.C0, 0)) FATP,
             GREATEST(FI.C0 + FI.QTD - GREATEST(FI.QPED, FI.F), 0) - GREATEST(FI.C0 - GREATEST(FI.QPED, FI.F), 0) EXC0
      FROM   FI
    ),
    FZ AS (
      SELECT /*+ MATERIALIZE */ FX.*,
             CASE WHEN FX.SIT_ITP IN ('E', 'C') THEN FX.QTD - FX.FATP ELSE FX.EXC0 END EXC,
             CASE WHEN FX.SIT_ITP IN ('E', 'C') THEN 0 ELSE FX.QTD - FX.FATP - FX.EXC0 END AGU
      FROM   FX
    ),
    G AS (
      SELECT /*+ MATERIALIZE */ Z.ORG, Z.SER, Z.PED, Z.ITP, MAX(Z.PRO) PRO, MAX(Z.QPED) QPED, MAX(Z.F) F, MAX(Z.ULT_FAT) ULT_FAT,
             SUM(CASE WHEN Z.DT >= vINI AND Z.DT < vFIM + 1 THEN Z.QTD END) PES_PER,
             SUM(Z.QTD) PES_TOT, SUM(Z.FATP) FATP, SUM(Z.AGU) AGU, SUM(Z.EXC) EXC,
             COUNT(DISTINCT Z.ORD) ORDENS, MAX(Z.DT) ULT_PES,
             MIN(CASE WHEN Z.AGU > 0 THEN Z.DIA END) PEND, MAX(Z.PRO_TAB) PRO_TAB, MAX(Z.PRO_PAD) PRO_PAD
      FROM   FZ Z
      GROUP BY Z.ORG, Z.SER, Z.PED, Z.ITP
    ),
    R AS (
      SELECT CASE WHEN G.PES_PER > 0 THEN 'PERIODO' ELSE 'PENDENTE' END ORIGEM, G.*
      FROM   G
      WHERE  G.PES_PER > 0 OR G.AGU > 0
      UNION ALL
      -- sem pedido (reposicao/estoque) pesado no periodo, por produto
      SELECT 'SEM PEDIDO', P.ORG, NULL, NULL, NULL, P.PRO, NULL, NULL, NULL,
             SUM(P.QTD), SUM(P.QTD), 0, 0, SUM(P.QTD), COUNT(DISTINCT P.ORD), MAX(P.DT), NULL, P.PRO_TAB, P.PRO_PAD
      FROM   MEGA.CCS_VW_ESTAT_EXP_PES P
      WHERE  P.DT >= vINI AND P.DT < vFIM + 1 AND P.PED IS NULL
      GROUP BY P.ORG, P.PRO, P.PRO_TAB, P.PRO_PAD
    )
    SELECT R.ORIGEM, R.PED, R.ITP, NVL(AG.AGN_ST_FANTASIA, AG.AGN_ST_NOME) CLIENTE,
           PR.PRO_ST_ALTERNATIVO ALTERNATIVO, PR.PRO_ST_DESCRICAO DESCRICAO,
           CASE WHEN R.QPED < 1E12 THEN ROUND(R.QPED) END QTD_PEDIDO,
           ROUND(NVL(R.PES_PER, 0)) PES_PERIODO, ROUND(R.PES_TOT) PES_TOTAL, ROUND(R.F) FAT_TOTAL,
           ROUND(R.FATP) FATPES_PECAS, ROUND(R.AGU) AGU_PECAS, ROUND(R.EXC) EXC_PECAS,
           CASE WHEN R.FATP + R.AGU > 0 THEN ROUND(R.FATP / (R.FATP + R.AGU) * 100, 1) END FAT_PCT,
           R.ORDENS, R.ULT_PES DT_ULT_PESAGEM, R.ULT_FAT DT_ULT_FAT, R.PEND DT_PEND,
           CASE WHEN R.AGU > 0 THEN vHOJE - R.PEND END DIAS_AGUARD,
           CASE WHEN R.ORIGEM = 'SEM PEDIDO' THEN 'SEM PEDIDO (ESTOQUE)'
                ELSE CASE WHEN R.AGU = 0 AND R.FATP > 0 THEN 'FATURADO'
                WHEN R.AGU > 0 AND R.PEND < vHOJE - 3 THEN 'PARADO +3 DIAS'
                WHEN R.AGU > 0 AND R.FATP > 0 THEN 'FATURADO PARCIAL'
                WHEN R.AGU > 0 THEN 'AGUARDANDO FATURAMENTO'
                ELSE 'EXCEDENTE (ESTOQUE)' END END STATUS
    FROM   R, MEGA.VEN_PEDIDOVENDA PV, MEGA.GLO_AGENTES AG, MEGA.EST_PRODUTOS PR
    WHERE  PV.ORG_IN_CODIGO (+) = R.ORG AND PV.SER_ST_CODIGO (+) = R.SER AND PV.PED_IN_CODIGO (+) = R.PED
      AND  AG.AGN_TAB_IN_CODIGO (+) = PV.CLI_TAB_IN_CODIGO AND AG.AGN_PAD_IN_CODIGO (+) = PV.CLI_PAD_IN_CODIGO
      AND  AG.AGN_IN_CODIGO (+) = PV.CLI_IN_CODIGO
      AND  PR.PRO_TAB_IN_CODIGO (+) = R.PRO_TAB AND PR.PRO_PAD_IN_CODIGO (+) = R.PRO_PAD AND PR.PRO_IN_CODIGO (+) = R.PRO
    ORDER BY CASE R.ORIGEM WHEN 'PERIODO' THEN 0 WHEN 'PENDENTE' THEN 1 ELSE 2 END,
             CASE WHEN R.AGU > 0 THEN 0 ELSE 1 END, R.PEND, R.PED, R.ITP;
  END P_EXP_ITENS_V;

  PROCEDURE P_EXP_ORDENS_V(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
    vINI  DATE;
    vFIM  DATE;
    vHOJE DATE := TRUNC(SYSDATE);
    vBASE DATE;
    vATE  DATE;
  BEGIN
    P_PERIODO(pDTINI, pDTFIM, vINI, vFIM);
    vBASE := LEAST(vINI, vHOJE - 90);
    vATE  := GREATEST(vFIM, vHOJE);
    OPEN pRESULT FOR
    WITH -- itens acabados com pesagem na janela (periodo ou ultimos 90 dias), todas as pesagens deles (FIFO)
    -- pesagens por DATA uma vez so (por chave do item o otimizador ia a 9 s)
    PJ AS (
      SELECT /*+ MATERIALIZE */ P.*
      FROM   MEGA.CCS_VW_ESTAT_EXP_PES P
      WHERE  P.DT >= vBASE - 180 AND P.DT < vATE + 1 AND P.PED IS NOT NULL
    ),
    IT AS (
      SELECT /*+ MATERIALIZE */ DISTINCT PJ.ORG, PJ.SER, PJ.PED, PJ.ITP FROM PJ WHERE PJ.DT >= vBASE
    ),
    PA AS (
      SELECT /*+ MATERIALIZE */ PJ.*
      FROM   PJ, IT
      WHERE  PJ.ORG = IT.ORG AND PJ.SER = IT.SER AND PJ.PED = IT.PED AND PJ.ITP = IT.ITP
    ),
    FJ AS (
      SELECT /*+ MATERIALIZE */ F.ORG, F.SER, F.PED, F.ITP, F.QTD, F.DT
      FROM   MEGA.CCS_VW_ESTAT_EXP_FAT F
      WHERE  F.DT >= vBASE - 400
    ),
    FT AS (
      SELECT /*+ MATERIALIZE */ F.ORG, F.SER, F.PED, F.ITP, SUM(F.QTD) FAT, MAX(F.DT) ULT_FAT
      FROM   FJ F, IT
      WHERE  F.ORG = IT.ORG AND F.SER = IT.SER AND F.PED = IT.PED AND F.ITP = IT.ITP
      GROUP BY F.ORG, F.SER, F.PED, F.ITP
    ),
    IQ AS (
      SELECT /*+ MATERIALIZE */ IT.ORG, IT.SER, IT.PED, IT.ITP, I.ITP_RE_QUANTIDADE QPED, NVL(I.ITP_ST_SITUACAO, 'X') SIT_ITP
      FROM   IT, MEGA.VEN_ITEMPEDIDOVENDA I
      WHERE  I.ORG_IN_CODIGO (+) = IT.ORG AND I.SER_ST_CODIGO (+) = IT.SER
        AND  I.PED_IN_CODIGO (+) = IT.PED AND I.ITP_IN_SEQUENCIA (+) = IT.ITP
    ),
    -- fila do item: o faturado total quita as pesagens mais antigas primeiro
    FI AS (
      SELECT /*+ MATERIALIZE */ PA.*, NVL(FT.FAT, 0) F, NVL(IQ.QPED, 1E12) QPED, IQ.SIT_ITP, FT.ULT_FAT,
             SUM(PA.QTD) OVER (PARTITION BY PA.ORG, PA.SER, PA.PED, PA.ITP
                               ORDER BY PA.DT, PA.ORD, PA.RID ROWS UNBOUNDED PRECEDING) - PA.QTD C0
      FROM   PA, FT, IQ
      WHERE  FT.ORG (+) = PA.ORG AND FT.SER (+) = PA.SER AND FT.PED (+) = PA.PED AND FT.ITP (+) = PA.ITP
        AND  IQ.ORG = PA.ORG AND IQ.SER = PA.SER AND IQ.PED = PA.PED AND IQ.ITP = PA.ITP
    ),
    -- FATP = parte da pesagem ja faturada; EXC = acima do pedido (sobra para estoque) ou item encerrado/cancelado;
    -- AGU = pesado aguardando faturamento
    FX AS (
      SELECT FI.*, LEAST(FI.QTD, GREATEST(FI.F - FI.C0, 0)) FATP,
             GREATEST(FI.C0 + FI.QTD - GREATEST(FI.QPED, FI.F), 0) - GREATEST(FI.C0 - GREATEST(FI.QPED, FI.F), 0) EXC0
      FROM   FI
    ),
    FZ AS (
      SELECT /*+ MATERIALIZE */ FX.*,
             CASE WHEN FX.SIT_ITP IN ('E', 'C') THEN FX.QTD - FX.FATP ELSE FX.EXC0 END EXC,
             CASE WHEN FX.SIT_ITP IN ('E', 'C') THEN 0 ELSE FX.QTD - FX.FATP - FX.EXC0 END AGU
      FROM   FX
    ),
    G AS (
      SELECT /*+ MATERIALIZE */ Z.ORG, Z.SEQ, Z.ORD, MAX(Z.SER) SER, MAX(Z.PED) PED, MAX(Z.ITP) ITP,
             SUM(CASE WHEN Z.DT >= vINI AND Z.DT < vFIM + 1 THEN Z.QTD END) PES_PER,
             SUM(Z.QTD) PES_TOT, SUM(Z.FATP) FATP, SUM(Z.AGU) AGU, SUM(Z.EXC) EXC, MAX(Z.DT) ULT_PES,
             MIN(CASE WHEN Z.AGU > 0 THEN Z.DIA END) PEND
      FROM   FZ Z
      GROUP BY Z.ORG, Z.SEQ, Z.ORD
    ),
    R AS (
      SELECT CASE WHEN G.PES_PER > 0 THEN 'PERIODO' ELSE 'PENDENTE' END ORIGEM, G.*
      FROM   G WHERE G.PES_PER > 0 OR G.AGU > 0
      UNION ALL
      SELECT 'SEM PEDIDO', P.ORG, P.SEQ, P.ORD, NULL, NULL, NULL, SUM(P.QTD), SUM(P.QTD), 0, 0, SUM(P.QTD), MAX(P.DT), NULL
      FROM   MEGA.CCS_VW_ESTAT_EXP_PES P
      WHERE  P.DT >= vINI AND P.DT < vFIM + 1 AND P.PED IS NULL
      GROUP BY P.ORG, P.SEQ, P.ORD
    )
    SELECT R.ORIGEM, R.PED, R.ITP, R.ORD, O.ORD_ST_SITUACAO SIT, PR.PRO_ST_ALTERNATIVO ALTERNATIVO, PR.PRO_ST_DESCRICAO DESCRICAO,
           ROUND(NVL(R.PES_PER, 0)) PES_PERIODO, ROUND(R.PES_TOT) PES_TOTAL, ROUND(R.FATP) FATPES_PECAS,
           ROUND(R.AGU) AGU_PECAS, ROUND(R.EXC) EXC_PECAS,
           CASE WHEN R.FATP + R.AGU > 0 THEN ROUND(R.FATP / (R.FATP + R.AGU) * 100, 1) END FAT_PCT,
           R.ULT_PES DT_ULT_PESAGEM, R.PEND DT_PEND, CASE WHEN R.AGU > 0 THEN vHOJE - R.PEND END DIAS_AGUARD,
           CASE WHEN R.ORIGEM = 'SEM PEDIDO' THEN 'SEM PEDIDO (ESTOQUE)'
                ELSE CASE WHEN R.AGU = 0 AND R.FATP > 0 THEN 'FATURADO'
                WHEN R.AGU > 0 AND R.PEND < vHOJE - 3 THEN 'PARADO +3 DIAS'
                WHEN R.AGU > 0 AND R.FATP > 0 THEN 'FATURADO PARCIAL'
                WHEN R.AGU > 0 THEN 'AGUARDANDO FATURAMENTO'
                ELSE 'EXCEDENTE (ESTOQUE)' END END STATUS
    FROM   R, MEGA.PRO_ORDENS O, MEGA.EST_PRODUTOS PR
    WHERE  O.ORG_IN_CODIGO = R.ORG AND O.ORD_TAB_IN_CODIGO = 218 AND O.ORD_SEQ_IN_CODIGO = R.SEQ AND O.ORD_IN_CODIGO = R.ORD
      AND  PR.PRO_TAB_IN_CODIGO = O.PRO_TAB_IN_CODIGO AND PR.PRO_PAD_IN_CODIGO = O.PRO_PAD_IN_CODIGO AND PR.PRO_IN_CODIGO = O.PRO_IN_CODIGO
    ORDER BY CASE R.ORIGEM WHEN 'PERIODO' THEN 0 WHEN 'PENDENTE' THEN 1 ELSE 2 END,
             CASE WHEN R.AGU > 0 THEN 0 ELSE 1 END, R.PEND, R.PED, R.ORD;
  END P_EXP_ORDENS_V;


  -- ================================================================================================
  -- [2026-12-03 - RONALDO FAJAN] FOTO PRONTA (pedido do usuario, apos o timeout de 30 s do app em 03/12).
  -- P_ABRE_VIVO = calculo de sempre; F_FOTO_CAPTURA grava o resultado celula a celula (tipo preservado) e o SELECT
  -- que remonta as colunas na mesma ordem; P_FOTO devolve a foto recente ou captura na hora; P_ATUALIZA_FOTO = job.
  -- ================================================================================================
  PROCEDURE P_ABRE_VIVO(pPROC VARCHAR2, pSETOR VARCHAR2, pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN
    IF pSETOR = 'EXP' THEN
       CASE pPROC
         WHEN 'RESUMO' THEN P_EXP_RESUMO_V(pDTINI, pDTFIM, pRESULT);
         WHEN 'DIAS'   THEN P_EXP_DIAS_V(pDTINI, pDTFIM, pRESULT);
         WHEN 'ITENS'  THEN P_EXP_ITENS_V(pDTINI, pDTFIM, pRESULT);
         WHEN 'ORDENS' THEN P_EXP_ORDENS_V(pDTINI, pDTFIM, pRESULT);
       END CASE;
    ELSE
       CASE pPROC
         WHEN 'RESUMO'   THEN P_SETOR_RESUMO(pSETOR, pDTINI, pDTFIM, pRESULT);
         WHEN 'DIAS'     THEN P_SETOR_DIAS(pSETOR, pDTINI, pDTFIM, pRESULT);
         WHEN 'MAQUINAS' THEN P_SETOR_MAQUINAS(pSETOR, pDTINI, pDTFIM, pRESULT);
         WHEN 'ORDENS'   THEN P_SETOR_ORDENS(pSETOR, pDTINI, pDTFIM, pRESULT);
         WHEN 'ETAPAS'   THEN P_SETOR_ETAPAS(pSETOR, pDTINI, pDTFIM, pRESULT);
       END CASE;
    END IF;
  END P_ABRE_VIVO;

  FUNCTION F_FOTO_CAPTURA(pPROC VARCHAR2, pSETOR VARCHAR2, pINI DATE, pFIM DATE, pORIGEM VARCHAR2) RETURN NUMBER IS
    PRAGMA AUTONOMOUS_TRANSACTION;
    TYPE tNUM IS TABLE OF NUMBER         INDEX BY PLS_INTEGER;
    TYPE tDAT IS TABLE OF DATE           INDEX BY PLS_INTEGER;
    TYPE tTXT IS TABLE OF VARCHAR2(4000) INDEX BY PLS_INTEGER;
    TYPE tTIP IS TABLE OF VARCHAR2(1)    INDEX BY PLS_INTEGER;
    vCUR  SYS_REFCURSOR;
    vC    INTEGER;
    vN    INTEGER;
    vDESC DBMS_SQL.DESC_TAB2;
    vNUM  NUMBER;
    vDAT  DATE;
    vTXT  VARCHAR2(4000);
    aTIP  tTIP;
    aLIN  tNUM;
    aCOL  tNUM;
    aNUM  tNUM;
    aDAT  tDAT;
    aTXT  tTXT;
    k     PLS_INTEGER := 0;
    vLIN  PLS_INTEGER := 0;
    vID   NUMBER;
    vSQL  CLOB;
    vT0   NUMBER := DBMS_UTILITY.GET_TIME;
  BEGIN
    P_ABRE_VIVO(pPROC, pSETOR, TO_CHAR(pINI, 'DD/MM/YYYY'), TO_CHAR(pFIM, 'DD/MM/YYYY'), vCUR);
    vC := DBMS_SQL.TO_CURSOR_NUMBER(vCUR);
    DBMS_SQL.DESCRIBE_COLUMNS2(vC, vN, vDESC);
    FOR i IN 1 .. vN LOOP
      aTIP(i) := CASE WHEN vDESC(i).COL_TYPE = 2 THEN 'N' WHEN vDESC(i).COL_TYPE = 12 THEN 'D' ELSE 'T' END;
      IF aTIP(i) = 'N' THEN
         DBMS_SQL.DEFINE_COLUMN(vC, i, vNUM);
      ELSIF aTIP(i) = 'D' THEN
         DBMS_SQL.DEFINE_COLUMN(vC, i, vDAT);
      ELSE
         DBMS_SQL.DEFINE_COLUMN(vC, i, vTXT, 4000);
      END IF;
    END LOOP;
    WHILE DBMS_SQL.FETCH_ROWS(vC) > 0 LOOP
      vLIN := vLIN + 1;
      FOR i IN 1 .. vN LOOP
        k := k + 1;
        aLIN(k) := vLIN; aCOL(k) := i; aNUM(k) := NULL; aDAT(k) := NULL; aTXT(k) := NULL;
        IF aTIP(i) = 'N' THEN
           DBMS_SQL.COLUMN_VALUE(vC, i, vNUM); aNUM(k) := vNUM;
        ELSIF aTIP(i) = 'D' THEN
           DBMS_SQL.COLUMN_VALUE(vC, i, vDAT); aDAT(k) := vDAT;
        ELSE
           DBMS_SQL.COLUMN_VALUE(vC, i, vTXT); aTXT(k) := vTXT;
        END IF;
      END LOOP;
    END LOOP;
    DBMS_SQL.CLOSE_CURSOR(vC);

    --SELECT que remonta o resultado: mesmas colunas, mesma ordem, mesmo tipo (+ FOTO_DT = hora da foto)
    vSQL := 'SELECT ';
    FOR i IN 1 .. vN LOOP
      vSQL := vSQL || CASE WHEN i > 1 THEN ', ' END || 'MAX(CASE WHEN V.VAL_IN_COL = ' || i || ' THEN V.'
              || CASE aTIP(i) WHEN 'N' THEN 'VAL_RE_NUM' WHEN 'D' THEN 'VAL_DT_DATA' ELSE 'VAL_ST_TXT' END
              || ' END) "' || vDESC(i).COL_NAME || '"';
    END LOOP;
    vSQL := vSQL || ', MAX(F.FOT_DT_GERACAO) "FOTO_DT" FROM MEGA.CCS_TB_ESTAT_FOTO_VAL V, MEGA.CCS_TB_ESTAT_FOTO F'
                 || ' WHERE F.FOT_IN_ID = :ID AND V.FOT_IN_ID = F.FOT_IN_ID GROUP BY V.VAL_IN_LIN ORDER BY V.VAL_IN_LIN';

    SELECT MEGA.CCS_SQ_ESTAT_FOTO.NEXTVAL INTO vID FROM DUAL;
    INSERT INTO MEGA.CCS_TB_ESTAT_FOTO (FOT_IN_ID, FOT_ST_PROC, FOT_ST_SETOR, FOT_DT_INI, FOT_DT_FIM, FOT_DT_GERACAO,
                                        FOT_RE_SEGUNDOS, FOT_IN_LINHAS, FOT_ST_ORIGEM, FOT_CL_SQL)
    VALUES (vID, pPROC, pSETOR, pINI, pFIM, SYSDATE, (DBMS_UTILITY.GET_TIME - vT0) / 100, vLIN, pORIGEM, vSQL);
    FORALL j IN 1 .. k
      INSERT INTO MEGA.CCS_TB_ESTAT_FOTO_VAL (FOT_IN_ID, VAL_IN_LIN, VAL_IN_COL, VAL_RE_NUM, VAL_DT_DATA, VAL_ST_TXT)
      VALUES (vID, aLIN(j), aCOL(j), aNUM(j), aDAT(j), aTXT(j));
    COMMIT;
    RETURN vID;
  EXCEPTION
    WHEN OTHERS THEN
      IF DBMS_SQL.IS_OPEN(vC) THEN
         DBMS_SQL.CLOSE_CURSOR(vC);
      END IF;
      ROLLBACK;
      RAISE;
  END F_FOTO_CAPTURA;

  PROCEDURE P_FOTO(pPROC VARCHAR2, pSETOR VARCHAR2, pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
    vINI DATE;
    vFIM DATE;
    vID  NUMBER;
    vSQL CLOB;
  BEGIN
    P_PERIODO(pDTINI, pDTFIM, vINI, vFIM);
    --foto recente: periodo com hoje = 12 min (o job refaz a cada 10); periodo passado = 60 min
    SELECT MAX(F.FOT_IN_ID) INTO vID
    FROM   MEGA.CCS_TB_ESTAT_FOTO F
    WHERE  F.FOT_ST_PROC  = pPROC
      AND  F.FOT_ST_SETOR = pSETOR
      AND  F.FOT_DT_INI   = vINI
      AND  F.FOT_DT_FIM   = vFIM
      AND  F.FOT_DT_GERACAO >= SYSDATE - CASE WHEN vFIM >= TRUNC(SYSDATE) THEN 12 ELSE 60 END / 1440
      AND  TRUNC(F.FOT_DT_GERACAO) = TRUNC(SYSDATE);
    IF vID IS NULL THEN
       BEGIN
         vID := F_FOTO_CAPTURA(pPROC, pSETOR, vINI, vFIM, 'TELA');
       EXCEPTION
         WHEN OTHERS THEN
           vID := NULL;   --nao conseguiu gravar a foto: entrega o calculo ao vivo
       END;
    END IF;
    IF vID IS NULL THEN
       P_ABRE_VIVO(pPROC, pSETOR, pDTINI, pDTFIM, pRESULT);
       RETURN;
    END IF;
    SELECT F.FOT_CL_SQL INTO vSQL FROM MEGA.CCS_TB_ESTAT_FOTO F WHERE F.FOT_IN_ID = vID;
    OPEN pRESULT FOR vSQL USING vID;
  END P_FOTO;

  -- grades que o app pede (Metalizacao usa Por etapa; Expedicao usa Por item)
  PROCEDURE P_ATUALIZA_FOTO IS
    vHOJE DATE := TRUNC(SYSDATE);
    vID   NUMBER;
  BEGIN
    FOR r IN (SELECT 'IFB' SETOR, 'RESUMO' PROC, 1 ORD FROM DUAL UNION ALL SELECT 'IFB', 'DIAS', 2 FROM DUAL UNION ALL
              SELECT 'IFB', 'MAQUINAS', 3 FROM DUAL UNION ALL SELECT 'IFB', 'ORDENS', 4 FROM DUAL UNION ALL
              SELECT 'IMB', 'RESUMO', 5 FROM DUAL UNION ALL SELECT 'IMB', 'DIAS', 6 FROM DUAL UNION ALL
              SELECT 'IMB', 'MAQUINAS', 7 FROM DUAL UNION ALL SELECT 'IMB', 'ORDENS', 8 FROM DUAL UNION ALL
              SELECT 'MON', 'RESUMO', 9 FROM DUAL UNION ALL SELECT 'MON', 'DIAS', 10 FROM DUAL UNION ALL
              SELECT 'MON', 'MAQUINAS', 11 FROM DUAL UNION ALL SELECT 'MON', 'ORDENS', 12 FROM DUAL UNION ALL
              SELECT 'MET', 'RESUMO', 13 FROM DUAL UNION ALL SELECT 'MET', 'DIAS', 14 FROM DUAL UNION ALL
              SELECT 'MET', 'ORDENS', 16 FROM DUAL UNION ALL
              SELECT 'MET', 'ETAPAS', 17 FROM DUAL UNION ALL
              SELECT 'EXP', 'RESUMO', 18 FROM DUAL UNION ALL SELECT 'EXP', 'DIAS', 19 FROM DUAL UNION ALL
              SELECT 'EXP', 'ITENS', 20 FROM DUAL UNION ALL SELECT 'EXP', 'ORDENS', 21 FROM DUAL
              ORDER BY 3) LOOP
      BEGIN
        --mesmo periodo que o app pede: Por dia = 21 dias ate hoje (acha os 7 ultimos dias com movimento); demais = hoje
        vID := F_FOTO_CAPTURA(r.PROC, r.SETOR, CASE WHEN r.PROC = 'DIAS' THEN vHOJE - 20 ELSE vHOJE END, vHOJE, 'JOB');
      EXCEPTION
        WHEN OTHERS THEN
          NULL;   --uma grade com erro nao impede as outras (a tela calcula ao vivo se faltar a foto)
      END;
    END LOOP;
    --limpeza: fotos com mais de 2 horas
    DELETE FROM MEGA.CCS_TB_ESTAT_FOTO_VAL V
     WHERE V.FOT_IN_ID IN (SELECT F.FOT_IN_ID FROM MEGA.CCS_TB_ESTAT_FOTO F WHERE F.FOT_DT_GERACAO < SYSDATE - 2 / 24);
    DELETE FROM MEGA.CCS_TB_ESTAT_FOTO F WHERE F.FOT_DT_GERACAO < SYSDATE - 2 / 24;
    COMMIT;
  END P_ATUALIZA_FOTO;

  -- [2026-12-01 - RONALDO FAJAN] publicas por setor (Injecao = 'INJ', Montagem = 'MON', Metalizacao = 'MET')
  -- [2026-12-03 - RONALDO FAJAN] todas passam pela FOTO PRONTA (P_FOTO)
  PROCEDURE P_GET_INJ_RESUMO(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('RESUMO', 'INJ', pDTINI, pDTFIM, pRESULT); END P_GET_INJ_RESUMO;
  PROCEDURE P_GET_INJ_DIAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('DIAS', 'INJ', pDTINI, pDTFIM, pRESULT); END P_GET_INJ_DIAS;
  PROCEDURE P_GET_INJ_MAQUINAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('MAQUINAS', 'INJ', pDTINI, pDTFIM, pRESULT); END P_GET_INJ_MAQUINAS;
  PROCEDURE P_GET_INJ_ORDENS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('ORDENS', 'INJ', pDTINI, pDTFIM, pRESULT); END P_GET_INJ_ORDENS;
  -- [2026-12-02 - RONALDO FAJAN] Injecao FB (IFB) e Injecao MB (IMB = injetoras da CCS_TB_INJ_GRUPO com grupo MB)
  PROCEDURE P_GET_IFB_RESUMO(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('RESUMO', 'IFB', pDTINI, pDTFIM, pRESULT); END P_GET_IFB_RESUMO;
  PROCEDURE P_GET_IFB_DIAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('DIAS', 'IFB', pDTINI, pDTFIM, pRESULT); END P_GET_IFB_DIAS;
  PROCEDURE P_GET_IFB_MAQUINAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('MAQUINAS', 'IFB', pDTINI, pDTFIM, pRESULT); END P_GET_IFB_MAQUINAS;
  PROCEDURE P_GET_IFB_ORDENS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('ORDENS', 'IFB', pDTINI, pDTFIM, pRESULT); END P_GET_IFB_ORDENS;
  PROCEDURE P_GET_IMB_RESUMO(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('RESUMO', 'IMB', pDTINI, pDTFIM, pRESULT); END P_GET_IMB_RESUMO;
  PROCEDURE P_GET_IMB_DIAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('DIAS', 'IMB', pDTINI, pDTFIM, pRESULT); END P_GET_IMB_DIAS;
  PROCEDURE P_GET_IMB_MAQUINAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('MAQUINAS', 'IMB', pDTINI, pDTFIM, pRESULT); END P_GET_IMB_MAQUINAS;
  PROCEDURE P_GET_IMB_ORDENS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('ORDENS', 'IMB', pDTINI, pDTFIM, pRESULT); END P_GET_IMB_ORDENS;

  PROCEDURE P_GET_MON_RESUMO(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('RESUMO', 'MON', pDTINI, pDTFIM, pRESULT); END P_GET_MON_RESUMO;
  PROCEDURE P_GET_MON_DIAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('DIAS', 'MON', pDTINI, pDTFIM, pRESULT); END P_GET_MON_DIAS;
  PROCEDURE P_GET_MON_MAQUINAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('MAQUINAS', 'MON', pDTINI, pDTFIM, pRESULT); END P_GET_MON_MAQUINAS;
  PROCEDURE P_GET_MON_ORDENS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('ORDENS', 'MON', pDTINI, pDTFIM, pRESULT); END P_GET_MON_ORDENS;

  PROCEDURE P_GET_MET_RESUMO(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('RESUMO', 'MET', pDTINI, pDTFIM, pRESULT); END P_GET_MET_RESUMO;
  PROCEDURE P_GET_MET_DIAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('DIAS', 'MET', pDTINI, pDTFIM, pRESULT); END P_GET_MET_DIAS;
  PROCEDURE P_GET_MET_MAQUINAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('MAQUINAS', 'MET', pDTINI, pDTFIM, pRESULT); END P_GET_MET_MAQUINAS;
  PROCEDURE P_GET_MET_ORDENS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('ORDENS', 'MET', pDTINI, pDTFIM, pRESULT); END P_GET_MET_ORDENS;
  PROCEDURE P_GET_MET_ETAPAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('ETAPAS', 'MET', pDTINI, pDTFIM, pRESULT); END P_GET_MET_ETAPAS;
  PROCEDURE P_GET_EXP_RESUMO(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('RESUMO', 'EXP', pDTINI, pDTFIM, pRESULT); END P_GET_EXP_RESUMO;
  PROCEDURE P_GET_EXP_DIAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('DIAS', 'EXP', pDTINI, pDTFIM, pRESULT); END P_GET_EXP_DIAS;
  PROCEDURE P_GET_EXP_ITENS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('ITENS', 'EXP', pDTINI, pDTFIM, pRESULT); END P_GET_EXP_ITENS;
  PROCEDURE P_GET_EXP_ORDENS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN P_FOTO('ORDENS', 'EXP', pDTINI, pDTFIM, pRESULT); END P_GET_EXP_ORDENS;

END CCS_PCK_ESTAT_SETOR;
/
