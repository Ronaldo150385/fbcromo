PROCEDURE CCS_P_GERA_OPR_COMPL_REFUGO(pORG_IN_CODIGO     NUMBER,
                                      pFIL_IN_CODIGO     NUMBER,
                                      pORD_SEQ_IN_CODIGO NUMBER,
                                      pORD_IN_CODIGO     NUMBER,
                                      pUSU_IN_CODIGO     NUMBER,
                                      pORD_OPR       OUT NUMBER,
                                      pRETORNO       OUT VARCHAR2,
                                      pMENSAGEM      OUT VARCHAR2) IS
/*==============================================================================
  [2026-09-16 - RONALDO FAJAN]
  ORDEM OPR COMPLEMENTAR DO REFUGO, no nivel do COMPONENTE (injetado).

  O PROBLEMA
  ----------
  A demanda entra pelo ACABADO e desce pela estrutura: o pedido gera a ordem do
  acabado (grupo 157 BASE) e a explosao gera a ordem do injetado (grupo 141),
  amarrada pelo ORD_IN_CODIGO_PRINC. Quando o INJETADO refuga, ele encerra
  entregando menos do que o acabado precisa - caso 90763/90764: o acabado demanda
  500 do injetado 10953, o injetado entregou 475 (25 refugados), e o estoque real
  ficou em 475. Como esta base nao deixa a operacao seguinte andar sem saldo, o
  acabado ficaria estrangulado em 475.

  O processo oficial de reposicao (CCS_P_GERA_ORD_PDV_FABE_REP) NAO cobre isso, e
  esta certo em nao cobrir: ele age por PEDIDO, no nivel do acabado, e so depois
  que TODAS as ordens do item fecham (EXISTE_ORDEM_ABERTA = 'N'). Aqui a ordem do
  acabado ainda esta aberta e precisa do saldo ANTES de rodar.

  O QUE ESTA ROTINA FAZ
  ---------------------
  Repoe o COMPONENTE para a MESMA ordem principal - nao cria acabado novo. A nova
  ordem nasce tipo OPR e situacao FP, como as do processo oficial, e e amarrada a
  principal pelo ORD_IN_CODIGO_PRINC (nesta base o PAI_ORD_IN_CODIGO fica nulo;
  o vinculo real e o PRINC).

  SO PARA REFUGO
  --------------
  Exige ORD_RE_QTDE_REFUGADA > 0 na ordem de origem. Falta por qualquer outro
  motivo nao gera OPR aqui.

  GARANTIAS
  ---------
  - IDEMPOTENTE: uma OPR por ordem de origem, controlada em CCS_TB_OPR_COMPL_REFUGO.
    O registro de controle e gravado ANTES do roteiro (CCS_P_INSERE_PROG_ORDEM
    comita por dentro), entao a partir dali nenhuma segunda execucao duplica.
  - NAO PROPAGA EXCECAO: devolve pRETORNO/pMENSAGEM e registra 'ERRO' para
    reprocessamento. Roda depois do commit do apontamento - uma falha aqui nunca
    pode invalidar um apontamento ja gravado.
==============================================================================*/
  vORD_ST_SITUACAO      MEGA.PRO_ORDENS.ORD_ST_SITUACAO%TYPE;
  vQTDE_REFUGADA        NUMBER;
  vPRO_TAB_IN_CODIGO    NUMBER;
  vPRO_PAD_IN_CODIGO    NUMBER;
  vPRO_IN_CODIGO        NUMBER;
  vCPS_IN_CODIGO        NUMBER;
  vTPO_TAB_IN_CODIGO    NUMBER;
  vTPO_PAD_IN_CODIGO    NUMBER;
  vLIS_IN_REVISAO       NUMBER;
  vORD_IN_PRIORIDADE    NUMBER;
  vORD_ST_ALTERNATIVO   MEGA.PRO_ORDENS.ORD_ST_ALTERNATIVO%TYPE;  --[2026-10-07 - RONALDO FAJAN]

  vORD_PRINC            NUMBER;
  vPRINC_SITUACAO       MEGA.PRO_ORDENS.ORD_ST_SITUACAO%TYPE;
  vQTDE_NECESSARIA      NUMBER;
  vQTDE_ENTREGUE        NUMBER;
  vQTDE_FALTA           NUMBER;
  vJA_GERADA            NUMBER;

  vNOVA_ORD             NUMBER;
  vORD_TAB_IN_CODIGO    NUMBER := 218;
  vTPO_ST_CODIGO        VARCHAR2(5) := 'OPR';
  vDT_RECEBIMENTO       DATE;
  vDT_FIRMEZA_PL        DATE;
  vDT_LIBERACAO_PL      DATE;
  vDT_ABERTURA_PL       DATE;
  vDT_REAL_NEC          DATE;
  vCOMP_ST_NOME         VARCHAR2(20) := 'MEGA';
