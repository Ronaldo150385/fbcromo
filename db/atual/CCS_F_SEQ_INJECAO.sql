CREATE OR REPLACE FUNCTION MEGA.CCS_F_SEQ_INJECAO(pORG_IN_CODIGO     IN NUMBER,
                                                 pFIL_IN_CODIGO     IN NUMBER,
                                                 pORD_SEQ_IN_CODIGO IN NUMBER,
                                                 pORD_IN_CODIGO     IN NUMBER,
                                                 pTIPO              IN VARCHAR2 DEFAULT 'S') RETURN VARCHAR2 IS
/*==============================================================================
  [2026-11-17 - RONALDO FAJAN]
  SITUACAO DA INJECAO DOS COMPONENTES DE UMA ORDEM, para a tela de sequenciamento
  (901109 / CCS_PCK_PAINEL_SEQUENCIAMENTO_ORD.CCS_P_LISTA_PO).

  Pedido do PCP: no CT 10201 MONTAGEM REPRESENTATIVO aparecem todas as ordens do MRP.
  Para planejar, so interessam as que ja tem o injetado: a ordem de injecao (filha ou
  reposicao) com apontamento na PESAGEM INJECAO (op. 204). Qualquer pesagem libera.

  INJECAO DA ORDEM = ordem da mesma familia (mesma ORD_IN_CODIGO_PRINC, ou filha direta
  pelo PAI), nao cancelada, cujo produto e componente injetado (grupo 03) desta ordem
  em PRO_DEMANDA_DEP e que tem a operacao 204.
  No conjunto (CJ) o semi e o injetado nao tem PAI: so se ligam pela principal + componente
  (ex.: semi 109925 FB1597.0001 x injetado 109927 FB1597-I, principal 109924).
  As OPR de reposicao do semi (CCS_P_GERA_OPR_COMPL_REFUGO) tambem entram pela principal.

  pTIPO = 'S' -> 'P' todos os componentes injetados com pesagem (> 0)
                 'A' algum componente com ordem de injecao ainda sem pesagem
                 'N' sem ordem de injecao para algum componente, ou ordem sem injetado
         'T' -> texto para a grade: 'PESADA 2.000 / 2.472', 'AGUARDANDO PESAGEM 0 / 2.472',
                'SEM ORDEM DE INJECAO'
  Com o filtro ligado, a tela mostra so 'P' (decisao do cliente: ordem sem injecao na
  familia fica escondida).

  [2026-11-17 - RONALDO FAJAN] ORDEM DE REPOSICAO (OPR): so conta injecao criada DEPOIS
  dela (ORD_IN_CODIGO maior). A OPR do semi gerada pela CCS_P_GERA_OPR_COMPL_REFUGO entra
  na familia da principal original e pegava a injecao ORIGINAL, ja consumida pelo semi
  refugado. Ex.: OPR 106242 (367 do FB2474.0002, refugo da 98112) mostrava
  "PESADA 3.090 / 367" com a injecao 98114 da familia 98110. Sem injecao propria,
  passa a SEM ORDEM DE INJECAO. As OPR do processo oficial (FABE) criam familia nova,
  com a injecao depois do acabado/semi, e nao mudam.
==============================================================================*/
  vPRINC     NUMBER;
  vTPO       MEGA.PRO_ORDENS.TPO_ST_CODIGO_TIPO%TYPE;
  vTEM_COMP  BOOLEAN := FALSE;
  vTEM_A     BOOLEAN := FALSE;
  vTEM_N     BOOLEAN := FALSE;
  vNEC_TOT   NUMBER := 0;
  vPES_TOT   NUMBER := 0;
  vSIT       VARCHAR2(1);
  FUNCTION FMT(n NUMBER) RETURN VARCHAR2 IS
  BEGIN
    RETURN TRIM(TO_CHAR(ROUND(NVL(n, 0)), 'FM999G999G990', 'NLS_NUMERIC_CHARACTERS='',.'''));
  END;
