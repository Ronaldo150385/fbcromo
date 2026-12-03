CREATE OR REPLACE FUNCTION MEGA.CCS_F_APT_OPER_CONCLUIDA(pORG_IN_CODIGO     IN NUMBER,
                                                        pFIL_IN_CODIGO     IN NUMBER,
                                                        pORD_SEQ_IN_CODIGO IN NUMBER,
                                                        pORD_IN_CODIGO     IN NUMBER,
                                                        pPLF_IN_SQOPERACAO IN NUMBER) RETURN VARCHAR2 IS
/*==============================================================================
  [2026-11-17 - RONALDO FAJAN]
  'S' = a operacao ja recebeu tudo o que ainda pode chegar a ela e NAO aceita mais
  apontamento (nem boas nem refugo). 'N' = ainda ha o que apontar. NULL = fora da
  regra (operacao inexistente, sem apontamento no app, ou que nao controla saldo e
  nao e a ultima da ordem, como remessa/retorno de terceiros).

  NECESSARIA EFETIVA = qtde da ordem - refugo das operacoes ANTERIORES que controlam
  saldo. O que foi refugado antes nao chega mais a esta etapa: com 400 na ordem e
  20 refugadas no verniz top, o desgalho conclui com 380.
  CONCLUIDA = boas + refugo desta operacao >= necessaria efetiva.

  Por que nao o saldo da CCS_F_SALDO_ORD_OP_APO_NEW: saldo 0 tambem acontece quando a
  etapa anterior ainda esta no meio (verniz fez 200 de 400, desgalho fez 200). Ali
  a operacao nao esta concluida, so esperando. Esse caso continua com a trava de
  saldo da V2 e com o aviso.
  Por que nao POD_ST_SITUACAO = 'EN': o calculo na hora acompanha o estorno. Se um
  apontamento for estornado, a operacao volta a aceitar sem ninguem reabrir.

  Usada pela CCS_P_APONTA_ORDEM_APP_V2 (bloqueio), pela grade do app (CUMPRIDA) e
  pela CCS_P_APT_AVISO_QTDE_REFUGO.
==============================================================================*/
  vNEC        NUMBER;
  vFEITO      NUMBER;
  vCONTROLA   VARCHAR2(1);
  vULTIMA     NUMBER;
  vREF_ANT    NUMBER;
BEGIN
  SELECT MAX(P.POD_RE_QTDENECESSARIA),
         MAX(NVL(P.POD_RE_QTDEREAL, 0) + NVL(P.POD_RE_QTDEREFUGADA, 0)),
         NVL(MAX(OC.OPR_BO_CONTROLASALDO), 'N')
    INTO vNEC, vFEITO, vCONTROLA
    FROM MEGA.PRO_PROG_ORDEM P, MEGA.PRO_OPERACOESCMPESP OC
   WHERE P.ORG_TAB_IN_CODIGO = 53 AND P.ORG_PAD_IN_CODIGO = 1
     AND P.ORG_IN_CODIGO     = pORG_IN_CODIGO
     AND P.ORG_TAU_ST_CODIGO = 'G'
     AND P.FIL_IN_CODIGO     = pFIL_IN_CODIGO
     AND P.ORD_TAB_IN_CODIGO = 218
     AND P.ORD_SEQ_IN_CODIGO = pORD_SEQ_IN_CODIGO
     AND P.ORD_IN_CODIGO     = pORD_IN_CODIGO
     AND P.PLF_IN_SQOPERACAO = pPLF_IN_SQOPERACAO
     AND P.TMP_CH_APONTA     = 'S'
     AND OC.OPR_TAB_IN_CODIGO (+) = P.OPR_TAB_IN_CODIGO
     AND OC.OPR_PAD_IN_CODIGO (+) = P.OPR_PAD_IN_CODIGO
     AND OC.OPR_IN_CODIGO     (+) = P.OPR_IN_CODIGO;

  IF vNEC IS NULL OR vNEC <= 0 THEN
    RETURN NULL;
  END IF;

  IF vCONTROLA <> 'S' THEN
    SELECT MAX(P.PLF_IN_SQOPERACAO) INTO vULTIMA
      FROM MEGA.PRO_PROG_ORDEM P
     WHERE P.ORG_TAB_IN_CODIGO = 53 AND P.ORG_PAD_IN_CODIGO = 1
       AND P.ORG_IN_CODIGO     = pORG_IN_CODIGO
       AND P.ORG_TAU_ST_CODIGO = 'G'
       AND P.FIL_IN_CODIGO     = pFIL_IN_CODIGO
       AND P.ORD_TAB_IN_CODIGO = 218
       AND P.ORD_SEQ_IN_CODIGO = pORD_SEQ_IN_CODIGO
       AND P.ORD_IN_CODIGO     = pORD_IN_CODIGO
       AND P.TMP_CH_APONTA     = 'S';
    IF NVL(vULTIMA, -1) <> pPLF_IN_SQOPERACAO THEN
      RETURN NULL; --terceiros e afins: movimentacao, fora da regra
    END IF;
  END IF;

  SELECT NVL(SUM(NVL(P.POD_RE_QTDEREFUGADA, 0)), 0)
    INTO vREF_ANT
    FROM MEGA.PRO_PROG_ORDEM P, MEGA.PRO_OPERACOESCMPESP OC
   WHERE P.ORG_TAB_IN_CODIGO = 53 AND P.ORG_PAD_IN_CODIGO = 1
     AND P.ORG_IN_CODIGO     = pORG_IN_CODIGO
     AND P.ORG_TAU_ST_CODIGO = 'G'
     AND P.FIL_IN_CODIGO     = pFIL_IN_CODIGO
     AND P.ORD_TAB_IN_CODIGO = 218
     AND P.ORD_SEQ_IN_CODIGO = pORD_SEQ_IN_CODIGO
     AND P.ORD_IN_CODIGO     = pORD_IN_CODIGO
     AND P.PLF_IN_SQOPERACAO < pPLF_IN_SQOPERACAO
     AND P.TMP_CH_APONTA     = 'S'
     AND OC.OPR_TAB_IN_CODIGO = P.OPR_TAB_IN_CODIGO
     AND OC.OPR_PAD_IN_CODIGO = P.OPR_PAD_IN_CODIGO
     AND OC.OPR_IN_CODIGO     = P.OPR_IN_CODIGO
     AND OC.OPR_BO_CONTROLASALDO = 'S';

  IF vFEITO >= GREATEST(vNEC - vREF_ANT, 0) THEN
    RETURN 'S';
  END IF;
  RETURN 'N';
EXCEPTION
  WHEN OTHERS THEN
    RETURN NULL; --na duvida, nao bloqueia
END CCS_F_APT_OPER_CONCLUIDA;