BEGIN

  pORD_OPR  := NULL;
  pRETORNO  := 'OK';
  pMENSAGEM := NULL;

  --1) Ordem de origem: tem que ter encerrado COM REFUGO
  BEGIN
    SELECT O.ORD_ST_SITUACAO, NVL(O.ORD_RE_QTDE_REFUGADA,0),
           O.PRO_TAB_IN_CODIGO, O.PRO_PAD_IN_CODIGO, O.PRO_IN_CODIGO, O.CPS_IN_CODIGO,
           O.TPO_TAB_IN_CODIGO, O.TPO_PAD_IN_CODIGO, NVL(O.LIS_IN_REVISAO,0), O.ORD_IN_PRIORIDADE,
           O.ORD_ST_ALTERNATIVO
    INTO   vORD_ST_SITUACAO, vQTDE_REFUGADA,
           vPRO_TAB_IN_CODIGO, vPRO_PAD_IN_CODIGO, vPRO_IN_CODIGO, vCPS_IN_CODIGO,
           vTPO_TAB_IN_CODIGO, vTPO_PAD_IN_CODIGO, vLIS_IN_REVISAO, vORD_IN_PRIORIDADE,
           vORD_ST_ALTERNATIVO
    FROM   MEGA.PRO_ORDENS O
    WHERE  O.ORG_TAB_IN_CODIGO = 53  AND O.ORG_PAD_IN_CODIGO = 1
      AND  O.ORG_IN_CODIGO     = pORG_IN_CODIGO
      AND  O.ORG_TAU_ST_CODIGO = 'G' AND O.FIL_IN_CODIGO = pFIL_IN_CODIGO
      AND  O.ORD_TAB_IN_CODIGO = vORD_TAB_IN_CODIGO
      AND  O.ORD_SEQ_IN_CODIGO = pORD_SEQ_IN_CODIGO
      AND  O.ORD_IN_CODIGO     = pORD_IN_CODIGO;
  EXCEPTION WHEN NO_DATA_FOUND THEN
    pRETORNO := 'NADA'; pMENSAGEM := 'Ordem nao encontrada.'; RETURN;
  END;

  IF vORD_ST_SITUACAO <> 'EN' THEN
    pRETORNO := 'NADA'; pMENSAGEM := 'Ordem ainda nao encerrada.'; RETURN;
  END IF;

  IF vQTDE_REFUGADA <= 0 THEN
    pRETORNO := 'NADA'; pMENSAGEM := 'Ordem sem refugo - OPR complementar nao se aplica.'; RETURN;
  END IF;

  --2) Tem que ser COMPONENTE de uma principal ainda aberta
  BEGIN
    SELECT C.ORD_IN_CODIGO_PRINC
    INTO   vORD_PRINC
    FROM   MEGA.PRO_ORDENSCMPESP C
    WHERE  C.ORG_TAB_IN_CODIGO = 53 AND C.ORG_PAD_IN_CODIGO = 1
      AND  C.ORG_IN_CODIGO     = pORG_IN_CODIGO
      AND  C.ORG_TAU_ST_CODIGO = 'G'
      AND  C.ORD_TAB_IN_CODIGO = vORD_TAB_IN_CODIGO
      AND  C.ORD_SEQ_IN_CODIGO = pORD_SEQ_IN_CODIGO
      AND  C.ORD_IN_CODIGO     = pORD_IN_CODIGO;
  EXCEPTION WHEN NO_DATA_FOUND THEN
    vORD_PRINC := NULL;
  END;

  IF vORD_PRINC IS NULL OR vORD_PRINC = pORD_IN_CODIGO THEN
    pRETORNO  := 'NADA';
    pMENSAGEM := 'Ordem nao e componente de uma principal - fora do escopo da OPR complementar.';
    RETURN;
  END IF;

  BEGIN
    SELECT P.ORD_ST_SITUACAO INTO vPRINC_SITUACAO
    FROM   MEGA.PRO_ORDENS P
    WHERE  P.ORG_TAB_IN_CODIGO = 53 AND P.ORG_PAD_IN_CODIGO = 1
      AND  P.ORG_IN_CODIGO     = pORG_IN_CODIGO
      AND  P.ORG_TAU_ST_CODIGO = 'G' AND P.FIL_IN_CODIGO = pFIL_IN_CODIGO
      AND  P.ORD_TAB_IN_CODIGO = vORD_TAB_IN_CODIGO
      AND  P.ORD_SEQ_IN_CODIGO = pORD_SEQ_IN_CODIGO
      AND  P.ORD_IN_CODIGO     = vORD_PRINC;
  EXCEPTION WHEN NO_DATA_FOUND THEN
    vPRINC_SITUACAO := 'XX';
  END;

  IF vPRINC_SITUACAO IN ('EN','CA','XX') THEN
    pRETORNO  := 'NADA';
    pMENSAGEM := 'Ordem principal ja encerrada/cancelada - reposicao cabe ao processo do pedido.';
    RETURN;
  END IF;

  --3) Falta = o que a principal demanda deste componente menos o ja entregue por
  --   TODAS as ordens desse componente vinculadas a ela.
  BEGIN
    SELECT NVL(SUM(D.DDE_RE_QTDE_NECESSARIA),0)
    INTO   vQTDE_NECESSARIA
    FROM   MEGA.PRO_DEMANDA_DEP D
    --PRO_DEMANDA_DEP nao tem FIL_IN_CODIGO: a chave dela e org + ordem + componente.
    WHERE  D.ORG_TAB_IN_CODIGO = 53 AND D.ORG_PAD_IN_CODIGO = 1
      AND  D.ORG_IN_CODIGO     = pORG_IN_CODIGO
      AND  D.ORG_TAU_ST_CODIGO = 'G'
      AND  D.ORD_TAB_IN_CODIGO = vORD_TAB_IN_CODIGO
      AND  D.ORD_SEQ_IN_CODIGO = pORD_SEQ_IN_CODIGO
      AND  D.ORD_IN_CODIGO     = vORD_PRINC
      AND  D.COM_IN_CODIGO     = vPRO_IN_CODIGO;
  END;

  BEGIN
    SELECT NVL(SUM(NVL(O.ORD_RE_QTDE_RECEBIDA,0)),0)
    INTO   vQTDE_ENTREGUE
    FROM   MEGA.PRO_ORDENS O, MEGA.PRO_ORDENSCMPESP C
    WHERE  O.ORG_TAB_IN_CODIGO = 53 AND O.ORG_PAD_IN_CODIGO = 1
      AND  O.ORG_IN_CODIGO     = pORG_IN_CODIGO
      AND  O.ORG_TAU_ST_CODIGO = 'G' AND O.FIL_IN_CODIGO = pFIL_IN_CODIGO
      AND  O.ORD_TAB_IN_CODIGO = vORD_TAB_IN_CODIGO
      AND  O.ORD_SEQ_IN_CODIGO = pORD_SEQ_IN_CODIGO
      AND  O.PRO_IN_CODIGO     = vPRO_IN_CODIGO
      AND  O.ORD_ST_SITUACAO  <> 'CA'
      AND  C.ORG_TAB_IN_CODIGO = O.ORG_TAB_IN_CODIGO
      AND  C.ORG_PAD_IN_CODIGO = O.ORG_PAD_IN_CODIGO
      AND  C.ORG_IN_CODIGO     = O.ORG_IN_CODIGO
      AND  C.ORG_TAU_ST_CODIGO = O.ORG_TAU_ST_CODIGO
      AND  C.ORD_TAB_IN_CODIGO = O.ORD_TAB_IN_CODIGO
      AND  C.ORD_SEQ_IN_CODIGO = O.ORD_SEQ_IN_CODIGO
      AND  C.ORD_IN_CODIGO     = O.ORD_IN_CODIGO
      AND  C.ORD_IN_CODIGO_PRINC = vORD_PRINC;
  END;

  --A falta nunca pode passar do que foi refugado: o que sobra de diferenca por
  --outro motivo nao e assunto desta rotina.
  vQTDE_FALTA := LEAST(GREATEST(vQTDE_NECESSARIA - vQTDE_ENTREGUE, 0), vQTDE_REFUGADA);

  IF vQTDE_FALTA <= 0 THEN
    pRETORNO  := 'NADA';
    pMENSAGEM := 'Componente ja atende a demanda da principal - nada a repor.';
    RETURN;
  END IF;

  --4) Idempotencia
  SELECT COUNT(*) INTO vJA_GERADA
  FROM   MEGA.CCS_TB_OPR_COMPL_REFUGO R
  WHERE  R.ORG_IN_CODIGO        = pORG_IN_CODIGO
    AND  R.FIL_IN_CODIGO        = pFIL_IN_CODIGO
    AND  R.ORD_SEQ_IN_CODIGO    = pORD_SEQ_IN_CODIGO
    AND  R.ORD_IN_CODIGO_ORIGEM = pORD_IN_CODIGO
    AND  NVL(R.OPR_ST_SITUACAO,'X') <> 'ERRO';

  IF vJA_GERADA > 0 THEN
    pRETORNO := 'NADA'; pMENSAGEM := 'OPR complementar ja gerada para esta ordem.'; RETURN;
  END IF;

  --5) Cria a OPR complementar
  vNOVA_ORD       := MEGA.PCK_MEGA.PROXIMASEQUENCIAPAD(vORD_TAB_IN_CODIGO, pORD_SEQ_IN_CODIGO);
  vDT_RECEBIMENTO := TRUNC(SYSDATE);

  MEGA.MAN_PCK_ORDEM.P_DATASORDEMPL(1, pORG_IN_CODIGO, pFIL_IN_CODIGO,
                                    vPRO_PAD_IN_CODIGO, vPRO_IN_CODIGO,
                                    vDT_FIRMEZA_PL, vDT_LIBERACAO_PL, vDT_ABERTURA_PL,
                                    vDT_REAL_NEC, vDT_RECEBIMENTO, vQTDE_FALTA, 'A');

  vDT_REAL_NEC := vDT_RECEBIMENTO;

  --[2026-10-07 - RONALDO FAJAN] O alternativo da OPR e o MESMO da ordem que
  --originou a reposicao (ex.: 'PDV.: 3363'), para a reposicao aparecer junto
  --das ordens do pedido nas telas e relatorios. Sem alternativo na origem,
  --mantem o numero da propria OPR (comportamento anterior).

  INSERT INTO MEGA.PRO_ORDENS
    ( ORG_TAB_IN_CODIGO,      ORG_PAD_IN_CODIGO,      ORG_IN_CODIGO,           ORG_TAU_ST_CODIGO,
      ORD_TAB_IN_CODIGO,      ORD_SEQ_IN_CODIGO,      ORD_IN_CODIGO,           ORD_ST_ALTERNATIVO,
      FIL_IN_CODIGO,          PRO_TAB_IN_CODIGO,      PRO_PAD_IN_CODIGO,       PRO_IN_CODIGO,
      CPS_IN_CODIGO,          LIS_IN_REVISAO,         TPO_TAB_IN_CODIGO,       TPO_PAD_IN_CODIGO,
      TPO_ST_CODIGO_TIPO,     ORD_ST_PROGRAMACAO,     ORD_ST_SITUACAO,         ORD_ST_SITUACAOREVISOR,
      ORD_RE_QTDE_ORDEM,      ORD_RE_QTDE_RECEBIDA,   ORD_RE_QTDE_REFUGADA,    ORD_RE_QTDE_INTERDITADA,
      ORD_DT_CONFIRMACAO,     ORD_DT_FIRMEZA_PL,      ORD_DT_LIBERACAO_PL,     ORD_DT_ABERTURA_PL,
      ORD_DT_RECEBIMENTO,     ORD_DT_REAL_NEC,        ORD_DT_PROG_REAL,        ORD_DT_ABERTURA_REAL,
      ORD_DT_CANCELAMENTO,    ORD_DT_ATRASO,          ORD_ST_EXCECAO,          MRP_IN_SEQUENCIA,
      PAI_ORD_IN_CODIGO,      ORD_IN_PRIORIDADE,      ORD_DT_ABERTURACRP,      ORD_DT_RECEBIMENTOCRP,
      ORD_CH_TRAVAPROG )
  VALUES
    ( 53,                     1,                      pORG_IN_CODIGO,          'G',
      vORD_TAB_IN_CODIGO,     pORD_SEQ_IN_CODIGO,     vNOVA_ORD,               NVL(vORD_ST_ALTERNATIVO, TO_CHAR(vNOVA_ORD)),
      pFIL_IN_CODIGO,         vPRO_TAB_IN_CODIGO,     vPRO_PAD_IN_CODIGO,      vPRO_IN_CODIGO,
      vCPS_IN_CODIGO,         vLIS_IN_REVISAO,        vTPO_TAB_IN_CODIGO,      vTPO_PAD_IN_CODIGO,
      vTPO_ST_CODIGO,         'NP',                   'FP',                    NULL,
      vQTDE_FALTA,            0,                      0,                       0,
      SYSDATE,                vDT_FIRMEZA_PL,         vDT_LIBERACAO_PL,        vDT_ABERTURA_PL,
      vDT_RECEBIMENTO,        vDT_REAL_NEC,           NULL,                    NULL,
      NULL,                   NULL,                   NULL,                    NULL,
      NULL,                   vORD_IN_PRIORIDADE,     NULL,                    NULL,
      'N' );

  MEGA.MAN_PCK_ORDEM.P_INCLUIORDEM(1, pORG_IN_CODIGO, pFIL_IN_CODIGO,
                                   pORD_SEQ_IN_CODIGO, vNOVA_ORD,
                                   pUSU_IN_CODIGO, vCOMP_ST_NOME, 'A', NULL);

  INSERT INTO MEGA.PRO_ORDENSCAMPOESPECIFICO
    (ORG_TAB_IN_CODIGO, ORG_PAD_IN_CODIGO, ORG_IN_CODIGO, ORG_TAU_ST_CODIGO,
     ORD_TAB_IN_CODIGO, ORD_SEQ_IN_CODIGO, ORD_IN_CODIGO)
  VALUES
    (53, 1, pORG_IN_CODIGO, 'G', vORD_TAB_IN_CODIGO, pORD_SEQ_IN_CODIGO, vNOVA_ORD);

  --O vinculo com a principal e ESTE: nesta base PAI_ORD_IN_CODIGO fica nulo.
  INSERT INTO MEGA.PRO_ORDENSCMPESP
    (ORG_TAB_IN_CODIGO, ORG_PAD_IN_CODIGO, ORG_IN_CODIGO, ORG_TAU_ST_CODIGO,
     ORD_TAB_IN_CODIGO, ORD_SEQ_IN_CODIGO, ORD_IN_CODIGO, ORD_BO_TRAVAPRI,
     ORD_IN_CODIGO_PRINC)
  VALUES
    (53, 1, pORG_IN_CODIGO, 'G', vORD_TAB_IN_CODIGO, pORD_SEQ_IN_CODIGO, vNOVA_ORD, 'S',
     vORD_PRINC);

  --Replica o vinculo de origem da ordem refugada (pedido/item), com a qtde reposta
  INSERT INTO MEGA.PRO_ORIGEM
    (ORG_TAB_IN_CODIGO, ORG_PAD_IN_CODIGO, ORG_IN_CODIGO, ORG_TAU_ST_CODIGO,
     ORD_TAB_IN_CODIGO, ORD_SEQ_IN_CODIGO, ORD_IN_CODIGO, ORI_IN_SEQUENCIA,
     PED_SER_ST_CODIGO, PED_IN_CODIGO, ITP_IN_SEQUENCIA, IPE_IN_SEQUENCIA,
     ORI_RE_QUANTIDADE, ORI_BO_TIPOVINCULO, ORI_CH_TIPOORIGEM, ORI_RE_QTDEVINCULADA)
  SELECT 53, 1, pORG_IN_CODIGO, 'G',
         vORD_TAB_IN_CODIGO, pORD_SEQ_IN_CODIGO, vNOVA_ORD, ORI.ORI_IN_SEQUENCIA,
         ORI.PED_SER_ST_CODIGO, ORI.PED_IN_CODIGO, ORI.ITP_IN_SEQUENCIA, ORI.IPE_IN_SEQUENCIA,
         vQTDE_FALTA, ORI.ORI_BO_TIPOVINCULO, ORI.ORI_CH_TIPOORIGEM, vQTDE_FALTA
  FROM   MEGA.PRO_ORIGEM ORI
  WHERE  ORI.ORG_TAB_IN_CODIGO = 53 AND ORI.ORG_PAD_IN_CODIGO = 1
    AND  ORI.ORG_IN_CODIGO     = pORG_IN_CODIGO
    AND  ORI.ORG_TAU_ST_CODIGO = 'G'
    AND  ORI.ORD_TAB_IN_CODIGO = vORD_TAB_IN_CODIGO
    AND  ORI.ORD_SEQ_IN_CODIGO = pORD_SEQ_IN_CODIGO
    AND  ORI.ORD_IN_CODIGO     = pORD_IN_CODIGO;

  --Controle ANTES do roteiro: CCS_P_INSERE_PROG_ORDEM comita por dentro
  DELETE FROM MEGA.CCS_TB_OPR_COMPL_REFUGO R
  WHERE  R.ORG_IN_CODIGO        = pORG_IN_CODIGO
    AND  R.FIL_IN_CODIGO        = pFIL_IN_CODIGO
    AND  R.ORD_SEQ_IN_CODIGO    = pORD_SEQ_IN_CODIGO
    AND  R.ORD_IN_CODIGO_ORIGEM = pORD_IN_CODIGO;

  INSERT INTO MEGA.CCS_TB_OPR_COMPL_REFUGO
    (ORG_IN_CODIGO, FIL_IN_CODIGO, ORD_SEQ_IN_CODIGO, ORD_IN_CODIGO_ORIGEM,
     ORD_IN_CODIGO_PRINC, ORD_IN_CODIGO_OPR, OPR_RE_QUANTIDADE, OPR_DT_GERACAO,
     OPR_IN_USUARIO, OPR_ST_SITUACAO, OPR_ST_MENSAGEM)
  VALUES
    (pORG_IN_CODIGO, pFIL_IN_CODIGO, pORD_SEQ_IN_CODIGO, pORD_IN_CODIGO,
     vORD_PRINC, vNOVA_ORD, vQTDE_FALTA, SYSDATE,
     pUSU_IN_CODIGO, 'PARCIAL', 'OPR do refugo da ordem ' || pORD_IN_CODIGO);

  MEGA.CCS_P_INSERE_PROG_ORDEM(pORG_IN_CODIGO, pFIL_IN_CODIGO, vNOVA_ORD);

  UPDATE MEGA.CCS_TB_OPR_COMPL_REFUGO R
  SET    R.OPR_ST_SITUACAO = 'GERADA'
  WHERE  R.ORG_IN_CODIGO        = pORG_IN_CODIGO
    AND  R.FIL_IN_CODIGO        = pFIL_IN_CODIGO
    AND  R.ORD_SEQ_IN_CODIGO    = pORD_SEQ_IN_CODIGO
    AND  R.ORD_IN_CODIGO_ORIGEM = pORD_IN_CODIGO;

  COMMIT;

  pORD_OPR  := vNOVA_ORD;
  pRETORNO  := 'OK';
  pMENSAGEM := 'OPR ' || vNOVA_ORD || ' (' || vQTDE_FALTA || ' un) gerada para a principal '
               || vORD_PRINC || ', repondo o refugo da ordem ' || pORD_IN_CODIGO || '.';

