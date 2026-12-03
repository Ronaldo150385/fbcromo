CREATE OR REPLACE PACKAGE      CCS_PCK_APT_BANCA IS
  /*--------------------------------------------------------------------------
    [2026-11-05 - RONALDO FAJAN] Enviado a Banca (apontamento de terceiros)
    Remessa e retorno de industrializacao sao um par de operacoes da ordem:
    a REMESSA no CT de saida (30102) e o RETORNO no CT seguinte (30103),
    parametrizados em CCS_TB_APT_BANCA_CT. Na remessa o app pede o fornecedor
    ("Enviado a Banca:"); no retorno mostra, so para informacao, a banca da
    remessa correspondente (a ultima operacao de remessa antes do retorno).
    Fluxo da gravacao:
      1. app  -> P_GRAVA_BANCA     : linha 'P'endente amarrada ao SYS_GUID da tela
      2. app  -> CCS_P_APONTA_ORDEM_APP_V2 (mesmo SYS_GUID)
      3. V2   -> P_CONFIRMA_BANCA  : antes do COMMIT do apontamento; confirma a
                                     remessa ('C') ou grava a conferencia do
                                     retorno. Se o apontamento falha, o ROLLBACK
                                     da V2 desfaz junto.
  --------------------------------------------------------------------------*/
  FUNCTION F_TIPO_OPERACAO(pFILIAL NUMBER, pORDEM NUMBER, pSEQOPERACAO NUMBER) RETURN VARCHAR2;
  FUNCTION F_SEQ_REMESSA(pFILIAL NUMBER, pORDEM NUMBER, pSEQOPERACAO NUMBER) RETURN NUMBER;
  -- PESQUISA DE FORNECEDORES (PADRAO DO frmBusca: P1 = CODIGO EXATO, pFILTRO = TEXTO)
  PROCEDURE P_GET_BANCAS(P1 VARCHAR2, pFILTRO VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  PROCEDURE P_GET_DADOS_BANCA(pFILIAL NUMBER, pORDEM NUMBER, pSEQOPERACAO NUMBER, pRESULT OUT SYS_REFCURSOR);
  PROCEDURE P_GRAVA_BANCA(pSYS_GUID      VARCHAR2,
                          pORG           NUMBER,
                          pFILIAL        NUMBER,
                          pORDEM         NUMBER,
                          pSEQOPERACAO   NUMBER,
                          pAGN_IN_CODIGO NUMBER,
                          pUSUARIO       NUMBER,
                          pRESULT        OUT SYS_REFCURSOR);
  -- CHAMADA PELA CCS_P_APONTA_ORDEM_APP_V2. NAO FAZ COMMIT.
  PROCEDURE P_CONFIRMA_BANCA(pORG          NUMBER,
                             pFILIAL       NUMBER,
                             pORDEM        NUMBER,
                             pSEQOPERACAO  NUMBER,
                             pQUANTIDADE   NUMBER,
                             pUSUARIO      NUMBER,
                             pOPERADOR     NUMBER,
                             pSYS_GUID     VARCHAR2);
END CCS_PCK_APT_BANCA;
/
CREATE OR REPLACE PACKAGE BODY      CCS_PCK_APT_BANCA IS
  FUNCTION F_TIPO_OPERACAO(pFILIAL NUMBER, pORDEM NUMBER, pSEQOPERACAO NUMBER) RETURN VARCHAR2 IS
    vTIPO VARCHAR2(1);
  BEGIN
    SELECT MAX(C.APC_CH_TIPO)
      INTO vTIPO
      FROM MEGA.PRO_PROG_ORDEM P,
           MEGA.CCS_TB_APT_BANCA_CT C
     WHERE P.FIL_IN_CODIGO     = pFILIAL
       AND P.ORD_IN_CODIGO     = pORDEM
       AND P.PLF_IN_SQOPERACAO = pSEQOPERACAO
       AND C.MAQ_IN_CODIGO     = P.MAQ_IN_CODIGO;
    RETURN vTIPO;
  EXCEPTION WHEN OTHERS THEN
    RETURN NULL;
  END;
  FUNCTION F_SEQ_REMESSA(pFILIAL NUMBER, pORDEM NUMBER, pSEQOPERACAO NUMBER) RETURN NUMBER IS
    vSEQ NUMBER;
  BEGIN
    SELECT MAX(P.PLF_IN_SQOPERACAO)
      INTO vSEQ
      FROM MEGA.PRO_PROG_ORDEM P,
           MEGA.CCS_TB_APT_BANCA_CT C
     WHERE P.FIL_IN_CODIGO     = pFILIAL
       AND P.ORD_IN_CODIGO     = pORDEM
       AND P.PLF_IN_SQOPERACAO < pSEQOPERACAO
       AND C.MAQ_IN_CODIGO     = P.MAQ_IN_CODIGO
       AND C.APC_CH_TIPO       = 'S';
    RETURN vSEQ;
  EXCEPTION WHEN OTHERS THEN
    RETURN NULL;
  END;
  PROCEDURE P_GET_BANCAS(P1 VARCHAR2, pFILTRO VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
    vP1     NUMBER;
    vFILTRO VARCHAR2(200) := UPPER(TRIM(pFILTRO));
  BEGIN
    IF NVL(P1,'0') <> '0' THEN
      vP1 := TO_NUMBER(P1);
    END IF;
    OPEN pRESULT FOR
    SELECT G.AGN_IN_CODIGO                         "Id",
           NVL(G.AGN_ST_FANTASIA, G.AGN_ST_NOME)   "Fornecedor",
           G.AGN_ST_NOME                           "Razão Social",
           G.AGN_ST_CGC                            "CNPJ/CPF",
           G.AGN_ST_MUNICIPIO || '/' || G.UF_ST_SIGLA "Cidade"
      FROM MEGA.GLO_AGENTES    G,
           MEGA.GLO_AGENTES_ID I
     WHERE I.AGN_TAB_IN_CODIGO = G.AGN_TAB_IN_CODIGO
       AND I.AGN_PAD_IN_CODIGO = G.AGN_PAD_IN_CODIGO
       AND I.AGN_IN_CODIGO     = G.AGN_IN_CODIGO
       AND I.AGN_TAU_ST_CODIGO = 'F'
       AND NVL(I.AGN_CH_STATUS,'A') = 'A'
       AND G.AGN_IN_CODIGO     = NVL(vP1, G.AGN_IN_CODIGO)
       AND (vFILTRO IS NULL
            OR TO_CHAR(G.AGN_IN_CODIGO)   = vFILTRO
            OR UPPER(G.AGN_ST_NOME)       LIKE '%' || vFILTRO || '%'
            OR UPPER(G.AGN_ST_FANTASIA)   LIKE '%' || vFILTRO || '%'
            OR (REGEXP_REPLACE(vFILTRO, '[^0-9]', '') IS NOT NULL
                AND REGEXP_REPLACE(G.AGN_ST_CGC, '[^0-9]', '') LIKE '%' || REGEXP_REPLACE(vFILTRO, '[^0-9]', '') || '%'))
     ORDER BY NVL(G.AGN_ST_FANTASIA, G.AGN_ST_NOME);
  END;
  PROCEDURE P_GET_DADOS_BANCA(pFILIAL NUMBER, pORDEM NUMBER, pSEQOPERACAO NUMBER, pRESULT OUT SYS_REFCURSOR) IS
    vTIPO     VARCHAR2(1);
    vSEQ_REM  NUMBER;
    vOBRIGA   VARCHAR2(1) := 'N';
    vAGN      NUMBER;
    vBANCA    VARCHAR2(200);
    vCNPJ     VARCHAR2(30);
    vCIDADE   VARCHAR2(200);
    vDT_ENVIO VARCHAR2(20);
    vQTDE_ENV NUMBER;
    vQTDE_RET NUMBER;
  BEGIN
    vTIPO := F_TIPO_OPERACAO(pFILIAL, pORDEM, pSEQOPERACAO);
    IF vTIPO = 'S' THEN
      vSEQ_REM := pSEQOPERACAO;
      BEGIN
        SELECT MAX(C.APC_BO_OBRIGATORIO)
          INTO vOBRIGA
          FROM MEGA.PRO_PROG_ORDEM P, MEGA.CCS_TB_APT_BANCA_CT C
         WHERE P.FIL_IN_CODIGO     = pFILIAL
           AND P.ORD_IN_CODIGO     = pORDEM
           AND P.PLF_IN_SQOPERACAO = pSEQOPERACAO
           AND C.MAQ_IN_CODIGO     = P.MAQ_IN_CODIGO;
      EXCEPTION WHEN OTHERS THEN
        vOBRIGA := 'N';
      END;
    ELSIF vTIPO = 'R' THEN
      vSEQ_REM := F_SEQ_REMESSA(pFILIAL, pORDEM, pSEQOPERACAO);
    END IF;
    -- BANCA = ULTIMA REMESSA CONFIRMADA COM FORNECEDOR (UMA ORDEM, UM FORNECEDOR)
    IF vSEQ_REM IS NOT NULL THEN
      BEGIN
        SELECT X.AGN_IN_CODIGO, X.BANCA, X.AGN_ST_CGC, X.CIDADE, X.DT_ENVIO
          INTO vAGN, vBANCA, vCNPJ, vCIDADE, vDT_ENVIO
          FROM (SELECT S.AGN_IN_CODIGO,
                       NVL(G.AGN_ST_FANTASIA, G.AGN_ST_NOME) BANCA,
                       G.AGN_ST_CGC,
                       G.AGN_ST_MUNICIPIO || DECODE(G.UF_ST_SIGLA, NULL, NULL, '/' || G.UF_ST_SIGLA) CIDADE,
                       TO_CHAR(S.APB_DT_CONFIRMACAO, 'DD/MM/YYYY HH24:MI') DT_ENVIO
                  FROM MEGA.CCS_TB_APT_BANCA S,
                       MEGA.GLO_AGENTES      G
                 WHERE S.FIL_IN_CODIGO     = pFILIAL
                   AND S.ORD_IN_CODIGO     = pORDEM
                   AND S.PLF_IN_SQOPERACAO = vSEQ_REM
                   AND S.APB_CH_TIPO       = 'S'
                   AND S.APB_CH_SITUACAO   = 'C'
                   AND G.AGN_TAB_IN_CODIGO = S.AGN_TAB_IN_CODIGO
                   AND G.AGN_PAD_IN_CODIGO = S.AGN_PAD_IN_CODIGO
                   AND G.AGN_IN_CODIGO     = S.AGN_IN_CODIGO
                 ORDER BY S.APB_IN_CODIGO DESC) X
         WHERE ROWNUM = 1;
      EXCEPTION WHEN NO_DATA_FOUND THEN
        vAGN := NULL;
      END;
      SELECT NVL(SUM(S.APB_RE_QUANTIDADE), 0)
        INTO vQTDE_ENV
        FROM MEGA.CCS_TB_APT_BANCA S
       WHERE S.FIL_IN_CODIGO     = pFILIAL
         AND S.ORD_IN_CODIGO     = pORDEM
         AND S.PLF_IN_SQOPERACAO = vSEQ_REM
         AND S.APB_CH_TIPO       = 'S'
         AND S.APB_CH_SITUACAO   = 'C';
    END IF;
    IF vTIPO = 'R' THEN
      SELECT NVL(SUM(R.APB_RE_QUANTIDADE), 0)
        INTO vQTDE_RET
        FROM MEGA.CCS_TB_APT_BANCA R
       WHERE R.FIL_IN_CODIGO     = pFILIAL
         AND R.ORD_IN_CODIGO     = pORDEM
         AND R.PLF_IN_SQOPERACAO = pSEQOPERACAO
         AND R.APB_CH_TIPO       = 'R'
         AND R.APB_CH_SITUACAO   = 'C';
    END IF;
    OPEN pRESULT FOR
    SELECT DECODE(vTIPO, 'S', 'REMESSA', 'R', 'RETORNO', 'NAO') TIPO_TERCEIRO,
           NVL(vOBRIGA, 'N')                                    OBRIGATORIO,
           vSEQ_REM                                             SEQ_REMESSA,
           vAGN                                                 AGN_IN_CODIGO,
           vBANCA                                               BANCA,
           vCNPJ                                                CNPJ,
           vCIDADE                                              CIDADE,
           NVL(vQTDE_ENV, 0)                                    QTDE_ENVIADA,
           vDT_ENVIO                                            DT_ENVIO,
           NVL(vQTDE_RET, 0)                                    QTDE_RETORNADA,
           (SELECT MAX(S.APB_ST_SERVICO) KEEP (DENSE_RANK LAST ORDER BY S.APB_IN_CODIGO)
              FROM MEGA.CCS_TB_APT_BANCA S WHERE S.FIL_IN_CODIGO=pFILIAL AND S.ORD_IN_CODIGO=pORDEM
                AND S.PLF_IN_SQOPERACAO=vSEQ_REM AND S.APB_CH_TIPO='S' AND S.APB_CH_SITUACAO='C') SERVICO,
           (SELECT MAX(S.APB_RE_PRECO) KEEP (DENSE_RANK LAST ORDER BY S.APB_IN_CODIGO)
              FROM MEGA.CCS_TB_APT_BANCA S WHERE S.FIL_IN_CODIGO=pFILIAL AND S.ORD_IN_CODIGO=pORDEM
                AND S.PLF_IN_SQOPERACAO=vSEQ_REM AND S.APB_CH_TIPO='S' AND S.APB_CH_SITUACAO='C') PRECO,
           -- [2026-11-30 - RONALDO FAJAN] Acabamento (Resina/Strass) da ultima remessa
           (SELECT MAX(S.APB_CH_ACAB) KEEP (DENSE_RANK LAST ORDER BY S.APB_IN_CODIGO)
              FROM MEGA.CCS_TB_APT_BANCA S WHERE S.FIL_IN_CODIGO=pFILIAL AND S.ORD_IN_CODIGO=pORDEM
                AND S.PLF_IN_SQOPERACAO=vSEQ_REM AND S.APB_CH_TIPO='S' AND S.APB_CH_SITUACAO='C') ACABAMENTO,
           (SELECT MAX(S.APB_RE_PRECO_ACAB) KEEP (DENSE_RANK LAST ORDER BY S.APB_IN_CODIGO)
              FROM MEGA.CCS_TB_APT_BANCA S WHERE S.FIL_IN_CODIGO=pFILIAL AND S.ORD_IN_CODIGO=pORDEM
                AND S.PLF_IN_SQOPERACAO=vSEQ_REM AND S.APB_CH_TIPO='S' AND S.APB_CH_SITUACAO='C') PRECO_ACAB
      FROM DUAL;
  END;
  PROCEDURE P_GRAVA_BANCA(pSYS_GUID      VARCHAR2,
                          pORG           NUMBER,
                          pFILIAL        NUMBER,
                          pORDEM         NUMBER,
                          pSEQOPERACAO   NUMBER,
                          pAGN_IN_CODIGO NUMBER,
                          pUSUARIO       NUMBER,
                          pRESULT        OUT SYS_REFCURSOR) IS
    vEXISTE NUMBER;
    vMAQ    NUMBER;
    vMSG    VARCHAR2(500);
  BEGIN
    IF pSYS_GUID IS NULL THEN
      vMSG := 'TRANSAÇÃO DO APONTAMENTO NÃO INFORMADA';
    ELSIF NVL(F_TIPO_OPERACAO(pFILIAL, pORDEM, pSEQOPERACAO), 'X') <> 'S' THEN
      vMSG := 'A OPERAÇÃO ' || pSEQOPERACAO || ' DA ORDEM ' || pORDEM || ' NÃO É REMESSA PARA TERCEIROS';
    ELSE
      SELECT COUNT(*)
        INTO vEXISTE
        FROM MEGA.GLO_AGENTES_ID I
       WHERE I.AGN_TAB_IN_CODIGO = 53
         AND I.AGN_PAD_IN_CODIGO = 1
         AND I.AGN_IN_CODIGO     = pAGN_IN_CODIGO
         AND I.AGN_TAU_ST_CODIGO = 'F';
      IF vEXISTE = 0 THEN
        vMSG := 'FORNECEDOR ' || pAGN_IN_CODIGO || ' NÃO ENCONTRADO';
      END IF;
    END IF;
    IF vMSG IS NOT NULL THEN
      OPEN pRESULT FOR SELECT 'ERRO' RETORNO, vMSG MSG FROM DUAL;
      RETURN;
    END IF;
    SELECT MAX(P.MAQ_IN_CODIGO)
      INTO vMAQ
      FROM MEGA.PRO_PROG_ORDEM P
     WHERE P.FIL_IN_CODIGO     = pFILIAL
       AND P.ORD_IN_CODIGO     = pORDEM
       AND P.PLF_IN_SQOPERACAO = pSEQOPERACAO;
    -- REGRAVAR NA MESMA TELA (TROCOU O FORNECEDOR / TENTOU DE NOVO) SUBSTITUI A PENDENTE
    DELETE FROM MEGA.CCS_TB_APT_BANCA B
     WHERE B.APB_ST_SYSGUID    = pSYS_GUID
       AND B.FIL_IN_CODIGO     = pFILIAL
       AND B.ORD_IN_CODIGO     = pORDEM
       AND B.PLF_IN_SQOPERACAO = pSEQOPERACAO
       AND B.APB_CH_TIPO       = 'S'
       AND B.APB_CH_SITUACAO   = 'P';
    INSERT INTO MEGA.CCS_TB_APT_BANCA
      (APB_IN_CODIGO, APB_ST_SYSGUID, ORG_IN_CODIGO, FIL_IN_CODIGO, ORD_IN_CODIGO,
       PLF_IN_SQOPERACAO, MAQ_IN_CODIGO, APB_CH_TIPO,
       AGN_TAB_IN_CODIGO, AGN_PAD_IN_CODIGO, AGN_IN_CODIGO,
       APB_CH_SITUACAO, USU_IN_CODIGO, APB_DT_REGISTRO)
    VALUES
      (MEGA.CCS_SEQ_APT_BANCA.NEXTVAL, pSYS_GUID, pORG, pFILIAL, pORDEM,
       pSEQOPERACAO, vMAQ, 'S',
       53, 1, pAGN_IN_CODIGO,
       'P', pUSUARIO, SYSDATE);
    COMMIT;
    OPEN pRESULT FOR SELECT 'OK' RETORNO, 'OK' MSG FROM DUAL;
  EXCEPTION WHEN OTHERS THEN
    vMSG := SUBSTR('ERRO AO GRAVAR A BANCA: ' || SQLERRM, 1, 500);
    ROLLBACK;
    OPEN pRESULT FOR SELECT 'ERRO' RETORNO, vMSG MSG FROM DUAL;
  END;
  PROCEDURE P_CONFIRMA_BANCA(pORG          NUMBER,
                             pFILIAL       NUMBER,
                             pORDEM        NUMBER,
                             pSEQOPERACAO  NUMBER,
                             pQUANTIDADE   NUMBER,
                             pUSUARIO      NUMBER,
                             pOPERADOR     NUMBER,
                             pSYS_GUID     VARCHAR2) IS
    vTIPO     VARCHAR2(1);
    vOBRIGA   VARCHAR2(1);
    vMAQ      NUMBER;
    vSEQ_REM  NUMBER;
    vAPB_REM  NUMBER;
    vAPB_RET  NUMBER;
    vAGN_TAB  NUMBER;
    vAGN_PAD  NUMBER;
    vAGN      NUMBER;
    -- [2026-11-30 - RONALDO FAJAN] Acabamento terceiro (Resina/Strass)
    vA_OK     BOOLEAN := FALSE;
    vA_PRECO  NUMBER;
    vA_ORIGEM VARCHAR2(300);
    vA_TRAVA  VARCHAR2(1);
    vA_MARCA  VARCHAR2(1);
    vA_MSG    VARCHAR2(1000);
    vA_NOVO   VARCHAR2(1);
    -- [2026-11-30 - RONALDO FAJAN] Retorno com a banca escolhida no app
    vAGN_ESC  NUMBER;
    vAPB_PEND NUMBER;
  BEGIN
    -- OPERACAO FORA DE REMESSA/RETORNO (QUASE TODAS): NAO FAZ NADA
    vTIPO := F_TIPO_OPERACAO(pFILIAL, pORDEM, pSEQOPERACAO);
    IF vTIPO IS NULL OR NVL(pQUANTIDADE, 0) <= 0 THEN
      RETURN;
    END IF;

    FOR ja IN (SELECT APB_IN_CODIGO FROM MEGA.CCS_TB_APT_BANCA
      WHERE APB_ST_SYSGUID=pSYS_GUID AND ORG_IN_CODIGO=pORG AND FIL_IN_CODIGO=pFILIAL
        AND ORD_IN_CODIGO=pORDEM AND PLF_IN_SQOPERACAO=pSEQOPERACAO AND APB_CH_SITUACAO='C') LOOP
      RAISE_APPLICATION_ERROR(-20951,'Esta transacao de terceiros ja foi confirmada. Atualize a tela.');
    END LOOP;
    SELECT MAX(P.MAQ_IN_CODIGO), MAX(C.APC_BO_OBRIGATORIO)
      INTO vMAQ, vOBRIGA
      FROM MEGA.PRO_PROG_ORDEM P, MEGA.CCS_TB_APT_BANCA_CT C
     WHERE P.FIL_IN_CODIGO     = pFILIAL
       AND P.ORD_IN_CODIGO     = pORDEM
       AND P.PLF_IN_SQOPERACAO = pSEQOPERACAO
       AND C.MAQ_IN_CODIGO     = P.MAQ_IN_CODIGO;
    IF vTIPO = 'S' THEN
      -- Serializa envios da mesma ordem e valida novamente na transacao efetiva.
      FOR o IN (SELECT ORD_IN_CODIGO FROM MEGA.PRO_ORDENS
        WHERE ORG_IN_CODIGO=pORG AND FIL_IN_CODIGO=pFILIAL AND ORD_IN_CODIGO=pORDEM FOR UPDATE) LOOP NULL; END LOOP;
      FOR pend IN (SELECT * FROM MEGA.CCS_TB_APT_BANCA
        WHERE APB_ST_SYSGUID=pSYS_GUID AND ORG_IN_CODIGO=pORG AND FIL_IN_CODIGO=pFILIAL
          AND ORD_IN_CODIGO=pORDEM AND PLF_IN_SQOPERACAO=pSEQOPERACAO
          AND APB_CH_TIPO='S' AND APB_CH_SITUACAO='P'
          AND (BSV_IN_CODIGO IS NOT NULL OR APB_CH_ACAB IS NOT NULL)) LOOP
        FOR ant IN (SELECT * FROM MEGA.CCS_TB_APT_BANCA
          WHERE ORG_IN_CODIGO=pORG AND FIL_IN_CODIGO=pFILIAL AND ORD_IN_CODIGO=pORDEM
            AND PLF_IN_SQOPERACAO=pSEQOPERACAO AND APB_CH_TIPO='S' AND APB_CH_SITUACAO='C'
          ORDER BY APB_IN_CODIGO) LOOP
          -- [2026-11-30 - RONALDO FAJAN] Banca livre; servico unico por ordem/operacao.
          IF NVL(ant.BSV_IN_CODIGO,-1)<>NVL(pend.BSV_IN_CODIGO,-1) THEN
            RAISE_APPLICATION_ERROR(-20951,'Operacao ja enviada com outro servico. Os envios da mesma ordem/operacao usam o mesmo servico.');
          END IF;
          UPDATE MEGA.CCS_TB_APT_BANCA SET APB_RE_PRECO=ant.APB_RE_PRECO,
            APB_ST_SERVICO=ant.APB_ST_SERVICO WHERE APB_IN_CODIGO=pend.APB_IN_CODIGO;
          EXIT;
        END LOOP;
      END LOOP;
      -- [2026-11-30 - RONALDO FAJAN] Acabamento recalculado sob o lock da ordem. Falha no calculo
      -- nao trava o apontamento: a remessa fica sem acabamento (APB_CH_ACAB nulo).
      BEGIN
        MEGA.CCS_PCK_BANCA_SERVICO.P_CALC_ACAB(pORG, pFILIAL, pORDEM, pSEQOPERACAO,
          vA_PRECO, vA_ORIGEM, vA_TRAVA, vA_MARCA, vA_MSG);
        vA_OK := TRUE;
      EXCEPTION WHEN OTHERS THEN
        vA_OK := FALSE;
      END;
      UPDATE MEGA.CCS_TB_APT_BANCA B
         SET B.APB_CH_SITUACAO    = 'C',
             B.APB_RE_QUANTIDADE  = pQUANTIDADE,
             B.OPD_IN_CODIGO      = pOPERADOR,
             B.APB_DT_CONFIRMACAO = SYSDATE
       WHERE B.APB_ST_SYSGUID    = pSYS_GUID
         AND B.FIL_IN_CODIGO     = pFILIAL
         AND B.ORD_IN_CODIGO     = pORDEM
         AND B.PLF_IN_SQOPERACAO = pSEQOPERACAO
         AND B.APB_CH_TIPO       = 'S'
         AND B.APB_CH_SITUACAO   = 'P';
      IF SQL%ROWCOUNT = 0 THEN
        IF NVL(vOBRIGA, 'N') = 'S' THEN
          RAISE_APPLICATION_ERROR(-20951, 'INFORME O FORNECEDOR NO CAMPO "ENVIADO A BANCA"');
        END IF;
        -- REMESSA SEM BANCA (EXE ANTIGO): REGISTRA ASSIM MESMO, PARA O RELATORIO MOSTRAR A FALTA
        INSERT INTO MEGA.CCS_TB_APT_BANCA
          (APB_IN_CODIGO, APB_ST_SYSGUID, ORG_IN_CODIGO, FIL_IN_CODIGO, ORD_IN_CODIGO,
           PLF_IN_SQOPERACAO, MAQ_IN_CODIGO, APB_CH_TIPO, APB_RE_QUANTIDADE,
           APB_CH_SITUACAO, USU_IN_CODIGO, OPD_IN_CODIGO, APB_DT_REGISTRO, APB_DT_CONFIRMACAO)
        VALUES
          (MEGA.CCS_SEQ_APT_BANCA.NEXTVAL, pSYS_GUID, pORG, pFILIAL, pORDEM,
           pSEQOPERACAO, vMAQ, 'S', pQUANTIDADE,
           'C', pUSUARIO, pOPERADOR, SYSDATE, SYSDATE);
      END IF;
      -- [2026-11-30 - RONALDO FAJAN] Aplica o acabamento nas linhas desta transacao.
      -- Vinda do app novo (APB_CH_ACAB preenchido): vale a escolha, salvo se travou no meio tempo.
      -- Exe antigo (nulo): padrao do P_CALC_ACAB.
      IF vA_OK THEN
        FOR l IN (SELECT APB_IN_CODIGO, APB_CH_ACAB, BSV_IN_CODIGO FROM MEGA.CCS_TB_APT_BANCA
                   WHERE APB_ST_SYSGUID=pSYS_GUID AND ORG_IN_CODIGO=pORG AND FIL_IN_CODIGO=pFILIAL
                     AND ORD_IN_CODIGO=pORDEM AND PLF_IN_SQOPERACAO=pSEQOPERACAO
                     AND APB_CH_TIPO='S' AND APB_CH_SITUACAO='C') LOOP
          IF vA_TRAVA = 'S' THEN vA_NOVO := vA_MARCA;
          ELSE vA_NOVO := NVL(l.APB_CH_ACAB, vA_MARCA);
          END IF;
          IF vA_NOVO = 'S' AND NVL(vA_PRECO,0) <= 0 THEN vA_NOVO := 'N'; END IF;
          IF l.APB_CH_ACAB IS NOT NULL AND l.BSV_IN_CODIGO IS NULL AND vA_NOVO = 'N' THEN
            RAISE_APPLICATION_ERROR(-20951,'O acabamento desta ordem mudou (outra remessa foi apontada). Reabra a tela.');
          END IF;
          UPDATE MEGA.CCS_TB_APT_BANCA
             SET APB_CH_ACAB        = vA_NOVO,
                 APB_RE_PRECO_ACAB  = CASE vA_NOVO WHEN 'S' THEN vA_PRECO ELSE 0 END,
                 APB_ST_ORIGEM_ACAB = SUBSTR(CASE WHEN vA_NOVO = 'S' THEN vA_ORIGEM
                                                  WHEN vA_TRAVA = 'N' THEN 'Desmarcado pelo operador nesta remessa. Tabela: '||vA_ORIGEM
                                                  ELSE vA_MSG END, 1, 300)
           WHERE APB_IN_CODIGO = l.APB_IN_CODIGO;
        END LOOP;
      END IF;
    ELSIF vTIPO = 'R' THEN
      vSEQ_REM := F_SEQ_REMESSA(pFILIAL, pORDEM, pSEQOPERACAO);
      -- [2026-11-30 - RONALDO FAJAN] App novo grava a banca escolhida como 'R' pendente
      -- (CCS_PCK_BANCA_SERVICO.P_PREPARA_RETORNO). Sem ela (exe antigo): ultima banca da remessa.
      FOR p IN (SELECT APB_IN_CODIGO, AGN_IN_CODIGO FROM MEGA.CCS_TB_APT_BANCA
                 WHERE APB_ST_SYSGUID = pSYS_GUID AND FIL_IN_CODIGO = pFILIAL AND ORD_IN_CODIGO = pORDEM
                   AND PLF_IN_SQOPERACAO = pSEQOPERACAO AND APB_CH_TIPO = 'R' AND APB_CH_SITUACAO = 'P'
                 ORDER BY APB_IN_CODIGO DESC) LOOP
        vAPB_PEND := p.APB_IN_CODIGO; vAGN_ESC := p.AGN_IN_CODIGO;
        EXIT;
      END LOOP;
      BEGIN
        SELECT X.APB_IN_CODIGO, X.AGN_TAB_IN_CODIGO, X.AGN_PAD_IN_CODIGO, X.AGN_IN_CODIGO
          INTO vAPB_REM, vAGN_TAB, vAGN_PAD, vAGN
          FROM (SELECT S.APB_IN_CODIGO, S.AGN_TAB_IN_CODIGO, S.AGN_PAD_IN_CODIGO, S.AGN_IN_CODIGO
                  FROM MEGA.CCS_TB_APT_BANCA S
                 WHERE S.FIL_IN_CODIGO     = pFILIAL
                   AND S.ORD_IN_CODIGO     = pORDEM
                   AND S.PLF_IN_SQOPERACAO = vSEQ_REM
                   AND S.APB_CH_TIPO       = 'S'
                   AND S.APB_CH_SITUACAO   = 'C'
                   AND (vAGN_ESC IS NULL OR S.AGN_IN_CODIGO = vAGN_ESC)
                 ORDER BY DECODE(S.AGN_IN_CODIGO, NULL, 1, 0), S.APB_IN_CODIGO DESC) X
         WHERE ROWNUM = 1;
      EXCEPTION WHEN NO_DATA_FOUND THEN
        vAPB_REM := NULL; vAGN_TAB := NULL; vAGN_PAD := NULL; vAGN := NULL;
      END;
      IF vAPB_PEND IS NOT NULL THEN
        UPDATE MEGA.CCS_TB_APT_BANCA
           SET MAQ_IN_CODIGO         = vMAQ,
               PLF_IN_SQOPERACAO_REM = vSEQ_REM,
               APB_IN_CODIGO_REM     = vAPB_REM,
               AGN_TAB_IN_CODIGO     = vAGN_TAB,
               AGN_PAD_IN_CODIGO     = vAGN_PAD,
               AGN_IN_CODIGO         = vAGN,
               APB_RE_QUANTIDADE     = pQUANTIDADE,
               APB_CH_SITUACAO       = 'C',
               USU_IN_CODIGO         = pUSUARIO,
               OPD_IN_CODIGO         = pOPERADOR,
               APB_DT_CONFIRMACAO    = SYSDATE
         WHERE APB_IN_CODIGO = vAPB_PEND;
        vAPB_RET := vAPB_PEND;
      ELSE
      INSERT INTO MEGA.CCS_TB_APT_BANCA
        (APB_IN_CODIGO, APB_ST_SYSGUID, ORG_IN_CODIGO, FIL_IN_CODIGO, ORD_IN_CODIGO,
         PLF_IN_SQOPERACAO, MAQ_IN_CODIGO, APB_CH_TIPO, PLF_IN_SQOPERACAO_REM, APB_IN_CODIGO_REM,
         AGN_TAB_IN_CODIGO, AGN_PAD_IN_CODIGO, AGN_IN_CODIGO, APB_RE_QUANTIDADE,
         APB_CH_SITUACAO, USU_IN_CODIGO, OPD_IN_CODIGO, APB_DT_REGISTRO, APB_DT_CONFIRMACAO)
      VALUES
        (MEGA.CCS_SEQ_APT_BANCA.NEXTVAL, pSYS_GUID, pORG, pFILIAL, pORDEM,
         pSEQOPERACAO, vMAQ, 'R', vSEQ_REM, vAPB_REM,
         vAGN_TAB, vAGN_PAD, vAGN, pQUANTIDADE,
         'C', pUSUARIO, pOPERADOR, SYSDATE, SYSDATE);
      vAPB_RET := MEGA.CCS_SEQ_APT_BANCA.CURRVAL;
      END IF;
      -- O retorno herda exatamente a tabela escolhida e o preco congelado na remessa (da banca).
      UPDATE MEGA.CCS_TB_APT_BANCA R
        SET (BSV_IN_CODIGO,APB_ST_RAIZ,APB_ST_SERVICO,APB_RE_PRECO,
             APB_CH_ACAB,APB_RE_PRECO_ACAB,APB_ST_ORIGEM_ACAB) =
          (SELECT S.BSV_IN_CODIGO,S.APB_ST_RAIZ,S.APB_ST_SERVICO,S.APB_RE_PRECO,
                  S.APB_CH_ACAB,S.APB_RE_PRECO_ACAB,S.APB_ST_ORIGEM_ACAB
             FROM MEGA.CCS_TB_APT_BANCA S WHERE S.APB_IN_CODIGO=vAPB_REM)
        WHERE R.APB_IN_CODIGO=vAPB_RET;
    END IF;
  EXCEPTION WHEN OTHERS THEN
    IF vTIPO IN ('S','R') THEN
      RAISE_APPLICATION_ERROR(-20951,SUBSTR('Falha no controle de terceiros: '||SQLERRM,1,1800));
    ELSE RAISE;
    END IF;
  END;
END CCS_PCK_APT_BANCA;
/
