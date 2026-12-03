CREATE OR REPLACE FUNCTION MEGA.CCS_F_APT_DESFAZER_SALDO(pORG  IN NUMBER,
                                                        pFIL  IN NUMBER,
                                                        pPRO  IN NUMBER,
                                                        pALM  IN NUMBER,
                                                        pLOC  IN NUMBER,
                                                        pLOTE IN VARCHAR2,
                                                        pREF  IN VARCHAR2,
                                                        pNAT  IN VARCHAR2) RETURN NUMBER IS
/*==============================================================================
  [2026-11-17 - RONALDO FAJAN]
  Saldo LIVRE (sem reserva) em EST_MOVSUMARIZADO para produto x almox x local x
  lote x referencia x natureza. Usada pelo "desfazer apontamento" para garantir
  que o estorno da entrada (EDO) nao deixa estoque negativo.
==============================================================================*/
  vQ NUMBER;
BEGIN
  SELECT NVL(SUM(S.MVS_RE_QUANTIDADE), 0) INTO vQ
    FROM MEGA.EST_MOVSUMARIZADO S
   WHERE S.ORG_IN_CODIGO = pORG AND S.FIL_IN_CODIGO = pFIL
     AND S.PRO_IN_CODIGO = pPRO AND S.ALM_IN_CODIGO = pALM AND S.LOC_IN_CODIGO = pLOC
     AND NVL(S.MVS_ST_LOTEFORNE, '*') = NVL(pLOTE, '*')
     AND NVL(S.MVS_ST_REFERENCIA, '*') = NVL(pREF, '*')
     AND NVL(S.NAT_ST_CODIGO, '*') = NVL(pNAT, '*')
     AND NVL(S.MVS_IN_RESERVA, 0) = 0;
  RETURN vQ;
END CCS_F_APT_DESFAZER_SALDO;
