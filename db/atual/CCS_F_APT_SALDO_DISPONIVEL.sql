CREATE OR REPLACE FUNCTION MEGA.CCS_F_APT_SALDO_DISPONIVEL(pORG          IN NUMBER,
                                                          pFILIAL       IN NUMBER,
                                                          pSEQ          IN NUMBER,
                                                          pORDEM        IN NUMBER,
                                                          pSEQOPERACAO  IN NUMBER) RETURN NUMBER IS
/*==============================================================================
  [2026-11-17 - RONALDO FAJAN]
  QUANTO AINDA PODE SER APONTADO (boas) na ordem x operacao, para a tela
  "Apontar Ordem" do app (frmApontaOrdem).

  Espelha as travas da CCS_P_APONTA_ORDEM_APP_V2, nesta ordem:
    1) operacao concluida (CCS_F_APT_OPER_CONCLUIDA = 'S')       -> 0
    2) POD_RE_QTDE_SALDO_APO da CCS_VW_SALDO_PROG_ORDEM_APO_NEW
    3) operacao que nao e a 1a: POD_RE_QTDE_APO_MAX
    4) operacao SEM controle de saldo com refugo em CT anterior com saldo:
       boas do ultimo CT com saldo - (real + refugo desta operacao)
  Sem linha na view (ordem/operacao encerrada) devolve 0.
  Rotina so de leitura; em qualquer falha devolve NULL (a tela nao mostra).
  Se mudar trava na V2, mudar aqui tambem.
==============================================================================*/
  vSALDO    NUMBER;
  vMAX      NUMBER;
  vPRIMEIRA NUMBER;
  vCS_OP    VARCHAR2(1);
  vFEITO_OP NUMBER;
  vREF_ANT  NUMBER;
  vSEQ_ANT  NUMBER;
  vBOAS_ANT NUMBER;
BEGIN
  IF NVL(MEGA.CCS_F_APT_OPER_CONCLUIDA(pORG, pFILIAL, pSEQ, pORDEM, pSEQOPERACAO), 'N') = 'S' THEN
    RETURN 0;
  END IF;

  BEGIN
    SELECT A.POD_RE_QTDE_SALDO_APO, A.POD_RE_QTDE_APO_MAX
      INTO vSALDO, vMAX
      FROM MEGA.CCS_VW_SALDO_PROG_ORDEM_APO_NEW A
     WHERE A.ORG_IN_CODIGO     = pORG
       AND A.FIL_IN_CODIGO     = pFILIAL
       AND A.ORD_IN_CODIGO     = pORDEM
       AND A.ORD_SEQ_IN_CODIGO = pSEQ
       AND A.PLF_IN_SQOPERACAO = pSEQOPERACAO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN 0;
  END;
  vSALDO := NVL(vSALDO, 0);

  SELECT MIN(P.PLF_IN_SQOPERACAO)
    INTO vPRIMEIRA
    FROM MEGA.PRO_PROG_ORDEM P
   WHERE P.ORG_IN_CODIGO     = pORG
     AND P.FIL_IN_CODIGO     = pFILIAL
     AND P.ORD_SEQ_IN_CODIGO = pSEQ
     AND P.ORD_IN_CODIGO     = pORDEM;
  IF pSEQOPERACAO > NVL(vPRIMEIRA, pSEQOPERACAO) THEN
    vSALDO := LEAST(vSALDO, NVL(vMAX, 0));
  END IF;

  SELECT NVL(MAX(OC.OPR_BO_CONTROLASALDO), 'N'),
         NVL(MAX(NVL(P.POD_RE_QTDEREAL, 0) + NVL(P.POD_RE_QTDEREFUGADA, 0)), 0)
    INTO vCS_OP, vFEITO_OP
    FROM MEGA.PRO_PROG_ORDEM P, MEGA.PRO_OPERACOESCMPESP OC
   WHERE P.ORG_IN_CODIGO      = pORG
     AND P.FIL_IN_CODIGO      = pFILIAL
     AND P.ORD_SEQ_IN_CODIGO  = pSEQ
     AND P.ORD_IN_CODIGO      = pORDEM
     AND P.PLF_IN_SQOPERACAO  = pSEQOPERACAO
     AND OC.OPR_TAB_IN_CODIGO (+) = P.OPR_TAB_IN_CODIGO
     AND OC.OPR_PAD_IN_CODIGO (+) = P.OPR_PAD_IN_CODIGO
     AND OC.OPR_IN_CODIGO     (+) = P.OPR_IN_CODIGO;

  IF vCS_OP <> 'S' THEN
    SELECT NVL(SUM(NVL(P.POD_RE_QTDEREFUGADA, 0)), 0), MAX(P.PLF_IN_SQOPERACAO)
      INTO vREF_ANT, vSEQ_ANT
      FROM MEGA.PRO_PROG_ORDEM P, MEGA.PRO_OPERACOESCMPESP OC
     WHERE P.ORG_IN_CODIGO      = pORG
       AND P.FIL_IN_CODIGO      = pFILIAL
       AND P.ORD_SEQ_IN_CODIGO  = pSEQ
       AND P.ORD_IN_CODIGO      = pORDEM
       AND P.PLF_IN_SQOPERACAO  < pSEQOPERACAO
       AND P.TMP_CH_APONTA      = 'S'
       AND OC.OPR_TAB_IN_CODIGO = P.OPR_TAB_IN_CODIGO
       AND OC.OPR_PAD_IN_CODIGO = P.OPR_PAD_IN_CODIGO
       AND OC.OPR_IN_CODIGO     = P.OPR_IN_CODIGO
       AND OC.OPR_BO_CONTROLASALDO = 'S';
    IF vREF_ANT > 0 AND vSEQ_ANT IS NOT NULL THEN
      SELECT NVL(MAX(NVL(P.POD_RE_QTDEREAL, 0)), 0)
        INTO vBOAS_ANT
        FROM MEGA.PRO_PROG_ORDEM P
       WHERE P.ORG_IN_CODIGO     = pORG
         AND P.FIL_IN_CODIGO     = pFILIAL
         AND P.ORD_SEQ_IN_CODIGO = pSEQ
         AND P.ORD_IN_CODIGO     = pORDEM
         AND P.PLF_IN_SQOPERACAO = vSEQ_ANT;
      vSALDO := LEAST(vSALDO, vBOAS_ANT - vFEITO_OP);
    END IF;
  END IF;

  RETURN GREATEST(TRUNC(vSALDO), 0);
EXCEPTION
  WHEN OTHERS THEN
    RETURN NULL;
END CCS_F_APT_SALDO_DISPONIVEL;
