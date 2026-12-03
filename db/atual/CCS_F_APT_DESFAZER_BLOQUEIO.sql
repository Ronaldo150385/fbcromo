CREATE OR REPLACE FUNCTION MEGA.CCS_F_APT_DESFAZER_BLOQUEIO(pORG IN NUMBER,
                                                           pFIL IN NUMBER,
                                                           pSEQ IN NUMBER,
                                                           pORD IN NUMBER,
                                                           pAPO IN NUMBER) RETURN VARCHAR2 IS
/*==============================================================================
  [2026-11-17 - RONALDO FAJAN]
  TRAVAS DO "DESFAZER APONTAMENTO" DO APP (CCS_P_APT_DESFAZER / _LISTA).
  Devolve NULL quando o apontamento pode ser desfeito; senao, o motivo.

  Regras (decisao do cliente em 17/11/2026):
  - so o apontamento de quantidade (ATI 10) mais novo da operacao;
  - o CT seguinte com saldo nao pode ter usado essas pecas;
  - a entrada no estoque (EDO) tem que estar inteira no lote (sem saida/reserva);
  - nao pode haver reposicao gerada depois (OPR do pedido ou OPR do semi);
  - registros que a rotina nao trata (subproduto, baixa de demanda, lotes/volumes)
    ficam com o TI;
  - [2026-11-30] remessa/retorno de terceiros: desfaz junto o registro da banca
    (CCS_PCK_BANCA_SERVICO.P_BANCA_DO_APONTAMENTO).
  Sem limite de prazo. A permissao (operador marcado) e conferida na _DESFAZER.
==============================================================================*/
  vAPO      MEGA.PRO_APONTAORDEM%ROWTYPE;
  vSIT_ORD  VARCHAR2(5);
  vN        NUMBER;
  vCS       VARCHAR2(1);
  vREAL_S   NUMBER;
  vSEQ_N    NUMBER;
  vFEITO_N  NUMBER;
  vTXT      VARCHAR2(400);
  vAPB      NUMBER;
