CREATE OR REPLACE PROCEDURE MEGA.CCS_P_APT_GRAVA_REFUGO_OPER(pORG_IN_CODIGO     IN NUMBER,
                                                           pFIL_IN_CODIGO     IN NUMBER,
                                                           pORD_SEQ_IN_CODIGO IN NUMBER,
                                                           pORD_IN_CODIGO     IN NUMBER,
                                                           pPLF_IN_SQOPERACAO IN NUMBER,
                                                           pSYS_GUID          IN VARCHAR2) IS
/*==============================================================================
  [2026-11-17 - RONALDO FAJAN]
  REFUGO NAS OPERACOES INTERMEDIARIAS (injecao, montagem, verniz, metalizacao...).

  Desde 16/09 a aba de refugo aparece em toda operacao com controle de saldo
  (CCS_PCK_APONTAMENTO.P_GET_DADOS_ORDEM). Porem, fora da ultima operacao, a
  CCS_P_APONTA_ORDEM_APP_V2 aponta pela CCS_P_APONTA_SEMDDE_ORDEM, que grava
  APO_RE_QUANTIDADEREF = 0 fixo. O refugo ficava 'N' (pendente) para sempre em
  CCS_TB_APT_SUBPRODUTO. Desde 16/09 houve 1 refugo intermediario gravado contra
  319 no CT 20202, e 29 lancamentos (~5,3 mil pecas) ficaram perdidos.

  A V2 chama esta rotina logo depois da SEMDDE e antes da P_ATUALIZA_PROG_ORDEM.
  Ela grava no apontamento recem-criado:
    - a quantidade refugada (APO_RE_QUANTIDADEREF);
    - os motivos em PRO_APONTAREFUGO, somados por motivo (o motivo faz parte
      da PK), como a CCS_P_ATUAPONTA_ESTOQUE_ORD faz na ultima operacao;
    - o lancamento do app como apontado.
  Depois recalcula o refugado da ORDEM (todas as operacoes) e encerra a ordem
  se boas + refugo >= quantidade da ordem (regra do cliente, a mesma da
  P_PROCESSOPENDENTEAPONTAMENTO).

  Por que o refugado da ordem e recalculado aqui: o encerramento na ultima
  operacao compara recebido + ORD_RE_QTDE_REFUGADA com a quantidade, e a
  ATUAPONTA so recalcula esse campo quando a ULTIMA operacao tem refugo. Sem
  isto, ordem com refugo so nas etapas anteriores nunca fecharia.

  NAO movimenta estoque e NAO baixa demanda (decisao do cliente). A operacao
  seguinte recebe so as boas: a CCS_F_SALDO_ORD_OP_APO_NEW ja faz
  saldo = boas da anterior - (boas + refugo da atual).
  A reposicao continua como esta: OPR do semi no meio do processo
  (CCS_P_GERA_OPR_COMPL_REFUGO, quando o componente encerra com refugo) e OPR
  do acabado + semi no final (CCS_P_GERA_ORD_PDV_FABE_REP).

  Nao faz COMMIT (a V2 comita). Erro aqui sobe para a V2, que desfaz o
  apontamento e mostra a mensagem: melhor do que perder o refugo calado.
==============================================================================*/
  vQTDE_REF NUMBER := 0;
  vAPO_SEQ  NUMBER;
