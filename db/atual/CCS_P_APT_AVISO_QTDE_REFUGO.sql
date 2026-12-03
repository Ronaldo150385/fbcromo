CREATE OR REPLACE PROCEDURE MEGA.CCS_P_APT_AVISO_QTDE_REFUGO(pORG          IN NUMBER,
                                                           pFILIAL       IN NUMBER,
                                                           pORDEM        IN NUMBER,
                                                           pSEQ          IN NUMBER,
                                                           pSEQOPERACAO  IN NUMBER,
                                                           pQUANTIDADE   IN NUMBER,
                                                           pSYS_GUID     IN VARCHAR2,
                                                           pRESULT       OUT SYS_REFCURSOR) IS
/*==============================================================================
  [2026-11-17 - RONALDO FAJAN]
  AVISO NO APP: QUANTIDADE BOA + REFUGO ACIMA DO SALDO DA OPERACAO.

  Desde 09/11 o refugo passou a ser digitado tambem como quantidade boa
  (ex.: ordem 108651, op. 100: saldo 176, apontado 176 bons + 176 refugo).
  O recebido da ordem chega ao pedido, o estoque entra a mais, e nenhuma
  reposicao e gerada: o processo oficial repoe pedido - recebido, e esse
  calculo da 0.

  A trava da CCS_P_APONTA_ORDEM_APP_V2 compara so a quantidade boa com o
  POD_RE_QTDE_APO_MAX (CCS_VW_SALDO_PROG_ORDEM_APO_NEW). O refugo fica de fora.
  Por decisao do cliente, aqui NAO se bloqueia: o app chama esta rotina antes
  da V2 e, com RETORNO = 'AVISO', pede confirmacao ao operador.

  RETORNO
    'AVISO' quantidade + refugo pendente da transacao (SYS_GUID) > saldo maximo
    'OK'    sem excesso, sem regra de saldo para a operacao, ou quando a propria
            V2 ja vai recusar (quantidade boa sozinha acima do saldo em operacao
            que nao e a primeira). Assim o operador nao recebe aviso e erro
            pelo mesmo motivo.
  Rotina so de leitura. Em qualquer falha devolve 'OK': o aviso nunca pode
  impedir o apontamento.

  [2026-11-17 - RONALDO FAJAN] O PERMITIDO passou a ser o POD_RE_QTDE_SALDO_APO,
  o que RESTA pela regra entre CTs. Na 1a versao era o POD_RE_QTDE_APO_MAX, mas
  em operacao com OPR_BO_PERMITE_TOL='S' (102 injecao, 106 verniz base,
  205 pesagem-expedicao) esse campo e o TOTAL da ordem x tolerancia (500 -> 525),
  sem descontar o ja apontado. Na 205, onde acontece quase todo o refugo, o caso
  da 108651 (176 + 176 = 352 contra 525) nao avisava. O APO_MAX continua sendo
  usado so para saber se a propria V2 vai recusar.
  Medido nas 2.727 ordens fechadas com op. 205 desde 01/10: 54 tiveram boa +
  refugo acima do que veio da operacao anterior, 53 delas com refugo (o erro de
  digitacao) e 1 sem.
==============================================================================*/
  vQTDE_REF   NUMBER := 0;
  vQTDE_MAX   NUMBER;
  vQTDE_SALDO NUMBER;
  vPRIMEIRA   NUMBER;
  vRETORNO    VARCHAR2(10) := 'OK';
  vMSG        VARCHAR2(1000);