EXCEPTION WHEN OTHERS THEN
  ROLLBACK;
  pORD_OPR  := NULL;
  pRETORNO  := 'ERRO';
  pMENSAGEM := SUBSTR(SQLERRM, 1, 500);
  BEGIN
    DELETE FROM MEGA.CCS_TB_OPR_COMPL_REFUGO R
    WHERE  R.ORG_IN_CODIGO        = pORG_IN_CODIGO
      AND  R.FIL_IN_CODIGO        = pFIL_IN_CODIGO
      AND  R.ORD_SEQ_IN_CODIGO    = pORD_SEQ_IN_CODIGO
      AND  R.ORD_IN_CODIGO_ORIGEM = pORD_IN_CODIGO
      AND  NVL(R.OPR_ST_SITUACAO,'X') = 'ERRO';

    INSERT INTO MEGA.CCS_TB_OPR_COMPL_REFUGO
      (ORG_IN_CODIGO, FIL_IN_CODIGO, ORD_SEQ_IN_CODIGO, ORD_IN_CODIGO_ORIGEM,
       ORD_IN_CODIGO_PRINC, ORD_IN_CODIGO_OPR, OPR_RE_QUANTIDADE, OPR_DT_GERACAO,
       OPR_IN_USUARIO, OPR_ST_SITUACAO, OPR_ST_MENSAGEM)
    VALUES
      (pORG_IN_CODIGO, pFIL_IN_CODIGO, pORD_SEQ_IN_CODIGO, pORD_IN_CODIGO,
       vORD_PRINC, NULL, vQTDE_FALTA, SYSDATE, pUSU_IN_CODIGO, 'ERRO', pMENSAGEM);
    COMMIT;
  EXCEPTION WHEN OTHERS THEN NULL;
  END;
END;

