CREATE OR REPLACE PACKAGE MEGA.CCS_PCK_META_PRODUCAO IS
/*==============================================================================
  [2026-12-02 - RONALDO FAJAN] METAS DE PRODUCAO - relogios do app de apontamento (aba "Metas", TV).
  Analise crua (decisao do usuario): ciclos realizados no dia (data do apontamento) contra a meta do dia,
  sem horario e indiferente de programado/atrasado. Realizado: CCS_VW_META_APT. pDATA = 'dd/mm/aaaa'.
  META DIARIA (calendario, 02/12): CCS_TB_META_DIA, um valor por dia e setor; dia sem meta = sem meta.
  A meta por setor (CCS_TB_META_PRODUCAO) e o PADRAO dos dias uteis gerados (P_GERA_CALENDARIO).
  FECHAMENTO: CCS_TB_META_FECHAMENTO no fim do dia (22h50) e releitura na manha seguinte (05h).
  FOTO PRONTA: as P_GET so leem CCS_TB_META_SNAP_*. Quem calcula e P_GERA (job CCS_JOB_META_PRODUCAO,
  1/min; ou a propria consulta, se a foto estiver velha), serializada por CCS_TB_META_SNAP_CTRL.
  Todo numero sai arredondado (o gateway SOAP falha com decimal longo).
==============================================================================*/
  FUNCTION F_META(pSETOR VARCHAR2, pDIA DATE) RETURN NUMBER;

  --calcula e grava a foto do dia (transacao autonoma); pFORCA = 'S' ignora a validade
  PROCEDURE P_GERA(pDIA DATE, pFORCA VARCHAR2 DEFAULT 'N');
  --fechamento do dia: pTIPO 'F' = fechamento (fim do dia) | 'R' = releitura (manha seguinte)
  PROCEDURE P_FECHA(pDIA DATE, pTIPO VARCHAR2);
  --fechamentos/releituras que faltam (dias encerrados sem fechamento, hoje depois das 22h50, ontem depois das 05h)
  PROCEDURE P_FECHA_PENDENTES;
  --cria os dias que faltam ate pATE: dias uteis com a meta padrao, os demais em branco
  PROCEDURE P_GERA_CALENDARIO(pATE DATE DEFAULT NULL);
  --job: foto de hoje + fechamentos + calendario ate o fim do proximo mes + limpeza
  PROCEDURE P_ATUALIZA_JOB;
  --[2026-12-02] meta da injecao por injetora/dia = programacao do PCP ate a capacidade (MAQ_RE_CAP_CICLOS_DIA, vazio =
  --1.200); o excedente acumula no dia seguinte da mesma injetora. Job a cada 10 min (insert/update; MANUAL nao muda).
  PROCEDURE P_GERA_META_INJ(pFORCA VARCHAR2 DEFAULT 'N');

  --uma linha por setor ativo: meta do dia, realizado, %, falta (+ observacao do dia)
  PROCEDURE P_GET_METAS(pDATA VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  --injecao por injetora (SETOR = IFB/IMB): ciclos no dia, participacao no grupo e % da meta do grupo
  PROCEDURE P_GET_INJETORAS(pDATA VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  --calendario do mes de pDATA: meta x realizado por dia e setor (SITUACAO F encerrado / A hoje / P futuro)
  PROCEDURE P_GET_CALENDARIO(pDATA VARCHAR2, pRESULT OUT SYS_REFCURSOR);
END CCS_PCK_META_PRODUCAO;
/
CREATE OR REPLACE PACKAGE BODY MEGA.CCS_PCK_META_PRODUCAO IS

  FUNCTION F_DIA(pDATA VARCHAR2) RETURN DATE IS
  BEGIN
    IF TRIM(pDATA) IS NULL THEN
       RETURN TRUNC(SYSDATE);
    END IF;
    RETURN TO_DATE(SUBSTR(TRIM(pDATA), 1, 10), 'DD/MM/YYYY');
  END F_DIA;

  FUNCTION F_VALIDADE(pDIA DATE) RETURN NUMBER IS
  BEGIN
    --foto do mes de hoje: 2 min; mes passado: 30 min
    RETURN CASE WHEN TRUNC(pDIA, 'MM') >= TRUNC(SYSDATE, 'MM') THEN 2 / 1440 ELSE 30 / 1440 END;
  END F_VALIDADE;

  FUNCTION F_META(pSETOR VARCHAR2, pDIA DATE) RETURN NUMBER IS
    vMETA NUMBER;
  BEGIN
    --[2026-12-02] Injecao FB/MB: soma da meta das injetoras do grupo (CCS_TB_META_INJ_DIA)
    IF pSETOR IN ('IFB', 'IMB') AND TRUNC(pDIA) >= DATE '2026-12-02' THEN
       SELECT SUM(I.MTI_RE_META)
       INTO   vMETA
       FROM   MEGA.CCS_TB_META_INJ_DIA I
       WHERE  I.MTI_DT_DIA = TRUNC(pDIA)
         AND  CASE WHEN I.MAQ_IN_CODIGO IN (SELECT G.MAQ_IN_CODIGO FROM MEGA.CCS_TB_INJ_GRUPO G WHERE G.GRU_ST_GRUPO = 'MB')
                   THEN 'IMB' ELSE 'IFB' END = pSETOR;
       RETURN vMETA;
    END IF;
    SELECT MAX(CASE pSETOR WHEN 'INJ' THEN D.MTD_RE_INJ WHEN 'MON' THEN D.MTD_RE_MON
                           WHEN 'MET' THEN D.MTD_RE_MET WHEN 'DES' THEN D.MTD_RE_DES
                           WHEN 'IFB' THEN D.MTD_RE_IFB WHEN 'IMB' THEN D.MTD_RE_IMB END)
    INTO   vMETA
    FROM   MEGA.CCS_TB_META_DIA D
    WHERE  D.MTD_DT_DIA = TRUNC(pDIA);
    RETURN vMETA;
  END F_META;

  --linha de controle do dia (serializa quem gera/fecha); devolve a data da ultima foto
  FUNCTION F_TRAVA(pDIA DATE) RETURN DATE IS
    vGER DATE;
  BEGIN
    BEGIN
      INSERT INTO MEGA.CCS_TB_META_SNAP_CTRL (DIA) VALUES (pDIA);
    EXCEPTION
      WHEN DUP_VAL_ON_INDEX THEN NULL;
    END;
    SELECT C.DT_GERACAO INTO vGER FROM MEGA.CCS_TB_META_SNAP_CTRL C WHERE C.DIA = pDIA FOR UPDATE;
    RETURN vGER;
  END F_TRAVA;

  PROCEDURE P_FECHA(pDIA DATE, pTIPO VARCHAR2) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
    vD   DATE := TRUNC(pDIA);
    vGER DATE;
  BEGIN
    vGER := F_TRAVA(vD);
    MERGE INTO MEGA.CCS_TB_META_FECHAMENTO F
    USING (SELECT M.MTA_ST_SETOR SETOR, F_META(M.MTA_ST_SETOR, vD) META, ROUND(NVL(R.CIC, 0)) CIC
           FROM   MEGA.CCS_TB_META_PRODUCAO M,
                 (SELECT A.SETOR, SUM(A.CIC) CIC
                  FROM   MEGA.CCS_VW_META_APT A
                  WHERE  A.DT >= vD
                    AND  A.DT <  vD + 1
                  GROUP BY A.SETOR) R
           WHERE  R.SETOR (+) = M.MTA_ST_SETOR
             AND  M.MTA_BO_ATIVO = 'S') X
    ON (F.DIA = vD AND F.SETOR = X.SETOR)
    WHEN MATCHED THEN UPDATE SET
         F.META            = CASE WHEN pTIPO = 'F' THEN X.META ELSE NVL(F.META, X.META) END,
         F.REALIZADO_FECH  = CASE WHEN pTIPO = 'F' THEN X.CIC ELSE F.REALIZADO_FECH END,
         F.PERC_FECH       = CASE WHEN pTIPO = 'F' THEN ROUND(CASE WHEN X.META > 0 THEN 100 * X.CIC / X.META END, 1) ELSE F.PERC_FECH END,
         F.DT_FECH         = CASE WHEN pTIPO = 'F' THEN SYSDATE ELSE F.DT_FECH END,
         F.REALIZADO_FINAL = CASE WHEN pTIPO = 'R' THEN X.CIC ELSE F.REALIZADO_FINAL END,
         F.PERC_FINAL      = CASE WHEN pTIPO = 'R' THEN ROUND(CASE WHEN NVL(F.META, X.META) > 0 THEN 100 * X.CIC / NVL(F.META, X.META) END, 1) ELSE F.PERC_FINAL END,
         F.DT_FINAL        = CASE WHEN pTIPO = 'R' THEN SYSDATE ELSE F.DT_FINAL END
    WHEN NOT MATCHED THEN INSERT
         (DIA, SETOR, META, REALIZADO_FECH, PERC_FECH, DT_FECH, REALIZADO_FINAL, PERC_FINAL, DT_FINAL, FECH_ATRASADO)
    VALUES
         (vD, X.SETOR, X.META, X.CIC, ROUND(CASE WHEN X.META > 0 THEN 100 * X.CIC / X.META END, 1), SYSDATE,
          CASE WHEN pTIPO = 'R' THEN X.CIC END,
          CASE WHEN pTIPO = 'R' THEN ROUND(CASE WHEN X.META > 0 THEN 100 * X.CIC / X.META END, 1) END,
          CASE WHEN pTIPO = 'R' THEN SYSDATE END,
          CASE WHEN SYSDATE >= vD + 1 THEN 'S' ELSE 'N' END);
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      RAISE;
  END P_FECHA;

  PROCEDURE P_FECHA_PENDENTES IS
    vHOJE DATE := TRUNC(SYSDATE);
    vN    NUMBER;
  BEGIN
    --dias encerrados (ultimos 10) sem fechamento: fecha agora (fica FECH_ATRASADO = S)
    FOR D IN (SELECT vHOJE - LEVEL DIA FROM DUAL CONNECT BY LEVEL <= 10 ORDER BY 1)
    LOOP
      SELECT COUNT(*) INTO vN FROM MEGA.CCS_TB_META_FECHAMENTO F WHERE F.DIA = D.DIA AND F.DT_FECH IS NOT NULL;
      IF vN = 0 THEN
         P_FECHA(D.DIA, 'F');
      END IF;
    END LOOP;
    --fechamento de hoje no fim do expediente
    IF SYSDATE >= vHOJE + (22 * 60 + 50) / 1440 THEN
       SELECT COUNT(*) INTO vN FROM MEGA.CCS_TB_META_FECHAMENTO F WHERE F.DIA = vHOJE AND F.DT_FECH IS NOT NULL;
       IF vN = 0 THEN
          P_FECHA(vHOJE, 'F');
       END IF;
    END IF;
    --releitura de ontem a partir das 05h (pega o apontamento lancado atrasado)
    IF SYSDATE >= vHOJE + 5 / 24 THEN
       SELECT COUNT(*) INTO vN FROM MEGA.CCS_TB_META_FECHAMENTO F WHERE F.DIA = vHOJE - 1 AND F.DT_FINAL IS NOT NULL;
       IF vN = 0 THEN
          P_FECHA(vHOJE - 1, 'R');
       END IF;
    END IF;
  END P_FECHA_PENDENTES;

  --dia de injecao: segunda a sabado, sem feriado (dias uteis pelo calendario da fila)
  FUNCTION F_DIA_INJ(pDIA DATE) RETURN VARCHAR2 IS
  BEGIN
    IF TO_CHAR(pDIA, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH') = 'SUN' THEN RETURN 'N'; END IF;
    IF TO_CHAR(pDIA, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH') = 'SAT' THEN RETURN 'S'; END IF;
    RETURN MEGA.CCS_PCK_SEQ_FILA.F_DIA_UTIL(pDIA);
  END F_DIA_INJ;

  PROCEDURE P_GERA_META_INJ(pFORCA VARCHAR2 DEFAULT 'N') IS
    PRAGMA AUTONOMOUS_TRANSACTION;
    TYPE tALOC IS TABLE OF NUMBER INDEX BY PLS_INTEGER;   -- chave = dia - hoje
    cCAP_PADRAO CONSTANT NUMBER := 1200;                   -- capacidade padrao da injetora (acordado com o usuario)
    cMAX_DIAS   CONSTANT NUMBER := 120;
    vHOJE  DATE := TRUNC(SYSDATE);
    vT0    DATE := SYSDATE;
    vALOC  tALOC;
    vMAQ   NUMBER := -1;
    vCAP   NUMBER;
    vREM   NUMBER;
    vDIA   DATE;
    vINI   DATE;
    vSALDO NUMBER;
    vTAKE  NUMBER;
    vREAL  NUMBER;
    vMHOJE NUMBER;
    vNHOJE NUMBER;
    k      PLS_INTEGER;
    vPROG  NUMBER;

    FUNCTION PROX(pD DATE) RETURN DATE IS
      x DATE := pD;
    BEGIN
      WHILE F_DIA_INJ(x) = 'N' AND x < pD + 15 LOOP x := x + 1; END LOOP;
      RETURN x;
    END PROX;

    --grava a alocacao da injetora: meta PROGRAMACAO (hoje e proximos dias) acompanha a programacao do PCP;
    --MANUAL nunca muda a meta (so o programado de referencia)
    PROCEDURE GRAVA IS
    BEGIN
      IF vMAQ < 0 THEN RETURN; END IF;
      k := vALOC.FIRST;
      WHILE k IS NOT NULL LOOP
        vDIA  := vHOJE + k;
        --hoje: o que ja foi apontado + o que ainda cabe, limitado a capacidade (injetora que ja passou da capacidade = capacidade)
        vPROG := CASE WHEN k = 0 THEN LEAST(vCAP, ROUND(vALOC(k) + vREAL)) ELSE ROUND(vALOC(k)) END;
        MERGE INTO MEGA.CCS_TB_META_INJ_DIA T
        USING (SELECT vDIA DIA, vMAQ MAQ FROM DUAL) S
        ON (T.MTI_DT_DIA = S.DIA AND T.MAQ_IN_CODIGO = S.MAQ)
        WHEN MATCHED THEN UPDATE SET
             T.MTI_RE_PROGRAMADO = vPROG,
             T.MTI_RE_CAPACIDADE = vCAP,
             T.MTI_DT_GERACAO    = SYSDATE,
             T.MTI_RE_META       = CASE WHEN T.MTI_ST_ORIGEM = 'PROGRAMACAO' THEN vPROG ELSE T.MTI_RE_META END
        WHEN NOT MATCHED THEN INSERT (MTI_DT_DIA, MAQ_IN_CODIGO, MTI_RE_CAPACIDADE, MTI_RE_PROGRAMADO, MTI_RE_META, MTI_ST_ORIGEM, MTI_DT_GERACAO)
             VALUES (vDIA, vMAQ, vCAP, vPROG, vPROG, 'PROGRAMACAO', SYSDATE);
        k := vALOC.NEXT(k);
      END LOOP;
    END GRAVA;
  BEGIN
    DBMS_APPLICATION_INFO.SET_CLIENT_INFO('CCS_META_CARGA');
    --saldo programado de cada injetora (mesma regra do Sequenciamento/Estatisticas: CCS_VW_ESTAT_INJ_OPER), na ordem
    --Data PCP > Prior. Seq. > ordem; Data PCP futura so comeca no dia dela
    FOR O IN (SELECT O.MAQ, O.CIC_SALDO, O.DT_PCP
              FROM   MEGA.CCS_VW_ESTAT_INJ_OPER O
              WHERE  O.CIC_SALDO > 0
                AND  O.MAQ <> 10101
              ORDER BY O.MAQ, NVL(O.DT_PCP, vHOJE), NVL(O.PRIOR_SEQ, 999999), O.ORD, O.PLF)
    LOOP
      IF O.MAQ <> vMAQ THEN
         GRAVA;
         vALOC.DELETE;
         vMAQ := O.MAQ;
         SELECT NVL(NULLIF(MAX(C.MAQ_RE_CAP_CICLOS_DIA), 0), cCAP_PADRAO)
         INTO   vCAP
         FROM   MEGA.PRO_MAQUINACMPESP C
         WHERE  C.MAQ_TAB_IN_CODIGO = 207 AND C.MAQ_PAD_IN_CODIGO = 1 AND C.MAQ_IN_CODIGO = vMAQ;
         --hoje: o saldo ja desconta o apontado hoje; sobra hoje = meta de hoje (ja gravada) ou capacidade - apontado
         SELECT NVL(SUM(A.CIC), 0) INTO vREAL
         FROM   MEGA.CCS_VW_META_APT A
         WHERE  A.SETOR IN ('IFB', 'IMB') AND A.MAQ = vMAQ AND A.DT >= vHOJE AND A.DT < vHOJE + 1;
         SELECT MAX(I.MTI_RE_META), COUNT(*) INTO vMHOJE, vNHOJE
         FROM   MEGA.CCS_TB_META_INJ_DIA I
         WHERE  I.MTI_DT_DIA = vHOJE AND I.MAQ_IN_CODIGO = vMAQ AND I.MTI_ST_ORIGEM = 'MANUAL';
         vDIA := PROX(vHOJE);
         IF vDIA = vHOJE THEN
            vALOC(0) := 0;   --hoje sempre tem linha (mesmo se a injetora ja passou da capacidade)
            --[2026-12-02] hoje tambem acompanha a programacao (pedido do usuario); meta MANUAL de hoje manda na sobra
            vREM := GREATEST(CASE WHEN vNHOJE > 0 THEN NVL(vMHOJE, 0) ELSE vCAP END - vREAL, 0);
         ELSE
            vREM := vCAP;
         END IF;
      END IF;
      vSALDO := O.CIC_SALDO;
      vINI := PROX(GREATEST(NVL(O.DT_PCP, vHOJE), vHOJE));
      IF vINI > vDIA THEN
         vDIA := vINI;
         vREM := vCAP;
      END IF;
      WHILE vSALDO > 0 AND vDIA - vHOJE <= cMAX_DIAS LOOP
        IF vREM <= 0 THEN
           vDIA := PROX(vDIA + 1);
           vREM := vCAP;
        END IF;
        vTAKE := LEAST(vSALDO, vREM);
        k := vDIA - vHOJE;
        IF vALOC.EXISTS(k) THEN vALOC(k) := vALOC(k) + vTAKE; ELSE vALOC(k) := vTAKE; END IF;
        vSALDO := vSALDO - vTAKE;
        vREM   := vREM - vTAKE;
      END LOOP;
    END LOOP;
    GRAVA;
    --dias seguintes que nao tem mais programacao: a meta PROGRAMACAO sai; MANUAL fica; a de hoje fica
    DELETE FROM MEGA.CCS_TB_META_INJ_DIA I
     WHERE I.MTI_ST_ORIGEM = 'PROGRAMACAO'
       AND I.MTI_DT_DIA > vHOJE
       AND NVL(I.MTI_DT_GERACAO, DATE '1900-01-01') < vT0;
    DBMS_APPLICATION_INFO.SET_CLIENT_INFO(NULL);
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_APPLICATION_INFO.SET_CLIENT_INFO(NULL);
      ROLLBACK;
      RAISE;
  END P_GERA_META_INJ;

  PROCEDURE P_GERA_CALENDARIO(pATE DATE DEFAULT NULL) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
    vATE DATE := NVL(TRUNC(pATE), LAST_DAY(ADD_MONTHS(TRUNC(SYSDATE), 1)));
  BEGIN
    INSERT INTO MEGA.CCS_TB_META_DIA (MTD_DT_DIA, MTD_RE_INJ, MTD_RE_MON, MTD_RE_MET, MTD_RE_DES, MTD_RE_IFB, MTD_RE_IMB, MTD_ST_ORIGEM)
    SELECT C.DIA,
           CASE WHEN C.UTIL = 'S' THEN P.INJ END, CASE WHEN C.UTIL = 'S' THEN P.MON END,
           CASE WHEN C.UTIL = 'S' THEN P.MET END, CASE WHEN C.UTIL = 'S' THEN P.DES END,
           CASE WHEN C.UTIL = 'S' THEN P.IFB END, CASE WHEN C.UTIL = 'S' THEN P.IMB END,
           'PADRAO'
    FROM  (SELECT TRUNC(SYSDATE) + LEVEL - 1 DIA,
                  MEGA.CCS_PCK_SEQ_FILA.F_DIA_UTIL(TRUNC(SYSDATE) + LEVEL - 1) UTIL
           FROM   DUAL CONNECT BY LEVEL <= vATE - TRUNC(SYSDATE) + 1) C,
          (SELECT MAX(CASE WHEN MTA_ST_SETOR = 'INJ' AND MTA_BO_ATIVO = 'S' THEN MTA_RE_META END) INJ,
                  MAX(CASE WHEN MTA_ST_SETOR = 'MON' AND MTA_BO_ATIVO = 'S' THEN MTA_RE_META END) MON,
                  MAX(CASE WHEN MTA_ST_SETOR = 'MET' AND MTA_BO_ATIVO = 'S' THEN MTA_RE_META END) MET,
                  MAX(CASE WHEN MTA_ST_SETOR = 'DES' AND MTA_BO_ATIVO = 'S' THEN MTA_RE_META END) DES,
                  MAX(CASE WHEN MTA_ST_SETOR = 'IFB' AND MTA_BO_ATIVO = 'S' THEN MTA_RE_META END) IFB,
                  MAX(CASE WHEN MTA_ST_SETOR = 'IMB' AND MTA_BO_ATIVO = 'S' THEN MTA_RE_META END) IMB
           FROM   MEGA.CCS_TB_META_PRODUCAO) P
    WHERE  NOT EXISTS (SELECT 1 FROM MEGA.CCS_TB_META_DIA D WHERE D.MTD_DT_DIA = C.DIA);
    COMMIT;
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
      ROLLBACK;   --outra sessao gerou ao mesmo tempo
    WHEN OTHERS THEN
      ROLLBACK;
      RAISE;
  END P_GERA_CALENDARIO;

  PROCEDURE P_GERA(pDIA DATE, pFORCA VARCHAR2 DEFAULT 'N') IS
    PRAGMA AUTONOMOUS_TRANSACTION;
    vD     DATE := TRUNC(pDIA);
    vGER   DATE;
    vT0    NUMBER := DBMS_UTILITY.GET_TIME;
    vINI   DATE := TRUNC(pDIA, 'MM');
    vFIM   DATE := LAST_DAY(TRUNC(pDIA));
    vHOJE  DATE := TRUNC(SYSDATE);
    vVIVO  DATE;
  BEGIN
    vGER := F_TRAVA(vD);
    IF NVL(pFORCA, 'N') <> 'S' AND vGER IS NOT NULL AND vGER > SYSDATE - F_VALIDADE(vD) THEN
       ROLLBACK;   --outra sessao acabou de gerar
       RETURN;
    END IF;

    DELETE FROM MEGA.CCS_TB_META_SNAP_SETOR WHERE DIA = vD;
    DELETE FROM MEGA.CCS_TB_META_SNAP_INJ   WHERE DIA = vD;
    DELETE FROM MEGA.CCS_TB_META_SNAP_CAL   WHERE DIA_REF = vD;

    --relogios: uma linha por setor ativo
    INSERT INTO MEGA.CCS_TB_META_SNAP_SETOR
      (DIA, SETOR, NOME, CT, CT_NOME, ORDEM, META, REALIZADO, PECAS, ORDENS, PERC, FALTA, EXCEDENTE, ULTIMO_APONTAMENTO)
    SELECT vD, Y.SETOR, Y.NOME, Y.CT, Y.CT_NOME, Y.ORDEM,
           ROUND(Y.META), ROUND(Y.CIC), ROUND(Y.QTD), Y.ORDENS,
           ROUND(CASE WHEN Y.META > 0 THEN 100 * Y.CIC / Y.META END, 1),
           ROUND(CASE WHEN Y.META IS NOT NULL THEN GREATEST(Y.META - Y.CIC, 0) END),
           ROUND(CASE WHEN Y.META IS NOT NULL THEN GREATEST(Y.CIC - Y.META, 0) END),
           TO_CHAR(Y.ULT, 'HH24:MI')
    FROM  (SELECT M.MTA_ST_SETOR SETOR, M.MTA_ST_NOME NOME, M.MAQ_IN_CODIGO CT, M.MTA_IN_ORDEM ORDEM,
                  (SELECT MAX(Q.MAQ_ST_NOME) FROM MEGA.PRO_MAQUINA Q
                   WHERE  Q.MAQ_TAB_IN_CODIGO = 207 AND Q.MAQ_PAD_IN_CODIGO = 1 AND Q.MAQ_IN_CODIGO = M.MAQ_IN_CODIGO) CT_NOME,
                  F_META(M.MTA_ST_SETOR, vD) META,
                  NVL(R.CIC, 0) CIC, NVL(R.QTD, 0) QTD, NVL(R.ORDENS, 0) ORDENS, R.ULT
           FROM   MEGA.CCS_TB_META_PRODUCAO M,
                 (SELECT A.SETOR, SUM(A.CIC) CIC, SUM(A.QTD) QTD, COUNT(DISTINCT A.ORD) ORDENS, MAX(A.DT) ULT
                  FROM   MEGA.CCS_VW_META_APT A
                  WHERE  A.DT >= vD
                    AND  A.DT <  vD + 1
                  GROUP BY A.SETOR) R
           WHERE  R.SETOR (+) = M.MTA_ST_SETOR
             AND  M.MTA_BO_ATIVO = 'S') Y;

    --injecao por injetora, por grupo (IFB = Injecao FB, IMB = Injecao MB): participacao no grupo e % da meta do grupo
    --(injetoras com apontamento nos ultimos 30 dias aparecem mesmo zeradas)
    INSERT INTO MEGA.CCS_TB_META_SNAP_INJ (DIA, SEQ, SETOR, MAQ, NOME, CICLOS, PECAS, ORDENS, PART_PERC, META_PERC, META)
    SELECT vD, ROW_NUMBER() OVER (ORDER BY Y.SETOR, Y.CIC DESC, Y.NOME), Y.SETOR, Y.MAQ, Y.NOME,
           ROUND(Y.CIC), ROUND(Y.QTD), Y.ORDENS,
           ROUND(CASE WHEN Y.TOT > 0 THEN 100 * Y.CIC / Y.TOT END, 1),
           ROUND(CASE WHEN Y.META > 0 THEN 100 * Y.CIC / Y.META END, 1),
           ROUND(Y.META)
    FROM  (SELECT L.SETOR, L.MAQ,
                  (SELECT SUM(I.MTI_RE_META) FROM MEGA.CCS_TB_META_INJ_DIA I WHERE I.MTI_DT_DIA = vD AND I.MAQ_IN_CODIGO = L.MAQ) META,
                  (SELECT MAX(Q.MAQ_ST_NOME) FROM MEGA.PRO_MAQUINA Q
                   WHERE  Q.MAQ_TAB_IN_CODIGO = 207 AND Q.MAQ_PAD_IN_CODIGO = 1 AND Q.MAQ_IN_CODIGO = L.MAQ) NOME,
                  NVL(D.CIC, 0) CIC, NVL(D.QTD, 0) QTD, NVL(D.ORDENS, 0) ORDENS,
                  SUM(NVL(D.CIC, 0)) OVER (PARTITION BY L.SETOR) TOT
           FROM  (SELECT A.SETOR, A.MAQ
                  FROM   MEGA.CCS_VW_META_APT A
                  WHERE  A.SETOR IN ('IFB', 'IMB')
                    AND  A.DT   >= vD - 30
                    AND  A.DT   <  vD + 1
                  UNION
                  SELECT CASE WHEN I.MAQ_IN_CODIGO IN (SELECT G.MAQ_IN_CODIGO FROM MEGA.CCS_TB_INJ_GRUPO G WHERE G.GRU_ST_GRUPO = 'MB')
                              THEN 'IMB' ELSE 'IFB' END, I.MAQ_IN_CODIGO
                  FROM   MEGA.CCS_TB_META_INJ_DIA I
                  WHERE  I.MTI_DT_DIA = vD) L,
                 (SELECT A.SETOR, A.MAQ, SUM(A.CIC) CIC, SUM(A.QTD) QTD, COUNT(DISTINCT A.ORD) ORDENS
                  FROM   MEGA.CCS_VW_META_APT A
                  WHERE  A.SETOR IN ('IFB', 'IMB')
                    AND  A.DT   >= vD
                    AND  A.DT   <  vD + 1
                  GROUP BY A.SETOR, A.MAQ) D
           WHERE  D.SETOR (+) = L.SETOR
             AND  D.MAQ (+)   = L.MAQ) Y;

    --calendario do mes: dia encerrado com fechamento = valor do fechamento (releitura, se houver);
    --encerrado sem fechamento e hoje = calculo ao vivo (so a partir do primeiro dia sem fechamento); futuro = so a meta
    SELECT MIN(C.DIA)
    INTO   vVIVO
    FROM  (SELECT vINI + LEVEL - 1 DIA FROM DUAL CONNECT BY LEVEL <= LEAST(vFIM, vHOJE) - vINI + 1) C
    WHERE  NOT EXISTS (SELECT 1 FROM MEGA.CCS_TB_META_FECHAMENTO F WHERE F.DIA = C.DIA AND F.DT_FECH IS NOT NULL AND C.DIA < vHOJE);
    vVIVO := NVL(vVIVO, vFIM + 1);

    INSERT INTO MEGA.CCS_TB_META_SNAP_CAL (DIA_REF, DIA, SETOR, ORDEM, META, REALIZADO, PERC, SITUACAO, OBS)
    WITH R AS (SELECT /*+ MATERIALIZE */ A.SETOR, TRUNC(A.DT) DIA, SUM(A.CIC) CIC
               FROM   MEGA.CCS_VW_META_APT A
               WHERE  A.DT >= vVIVO
                 AND  A.DT <  LEAST(vFIM, vHOJE) + 1
               GROUP BY A.SETOR, TRUNC(A.DT)),
         C AS (SELECT vINI + LEVEL - 1 DIA FROM DUAL CONNECT BY LEVEL <= vFIM - vINI + 1)
    SELECT vD, Z.DIA, Z.SETOR, Z.ORDEM, ROUND(Z.META), ROUND(Z.REAL),
           ROUND(CASE WHEN Z.META > 0 AND Z.REAL IS NOT NULL THEN 100 * Z.REAL / Z.META END, 1),
           Z.SIT, Z.OBS
    FROM  (SELECT C.DIA, M.MTA_ST_SETOR SETOR, M.MTA_IN_ORDEM ORDEM,
                  NVL(F.META, F_META(M.MTA_ST_SETOR, C.DIA)) META,
                  CASE WHEN C.DIA > vHOJE THEN NULL
                       WHEN F.DT_FECH IS NOT NULL AND C.DIA < vHOJE THEN NVL(F.REALIZADO_FINAL, F.REALIZADO_FECH)
                       ELSE NVL(R.CIC, 0) END REAL,
                  CASE WHEN C.DIA < vHOJE THEN 'F' WHEN C.DIA = vHOJE THEN 'A' ELSE 'P' END SIT,
                  (SELECT MAX(D.MTD_ST_OBS) FROM MEGA.CCS_TB_META_DIA D WHERE D.MTD_DT_DIA = C.DIA) OBS
           FROM   C, MEGA.CCS_TB_META_PRODUCAO M, MEGA.CCS_TB_META_FECHAMENTO F, R
           WHERE  M.MTA_BO_ATIVO = 'S'
             AND  F.DIA   (+) = C.DIA
             AND  F.SETOR (+) = M.MTA_ST_SETOR
             AND  R.SETOR (+) = M.MTA_ST_SETOR
             AND  R.DIA   (+) = C.DIA) Z;

    UPDATE MEGA.CCS_TB_META_SNAP_CTRL
       SET DT_GERACAO = SYSDATE,
           MS_GERACAO = (DBMS_UTILITY.GET_TIME - vT0) * 10
     WHERE DIA = vD;
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      RAISE;
  END P_GERA;

  PROCEDURE P_ATUALIZA_JOB IS
  BEGIN
    --[2026-12-02] meta da injecao: insert/update automatico a cada 10 minutos (pedido do usuario)
    IF MOD(TO_NUMBER(TO_CHAR(SYSDATE, 'MI')), 10) = 0 THEN
       P_GERA_META_INJ('N');
    END IF;
    P_FECHA_PENDENTES;
    P_GERA(TRUNC(SYSDATE), 'S');
    --1 vez por hora (minuto 0): calendario ate o fim do proximo mes e limpeza das fotos com mais de 60 dias
    IF TO_CHAR(SYSDATE, 'MI') = '00' THEN
       P_GERA_CALENDARIO;
       DELETE FROM MEGA.CCS_TB_META_SNAP_SETOR WHERE DIA     < TRUNC(SYSDATE) - 60;
       DELETE FROM MEGA.CCS_TB_META_SNAP_INJ   WHERE DIA     < TRUNC(SYSDATE) - 60;
       DELETE FROM MEGA.CCS_TB_META_SNAP_CAL   WHERE DIA_REF < TRUNC(SYSDATE) - 60;
       DELETE FROM MEGA.CCS_TB_META_SNAP_CTRL  WHERE DIA     < TRUNC(SYSDATE) - 60;
       COMMIT;
    END IF;
  END P_ATUALIZA_JOB;

  --foto do dia valida? senao gera (job parado ou dia passado escolhido na tela); com o job parado, a tela
  --tambem faz os fechamentos pendentes
  PROCEDURE P_GARANTE(pDIA DATE) IS
    vGER DATE;
  BEGIN
    SELECT MAX(C.DT_GERACAO) INTO vGER FROM MEGA.CCS_TB_META_SNAP_CTRL C WHERE C.DIA = TRUNC(pDIA);
    IF vGER IS NULL OR vGER <= SYSDATE - F_VALIDADE(pDIA) THEN
       IF TRUNC(pDIA) = TRUNC(SYSDATE) THEN
          P_FECHA_PENDENTES;
       END IF;
       P_GERA(pDIA, 'N');
    END IF;
  END P_GARANTE;

  PROCEDURE P_GET_METAS(pDATA VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
    vD DATE := F_DIA(pDATA);
  BEGIN
    P_GARANTE(vD);
    OPEN pRESULT FOR
      SELECT S.SETOR, S.NOME, S.CT, S.CT_NOME, S.ORDEM, S.META, S.REALIZADO, S.PECAS, S.ORDENS,
             S.PERC, S.FALTA, S.EXCEDENTE, S.ULTIMO_APONTAMENTO, TO_CHAR(S.DIA, 'DD/MM/YYYY') DIA,
             (SELECT TO_CHAR(C.DT_GERACAO, 'HH24:MI:SS') FROM MEGA.CCS_TB_META_SNAP_CTRL C WHERE C.DIA = S.DIA) CALCULADO_AS,
             (SELECT MAX(D.MTD_ST_OBS) FROM MEGA.CCS_TB_META_DIA D WHERE D.MTD_DT_DIA = S.DIA) OBS_DIA
      FROM   MEGA.CCS_TB_META_SNAP_SETOR S
      WHERE  S.DIA = vD
      ORDER BY S.ORDEM, S.SETOR;
  END P_GET_METAS;

  PROCEDURE P_GET_INJETORAS(pDATA VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
    vD DATE := F_DIA(pDATA);
  BEGIN
    P_GARANTE(vD);
    OPEN pRESULT FOR
      SELECT I.SETOR, I.MAQ, I.NOME, I.CICLOS, I.PECAS, I.ORDENS, I.PART_PERC, I.META_PERC, I.META
      FROM   MEGA.CCS_TB_META_SNAP_INJ I
      WHERE  I.DIA = vD
      ORDER BY I.SEQ;
  END P_GET_INJETORAS;

  PROCEDURE P_GET_CALENDARIO(pDATA VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
    vD DATE := F_DIA(pDATA);
  BEGIN
    P_GARANTE(vD);
    OPEN pRESULT FOR
      SELECT TO_CHAR(C.DIA, 'DD/MM/YYYY') DIA, C.SETOR, C.ORDEM, C.META, C.REALIZADO, C.PERC, C.SITUACAO, C.OBS
      FROM   MEGA.CCS_TB_META_SNAP_CAL C
      WHERE  C.DIA_REF = vD
      ORDER BY C.DIA, C.ORDEM;
  END P_GET_CALENDARIO;

END CCS_PCK_META_PRODUCAO;
/
