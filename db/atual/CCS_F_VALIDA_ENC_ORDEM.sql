FUNCTION CCS_F_VALIDA_ENC_ORDEM(pORG_IN_CODIGO     NUMBER,
                                                      pFIL_IN_CODIGO     NUMBER,
                                                      pORD_SEQ_IN_CODIGO NUMBER,
                                                      pORD_IN_CODIGO     NUMBER) RETURN VARCHAR2 IS
/*==============================================================================
  [2026-10-07 - RONALDO FAJAN]
  TRAVA DE ENCERRAMENTO DA ORDEM PELO APP DE APONTAMENTO.

  O PROBLEMA
  ----------
  O botao "Encerrar Operacao" (F3) do app encerra a ORDEM inteira, de qualquer
  operacao, e grava ORD_RE_QTDE_ORDEM = recebida + refugada. Quando a perda nao
  era apontada como refugo, a falta sumia e nenhuma reposicao a enxergava
  (caso OP 92998: ordem 2.400, pesado 1.930, refugo 0 - 470 un perdidas).
  Desde 01/08/2026 foram 327 ordens encerradas assim (269.929 un).

  A REGRA
  -------
  So encerra se PRODUZIDO (recebida) + REFUGO >= QTDE BASE da ordem.
  - QTDE BASE = qtde ORIGINAL quando a ordem ainda carrega o acrescimo de % do
    processo (mesma condicao da CCS_P_ACRESCE_QTDE_PROCESSO: qtde atual =
    CEIL(original * (1 + %/100))); senao, a qtde atual da ordem.
  - Tolerancia: 0 (cTOLERANCIA_PERC).
  - Ordem sem nada produzido tambem trava: cancelar a ordem ou apontar 100%
    como refugo.

  RETORNO
  -------
  NULL = pode encerrar. Texto = motivo do bloqueio, pronto para o operador.
  Ordem nao encontrada ou fora de 'AB' devolve NULL: o encerramento ja nao a
  altera e o comportamento anterior fica preservado.
==============================================================================*/
  cTOLERANCIA_PERC CONSTANT NUMBER := 0;

  vSITUACAO        MEGA.PRO_ORDENS.ORD_ST_SITUACAO%TYPE;
  vQTDE_ORDEM      NUMBER;
  vRECEBIDA        NUMBER;
  vREFUGADA        NUMBER;
  vQTDE_ORIGINAL   NUMBER;
  vPERC_ACRESCIMO  NUMBER;
  vQTDE_BASE       NUMBER;
  vFALTA           NUMBER;
  vCOM_ACRESCIMO   BOOLEAN := FALSE;
BEGIN
  BEGIN
    SELECT O.ORD_ST_SITUACAO,
           NVL(O.ORD_RE_QTDE_ORDEM,0),
           NVL(O.ORD_RE_QTDE_RECEBIDA,0),
           NVL(O.ORD_RE_QTDE_REFUGADA,0),
           C.ORD_RE_QTDEORIGINAL,
           NVL(C.ORD_RE_PERCACRESCIMO,0)
    INTO   vSITUACAO, vQTDE_ORDEM, vRECEBIDA, vREFUGADA, vQTDE_ORIGINAL, vPERC_ACRESCIMO
    FROM   MEGA.PRO_ORDENS       O,
           MEGA.PRO_ORDENSCMPESP C
    WHERE  O.ORG_TAB_IN_CODIGO = 53
      AND  O.ORG_PAD_IN_CODIGO = 1
      AND  O.ORG_IN_CODIGO     = pORG_IN_CODIGO
      AND  O.ORG_TAU_ST_CODIGO = 'G'
      AND  O.FIL_IN_CODIGO     = pFIL_IN_CODIGO
      AND  O.ORD_TAB_IN_CODIGO = 218
      AND  O.ORD_SEQ_IN_CODIGO = pORD_SEQ_IN_CODIGO
      AND  O.ORD_IN_CODIGO     = pORD_IN_CODIGO
      AND  C.ORG_TAB_IN_CODIGO (+) = O.ORG_TAB_IN_CODIGO
      AND  C.ORG_PAD_IN_CODIGO (+) = O.ORG_PAD_IN_CODIGO
      AND  C.ORG_IN_CODIGO     (+) = O.ORG_IN_CODIGO
      AND  C.ORG_TAU_ST_CODIGO (+) = O.ORG_TAU_ST_CODIGO
      AND  C.ORD_TAB_IN_CODIGO (+) = O.ORD_TAB_IN_CODIGO
      AND  C.ORD_SEQ_IN_CODIGO (+) = O.ORD_SEQ_IN_CODIGO
      AND  C.ORD_IN_CODIGO     (+) = O.ORD_IN_CODIGO;
  EXCEPTION WHEN NO_DATA_FOUND THEN
    RETURN NULL;
  END;

  IF vSITUACAO <> 'AB' THEN
    RETURN NULL;
  END IF;

  --QTDE BASE: sem o acrescimo de %, se a ordem ainda estiver com ele intacto
  IF vQTDE_ORIGINAL IS NOT NULL AND
     vPERC_ACRESCIMO > 0        AND
     vQTDE_ORDEM = CEIL(vQTDE_ORIGINAL * ((vPERC_ACRESCIMO/100) + 1)) THEN
    vQTDE_BASE     := vQTDE_ORIGINAL;
    vCOM_ACRESCIMO := TRUE;
  ELSE
    vQTDE_BASE     := vQTDE_ORDEM;
  END IF;

  vFALTA := vQTDE_BASE - (vRECEBIDA + vREFUGADA);

  IF vFALTA <= (vQTDE_BASE * cTOLERANCIA_PERC / 100) THEN
    RETURN NULL;
  END IF;

  IF vRECEBIDA = 0 AND vREFUGADA = 0 THEN
    RETURN 'ORDEM ' || pORD_IN_CODIGO || ' SEM PRODUÇÃO APONTADA (0 DE ' || vQTDE_BASE ||
           ' UN.). NÃO É POSSÍVEL ENCERRAR: CANCELE A ORDEM OU APONTE 100% COMO REFUGO.';
  END IF;

  RETURN 'ORDEM ' || pORD_IN_CODIGO || ': FALTAM ' || vFALTA || ' UN. ' ||
         '(ORDEM ' || vQTDE_BASE ||
         CASE WHEN vCOM_ACRESCIMO THEN ' SEM O ACRÉSCIMO DE ' || vPERC_ACRESCIMO || '%' END ||
         ' / PRODUZIDO ' || vRECEBIDA || ' / REFUGO ' || vREFUGADA || '). ' ||
         'APONTE A DIFERENÇA COMO REFUGO ANTES DE ENCERRAR.';
END;