BEGIN
  BEGIN
    SELECT NVL(MAX(C.ORD_IN_CODIGO_PRINC), pORD_IN_CODIGO)
      INTO vPRINC
      FROM MEGA.PRO_ORDENSCMPESP C
     WHERE C.ORG_TAB_IN_CODIGO = 53 AND C.ORG_PAD_IN_CODIGO = 1
       AND C.ORG_IN_CODIGO     = pORG_IN_CODIGO
       AND C.ORG_TAU_ST_CODIGO = 'G'
       AND C.ORD_TAB_IN_CODIGO = 218
       AND C.ORD_SEQ_IN_CODIGO = pORD_SEQ_IN_CODIGO
       AND C.ORD_IN_CODIGO     = pORD_IN_CODIGO;
  END;

  SELECT MAX(O.TPO_ST_CODIGO_TIPO)
    INTO vTPO
    FROM MEGA.PRO_ORDENS O
   WHERE O.ORG_TAB_IN_CODIGO = 53 AND O.ORG_PAD_IN_CODIGO = 1
     AND O.ORG_IN_CODIGO     = pORG_IN_CODIGO
     AND O.ORG_TAU_ST_CODIGO = 'G'
     AND O.ORD_TAB_IN_CODIGO = 218
     AND O.ORD_SEQ_IN_CODIGO = pORD_SEQ_IN_CODIGO
     AND O.ORD_IN_CODIGO     = pORD_IN_CODIGO;

  FOR cp IN (SELECT D.COM_TAB_IN_CODIGO, D.COM_PAD_IN_CODIGO, D.COM_IN_CODIGO,
                    SUM(NVL(D.DDE_RE_QTDE_NECESSARIA, 0)) NEC
               FROM MEGA.PRO_DEMANDA_DEP D, MEGA.EST_PRODUTOS P
              WHERE D.ORG_TAB_IN_CODIGO = 53 AND D.ORG_PAD_IN_CODIGO = 1
                AND D.ORG_IN_CODIGO     = pORG_IN_CODIGO
                AND D.ORG_TAU_ST_CODIGO = 'G'
                AND D.ORD_TAB_IN_CODIGO = 218
                AND D.ORD_SEQ_IN_CODIGO = pORD_SEQ_IN_CODIGO
                AND D.ORD_IN_CODIGO     = pORD_IN_CODIGO
                AND P.PRO_TAB_IN_CODIGO = D.COM_TAB_IN_CODIGO
                AND P.PRO_PAD_IN_CODIGO = D.COM_PAD_IN_CODIGO
                AND P.PRO_IN_CODIGO     = D.COM_IN_CODIGO
                AND P.GRU_IDE_ST_CODIGO = '03'
              GROUP BY D.COM_TAB_IN_CODIGO, D.COM_PAD_IN_CODIGO, D.COM_IN_CODIGO) LOOP
    DECLARE
      vN_ORD NUMBER;
      vPES   NUMBER;
    BEGIN
      vTEM_COMP := TRUE;
      SELECT COUNT(DISTINCT O.ORD_IN_CODIGO), NVL(SUM(NVL(PP.POD_RE_QTDEREAL, 0)), 0)
        INTO vN_ORD, vPES
        FROM MEGA.PRO_ORDENSCMPESP C, MEGA.PRO_ORDENS O, MEGA.PRO_PROG_ORDEM PP
       WHERE C.ORG_TAB_IN_CODIGO = 53 AND C.ORG_PAD_IN_CODIGO = 1
         AND C.ORG_IN_CODIGO     = pORG_IN_CODIGO
         AND C.ORG_TAU_ST_CODIGO = 'G'
         AND C.ORD_TAB_IN_CODIGO = 218
         AND C.ORD_SEQ_IN_CODIGO = pORD_SEQ_IN_CODIGO
         AND (C.ORD_IN_CODIGO_PRINC = vPRINC OR C.ORD_IN_CODIGO_PAI = pORD_IN_CODIGO)
         AND C.ORD_IN_CODIGO    <> pORD_IN_CODIGO
         AND (NVL(vTPO, 'X') <> 'OPR' OR C.ORD_IN_CODIGO > pORD_IN_CODIGO)
         AND O.ORG_TAB_IN_CODIGO = C.ORG_TAB_IN_CODIGO
         AND O.ORG_PAD_IN_CODIGO = C.ORG_PAD_IN_CODIGO
         AND O.ORG_IN_CODIGO     = C.ORG_IN_CODIGO
         AND O.ORG_TAU_ST_CODIGO = C.ORG_TAU_ST_CODIGO
         AND O.ORD_TAB_IN_CODIGO = C.ORD_TAB_IN_CODIGO
         AND O.ORD_SEQ_IN_CODIGO = C.ORD_SEQ_IN_CODIGO
         AND O.ORD_IN_CODIGO     = C.ORD_IN_CODIGO
         AND O.FIL_IN_CODIGO     = pFIL_IN_CODIGO
         AND O.ORD_ST_SITUACAO  <> 'CA'
         AND O.PRO_TAB_IN_CODIGO = cp.COM_TAB_IN_CODIGO
         AND O.PRO_PAD_IN_CODIGO = cp.COM_PAD_IN_CODIGO
         AND O.PRO_IN_CODIGO     = cp.COM_IN_CODIGO
         AND PP.ORG_IN_CODIGO     = O.ORG_IN_CODIGO
         AND PP.FIL_IN_CODIGO     = O.FIL_IN_CODIGO
         AND PP.ORD_TAB_IN_CODIGO = O.ORD_TAB_IN_CODIGO
         AND PP.ORD_SEQ_IN_CODIGO = O.ORD_SEQ_IN_CODIGO
         AND PP.ORD_IN_CODIGO     = O.ORD_IN_CODIGO
         AND PP.OPR_IN_CODIGO     = 204;

      vNEC_TOT := vNEC_TOT + cp.NEC;
      vPES_TOT := vPES_TOT + vPES;
      IF vN_ORD = 0 THEN
        vTEM_N := TRUE;
      ELSIF vPES <= 0 THEN
        vTEM_A := TRUE;
      END IF;
    END;
  END LOOP;

  IF NOT vTEM_COMP OR vTEM_N THEN
    vSIT := 'N';
  ELSIF vTEM_A THEN
    vSIT := 'A';
  ELSE
    vSIT := 'P';
  END IF;

  IF NVL(pTIPO, 'S') = 'S' THEN
    RETURN vSIT;
  END IF;

  IF vSIT = 'P' THEN
    RETURN 'PESADA ' || FMT(vPES_TOT) || ' / ' || FMT(vNEC_TOT);
  ELSIF vSIT = 'A' THEN
    RETURN 'AGUARDANDO PESAGEM ' || FMT(vPES_TOT) || ' / ' || FMT(vNEC_TOT);
  ELSIF vTEM_COMP THEN
    RETURN 'SEM ORDEM DE INJECAO';
  END IF;
  RETURN 'SEM INJETADO';
EXCEPTION
  WHEN OTHERS THEN
    RETURN CASE WHEN NVL(pTIPO, 'S') = 'S' THEN 'N' ELSE 'ERRO' END;
END CCS_F_SEQ_INJECAO;