BEGIN
  BEGIN
    SELECT NVL(SUM(R.APTS_IN_QDTE), 0)
      INTO vQTDE_REF
      FROM MEGA.CCS_TB_APT_SUBPRODUTO R
     WHERE R.APTS_ST_SYSGUID = pSYS_GUID
       AND NVL(R.APTS_CH_REFUGO, 'N') = 'S'
       AND NVL(R.APTS_CH_APONTADO, 'N') = 'N';

    BEGIN
      SELECT A.POD_RE_QTDE_APO_MAX, A.POD_RE_QTDE_SALDO_APO
        INTO vQTDE_MAX, vQTDE_SALDO
        FROM MEGA.CCS_VW_SALDO_PROG_ORDEM_APO_NEW A
       WHERE A.ORG_IN_CODIGO     = pORG
         AND A.FIL_IN_CODIGO     = pFILIAL
         AND A.ORD_IN_CODIGO     = pORDEM
         AND A.ORD_SEQ_IN_CODIGO = pSEQ
         AND A.PLF_IN_SQOPERACAO = pSEQOPERACAO;
    EXCEPTION
      WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
        vQTDE_MAX   := NULL;
        vQTDE_SALDO := NULL;
    END;

    SELECT MIN(P.PLF_IN_SQOPERACAO)
      INTO vPRIMEIRA
      FROM MEGA.PRO_PROG_ORDEM P
     WHERE P.ORG_IN_CODIGO     = pORG
       AND P.ORD_TAB_IN_CODIGO = 218
       AND P.ORD_SEQ_IN_CODIGO = pSEQ
       AND P.ORD_IN_CODIGO     = pORDEM;

    --[2026-11-17 - RONALDO FAJAN] Ultima operacao SEM controle de saldo (pesagem do
    --injetado, op. 204): a view devolve necessaria - real e deixa pesar a ordem
    --cheia mesmo com refugo na injecao. Aqui o permitido passa a ser as boas da
    --ultima etapa com saldo menos o que esta operacao ja apontou (boas + refugo).
    IF vQTDE_SALDO IS NOT NULL THEN
      DECLARE
        vULTIMA    NUMBER;
        vCONTROLA  VARCHAR2(1);
        vBOAS_ANT  NUMBER;
        vJA_APT    NUMBER;
      BEGIN
        SELECT MAX(P.PLF_IN_SQOPERACAO) INTO vULTIMA
          FROM MEGA.PRO_PROG_ORDEM P
         WHERE P.ORG_IN_CODIGO = pORG AND P.ORD_TAB_IN_CODIGO = 218
           AND P.ORD_SEQ_IN_CODIGO = pSEQ AND P.ORD_IN_CODIGO = pORDEM
           AND P.TMP_CH_APONTA = 'S';

        IF pSEQOPERACAO = vULTIMA THEN
          SELECT NVL(MAX(OC.OPR_BO_CONTROLASALDO), 'N'),
                 NVL(MAX(P.POD_RE_QTDEREAL), 0) + NVL(MAX(P.POD_RE_QTDEREFUGADA), 0)
            INTO vCONTROLA, vJA_APT
            FROM MEGA.PRO_PROG_ORDEM P, MEGA.PRO_OPERACOESCMPESP OC
           WHERE P.ORG_IN_CODIGO = pORG AND P.ORD_TAB_IN_CODIGO = 218
             AND P.ORD_SEQ_IN_CODIGO = pSEQ AND P.ORD_IN_CODIGO = pORDEM
             AND P.PLF_IN_SQOPERACAO = pSEQOPERACAO
             AND OC.OPR_TAB_IN_CODIGO (+) = P.OPR_TAB_IN_CODIGO
             AND OC.OPR_PAD_IN_CODIGO (+) = P.OPR_PAD_IN_CODIGO
             AND OC.OPR_IN_CODIGO     (+) = P.OPR_IN_CODIGO;

          IF vCONTROLA = 'N' THEN
            SELECT MAX(P.POD_RE_QTDEREAL) KEEP (DENSE_RANK LAST ORDER BY P.PLF_IN_SQOPERACAO)
              INTO vBOAS_ANT
              FROM MEGA.PRO_PROG_ORDEM P, MEGA.PRO_OPERACOESCMPESP OC
             WHERE P.ORG_IN_CODIGO = pORG AND P.ORD_TAB_IN_CODIGO = 218
               AND P.ORD_SEQ_IN_CODIGO = pSEQ AND P.ORD_IN_CODIGO = pORDEM
               AND P.PLF_IN_SQOPERACAO < pSEQOPERACAO
               AND P.TMP_CH_APONTA = 'S'
               AND OC.OPR_TAB_IN_CODIGO = P.OPR_TAB_IN_CODIGO
               AND OC.OPR_PAD_IN_CODIGO = P.OPR_PAD_IN_CODIGO
               AND OC.OPR_IN_CODIGO     = P.OPR_IN_CODIGO
               AND OC.OPR_BO_CONTROLASALDO = 'S';

            IF vBOAS_ANT IS NOT NULL THEN
              vQTDE_SALDO := LEAST(vQTDE_SALDO, vBOAS_ANT - vJA_APT);
            END IF;
          END IF;
        END IF;
      END;

      vQTDE_SALDO := GREATEST(TRUNC(vQTDE_SALDO), 0);

      IF NVL(MEGA.CCS_F_APT_OPER_CONCLUIDA(pORG, pFILIAL, pSEQ, pORDEM, pSEQOPERACAO), 'N') = 'S' THEN
        vRETORNO := 'OK'; --[2026-11-17] operacao concluida: a V2 barra com "OPERACAO JA CONCLUIDA"
      ELSIF pSEQOPERACAO > NVL(vPRIMEIRA, pSEQOPERACAO) AND NVL(pQUANTIDADE, 0) > NVL(vQTDE_MAX, 0) THEN
        vRETORNO := 'OK'; --a V2 recusa com a mensagem dela
      ELSIF NVL(pQUANTIDADE, 0) + vQTDE_REF > vQTDE_SALDO THEN
        vRETORNO := 'AVISO';
        vMSG := 'Quantidade boa (' || NVL(pQUANTIDADE, 0) || ') + refugo (' || vQTDE_REF ||
                ') = ' || (NVL(pQUANTIDADE, 0) + vQTDE_REF) ||
                ', acima do permitido para esta operacao (' || vQTDE_SALDO || ').';
      END IF;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      vRETORNO := 'OK';
      vMSG     := SUBSTR('Validacao ignorada: ' || SQLERRM, 1, 1000);
  END;

  OPEN pRESULT FOR
    SELECT vRETORNO                          AS RETORNO,
           vMSG                              AS MSG,
           NVL(pQUANTIDADE, 0)               AS QTDE_BOA,
           vQTDE_REF                         AS QTDE_REFUGO,
           NVL(pQUANTIDADE, 0) + vQTDE_REF   AS QTDE_TOTAL,
           vQTDE_SALDO                       AS QTDE_PERMITIDA
      FROM DUAL;
END CCS_P_APT_AVISO_QTDE_REFUGO;