BEGIN
  SELECT NVL(SUM(R.APTS_IN_QDTE), 0)
    INTO vQTDE_REF
    FROM MEGA.CCS_TB_APT_SUBPRODUTO R
   WHERE R.APTS_ST_SYSGUID   = pSYS_GUID
     AND R.ORD_IN_CODIGO     = pORD_IN_CODIGO
     AND R.PLF_IN_SQOPERACAO = pPLF_IN_SQOPERACAO
     AND NVL(R.APTS_CH_REFUGO, 'N')   = 'S'
     AND NVL(R.APTS_CH_APONTADO, 'N') = 'N';

  IF vQTDE_REF <= 0 THEN
    RETURN;
  END IF;

  --Apontamento que a SEMDDE acabou de inserir nesta transacao
  SELECT MAX(A.APO_IN_SEQUENCIA)
    INTO vAPO_SEQ
    FROM MEGA.PRO_APONTAORDEM A
   WHERE A.ORG_TAB_IN_CODIGO = 53
     AND A.ORG_PAD_IN_CODIGO = 1
     AND A.ORG_IN_CODIGO     = pORG_IN_CODIGO
     AND A.ORG_TAU_ST_CODIGO = 'G'
     AND A.FIL_IN_CODIGO     = pFIL_IN_CODIGO
     AND A.ORD_TAB_IN_CODIGO = 218
     AND A.ORD_SEQ_IN_CODIGO = pORD_SEQ_IN_CODIGO
     AND A.ORD_IN_CODIGO     = pORD_IN_CODIGO
     AND A.PLF_IN_SQOPERACAO = pPLF_IN_SQOPERACAO
     AND NVL(A.APO_RE_QUANTIDADEREF, 0) = 0;

  IF vAPO_SEQ IS NULL THEN
    RAISE_APPLICATION_ERROR(-20961, 'Refugo da operacao ' || pPLF_IN_SQOPERACAO ||
                            ' da ordem ' || pORD_IN_CODIGO || ' sem apontamento para gravar.');
  END IF;

  UPDATE MEGA.PRO_APONTAORDEM A
     SET A.APO_RE_QUANTIDADEREF = vQTDE_REF
   WHERE A.APO_IN_SEQUENCIA = vAPO_SEQ;

  INSERT INTO MEGA.PRO_APONTAREFUGO
    (APO_IN_SEQUENCIA, REF_TAB_IN_CODIGO, REF_PAD_IN_CODIGO, REF_IN_CODIGO,
     REF_RE_QUANTIDADE, REF_ST_OBSERVACAO)
  SELECT vAPO_SEQ, 137, 1, R.REF_IN_CODIGO, SUM(R.APTS_IN_QDTE), NULL
    FROM MEGA.CCS_TB_APT_SUBPRODUTO R
   WHERE R.APTS_ST_SYSGUID   = pSYS_GUID
     AND R.ORD_IN_CODIGO     = pORD_IN_CODIGO
     AND R.PLF_IN_SQOPERACAO = pPLF_IN_SQOPERACAO
     AND NVL(R.APTS_CH_REFUGO, 'N')   = 'S'
     AND NVL(R.APTS_CH_APONTADO, 'N') = 'N'
   GROUP BY R.REF_IN_CODIGO;

  UPDATE MEGA.CCS_TB_APT_SUBPRODUTO R
     SET R.APTS_CH_APONTADO = 'S',
         R.APO_IN_SEQUENCIA = vAPO_SEQ
   WHERE R.APTS_ST_SYSGUID   = pSYS_GUID
     AND R.ORD_IN_CODIGO     = pORD_IN_CODIGO
     AND R.PLF_IN_SQOPERACAO = pPLF_IN_SQOPERACAO
     AND NVL(R.APTS_CH_REFUGO, 'N')   = 'S'
     AND NVL(R.APTS_CH_APONTADO, 'N') = 'N';

  --Refugado da ordem = soma de todas as operacoes (idempotente)
  UPDATE MEGA.PRO_ORDENS O
     SET O.ORD_RE_QTDE_REFUGADA = (SELECT NVL(SUM(APO.APO_RE_QUANTIDADEREF), 0)
                                     FROM MEGA.PRO_APONTAORDEM APO
                                    WHERE APO.ORG_TAB_IN_CODIGO = O.ORG_TAB_IN_CODIGO
                                      AND APO.ORG_PAD_IN_CODIGO = O.ORG_PAD_IN_CODIGO
                                      AND APO.ORG_IN_CODIGO     = O.ORG_IN_CODIGO
                                      AND APO.ORG_TAU_ST_CODIGO = O.ORG_TAU_ST_CODIGO
                                      AND APO.FIL_IN_CODIGO     = O.FIL_IN_CODIGO
                                      AND APO.ORD_TAB_IN_CODIGO = O.ORD_TAB_IN_CODIGO
                                      AND APO.ORD_SEQ_IN_CODIGO = O.ORD_SEQ_IN_CODIGO
                                      AND APO.ORD_IN_CODIGO     = O.ORD_IN_CODIGO)
   WHERE O.ORG_TAB_IN_CODIGO = 53
     AND O.ORG_PAD_IN_CODIGO = 1
     AND O.ORG_IN_CODIGO     = pORG_IN_CODIGO
     AND O.ORG_TAU_ST_CODIGO = 'G'
     AND O.FIL_IN_CODIGO     = pFIL_IN_CODIGO
     AND O.ORD_TAB_IN_CODIGO = 218
     AND O.ORD_SEQ_IN_CODIGO = pORD_SEQ_IN_CODIGO
     AND O.ORD_IN_CODIGO     = pORD_IN_CODIGO;

  --Regra do cliente: fecha quando boas + refugo >= quantidade da ordem
  UPDATE MEGA.PRO_ORDENS O
     SET O.ORD_ST_SITUACAO = 'EN'
   WHERE O.ORG_TAB_IN_CODIGO = 53
     AND O.ORG_PAD_IN_CODIGO = 1
     AND O.ORG_IN_CODIGO     = pORG_IN_CODIGO
     AND O.ORG_TAU_ST_CODIGO = 'G'
     AND O.FIL_IN_CODIGO     = pFIL_IN_CODIGO
     AND O.ORD_TAB_IN_CODIGO = 218
     AND O.ORD_SEQ_IN_CODIGO = pORD_SEQ_IN_CODIGO
     AND O.ORD_IN_CODIGO     = pORD_IN_CODIGO
     AND O.ORD_ST_SITUACAO NOT IN ('EN', 'CA')
     AND NVL(O.ORD_RE_QTDE_RECEBIDA, 0) + NVL(O.ORD_RE_QTDE_REFUGADA, 0) >= NVL(O.ORD_RE_QTDE_ORDEM, 0);
END CCS_P_APT_GRAVA_REFUGO_OPER;