BEGIN
  BEGIN
    SELECT A.* INTO vAPO
      FROM MEGA.PRO_APONTAORDEM A
     WHERE A.ORG_TAB_IN_CODIGO = 53 AND A.ORG_PAD_IN_CODIGO = 1
       AND A.ORG_IN_CODIGO     = pORG AND A.ORG_TAU_ST_CODIGO = 'G'
       AND A.FIL_IN_CODIGO     = pFIL
       AND A.ORD_TAB_IN_CODIGO = 218
       AND A.ORD_SEQ_IN_CODIGO = pSEQ
       AND A.ORD_IN_CODIGO     = pORD
       AND A.APO_IN_SEQUENCIA  = pAPO
       AND A.ATI_IN_CODIGO     = 10;
  EXCEPTION WHEN NO_DATA_FOUND THEN
    RETURN 'Apontamento de quantidade não encontrado nesta ordem.';
  END;

  SELECT MAX(O.ORD_ST_SITUACAO) INTO vSIT_ORD
    FROM MEGA.PRO_ORDENS O
   WHERE O.ORG_TAB_IN_CODIGO = 53 AND O.ORG_PAD_IN_CODIGO = 1
     AND O.ORG_IN_CODIGO = pORG AND O.ORG_TAU_ST_CODIGO = 'G'
     AND O.FIL_IN_CODIGO = pFIL AND O.ORD_TAB_IN_CODIGO = 218
     AND O.ORD_SEQ_IN_CODIGO = pSEQ AND O.ORD_IN_CODIGO = pORD;
  IF vSIT_ORD = 'CA' THEN
    RETURN 'Ordem cancelada.';
  END IF;

  -- 1) so o mais novo da operacao
  SELECT MAX(A.APO_IN_SEQUENCIA) INTO vN
    FROM MEGA.PRO_APONTAORDEM A
   WHERE A.ORG_IN_CODIGO = pORG AND A.FIL_IN_CODIGO = pFIL
     AND A.ORD_TAB_IN_CODIGO = 218 AND A.ORD_SEQ_IN_CODIGO = pSEQ
     AND A.ORD_IN_CODIGO = pORD
     AND A.PLF_IN_SQOPERACAO = vAPO.PLF_IN_SQOPERACAO
     AND A.ATI_IN_CODIGO = 10;
  IF vN > pAPO THEN
    RETURN 'Há um apontamento mais novo nesta operação. Desfaça primeiro o último.';
  END IF;

  -- 2) terceiros (banca)
  -- [2026-11-30 - RONALDO FAJAN] Desfaz junto o registro da banca (vira 'D'), desde que a banca
  -- ainda tenha as pecas (remessa) ou o retorno nao esteja em fechamento.
  IF MEGA.CCS_PCK_APT_BANCA.F_TIPO_OPERACAO(pFIL, pORD, vAPO.PLF_IN_SQOPERACAO) IS NOT NULL THEN
    MEGA.CCS_PCK_BANCA_SERVICO.P_BANCA_DO_APONTAMENTO(pORG, pFIL, pORD, pAPO, vAPB, vTXT);
    IF vTXT IS NOT NULL THEN
      RETURN vTXT;
    END IF;
  END IF;

  -- 3) registros que esta rotina nao trata
  SELECT (SELECT COUNT(*) FROM MEGA.PRO_ORDEMSUBPROD X WHERE X.APO_IN_SEQUENCIA = pAPO AND X.ORD_IN_CODIGO = pORD)
       + (SELECT COUNT(*) FROM MEGA.PRO_MOVTODEMANDADE X WHERE X.APO_IN_SEQUENCIA = pAPO)
       + (SELECT COUNT(*) FROM MEGA.CCS_TB_LOTES X WHERE X.APO_IN_SEQUENCIA = pAPO)
       + (SELECT COUNT(*) FROM MEGA.CCS_TB_VOLUMES X WHERE X.APO_IN_SEQUENCIA = pAPO)
       + (SELECT COUNT(*) FROM MEGA.PRO_MOVTOMANUF X
           WHERE X.ORG_IN_CODIGO = pORG AND X.FIL_IN_CODIGO = pFIL AND X.ORD_IN_CODIGO = pORD
             AND X.APO_IN_SEQUENCIA = pAPO AND NVL(X.MVO_ST_TIPOMOVTO, '?') <> 'EDO')
    INTO vN FROM DUAL;
  IF vN > 0 THEN
    RETURN 'Apontamento com subproduto, baixa de demanda ou lote/volume: não é desfeito pelo app. Procure o TI.';
  END IF;

  -- 4) a quantidade que entrou no estoque precisa estar livre no saldo
  --    (MVL_RE_SALDO do lote nao e mantido aqui; o saldo vale pelo EST_MOVSUMARIZADO,
  --     produto x almox x local x lote x natureza, sem reserva)
  FOR l IN (SELECT L.FIL_IN_CODIGO, L.PRO_IN_CODIGO, L.ALM_IN_CODIGO, L.LOC_IN_CODIGO,
                   L.MVL_ST_LOTEFORNE, L.MVL_ST_REFERENCIA, L.NAT_ST_CODIGO,
                   SUM(L.MVL_RE_QUANTIDADE) QTDE
              FROM MEGA.PRO_MOVTOMANUF M, MEGA.EST_LOTESMOVIMENTO L
             WHERE M.ORG_IN_CODIGO = pORG AND M.FIL_IN_CODIGO = pFIL
               AND M.ORD_IN_CODIGO = pORD AND M.APO_IN_SEQUENCIA = pAPO
               AND M.MVO_ST_TIPOMOVTO = 'EDO'
               AND L.ORG_IN_CODIGO = M.ORG_IN_CODIGO
               AND L.SER_TAB_IN_CODIGO = M.SER_TAB_IN_CODIGO
               AND L.SER_IN_SEQUENCIA = M.SER_IN_SEQUENCIA
               AND L.MVT_IN_LANCAM = M.MVT_IN_LANCAM
             GROUP BY L.FIL_IN_CODIGO, L.PRO_IN_CODIGO, L.ALM_IN_CODIGO, L.LOC_IN_CODIGO,
                      L.MVL_ST_LOTEFORNE, L.MVL_ST_REFERENCIA, L.NAT_ST_CODIGO) LOOP
    vN := MEGA.CCS_F_APT_DESFAZER_SALDO(pORG, l.FIL_IN_CODIGO, l.PRO_IN_CODIGO, l.ALM_IN_CODIGO,
                                        l.LOC_IN_CODIGO, l.MVL_ST_LOTEFORNE, l.MVL_ST_REFERENCIA, l.NAT_ST_CODIGO);
    IF vN < l.QTDE THEN
      RETURN 'O estoque não tem mais o que este apontamento deu de entrada (entrou ' || l.QTDE
             || ', saldo livre ' || vN || ' no almox. ' || l.ALM_IN_CODIGO || '/' || l.LOC_IN_CODIGO
             || '). Estorne a saída antes.';
    END IF;
  END LOOP;

  -- 5) o CT seguinte com saldo nao pode ter usado essas pecas
  SELECT NVL(MAX(OC.OPR_BO_CONTROLASALDO), 'N'), NVL(MAX(P.POD_RE_QTDEREAL), 0)
    INTO vCS, vREAL_S
    FROM MEGA.PRO_PROG_ORDEM P, MEGA.PRO_OPERACOESCMPESP OC
   WHERE P.ORG_IN_CODIGO = pORG AND P.FIL_IN_CODIGO = pFIL
     AND P.ORD_TAB_IN_CODIGO = 218 AND P.ORD_SEQ_IN_CODIGO = pSEQ
     AND P.ORD_IN_CODIGO = pORD AND P.PLF_IN_SQOPERACAO = vAPO.PLF_IN_SQOPERACAO
     AND OC.OPR_TAB_IN_CODIGO (+) = P.OPR_TAB_IN_CODIGO
     AND OC.OPR_PAD_IN_CODIGO (+) = P.OPR_PAD_IN_CODIGO
     AND OC.OPR_IN_CODIGO     (+) = P.OPR_IN_CODIGO;
  IF vCS = 'S' AND NVL(vAPO.APO_RE_QUANTIDADE, 0) > 0 THEN
    SELECT MIN(P.PLF_IN_SQOPERACAO) INTO vSEQ_N
      FROM MEGA.PRO_PROG_ORDEM P, MEGA.PRO_OPERACOESCMPESP OC
     WHERE P.ORG_IN_CODIGO = pORG AND P.FIL_IN_CODIGO = pFIL
       AND P.ORD_TAB_IN_CODIGO = 218 AND P.ORD_SEQ_IN_CODIGO = pSEQ
       AND P.ORD_IN_CODIGO = pORD
       AND P.PLF_IN_SQOPERACAO > vAPO.PLF_IN_SQOPERACAO
       AND P.TMP_CH_APONTA = 'S'
       AND OC.OPR_TAB_IN_CODIGO = P.OPR_TAB_IN_CODIGO
       AND OC.OPR_PAD_IN_CODIGO = P.OPR_PAD_IN_CODIGO
       AND OC.OPR_IN_CODIGO     = P.OPR_IN_CODIGO
       AND OC.OPR_BO_CONTROLASALDO = 'S';
    IF vSEQ_N IS NOT NULL THEN
      SELECT NVL(MAX(NVL(P.POD_RE_QTDEREAL, 0) + NVL(P.POD_RE_QTDEREFUGADA, 0)), 0) INTO vFEITO_N
        FROM MEGA.PRO_PROG_ORDEM P
       WHERE P.ORG_IN_CODIGO = pORG AND P.FIL_IN_CODIGO = pFIL
         AND P.ORD_TAB_IN_CODIGO = 218 AND P.ORD_SEQ_IN_CODIGO = pSEQ
         AND P.ORD_IN_CODIGO = pORD AND P.PLF_IN_SQOPERACAO = vSEQ_N;
      IF vFEITO_N > vREAL_S - NVL(vAPO.APO_RE_QUANTIDADE, 0) THEN
        RETURN 'A seq. ' || vSEQ_N || ' já apontou ' || vFEITO_N || ' peças, e sem este apontamento esta operação fica com '
               || (vREAL_S - NVL(vAPO.APO_RE_QUANTIDADE, 0)) || ' boas. Desfaça antes o último apontamento da seq. ' || vSEQ_N || '.';
      END IF;
    END IF;
  END IF;

  -- 6) reposicao gerada depois
  SELECT MAX(R.ORD_IN_CODIGO_OPR) INTO vN
    FROM MEGA.CCS_TB_OPR_COMPL_REFUGO R, MEGA.PRO_ORDENS O
   WHERE R.ORG_IN_CODIGO = pORG AND R.FIL_IN_CODIGO = pFIL
     AND R.ORD_IN_CODIGO_ORIGEM = pORD
     AND R.ORD_IN_CODIGO_OPR IS NOT NULL
     AND R.OPR_DT_GERACAO >= vAPO.APO_DT_APONTAMENTO
     AND O.ORG_IN_CODIGO = R.ORG_IN_CODIGO AND O.FIL_IN_CODIGO = R.FIL_IN_CODIGO
     AND O.ORD_SEQ_IN_CODIGO = R.ORD_SEQ_IN_CODIGO AND O.ORD_IN_CODIGO = R.ORD_IN_CODIGO_OPR
     AND O.ORD_ST_SITUACAO <> 'CA';
  IF vN IS NOT NULL THEN
    RETURN 'Já foi gerada a reposição ' || vN || ' depois deste apontamento. Cancele a reposição antes.';
  END IF;

  IF vSIT_ORD = 'EN' THEN
    SELECT MIN(ORD2.ORD_IN_CODIGO) INTO vN
      FROM MEGA.PRO_ORIGEM ORI, MEGA.PRO_ORDENS ORD,
           MEGA.PRO_ORIGEM ORI2, MEGA.PRO_ORDENS ORD2
     WHERE ORI.ORG_TAB_IN_CODIGO = 53 AND ORI.ORG_PAD_IN_CODIGO = 1
       AND ORI.ORG_IN_CODIGO = pORG AND ORI.ORG_TAU_ST_CODIGO = 'G'
       AND ORI.ORD_TAB_IN_CODIGO = 218 AND ORI.ORD_SEQ_IN_CODIGO = pSEQ
       AND ORI.ORD_IN_CODIGO = pORD
       AND ORI.ORI_BO_TIPOVINCULO = 'F' AND ORI.ORI_CH_TIPOORIGEM = 'D'
       AND ORD.ORG_TAB_IN_CODIGO = ORI.ORG_TAB_IN_CODIGO AND ORD.ORG_PAD_IN_CODIGO = ORI.ORG_PAD_IN_CODIGO
       AND ORD.ORG_IN_CODIGO = ORI.ORG_IN_CODIGO AND ORD.ORG_TAU_ST_CODIGO = ORI.ORG_TAU_ST_CODIGO
       AND ORD.ORD_TAB_IN_CODIGO = ORI.ORD_TAB_IN_CODIGO AND ORD.ORD_SEQ_IN_CODIGO = ORI.ORD_SEQ_IN_CODIGO
       AND ORD.ORD_IN_CODIGO = ORI.ORD_IN_CODIGO
       AND ORI2.ORG_TAB_IN_CODIGO = ORI.ORG_TAB_IN_CODIGO AND ORI2.ORG_PAD_IN_CODIGO = ORI.ORG_PAD_IN_CODIGO
       AND ORI2.ORG_IN_CODIGO = ORI.ORG_IN_CODIGO AND ORI2.ORG_TAU_ST_CODIGO = ORI.ORG_TAU_ST_CODIGO
       AND ORI2.PED_SER_ST_CODIGO = ORI.PED_SER_ST_CODIGO AND ORI2.PED_IN_CODIGO = ORI.PED_IN_CODIGO
       AND ORI2.ITP_IN_SEQUENCIA = ORI.ITP_IN_SEQUENCIA AND ORI2.IPE_IN_SEQUENCIA = ORI.IPE_IN_SEQUENCIA
       AND ORI2.ORI_BO_TIPOVINCULO = 'F' AND ORI2.ORI_CH_TIPOORIGEM = 'D'
       AND ORD2.ORG_TAB_IN_CODIGO = ORI2.ORG_TAB_IN_CODIGO AND ORD2.ORG_PAD_IN_CODIGO = ORI2.ORG_PAD_IN_CODIGO
       AND ORD2.ORG_IN_CODIGO = ORI2.ORG_IN_CODIGO AND ORD2.ORG_TAU_ST_CODIGO = ORI2.ORG_TAU_ST_CODIGO
       AND ORD2.ORD_TAB_IN_CODIGO = ORI2.ORD_TAB_IN_CODIGO AND ORD2.ORD_SEQ_IN_CODIGO = ORI2.ORD_SEQ_IN_CODIGO
       AND ORD2.ORD_IN_CODIGO = ORI2.ORD_IN_CODIGO
       AND ORD2.ORD_IN_CODIGO > pORD
       AND ORD2.TPO_ST_CODIGO_TIPO = 'OPR'
       AND ORD2.PRO_TAB_IN_CODIGO = ORD.PRO_TAB_IN_CODIGO
       AND ORD2.PRO_PAD_IN_CODIGO = ORD.PRO_PAD_IN_CODIGO
       AND ORD2.PRO_IN_CODIGO = ORD.PRO_IN_CODIGO
       AND ORD2.ORD_ST_SITUACAO <> 'CA';
    IF vN IS NOT NULL THEN
      RETURN 'Já foi gerada a reposição ' || vN || ' para o pedido desta ordem. Cancele a reposição antes.';
    END IF;
  END IF;

  RETURN NULL;
EXCEPTION
  WHEN OTHERS THEN
    vTXT := SUBSTR('Não foi possível validar: ' || SQLERRM, 1, 400);
    RETURN vTXT;
END CCS_F_APT_DESFAZER_BLOQUEIO;
