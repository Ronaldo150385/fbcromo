CREATE OR REPLACE PACKAGE BODY MEGA.CCS_PCK_APONTAMENTO IS
--******************************************************************--
--VALIDAÇÃO DE USUÁRIO X SENHA
--******************************************************************--
  PROCEDURE P_VALIDA_USUARIO_MEGA(pUSU_ST_NOME    VARCHAR2,
                                  pUSU_ST_SENHA   VARCHAR2,
                                  pRESULT         IN OUT SYS_REFCURSOR) IS
  vUSU_CH_SITUACAO   VARCHAR2(1);
  vUSU_IN_CODIGO     INTEGER;
  vUSU_IN_CODIGO_PAI INTEGER;
  BEGIN
    SAVEPOINT vINICIO;
    BEGIN
      MEGA.GLO_PCK_SEGURANCA.P_VALIDAUSUARIO(pUSU_ST_NOME,
                                              pUSU_ST_SENHA,
                                              vUSU_CH_SITUACAO,
                                              vUSU_IN_CODIGO,
                                              vUSU_IN_CODIGO_PAI);
    EXCEPTION
    WHEN OTHERS THEN
         NULL;
    END;
    ROLLBACK TO vINICIO;
    COMMIT;
    OPEN pRESULT FOR
                     SELECT pUSU_ST_NOME USU_ST_NOME,
                            CASE
                              WHEN vUSU_CH_SITUACAO = 'N' THEN 'S'
                              ELSE 'N'
                            END VALIDACAO,
                            CASE
                              WHEN vUSU_CH_SITUACAO = 'N' THEN ''
                              WHEN vUSU_CH_SITUACAO = 'E' THEN 'Usuário e/ou senha incorretos.'
                              WHEN vUSU_CH_SITUACAO = 'B' THEN 'Usuário bloqueado.'
                              WHEN vUSU_CH_SITUACAO = 'I' THEN 'Usuário inativo.'
                            END ERRO,
                            vUSU_IN_CODIGO USU_IN_CODIGO
                     FROM   DUAL;
  END;
  PROCEDURE P_VALIDA_USUARIO_MEGA_2(pUSU_ST_NOME    VARCHAR2,
                                  pUSU_ST_SENHA   VARCHAR2,
                                  pUSUARIO        OUT NUMBER,
                                  pVALIDACAO      OUT VARCHAR2
                                  ) IS
  vUSU_CH_SITUACAO   VARCHAR2(500);
  vUSU_IN_CODIGO     INTEGER;
  vUSU_IN_CODIGO_PAI INTEGER;
  VNOME VARCHAR2(1000);
  BEGIN
  BEGIN
    SELECT U.GRU_ST_NOME 
    INTO VNOME
    FROM GLO_GRUPO_USUARIO U 
    WHERE U.GRU_IN_CODIGO = TO_NUMBER(pUSU_ST_NOME);
  END;
    SAVEPOINT vINICIO;
    BEGIN
      MEGA.GLO_PCK_SEGURANCA.P_VALIDAUSUARIO(VNOME,
                                              pUSU_ST_SENHA,
                                              vUSU_CH_SITUACAO,
                                              vUSU_IN_CODIGO,
                                              vUSU_IN_CODIGO_PAI);
    EXCEPTION
    WHEN OTHERS THEN
         NULL;
    END;
    ROLLBACK TO vINICIO;
    COMMIT;
   -- RETURN vUSU_CH_SITUACAO;
   vUSU_CH_SITUACAO:= REPLACE(vUSU_CH_SITUACAO, ' ', '');
/*   IF NVL(vUSU_CH_SITUACAO, 'N') = 'N' THEN
     vUSU_CH_SITUACAO:= 'OK';
   END IF;*/
    pUSUARIO:= 0;
    IF    NVL(vUSU_CH_SITUACAO, 'N') = 'N' THEN 
      pVALIDACAO:= 'OK';
      pUSUARIO:= vUSU_IN_CODIGO;
    ELSIF vUSU_CH_SITUACAO = 'E' THEN 
      pVALIDACAO:= 'Usuário e/ou senha incorretos.';
    ELSIF vUSU_CH_SITUACAO = 'B' THEN 
      pVALIDACAO:= 'Usuário bloqueado.';
    ELSIF vUSU_CH_SITUACAO = 'I' THEN 
      pVALIDACAO:= 'Usuário inativo.';
    ELSE  
      pVALIDACAO:= 'Não foi possível validar o usuário';
    END IF;
    RETURN;
  /*  OPEN pRESULT FOR
                     SELECT pUSU_ST_NOME USU_ST_NOME,
                            CASE
                              WHEN vUSU_CH_SITUACAO = 'N' THEN 'S'
                              ELSE 'N'
                            END VALIDACAO,
                            CASE
                              WHEN vUSU_CH_SITUACAO = 'N' THEN ''
                              WHEN vUSU_CH_SITUACAO = 'E' THEN 'Usuário e/ou senha incorretos.'
                              WHEN vUSU_CH_SITUACAO = 'B' THEN 'Usuário bloqueado.'
                              WHEN vUSU_CH_SITUACAO = 'I' THEN 'Usuário inativo.'
                            END ERRO,
                            vUSU_IN_CODIGO USU_IN_CODIGO
                     FROM   DUAL;*/
  END;
  PROCEDURE P_GET_OPERADOR(P1 VARCHAR2, pFILTRO VARCHAR2, pRESULT OUT SYS_REFCURSOR)IS
    vP1 VARCHAR2(100):= P1;
  BEGIN
    IF NVL(vP1,'0') = '0' THEN
      vP1:= NULL;
    END IF;
    OPEN pRESULT FOR
    SELECT
    S.OPD_IN_CODIGO  "Id",
    S.OPD_ST_ALTERNATIVO "Alternativo",
    S.OPD_ST_DESCRICAO "Descrição"
    FROM MEGA.Pro_Cadoperador s
    where 0=0
--    and s.pro_st_defitem = 'PA'
    and S.OPD_IN_CODIGO = NVL(vP1, S.OPD_IN_CODIGO)
    AND(
       TO_CHAR(s.OPD_IN_CODIGO) = NVL(pFILTRO, S.OPD_IN_CODIGO)
     OR  S.OPD_ST_ALTERNATIVO LIKE '%' || pFILTRO || '%'
     OR S.OPD_ST_DESCRICAO LIKE '%' || pFILTRO || '%'
    );
  END;
  PROCEDURE P_GET_OCORRENCIA_REFUGO(P1 VARCHAR2, pFILTRO VARCHAR2, pRESULT OUT SYS_REFCURSOR)IS
    vP1 VARCHAR2(100):= P1;
  BEGIN
    IF NVL(vP1,'0') = '0' THEN
      vP1:= NULL;
    END IF;
    OPEN pRESULT FOR
    SELECT s.REF_IN_CODIGO "Id", s.REF_ST_NOME "Descrição"
    FROM MEGA.EST_OCORRENCIAREFUGO s 
    where 0=0
    and s.ref_in_codigo = NVL(vP1, S.ref_in_codigo)
    AND(
       TO_CHAR(s.ref_in_codigo) = NVL(pFILTRO, S.ref_in_codigo)
     OR  S.REF_ST_NOME LIKE '%' || pFILTRO || '%'
    )
    ORDER BY s.REF_ST_NOME
    ;
  END;
  PROCEDURE P_GET_PRODUTO(P1 VARCHAR2, pFILTRO VARCHAR2, pRESULT OUT SYS_REFCURSOR)IS
    vP1 VARCHAR2(100):= P1;
  BEGIN
    IF NVL(vP1,'0') = '0' THEN
      vP1:= NULL;
    END IF;
    OPEN pRESULT FOR
    SELECT
    S.PRO_IN_CODIGO  "Id",
    S.PRO_ST_ALTERNATIVO "Alternativo",
    S.PRO_ST_DESCRICAO "Produto"
    FROM est_produtos s
    where 0=0
--    and s.pro_st_defitem = 'PA'
    and s.pro_in_codigo = NVL(vP1, S.PRO_IN_CODIGO)
    AND(
       TO_CHAR(s.pro_in_codigo) = NVL(pFILTRO, S.PRO_IN_CODIGO)
     OR  S.PRO_ST_ALTERNATIVO LIKE '%' || pFILTRO || '%'
     OR S.PRO_ST_DESCRICAO LIKE '%' || pFILTRO || '%'
    );
  END;
  PROCEDURE P_GET_PRODUTO_ALTERNATIVO(P1 VARCHAR2, pFILTRO VARCHAR2, pRESULT OUT SYS_REFCURSOR)IS
    vP1 VARCHAR2(100):= P1;
  BEGIN
    IF NVL(vP1,'0') = '0' THEN
      vP1:= NULL;
    END IF;
    OPEN pRESULT FOR
    SELECT
    S.PRO_IN_CODIGO  "Id",
    S.PRO_ST_ALTERNATIVO "Alternativo",
    '[' || S.PRO_ST_ALTERNATIVO || '] ' || S.PRO_ST_DESCRICAO "Produto"
    FROM est_produtos s
    where 0=0
--    and s.pro_st_defitem = 'PA'
    --and s.pro_in_codigo = NVL(vP1, S.PRO_IN_CODIGO)
    --and s.Pro_St_Alternativo = NVL(vP1, S.Pro_St_Alternativo)
    and s.pro_in_codigo = NVL(vP1, S.pro_in_codigo)
    AND(
       TO_CHAR(s.pro_in_codigo) = NVL(pFILTRO, S.PRO_IN_CODIGO)
     OR  S.PRO_ST_ALTERNATIVO LIKE '%' || pFILTRO || '%'
     OR S.PRO_ST_DESCRICAO LIKE '%' || pFILTRO || '%'
    );
  END;
  PROCEDURE P_GET_PRODUTO_ORDEM(P1 VARCHAR2, pFILTRO VARCHAR2, pRESULT OUT SYS_REFCURSOR)IS
      vP1 VARCHAR2(100):= P1;
      vDESCRICAO VARCHAR2(250);
      vALTERNATIVO VARCHAR2(250);
    BEGIN
      IF NVL(vP1,'0') = '0' THEN
        vP1:= NULL;
      END IF;
      -- GET DESCRICAO
      BEGIN
        SELECT P.PRO_ST_DESCRICAO, P.PRO_ST_ALTERNATIVO
        INTO vDESCRICAO, vALTERNATIVO
        FROM EST_PRODUTOS P
        WHERE P.PRO_IN_CODIGO = (select o.pro_in_codigo
                                 from pro_ordens o
                                 where o.ord_in_codigo = p1
                                 );
      EXCEPTION WHEN OTHERS THEN
        vDESCRICAO:= NULL;
        vALTERNATIVO:= NULL;
      END;
      vDESCRICAO:= SUBSTR(vDESCRICAO, 0, INSTR(vDESCRICAO, ')', 1, 1));
      vALTERNATIVO:= SUBSTR(vALTERNATIVO, INSTR(vALTERNATIVO, ' ', 1) + 1,
                     INSTR(vALTERNATIVO, ' ', 1, 2) - (INSTR(vALTERNATIVO, ' ', 1) + 1));
      OPEN pRESULT FOR
      SELECT
      S.PRO_IN_CODIGO  "Id",
      S.PRO_ST_ALTERNATIVO "Alternativo",
      S.PRO_ST_DESCRICAO "Produto"
      FROM est_produtos s
      where 0=0
  --    and s.pro_st_defitem = 'PA'
      and S.PRO_ST_DESCRICAO LIKE '%' || vDESCRICAO || '%'
      AND S.PRO_ST_ALTERNATIVO LIKE '%' || vALTERNATIVO || '%'
      AND(
         TO_CHAR(s.pro_in_codigo) = NVL(pFILTRO, S.PRO_IN_CODIGO)
       OR  S.PRO_ST_ALTERNATIVO LIKE '%' || pFILTRO || '%'
       OR S.PRO_ST_DESCRICAO LIKE '%' || pFILTRO || '%'
      );
    END;
  PROCEDURE P_GET_SETORES_CENTROS(pSELECIONE VARCHAR2, PRESULT OUT SYS_REFCURSOR)IS
  BEGIN
    OPEN pRESULT FOR
    SELECT *FROM (
    SELECT 0 ORDEM, 0 CEL_IN_CODIGO, '-- SELECIONE --' CEL_ST_NOME FROM DUAL WHERE PSELECIONE = 'S'
    UNION ALL
    SELECT  1 ORDEM,  C.CEL_IN_CODIGO, C.CEL_ST_NOME 
    FROM MEGA.PRO_CELULA C
    WHERE EXISTS(
     SELECT NULL FROM MEGA.PRO_MAQUINA M
     WHERE M.CEL_TAB_IN_CODIGO = C.CEL_TAB_IN_CODIGO
     AND M.CEL_PAD_IN_CODIGO = C.CEL_PAD_IN_CODIGO
     AND M.CEL_IN_CODIGO     = C.CEL_IN_CODIGO
    )
    ) D
    ORDER BY D.ORDEM,  D.CEL_ST_NOME;
  END;
  PROCEDURE P_GET_MAQUINAS_CENTRO(PCENTRO NUMBER, pRESULT OUT SYS_REFCURSOR)IS
  BEGIN
    OPEN pRESULT FOR
    SELECT *FROM 
    (
      SELECT 0 ORDEM, 0 CMAQ_IN_CODIGO, '-- SELECIONE --' CMAQ_ST_DESCRICAO FROM DUAL
      UNION ALL
      SELECT 1 ORDEM, C.CMAQ_IN_CODIGO, C.CMAQ_ST_DESCRICAO 
      FROM MEGA.PRO_PERTMAQUINAS M, MEGA.PRO_CADMAQUINAS C 
      WHERE M.CTR_TAB_IN_CODIGO = 207
      AND M.CTR_PAD_IN_CODIGO = 1
      AND M.CTR_IN_CODIGO = pCENTRO
      AND M.CMAQ_TAB_IN_CODIGO = C.CMAQ_TAB_IN_CODIGO
      AND M.CMAQ_PAD_IN_CODIGO = C.CMAQ_PAD_IN_CODIGO
      AND M.CMAQ_IN_CODIGO     = C.CMAQ_IN_CODIGO
      AND M.MAQ_CH_SITUACAO    = 'A' 
    ) D
    ORDER BY D.ORDEM, D.CMAQ_ST_DESCRICAO
    ;
  END;
  PROCEDURE P_GET_CENTROS(pSELECIONE VARCHAR2, PSETOR VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
    BEGIN
    IF PSETOR <> 'TODOS' THEN 
      OPEN pRESULT FOR
      SELECT *FROM (
      SELECT 0 ORDEM, 0 MAQ_IN_CODIGO, '-- SELECIONE --' MAQ_ST_NOME FROM DUAL WHERE PSELECIONE = 'S'
      UNION ALL
      SELECT 1 ORDEM, CT.MAQ_IN_CODIGO, CT.MAQ_ST_NOME
      FROM MEGA.PRO_MAQUINA CT, 
           MEGA.PRO_MAQUINACMPESP CTESP
      WHERE CT.MAQ_TAB_IN_CODIGO    = CTESP.MAQ_TAB_IN_CODIGO
        AND CT.MAQ_PAD_IN_CODIGO    = CTESP.MAQ_PAD_IN_CODIGO
        AND CT.MAQ_IN_CODIGO        = CTESP.MAQ_IN_CODIGO
        AND CT.CEL_TAB_IN_CODIGO    = 202
        AND CT.CEL_PAD_IN_CODIGO    = 1
        AND CT.CEL_IN_CODIGO        = PSETOR
     ) D ORDER BY D.ORDEM, D.MAQ_ST_NOME ;
     ELSE 
     OPEN pRESULT FOR 
        SELECT *FROM (
        SELECT 0 ORDEM, 0 MAQ_IN_CODIGO, '-- SELECIONE --' MAQ_ST_NOME FROM DUAL WHERE PSELECIONE = 'S'
        UNION ALL
        SELECT 1 ORDEM, CT.MAQ_IN_CODIGO, CT.MAQ_ST_NOME
        FROM MEGA.PRO_MAQUINA CT, 
             MEGA.PRO_MAQUINACMPESP CTESP
        WHERE CT.MAQ_TAB_IN_CODIGO    = CTESP.MAQ_TAB_IN_CODIGO
          AND CT.MAQ_PAD_IN_CODIGO    = CTESP.MAQ_PAD_IN_CODIGO
          AND CT.MAQ_IN_CODIGO        = CTESP.MAQ_IN_CODIGO
       ) D ORDER BY D.ORDEM, D.MAQ_ST_NOME ;
     END IF; 
    END;
   PROCEDURE P_GET_OPERACOES(pCENTRO NUMBER, pRESULT OUT SYS_REFCURSOR) IS
   BEGIN
     OPEN PRESULT FOR
      SELECT DISTINCT * from
      (select
      PR.OPR_IN_CODIGO, OP.OPR_ST_OPERACAO
      --, CT.CTR_IN_CODIGO
      --, PR.PLF_IN_SQOPERACAO
      FROM PRO_PLNMAQUINASPRO CT, PRO_PROCESSOPRODUTOFABRICACAO PR, PRO_OPERACOES OP
      WHERE PR.PRO_TAB_IN_CODIGO = CT.PRO_TAB_IN_CODIGO
      AND      PR.PRO_PAD_IN_CODIGO = CT.PRO_PAD_IN_CODIGO
      AND      PR.PRO_IN_CODIGO     = CT.PRO_IN_CODIGO
      AND      PR.CPS_IN_CODIGO     = CT.CPS_IN_CODIGO
      AND      PR.PRC_IN_CODIGO     = CT.PRC_IN_CODIGO
      AND      PR.PLF_IN_SQOPERACAO = CT.PLF_IN_SQOPERACAO
      AND      PR.PLN_IN_SQREVISAO  = CT.PLN_IN_SQREVISAO
      AND      PR.OPR_IN_CODIGO     = OP.OPR_IN_CODIGO
      AND      PR.OPR_TAB_IN_CODIGO = OP.OPR_TAB_IN_CODIGO
      AND      PR.OPR_PAD_IN_CODIGO = OP.OPR_PAD_IN_CODIGO
      AND      CT.CTR_IN_CODIGO     = pCENTRO
      UNION ALL
     SELECT A.OPR_IN_CODIGO, A.OPR_ST_OPERACAO
       FROM PRO_PROG_ORDEM OP, PRO_OPERACOES A
      WHERE MAQ_IN_CODIGO = PCENTRO
      AND OP.OPR_IN_CODIGO = A.OPR_IN_CODIGO
    );
   END;
  PROCEDURE P_GET_OPERACOES_ORDEM(pORDEM NUMBER, pRESULT OUT SYS_REFCURSOR)IS
  BEGIN
    /*----------------------------------------------------------------------------
      [2026-09-03 - RONALDO FAJAN] Acrescentadas as colunas "Início", "Fim" e
      "Operador" (do apontamento) para mostrar por onde a ordem ja passou.
      Colunas antigas mantidas - o app le "Sit" pelo nome no CellFormatting.
    ----------------------------------------------------------------------------*/
    OPEN pRESULT FOR
    SELECT
    P.PLF_IN_SQOPERACAO                                as "Seq",
    P.POD_ST_SITUACAO                                  as "Sit",
    V.OPR_BO_CONTROLASALDO                                  AS "Controla Saldo",
    (select NVL(SUM(NVL(A.APO_RE_QUANTIDADE,0)),0) from pro_apontaordem a
    where a.org_tab_in_codigo = P.ORG_TAB_IN_CODIGO
    AND A.ORG_PAD_IN_CODIGO = P.ORG_PAD_IN_CODIGO
    AND A.ORG_IN_CODIGO = P.ORG_IN_CODIGO
    AND A.ORD_TAB_IN_CODIGO = P.ORD_TAB_IN_CODIGO
    AND A.ORD_SEQ_IN_CODIGO = P.ORD_SEQ_IN_CODIGO
    AND A.ORD_IN_CODIGO = P.ORD_IN_CODIGO
    AND A.PLF_IN_SQOPERACAO = P.PLF_IN_SQOPERACAO
    ) "Qtde Apt",
    (select NVL(SUM(NVL(A.APO_RE_QUANTIDADEREF,0)),0) from MEGA.pro_apontaordem a
    where a.org_tab_in_codigo = P.ORG_TAB_IN_CODIGO
    AND A.ORG_PAD_IN_CODIGO = P.ORG_PAD_IN_CODIGO
    AND A.ORG_IN_CODIGO = P.ORG_IN_CODIGO
    AND A.ORD_TAB_IN_CODIGO = P.ORD_TAB_IN_CODIGO
    AND A.ORD_SEQ_IN_CODIGO = P.ORD_SEQ_IN_CODIGO
    AND A.ORD_IN_CODIGO = P.ORD_IN_CODIGO
    AND A.PLF_IN_SQOPERACAO = P.PLF_IN_SQOPERACAO
    ) "Qtde Refugo",
    P.OPR_IN_CODIGO || ' - ' || OP.OPR_ST_OPERACAO     as "Operação",
    P.MAQ_IN_CODIGO || ' - ' || M.MAQ_ST_NOME          as "Centro de Trabalho",
    --[2026-09-03 - RONALDO FAJAN] INICIO / FIM / OPERADOR DO APONTAMENTO DA OPERACAO
    (SELECT TO_CHAR(MIN(E2.APO_DT_INICIO),'DD/MM/YYYY HH24:MI')
       FROM MEGA.PRO_APONTAORDEM A2, MEGA.PRO_APONTAORDEMCMPESP E2
      WHERE A2.APO_IN_SEQUENCIA  = E2.APO_IN_SEQUENCIA
        AND A2.ORG_TAB_IN_CODIGO = P.ORG_TAB_IN_CODIGO
        AND A2.ORG_PAD_IN_CODIGO = P.ORG_PAD_IN_CODIGO
        AND A2.ORG_IN_CODIGO     = P.ORG_IN_CODIGO
        AND A2.ORG_TAU_ST_CODIGO = P.ORG_TAU_ST_CODIGO
        AND A2.ORD_TAB_IN_CODIGO = P.ORD_TAB_IN_CODIGO
        AND A2.ORD_SEQ_IN_CODIGO = P.ORD_SEQ_IN_CODIGO
        AND A2.ORD_IN_CODIGO     = P.ORD_IN_CODIGO
        AND A2.PLF_IN_SQOPERACAO = P.PLF_IN_SQOPERACAO) "Início",
    (SELECT TO_CHAR(MAX(E2.APO_DT_FIM),'DD/MM/YYYY HH24:MI')
       FROM MEGA.PRO_APONTAORDEM A2, MEGA.PRO_APONTAORDEMCMPESP E2
      WHERE A2.APO_IN_SEQUENCIA  = E2.APO_IN_SEQUENCIA
        AND A2.ORG_TAB_IN_CODIGO = P.ORG_TAB_IN_CODIGO
        AND A2.ORG_PAD_IN_CODIGO = P.ORG_PAD_IN_CODIGO
        AND A2.ORG_IN_CODIGO     = P.ORG_IN_CODIGO
        AND A2.ORG_TAU_ST_CODIGO = P.ORG_TAU_ST_CODIGO
        AND A2.ORD_TAB_IN_CODIGO = P.ORD_TAB_IN_CODIGO
        AND A2.ORD_SEQ_IN_CODIGO = P.ORD_SEQ_IN_CODIGO
        AND A2.ORD_IN_CODIGO     = P.ORD_IN_CODIGO
        AND A2.PLF_IN_SQOPERACAO = P.PLF_IN_SQOPERACAO) "Fim",
    (SELECT MAX(U2.OPD_ST_DESCRICAO) KEEP (DENSE_RANK LAST ORDER BY E2.APO_DT_INICIO)
       FROM MEGA.PRO_APONTAORDEM A2, MEGA.PRO_APONTAORDEMCMPESP E2, MEGA.PRO_CADOPERADOR U2
      WHERE A2.APO_IN_SEQUENCIA  = E2.APO_IN_SEQUENCIA
        AND A2.OPD_TAB_IN_CODIGO = U2.OPD_TAB_IN_CODIGO
        AND A2.OPD_PAD_IN_CODIGO = U2.OPD_PAD_IN_CODIGO
        AND A2.OPD_IN_CODIGO     = U2.OPD_IN_CODIGO
        AND A2.ORG_TAB_IN_CODIGO = P.ORG_TAB_IN_CODIGO
        AND A2.ORG_PAD_IN_CODIGO = P.ORG_PAD_IN_CODIGO
        AND A2.ORG_IN_CODIGO     = P.ORG_IN_CODIGO
        AND A2.ORG_TAU_ST_CODIGO = P.ORG_TAU_ST_CODIGO
        AND A2.ORD_TAB_IN_CODIGO = P.ORD_TAB_IN_CODIGO
        AND A2.ORD_SEQ_IN_CODIGO = P.ORD_SEQ_IN_CODIGO
        AND A2.ORD_IN_CODIGO     = P.ORD_IN_CODIGO
        AND A2.PLF_IN_SQOPERACAO = P.PLF_IN_SQOPERACAO) "Operador"
    FROM PRO_PROG_ORDEM P, PRO_OPERACOES OP, PRO_MAQUINA M, MEGA.CCS_VW_SALDO_PROG_ORDEM_APO V
    WHERE P.ORD_IN_CODIGO = pORDEM
    AND P.OPR_IN_CODIGO = OP.OPR_IN_CODIGO
    AND P.OPR_TAB_IN_CODIGO = OP.OPR_TAB_IN_CODIGO
    AND P.OPR_PAD_IN_CODIGO = OP.OPR_PAD_IN_CODIGO
    AND P.MAQ_TAB_IN_CODIGO = M.MAQ_TAB_IN_CODIGO
    AND P.MAQ_PAD_IN_CODIGO = M.MAQ_PAD_IN_CODIGO
    AND P.MAQ_IN_CODIGO     = M.MAQ_IN_CODIGO
     AND P.ORG_TAB_IN_CODIGO  = V.ORG_TAB_IN_CODIGO
     AND P.ORG_PAD_IN_CODIGO  = V.ORG_PAD_IN_CODIGO
     AND P.ORG_IN_CODIGO      = V.ORG_IN_CODIGO
     AND P.ORG_TAU_ST_CODIGO  = V.ORG_TAU_ST_CODIGO
     AND P.ORD_TAB_IN_CODIGO  = V.ORD_TAB_IN_CODIGO
     AND P.ORD_SEQ_IN_CODIGO  = V.ORD_SEQ_IN_CODIGO
     AND P.ORD_IN_CODIGO      = V.ORD_IN_CODIGO
     AND P.PLF_IN_SQOPERACAO  = V.PLF_IN_SQOPERACAO
    ORDER BY P.PLF_IN_SQOPERACAO;
  END;
/*
"Situação Ordem
Situação Atual da Ordem
SI;Simulada
PL;Planejada FP;Firme Planejada
LB;Liberada
AB;Aberta
CA;Cancelada
EN;Encerrada"
*/
  PROCEDURE P_GET_ORDENS_FILA(pCENTRO NUMBER, pOPERACAO NUMBER, pORDEM NUMBER, pPRODUTO VARCHAR2, pCOR VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN pRESULT FOR
      SELECT DISTINCT
         A.ORD_IN_CODIGO            AS "Ordem",
         A.ORD_RE_QTDE_ORDEM        AS "Qtde",
         NVL(P.PRO_ST_NARRATIVA, P.PRO_ST_DESCRICAO)       AS "Descrição",
         P.PRO_ST_ALTERNATIVO       AS "Alternativo",
         A.PRO_IN_CODIGO            AS "Id Prod",
         A.ORD_IN_PRIORIDADE        AS "Prioridade",
         A.CPS_IN_CODIGO,
         A.LIS_IN_REVISAO,
         CASE
           WHEN CCS_F_CHECA_ORDEM_BATENTE
                 (pORG_IN_CODIGO => 10,
                  pFIL_IN_CODIGO => 100,
                  pORD_IN_CODIGO => a.ord_in_codigo)  = 'OK' THEN 'Não'
          ELSE 'Sim' END "Falta",
          (
             SELECT LISTAGG(DISTINCT O.PED_IN_CODIGO || '(' || O.ORI_RE_QUANTIDADE || ')', '/')
             FROM PRO_ORIGEM O
             WHERE O.ORD_IN_CODIGO = A.ORD_IN_CODIGO
             AND  O.PED_IN_CODIGO IS NOT NULL
          ) "Pedidos"
    FROM MEGA.PRO_ORDENS A,
         MEGA.PRO_PROG_ORDEM PR,
         MEGA.EST_PRODUTOS P
   WHERE 1=1
     AND A.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO
     AND A.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO
     AND A.PRO_IN_CODIGO     = P.PRO_IN_CODIGO
     AND
         A.ORD_ST_SITUACAO IN ('PL', 'FP')  --PL;Planejada FP;Firme Planejada
--     AND A.TPO_ST_CODIGO_TIPO = 'OP001'
     AND A.ORG_TAB_IN_CODIGO  =  PR.ORG_TAB_IN_CODIGO
     AND A.ORG_PAD_IN_CODIGO  =  PR.ORG_PAD_IN_CODIGO
     AND A.ORG_IN_CODIGO      =  PR.ORG_IN_CODIGO
     AND A.ORG_TAU_ST_CODIGO  =  PR.ORG_TAU_ST_CODIGO
     AND A.ORD_TAB_IN_CODIGO  =  PR.ORD_TAB_IN_CODIGO
     AND A.ORD_SEQ_IN_CODIGO  =  PR.ORD_SEQ_IN_CODIGO
     AND A.ORD_IN_CODIGO      =  PR.ORD_IN_CODIGO
     AND PR.MAQ_TAB_IN_CODIGO = 207
     AND PR.MAQ_PAD_IN_CODIGO = 1
     AND PR.MAQ_IN_CODIGO = pCENTRO
     AND PR.OPR_IN_CODIGO = pOPERACAO
     AND A.ORD_IN_CODIGO =  NVL(pORDEM, A.ORD_IN_CODIGO)
     AND (P.PRO_ST_DESCRICAO LIKE '%' || pPRODUTO || '%'
           OR P.PRO_ST_ALTERNATIVO LIKE '%' || pPRODUTO || '%'
           OR TO_CHAR(P.PRO_IN_CODIGO) = pPRODUTO
         )
    -- ADICIONADO FILTRO DE COR
    AND (
           SUBSTR(REPLACE(P.PRO_ST_ALTERNATIVO, '  ', ' '),
                           INSTR(REPLACE(P.PRO_ST_ALTERNATIVO, '  ',' '), ' ', 1)+1,
                 2)
           LIKE '%' || pCOR || '%'
         )
   --  AND A.ORD_IN_CODIGO      = 243895
   ORDER BY A.ORD_IN_PRIORIDADE, A.PRO_IN_CODIGO;
  END;
  -- CONSULTA APONTAMENTOS
   PROCEDURE P_GET_ORDENS_APONTADAS
    (
       pDTINI VARCHAR2
      ,pDTFIM VARCHAR2
      ,pORDEM VARCHAR2
      ,pPEDIDO VARCHAR2
      ,pPRODUTO VARCHAR2
      ,pOPERADOR VARCHAR2
      ,pSETOR VARCHAR2 
      ,pCENTRO VARCHAR2
      ,pRESULT OUT SYS_REFCURSOR
    ) IS
  BEGIN
    OPEN pRESULT FOR
          SELECT 
               APO_DT_APONTAMENTO "Data"
              ,ORD_IN_CODIGO "Ordem"
              ,PLF_IN_SQOPERACAO "Seq"
              ,ATI_ST_NOME "Atividade"
              ,PRO_IN_CODIGO "Id Prod"
              ,PRO_ST_ALTERNATIVO "Alternativo"
              ,PRO_ST_DESCRICAO "Produto"
              ,OPD_ST_DESCRICAO "Operador"
              ,MAQ_ST_NOME "Centro de Trabalho"
              ,CMAQ_ST_DESCRICAO "Máquina"
              ,REPLACE(APO_ST_TEMPOINICIAL, ' ','') "Tempo Inicial"
              ,REPLACE(APO_ST_TEMPOFINAL, ' ','') "Tempo Final"
              ,REPLACE(APO_ST_TEMPOTOTAL, ' ','') "Tempo Total"
              ,APO_RE_QUANTIDADE "Quantidade" 
              --[2026-09-08 - RONALDO FAJAN] Ciclos apontados: so no centro de trabalho que
              --controla ciclo (MAQ_BO_CICLOS=S). O fator e o mesmo que a tela de apontamento
              --usa para converter ciclo x quantidade. Fica nulo na linha de tempo.
              ,CASE
                 WHEN NVL(D.APO_RE_QUANTIDADE, 0) > 0
                  AND NVL(D.MAQ_BO_CICLOS, 'N') = 'S'
                  --[2026-09-08 - RONALDO FAJAN] fator 1 nao e ciclo: e a operacao sem
                  --ciclo configurado. Contar assim transformava peca em ciclo.
                  AND NVL(D.TMP_RE_FATOREXEC, 0) > 1
                 THEN ROUND(D.APO_RE_QUANTIDADE / D.TMP_RE_FATOREXEC, 2)
               END "Ciclos"
              ,(
                     SELECT LISTAGG(DISTINCT O.PED_IN_CODIGO || '(' || O.ORI_RE_QUANTIDADE || ')', '/')
                     FROM MEGA.PRO_ORIGEM O
                     WHERE O.ORD_IN_CODIGO = D.ORD_IN_CODIGO
                     AND  O.PED_IN_CODIGO IS NOT NULL
                  ) "Pedidos"
            FROM (
            SELECT
              A.*,
              B.PRO_TAB_IN_CODIGO, B.PRO_PAD_IN_CODIGO, B.PRO_IN_CODIGO,
              B.ORD_ST_SITUACAO, B.ORD_RE_QTDE_ORDEM, B.ORD_DT_ABERTURA_REAL,
              B.DDE_IN_OPERACAO, B.DDE_DT_NECESSIDADE, B.PAI_ORD_IN_CODIGO,
              C.PRO_ST_DESCRICAO, C.PRO_ST_ALTERNATIVO, C.PRO_ST_CESTOQUE,
              C.UNI_PAD_IN_CODIGO AS UNI_PAD_IN_CODIGOORDEM, C.UNI_ST_UNIDADE AS UNI_ST_UNIDADEORDEM,
              E.ATI_ST_NOME, E.ATI_CH_TIPOENCERRAMENTO,
              E.ATI_CH_PRODUTIVA, E.ATI_CH_VALIDAAPONTAMENTO,
              E.ATI_BO_FIELDTIPOMOVTO,
              F.UNI_ST_NOME       ,G.TPO_CH_TIPOBXAUT  ,G.TPC_ST_PROCESSO,       
              G.TPO_BO_RENDIMENTO ,G.TPO_BO_TRANSF_DEM ,G.TPO_BO_TITULARORDEM, G.TPO_CH_TPPERFILMATTERC,
              G.TPO_BO_UTILIZAMATERIALTER,
              G.TPO_BO_UTILTODASPRIOREST,G.TPO_CH_TIPOGERACAOANALISE,
              G.ALO_TAB_IN_CODIGO, G.ALO_PAD_IN_CODIGO ,G.ALO_IN_CODIGO,
              G.LOO_IN_CODIGO, G.ALD_TAB_IN_CODIGO, G.ALD_PAD_IN_CODIGO,
              G.ALD_IN_CODIGO, G.LOD_IN_CODIGO, G.NAT_TAB_IN_CODIGOD,
              G.NAT_PAD_IN_CODIGOD, G.NAT_ST_CODIGOD, G.NAT_TAB_IN_CODIGO NAT_TAB_IN_CODIGOO,
              G.NAT_PAD_IN_CODIGO NAT_PAD_IN_CODIGOO, G.NAT_ST_CODIGO NAT_ST_CODIGOO,
              G.TPO_BO_ATENDE_SSALDO,
              H.ACAO_TAB_IN_CODIGO,H.ACAO_PAD_IN_CODIGO,H.ACAO_IN_CODIGO,
              H.TPM_TAB_IN_CODIGO ,H.TPM_PAD_IN_CODIGO ,H.TPM_IN_CODIGO ,
              H.APL_TAB_IN_CODIGO ,H.APL_PAD_IN_CODIGO ,H.APL_IN_CODIGO ,
              H.TMO_CH_TPMOVORD   ,
              J.PLF_CH_TIPOOVERLAP, J.PLF_RE_OVERLAP   , J.TMP_CH_BXDEMANDA,
              --[2026-09-08 - RONALDO FAJAN] Fator de ciclo da operacao. Nao da para usar
              --J.TMP_RE_FATOREXEC: o join de J acima casa UNI_PAD com UNI_TAB (invertido) e
              --nunca encontra a linha, por isso a subconsulta pela chave da operacao.
              (SELECT MAX(PFAT.TMP_RE_FATOREXEC)
                 FROM MEGA.PRO_PROG_ORDEM PFAT
                WHERE PFAT.ORG_TAB_IN_CODIGO = A.ORG_TAB_IN_CODIGO
                  AND PFAT.ORG_PAD_IN_CODIGO = A.ORG_PAD_IN_CODIGO
                  AND PFAT.ORG_IN_CODIGO     = A.ORG_IN_CODIGO
                  AND PFAT.ORG_TAU_ST_CODIGO = A.ORG_TAU_ST_CODIGO
                  AND PFAT.FIL_IN_CODIGO     = A.FIL_IN_CODIGO
                  AND PFAT.ORD_TAB_IN_CODIGO = A.ORD_TAB_IN_CODIGO
                  AND PFAT.ORD_SEQ_IN_CODIGO = A.ORD_SEQ_IN_CODIGO
                  AND PFAT.ORD_IN_CODIGO     = A.ORD_IN_CODIGO
                  AND PFAT.PLF_IN_SQOPERACAO = A.PLF_IN_SQOPERACAO) TMP_RE_FATOREXEC,
              MCE.MAQ_BO_CICLOS,
              K.NAT_CH_TIPO       , L.NAT_CH_TIPO NAT_CH_TIPOD,
              DECODE(B.ORD_ST_SITUACAO,'SI','Simulada       ',
                                       'PL','Planejada      ',
                                       'FP','Firme Planejada',
                                       'LB','Liberada       ',
                                       'AB','Aberta         ',
                                       'CA','Cancelada      ',
                                       'EN','Encerrada      ') AS ORD_ST_DESCSITUACAO,
              DECODE(G.TPC_ST_PROCESSO,'MAN','Manufatura   ',
                                       'COM','Compras      ',
                                       'TER','Terceirização',
                                       'SER','Serviços     ',
                                       'MPS','Plano Mestre ') AS TPC_ST_DESCPROCESSO,
              DECODE(G.TPO_CH_TPPERFILMATTERC,'CL','Tomador                    ',
                                              'FO','Prestador      ',
                                              'FT','Prestador de Matéria-Prima') AS TPO_CH_TPPERFILMATTERCDESC,
              DECODE(G.TPO_BO_UTILIZAMATERIALTER,'S','Sim',
                                                 'N','Não') AS TPO_BO_UTILIZAMATTERDESC,
              DECODE(F.UNI_ST_CALCSEGUNDO, 'S', SUBSTR(MEGA.MAN_PCK_UTIL.F_CONVERTEHORAS(A.APO_RE_TEMPOINICIAL),1,11), 'N', A.APO_RE_TEMPOINICIAL) AS APO_ST_TEMPOINICIAL,
              DECODE(F.UNI_ST_CALCSEGUNDO, 'S', SUBSTR(MEGA.MAN_PCK_UTIL.F_CONVERTEHORAS(A.APO_RE_TEMPOFINAL),1,11)  , 'N', A.APO_RE_TEMPOFINAL)   AS APO_ST_TEMPOFINAL,
              DECODE(F.UNI_ST_CALCSEGUNDO, 'S', SUBSTR(MEGA.MAN_PCK_UTIL.F_CONVERTEHORAS(A.APO_RE_TEMPOTOTAL),1,11)  , 'N', A.APO_RE_TEMPOTOTAL)   AS APO_ST_TEMPOTOTAL,
              0 REF_PAD_IN_CODIGO, 0 REF_IN_CODIGO,
              DECODE(SIGN(B.ORD_RE_QTDE_ORDEM-(B.ORD_RE_QTDE_RECEBIDA+B.ORD_RE_QTDE_REFUGADA)),-1,0,B.ORD_RE_QTDE_ORDEM-(B.ORD_RE_QTDE_RECEBIDA+B.ORD_RE_QTDE_REFUGADA)) ORD_RE_QTDE_SALDO,
              ALM_IN_CODIGOP ALM_IN_CODIGO, LOC_IN_CODIGOP LOC_IN_CODIGO, NAT_ST_CODIGOP NAT_ST_CODIGO,
              M.GRU_ST_NOME AS GRU_ST_NOMEA, N.GRU_ST_NOME AS GRU_ST_NOMED, O.CMAQ_ST_DESCRICAO,
              OPD.OPD_ST_DESCRICAO,
              MAQ.MAQ_ST_NOME
            FROM
              MEGA.PRO_APONTAORDEM     A,
              MEGA.PRO_ORDENS          B,
              MEGA.EST_PRODUTOS        C,
              MEGA.PRO_ATIVIDADE       E,
              MEGA.EST_UNIDADES        F,
              MEGA.PRO_TIPOORDENS      G,
              MEGA.PRO_TIPOMOVTO       H,
              MEGA.PRO_PROG_ORDEM      J,
              MEGA.EST_NATUREZAESTOQUE K,
              MEGA.EST_NATUREZAESTOQUE L,
              MEGA.GLO_GRUPO_USUARIO   M,
              MEGA.GLO_GRUPO_USUARIO   N,
              MEGA.PRO_CADMAQUINAS     O,
              MEGA.PRO_MAQUINA         MAQ,
              MEGA.PRO_CADOPERADOR     OPD,
              MEGA.PRO_MAQUINACMPESP   MCE
            WHERE A.ORG_TAB_IN_CODIGO  = 53
              AND A.ORG_PAD_IN_CODIGO  = 1
              AND A.ORG_IN_CODIGO      = 10
              AND A.ORG_TAU_ST_CODIGO  = 'G'
              AND A.FIL_IN_CODIGO      = 900
              AND TO_DATE(TO_CHAR(A.APO_DT_APONTAMENTO, 'DD/MM/YYYY'), 'DD/MM/YYYY') 
                BETWEEN TO_DATE(pDTINI, 'DD/MM/YYYY') 
                    AND TO_DATE(pDTFIM, 'DD/MM/YYYY') 
              AND NVL(A.ORD_IN_CODIGO, 0)   = NVL(DECODE(NVL(pORDEM, 0), 0, NULL, pORDEM), NVL(A.ORD_IN_CODIGO, 0))
              AND NVL(A.MAQ_IN_CODIGO, 0)   = NVL(DECODE(NVL(pCENTRO, 0), 0, NULL, pCENTRO), NVL(A.MAQ_IN_CODIGO, 0))
              AND NVL(A.OPD_IN_CODIGO, 0)   = NVL(DECODE(NVL(pOPERADOR, 0), 0, NULL, pOPERADOR), NVL(A.OPD_IN_CODIGO, 0))
              AND NVL(B.PRO_IN_CODIGO, 0)   = NVL(DECODE(NVL(pPRODUTO, 0), 0, NULL, pPRODUTO), NVL(B.PRO_IN_CODIGO, 0))
              AND NVL(MAQ.CEL_IN_CODIGO, 0) = NVL(DECODE(NVL(pSETOR, 0), 0, NULL, pSETOR), NVL(MAQ.CEL_IN_CODIGO, 0))
                AND (pPEDIDO IS NULL 
                      OR EXISTS(
                        SELECT NULL FROM MEGA.PRO_ORIGEM ORI 
                        WHERE ORI.PED_IN_CODIGO = TO_NUMBER(pPEDIDO)
                        AND ORI.ORG_TAB_IN_CODIGO      =  B.ORG_TAB_IN_CODIGO    
                        AND ORI.ORG_PAD_IN_CODIGO      =  B.ORG_PAD_IN_CODIGO    
                        AND ORI.ORG_IN_CODIGO          =  B.ORG_IN_CODIGO        
                        AND ORI.ORG_TAU_ST_CODIGO      =  B.ORG_TAU_ST_CODIGO    
                        AND ORI.ORD_TAB_IN_CODIGO      =  B.ORD_TAB_IN_CODIGO
                        AND ORI.ORD_SEQ_IN_CODIGO      =  B.ORD_SEQ_IN_CODIGO
                        AND ORI.ORD_IN_CODIGO          =  B.ORD_IN_CODIGO   
                      )
                 )
              AND A.OPD_TAB_IN_CODIGO = OPD.OPD_TAB_IN_CODIGO
              AND A.OPD_PAD_IN_CODIGO = OPD.OPD_PAD_IN_CODIGO
              AND A.OPD_IN_CODIGO     = OPD.OPD_IN_CODIGO
              AND A.MAQ_TAB_IN_CODIGO = MAQ.MAQ_TAB_IN_CODIGO
              AND A.MAQ_PAD_IN_CODIGO = MAQ.MAQ_PAD_IN_CODIGO
              AND A.MAQ_IN_CODIGO     = MAQ.MAQ_IN_CODIGO
              --[2026-09-08 - RONALDO FAJAN] 1:1 com PRO_MAQUINA, so para ler MAQ_BO_CICLOS
              AND MAQ.MAQ_TAB_IN_CODIGO = MCE.MAQ_TAB_IN_CODIGO(+)
              AND MAQ.MAQ_PAD_IN_CODIGO = MCE.MAQ_PAD_IN_CODIGO(+)
              AND MAQ.MAQ_IN_CODIGO     = MCE.MAQ_IN_CODIGO(+)
              AND B.ORG_TAB_IN_CODIGO  (+) = A.ORG_TAB_IN_CODIGO
              AND B.ORG_PAD_IN_CODIGO  (+) = A.ORG_PAD_IN_CODIGO
              AND B.ORG_IN_CODIGO      (+) = A.ORG_IN_CODIGO
              AND B.ORG_TAU_ST_CODIGO  (+) = A.ORG_TAU_ST_CODIGO
              AND B.ORD_TAB_IN_CODIGO  (+) = A.ORD_TAB_IN_CODIGO
              AND B.ORD_SEQ_IN_CODIGO  (+) = A.ORD_SEQ_IN_CODIGO
              AND B.ORD_IN_CODIGO      (+) = A.ORD_IN_CODIGO
              AND B.FIL_IN_CODIGO      (+) = A.FIL_IN_CODIGO
              /*AND B.ORD_SEQ_IN_CODIGO  (+) = :ORD_SEQ_IN_CODIGO*/
              AND (B.ORD_SEQ_IN_CODIGO     = 1
               OR  B.ORD_SEQ_IN_CODIGO IS NULL)
              AND nvl(C.PRO_TAB_IN_CODIGO(+),0) = B.PRO_TAB_IN_CODIGO
              AND nvl(C.PRO_PAD_IN_CODIGO(+),0) = B.PRO_PAD_IN_CODIGO
              AND nvl(C.PRO_IN_CODIGO(+),0)     = B.PRO_IN_CODIGO
              AND E.ATI_TAB_IN_CODIGO  = A.ATI_TAB_IN_CODIGO
              AND E.ATI_PAD_IN_CODIGO  = A.ATI_PAD_IN_CODIGO
              AND E.ATI_IN_CODIGO      = A.ATI_IN_CODIGO
              AND F.UNI_TAB_IN_CODIGO  (+) = A.UNI_TAB_IN_CODIGO
              AND F.UNI_PAD_IN_CODIGO  (+) = A.UNI_PAD_IN_CODIGO
              AND F.UNI_ST_UNIDADE     (+) = A.UNI_ST_UNIDADE
              AND G.TPO_TAB_IN_CODIGO  (+) = B.TPO_TAB_IN_CODIGO
              AND G.TPO_PAD_IN_CODIGO  (+) = B.TPO_PAD_IN_CODIGO
              AND G.TPO_ST_CODIGO_TIPO (+) = B.TPO_ST_CODIGO_TIPO
              AND H.TMO_IN_CODIGO      (+) = A.TMO_IN_CODIGO
              AND J.ORG_TAB_IN_CODIGO  (+) = A.ORG_TAB_IN_CODIGO
              AND J.ORG_PAD_IN_CODIGO  (+) = A.ORG_PAD_IN_CODIGO
              AND J.ORG_IN_CODIGO      (+) = A.ORG_IN_CODIGO
              AND J.ORG_TAU_ST_CODIGO  (+) = A.ORG_TAU_ST_CODIGO
              AND J.FIL_IN_CODIGO      (+) = A.FIL_IN_CODIGO
              AND J.ORD_TAB_IN_CODIGO  (+) = A.ORD_TAB_IN_CODIGO
              AND J.ORD_SEQ_IN_CODIGO  (+) = A.ORD_SEQ_IN_CODIGO
              AND J.ORD_IN_CODIGO      (+) = A.ORD_IN_CODIGO
              AND J.PLF_IN_SQOPERACAO  (+) = A.PLF_IN_SQOPERACAO
              AND J.UNI_PAD_IN_CODIGO  (+) = A.UNI_TAB_IN_CODIGO
              AND J.UNI_TAB_IN_CODIGO  (+) = A.UNI_PAD_IN_CODIGO
              AND J.UNI_ST_UNIDADE     (+) = A.UNI_ST_UNIDADE 
              AND J.TMP_CH_APONTA      (+) = 'S'
              AND NVL(K.NAT_TAB_IN_CODIGO(+),0) = G.NAT_TAB_IN_CODIGO
              AND NVL(K.NAT_PAD_IN_CODIGO(+),0) = G.NAT_PAD_IN_CODIGO
              AND NVL(K.NAT_ST_CODIGO(+),0)     = G.NAT_ST_CODIGO
              AND NVL(L.NAT_TAB_IN_CODIGO(+),0) = G.NAT_TAB_IN_CODIGOD
              AND NVL(L.NAT_PAD_IN_CODIGO(+),0) = G.NAT_PAD_IN_CODIGOD
              AND NVL(L.NAT_ST_CODIGO(+),0)     = G.NAT_ST_CODIGOD
              AND M.GRU_IN_CODIGO(+) = A.USU_IN_APONTA
              AND N.GRU_IN_CODIGO    = A.USU_IN_DIGITA
              AND O.CMAQ_TAB_IN_CODIGO(+) = A.CMAQ_TAB_IN_CODIGO
              AND O.CMAQ_PAD_IN_CODIGO(+) = A.CMAQ_PAD_IN_CODIGO
              AND O.CMAQ_IN_CODIGO(+)     = A.CMAQ_IN_CODIGO
             ORDER BY A.APO_DT_APONTAMENTO, NVL(A.ORD_IN_CODIGO, 0), NVL(A.PLF_IN_SQOPERACAO, 0)
             ) D;
  END;                          
 PROCEDURE P_GET_ORDENS_ENCERRADAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pORDEM NUMBER, pPRODUTO NUMBER, pRESULT OUT SYS_REFCURSOR) IS
  vDTINI VARCHAR2(50):= pDTINI;
  vDTFIM VARCHAR2(50):= pDTFIM;
  vPRODUTO NUMBER:= pPRODUTO;
 BEGIN
/* IF NVL(pORDEM,0) <> 0 THEN
   vDTINI:= '01/01/1000';
   vDTFIM:= '01/01/5000';
   vPRODUTO:= '';
 END IF;*/
    OPEN pRESULT FOR
 SELECT DISTINCT
         A.ORD_IN_CODIGO            AS "Ordem",
        (SELECT LISTAGG(MAQ_IN_CODIGO, ',' ) FROM PRO_PROG_ORDEM X  WHERE X.ORD_IN_CODIGO = A.ORD_IN_CODIGO) AS "Centro",
         P.PRO_IN_CODIGO            AS "Id Prod",
         NVL(P.PRO_ST_NARRATIVA, P.PRO_ST_DESCRICAO)          AS "Descrição",
         P.PRO_ST_ALTERNATIVO       AS "Alternativo",
         A.ORD_IN_PRIORIDADE        AS "Prioridade",
--         A.ORD_DT_ENCERRAMENTO_REAL AS "Dt Encerramento"
         NVL(A.ORD_DT_ENCERRAMENTO_REAL, TO_DATE('01/01/2000', 'DD/MM/YYYY')) AS "Dt Encerramento"
         ,A.ORD_RE_QTDE_ORDEM        AS "Qtde Ordem"
         ,(select nvl(sum(nvl(o.apo_re_quantidade,0)),0) from pro_apontaordem o
             where o.ord_tab_in_codigo = a.ord_tab_in_codigo
             and o.ord_seq_in_codigo = a.ord_seq_in_codigo
             and o.ord_in_codigo = a.ord_in_codigo
             and o.plf_in_sqoperacao = (
                           select max(l.plf_in_sqoperacao) from pro_apontaordem l
                           where l.ord_tab_in_codigo = a.ord_tab_in_codigo
                           and l.ord_seq_in_codigo = a.ord_seq_in_codigo
                           and l.ord_in_codigo = a.ord_in_codigo
                       )
             )                      AS "Qtde Apontada"
/*         ,PRODUTIVIDADE.POD_RE_QTDE_PREVISTA "Qtde Prevista"
--         ,PRODUTIVIDADE.APO_RE_QUANTIDADE
         ,PRODUTIVIDADE.TEMPO_HORAS_PREV     "Tempo Previso"
         ,PRODUTIVIDADE.TEMPO_HORAS_PROD     "Tempo Realizado"
         ,PRODUTIVIDADE.POD_RE_NUM_CICLO_PAD "Ciclo Padrão (s)"
         ,PRODUTIVIDADE.CICLO_PROD           "Ciclo Produtivo (s)"
         ,PRODUTIVIDADE.PRODUTIVIDADE        "Produtividade (%)"
*/
   FROM
         MEGA.PRO_ORDENS A,
         MEGA.EST_PRODUTOS P,
         -- RECUPERANDO RELAÇÃO DE PRODUTIVIDADE
         (
              SELECT
              E.ORD_IN_CODIGO,
             -- E.APO_DT_APONTAMENTO,
              SUM(E.POD_RE_QTDE_PREVISTA) POD_RE_QTDE_PREVISTA,
              SUM(E.APO_RE_QUANTIDADE) APO_RE_QUANTIDADE,
              MEGA.MAN_PCK_UTIL.F_CONVERTEHORAS(SUM(E.POD_RE_TEMPOTOTAL_PREVISTO)) TEMPO_HORAS_PREV,
              MEGA.MAN_PCK_UTIL.F_CONVERTEHORAS(SUM(E.APO_RE_TEMPOTOTAL)) TEMPO_HORAS_PROD,
              MAX(E.TMP_RE_CICLO_PREV) POD_RE_NUM_CICLO_PAD,
              /*SUM(E.POD_RE_NUM_CICLO_REAL),
              SUM(E.APO_RE_TEMPOTOTAL_HORAS_PROD)*/
              CASE WHEN SUM(E.POD_RE_NUM_CICLO_REAL) <> 0 THEN
                ROUND((SUM(E.APO_RE_TEMPOTOTAL_HORAS_PROD) / SUM(E.POD_RE_NUM_CICLO_REAL)) * 3600 ,2)
                ELSE  0
                END   CICLO_PROD,
                CASE WHEN SUM(E.APO_RE_TEMPOTOTAL_HORAS_PROD) <> 0 THEN
                     ROUND((SUM(E.POD_RE_TEMPOTOTAL_PREVISTO / 3600) / SUM(E.APO_RE_TEMPOTOTAL_HORAS_PROD)) * 100 ,2)
                     ELSE 0
               END  PRODUTIVIDADE
              FROM CCS_VW_APONTAMENTOS_APP_GRID E
              WHERE 0=0
              --AND E.POD_RE_NUM_CICLO_REAL <> 0
              --AND E.ORD_IN_CODIGO IN (2122113, 2122111)
           --   AND E.APO_DT_APONTAMENTO = '26/06/2023'
          /*    AND TO_DATE(TO_CHAR(E.APO_DT_APONTAMENTO, 'DD/MM/YYYY'), 'DD/MM/YYYY')
                  BETWEEN TO_DATE(vDTINI, 'DD/MM/YYYY')
                  AND TO_DATE(vDTFIM, 'DD/MM/YYYY')*/
              AND E.PLF_IN_SQOPERACAO = 20
              GROUP BY
              E.ORD_IN_CODIGO
            --  E.APO_DT_APONTAMENTO
         ) PRODUTIVIDADE
   WHERE 1=1
     AND A.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO
     AND A.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO
     AND A.PRO_IN_CODIGO     = P.PRO_IN_CODIGO
     AND
         A.ORD_ST_SITUACAO IN ('EN')
--     AND A.TPO_ST_CODIGO_TIPO = 'OP001'
--    AND TRUNC(A.ORD_DT_ENCERRAMENTO_REAL) BETWEEN pDTINI AND pDTFIM
     AND TRUNC(NVL(A.ORD_DT_ENCERRAMENTO_REAL, TO_DATE('01/01/2022', 'DD/MM/YYYY'))) BETWEEN vDTINI AND vDTFIM
     AND ( A.ORD_IN_CODIGO =  NVL(pORDEM, A.ORD_IN_CODIGO)
            OR  EXISTS (
               SELECT NULL FROM PRO_PROG_ORDEM X  WHERE X.ORD_IN_CODIGO = A.ORD_IN_CODIGO
               AND X.MAQ_IN_CODIGO = PORDEM
            )
     )
     AND (P.PRO_ST_DESCRICAO LIKE '%' || vPRODUTO || '%'
       OR P.PRO_ST_ALTERNATIVO LIKE '%' ||vPRODUTO || '%'
       OR TO_CHAR(P.PRO_IN_CODIGO) = vPRODUTO
     )
     AND A.ORD_IN_CODIGO = PRODUTIVIDADE.ORD_IN_CODIGO (+)
   --  AND A.ORD_IN_CODIGO      = 243895
   ORDER BY NVL(A.ORD_DT_ENCERRAMENTO_REAL, TO_DATE('01/01/2000', 'DD/MM/YYYY')) DESC;
   -- A.ORD_IN_PRIORIDADE, A.PRO_IN_CODIGO
  END;
/* 
  PROCEDURE P_GET_ORDENS_ABERTAS(pCENTRO NUMBER, pOPERACAO NUMBER, pORDEM NUMBER, pPRODUTO VARCHAR2, 
    pCOR VARCHAR2, -- alterado para numero do pedido
    pRESULT OUT SYS_REFCURSOR) IS
     vPEDIDO VARCHAR2(4000):= pCOR;
  BEGIN
    OPEN pRESULT FOR
    SELECT
     D.ORD_IN_CODIGO            AS "Ordem",
     NVL(D.PRO_ST_NARRATIVA, D.PRO_ST_DESCRICAO)         AS "Descrição",
     D.PRO_ST_ALTERNATIVO       AS "Alternativo",
     D.ORD_RE_QTDE_ORDEM        AS "Qtde",
     D.APO_RE_QUANTIDADE        AS "Qtde Apontada",
     D.ORD_RE_QTDE_ORDEM
     -
     D.APO_RE_QUANTIDADE        AS "Qtde Restante",
     D.APO_RE_QUANTIDADE_REF    AS "Qtde Refugo",
     D.PRO_IN_CODIGO            AS "Id Prod",
     D.ORD_IN_PRIORIDADE        AS "Prioridade",
     D.ord_dt_abertura_real     AS "Dt. Abertura",
     TRUNC(SYSDATE)
     - TRUNC(D.ord_dt_abertura_real) AS "Dias em aberto",
     -- PEDIDOS VINCULADOS
      (
         SELECT LISTAGG(DISTINCT O.PED_IN_CODIGO || '(' || O.ORI_RE_QUANTIDADE || ')', '/')
         FROM PRO_ORIGEM O
         WHERE O.ORD_IN_CODIGO = D.ORD_IN_CODIGO
         AND  O.PED_IN_CODIGO IS NOT NULL
      ) "Pedidos",
     -- D.INICIO_PROD "Início Prod",
    --  D.FIM_PROD "Fim Prod",
     -- A.OPD_ST_DESCRICAO "Operador",
      D.OPD_IN_CODIGO, 
     D.ORG_IN_CODIGO,
     D.ORD_IN_CODIGO,
     D.FIL_IN_CODIGO,
     D.ORD_SEQ_IN_CODIGO,
     D.PLF_IN_SQOPERACAO,
    -- CASE WHEN D.APO_RE_QUANTIDADE_ANT > D.APO_RE_QUANTIDADE THEN
     CASE WHEN D.POD_RE_QTDE_SALDO_APO > 0 THEN
       'V'
     ELSE
       ''
     END COR,
     D.OPR_BO_APT_INIFIM,
     D.POD_RE_QTDE_CICLO,
     D.PRO_ST_NARRATIVA
    FROM(
      SELECT DISTINCT
         A.ORD_IN_PRIORIDADE,
         A.ORD_RE_QTDE_ORDEM,
         NVL(
                (
                  SELECT
                  SUM(E.APO_RE_QUANTIDADE)
                  FROM PRO_APONTAORDEM E
                  WHERE E.ORD_IN_CODIGO   = A.ORD_IN_CODIGO
                  AND E.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
                --  AND E.ATI_IN_CODIGO     IN 10
                 \* AND E.MAQ_TAB_IN_CODIGO = PR.MAQ_TAB_IN_CODIGO
                  AND E.MAQ_PAD_IN_CODIGO = PR.MAQ_PAD_IN_CODIGO
                  AND E.MAQ_IN_CODIGO     = PR.MAQ_IN_CODIGO*\
                )
            ,0) APO_RE_QUANTIDADE,
          NVL(
                (
                  SELECT
                  SUM(E.APO_RE_QUANTIDADEREF)
                  FROM MEGA.PRO_APONTAORDEM E
                  WHERE E.ORD_IN_CODIGO   = A.ORD_IN_CODIGO
                  AND E.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
                --  AND E.ATI_IN_CODIGO     IN 10
                 \* AND E.MAQ_TAB_IN_CODIGO = PR.MAQ_TAB_IN_CODIGO
                  AND E.MAQ_PAD_IN_CODIGO = PR.MAQ_PAD_IN_CODIGO
                  AND E.MAQ_IN_CODIGO     = PR.MAQ_IN_CODIGO*\
                )
            ,0) APO_RE_QUANTIDADE_REF,
         NVL(
                (
                  SELECT
                  SUM(E.APO_RE_QUANTIDADE)
                  FROM PRO_APONTAORDEM E
                  WHERE E.ORD_IN_CODIGO   = A.ORD_IN_CODIGO
                  AND E.PLF_IN_SQOPERACAO =
                      (SELECT NVL(MAX(PG.PLF_IN_SQOPERACAO),0)
                        FROM PRO_PROG_ORDEM PG
                        WHERE PG.ORD_IN_CODIGO = A.ORD_IN_CODIGO
                        AND PG.PLF_IN_SQOPERACAO < PR.PLF_IN_SQOPERACAO
                      )
                --  AND E.ATI_IN_CODIGO     = 10
                 \* AND E.MAQ_TAB_IN_CODIGO = PR.MAQ_TAB_IN_CODIGO
                  AND E.MAQ_PAD_IN_CODIGO = PR.MAQ_PAD_IN_CODIGO
                  AND E.MAQ_IN_CODIGO     = PR.MAQ_IN_CODIGO*\
                )
            ,0) APO_RE_QUANTIDADE_ANT,
         P.PRO_ST_ALTERNATIVO,
         P.PRO_ST_DESCRICAO,
         P.PRO_ST_NARRATIVA,
         A.PRO_IN_CODIGO,
         A.ORG_IN_CODIGO,
         A.ORD_IN_CODIGO,
         A.FIL_IN_CODIGO,
         A.ORD_SEQ_IN_CODIGO,
         PR.PLF_IN_SQOPERACAO,
         A.ORD_DT_ABERTURA_REAL,
       -- RECUPERA QUANTIDADE PARA KIT
      \* 0 QTDE_KIT,
       (
        SELECT TO_CHAR(MAX(APT.APO_DT_APONTAMENTO), 'DD/MM/YYYY HH24:MI:SS') 
        FROM PRO_APONTAORDEM APT
        WHERE 0=0
         AND PR.ORG_TAB_IN_CODIGO  = APT.ORG_TAB_IN_CODIGO
         AND PR.ORG_PAD_IN_CODIGO  = APT.ORG_PAD_IN_CODIGO
         AND PR.ORG_IN_CODIGO      = APT.ORG_IN_CODIGO
         AND PR.ORG_TAU_ST_CODIGO  = APT.ORG_TAU_ST_CODIGO
         AND PR.ORD_TAB_IN_CODIGO  = APT.ORD_TAB_IN_CODIGO
         AND PR.ORD_SEQ_IN_CODIGO  = APT.ORD_SEQ_IN_CODIGO
         AND PR.ORD_IN_CODIGO      = APT.ORD_IN_CODIGO
         and APT.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
         AND APT.ATI_IN_CODIGO     = 1
      ) INICIO_PROD,
     (
        SELECT TO_CHAR(MIN(APT.APO_DT_APONTAMENTO), 'DD/MM/YYYY HH24:MI:SS') 
        FROM PRO_APONTAORDEM APT
        WHERE 0=0
         AND PR.ORG_TAB_IN_CODIGO  = APT.ORG_TAB_IN_CODIGO
         AND PR.ORG_PAD_IN_CODIGO  = APT.ORG_PAD_IN_CODIGO
         AND PR.ORG_IN_CODIGO      = APT.ORG_IN_CODIGO
         AND PR.ORG_TAU_ST_CODIGO  = APT.ORG_TAU_ST_CODIGO
         AND PR.ORD_TAB_IN_CODIGO  = APT.ORD_TAB_IN_CODIGO
         AND PR.ORD_SEQ_IN_CODIGO  = APT.ORD_SEQ_IN_CODIGO
         AND PR.ORD_IN_CODIGO      = APT.ORD_IN_CODIGO
         and APT.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
         AND APT.ATI_IN_CODIGO = 108
         AND APT.APO_IN_SEQUENCIA > 
         (
             SELECT MAX(INI.APO_IN_SEQUENCIA)
             FROM PRO_APONTAORDEM INI
             WHERE 0=0
             AND INI.ORG_TAB_IN_CODIGO  = PR.ORG_TAB_IN_CODIGO
             AND INI.ORG_PAD_IN_CODIGO  = PR.ORG_PAD_IN_CODIGO
             AND INI.ORG_IN_CODIGO      = PR.ORG_IN_CODIGO    
             AND INI.ORG_TAU_ST_CODIGO  = PR.ORG_TAU_ST_CODIGO
             AND INI.ORD_TAB_IN_CODIGO  = PR.ORD_TAB_IN_CODIGO
             AND INI.ORD_SEQ_IN_CODIGO  = PR.ORD_SEQ_IN_CODIGO
             AND INI.ORD_IN_CODIGO      = PR.ORD_IN_CODIGO    
             and INI.PLF_IN_SQOPERACAO  = PR.PLF_IN_SQOPERACAO
             AND INI.ATI_IN_CODIGO      = 107
         )
      ) FIM_PROD,
      (
         SELECT APT.OPD_IN_CODIGO FROM (
            SELECT APT.OPD_IN_CODIGO,
                   (
                     SELECT MIN(FIM.APO_DT_APONTAMENTO)
                     FROM PRO_APONTAORDEM FIM
                     WHERE 0=0
                     AND APT.ORG_TAB_IN_CODIGO  = FIM.ORG_TAB_IN_CODIGO
                     AND APT.ORG_PAD_IN_CODIGO  = FIM.ORG_PAD_IN_CODIGO
                     AND APT.ORG_IN_CODIGO      = FIM.ORG_IN_CODIGO    
                     AND APT.ORG_TAU_ST_CODIGO  = FIM.ORG_TAU_ST_CODIGO
                     AND APT.ORD_TAB_IN_CODIGO  = FIM.ORD_TAB_IN_CODIGO
                     AND APT.ORD_SEQ_IN_CODIGO  = FIM.ORD_SEQ_IN_CODIGO
                     AND APT.ORD_IN_CODIGO      = FIM.ORD_IN_CODIGO    
                     and APT.PLF_IN_SQOPERACAO  = FIM.PLF_IN_SQOPERACAO
                     AND FIM.APO_DT_APONTAMENTO >= APT.APO_DT_APONTAMENTO
                     AND FIM.ATI_IN_CODIGO = 108
                   ) FIM
            FROM PRO_APONTAORDEM APT
            WHERE 0=0
             AND PR.ORG_TAB_IN_CODIGO  = APT.ORG_TAB_IN_CODIGO
             AND PR.ORG_PAD_IN_CODIGO  = APT.ORG_PAD_IN_CODIGO
             AND PR.ORG_IN_CODIGO      = APT.ORG_IN_CODIGO
             AND PR.ORG_TAU_ST_CODIGO  = APT.ORG_TAU_ST_CODIGO
             AND PR.ORD_TAB_IN_CODIGO  = APT.ORD_TAB_IN_CODIGO
             AND PR.ORD_SEQ_IN_CODIGO  = APT.ORD_SEQ_IN_CODIGO
             AND PR.ORD_IN_CODIGO      = APT.ORD_IN_CODIGO
             and APT.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
             AND APT.ATI_IN_CODIGO     = 107
             ORDER BY APT.APO_IN_SEQUENCIA DESC
         ) APT WHERE APT.FIM IS NULL AND ROWNUM = 1
      ) OPD_IN_CODIGO*\
      0 AS OPD_IN_CODIGO,
      V.OPR_BO_APT_INIFIM,
      V.POD_RE_QTDE_SALDO_APO,
      V.OPR_BO_CONTROLASALDO,
      V.POD_RE_QTDE_CICLO,
      V.POD_IN_PRIORIDADE_CRP
    FROM MEGA.PRO_ORDENS                  A,
         MEGA.PRO_PROG_ORDEM              PR,
         MEGA.EST_PRODUTOS                P,
         MEGA.CCS_VW_SALDO_PROG_ORDEM_APO V
   WHERE 1=1
     AND A.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO
     AND A.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO
     AND A.PRO_IN_CODIGO     = P.PRO_IN_CODIGO
     AND A.ORD_ST_SITUACAO   = 'AB'
     --AND A.TPO_ST_CODIGO_TIPO = 'OP001'
     AND A.ORG_TAB_IN_CODIGO  =  PR.ORG_TAB_IN_CODIGO
     AND A.ORG_PAD_IN_CODIGO  =  PR.ORG_PAD_IN_CODIGO
     AND A.ORG_IN_CODIGO      =  PR.ORG_IN_CODIGO
     AND A.ORG_TAU_ST_CODIGO  =  PR.ORG_TAU_ST_CODIGO
     AND A.ORD_TAB_IN_CODIGO  =  PR.ORD_TAB_IN_CODIGO
     AND A.ORD_SEQ_IN_CODIGO  =  PR.ORD_SEQ_IN_CODIGO
     AND A.ORD_IN_CODIGO      =  PR.ORD_IN_CODIGO
     AND PR.ORG_TAB_IN_CODIGO  = V.ORG_TAB_IN_CODIGO
     AND PR.ORG_PAD_IN_CODIGO  = V.ORG_PAD_IN_CODIGO
     AND PR.ORG_IN_CODIGO      = V.ORG_IN_CODIGO
     AND PR.ORG_TAU_ST_CODIGO  = V.ORG_TAU_ST_CODIGO
     AND PR.ORD_TAB_IN_CODIGO  = V.ORD_TAB_IN_CODIGO
     AND PR.ORD_SEQ_IN_CODIGO  = V.ORD_SEQ_IN_CODIGO
     AND PR.ORD_IN_CODIGO      = V.ORD_IN_CODIGO
     AND PR.PLF_IN_SQOPERACAO  = V.PLF_IN_SQOPERACAO
     AND PR.MAQ_TAB_IN_CODIGO = 207
     AND PR.MAQ_PAD_IN_CODIGO = 1
     AND PR.MAQ_IN_CODIGO = pCENTRO
     AND PR.OPR_IN_CODIGO = pOPERACAO
     AND PR.POD_ST_SITUACAO NOT IN ('EN')
     AND A.ORD_IN_CODIGO = NVL(pORDEM, A.ORD_IN_CODIGO)
     AND (P.PRO_ST_DESCRICAO LIKE '%' || pPRODUTO || '%'
       OR P.PRO_ST_ALTERNATIVO LIKE '%' ||pPRODUTO || '%'
       OR TO_CHAR(P.PRO_IN_CODIGO) = pPRODUTO
     )
    -- FILTRO DO PEDIDO
    AND (vPEDIDO IS NULL 
         OR EXISTS(
                   SELECT NULL FROM MEGA.PRO_ORIGEM ORI 
                   WHERE ORI.PED_IN_CODIGO = TO_NUMBER(vPEDIDO)
                     AND ORI.ORG_TAB_IN_CODIGO      =  A.ORG_TAB_IN_CODIGO    
                     AND ORI.ORG_PAD_IN_CODIGO      =  A.ORG_PAD_IN_CODIGO    
                     AND ORI.ORG_IN_CODIGO          =  A.ORG_IN_CODIGO        
                     AND ORI.ORG_TAU_ST_CODIGO      =  A.ORG_TAU_ST_CODIGO    
                     AND ORI.ORD_TAB_IN_CODIGO      =  A.ORD_TAB_IN_CODIGO
                     AND ORI.ORD_SEQ_IN_CODIGO      =  A.ORD_SEQ_IN_CODIGO
                     AND ORI.ORD_IN_CODIGO          =  A.ORD_IN_CODIGO   
                  )
        )
   ORDER BY  V.POD_IN_PRIORIDADE_CRP, A.ORD_IN_PRIORIDADE, A.ORD_IN_CODIGO, A.PRO_IN_CODIGO
   -- AVALIAR ORDENACAO
   ) D
   WHERE 0=0
   --AND D.APO_RE_QUANTIDADE_ANT > D.APO_RE_QUANTIDADE   
   ;
  END;
*/
-- =============================================================================
-- VERSAO MODIFICADA DE P_GET_ORDENS_ABERTAS
-- Novos campos: "Cliente" e "Cor Produto"
-- Ambos como subquery no SELECT externo (garante 1 valor por linha)
-- =============================================================================
  /*--------------------------------------------------------------------------
    [2026-09-03 - RONALDO FAJAN] Rotina interna da grid de Ordens Abertas.
    pMOSTRA_CUMPRIDAS = 'N' (padrao) devolve so o que ainda tem trabalho na
    operacao; 'S' devolve tambem as operacoes ja cumpridas, para o operador
    poder encerra-las (F3) sem que elas fiquem poluindo a tela o tempo todo.
    Nao virou parametro da P_GET_ORDENS_ABERTAS porque o webservice monta a
    chamada POR POSICAO, com o cursor no fim: um parametro novo (mesmo com
    DEFAULT) quebraria os executaveis ja instalados. Por isso as duas cascas
    abaixo, ambas com a assinatura original de 5 parametros + cursor.
  --------------------------------------------------------------------------*/
  PROCEDURE P_GET_ORDENS_ABERTAS_INT(pCENTRO NUMBER, pOPERACAO NUMBER, pORDEM NUMBER, pPRODUTO VARCHAR2,
    pCOR VARCHAR2, -- alterado para numero do pedido
    pMOSTRA_CUMPRIDAS VARCHAR2,
    pRESULT OUT SYS_REFCURSOR) IS
     vPEDIDO VARCHAR2(4000):= pCOR;
  BEGIN
    OPEN pRESULT FOR
    SELECT
     --[2026-09-03 - RONALDO FAJAN] Situacao da ordem pelo tempo em aberto:
     --  ate 1 dia = EM DIA, acima de 1 dia = ATRASADA (pintado na grid do app).
     CASE
       WHEN TRUNC(SYSDATE) - TRUNC(D.ORD_DT_ABERTURA_REAL) > 1 THEN 'ATRASADA'
       ELSE 'EM DIA'
     END                        AS "Situação",
     D.ORD_IN_CODIGO            AS "Ordem",
     NVL(D.PRO_ST_NARRATIVA, D.PRO_ST_DESCRICAO)         AS "Descrição",
     D.PRO_ST_ALTERNATIVO       AS "Alternativo",
     D.ORD_RE_QTDE_ORDEM        AS "Qtde",
     D.APO_RE_QUANTIDADE        AS "Qtde Apontada",
     /* [2026-09-16 - RONALDO FAJAN] Refugo na grid.
        "Qtde Refugada" fica ao lado da apontada, e "Apontado + Refugado" e o valor
        que decide se a ordem encerra na ultima operacao - a mesma conta que
        CCS_F_SALDO_ORD_OP_APO ja faz no saldo (POD_RE_QTDEREAL + POD_RE_QTDEREFUGADA).
        Por isso "Qtde Restante" e os ciclos restantes passam a descontar os dois:
        antes a tela mostrava saldo que o banco ja nao deixava apontar. */
     NVL(D.APO_RE_QUANTIDADE_REF,0)                                   AS "Qtde Refugada",
     NVL(D.APO_RE_QUANTIDADE,0) + NVL(D.APO_RE_QUANTIDADE_REF,0)      AS "Apontado + Refugado",
     D.ORD_RE_QTDE_ORDEM
     -
     (NVL(D.APO_RE_QUANTIDADE,0) + NVL(D.APO_RE_QUANTIDADE_REF,0))    AS "Qtde Restante",
     -- [2026-06-26 - RONALDO FAJAN] Ciclos derivados das pecas-por-ciclo (POD_RE_QTDE_CICLO = TMP_RE_FATOREXEC).
     -- Retorna NULL quando o CT nao controla ciclo (MAQ_BO_CICLOS='N' => POD_RE_QTDE_CICLO=0).
     ROUND(D.ORD_RE_QTDE_ORDEM / NULLIF(D.POD_RE_QTDE_CICLO,0), 2)                          AS "Ciclos Totais",
     ROUND(D.APO_RE_QUANTIDADE / NULLIF(D.POD_RE_QTDE_CICLO,0), 2)                          AS "Ciclos Apontados",
     ROUND((D.ORD_RE_QTDE_ORDEM - (NVL(D.APO_RE_QUANTIDADE,0) + NVL(D.APO_RE_QUANTIDADE_REF,0)))
           / NULLIF(D.POD_RE_QTDE_CICLO,0), 2)                                              AS "Ciclos Restantes",
     D.PRO_IN_CODIGO            AS "Id Prod",
     D.ORD_IN_PRIORIDADE        AS "Prioridade",
     --[2026-10-16 - RONALDO FAJAN] ORDEM PAI (PRINCIPAL) DA ORDEM FILHA, PARA A INJECAO CONFERIR
     --A QUAL ACABADO O INJETADO PERTENCE ANTES DE APONTAR. VAZIO QUANDO A ORDEM E A PROPRIA PRINCIPAL.
     (SELECT CASE
               WHEN OCE.ORD_IN_CODIGO_PRINC > 0 AND OCE.ORD_IN_CODIGO_PRINC <> D.ORD_IN_CODIGO
               THEN OCE.ORD_IN_CODIGO_PRINC
             END
        FROM MEGA.PRO_ORDENSCMPESP OCE
       WHERE OCE.ORG_TAB_IN_CODIGO = 53
         AND OCE.ORG_PAD_IN_CODIGO = 1
         AND OCE.ORG_IN_CODIGO     = D.ORG_IN_CODIGO
         AND OCE.ORG_TAU_ST_CODIGO = 'G'
         AND OCE.ORD_TAB_IN_CODIGO = 218
         AND OCE.ORD_SEQ_IN_CODIGO = D.ORD_SEQ_IN_CODIGO
         AND OCE.ORD_IN_CODIGO     = D.ORD_IN_CODIGO) AS "Ordem Pai",
     D.ord_dt_abertura_real     AS "Dt. Abertura",
     TRUNC(SYSDATE)
     - TRUNC(D.ord_dt_abertura_real) AS "Dias em aberto",
     -- PEDIDOS VINCULADOS
      (
         SELECT LISTAGG(DISTINCT O.PED_IN_CODIGO || '(' || O.ORI_RE_QUANTIDADE || ')', '/')
         FROM PRO_ORIGEM O
         WHERE O.ORD_IN_CODIGO = D.ORD_IN_CODIGO
         AND  O.PED_IN_CODIGO IS NOT NULL
      ) "Pedidos",
     -- NOVO: NOME DO CLIENTE (primeiro pedido vinculado)
     (SELECT SUBSTR(AGN.AGN_ST_FANTASIA, 1, 40)
        FROM MEGA.PRO_ORIGEM O, MEGA.GLO_AGENTES AGN
       WHERE O.ORD_IN_CODIGO      = D.ORD_IN_CODIGO
         AND O.AGN_TAB_IN_CODIGO  = AGN.AGN_TAB_IN_CODIGO
         AND O.AGN_PAD_IN_CODIGO  = AGN.AGN_PAD_IN_CODIGO
         AND O.AGN_IN_CODIGO      = AGN.AGN_IN_CODIGO
         AND O.PED_IN_CODIGO IS NOT NULL
         AND ROWNUM = 1
     ) AS "Cliente",
     -- NOVO: COR / ACABAMENTO DO PRODUTO (primeira cor encontrada)
     -- [2026-06-26 - RONALDO FAJAN] Para injetado/semi-acabado (sem cor no proprio produto),
     -- busca a cor na ORDEM PRINCIPAL (pai) via PRO_ORDENSCMPESP.ORD_IN_CODIGO_PRINC.
     COALESCE(
       (SELECT ACA.PRO_ST_DESCRICAO
          FROM MEGA.EST_PRODUTOSCMPESP PCE,
               MEGA.EST_PRODUTOS       ACA
         WHERE PCE.PRO_TAB_IN_CODIGO = D.PRO_TAB_IN_CODIGO
           AND PCE.PRO_PAD_IN_CODIGO = D.PRO_PAD_IN_CODIGO
           AND PCE.PRO_IN_CODIGO     = D.PRO_IN_CODIGO
           AND PCE.PRO_TAB_IN_CODIGO = ACA.PRO_TAB_IN_CODIGO
           AND PCE.PRO_PAD_IN_CODIGO = ACA.PRO_PAD_IN_CODIGO
           AND PCE.CFG_IN_ACABAMENTO = ACA.PRO_IN_CODIGO
           AND ROWNUM = 1
       ),
       (SELECT ACA.PRO_ST_DESCRICAO
          FROM MEGA.PRO_ORDENSCMPESP   OCE,
               MEGA.PRO_ORDENS         OP,
               MEGA.EST_PRODUTOSCMPESP PCE,
               MEGA.EST_PRODUTOS       ACA
         WHERE OCE.ORG_TAB_IN_CODIGO   = 53
           AND OCE.ORG_PAD_IN_CODIGO   = 1
           AND OCE.ORG_IN_CODIGO       = D.ORG_IN_CODIGO
           AND OCE.ORG_TAU_ST_CODIGO   = 'G'
           AND OCE.ORD_TAB_IN_CODIGO   = 218
           AND OCE.ORD_SEQ_IN_CODIGO   = D.ORD_SEQ_IN_CODIGO
           AND OCE.ORD_IN_CODIGO       = D.ORD_IN_CODIGO
           AND OCE.ORD_IN_CODIGO_PRINC > 0
           AND OCE.ORD_IN_CODIGO_PRINC <> D.ORD_IN_CODIGO
           AND OP.ORG_TAB_IN_CODIGO    = OCE.ORG_TAB_IN_CODIGO
           AND OP.ORG_PAD_IN_CODIGO    = OCE.ORG_PAD_IN_CODIGO
           AND OP.ORG_IN_CODIGO        = OCE.ORG_IN_CODIGO
           AND OP.ORG_TAU_ST_CODIGO    = OCE.ORG_TAU_ST_CODIGO
           AND OP.ORD_TAB_IN_CODIGO    = OCE.ORD_TAB_IN_CODIGO
           AND OP.ORD_SEQ_IN_CODIGO    = OCE.ORD_SEQ_IN_CODIGO
           AND OP.ORD_IN_CODIGO        = OCE.ORD_IN_CODIGO_PRINC
           AND PCE.PRO_TAB_IN_CODIGO   = OP.PRO_TAB_IN_CODIGO
           AND PCE.PRO_PAD_IN_CODIGO   = OP.PRO_PAD_IN_CODIGO
           AND PCE.PRO_IN_CODIGO       = OP.PRO_IN_CODIGO
           AND PCE.PRO_TAB_IN_CODIGO   = ACA.PRO_TAB_IN_CODIGO
           AND PCE.PRO_PAD_IN_CODIGO   = ACA.PRO_PAD_IN_CODIGO
           AND PCE.CFG_IN_ACABAMENTO   = ACA.PRO_IN_CODIGO
           AND ROWNUM = 1
       )
     ) AS "Cor Produto",
     -- D.INICIO_PROD "Início Prod",
    --  D.FIM_PROD "Fim Prod",
     -- A.OPD_ST_DESCRICAO "Operador",
      D.OPD_IN_CODIGO,
     D.ORG_IN_CODIGO,
     D.ORD_IN_CODIGO,
     D.FIL_IN_CODIGO,
     D.ORD_SEQ_IN_CODIGO,
     D.PLF_IN_SQOPERACAO,
    -- CASE WHEN D.APO_RE_QUANTIDADE_ANT > D.APO_RE_QUANTIDADE THEN
     CASE WHEN D.POD_RE_QTDE_SALDO_APO > 0 THEN
       'V'
     ELSE
       ''
     END COR,
     D.OPR_BO_APT_INIFIM,
     D.POD_RE_QTDE_CICLO,
     D.PRO_ST_NARRATIVA,
     --[2026-09-03 - RONALDO FAJAN] 'S' = operacao ja cumprida neste centro de trabalho
     --[2026-11-17 - RONALDO FAJAN] Desconta o refugo das operacoes anteriores (POD_REF_ANT):
     --o que foi refugado antes nao chega mais aqui. Mesma regra da CCS_F_APT_OPER_CONCLUIDA,
     --que a V2 usa para barrar apontamento em operacao concluida.
     CASE
       WHEN (D.POD_NECESSARIA - D.POD_REF_ANT - (D.POD_REAL + D.POD_REFUGADA)) > 0 THEN 'N'
       ELSE 'S'
     END CUMPRIDA
    FROM(
      SELECT DISTINCT
         --[2026-09-03 - RONALDO FAJAN] Quantidades da PROGRAMACAO da operacao, usadas
         --para saber se a operacao ja foi cumprida neste centro de trabalho.
         NVL(PR.POD_RE_QTDENECESSARIA,0) POD_NECESSARIA,
         NVL(PR.POD_RE_QTDEREAL,0)       POD_REAL,
         NVL(PR.POD_RE_QTDEREFUGADA,0)   POD_REFUGADA,
         --[2026-11-17 - RONALDO FAJAN] Refugo das operacoes ANTERIORES com controle de saldo
         NVL((SELECT SUM(NVL(PG.POD_RE_QTDEREFUGADA,0))
                FROM MEGA.PRO_PROG_ORDEM PG, MEGA.PRO_OPERACOESCMPESP OCG
               WHERE PG.ORG_IN_CODIGO     = PR.ORG_IN_CODIGO
                 AND PG.FIL_IN_CODIGO     = PR.FIL_IN_CODIGO
                 AND PG.ORD_SEQ_IN_CODIGO = PR.ORD_SEQ_IN_CODIGO
                 AND PG.ORD_IN_CODIGO     = PR.ORD_IN_CODIGO
                 AND PG.PLF_IN_SQOPERACAO < PR.PLF_IN_SQOPERACAO
                 AND PG.TMP_CH_APONTA     = 'S'
                 AND OCG.OPR_TAB_IN_CODIGO = PG.OPR_TAB_IN_CODIGO
                 AND OCG.OPR_PAD_IN_CODIGO = PG.OPR_PAD_IN_CODIGO
                 AND OCG.OPR_IN_CODIGO     = PG.OPR_IN_CODIGO
                 AND OCG.OPR_BO_CONTROLASALDO = 'S'),0) POD_REF_ANT,
         A.ORD_IN_PRIORIDADE,
         A.ORD_RE_QTDE_ORDEM,
         NVL(
                (
                  SELECT
                  SUM(E.APO_RE_QUANTIDADE)
                  FROM PRO_APONTAORDEM E
                  WHERE E.ORD_IN_CODIGO   = A.ORD_IN_CODIGO
                  AND E.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
                --  AND E.ATI_IN_CODIGO     IN 10
                 /* AND E.MAQ_TAB_IN_CODIGO = PR.MAQ_TAB_IN_CODIGO
                  AND E.MAQ_PAD_IN_CODIGO = PR.MAQ_PAD_IN_CODIGO
                  AND E.MAQ_IN_CODIGO     = PR.MAQ_IN_CODIGO*/
                )
            ,0) APO_RE_QUANTIDADE,
          NVL(
                (
                  SELECT
                  SUM(E.APO_RE_QUANTIDADEREF)
                  FROM MEGA.PRO_APONTAORDEM E
                  WHERE E.ORD_IN_CODIGO   = A.ORD_IN_CODIGO
                  AND E.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
                --  AND E.ATI_IN_CODIGO     IN 10
                 /* AND E.MAQ_TAB_IN_CODIGO = PR.MAQ_TAB_IN_CODIGO
                  AND E.MAQ_PAD_IN_CODIGO = PR.MAQ_PAD_IN_CODIGO
                  AND E.MAQ_IN_CODIGO     = PR.MAQ_IN_CODIGO*/
                )
            ,0) APO_RE_QUANTIDADE_REF,
         NVL(
                (
                  SELECT
                  SUM(E.APO_RE_QUANTIDADE)
                  FROM PRO_APONTAORDEM E
                  WHERE E.ORD_IN_CODIGO   = A.ORD_IN_CODIGO
                  AND E.PLF_IN_SQOPERACAO =
                      (SELECT NVL(MAX(PG.PLF_IN_SQOPERACAO),0)
                        FROM PRO_PROG_ORDEM PG
                        WHERE PG.ORD_IN_CODIGO = A.ORD_IN_CODIGO
                        AND PG.PLF_IN_SQOPERACAO < PR.PLF_IN_SQOPERACAO
                      )
                --  AND E.ATI_IN_CODIGO     = 10
                 /* AND E.MAQ_TAB_IN_CODIGO = PR.MAQ_TAB_IN_CODIGO
                  AND E.MAQ_PAD_IN_CODIGO = PR.MAQ_PAD_IN_CODIGO
                  AND E.MAQ_IN_CODIGO     = PR.MAQ_IN_CODIGO*/
                )
            ,0) APO_RE_QUANTIDADE_ANT,
         P.PRO_ST_ALTERNATIVO,
         P.PRO_ST_DESCRICAO,
         P.PRO_ST_NARRATIVA,
         A.PRO_IN_CODIGO,
         A.ORG_IN_CODIGO,
         A.ORD_IN_CODIGO,
         A.FIL_IN_CODIGO,
         A.ORD_SEQ_IN_CODIGO,
         PR.PLF_IN_SQOPERACAO,
         A.ORD_DT_ABERTURA_REAL,
         -- NOVO: chaves do produto para subquery da cor no SELECT externo
         P.PRO_TAB_IN_CODIGO,
         P.PRO_PAD_IN_CODIGO,
       -- RECUPERA QUANTIDADE PARA KIT
      /* 0 QTDE_KIT,
       (
        SELECT TO_CHAR(MAX(APT.APO_DT_APONTAMENTO), 'DD/MM/YYYY HH24:MI:SS')
        FROM PRO_APONTAORDEM APT
        WHERE 0=0
         AND PR.ORG_TAB_IN_CODIGO  = APT.ORG_TAB_IN_CODIGO
         AND PR.ORG_PAD_IN_CODIGO  = APT.ORG_PAD_IN_CODIGO
         AND PR.ORG_IN_CODIGO      = APT.ORG_IN_CODIGO
         AND PR.ORG_TAU_ST_CODIGO  = APT.ORG_TAU_ST_CODIGO
         AND PR.ORD_TAB_IN_CODIGO  = APT.ORD_TAB_IN_CODIGO
         AND PR.ORD_SEQ_IN_CODIGO  = APT.ORD_SEQ_IN_CODIGO
         AND PR.ORD_IN_CODIGO      = APT.ORD_IN_CODIGO
         and APT.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
         AND APT.ATI_IN_CODIGO     = 1
      ) INICIO_PROD,
     (
        SELECT TO_CHAR(MIN(APT.APO_DT_APONTAMENTO), 'DD/MM/YYYY HH24:MI:SS')
        FROM PRO_APONTAORDEM APT
        WHERE 0=0
         AND PR.ORG_TAB_IN_CODIGO  = APT.ORG_TAB_IN_CODIGO
         AND PR.ORG_PAD_IN_CODIGO  = APT.ORG_PAD_IN_CODIGO
         AND PR.ORG_IN_CODIGO      = APT.ORG_IN_CODIGO
         AND PR.ORG_TAU_ST_CODIGO  = APT.ORG_TAU_ST_CODIGO
         AND PR.ORD_TAB_IN_CODIGO  = APT.ORD_TAB_IN_CODIGO
         AND PR.ORD_SEQ_IN_CODIGO  = APT.ORD_SEQ_IN_CODIGO
         AND PR.ORD_IN_CODIGO      = APT.ORD_IN_CODIGO
         and APT.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
         AND APT.ATI_IN_CODIGO = 108
         AND APT.APO_IN_SEQUENCIA >
         (
             SELECT MAX(INI.APO_IN_SEQUENCIA)
             FROM PRO_APONTAORDEM INI
             WHERE 0=0
             AND INI.ORG_TAB_IN_CODIGO  = PR.ORG_TAB_IN_CODIGO
             AND INI.ORG_PAD_IN_CODIGO  = PR.ORG_PAD_IN_CODIGO
             AND INI.ORG_IN_CODIGO      = PR.ORG_IN_CODIGO
             AND INI.ORG_TAU_ST_CODIGO  = PR.ORG_TAU_ST_CODIGO
             AND INI.ORD_TAB_IN_CODIGO  = PR.ORD_TAB_IN_CODIGO
             AND INI.ORD_SEQ_IN_CODIGO  = PR.ORD_SEQ_IN_CODIGO
             AND INI.ORD_IN_CODIGO      = PR.ORD_IN_CODIGO
             and INI.PLF_IN_SQOPERACAO  = PR.PLF_IN_SQOPERACAO
             AND INI.ATI_IN_CODIGO      = 107
         )
      ) FIM_PROD,
      (
         SELECT APT.OPD_IN_CODIGO FROM (
            SELECT APT.OPD_IN_CODIGO,
                   (
                     SELECT MIN(FIM.APO_DT_APONTAMENTO)
                     FROM PRO_APONTAORDEM FIM
                     WHERE 0=0
                     AND APT.ORG_TAB_IN_CODIGO  = FIM.ORG_TAB_IN_CODIGO
                     AND APT.ORG_PAD_IN_CODIGO  = FIM.ORG_PAD_IN_CODIGO
                     AND APT.ORG_IN_CODIGO      = FIM.ORG_IN_CODIGO
                     AND APT.ORG_TAU_ST_CODIGO  = FIM.ORG_TAU_ST_CODIGO
                     AND APT.ORD_TAB_IN_CODIGO  = FIM.ORD_TAB_IN_CODIGO
                     AND APT.ORD_SEQ_IN_CODIGO  = FIM.ORD_SEQ_IN_CODIGO
                     AND APT.ORD_IN_CODIGO      = FIM.ORD_IN_CODIGO
                     and APT.PLF_IN_SQOPERACAO  = FIM.PLF_IN_SQOPERACAO
                     AND FIM.APO_DT_APONTAMENTO >= APT.APO_DT_APONTAMENTO
                     AND FIM.ATI_IN_CODIGO = 108
                   ) FIM
            FROM PRO_APONTAORDEM APT
            WHERE 0=0
             AND PR.ORG_TAB_IN_CODIGO  = APT.ORG_TAB_IN_CODIGO
             AND PR.ORG_PAD_IN_CODIGO  = APT.ORG_PAD_IN_CODIGO
             AND PR.ORG_IN_CODIGO      = APT.ORG_IN_CODIGO
             AND PR.ORG_TAU_ST_CODIGO  = APT.ORG_TAU_ST_CODIGO
             AND PR.ORD_TAB_IN_CODIGO  = APT.ORD_TAB_IN_CODIGO
             AND PR.ORD_SEQ_IN_CODIGO  = APT.ORD_SEQ_IN_CODIGO
             AND PR.ORD_IN_CODIGO      = APT.ORD_IN_CODIGO
             and APT.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
             AND APT.ATI_IN_CODIGO     = 107
             ORDER BY APT.APO_IN_SEQUENCIA DESC
         ) APT WHERE APT.FIM IS NULL AND ROWNUM = 1
      ) OPD_IN_CODIGO*/
      0 AS OPD_IN_CODIGO,
      V.OPR_BO_APT_INIFIM,
      V.POD_RE_QTDE_SALDO_APO,
      V.OPR_BO_CONTROLASALDO,
      V.POD_RE_QTDE_CICLO,
      V.POD_IN_PRIORIDADE_CRP
    FROM MEGA.PRO_ORDENS                  A,
         MEGA.PRO_PROG_ORDEM              PR,
         MEGA.EST_PRODUTOS                P,
         MEGA.CCS_VW_SALDO_PROG_ORDEM_APO V
   WHERE 1=1
     AND A.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO
     AND A.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO
     AND A.PRO_IN_CODIGO     = P.PRO_IN_CODIGO
     AND A.ORD_ST_SITUACAO   = 'AB'
     --AND A.TPO_ST_CODIGO_TIPO = 'OP001'
     AND A.ORG_TAB_IN_CODIGO  =  PR.ORG_TAB_IN_CODIGO
     AND A.ORG_PAD_IN_CODIGO  =  PR.ORG_PAD_IN_CODIGO
     AND A.ORG_IN_CODIGO      =  PR.ORG_IN_CODIGO
     AND A.ORG_TAU_ST_CODIGO  =  PR.ORG_TAU_ST_CODIGO
     AND A.ORD_TAB_IN_CODIGO  =  PR.ORD_TAB_IN_CODIGO
     AND A.ORD_SEQ_IN_CODIGO  =  PR.ORD_SEQ_IN_CODIGO
     AND A.ORD_IN_CODIGO      =  PR.ORD_IN_CODIGO
     AND PR.ORG_TAB_IN_CODIGO  = V.ORG_TAB_IN_CODIGO
     AND PR.ORG_PAD_IN_CODIGO  = V.ORG_PAD_IN_CODIGO
     AND PR.ORG_IN_CODIGO      = V.ORG_IN_CODIGO
     AND PR.ORG_TAU_ST_CODIGO  = V.ORG_TAU_ST_CODIGO
     AND PR.ORD_TAB_IN_CODIGO  = V.ORD_TAB_IN_CODIGO
     AND PR.ORD_SEQ_IN_CODIGO  = V.ORD_SEQ_IN_CODIGO
     AND PR.ORD_IN_CODIGO      = V.ORD_IN_CODIGO
     AND PR.PLF_IN_SQOPERACAO  = V.PLF_IN_SQOPERACAO
     AND PR.MAQ_TAB_IN_CODIGO = 207
     AND PR.MAQ_PAD_IN_CODIGO = 1
     AND PR.MAQ_IN_CODIGO = pCENTRO
     AND PR.OPR_IN_CODIGO = pOPERACAO
     AND PR.POD_ST_SITUACAO NOT IN ('EN')
     AND A.ORD_IN_CODIGO = NVL(pORDEM, A.ORD_IN_CODIGO)
     AND (P.PRO_ST_DESCRICAO LIKE '%' || pPRODUTO || '%'
       OR P.PRO_ST_ALTERNATIVO LIKE '%' ||pPRODUTO || '%'
       OR TO_CHAR(P.PRO_IN_CODIGO) = pPRODUTO
     )
    -- FILTRO DO PEDIDO
    AND (vPEDIDO IS NULL
         OR EXISTS(
                   SELECT NULL FROM MEGA.PRO_ORIGEM ORI
                   WHERE ORI.PED_IN_CODIGO = TO_NUMBER(vPEDIDO)
                     AND ORI.ORG_TAB_IN_CODIGO      =  A.ORG_TAB_IN_CODIGO
                     AND ORI.ORG_PAD_IN_CODIGO      =  A.ORG_PAD_IN_CODIGO
                     AND ORI.ORG_IN_CODIGO          =  A.ORG_IN_CODIGO
                     AND ORI.ORG_TAU_ST_CODIGO      =  A.ORG_TAU_ST_CODIGO
                     AND ORI.ORD_TAB_IN_CODIGO      =  A.ORD_TAB_IN_CODIGO
                     AND ORI.ORD_SEQ_IN_CODIGO      =  A.ORD_SEQ_IN_CODIGO
                     AND ORI.ORD_IN_CODIGO          =  A.ORD_IN_CODIGO
                  )
        )
   ORDER BY  V.POD_IN_PRIORIDADE_CRP, A.ORD_IN_PRIORIDADE, A.ORD_IN_CODIGO, A.PRO_IN_CODIGO
   -- AVALIAR ORDENACAO
   ) D
   WHERE 0=0
   --AND D.APO_RE_QUANTIDADE_ANT > D.APO_RE_QUANTIDADE
   /*[2026-09-03 - RONALDO FAJAN] So permanece na tela o que ainda tem trabalho nesta
     operacao. Com isso a leitura da grid fica:
        VERDE  = saldo liberado, pode apontar agora;
        BRANCA = ainda esta chegando da operacao anterior.
     Antes a operacao ja cumprida ficava na tela para sempre em branco, porque so saia
     quando alguem encerrava a operacao no F3 - e isso quase nao acontece: em 03/09/2026
     havia 637 operacoes cumpridas ainda em situacao 'AP' contra 17 em 'EN'.
     Criterio igual ao da CCS_F_SALDO_ORD_OP_APO: real + refugada x necessaria.       */
   --[2026-11-17 - RONALDO FAJAN] Com o refugo das operacoes anteriores descontado (POD_REF_ANT).
   AND (   (D.POD_NECESSARIA - D.POD_REF_ANT - (D.POD_REAL + D.POD_REFUGADA)) > 0
        OR NVL(pMOSTRA_CUMPRIDAS,'N') = 'S' )
   ;
  END;
  --[2026-09-03 - RONALDO FAJAN] Casca padrao: esconde as operacoes ja cumpridas.
  PROCEDURE P_GET_ORDENS_ABERTAS(pCENTRO NUMBER, pOPERACAO NUMBER, pORDEM NUMBER, pPRODUTO VARCHAR2,
    pCOR VARCHAR2,
    pRESULT OUT SYS_REFCURSOR) IS
  BEGIN
    P_GET_ORDENS_ABERTAS_INT(pCENTRO, pOPERACAO, pORDEM, pPRODUTO, pCOR, 'N', pRESULT);
  END;
  --[2026-09-03 - RONALDO FAJAN] Casca do checkbox desmarcado: mostra tudo, inclusive cumpridas.
  PROCEDURE P_GET_ORDENS_ABERTAS_CUMP(pCENTRO NUMBER, pOPERACAO NUMBER, pORDEM NUMBER, pPRODUTO VARCHAR2,
    pCOR VARCHAR2,
    pRESULT OUT SYS_REFCURSOR) IS
  BEGIN
    P_GET_ORDENS_ABERTAS_INT(pCENTRO, pOPERACAO, pORDEM, pPRODUTO, pCOR, 'S', pRESULT);
  END;
  PROCEDURE P_GET_ORDENS_ALOCADAS(pCENTRO NUMBER, pOPERACAO NUMBER, pRESULT OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN pRESULT FOR
    SELECT
     /*[2026-09-03 - RONALDO FAJAN] Situacao do ciclo em curso:
         ORDEM ENCERRADA -> ciclo aberto numa ordem EN/CA: o operador NAO consegue
                            apontar o fim, a linha fica presa e precisa de saneamento;
         CICLO LONGO     -> ciclo aberto ha mais de 12 horas (esqueceram de encerrar);
         EM CURSO        -> producao corrente, normal.                             */
     CASE
       WHEN D.ORD_ST_SITUACAO IN ('EN','CA')       THEN 'ORDEM ENCERRADA'
       WHEN (SYSDATE - D.INICIO_CICLO) * 24 > 12   THEN 'CICLO LONGO'
       ELSE 'EM CURSO'
     END                        AS "Situação",
     TO_CHAR(D.INICIO_CICLO, 'DD/MM/YYYY HH24:MI') AS "Início Ciclo",
     D.OPERADOR_CICLO           AS "Operador Ciclo",
     ROUND((SYSDATE - D.INICIO_CICLO) * 24, 1)     AS "Horas em Curso",
     D.ORD_ST_SITUACAO          AS "Sit. Ordem",
     D.ORD_IN_CODIGO            AS "Ordem",
     NVL(D.PRO_ST_NARRATIVA, D.PRO_ST_DESCRICAO)         AS "Descrição",
     D.PRO_ST_ALTERNATIVO       AS "Alternativo",
     D.ORD_RE_QTDE_ORDEM        AS "Qtde",
     D.APO_RE_QUANTIDADE        AS "Qtde Apontada",
     D.ORD_RE_QTDE_ORDEM
     -
     D.APO_RE_QUANTIDADE        AS "Qtde Restante",
     D.PRO_IN_CODIGO            AS "Id Prod",
     D.ORD_IN_PRIORIDADE        AS "Prioridade",
     D.ord_dt_abertura_real     AS "Dt. Abertura",
     TRUNC(SYSDATE)
     - TRUNC(D.ord_dt_abertura_real) AS "Dias em aberto",
     -- PEDIDOS VINCULADOS
      (
         SELECT LISTAGG(DISTINCT O.PED_IN_CODIGO || '(' || O.ORI_RE_QUANTIDADE || ')', '/')
         FROM PRO_ORIGEM O
         WHERE O.ORD_IN_CODIGO = D.ORD_IN_CODIGO
         AND  O.PED_IN_CODIGO IS NOT NULL
      ) "Pedidos",
     D.OPD_IN_CODIGO, 
     D.ORG_IN_CODIGO,
     D.ORD_IN_CODIGO,
     D.FIL_IN_CODIGO,
     D.ORD_SEQ_IN_CODIGO,
     D.PLF_IN_SQOPERACAO,
     CASE WHEN D.APO_RE_QUANTIDADE_ANT > D.APO_RE_QUANTIDADE THEN
       'V'
     ELSE
       ''
     END COR
    FROM(
      SELECT DISTINCT
         --[2026-09-03 - RONALDO FAJAN] Dados do ciclo produtivo ainda aberto
         A.ORD_ST_SITUACAO,
         (SELECT MAX(E2.APO_DT_INICIO)
            FROM MEGA.PRO_APONTAORDEM A2, MEGA.PRO_APONTAORDEMCMPESP E2
           WHERE A2.APO_IN_SEQUENCIA  = E2.APO_IN_SEQUENCIA
             AND A2.ORG_TAB_IN_CODIGO = A.ORG_TAB_IN_CODIGO
             AND A2.ORG_PAD_IN_CODIGO = A.ORG_PAD_IN_CODIGO
             AND A2.ORG_IN_CODIGO     = A.ORG_IN_CODIGO
             AND A2.ORG_TAU_ST_CODIGO = A.ORG_TAU_ST_CODIGO
             AND A2.ORD_TAB_IN_CODIGO = A.ORD_TAB_IN_CODIGO
             AND A2.ORD_SEQ_IN_CODIGO = A.ORD_SEQ_IN_CODIGO
             AND A2.ORD_IN_CODIGO     = A.ORD_IN_CODIGO
             AND A2.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
             AND A2.ATI_IN_CODIGO     = 1
             AND E2.APO_DT_FIM IS NULL) INICIO_CICLO,
         (SELECT MAX(U2.OPD_ST_DESCRICAO) KEEP (DENSE_RANK LAST ORDER BY E2.APO_DT_INICIO)
            FROM MEGA.PRO_APONTAORDEM A2, MEGA.PRO_APONTAORDEMCMPESP E2, MEGA.PRO_CADOPERADOR U2
           WHERE A2.APO_IN_SEQUENCIA  = E2.APO_IN_SEQUENCIA
             AND A2.OPD_TAB_IN_CODIGO = U2.OPD_TAB_IN_CODIGO
             AND A2.OPD_PAD_IN_CODIGO = U2.OPD_PAD_IN_CODIGO
             AND A2.OPD_IN_CODIGO     = U2.OPD_IN_CODIGO
             AND A2.ORG_TAB_IN_CODIGO = A.ORG_TAB_IN_CODIGO
             AND A2.ORG_PAD_IN_CODIGO = A.ORG_PAD_IN_CODIGO
             AND A2.ORG_IN_CODIGO     = A.ORG_IN_CODIGO
             AND A2.ORG_TAU_ST_CODIGO = A.ORG_TAU_ST_CODIGO
             AND A2.ORD_TAB_IN_CODIGO = A.ORD_TAB_IN_CODIGO
             AND A2.ORD_SEQ_IN_CODIGO = A.ORD_SEQ_IN_CODIGO
             AND A2.ORD_IN_CODIGO     = A.ORD_IN_CODIGO
             AND A2.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
             AND A2.ATI_IN_CODIGO     = 1
             AND E2.APO_DT_FIM IS NULL) OPERADOR_CICLO,
         A.ORD_IN_PRIORIDADE,
         A.ORD_RE_QTDE_ORDEM,
         NVL(
                (
                  SELECT
                  SUM(E.APO_RE_QUANTIDADE)
                  FROM PRO_APONTAORDEM E
                  WHERE E.ORD_IN_CODIGO   = A.ORD_IN_CODIGO
                  AND E.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
                --  AND E.ATI_IN_CODIGO     IN 10
                 /* AND E.MAQ_TAB_IN_CODIGO = PR.MAQ_TAB_IN_CODIGO
                  AND E.MAQ_PAD_IN_CODIGO = PR.MAQ_PAD_IN_CODIGO
                  AND E.MAQ_IN_CODIGO     = PR.MAQ_IN_CODIGO*/
                )
            ,0) APO_RE_QUANTIDADE,
         NVL(
                (
                  SELECT
                  SUM(E.APO_RE_QUANTIDADE)
                  FROM PRO_APONTAORDEM E
                  WHERE E.ORD_IN_CODIGO   = A.ORD_IN_CODIGO
                  AND E.PLF_IN_SQOPERACAO =
                      (SELECT NVL(MAX(PG.PLF_IN_SQOPERACAO),0)
                        FROM PRO_PROG_ORDEM PG
                        WHERE PG.ORD_IN_CODIGO = A.ORD_IN_CODIGO
                        AND PG.PLF_IN_SQOPERACAO < PR.PLF_IN_SQOPERACAO
                      )
                --  AND E.ATI_IN_CODIGO     = 10
                 /* AND E.MAQ_TAB_IN_CODIGO = PR.MAQ_TAB_IN_CODIGO
                  AND E.MAQ_PAD_IN_CODIGO = PR.MAQ_PAD_IN_CODIGO
                  AND E.MAQ_IN_CODIGO     = PR.MAQ_IN_CODIGO*/
                )
            ,0) APO_RE_QUANTIDADE_ANT,
         P.PRO_ST_ALTERNATIVO,
         P.PRO_ST_DESCRICAO,
         A.PRO_IN_CODIGO,
         A.ORG_IN_CODIGO,
         A.ORD_IN_CODIGO,
         A.FIL_IN_CODIGO,
         A.ORD_SEQ_IN_CODIGO,
         PR.PLF_IN_SQOPERACAO,
         A.ORD_DT_ABERTURA_REAL,
         P.PRO_ST_NARRATIVA,
       -- RECUPERA QUANTIDADE PARA KIT
       /*(
         SELECT TO_CHAR(MAX(APT.APO_DT_APONTAMENTO), 'DD/MM/YYYY HH24:MI:SS') 
        FROM PRO_APONTAORDEM APT
        WHERE 0=0
         AND PR.ORG_TAB_IN_CODIGO  = APT.ORG_TAB_IN_CODIGO
         AND PR.ORG_PAD_IN_CODIGO  = APT.ORG_PAD_IN_CODIGO
         AND PR.ORG_IN_CODIGO      = APT.ORG_IN_CODIGO
         AND PR.ORG_TAU_ST_CODIGO  = APT.ORG_TAU_ST_CODIGO
         AND PR.ORD_TAB_IN_CODIGO  = APT.ORD_TAB_IN_CODIGO
         AND PR.ORD_SEQ_IN_CODIGO  = APT.ORD_SEQ_IN_CODIGO
         AND PR.ORD_IN_CODIGO      = APT.ORD_IN_CODIGO
         and APT.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
         AND APT.ATI_IN_CODIGO = 107
      ) INICIO_PROD,
     (
        SELECT TO_CHAR(MIN(APT.APO_DT_APONTAMENTO), 'DD/MM/YYYY HH24:MI:SS') 
        FROM PRO_APONTAORDEM APT
        WHERE 0=0
         AND PR.ORG_TAB_IN_CODIGO  = APT.ORG_TAB_IN_CODIGO
         AND PR.ORG_PAD_IN_CODIGO  = APT.ORG_PAD_IN_CODIGO
         AND PR.ORG_IN_CODIGO      = APT.ORG_IN_CODIGO
         AND PR.ORG_TAU_ST_CODIGO  = APT.ORG_TAU_ST_CODIGO
         AND PR.ORD_TAB_IN_CODIGO  = APT.ORD_TAB_IN_CODIGO
         AND PR.ORD_SEQ_IN_CODIGO  = APT.ORD_SEQ_IN_CODIGO
         AND PR.ORD_IN_CODIGO      = APT.ORD_IN_CODIGO
         and APT.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
         AND APT.ATI_IN_CODIGO = 108
         AND APT.APO_IN_SEQUENCIA > 
         (
             SELECT MAX(INI.APO_IN_SEQUENCIA)
             FROM PRO_APONTAORDEM INI
             WHERE 0=0
             AND INI.ORG_TAB_IN_CODIGO  = PR.ORG_TAB_IN_CODIGO
             AND INI.ORG_PAD_IN_CODIGO  = PR.ORG_PAD_IN_CODIGO
             AND INI.ORG_IN_CODIGO      = PR.ORG_IN_CODIGO    
             AND INI.ORG_TAU_ST_CODIGO  = PR.ORG_TAU_ST_CODIGO
             AND INI.ORD_TAB_IN_CODIGO  = PR.ORD_TAB_IN_CODIGO
             AND INI.ORD_SEQ_IN_CODIGO  = PR.ORD_SEQ_IN_CODIGO
             AND INI.ORD_IN_CODIGO      = PR.ORD_IN_CODIGO    
             and INI.PLF_IN_SQOPERACAO  = PR.PLF_IN_SQOPERACAO
             AND INI.ATI_IN_CODIGO      = 107
             AND INI.OPD_IN_CODIGO      = APT.OPD_IN_CODIGO
         )
      ) FIM_PROD,
      (
         SELECT APT.OPD_IN_CODIGO FROM (
            SELECT APT.OPD_IN_CODIGO,
                   (
                     SELECT MIN(FIM.APO_DT_APONTAMENTO)
                     FROM PRO_APONTAORDEM FIM
                     WHERE 0=0
                     AND APT.ORG_TAB_IN_CODIGO  = FIM.ORG_TAB_IN_CODIGO
                     AND APT.ORG_PAD_IN_CODIGO  = FIM.ORG_PAD_IN_CODIGO
                     AND APT.ORG_IN_CODIGO      = FIM.ORG_IN_CODIGO    
                     AND APT.ORG_TAU_ST_CODIGO  = FIM.ORG_TAU_ST_CODIGO
                     AND APT.ORD_TAB_IN_CODIGO  = FIM.ORD_TAB_IN_CODIGO
                     AND APT.ORD_SEQ_IN_CODIGO  = FIM.ORD_SEQ_IN_CODIGO
                     AND APT.ORD_IN_CODIGO      = FIM.ORD_IN_CODIGO    
                     and APT.PLF_IN_SQOPERACAO  = FIM.PLF_IN_SQOPERACAO
                     AND FIM.APO_DT_APONTAMENTO >= APT.APO_DT_APONTAMENTO
                     AND FIM.ATI_IN_CODIGO = 108
                     AND FIM.OPD_IN_CODIGO      = APT.OPD_IN_CODIGO
                   ) FIM
            FROM PRO_APONTAORDEM APT
            WHERE 0=0
             AND PR.ORG_TAB_IN_CODIGO  = APT.ORG_TAB_IN_CODIGO
             AND PR.ORG_PAD_IN_CODIGO  = APT.ORG_PAD_IN_CODIGO
             AND PR.ORG_IN_CODIGO      = APT.ORG_IN_CODIGO
             AND PR.ORG_TAU_ST_CODIGO  = APT.ORG_TAU_ST_CODIGO
             AND PR.ORD_TAB_IN_CODIGO  = APT.ORD_TAB_IN_CODIGO
             AND PR.ORD_SEQ_IN_CODIGO  = APT.ORD_SEQ_IN_CODIGO
             AND PR.ORD_IN_CODIGO      = APT.ORD_IN_CODIGO
             and APT.PLF_IN_SQOPERACAO = PR.PLF_IN_SQOPERACAO
             AND APT.ATI_IN_CODIGO     = 107
             ORDER BY APT.APO_IN_SEQUENCIA DESC
         ) APT WHERE APT.FIM IS NULL AND ROWNUM = 1
      ) OPD_IN_CODIGO
*/
   0 OPD_IN_CODIGO
    FROM MEGA.PRO_ORDENS A,
         MEGA.PRO_PROG_ORDEM PR,
         MEGA.EST_PRODUTOS P
   WHERE 1=1
     AND A.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO
     AND A.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO
     AND A.PRO_IN_CODIGO     = P.PRO_IN_CODIGO
     AND
         --[2026-09-03 - RONALDO FAJAN] EN/CA entram para expor o ciclo que ficou preso
         A.ORD_ST_SITUACAO IN ('AB','EN','CA')
     --AND A.TPO_ST_CODIGO_TIPO = 'OP001'
     AND A.ORG_TAB_IN_CODIGO  =  PR.ORG_TAB_IN_CODIGO
     AND A.ORG_PAD_IN_CODIGO  =  PR.ORG_PAD_IN_CODIGO
     AND A.ORG_IN_CODIGO      =  PR.ORG_IN_CODIGO
     AND A.ORG_TAU_ST_CODIGO  =  PR.ORG_TAU_ST_CODIGO
     AND A.ORD_TAB_IN_CODIGO  =  PR.ORD_TAB_IN_CODIGO
     AND A.ORD_SEQ_IN_CODIGO  =  PR.ORD_SEQ_IN_CODIGO
     AND A.ORD_IN_CODIGO      =  PR.ORD_IN_CODIGO
     --[2026-09-03 - RONALDO FAJAN] A view CCS_VW_SALDO_PROG_ORDEM_APO so serviu de filtro
     --aqui (nenhuma coluna dela e usada) e ela propria exige ORD_ST_SITUACAO='AB' e
     --POD_ST_SITUACAO <> 'EN'/'CA' - o que barrava justamente o ciclo preso em ordem
     --encerrada. As tres regras dela foram trazidas para ca, explicitas:
     AND A.FIL_IN_CODIGO      = PR.FIL_IN_CODIGO
     AND PR.OPR_IN_CODIGO NOT IN (201)
     AND PR.MAQ_TAB_IN_CODIGO = 207
     AND PR.MAQ_PAD_IN_CODIGO = 1
     AND PR.MAQ_IN_CODIGO = pCENTRO
     AND PR.OPR_IN_CODIGO = pOPERACAO
     AND (PR.POD_ST_SITUACAO NOT IN ('EN','CA') OR A.ORD_ST_SITUACAO IN ('EN','CA'))
   --  AND A.ORD_IN_CODIGO      = 243895
   ORDER BY  A.ORD_IN_PRIORIDADE, A.ORD_IN_CODIGO, A.PRO_IN_CODIGO
   ) D, MEGA.PRO_CADOPERADOR A
   WHERE 0=0
   AND D.OPD_IN_CODIGO      = A.OPD_IN_CODIGO (+)
   AND F_VERIFICA_CICLO_ABERTO(pORG         => D.ORG_IN_CODIGO,
                               pSEQ         => D.ORD_SEQ_IN_CODIGO,
                               pFIL         => D.FIL_IN_CODIGO,
                               pORDEM       => D.ORD_IN_CODIGO,
                               pSEQOPERACAO => D.PLF_IN_SQOPERACAO) = 'OK'
   --[2026-09-03 - RONALDO FAJAN] Ordem encerrada/cancelada so aparece se o ciclo preso
   --for das ultimas 24 horas: sem esse corte a grid recebia o passivo historico
   --(12.316 ciclos so na PESAGEM - EXPEDICAO em 03/09/2026).
   AND (D.ORD_ST_SITUACAO = 'AB' OR D.INICIO_CICLO >= SYSDATE - 1)
   ORDER BY D.INICIO_CICLO
   /*AND D.INICIO_PROD IS NOT NULL
   AND D.FIM_PROD IS NULL*/
   ;
  END;
  -- RETORNA A PRIMEIRA FOTO DO PRODUTO DA ORDEM
  PROCEDURE P_GET_FOTO_PROD_ORDEM(
     pORG_IN_CODIGO     NUMBER
    ,pORD_IN_CODIGO     NUMBER
    ,ORD_SEQ_IN_CODIGO  NUMBER
    ,PLF_IN_SQOPERACAO  NUMBER
    ,FIL_IN_CODIGO      NUMBER
    ,pRESULT           OUT SYS_REFCURSOR
    )IS
  BEGIN
  OPEN pRESULT FOR
  SELECT *FROM (
     SELECT IMG.IMG_ST_IMAGEM FOTO 
     FROM MEGA.PRO_ORDENS A, MEGA.EST_IMAGENSPRODUTO IMG 
     WHERE A.ORG_TAB_IN_CODIGO  = 53
       AND A.ORG_PAD_IN_CODIGO  = 1
       AND A.ORG_IN_CODIGO      = pORG_IN_CODIGO
       AND A.ORG_TAU_ST_CODIGO  = 'G'
       AND A.ORD_TAB_IN_CODIGO  = 218
       AND A.ORD_SEQ_IN_CODIGO  = ORD_SEQ_IN_CODIGO
       AND A.ORD_IN_CODIGO      = pORD_IN_CODIGO
       AND A.FIL_IN_CODIGO      = FIL_IN_CODIGO
       AND A.PRO_TAB_IN_CODIGO  = IMG.PRO_TAB_IN_CODIGO
       AND A.PRO_PAD_IN_CODIGO  = IMG.PRO_PAD_IN_CODIGO
       AND A.PRO_IN_CODIGO      = IMG.PRO_IN_CODIGO
       ORDER BY IMG.IMG_IN_SEQUENCIA
     ) WHERE ROWNUM = 1 -- RETORNA A PRIMEIRA FOTO
     ;
  END;
  PROCEDURE P_ABRE_ORDEM(
           pORD_IN_CODIGO NUMBER
          ,pPRODUTO       NUMBER
          ,pCPS           NUMBER
          ,pLIS           NUMBER
          ,pUSUARIO       NUMBER
          ,pRESULT OUT SYS_REFCURSOR)IS
        vBATENTE VARCHAR2(4000);
        vEXISTE NUMBER;
        VEXISTE_ORDEM NUMBER := 0;
        PUSU_NOME     VARCHAR2(100);
  BEGIN
    -- VERIFICA SE ORDEM JÁ ESTÁ ABERTA
    BEGIN
      SELECT COUNT(*)
      INTO vEXISTE
      FROM PRO_ORDENS P
      WHERE P.ORD_IN_CODIGO = pORD_IN_CODIGO
      AND   P.ORD_ST_SITUACAO = 'AB'
--      AND   P.TPO_ST_CODIGO_TIPO = 'OP001'
;
    END;
    IF vEXISTE > 0 THEN
      OPEN pRESULT FOR
      SELECT 'Essa ordem ja está aberta!' RETORNO FROM DUAL;
      RETURN;
    END IF;
    -- CHEGA SE A ORDEM TEM BATENTE
    vBATENTE:= CCS_F_CHECA_ORDEM_BATENTE(pORG_IN_CODIGO => 10,
                                         pFIL_IN_CODIGO => 100,
                                         pORD_IN_CODIGO => pORD_IN_CODIGO);
    IF vBATENTE <> 'OK' THEN
      OPEN pRESULT FOR
      SELECT 'Restrição de material dos itens abaixo:' || chr(13) || vBATENTE RETORNO FROM DUAL;
      RETURN;
    END IF;
    -- INSERE ORDEM EM TABELA DE CONTROLE DE ABERTURA DE ORDENS
    INSERT INTO CCS_TB_ORDEM_ABERTURA(ORG_TAB_IN_CODIGO,
                                      ORG_PAD_IN_CODIGO,
                                      ORG_IN_CODIGO,
                                      ORG_TAU_ST_CODIGO,
                                      ORD_TAB_IN_CODIGO,
                                      ORD_SEQ_IN_CODIGO,
                                      ORD_IN_CODIGO,
                                      ORD_DT_ABERTURA,
                                      GRU_IN_USUARIO)
                                      VALUES(
                                      53,1,10,'G',218,1,pORD_IN_CODIGO,sysdate,
                                      pUSUARIO
                                      );
    COMMIT;
    -- ATUALIZA O USUARIO QUE ABRIU A ORDEM 
    -- VERIFICA O USUÁRIO NA TABELA GLO_GRUPO_USUARIO
    BEGIN
        SELECT U.GRU_ST_NOME
        INTO PUSU_NOME
        FROM GLO_GRUPO_USUARIO U
        WHERE U.GRU_IN_CODIGO = pUSUARIO;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            PUSU_NOME := NULL; -- Se o usuário não existir, variável será NULL
    END;
    -- VERIFICA SE EXISTE A ORDEM NA PRO_ORDENSCMPESP
   /* BEGIN
        SELECT 1 
        INTO VEXISTE_ORDEM
        FROM MEGA.PRO_ORDENSCMPESP
        WHERE ORD_IN_CODIGO = pORD_IN_CODIGO;
    EXCEPTION 
        WHEN NO_DATA_FOUND THEN
            VEXISTE_ORDEM := 0;
    END;
    -- SE A ORDEM EXISTIR, ATUALIZA O USUÁRIO
    IF VEXISTE_ORDEM = 1 THEN
        UPDATE MEGA.PRO_ORDENSCMPESP A
        SET A.GRU_IN_USUARIO  = pUSUARIO,
            A.GRU_ST_NOME     = PUSU_NOME         
        WHERE A.ORD_IN_CODIGO = pORD_IN_CODIGO;
        COMMIT; -- Confirma a transação
    ELSE
        -- SE NÃO EXISTIR, RETORNA UMA MENSAGEM VIA CURSOR
        OPEN pRESULT FOR
        SELECT 'Não foi possível INSERIR o usuário!' AS MENSAGEM FROM DUAL;
    END IF;*/
    -- ABRINDO A ORDEM
    MEGA.MAN_PCK_ORDEM.P_ABREORDEM(var_org_pad_in_codigo => 1,
                                   var_org_in_codigo     => 10,
                                   var_ord_seq_in_codigo => 1,
                                   var_ord_in_codigo     => pORD_IN_CODIGO,
                                   var_fil_in_codigo     => 100,
                                   var_pro_pad_in_codigo => 1,
                                   var_pro_in_codigo     => pPRODUTO,
                                   var_cps_in_codigo     => pCPS,
                                   var_lis_in_revisao    => pLIS,
                                   var_usuario           => pUSUARIO,
                                   var_tmp_st_maquina    => 'MEGA');
    -- VERIFICA SE DEU CERTO A ABERTURA DA ORDEM
    BEGIN
      SELECT COUNT(*)
      INTO vEXISTE
      FROM PRO_ORDENS P
      WHERE P.ORD_IN_CODIGO = pORD_IN_CODIGO
      AND   P.ORD_ST_SITUACAO = 'AB'
--      AND   P.TPO_ST_CODIGO_TIPO = 'OP001'
;
    END;
    IF vEXISTE = 0 THEN
      OPEN pRESULT FOR
      SELECT 'Não foi possível abrir a ordem!' RETORNO FROM DUAL;
      RETURN;
    END IF;
    OPEN pRESULT FOR
    SELECT 'OK' RETORNO FROM DUAL;
    RETURN;
  END;
 PROCEDURE P_GET_COMPOSICAO_ORDEM2(P1 VARCHAR2, pFILTRO VARCHAR2, pRESULT OUT SYS_REFCURSOR)IS
    vP1 VARCHAR2(100):= P1;
  BEGIN
    IF NVL(vP1,'0') = '0' THEN
      vP1:= NULL;
    END IF;
   OPEN pRESULT FOR
   SELECT  M.CPS_IN_CODIGO "Código", M.LIS_ST_DESCRICAO "Descrição"
    FROM EST_VW_LISTAMATERIAIS M
    WHERE M.PRO_TAB_IN_CODIGO = 100
      AND M.PRO_PAD_IN_CODIGO = 1
      and m.pro_in_codigo = NVL(vP1, M.PRO_IN_CODIGO)
    --  AND M.PRO_ST_ALTERNATIVO = NVL(vP1, M.PRO_IN_CODIGO)
       AND(M.LIS_ST_DESCRICAO LIKE '%' || pFILTRO || '%'
      );
  END;
 PROCEDURE P_GET_COMPOSICAO_ORDEM(P1 VARCHAR2, P2 VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
 vP1 VARCHAR2(100):= P1;
 vP2 VARCHAR2(100):= P2;
 BEGIN
       OPEN pRESULT FOR
       SELECT  M.CPS_IN_CODIGO, M.LIS_ST_DESCRICAO "Descrição"
        FROM EST_VW_LISTAMATERIAIS M
        WHERE M.PRO_TAB_IN_CODIGO = 100
          AND M.PRO_PAD_IN_CODIGO = 1
          and m.pro_in_codigo = vP1
          and m.CPS_IN_CODIGO = vP2;
 END;
  PROCEDURE P_CRIA_ORDEM(
                                                    pPRO_IN_CODIGO NUMBER,
                                                    pCPS_IN_CODIGO NUMBER,
                                                    pQUANTIDADE NUMBER,
                                                    pFilial     NUMBER,
                                                    pRESULT OUT SYS_REFCURSOR
                                                    ) IS
  V_ORD_TAB_IN_CODIGO   NUMBER;
  V_ORD_SEQ_IN_CODIGO   NUMBER;
  V_ORD_IN_CODIGO       NUMBER;
  V_TPO_TAB_IN_CODIGO   NUMBER;
  V_TPO_PAD_IN_CODIGO   NUMBER;
  V_TPO_ST_CODIGO       MEGA.PRO_TIPOORDENS.TPO_ST_CODIGO_TIPO%TYPE;
  V_LIS_IN_REVISAO      NUMBER;
  V_ORD_DT_RECEBIMENTO  DATE;
  V_ORD_DT_FIRMEZA_PL   DATE;
  V_ORD_DT_LIBERACAO_PL DATE;
  V_ORD_DT_ABERTURA_PL  DATE;
  V_ORD_DT_REAL_NEC     DATE;
  V_CPS_IN_CODIGO       NUMBER:= pCPS_IN_CODIGO; -- O USUARUI IRA SELECIONAR O CPS
  V_USU_IN_CODIGO       NUMBER;
  V_COMP_ST_NOME        VARCHAR2(20);
  V_ORG_IN_CODIGO       NUMBER;
  V_FIL_IN_CODIGO       NUMBER;
  vPRO_PAD NUMBER:= 1;
  vERRO varchar2(4000);
BEGIN
  V_ORG_IN_CODIGO     := 10;
  V_FIL_IN_CODIGO     := pFilial;
  V_USU_IN_CODIGO     := 1;
  V_COMP_ST_NOME      := 'MEGA';
  V_ORD_TAB_IN_CODIGO := 218;
  V_TPO_TAB_IN_CODIGO := 224;
  V_TPO_ST_CODIGO     := 'OP001';
  V_ORD_SEQ_IN_CODIGO := MEGA.PCK_MEGA.ACHAPADRAODATABELA(V_FIL_IN_CODIGO,218,TRUNC(SYSDATE));
  V_TPO_PAD_IN_CODIGO := MEGA.PCK_MEGA.ACHAPADRAODATABELA(V_FIL_IN_CODIGO,V_TPO_TAB_IN_CODIGO,TRUNC(SYSDATE));
      BEGIN
           /* SELECT A.PAR_IN_COMPOSICAOPADRAO
            INTO V_CPS_IN_CODIGO
            FROM MEGA.EST_PARAMETROS A
            WHERE A.ORG_TAB_IN_CODIGO = 53
              AND A.ORG_PAD_IN_CODIGO = 1
              AND A.ORG_IN_CODIGO     = V_ORG_IN_CODIGO
              AND A.ORG_TAU_ST_CODIGO = 'G';*/
             V_ORD_IN_CODIGO      := MEGA.PCK_MEGA.PROXIMASEQUENCIAPAD(V_ORD_TAB_IN_CODIGO, V_ORD_SEQ_IN_CODIGO);
             V_LIS_IN_REVISAO := MEGA.ADM_PCK_UTIL.F_REVISAO_ATUAL(vPRO_PAD,
                                                                   pPRO_IN_CODIGO,
                                                                   V_CPS_IN_CODIGO,
                                                                   SYSDATE);
             V_ORD_DT_RECEBIMENTO := TO_CHAR(SYSDATE,'DD/MM/YYYY') ;
           BEGIN
             MEGA.MAN_PCK_ORDEM .P_DATASORDEMPL(1,
                                                V_ORG_IN_CODIGO,
                                                V_FIL_IN_CODIGO,
                                                vPRO_PAD,
                                                pPRO_IN_CODIGO,
                                                V_ORD_DT_FIRMEZA_PL,
                                                V_ORD_DT_LIBERACAO_PL,
                                                V_ORD_DT_ABERTURA_PL,
                                                V_ORD_DT_REAL_NEC,
                                                V_ORD_DT_RECEBIMENTO,
                                                pQUANTIDADE,
                                                'A');
           END;
           V_ORD_DT_REAL_NEC := V_ORD_DT_RECEBIMENTO;
           BEGIN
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
            ( 53,                      1,                      V_ORG_IN_CODIGO,        'G',
              V_ORD_TAB_IN_CODIGO,     V_ORD_SEQ_IN_CODIGO,    V_ORD_IN_CODIGO,         V_ORD_IN_CODIGO,
              V_FIL_IN_CODIGO,         100,    vPRO_PAD,      pPRO_IN_CODIGO,
              V_CPS_IN_CODIGO,         V_LIS_IN_REVISAO,       V_TPO_TAB_IN_CODIGO,     V_TPO_PAD_IN_CODIGO,
              V_TPO_ST_CODIGO,         'NP',                   'PL',                    NULL,
              pQUANTIDADE,    0,                      0,                       0,
              SYSDATE,                 V_ORD_DT_FIRMEZA_PL,    V_ORD_DT_LIBERACAO_PL,   V_ORD_DT_ABERTURA_PL,
              V_ORD_DT_RECEBIMENTO,    V_ORD_DT_REAL_NEC,      NULL,                    NULL,
              NULL,                    NULL,                   NULL,                    NULL,
              NULL,                    88,                    NULL,                    NULL,
              'N' );
           END;
           BEGIN
             MEGA.MAN_PCK_ORDEM.P_INCLUIORDEM(1,
                                               V_ORG_IN_CODIGO,
                                               V_FIL_IN_CODIGO,
                                               V_ORD_SEQ_IN_CODIGO,
                                               V_ORD_IN_CODIGO,
                                               V_USU_IN_CODIGO,
                                               V_COMP_ST_NOME,
                                               'A',
                                               NULL);
           END;
        BEGIN
        INSERT INTO MEGA.PRO_ORDENSCAMPOESPECIFICO
          (ORG_TAB_IN_CODIGO,           ORG_PAD_IN_CODIGO,           ORG_IN_CODIGO,
           ORG_TAU_ST_CODIGO,           ORD_TAB_IN_CODIGO,           ORD_SEQ_IN_CODIGO,
           ORD_IN_CODIGO               )
        VALUES
          (53,                          1,                           V_ORG_IN_CODIGO,
           'G',                         V_ORD_TAB_IN_CODIGO,         V_ORD_SEQ_IN_CODIGO,
           V_ORD_IN_CODIGO);
         INSERT INTO MEGA.PRO_ORDENSCMPESP
          (ORG_TAB_IN_CODIGO,           ORG_PAD_IN_CODIGO,           ORG_IN_CODIGO,
           ORG_TAU_ST_CODIGO,           ORD_TAB_IN_CODIGO,           ORD_SEQ_IN_CODIGO,
           ORD_IN_CODIGO    ,           ORD_BO_TRAVAPRI    )
        VALUES
          (53,                          1,                           V_ORG_IN_CODIGO,
           'G',                         V_ORD_TAB_IN_CODIGO,         V_ORD_SEQ_IN_CODIGO,
           V_ORD_IN_CODIGO              , 'S');
          -- PRO_ORDENSCMPESP
            BEGIN
              MEGA.CCS_P_INSERE_PROG_ORDEM(V_ORG_IN_CODIGO,
                                              V_FIL_IN_CODIGO,
                                              V_ORD_IN_CODIGO);
            END;
        END;
      END;
      COMMIT;
      -- EXECUTA AVALIAÇÃO DE MATERIAIS, MAS SEM PRIORIZAR
      /*BEGIN
       MEGA.CCS_P_AVALIACAO_DDE_ORD(PORG_IN_CODIGO => 10, PFIL_IN_CODIGO => 100, pPRIORIZAR => 'N');
      END;*/
      OPEN pRESULT FOR
      SELECT V_ORD_IN_CODIGO ORDEM, 'OK' RETORNO FROM DUAL;
   --RETURN V_ORD_IN_CODIGO;
EXCEPTION WHEN OTHERS THEN
  vERRO:= SQLERRM;
  OPEN pRESULT FOR
  SELECT 'Falha ao criar ordem: ' || vERRO RETORNO FROM DUAL;
END;
  PROCEDURE P_CRIA_ORDEM_ALTERNATIVO(
                                                    pPRO_ST_ALTERNATIVO VARCHAR2,
                                                    pCPS_IN_CODIGO NUMBER,
                                                    pQUANTIDADE NUMBER,
                                                    pFilial     NUMBER,
                                                    pRESULT OUT SYS_REFCURSOR
                                                    ) IS
  V_ORD_TAB_IN_CODIGO   NUMBER;
  V_ORD_SEQ_IN_CODIGO   NUMBER;
  V_ORD_IN_CODIGO       NUMBER;
  V_TPO_TAB_IN_CODIGO   NUMBER;
  V_TPO_PAD_IN_CODIGO   NUMBER;
  V_TPO_ST_CODIGO       MEGA.PRO_TIPOORDENS.TPO_ST_CODIGO_TIPO%TYPE;
  V_LIS_IN_REVISAO      NUMBER;
  V_ORD_DT_RECEBIMENTO  DATE;
  V_ORD_DT_FIRMEZA_PL   DATE;
  V_ORD_DT_LIBERACAO_PL DATE;
  V_ORD_DT_ABERTURA_PL  DATE;
  V_ORD_DT_REAL_NEC     DATE;
  V_CPS_IN_CODIGO       NUMBER:= pCPS_IN_CODIGO; -- O USUARUI IRA SELECIONAR O CPS
  V_USU_IN_CODIGO       NUMBER;
  V_COMP_ST_NOME        VARCHAR2(20);
  V_ORG_IN_CODIGO       NUMBER;
  V_FIL_IN_CODIGO       NUMBER;
  vPRO_PAD NUMBER:= 1;
  vERRO varchar2(4000);
  vPRO_IN_CODIGO NUMBER;
BEGIN
  V_ORG_IN_CODIGO     := 10;
  V_FIL_IN_CODIGO     := pFilial;
  V_USU_IN_CODIGO     := 1;
  V_COMP_ST_NOME      := 'MEGA';
  V_ORD_TAB_IN_CODIGO := 218;
  V_TPO_TAB_IN_CODIGO := 224;
  V_TPO_ST_CODIGO     := 'OP001';
  V_ORD_SEQ_IN_CODIGO := MEGA.PCK_MEGA.ACHAPADRAODATABELA(V_FIL_IN_CODIGO,218,TRUNC(SYSDATE));
  V_TPO_PAD_IN_CODIGO := MEGA.PCK_MEGA.ACHAPADRAODATABELA(V_FIL_IN_CODIGO,V_TPO_TAB_IN_CODIGO,TRUNC(SYSDATE));
  -- RECUPER ID DO PRODUTO
  BEGIN
    SELECT P.PRO_IN_CODIGO
    INTO vPRO_IN_CODIGO
    FROM EST_PRODUTOS P
    WHERE P.PRO_ST_ALTERNATIVO = pPRO_ST_ALTERNATIVO;
  EXCEPTION WHEN NO_DATA_FOUND THEN
      OPEN pRESULT FOR
      SELECT 'Falha ao criar ordem: Produto[' || pPRO_ST_ALTERNATIVO || '] não encontrado'  RETORNO FROM DUAL;
      return;
  END;
      BEGIN
           /* SELECT A.PAR_IN_COMPOSICAOPADRAO
            INTO V_CPS_IN_CODIGO
            FROM MEGA.EST_PARAMETROS A
            WHERE A.ORG_TAB_IN_CODIGO = 53
              AND A.ORG_PAD_IN_CODIGO = 1
              AND A.ORG_IN_CODIGO     = V_ORG_IN_CODIGO
              AND A.ORG_TAU_ST_CODIGO = 'G';*/
             V_ORD_IN_CODIGO      := MEGA.PCK_MEGA.PROXIMASEQUENCIAPAD(V_ORD_TAB_IN_CODIGO, V_ORD_SEQ_IN_CODIGO);
             V_LIS_IN_REVISAO := MEGA.ADM_PCK_UTIL.F_REVISAO_ATUAL(vPRO_PAD,
                                                                   vPRO_IN_CODIGO,
                                                                   V_CPS_IN_CODIGO,
                                                                   SYSDATE);
             V_ORD_DT_RECEBIMENTO := TO_CHAR(SYSDATE,'DD/MM/YYYY') ;
           BEGIN
             MEGA.MAN_PCK_ORDEM .P_DATASORDEMPL(1,
                                                V_ORG_IN_CODIGO,
                                                V_FIL_IN_CODIGO,
                                                vPRO_PAD,
                                                vPRO_IN_CODIGO,
                                                V_ORD_DT_FIRMEZA_PL,
                                                V_ORD_DT_LIBERACAO_PL,
                                                V_ORD_DT_ABERTURA_PL,
                                                V_ORD_DT_REAL_NEC,
                                                V_ORD_DT_RECEBIMENTO,
                                                pQUANTIDADE,
                                                'A');
           END;
           V_ORD_DT_REAL_NEC := V_ORD_DT_RECEBIMENTO;
           BEGIN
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
            ( 53,                      1,                      V_ORG_IN_CODIGO,        'G',
              V_ORD_TAB_IN_CODIGO,     V_ORD_SEQ_IN_CODIGO,    V_ORD_IN_CODIGO,         V_ORD_IN_CODIGO,
              V_FIL_IN_CODIGO,         100,    vPRO_PAD,      vPRO_IN_CODIGO,
              V_CPS_IN_CODIGO,         V_LIS_IN_REVISAO,       V_TPO_TAB_IN_CODIGO,     V_TPO_PAD_IN_CODIGO,
              V_TPO_ST_CODIGO,         'NP',                   'PL',                    NULL,
              pQUANTIDADE,    0,                      0,                       0,
              SYSDATE,                 V_ORD_DT_FIRMEZA_PL,    V_ORD_DT_LIBERACAO_PL,   V_ORD_DT_ABERTURA_PL,
              V_ORD_DT_RECEBIMENTO,    V_ORD_DT_REAL_NEC,      NULL,                    NULL,
              NULL,                    NULL,                   NULL,                    NULL,
              NULL,                    88,                    NULL,                    NULL,
              'N' );
           END;
           BEGIN
             MEGA.MAN_PCK_ORDEM.P_INCLUIORDEM(1,
                                               V_ORG_IN_CODIGO,
                                               V_FIL_IN_CODIGO,
                                               V_ORD_SEQ_IN_CODIGO,
                                               V_ORD_IN_CODIGO,
                                               V_USU_IN_CODIGO,
                                               V_COMP_ST_NOME,
                                               'A',
                                               NULL);
           END;
        BEGIN
        INSERT INTO MEGA.PRO_ORDENSCAMPOESPECIFICO
          (ORG_TAB_IN_CODIGO,           ORG_PAD_IN_CODIGO,           ORG_IN_CODIGO,
           ORG_TAU_ST_CODIGO,           ORD_TAB_IN_CODIGO,           ORD_SEQ_IN_CODIGO,
           ORD_IN_CODIGO               )
        VALUES
          (53,                          1,                           V_ORG_IN_CODIGO,
           'G',                         V_ORD_TAB_IN_CODIGO,         V_ORD_SEQ_IN_CODIGO,
           V_ORD_IN_CODIGO);
         INSERT INTO MEGA.PRO_ORDENSCMPESP
          (ORG_TAB_IN_CODIGO,           ORG_PAD_IN_CODIGO,           ORG_IN_CODIGO,
           ORG_TAU_ST_CODIGO,           ORD_TAB_IN_CODIGO,           ORD_SEQ_IN_CODIGO,
           ORD_IN_CODIGO    ,           ORD_BO_TRAVAPRI    )
        VALUES
          (53,                          1,                           V_ORG_IN_CODIGO,
           'G',                         V_ORD_TAB_IN_CODIGO,         V_ORD_SEQ_IN_CODIGO,
           V_ORD_IN_CODIGO              , 'S');
          -- PRO_ORDENSCMPESP
            BEGIN
              MEGA.CCS_P_INSERE_PROG_ORDEM(V_ORG_IN_CODIGO,
                                              V_FIL_IN_CODIGO,
                                              V_ORD_IN_CODIGO);
            END;
        END;
      END;
      COMMIT;
      -- EXECUTA AVALIAÇÃO DE MATERIAIS, MAS SEM PRIORIZAR
      /*BEGIN
       MEGA.CCS_P_AVALIACAO_DDE_ORD(PORG_IN_CODIGO => 10, PFIL_IN_CODIGO => 100, pPRIORIZAR => 'N');
      END;*/
      OPEN pRESULT FOR
      SELECT V_ORD_IN_CODIGO ORDEM, 'OK' RETORNO FROM DUAL;
   --RETURN V_ORD_IN_CODIGO;
EXCEPTION WHEN OTHERS THEN
  vERRO:= SQLERRM;
  OPEN pRESULT FOR
  SELECT 'Falha ao criar ordem: ' || vERRO RETORNO FROM DUAL;
END;
 PROCEDURE P_EXCLUI_ORDEM(pORDEM NUMBER, pRESULT OUT SYS_REFCURSOR) IS
   vEXISTE NUMBER;
 BEGIN
   -- VERIFICA SE A ORDEM FOI CRIADO PELA CUSTOMIZAÇÃO
   BEGIN
     SELECT COUNT(*)
     INTO vEXISTE
     FROM PRO_ORDENSCAMPOESPECIFICO E
     WHERE E.ORD_IN_CODIGO = pORDEM;
   END;
   IF vEXISTE = 0 THEN
     OPEN pRESULT FOR
     SELECT 'Você só pode excluir ordens quem foram criadas manualmente!' RETORNO FROM DUAL;
     RETURN;
   END IF;
   -- EXCLUINDO ORDEM
   DELETE FROM PRO_ORDENS P WHERE P.ORD_IN_CODIGO = pORDEM;
   OPEN pRESULT FOR
   SELECT 'OK' RETORNO FROM DUAL;
   RETURN;
 END;
 PROCEDURE P_CONSULTA_ESTOQUE(pALM NUMBER, pLOC NUMBER, pPRODUTO VARCHAR2, pRESULT OUT SYS_REFCURSOR)IS
 BEGIN
     OPEN pRESULT FOR
     SELECT A.*--, (QUANTIDADE * VALORUNITARIO) VALORTOTAL
  FROM (SELECT
               M.PRO_IN_CODIGO "ID Prod",
               P.PRO_ST_ALTERNATIVO "Alternativo",
               P.PRO_ST_DESCRICAO "Produto",
               SUM(MVS_RE_QUANTIDADE) "Quantidade",
               A.ALM_IN_CODIGO ,
               A.ALM_ST_ALMOXAR "Almoxarifado",
               E.LOC_IN_CODIGO,
               E.LOC_ST_NOME "Localização",
                P.UNI_ST_UNIDADE "UN",
               (SELECT G.GRU_IN_CODIGO || ' - ' || G.GRU_ST_NOME
                  FROM EST_GRUPOS G
                 WHERE G.GRU_TAB_IN_CODIGO = P.GRU_TAB_IN_CODIGO
                   AND G.GRU_PAD_IN_CODIGO = P.GRU_PAD_IN_CODIGO
                   AND G.GRU_IDE_ST_CODIGO = P.GRU_IDE_ST_CODIGO
                   AND G.GRU_IN_CODIGO = P.GRU_IN_CODIGO) "Grupo de Estoque",
               (SELECT DF.DEF_ST_DESCRICAO
                  FROM EST_DEFINICAOITEM DF
                 WHERE DF.DEF_CH_CODIGO = P.PRO_ST_DEFITEM) "Definição de Grupo"
          FROM EST_MOVSUMARIZADO M, EST_PRODUTOS P, EST_ALMOXARIFADO A, EST_ALMOXLOCAL E
         WHERE M.ORG_TAB_IN_CODIGO = 53
           AND M.ORG_PAD_IN_CODIGO = 1
           AND M.ORG_TAU_ST_CODIGO = 'G'
           AND M.ORG_IN_CODIGO     = 10
           AND M.FIL_IN_CODIGO     = '100'
           AND M.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO
           AND M.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO
           AND M.PRO_IN_CODIGO     = P.PRO_IN_CODIGO
           AND M.PRO_TAB_IN_CODIGO = 100
           AND M.PRO_PAD_IN_CODIGO = 1
           AND M.ALM_TAB_IN_CODIGO = 105
           AND M.ALM_PAD_IN_CODIGO = 1
           AND M.ALM_IN_CODIGO     = NVL(pALM, M.ALM_IN_CODIGO)
           AND M.LOC_IN_CODIGO     = NVL(pLOC, M.LOC_IN_CODIGO)
           AND M.PRO_IN_CODIGO     = NVL(pPRODUTO, M.PRO_IN_CODIGO)
           AND M.ALM_TAB_IN_CODIGO = A.ALM_TAB_IN_CODIGO
           AND M.ALM_PAD_IN_CODIGO = A.ALM_PAD_IN_CODIGO
           AND M.ALM_IN_CODIGO     = A.ALM_IN_CODIGO
           AND A.ALM_TAB_IN_CODIGO = E.ALM_TAB_IN_CODIGO
           AND A.ALM_PAD_IN_CODIGO = E.ALM_PAD_IN_CODIGO
           AND A.ALM_IN_CODIGO     = E.ALM_IN_CODIGO
           AND M.LOC_IN_CODIGO     = E.LOC_IN_CODIGO
           AND m.nat_st_codigo     = 'DP'
         GROUP BY M.ORG_IN_CODIGO,
                  M.FIL_IN_CODIGO,
                  P.GRU_TAB_IN_CODIGO,
                  P.GRU_PAD_IN_CODIGO,
                  P.GRU_IDE_ST_CODIGO,
                  P.GRU_IN_CODIGO,
                  P.PRO_ST_DEFITEM,
                  M.PRO_PAD_IN_CODIGO,
                  M.PRO_IN_CODIGO,
                  P.UNI_ST_UNIDADE,
                  P.PRO_ST_ALTERNATIVO,
                  P.PRO_ST_DESCRICAO ,
                   A.ALM_IN_CODIGO,
                   A.ALM_ST_ALMOXAR,
                   E.LOC_IN_CODIGO,
                   E.LOC_ST_NOME
) A;
 END;
 PROCEDURE P_REL_INVENTARIO(pALM NUMBER, pLOC NUMBER, pUSUARIO NUMBER, pRESULT OUT SYS_REFCURSOR)IS
  vUSUARIO VARCHAR2(100);
 BEGIN
     BEGIN
       SELECT U.GRU_ST_NOMECOMPLETO
       INTO vUSUARIO
       FROM GLO_GRUPO_USUARIO U WHERE U.GRU_IN_CODIGO = pUSUARIO;
     END;
     OPEN pRESULT FOR
     SELECT A.*--, (QUANTIDADE * VALORUNITARIO) VALORTOTAL
     , ROWNUM LINHA
  FROM (SELECT
               M.PRO_IN_CODIGO
               ,P.PRO_ST_ALTERNATIVO
               ,P.PRO_ST_DESCRICAO
               ,SUM(MVS_RE_QUANTIDADE) SALDO
               ,A.ALM_IN_CODIGO
               ,A.ALM_IN_CODIGO || '-' || A.ALM_ST_ALMOXAR ALM_ST_ALMOXAR
               ,E.LOC_IN_CODIGO
               ,E.LOC_IN_CODIGO || '-' || E.LOC_ST_NOME LOC_ST_NOME
               ,vUSUARIO USUARIO
          FROM EST_MOVSUMARIZADO M, EST_PRODUTOS P, EST_ALMOXARIFADO A, EST_ALMOXLOCAL E
         WHERE M.ORG_TAB_IN_CODIGO = 53
           AND M.ORG_PAD_IN_CODIGO = 1
           AND M.ORG_TAU_ST_CODIGO = 'G'
           AND M.ORG_IN_CODIGO     = 10
           AND M.FIL_IN_CODIGO     = '100'
           AND M.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO
           AND M.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO
           AND M.PRO_IN_CODIGO     = P.PRO_IN_CODIGO
           AND M.PRO_TAB_IN_CODIGO = 100
           AND M.PRO_PAD_IN_CODIGO = 1
           AND M.ALM_TAB_IN_CODIGO = 105
           AND M.ALM_PAD_IN_CODIGO = 1
           AND M.ALM_IN_CODIGO     = NVL(pALM, M.ALM_IN_CODIGO)
           AND M.LOC_IN_CODIGO     = NVL(pLOC, M.LOC_IN_CODIGO)
           --AND M.PRO_IN_CODIGO     = NVL(pPRODUTO, M.PRO_IN_CODIGO)
           AND M.ALM_TAB_IN_CODIGO = A.ALM_TAB_IN_CODIGO
           AND M.ALM_PAD_IN_CODIGO = A.ALM_PAD_IN_CODIGO
           AND M.ALM_IN_CODIGO     = A.ALM_IN_CODIGO
           AND A.ALM_TAB_IN_CODIGO = E.ALM_TAB_IN_CODIGO
           AND A.ALM_PAD_IN_CODIGO = E.ALM_PAD_IN_CODIGO
           AND A.ALM_IN_CODIGO     = E.ALM_IN_CODIGO
           AND M.LOC_IN_CODIGO     = E.LOC_IN_CODIGO
           AND m.nat_st_codigo     = 'DP'
         GROUP BY M.ORG_IN_CODIGO,
                  M.FIL_IN_CODIGO,
                  P.GRU_TAB_IN_CODIGO,
                  P.GRU_PAD_IN_CODIGO,
                  P.GRU_IDE_ST_CODIGO,
                  P.GRU_IN_CODIGO,
                  P.PRO_ST_DEFITEM,
                  M.PRO_PAD_IN_CODIGO,
                  M.PRO_IN_CODIGO,
                  P.UNI_ST_UNIDADE,
                  P.PRO_ST_ALTERNATIVO,
                  P.PRO_ST_DESCRICAO ,
                   A.ALM_IN_CODIGO,
                   A.ALM_ST_ALMOXAR,
                   E.LOC_IN_CODIGO,
                   E.LOC_ST_NOME
             ORDER BY SUBSTR(P.PRO_ST_ALTERNATIVO, 0,2),
                   SUBSTR(REPLACE(P.PRO_ST_ALTERNATIVO, '  ', ' '), INSTR(REPLACE(P.PRO_ST_ALTERNATIVO, '  ',' '), ' ', 1)+1, 2)
) A;
 END;
 PROCEDURE P_CONSULTA_KARDEX(
   pDTINI      VARCHAR2,
   pDTFIM      VARCHAR2,
   pDOCUMENTO  VARCHAR2,
   pALM        NUMBER,
   pLOC        NUMBER,
   pPRODUTO    NUMBER,
   pUSUARIO    NUMBER,
   pRESULT     OUT SYS_REFCURSOR
   ) IS
   vSALDO_INICIAL NUMBER:= 0;
   vSALDO_COMPOSTO NUMBER:= 0;
   vFILIAL NUMBER:= 100;
   vCOUNT NUMBER:= 1;
   BEGIN
     vSALDO_INICIAL:= NVL(adm_pck_estoque.F_SALDO_QTDE(
                                          10,              --var_org_in_codigo     Integer,
                                          vFILIAL,         --var_fil_in_codigo     Integer,
                                          1,               --var_pro_pad_in_codigo Integer,
                                          pPRODUTO,        --var_pro_in_codigo     Integer,
                                          1,               --var_alm_pad_in_codigo Integer,
                                          pALM,            --var_alm_in_codigo     Integer,
                                          pLOC,            --var_loc_in_codigo     Integer,
                                          pDTINI,          --var_Dt_Sld            Date,
                                          'AN',            --TipoSaldo             Char,
                                          'M'              --Tipo_Data             Char Default 'M'
                                          ),0);
     vSALDO_COMPOSTO:= vSALDO_INICIAL;
    DELETE FROM CCS_TB_KARDEX_MEGA K WHERE K.USU_IN_CODIGO = pUSUARIO;
    FOR MOV IN (
                SELECT M.ORG_TAB_IN_CODIGO,
                 M.ORG_PAD_IN_CODIGO,
                 M.ORG_IN_CODIGO,
                 M.ORG_TAU_ST_CODIGO,
                 M.SER_TAB_IN_CODIGO,
                 M.SER_IN_SEQUENCIA,
                 M.MVT_IN_LANCAM,
                 M.FIL_IN_CODIGO,
                 M.ACAO_TAB_IN_CODIGO,
                 M.ACAO_PAD_IN_CODIGO,
                 M.ACAO_IN_CODIGO,
                 M.ACAOM_IN_SEQUENCIA,
                 M.MVT_CH_ORIGEM,
                 M.TPM_TAB_IN_CODIGO,
                 M.TPM_PAD_IN_CODIGO,
                 M.TPM_IN_CODIGO,
                 M.MVT_ST_ENTRSAIDA,
                 M.MVT_ST_NUMDOC,
                 M.MVT_DT_DOCUMENTO,
                 M.MVT_DT_MOVIMENTO,
                 M.USU_IN_INCLUSAO,
                 M.MVT_DT_INCLUSAO,
                 M.USU_IN_ALTERA,
                 M.MVT_DT_ALTERA,
                 M.MVT_IN_VINCULO,
                 M.PRO_TAB_IN_CODIGO,
                 M.PRO_PAD_IN_CODIGO,
                 M.PRO_IN_CODIGO,
                 M.APL_TAB_IN_CODIGO,
                 M.APL_PAD_IN_CODIGO,
                 M.APL_IN_CODIGO,
                 M.MVT_RE_QUANTIDADE,
                 M.MVT_RE_AQUISICAO,
                 M.MVT_RE_VLUNITARIO,
                 M.ORF_TAB_IN_CODIGO,
                 M.ORF_PAD_IN_CODIGO,
                 M.ORF_IDE_ST_CODIGO,
                 M.ORF_IN_REDUZIDO,
                 M.MVT_ST_DOCOFS,
                 M.FRO_TAB_IN_CODIGO,
                 M.FRO_SEQ_IN_CODIGO,
                 M.OSERV_IN_NUMERO,
                 M.ROC_IN_SEQUENCIA,
                 M.MVT_ST_OBSERVACAO,
                 M.MVT_BO_ESTORNO,
                 M.MVT_BO_VALIDASALDORETROATIVO,
                 M.MVT_BO_CONTROLATERCEIRO ,
                L.ALM_TAB_IN_CODIGO,
                L.ALM_PAD_IN_CODIGO,
                L.ALM_IN_CODIGO,
                L.LOC_IN_CODIGO,
                L.NAT_TAB_IN_CODIGO,
                L.NAT_PAD_IN_CODIGO,
                L.NAT_ST_CODIGO
          FROM EST_MOVIMENTO M, EST_LOTESMOVIMENTO L
          WHERE M.FIL_IN_CODIGO = vFILIAL
          AND M.PRO_IN_CODIGO = pPRODUTO
          AND TRUNC(M.MVT_DT_MOVIMENTO) BETWEEN pDTINI AND pDTFIM
          AND M.ORG_TAB_IN_CODIGO  = L.ORG_TAB_IN_CODIGO
          AND M.ORG_PAD_IN_CODIGO  = L.ORG_PAD_IN_CODIGO
          AND M.ORG_IN_CODIGO      = L.ORG_IN_CODIGO
          AND M.ORG_TAU_ST_CODIGO  = L.ORG_TAU_ST_CODIGO
          AND M.SER_TAB_IN_CODIGO  = L.SER_TAB_IN_CODIGO
          AND M.SER_IN_SEQUENCIA   = L.SER_IN_SEQUENCIA
          AND M.MVT_IN_LANCAM      = L.MVT_IN_LANCAM
          AND L.ALM_TAB_IN_CODIGO = 105
          AND L.ALM_PAD_IN_CODIGO = 1
          AND L.ALM_IN_CODIGO = pALM
          AND L.LOC_IN_CODIGO = pLOC
          ORDER BY M.MVT_IN_LANCAM
      ) LOOP
        IF MOV.MVT_ST_ENTRSAIDA = 'ED' THEN
          vSALDO_COMPOSTO:= vSALDO_COMPOSTO + MOV.MVT_RE_QUANTIDADE;
        ELSE
          vSALDO_COMPOSTO:= vSALDO_COMPOSTO - MOV.MVT_RE_QUANTIDADE;
        END IF;
        INSERT INTO CCS_TB_KARDEX_MEGA(KAR_IN_CODIGO,
                                       USU_IN_CODIGO,
                                       GRU_IN_CODIGO,
                                       PRO_TAB_IN_CODIGO,
                                       PRO_PAD_IN_CODIGO,
                                       PRO_IN_CODIGO,
                                       ALM_TAB_IN_CODIGO,
                                       ALM_PAD_IN_CODIGO,
                                       ALM_IN_CODIGO,
                                       LOC_IN_CODIGO,
                                       NAT_TAB_IN_CODIGO,
                                       NAT_PAD_IN_CODIGO,
                                       NAT_ST_CODIGO,
                                       TPM_TAB_IN_CODIGO,
                                       TPM_PAD_IN_CODIGO,
                                       TPM_IN_CODIGO,
                                       KAR_ST_EDSD,
                                       KAR_ST_DOCUMENTO,
                                       KAR_DT_DATA,
                                       KAR_RE_QTDE,
                                       KAR_RE_SALDO,
                                       KAR_ST_DESCRICAO)
                                     VALUES(
                                     vCOUNT,
                                     pUSUARIO,
                                     MOV.USU_IN_INCLUSAO,
                                     MOV.PRO_TAB_IN_CODIGO,
                                     MOV.PRO_PAD_IN_CODIGO,
                                     MOV.PRO_IN_CODIGO,
                                     MOV.ALM_TAB_IN_CODIGO,
                                     MOV.ALM_PAD_IN_CODIGO,
                                     MOV.ALM_IN_CODIGO,
                                     MOV.LOC_IN_CODIGO,
                                     MOV.NAT_TAB_IN_CODIGO,
                                     MOV.NAT_PAD_IN_CODIGO,
                                     MOV.NAT_ST_CODIGO,
                                     MOV.TPM_TAB_IN_CODIGO,
                                     MOV.TPM_PAD_IN_CODIGO,
                                     MOV.TPM_IN_CODIGO,
                                     MOV.MVT_ST_ENTRSAIDA,
                                     MOV.MVT_ST_NUMDOC,
                                     MOV.MVT_DT_MOVIMENTO,
                                     MOV.MVT_RE_QUANTIDADE,
                                     vSALDO_COMPOSTO,
                                     MOV.MVT_ST_OBSERVACAO
                                     );
      vCOUNT:= vCOUNT + 1;
      END LOOP;
      OPEN pRESULT FOR
      SELECT * FROM (
          SELECT
           0 KAR_IN_CODIGO,
           'Saldo Inicial' "Movimentação",
           null "Data do Movimento",
           null "Documento",
           vSALDO_INICIAL  SALDO_INICIAL,
           null "Qtde Entrada",
           null "Qtde Saída",
           vSALDO_INICIAL "Saldo",
           '' "Usuário",
           '' "Tipo de Movimento",
           null "Observação"
            from dual
          UNION ALL
          SELECT
             K.KAR_IN_CODIGO,
              CASE
                WHEN K.KAR_ST_EDSD  = 'ED' THEN 'Entrada'
                WHEN K.KAR_ST_EDSD  = 'SD' THEN 'Saída'
                ELSE K.KAR_ST_EDSD
                END "Movimentação",
              K.KAR_DT_DATA "Data do Movimento",
              K.KAR_ST_DOCUMENTO "Documento",
              vSALDO_INICIAL  SALDO_INICIAL,
              CASE
              WHEN K.KAR_ST_EDSD  = 'ED' THEN K.KAR_RE_QTDE
                ELSE 0 END "Qtde Entrada",
              CASE
              WHEN K.KAR_ST_EDSD  = 'SD' THEN K.KAR_RE_QTDE
                ELSE 0 END "Qtde Saída",
              K.KAR_RE_SALDO "Saldo",
              G.GRU_IN_CODIGO || ' - ' || G.GRU_ST_NOMECOMPLETO "Usuário",
              '(' || T.TPM_IN_CODIGO || ')' || T.TPM_ST_DESCRICAO  "Tipo de Movimento",
              K.KAR_ST_DESCRICAO "Observação"
              FROM CCS_TB_KARDEX_MEGA K,
                   EST_TIPOMOVTO T,
                   EST_ALMOXARIFADO A,
                   EST_ALMOXLOCAL E,
                   GLO_GRUPO_USUARIO G
              WHERE K.ALM_TAB_IN_CODIGO = A.ALM_TAB_IN_CODIGO
                AND K.ALM_PAD_IN_CODIGO = A.ALM_PAD_IN_CODIGO
                AND K.ALM_IN_CODIGO     = A.ALM_IN_CODIGO
                AND K.ALM_TAB_IN_CODIGO = E.ALM_TAB_IN_CODIGO
                AND K.ALM_PAD_IN_CODIGO = E.ALM_PAD_IN_CODIGO
                AND K.ALM_IN_CODIGO     = E.ALM_IN_CODIGO
                AND K.LOC_IN_CODIGO     = E.LOC_IN_CODIGO
                AND K.TPM_TAB_IN_CODIGO = T.TPM_TAB_IN_CODIGO
                AND K.TPM_PAD_IN_CODIGO = T.TPM_PAD_IN_CODIGO
                AND K.TPM_IN_CODIGO     = T.TPM_IN_CODIGO
                AND K.GRU_IN_CODIGO     = G.GRU_IN_CODIGO
                AND K.USU_IN_CODIGO     = pUSUARIO
                AND K.KAR_ST_DOCUMENTO  = NVL(pDOCUMENTO, K.KAR_ST_DOCUMENTO)
            )K
          ORDER BY K.KAR_IN_CODIGO;
   END;
 PROCEDURE P_CONSULTA_MOVIMENTOS(
  pDTINI      VARCHAR2,
  pDTFIM      VARCHAR2,
  pALM        NUMBER,
  pLOC        NUMBER,
  pPRODUTO    NUMBER,
  pEDSD       VARCHAR2,
  pRESULT OUT SYS_REFCURSOR) IS
 BEGIN
  OPEN pRESULT FOR
   SELECT
         M.PRO_IN_CODIGO "Id Prod",
         P.PRO_ST_ALTERNATIVO "Alternativo",
         P.PRO_ST_DESCRICAO "Produto",
         CASE WHEN M.MVT_ST_ENTRSAIDA = 'ED' THEN 'ENTRADA' ELSE 'SAÍDA' END "Movimentação",
         CASE WHEN M.MVT_ST_ENTRSAIDA = 'ED' THEN SUM(M.MVT_RE_QUANTIDADE) ELSE 0 END "Qtde Entrada",
         CASE WHEN M.MVT_ST_ENTRSAIDA = 'SD' THEN SUM(M.MVT_RE_QUANTIDADE) ELSE 0 END "Qtde Saída",
         M.USU_IN_INCLUSAO || ' - ' || U.GRU_ST_NOME "Usuário",
         T.TPM_IN_CODIGO || ' - ' || T.TPM_ST_DESCRICAO "Tipo de Movimento",
         L.ALM_IN_CODIGO || ' - ' || A.ALM_ST_ALMOXAR "Almoxarifado",
         L.LOC_IN_CODIGO || ' - ' || LO.LOC_ST_NOME "Localização"
          FROM EST_MOVIMENTO M,
          EST_LOTESMOVIMENTO L,
          EST_ALMOXARIFADO A,
          EST_ALMOXLOCAL LO,
          GLO_GRUPO_USUARIO U,
          EST_PRODUTOS P,
          EST_TIPOMOVTO T
          WHERE 0=0
          AND M.FIL_IN_CODIGO = 100
          AND M.PRO_IN_CODIGO = NVL(pPRODUTO, M.PRO_IN_CODIGO)
          AND TRUNC(M.MVT_DT_MOVIMENTO) BETWEEN pDTINI AND pDTFIM
          AND M.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO
          AND M.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO
          AND M.PRO_IN_CODIGO     = P.PRO_IN_CODIGO
          AND M.TPM_TAB_IN_CODIGO = T.TPM_TAB_IN_CODIGO
          AND M.TPM_PAD_IN_CODIGO = T.TPM_PAD_IN_CODIGO
          AND M.TPM_IN_CODIGO     = T.TPM_IN_CODIGO
          AND M.ORG_TAB_IN_CODIGO  = L.ORG_TAB_IN_CODIGO
          AND M.ORG_PAD_IN_CODIGO  = L.ORG_PAD_IN_CODIGO
          AND M.ORG_IN_CODIGO      = L.ORG_IN_CODIGO
          AND M.ORG_TAU_ST_CODIGO  = L.ORG_TAU_ST_CODIGO
          AND M.SER_TAB_IN_CODIGO  = L.SER_TAB_IN_CODIGO
          AND M.SER_IN_SEQUENCIA   = L.SER_IN_SEQUENCIA
          AND M.MVT_IN_LANCAM      = L.MVT_IN_LANCAM
          AND M.USU_IN_INCLUSAO    = U.GRU_IN_CODIGO
          AND L.ALM_TAB_IN_CODIGO = A.ALM_TAB_IN_CODIGO
          AND L.ALM_PAD_IN_CODIGO = A.ALM_PAD_IN_CODIGO
          AND L.ALM_IN_CODIGO     = A.ALM_IN_CODIGO
          AND A.ALM_TAB_IN_CODIGO = LO.ALM_TAB_IN_CODIGO
          AND A.ALM_PAD_IN_CODIGO = LO.ALM_PAD_IN_CODIGO
          AND A.ALM_IN_CODIGO     = LO.ALM_IN_CODIGO
          AND L.LOC_IN_CODIGO     = LO.LOC_IN_CODIGO
          AND L.ALM_TAB_IN_CODIGO = 105
          AND L.ALM_PAD_IN_CODIGO = 1
          AND L.ALM_IN_CODIGO = NVL(pALM, L.ALM_IN_CODIGO)
          AND L.LOC_IN_CODIGO = NVL(pLOC, L.LOC_IN_CODIGO)
          AND (M.MVT_ST_ENTRSAIDA = pEDSD
              OR pEDSD = 'T'
          )
          GROUP BY   M.USU_IN_INCLUSAO,
                     U.GRU_ST_NOME,
                     M.PRO_IN_CODIGO,
                     P.PRO_ST_ALTERNATIVO,
                     P.PRO_ST_DESCRICAO,
                     L.ALM_IN_CODIGO,
                     A.ALM_ST_ALMOXAR,
                     L.LOC_IN_CODIGO,
                     LO.LOC_ST_NOME,
                     T.TPM_ST_DESCRICAO,
                     t.TPM_IN_CODIGO,
                     M.MVT_ST_ENTRSAIDA
            ORDER BY P.PRO_ST_DESCRICAO;
 END;
 PROCEDURE P_GET_ALMOXARIFADO(P1 VARCHAR2, pFILTRO VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  vP1 VARCHAR2(100):= P1;
 BEGIN
    IF NVL(vP1,'0') = '0' THEN
      vP1:= NULL;
    END IF;
       OPEN pRESULT FOR
       SELECT E.ALM_IN_CODIGO AS "CÓDIGO", E.ALM_ST_ALMOXAR AS "DESCRIÇÃO"
       FROM EST_ALMOXARIFADO E
       WHERE 0=0
        and E.ALM_IN_CODIGO = NVL(vP1, E.ALM_IN_CODIGO)
        AND(
           TO_CHAR(E.ALM_IN_CODIGO) = NVL(pFILTRO, E.ALM_IN_CODIGO)
         OR E.ALM_ST_ALMOXAR LIKE '%' || pFILTRO || '%'
        );
 END;
 PROCEDURE P_GET_LOCALIZACAO(P1 VARCHAR2, P2 VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
 vP1 VARCHAR2(100):= P1;
 vP2 VARCHAR2(100):= P2;
 BEGIN
       OPEN pRESULT FOR
       SELECT E.LOC_IN_CODIGO AS "CÓDIGO", E.LOC_ST_NOME AS "DESCRIÇÃO"
       FROM EST_ALMOXLOCAL E
       WHERE 0=0
       and E.ALM_IN_CODIGO = vP1
       and E.LOC_IN_CODIGO = vP2
       ;
 END;
 -- PESQUISA PELO FORM GENERICO DE BUSCA
 PROCEDURE P_GET_LOCALIZACAO2(P1 VARCHAR2, pFILTRO VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
  vP1 VARCHAR2(100):= P1;
 BEGIN
     IF NVL(vP1,'0') = '0' THEN
      vP1:= NULL;
     END IF;
       OPEN pRESULT FOR
       SELECT E.LOC_IN_CODIGO AS "CÓDIGO", E.LOC_ST_NOME AS "DESCRIÇÃO"
       FROM EST_ALMOXLOCAL E
       WHERE 0=0
       and E.ALM_IN_CODIGO = vP1
        AND(
           TO_CHAR(E.LOC_IN_CODIGO) = NVL(pFILTRO, E.LOC_IN_CODIGO)
         OR E.LOC_ST_NOME LIKE '%' || pFILTRO || '%'
        )
       ;
 END;
 PROCEDURE P_MOVIMENTA_ESTOQUE(pOPERACAO       INTEGER,
                        pFILIAL         INTEGER,
                        pPRODUTO        INTEGER,
                        pAMX_ORI        INTEGER,
                        pLOC_ORI        INTEGER,
                        pAMX_DES        INTEGER,
                        pLOC_DES        INTEGER,
                        pDOCUMENTO      INTEGER,
                        pQUANTIDADE     NUMBER,
                        pOBSERVACAO     CLOB,
                        pUSUARIO        INTEGER,
                        pRESULT         OUT SYS_REFCURSOR
                        )
  IS
  PRAGMA AUTONOMOUS_TRANSACTION;
--TYPES
vMvt MEGA.CCS_PCK_MOVEST.rMvt;
vMtr MEGA.CCS_PCK_MOVEST.rMtr;
vLot MEGA.CCS_PCK_MOVEST.tbLote;
vOpe MEGA.CCS_TB_OPERACOESWMS%ROWTYPE;
--LOG
vERRO  VARCHAR2(1)    := 'N';
vLOG   VARCHAR2(4000) := 'OK';
--VARIÁVEIS DA MOVIMENTAÇÃO
vORG_IN_CODIGO     INTEGER := 10;
vFIL_IN_CODIGO     INTEGER;
vUSU_IN_CODIGO     INTEGER;
vACAO_IN_CODIGO    INTEGER;
vAPL_IN_CODIGO     INTEGER := 12;
vTPM_IN_CODORI     INTEGER;
vTPM_IN_CODDES     INTEGER;
vPRO_IN_CODIGO     INTEGER;
vMVT_ST_NUMDOC     VARCHAR2(20);
vMVT_ST_ENTRSAIDA  VARCHAR2(2);
vMVT_CH_ORIGEM     VARCHAR2(1);
vMVT_DT_MOVIMENTO  DATE;
vMOV_RE_QUANTIDADE NUMBER;
vNAT_ST_CODIGO     VARCHAR2(2) := 'DP';
vALM_IN_CODORI     INTEGER;
vLOC_IN_CODORI     INTEGER;
vNAT_ST_CODORI     VARCHAR2(2);
vALM_IN_CODDES     INTEGER;
vLOC_IN_CODDES     INTEGER;
vNAT_ST_CODDES     VARCHAR2(2);
vMVS_ST_LOTEFORNE  VARCHAR2(50)   := '*'; --SEM CONTROLE DE LOTE
vMVS_DT_ENTRADA    DATE           := TO_DATE('01/01/2000','DD/MM/YYYY'); --SEM CONTROLE DE DATA DE ENTRADA;
vMVS_DT_VALIDADE   DATE           := TO_DATE('01/01/2000','DD/MM/YYYY'); --SEM CONTROLE DE DATA DE VALIDADE;
vMVS_ST_REFERENCIA VARCHAR2(1400) := '*';  --SEM CONTROLE DE REFERENCIA;
BEGIN
  BEGIN
    SELECT *
    INTO   vOPE
    FROM   MEGA.CCS_TB_OPERACOESWMS O
    WHERE  O.OPE_IN_CODIGO = pOPERACAO;
  EXCEPTION
  WHEN NO_DATA_FOUND THEN
       vERRO := 'S';
       vLOG  := 'Parâmetros da Operação não encontrados. Operação: '||pOPERACAO;
  END;
  IF vERRO = 'N' THEN
    vALM_IN_CODORI := pAMX_ORI;
    vLOC_IN_CODORI := pLOC_ORI;
    vNAT_ST_CODORI := 'DP';
    vALM_IN_CODDES := pAMX_DES;
    vLOC_IN_CODDES := pLOC_DES;
    vNAT_ST_CODDES := 'DP';
    if pQUANTIDADE = 0 then
       ROLLBACK;
         OPEN pRESULT FOR
         SELECT 'A quantidade deve ser maior que zero' RETORNO FROM DUAL;
         RETURN;
    end if;
    IF vALM_IN_CODORI = vALM_IN_CODDES
      AND  vLOC_IN_CODORI = vLOC_IN_CODDES THEN
        ROLLBACK;
         OPEN pRESULT FOR
         SELECT 'A origem deve ser diferente do destino' RETORNO FROM DUAL;
         RETURN;
    END IF;
    --PRODUTO X QUANTIDADE
    vPRO_IN_CODIGO := pPRODUTO;
    vMOV_RE_QUANTIDADE := pQUANTIDADE;
    --DOCUMENTO
    vMVT_ST_NUMDOC := pDOCUMENTO;
    vMVT_DT_MOVIMENTO  := TRUNC(SYSDATE);
    --PARÂMETROS
    vFIL_IN_CODIGO     := pFILIAL;
    vUSU_IN_CODIGO     := pUSUARIO;
    vACAO_IN_CODIGO    := vOPE.ACAO_IN_CODIGO_WMS;
    vAPL_IN_CODIGO     := 12;
    vMVT_CH_ORIGEM     := 'M';
    --TIPO DE MOVIMENTO: ENTRADA / SAÍDA
    IF vOPE.OPE_CH_TIPO_MOVIMENTO = 'E' THEN
       vMVT_ST_ENTRSAIDA := 'ED';
    ELSIF vOPE.OPE_CH_TIPO_MOVIMENTO = 'S' THEN
       vMVT_ST_ENTRSAIDA := 'SD';
    END IF;
    --TIPO DE MOVIMENTO
    IF vOPE.OPE_CH_TIPO_MOVIMENTO = 'E' THEN
       vTPM_IN_CODORI := vOPE.MOV_IN_CODIGO_ED;
    ELSIF vOPE.OPE_CH_TIPO_MOVIMENTO = 'S' THEN
       vTPM_IN_CODORI := vOPE.MOV_IN_CODIGO_SD;
    ELSIF vOPE.OPE_CH_TIPO_MOVIMENTO = 'T' THEN
       vTPM_IN_CODORI := vOPE.MOV_IN_CODIGO_SD;
       vTPM_IN_CODDES := vOPE.MOV_IN_CODIGO_ED;
    END IF;
    --VARIÁVEIS DO LOTE
    vLot.delete;
    vLot(1).ALM_IN_CODORI     := vALM_IN_CODORI;
    vLot(1).LOC_IN_CODORI     := vLOC_IN_CODORI;
    vLot(1).NAT_ST_CODORI     := vNAT_ST_CODORI;
    vLot(1).ALM_IN_CODDES     := vALM_IN_CODDES;
    vLot(1).LOC_IN_CODDES     := vLOC_IN_CODDES;
    vLot(1).NAT_ST_CODDES     := vNAT_ST_CODDES;
    vLot(1).MVL_ST_LOTEFORNE  := '*';
    vLot(1).MVT_DT_MOVIMENTO  := vMVT_DT_MOVIMENTO;
    vLot(1).MVL_ST_REFERENCIA := vMVS_ST_REFERENCIA;
    vLot(1).MVL_DT_ENTRADA    := vMVS_DT_ENTRADA;
    vLot(1).MVL_DT_VALIDADE   := vMVS_DT_VALIDADE;
    vLot(1).MVL_RE_QUANTIDADE := vMOV_RE_QUANTIDADE;
    --TRANSFERÊNCIA
    IF vOPE.OPE_CH_TIPO_MOVIMENTO = 'T' THEN
       vMtr.ORG_IN_CODIGO := vORG_IN_CODIGO;
       vMtr.FIL_IN_CODIGO := vFIL_IN_CODIGO;
       vMtr.ACA_IN_CODIGO := vACAO_IN_CODIGO;
       vMtr.APL_IN_CODIGO := vAPL_IN_CODIGO;
       vMtr.PRO_IN_CODIGO := vPRO_IN_CODIGO;
       vMtr.MVT_ST_NUMDOC := vMVT_ST_NUMDOC;
       vMtr.TPM_IN_CODORI := vTPM_IN_CODORI;
       vMtr.ALM_IN_CODORI := vALM_IN_CODORI;
       vMtr.LOC_IN_CODORI := vLOC_IN_CODORI;
       vMtr.NAT_ST_CODORI := vNAT_ST_CODORI;
       vMtr.TPM_IN_CODDES := vTPM_IN_CODDES;
       vMtr.ALM_IN_CODDES := vALM_IN_CODDES;
       vMtr.LOC_IN_CODDES := vLOC_IN_CODDES;
       vMtr.NAT_ST_CODDES := vNAT_ST_CODDES;
       vMtr.USU_IN_CODIGO := vUSU_IN_CODIGO;
       vMtr.MVT_ST_OBSERVACAO := pOBSERVACAO;
       vMtr.MVT_CH_ORIGEM := vMVT_CH_ORIGEM;
      -- vMtr.MVT_ST
      --EXECUTA PROCESSO DE MOVIMENTAÇÃO DE ESTOQUE
      BEGIN
        vMvt := MEGA.CCS_PCK_MOVEST .GeraMovTra(vMtr,
                                               vLot);
      EXCEPTION
      WHEN OTHERS THEN
           vLOG  := 'Erro: ' || SQLERRM || ' - Linha: ' || DBMS_UTILITY.FORMAT_ERROR_BACKTRACE;
           vERRO := 'S';
      END;
    END IF;
    --ENTRADA OU SAÍDA
    IF vOPE.OPE_CH_TIPO_MOVIMENTO IN ('E','S') THEN
      --EXECUTA PROCESSO DE MOVIMENTAÇÃO DE ESTOQUE
      BEGIN
        vMvt := MEGA.CCS_PCK_MOVEST .GeraMovEstoque(vORG_IN_CODIGO,
                                                   vFIL_IN_CODIGO,
                                                   vACAO_IN_CODIGO,
                                                   vAPL_IN_CODIGO,
                                                   vPRO_IN_CODIGO,
                                                   vMVT_ST_NUMDOC,
                                                   vTPM_IN_CODORI,
                                                   vMVT_DT_MOVIMENTO,
                                                   vMVT_ST_ENTRSAIDA,
                                                   vUSU_IN_CODIGO,
                                                   vMVT_CH_ORIGEM,
                                                   vLot);
      EXCEPTION
      WHEN OTHERS THEN
           vLOG  := 'Erro: ' || SQLERRM || ' - Linha: ' || DBMS_UTILITY.FORMAT_ERROR_BACKTRACE;
           vERRO := 'S';
      END;
    END IF;
  END IF;
  --RETORNANDO RESULTADO
  IF vERRO = 'S' THEN
     ROLLBACK;
     OPEN pRESULT FOR
     SELECT vLOG RETORNO FROM DUAL;
     RETURN;
  ELSE
     COMMIT;
     OPEN pRESULT FOR
     SELECT 'OK' RETORNO FROM DUAL;
     RETURN;
  END IF;
END;
--*****************************************************************************************--
PROCEDURE P_MOVIMENTA_ESTOQUE_RESSUP(pOPERACAO       INTEGER,
                        pFILIAL         INTEGER,
                        pPRODUTO        INTEGER,
                        pAMX_ORI        INTEGER,
                        pLOC_ORI        INTEGER,
                        pAMX_DES        INTEGER,
                        pLOC_DES        INTEGER,
                        pDOCUMENTO      INTEGER,
                        pQUANTIDADE     NUMBER,
                        pOBSERVACAO     CLOB,
                        pUSUARIO        INTEGER,
                        pRESULT         OUT VARCHAR2
                        )
  IS
--  PRAGMA AUTONOMOUS_TRANSACTION;
--TYPES
vMvt MEGA.CCS_PCK_MOVEST.rMvt;
vMtr MEGA.CCS_PCK_MOVEST.rMtr;
vLot MEGA.CCS_PCK_MOVEST.tbLote;
vOpe MEGA.CCS_TB_OPERACOESWMS%ROWTYPE;
--LOG
vERRO  VARCHAR2(1)    := 'N';
vLOG   VARCHAR2(4000) := 'OK';
--VARIÁVEIS DA MOVIMENTAÇÃO
vORG_IN_CODIGO     INTEGER := 10;
vFIL_IN_CODIGO     INTEGER;
vUSU_IN_CODIGO     INTEGER;
vACAO_IN_CODIGO    INTEGER;
vAPL_IN_CODIGO     INTEGER := 12;
vTPM_IN_CODORI     INTEGER;
vTPM_IN_CODDES     INTEGER;
vPRO_IN_CODIGO     INTEGER;
vMVT_ST_NUMDOC     VARCHAR2(20);
vMVT_ST_ENTRSAIDA  VARCHAR2(2);
vMVT_CH_ORIGEM     VARCHAR2(1);
vMVT_DT_MOVIMENTO  DATE;
vMOV_RE_QUANTIDADE NUMBER;
vNAT_ST_CODIGO     VARCHAR2(2) := 'DP';
vALM_IN_CODORI     INTEGER;
vLOC_IN_CODORI     INTEGER;
vNAT_ST_CODORI     VARCHAR2(2);
vALM_IN_CODDES     INTEGER;
vLOC_IN_CODDES     INTEGER;
vNAT_ST_CODDES     VARCHAR2(2);
vMVS_ST_LOTEFORNE  VARCHAR2(50)   := '*'; --SEM CONTROLE DE LOTE
vMVS_DT_ENTRADA    DATE           := TO_DATE('01/01/2000','DD/MM/YYYY'); --SEM CONTROLE DE DATA DE ENTRADA;
vMVS_DT_VALIDADE   DATE           := TO_DATE('01/01/2000','DD/MM/YYYY'); --SEM CONTROLE DE DATA DE VALIDADE;
vMVS_ST_REFERENCIA VARCHAR2(1400) := '*';  --SEM CONTROLE DE REFERENCIA;
BEGIN
  BEGIN
    SELECT *
    INTO   vOPE
    FROM   MEGA.CCS_TB_OPERACOESWMS O
    WHERE  O.OPE_IN_CODIGO = pOPERACAO;
  EXCEPTION
  WHEN NO_DATA_FOUND THEN
       vERRO := 'S';
       vLOG  := 'Parâmetros da Operação não encontrados. Operação: '||pOPERACAO;
  END;
  IF vERRO = 'N' THEN
    vALM_IN_CODORI := pAMX_ORI;
    vLOC_IN_CODORI := pLOC_ORI;
    vNAT_ST_CODORI := 'DP';
    vALM_IN_CODDES := pAMX_DES;
    vLOC_IN_CODDES := pLOC_DES;
    vNAT_ST_CODDES := 'DP';
    if pQUANTIDADE = 0 then
         ROLLBACK;
         pRESULT:=  'A quantidade deve ser maior que zero';
         RETURN;
    end if;
    IF vALM_IN_CODORI = vALM_IN_CODDES
      AND  vLOC_IN_CODORI = vLOC_IN_CODDES
      AND vOPE.OPE_CH_TIPO_MOVIMENTO = 'T'
      THEN
        ROLLBACK;
         pRESULT:=  'A origem deve ser diferente do destino';
         RETURN;
    END IF;
    --PRODUTO X QUANTIDADE
    vPRO_IN_CODIGO := pPRODUTO;
    vMOV_RE_QUANTIDADE := pQUANTIDADE;
    --DOCUMENTO
    vMVT_ST_NUMDOC := pDOCUMENTO;
    vMVT_DT_MOVIMENTO  := TRUNC(SYSDATE);
    --PARÂMETROS
    vFIL_IN_CODIGO     := pFILIAL;
    vUSU_IN_CODIGO     := pUSUARIO;
    vACAO_IN_CODIGO    := vOPE.ACAO_IN_CODIGO_WMS;
    vAPL_IN_CODIGO     := 12;
    vMVT_CH_ORIGEM     := 'M';
    --TIPO DE MOVIMENTO: ENTRADA / SAÍDA
    IF vOPE.OPE_CH_TIPO_MOVIMENTO = 'E' THEN
       vMVT_ST_ENTRSAIDA := 'ED';
    ELSIF vOPE.OPE_CH_TIPO_MOVIMENTO = 'S' THEN
       vMVT_ST_ENTRSAIDA := 'SD';
    END IF;
    --TIPO DE MOVIMENTO
    IF vOPE.OPE_CH_TIPO_MOVIMENTO = 'E' THEN
       vTPM_IN_CODORI := vOPE.MOV_IN_CODIGO_ED;
    ELSIF vOPE.OPE_CH_TIPO_MOVIMENTO = 'S' THEN
       vTPM_IN_CODORI := vOPE.MOV_IN_CODIGO_SD;
    ELSIF vOPE.OPE_CH_TIPO_MOVIMENTO = 'T' THEN
       vTPM_IN_CODORI := vOPE.MOV_IN_CODIGO_SD;
       vTPM_IN_CODDES := vOPE.MOV_IN_CODIGO_ED;
    END IF;
    --VARIÁVEIS DO LOTE
    vLot.delete;
    vLot(1).ALM_IN_CODORI     := vALM_IN_CODORI;
    vLot(1).LOC_IN_CODORI     := vLOC_IN_CODORI;
    vLot(1).NAT_ST_CODORI     := vNAT_ST_CODORI;
    vLot(1).ALM_IN_CODDES     := vALM_IN_CODDES;
    vLot(1).LOC_IN_CODDES     := vLOC_IN_CODDES;
    vLot(1).NAT_ST_CODDES     := vNAT_ST_CODDES;
    vLot(1).MVL_ST_LOTEFORNE  := '*';
    vLot(1).MVT_DT_MOVIMENTO  := vMVT_DT_MOVIMENTO;
    vLot(1).MVL_ST_REFERENCIA := vMVS_ST_REFERENCIA;
    vLot(1).MVL_DT_ENTRADA    := vMVS_DT_ENTRADA;
    vLot(1).MVL_DT_VALIDADE   := vMVS_DT_VALIDADE;
    vLot(1).MVL_RE_QUANTIDADE := vMOV_RE_QUANTIDADE;
    --TRANSFERÊNCIA
    IF vOPE.OPE_CH_TIPO_MOVIMENTO = 'T' THEN
       vMtr.ORG_IN_CODIGO := vORG_IN_CODIGO;
       vMtr.FIL_IN_CODIGO := vFIL_IN_CODIGO;
       vMtr.ACA_IN_CODIGO := vACAO_IN_CODIGO;
       vMtr.APL_IN_CODIGO := vAPL_IN_CODIGO;
       vMtr.PRO_IN_CODIGO := vPRO_IN_CODIGO;
       vMtr.MVT_ST_NUMDOC := vMVT_ST_NUMDOC;
       vMtr.TPM_IN_CODORI := vTPM_IN_CODORI;
       vMtr.ALM_IN_CODORI := vALM_IN_CODORI;
       vMtr.LOC_IN_CODORI := vLOC_IN_CODORI;
       vMtr.NAT_ST_CODORI := vNAT_ST_CODORI;
       vMtr.TPM_IN_CODDES := vTPM_IN_CODDES;
       vMtr.ALM_IN_CODDES := vALM_IN_CODDES;
       vMtr.LOC_IN_CODDES := vLOC_IN_CODDES;
       vMtr.NAT_ST_CODDES := vNAT_ST_CODDES;
       vMtr.USU_IN_CODIGO := vUSU_IN_CODIGO;
       vMtr.MVT_ST_OBSERVACAO := pOBSERVACAO;
       vMtr.MVT_CH_ORIGEM := vMVT_CH_ORIGEM;
      -- vMtr.MVT_ST
      --EXECUTA PROCESSO DE MOVIMENTAÇÃO DE ESTOQUE
      BEGIN
        vMvt := MEGA.CCS_PCK_MOVEST .GeraMovTra(vMtr,
                                               vLot);
      EXCEPTION
      WHEN OTHERS THEN
           vLOG  := 'Erro: ' || SQLERRM || ' - Linha: ' || DBMS_UTILITY.FORMAT_ERROR_BACKTRACE;
           vERRO := 'S';
      END;
    END IF;
    --ENTRADA OU SAÍDA
    IF vOPE.OPE_CH_TIPO_MOVIMENTO IN ('E','S') THEN
      --EXECUTA PROCESSO DE MOVIMENTAÇÃO DE ESTOQUE
      BEGIN
        vMvt := MEGA.CCS_PCK_MOVEST .GeraMovEstoque(vORG_IN_CODIGO,
                                                   vFIL_IN_CODIGO,
                                                   vACAO_IN_CODIGO,
                                                   vAPL_IN_CODIGO,
                                                   vPRO_IN_CODIGO,
                                                   vMVT_ST_NUMDOC,
                                                   vTPM_IN_CODORI,
                                                   vMVT_DT_MOVIMENTO,
                                                   vMVT_ST_ENTRSAIDA,
                                                   vUSU_IN_CODIGO,
                                                   vMVT_CH_ORIGEM,
                                                   vLot);
      EXCEPTION
      WHEN OTHERS THEN
           vLOG  := 'Erro: ' || SQLERRM || ' - Linha: ' || DBMS_UTILITY.FORMAT_ERROR_BACKTRACE;
           vERRO := 'S';
      END;
    END IF;
  END IF;
  --RETORNANDO RESULTADO
  IF vERRO = 'S' THEN
     ROLLBACK;
     pRESULT:= vLOG;
     RETURN;
  ELSE
     pRESULT:= 'OK';
     RETURN;
  END IF;
END;
--*****************************************************************************************--
PROCEDURE P_GET_SETOR(P1 VARCHAR2, pFILTRO VARCHAR2, pRESULT OUT SYS_REFCURSOR) IS
 vP1 VARCHAR2(100):= P1;
 BEGIN
     IF NVL(vP1,'0') = '0' THEN
      vP1:= NULL;
     END IF;
       OPEN pRESULT FOR
       SELECT E.CEL_IN_CODIGO AS "CÓDIGO", E.CEL_ST_NOME AS "DESCRIÇÃO"
       FROM PRO_CELULA E
       WHERE 0=0
        and E.CEL_IN_CODIGO = NVL(vP1,  E.CEL_IN_CODIGO)
        AND(
           TO_CHAR(E.CEL_IN_CODIGO) = NVL(pFILTRO, E.CEL_IN_CODIGO)
         OR E.CEL_ST_NOME LIKE '%' || pFILTRO || '%'
        )
       ;
END;
PROCEDURE P_GET_REL_PRODUTIVIDADE(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR)IS
BEGIN
--  RAISE_APPLICATION_ERROR(-20000, pDTFIM);
  OPEN pRESULT FOR
   SELECT * FROM CCS_VW_APONTAMENTOS_REL_APP V
   WHERE
   --V.ORD_IN_CODIGO = 2848217
  -- TRUNC(V.APO_DT_APONTAMENTO) = TRUNC(SYSDATE)
   TO_DATE(TO_CHAR(TRUNC(V.APO_DT_APONTAMENTO), 'DD/MM/YYYY'), 'DD/MM/YYYY')
         BETWEEN TO_DATE(pDTINI, 'DD/MM/YYYY') AND TO_DATE(pDTFIM, 'DD/MM/YYYY');
END;
-- CONSULTA LISTA DE MATERIAIS
PROCEDURE P_CONSULTA_LM(pPRODUTO NUMBER, pCPS NUMBER, pRESULT OUT SYS_REFCURSOR)IS
vREVISAO NUMBER;
 BEGIN
   -- GET ULTIMA REVISAO
   BEGIN
       select NVL(MAX(L.LIS_IN_REVISAO),0)
       INTO vREVISAO
      from EST_ITENSLISTAMATERIAIS L, EST_PRODUTOS P
      WHERE L.PRO_IN_CODIGO = pPRODUTO
      AND NVL(L.CPS_IN_CODIGO,0) = NVL(pCPS,0)
      AND L.COM_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO
      AND L.COM_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO
      AND L.COM_IN_CODIGO     = P.PRO_IN_CODIGO;
   EXCEPTION WHEN OTHERS THEN
     vREVISAO:= 0;
   END;
     OPEN pRESULT FOR
     select
            L.LIS_IN_SEQUENCIA     "Seq",
            P.PRO_IN_CODIGO        "Id Mega",
            P.PRO_ST_ALTERNATIVO   "Alternativo",
            P.PRO_ST_DESCRICAO     "Produto",
            L.COM_RE_QUANTIDADE    "Qtde",
            p.uni_st_unidade       "Un"
      from EST_ITENSLISTAMATERIAIS L, EST_PRODUTOS P
      WHERE L.PRO_IN_CODIGO = pPRODUTO
      AND NVL(L.CPS_IN_CODIGO,0) = NVL(pCPS,0)
      AND L.COM_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO
      AND L.COM_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO
      AND L.COM_IN_CODIGO     = P.PRO_IN_CODIGO
      AND NVL(L.LIS_IN_REVISAO,0)    =  vREVISAO
      ORDER BY  L.LIS_IN_SEQUENCIA;
 END;
 PROCEDURE P_CONSULTA_PROCESSO(pPRODUTO NUMBER, pRESULT OUT SYS_REFCURSOR)IS
  vPROCESSO NUMBER;
 BEGIN
 -- RECUPERA MENOR LISTA
 BEGIN
   SELECT NVL(MIN(C.PRC_IN_CODIGO),1)
   INTO vPROCESSO
   FROM PRO_PROCESSOPRODUTO C WHERE C.PRO_IN_CODIGO = 78;
 EXCEPTION WHEN OTHERS THEN
   vPROCESSO:= 1;
 END;
   OPEN pRESULT FOR
       SELECT F.PLF_IN_SQOPERACAO "Seq",
      (   SELECT M.MAQ_IN_CODIGO || ' - ' || M.MAQ_ST_NOME
          FROM PRO_PLNMAQUINASPRO P, PRO_MAQUINA M
          WHERE P.PRO_IN_CODIGO = F.PRO_IN_CODIGO
          AND P.PRC_IN_CODIGO = F.PRC_IN_CODIGO
          AND P.PLF_IN_SQOPERACAO = F.PLF_IN_SQOPERACAO
          AND P.CTR_TAB_IN_CODIGO = M.MAQ_TAB_IN_CODIGO
          AND P.CTR_PAD_IN_CODIGO = M.MAQ_PAD_IN_CODIGO
          AND P.CTR_IN_CODIGO = M.MAQ_IN_CODIGO
      ) "Centro de Trabalho"
      , PR.OPR_ST_OPERACAO "Operação"
      ,( SELECT *FROM(
        SELECT T.TMP_RE_QTDEEXEC
        FROM PRO_TEMPOSPROCESSOPRODUTO T
        WHERE T.PRO_IN_CODIGO = F.PRO_IN_CODIGO
        AND T.PLF_IN_SQOPERACAO = F.PLF_IN_SQOPERACAO
        ORDER BY T.PLN_IN_NRSEQUENCIAL DESC) WHERE ROWNUM = 1) "Tempo(seg)"
    FROM PRO_PROCESSOPRODUTOFABRICACAO F, PRO_OPERACOES PR
    WHERE F.PRO_IN_CODIGO = pPRODUTO
    AND F.OPR_IN_CODIGO = PR.OPR_IN_CODIGO
    AND F.PRC_IN_CODIGO = vPROCESSO
    AND F.OPR_TAB_IN_CODIGO = PR.OPR_TAB_IN_CODIGO
    AND F.OPR_PAD_IN_CODIGO = PR.OPR_PAD_IN_CODIGO
    ORDER BY F.PLF_IN_SQOPERACAO
    ;
 END;
 PROCEDURE P_GET_APONTAMENTOS_SUB(
   pORDEM NUMBER,
   PPFL_IN_SEQOPERACAO NUMBER,
   PSYS_GUID VARCHAR2,
   pRESULT OUT SYS_REFCURSOR
   )IS
 BEGIN
 OPEN pRESULT FOR
 SELECT
 E.APTS_IN_CODIGO,
 NVL(P.PRO_IN_CODIGO, ORDP.PRO_IN_CODIGO) "Id Mega",
 NVL(P.PRO_ST_ALTERNATIVO, ORDP.PRO_ST_ALTERNATIVO) "Alternativo",
 NVL(P.PRO_ST_DESCRICAO, ORDP.PRO_ST_DESCRICAO) "Descrição",
 E.APTS_IN_QDTE "Qtde",
 CASE WHEN NVL(E.APTS_CH_REFUGO,'N') = 'N' THEN 'Não' else 'Sim' end "Refugo"
 FROM MEGA.CCS_TB_APT_SUBPRODUTO E, MEGA.EST_PRODUTOS P
 , MEGA.PRO_ORDENS ORD, MEGA.EST_PRODUTOS ORDP
 WHERE E.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO (+)
 AND E.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO   (+)
 AND E.PRO_IN_CODIGO = P.PRO_IN_CODIGO           (+)
 AND E.ORD_IN_CODIGO = ORD.ORD_IN_CODIGO
 AND ORD.PRO_TAB_IN_CODIGO = ORDP.PRO_TAB_IN_CODIGO
 AND ORD.PRO_PAD_IN_CODIGO = ORDP.PRO_PAD_IN_CODIGO
 AND ORD.PRO_IN_CODIGO     = ORDP.PRO_IN_CODIGO
 --AND E.APTS_CH_APONTADO = 'N'
 AND E.APO_IN_SEQUENCIA IS NULL
 AND E.ORD_IN_CODIGO = pORDEM
 AND E.PLF_IN_SQOPERACAO = PPFL_IN_SEQOPERACAO
 AND E.APTS_ST_SYSGUID = PSYS_GUID
 ORDER BY E.APTS_IN_CODIGO DESC
 ;
 END;
 PROCEDURE P_CRUD_SUB_PRODUTO(
     PORD_IN_CODIGO      NUMBER,
     PPFL_IN_SEQOPERACAO NUMBER,
     pPRODUTO            NUMBER,
     PQUANTIDADE         NUMBER,
     PUSUARIO            NUMBER,
     pTIPO               VARCHAR2,
     pID                 NUMBER,
     pOCORRENCIA         NUMBER,
     pSYS_GUID           VARCHAR2,
     pRESULT OUT SYS_REFCURSOR
     )IS
     vEXISTE number;
  BEGIN
  IF pTIPO = 'D' THEN
     DELETE FROM CCS_TB_APT_SUBPRODUTO E WHERE E.APTS_IN_CODIGO = pID;
  ELSE
    -- VERIFICA SE O ITEM JA FOI APONTADO
    BEGIN
      SELECT COUNT(*)
       INTO vEXISTE
      FROM CCS_TB_APT_SUBPRODUTO E
      WHERE E.ORD_IN_CODIGO = PORD_IN_CODIGO
      AND E.PLF_IN_SQOPERACAO = PPFL_IN_SEQOPERACAO
      AND E.PRO_IN_CODIGO = pPRODUTO
      AND E.APTS_CH_APONTADO = 'N'
      AND E.APO_IN_SEQUENCIA IS NULL;
    END;
    IF vEXISTE > 0 THEN
       OPEN pRESULT FOR
       SELECT 'ERRO' RETORNO, 'Esse item já foi inserido!' MSG
       FROM DUAL;
       RETURN;
    END IF;
     INSERT INTO MEGA.CCS_TB_APT_SUBPRODUTO(
                     ORD_IN_CODIGO,
                     PLF_IN_SQOPERACAO,
                     USU_IN_CODIGO,
                     PRO_TAB_IN_CODIGO,
                     PRO_PAD_IN_CODIGO,
                     PRO_IN_CODIGO,
                     APTS_IN_QDTE,
                     APTS_CH_APONTADO,
                     REF_IN_CODIGO,
                     APTS_ST_SYSGUID)
                     VALUES(
                     PORD_IN_CODIGO,
                     PPFL_IN_SEQOPERACAO,
                     PUSUARIO,
                     100,1,
                     pPRODUTO,
                     PQUANTIDADE,
                     'N',
                     pOCORRENCIA,
                     pSYS_GUID
                     );
   END IF;
       OPEN pRESULT FOR
       SELECT 'OK' RETORNO, 'Operação realizada com sucesso!' MSG
       FROM DUAL;
       RETURN;
  END;
PROCEDURE P_CRUD_SUB_PRODUTO(
     PORD_IN_CODIGO      NUMBER,
     PPFL_IN_SEQOPERACAO NUMBER,
     pPRODUTO            NUMBER,
     PQUANTIDADE         NUMBER,
     pREFUGO             VARCHAR2,
     PUSUARIO            NUMBER,
     pTIPO               VARCHAR2,
     pID                 NUMBER,
     pOCORRENCIA         NUMBER,
     pSYS_GUID           VARCHAR2,
     pRESULT OUT SYS_REFCURSOR
     )IS
     vEXISTE number;
  BEGIN
  IF pTIPO = 'D' THEN
     DELETE FROM CCS_TB_APT_SUBPRODUTO E WHERE E.APTS_IN_CODIGO = pID;
  ELSE
    -- VERIFICA SE O ITEM JA FOI APONTADO
    BEGIN
      SELECT COUNT(*)
       INTO vEXISTE
      FROM CCS_TB_APT_SUBPRODUTO E
      WHERE E.ORD_IN_CODIGO = PORD_IN_CODIGO
      AND E.PLF_IN_SQOPERACAO = PPFL_IN_SEQOPERACAO
      AND E.PRO_IN_CODIGO = pPRODUTO
      AND E.APTS_CH_APONTADO = 'N'
      AND NVL(E.APTS_CH_REFUGO, 'N') = NVL(pREFUGO, 'N')
      AND E.APO_IN_SEQUENCIA IS NULL;
    END;
    IF vEXISTE > 0 THEN
       OPEN pRESULT FOR
       SELECT 'ERRO' RETORNO, 'Esse item já foi inserido!' MSG
       FROM DUAL;
       RETURN;
    END IF;
   BEGIN
     INSERT INTO MEGA.CCS_TB_APT_SUBPRODUTO(
                     ORD_IN_CODIGO,
                     PLF_IN_SQOPERACAO,
                     USU_IN_CODIGO,
                     PRO_TAB_IN_CODIGO,
                     PRO_PAD_IN_CODIGO,
                     PRO_IN_CODIGO,
                     APTS_IN_QDTE,
                     APTS_CH_APONTADO,
                     APTS_CH_REFUGO,
                     REF_IN_CODIGO,
                     APTS_ST_SYSGUID)
                     VALUES(
                     PORD_IN_CODIGO,
                     PPFL_IN_SEQOPERACAO,
                     PUSUARIO,
                     100,1,
                     pPRODUTO,
                     PQUANTIDADE,
                     'N',
                     pREFUGO,
                     pOCORRENCIA,
                     pSYS_GUID
                     );
     EXCEPTION WHEN DUP_VAL_ON_INDEX THEN
       UPDATE MEGA.CCS_TB_APT_SUBPRODUTO R
       SET R.APTS_IN_QDTE = R.APTS_IN_QDTE + PQUANTIDADE
       WHERE R.APTS_ST_SYSGUID = pSYS_GUID
       AND R.REF_IN_CODIGO = pOCORRENCIA;
     END;
   END IF;
       OPEN pRESULT FOR
       SELECT 'OK' RETORNO, 'Operação realizada com sucesso!' MSG
       FROM DUAL;
       RETURN;
  END;
  PROCEDURE P_GET_RESUPRIMENTOS(pPRODUTO NUMBER, pRESULT OUT SYS_REFCURSOR)IS
  vPRODUTO NUMBER:= pPRODUTO;
  BEGIN
  IF NVL(vPRODUTO,0) = 0 THEN
    vPRODUTO:= NULL;
  END IF;
        OPEN pRESULT FOR
        SELECT
         T."Id Prod"
        ,T."Alternativo"
        ,T."Produto"
        ,T."Un"
        ,T."Estoque Mínimo"
        ,T."Req."
        ,T."Est. Des"
        ,T."Est. Ori"
        ,((T."Estoque Mínimo" +  T."Req.")-T."Est. Des") "Ressupr."
        ,T."Almoxarifado"
        ,T."Localização"
        ,T.ALM_IN_CODIGO
        ,T.LOC_IN_CODIGO
        FROM (
        SELECT
           PRO.PRO_IN_CODIGO "Id Prod",
           PRO.PRO_ST_ALTERNATIVO "Alternativo",
           PRO.PRO_ST_DESCRICAO "Produto",
           PRO.UNI_ST_UNIDADE "Un",
           NVL(PL.PRL_RE_MINIMO,0)                          "Estoque Mínimo",
           NVL(SALDO_PEDIDO.QTDE,0)                         "Req.",
           --SALDO ATUAL: ALM:4 / LOC. 1
           NVL((SELECT NVL(SUM(MVS.MVS_RE_QUANTIDADE),0)
                FROM   MEGA.EST_MOVSUMARIZADO MVS
                WHERE  MVS.ORG_TAB_IN_CODIGO = PEST.ORG_TAB_IN_CODIGO
                  AND  MVS.ORG_PAD_IN_CODIGO = PEST.ORG_PAD_IN_CODIGO
                  AND  MVS.ORG_IN_CODIGO     = PEST.ORG_IN_CODIGO
                  AND  MVS.ORG_TAU_ST_CODIGO = PEST.ORG_TAU_ST_CODIGO
                  AND  MVS.FIL_IN_CODIGO     = PEST.FIL_IN_CODIGO
                  AND  MVS.PRO_TAB_IN_CODIGO = PEST.PRO_TAB_IN_CODIGO
                  AND  MVS.PRO_PAD_IN_CODIGO = PEST.PRO_PAD_IN_CODIGO
                  AND  MVS.PRO_IN_CODIGO     = PEST.PRO_IN_CODIGO
                  AND  MVS.ALM_IN_CODIGO     = 4 --ALMOXARIFADO ACABADO
                  AND  MVS.LOC_IN_CODIGO     = 1 --LOCAL ACABADO
                  AND  MVS.NAT_ST_CODIGO     <> 'ND'),0) "Est. Des",
           --SALDO ATUAL: ALM:1 / LOC. 1
           NVL((SELECT NVL(SUM(MVS.MVS_RE_QUANTIDADE),0)
                FROM   MEGA.EST_MOVSUMARIZADO MVS
                WHERE  MVS.ORG_TAB_IN_CODIGO = PEST.ORG_TAB_IN_CODIGO
                  AND  MVS.ORG_PAD_IN_CODIGO = PEST.ORG_PAD_IN_CODIGO
                  AND  MVS.ORG_IN_CODIGO     = PEST.ORG_IN_CODIGO
                  AND  MVS.ORG_TAU_ST_CODIGO = PEST.ORG_TAU_ST_CODIGO
                  AND  MVS.FIL_IN_CODIGO     = PEST.FIL_IN_CODIGO
                  AND  MVS.PRO_TAB_IN_CODIGO = PEST.PRO_TAB_IN_CODIGO
                  AND  MVS.PRO_PAD_IN_CODIGO = PEST.PRO_PAD_IN_CODIGO
                  AND  MVS.PRO_IN_CODIGO     = PEST.PRO_IN_CODIGO
                  AND  MVS.ALM_IN_CODIGO     <> 4 --ALMOXARIFADO ACABADO
                  --AND  MVS.LOC_IN_CODIGO     = 1 --LOCAL ACABADO
                  AND  MVS.NAT_ST_CODIGO     <> 'ND'),0) "Est. Ori",
           --ALMOXARIFADO E LOCAL DESTINO
           4                                             ALM_IN_CODIGO,
           1                                             LOC_IN_CODIGO,
           'ACABADO'                                     "Almoxarifado",
           'PA010101'                                    "Localização"
    FROM   MEGA.EST_PRODUTOS        PRO,
           MEGA.EST_PROESTAT        PEST,
           MEGA.EST_ALMOXARIFADO    ALM,
           MEGA.EST_ALMOXLOCAL      LOC,
           (SELECT *
            FROM   MEGA.EST_PRODUTOLOCALIZA PL
            WHERE  PL.ALM_IN_CODIGO         = 4
              AND  PL.LOC_IN_CODIGO         = 1) PL,
          (
         SELECT PDV.ORG_IN_CODIGO, PDV.FIL_IN_CODIGO, ITP.PRO_TAB_IN_CODIGO, ITP.PRO_PAD_IN_CODIGO, ITP.PRO_IN_CODIGO,
                NVL(SUM((PPE.IPE_RE_QUANTIDADE - PPE.IPE_RE_QTDEFATURADA)),0) QTDE
          FROM   MEGA.VEN_PEDIDOVENDA     PDV,
                 MEGA.VEN_ITEMPEDIDOVENDA ITP,
                 MEGA.VEN_PEDPROGENTREGA  PPE
          WHERE  PDV.ORG_TAB_IN_CODIGO = ITP.ORG_TAB_IN_CODIGO
            AND  PDV.ORG_PAD_IN_CODIGO = ITP.ORG_PAD_IN_CODIGO
            AND  PDV.ORG_IN_CODIGO     = ITP.ORG_IN_CODIGO
            AND  PDV.ORG_TAU_ST_CODIGO = ITP.ORG_TAU_ST_CODIGO
            AND  PDV.SER_ST_CODIGO     = ITP.SER_ST_CODIGO
            AND  PDV.PED_IN_CODIGO     = ITP.PED_IN_CODIGO
            AND  ITP.ORG_TAB_IN_CODIGO = PPE.ORG_TAB_IN_CODIGO
            AND  ITP.ORG_PAD_IN_CODIGO = PPE.ORG_PAD_IN_CODIGO
            AND  ITP.ORG_IN_CODIGO     = PPE.ORG_IN_CODIGO
            AND  ITP.ORG_TAU_ST_CODIGO = PPE.ORG_TAU_ST_CODIGO
            AND  ITP.SER_ST_CODIGO     = PPE.SER_ST_CODIGO
            AND  ITP.PED_IN_CODIGO     = PPE.PED_IN_CODIGO
            AND  ITP.ITP_IN_SEQUENCIA  = PPE.ITP_IN_SEQUENCIA
            AND  PDV.PED_CH_SITUACAO   <> 'C'
            AND  PDV.PED_CH_SITUACAO   <> 'F'
            AND  PPE.IPE_CH_SITUACAO   <> 'C'
            AND  PPE.IPE_CH_SITUACAO   <> 'B'
            AND  ITP.ITP_ST_SITUACAO   <> 'F'
            AND  ITP.ITP_ST_SITUACAO   <> 'C'
            AND  PDV.ORG_TAB_IN_CODIGO = 53
            AND  PDV.ORG_PAD_IN_CODIGO = 1
            AND  PDV.ORG_IN_CODIGO     = 10
            AND  PDV.ORG_TAU_ST_CODIGO = 'G'
            AND  PDV.FIL_IN_CODIGO     = 100
            AND  ITP.PRO_TAB_IN_CODIGO = 100
            AND  PPE.IPE_RE_QUANTIDADE > PPE.IPE_RE_QTDEFATURADA
            GROUP BY PDV.ORG_IN_CODIGO, PDV.FIL_IN_CODIGO, ITP.PRO_TAB_IN_CODIGO, ITP.PRO_PAD_IN_CODIGO, ITP.PRO_IN_CODIGO
            ) SALDO_PEDIDO
    WHERE  PRO.PRO_TAB_IN_CODIGO = PEST.PRO_TAB_IN_CODIGO
      AND  PRO.PRO_PAD_IN_CODIGO = PEST.PRO_PAD_IN_CODIGO
      AND  PRO.PRO_IN_CODIGO     = PEST.PRO_IN_CODIGO
      AND  PEST.ORG_IN_CODIGO     = SALDO_PEDIDO.ORG_IN_CODIGO      (+)
      AND  PEST.FIL_IN_CODIGO     = SALDO_PEDIDO.FIL_IN_CODIGO      (+)
      AND  PEST.PRO_TAB_IN_CODIGO = SALDO_PEDIDO.PRO_TAB_IN_CODIGO  (+)
      AND  PEST.PRO_PAD_IN_CODIGO = SALDO_PEDIDO.PRO_PAD_IN_CODIGO  (+)
      AND  PEST.PRO_IN_CODIGO     = SALDO_PEDIDO.PRO_IN_CODIGO      (+)
      AND PRO.PRO_IN_CODIGO       = NVL(vPRODUTO, PRO.PRO_IN_CODIGO)
      AND  PEST.ORG_TAB_IN_CODIGO = PL.ORG_TAB_IN_CODIGO  (+)
      AND  PEST.ORG_PAD_IN_CODIGO = PL.ORG_PAD_IN_CODIGO  (+)
      AND  PEST.ORG_IN_CODIGO     = PL.ORG_IN_CODIGO      (+)
      AND  PEST.ORG_TAU_ST_CODIGO = PL.ORG_TAU_ST_CODIGO  (+)
      AND  PEST.FIL_IN_CODIGO     = PL.FIL_IN_CODIGO      (+)
      AND  PEST.PRO_TAB_IN_CODIGO = PL.PRO_TAB_IN_CODIGO  (+)
      AND  PEST.PRO_PAD_IN_CODIGO = PL.PRO_PAD_IN_CODIGO  (+)
      AND  PEST.PRO_IN_CODIGO     = PL.PRO_IN_CODIGO      (+)
      AND  PL.ALM_TAB_IN_CODIGO   = ALM.ALM_TAB_IN_CODIGO (+)
      AND  PL.ALM_PAD_IN_CODIGO   = ALM.ALM_PAD_IN_CODIGO (+)
      AND  PL.ALM_IN_CODIGO       = ALM.ALM_IN_CODIGO     (+)
      AND  PL.ALM_TAB_IN_CODIGO   = LOC.ALM_TAB_IN_CODIGO (+)
      AND  PL.ALM_PAD_IN_CODIGO   = LOC.ALM_PAD_IN_CODIGO (+)
      AND  PL.ALM_IN_CODIGO       = LOC.ALM_IN_CODIGO     (+)
      AND  PL.LOC_IN_CODIGO       = LOC.LOC_IN_CODIGO     (+)
      AND  (
            NVL(PL.PRL_RE_MINIMO,0) > 0 OR
            NVL(SALDO_PEDIDO.QTDE,0) > 0
           )
      --ESTOQUE MÍNIMO OU 0, MAIOR QUE (SALDO ESTOQUE NO DESTINO + QTDE EMPENHADA EM PEDIDO DE VENDA)
      AND  NVL(PL.PRL_RE_MINIMO,0) > (
                                      --SALDO EM ESTOQUE
                                      NVL((SELECT NVL(SUM(MVS.MVS_RE_QUANTIDADE),0)
                                              FROM   MEGA.EST_MOVSUMARIZADO MVS
                                              WHERE  MVS.ORG_TAB_IN_CODIGO = PEST.ORG_TAB_IN_CODIGO
                                                AND  MVS.ORG_PAD_IN_CODIGO = PEST.ORG_PAD_IN_CODIGO
                                                AND  MVS.ORG_IN_CODIGO     = PEST.ORG_IN_CODIGO
                                                AND  MVS.ORG_TAU_ST_CODIGO = PEST.ORG_TAU_ST_CODIGO
                                                AND  MVS.FIL_IN_CODIGO     = PEST.FIL_IN_CODIGO
                                                AND  MVS.PRO_TAB_IN_CODIGO = PEST.PRO_TAB_IN_CODIGO
                                                AND  MVS.PRO_PAD_IN_CODIGO = PEST.PRO_PAD_IN_CODIGO
                                                AND  MVS.PRO_IN_CODIGO     = PEST.PRO_IN_CODIGO
                                                AND  MVS.ALM_IN_CODIGO     = 4 -- ALMOXARIFADO ACABADO
                                                AND  MVS.LOC_IN_CODIGO     = 1 -- LOCAL ACABADO
                                                AND  MVS.NAT_ST_CODIGO     <> 'ND'),0) -
                                       --SALDO EM PEDIDO DE VENDA
                                       NVL(SALDO_PEDIDO.QTDE,0)
                                      )
                                      )T
                                     WHERE ((T."Estoque Mínimo" +  T."Req.")-T."Est. Des") > 0
                                     ;
  END;
PROCEDURE P_GET_RESUPRIMENTOS(pPRODUTO NUMBER, pDEMANDA VARCHAR2, pRESULT OUT SYS_REFCURSOR)IS
  vPRODUTO NUMBER:= pPRODUTO;
  BEGIN
  IF NVL(vPRODUTO,0) = 0 THEN
    vPRODUTO:= NULL;
  END IF;
  IF pDEMANDA = 'S' THEN
    OPEN pRESULT FOR
    SELECT
         D.PRO_IN_CODIGO "Id Prod"
        ,D.PRO_ST_ALTERNATIVO "Alternativo"
        ,D.PRO_ST_DESCRICAO "Produto"
        ,D.UNIP_ST_UNIDADE "Un"
        -- ESTOQUE MINIMO
        ,NVL((SELECT E.ESP_RE_QTMINIMO
                FROM EST_PROESTAT E
                WHERE E.PRO_IN_CODIGO = D.PRO_IN_CODIGO
                AND E.FIL_IN_CODIGO = 100),0) "Estoque Mínimo"
        ,D.QTDE "Req."
        ,D.SALDO "Est. Des"
        ,0 "Est. Ori"
        ,((D.QTDE)- D.SALDO) "Ressupr."
        ,'CENTRAL' "Almoxarifado"
        ,'CENTRAL' "Localização"
        , D.ORDENS "Ordens"
        ,1 ALM_IN_CODIGO
        ,1 LOC_IN_CODIGO
FROM(
 SELECT
 -- RESULT ||cB.PRO_ST_ALTERNATIVO||'      -      '||cB.PRO_ST_DESCRICAO ||' - Qtde. Necessaria: '||cB.DDE_RE_QTDE_NECESSARIA/*||' - '||Cb.Pro_St_Descricao*/||CHR(13);
                    --ORD.ORD_IN_CODIGO,
                    PRO.PRO_TAB_IN_CODIGO,
                    PRO.PRO_PAD_IN_CODIGO,
                    PRO.PRO_IN_CODIGO  ,
                    PRO.PRO_ST_ALTERNATIVO ,
                    PRO.PRO_ST_DESCRICAO ,
                    PRO.UNIP_ST_UNIDADE,
                    SUM(ORI.DDE_RE_QTDE_NECESSARIA) QTDE,
                    LISTAGG(ORD.ORD_IN_CODIGO, ' / ') ORDENS,
                    nvl((SELECT SUM(S.MVS_RE_QUANTIDADE) FROM EST_MOVSUMARIZADO S
                     WHERE S.PRO_TAB_IN_CODIGO =  PRO.PRO_TAB_IN_CODIGO
                     AND   S.PRO_PAD_IN_CODIGO =  PRO.PRO_PAD_IN_CODIGO
                     AND   S.PRO_IN_CODIGO     =  PRO.PRO_IN_CODIGO
                     AND   S.NAT_ST_CODIGO     = 'DP'
                     AND   S.ALM_IN_CODIGO     = 1
                     ),0) SALDO
             FROM   MEGA.PRO_DEMANDA_DEP   ORI,
                    MEGA.EST_PRODUTOS PRO,
                    MEGA.PRO_ORDENS  ORD
             WHERE 1=1
               AND ORD.ORG_TAB_IN_CODIGO = ORI.ORG_TAB_IN_CODIGO
               AND ORD.ORG_PAD_IN_CODIGO = ORI.ORG_PAD_IN_CODIGO
               AND ORD.ORG_IN_CODIGO     = ORI.ORG_IN_CODIGO
               AND ORD.ORG_TAU_ST_CODIGO = ORI.ORG_TAU_ST_CODIGO
               AND ORD.ORD_TAB_IN_CODIGO = ORI.ORD_TAB_IN_CODIGO
               AND ORD.ORD_SEQ_IN_CODIGO = ORI.ORD_SEQ_IN_CODIGO
               AND ORD.ORD_IN_CODIGO     = ORI.ORD_IN_CODIGO
               AND ORI.dde_st_excecao = 'NCE'
               AND ORI.DDE_ST_SITUACAO = 'PL'
               AND ORD.ORG_TAB_IN_CODIGO = 53
               AND  ORD.ORG_PAD_IN_CODIGO = 1
               AND  ORD.ORG_TAU_ST_CODIGO = 'G'
               AND  ORD.ORD_TAB_IN_CODIGO = 218
               AND PRO.PRO_IN_CODIGO       = NVL(vPRODUTO, PRO.PRO_IN_CODIGO)
               AND ORD.ORD_ST_SITUACAO IN ('PL', 'FP')
--               AND ORD.TPO_ST_CODIGO_TIPO = 'OP001'
               AND ORD.ORD_IN_PRIORIDADE < 999
               AND exists (SELECT NULL FROM PRO_PROG_ORDEM P, PRO_MAQUINACMPESP C
                             WHERE P.ORD_IN_CODIGO   = ORD.ORD_IN_CODIGO
                             AND P.PLF_IN_SQOPERACAO = 10
                             AND P.MAQ_TAB_IN_CODIGO = C.MAQ_TAB_IN_CODIGO
                             AND P.MAQ_PAD_IN_CODIGO = C.MAQ_PAD_IN_CODIGO
                             AND P.MAQ_IN_CODIGO     = C.MAQ_IN_CODIGO
                           --  AND C.MAQ_IN_SAIDA_AMX  = S.ALM_IN_CODIGO
                             AND P.MAQ_IN_CODIGO     = 20101
                             )
               AND  ORI.COM_TAB_IN_CODIGO = PRO.PRO_TAB_IN_CODIGO
               AND  ORI.COM_PAD_IN_CODIGO = PRO.PRO_PAD_IN_CODIGO
               AND  ORI.COM_IN_CODIGO     = PRO.PRO_IN_CODIGO
             GROUP BY
                    PRO.PRO_TAB_IN_CODIGO,
                    PRO.PRO_PAD_IN_CODIGO,
                    PRO.PRO_IN_CODIGO ,
                    PRO.PRO_ST_ALTERNATIVO ,
                    PRO.PRO_ST_DESCRICAO ,
                    PRO.UNIP_ST_UNIDADE
          --   ORDER BY ORD.ORD_DT_RECEBIMENTO, ORD.ORD_IN_CODIGO
             )D
             ;
  ELSE
        OPEN pRESULT FOR
        SELECT
         T."Id Prod"
        ,T."Alternativo"
        ,T."Produto"
        ,T."Un"
        ,T."Estoque Mínimo"
        ,T."Req."
        ,T."Est. Des"
        ,T."Est. Ori"
        ,((T."Estoque Mínimo" +  T."Req.")-T."Est. Des") "Ressupr."
        ,T."Almoxarifado"
        ,T."Localização"
        ,T.ALM_IN_CODIGO
        ,T.LOC_IN_CODIGO
        FROM (
        SELECT
           PRO.PRO_IN_CODIGO "Id Prod",
           PRO.PRO_ST_ALTERNATIVO "Alternativo",
           PRO.PRO_ST_DESCRICAO "Produto",
           PRO.UNI_ST_UNIDADE "Un",
           NVL(PL.PRL_RE_MINIMO,0)                          "Estoque Mínimo",
           NVL(SALDO_PEDIDO.QTDE,0)                         "Req.",
           --SALDO ATUAL: ALM:4 / LOC. 1
           NVL((SELECT NVL(SUM(MVS.MVS_RE_QUANTIDADE),0)
                FROM   MEGA.EST_MOVSUMARIZADO MVS
                WHERE  MVS.ORG_TAB_IN_CODIGO = PEST.ORG_TAB_IN_CODIGO
                  AND  MVS.ORG_PAD_IN_CODIGO = PEST.ORG_PAD_IN_CODIGO
                  AND  MVS.ORG_IN_CODIGO     = PEST.ORG_IN_CODIGO
                  AND  MVS.ORG_TAU_ST_CODIGO = PEST.ORG_TAU_ST_CODIGO
                  AND  MVS.FIL_IN_CODIGO     = PEST.FIL_IN_CODIGO
                  AND  MVS.PRO_TAB_IN_CODIGO = PEST.PRO_TAB_IN_CODIGO
                  AND  MVS.PRO_PAD_IN_CODIGO = PEST.PRO_PAD_IN_CODIGO
                  AND  MVS.PRO_IN_CODIGO     = PEST.PRO_IN_CODIGO
                  AND  MVS.ALM_IN_CODIGO     = 4 --ALMOXARIFADO ACABADO
                  AND  MVS.LOC_IN_CODIGO     = 1 --LOCAL ACABADO
                  AND  MVS.NAT_ST_CODIGO     <> 'ND'),0) "Est. Des",
           --SALDO ATUAL: ALM:1 / LOC. 1
           NVL((SELECT NVL(SUM(MVS.MVS_RE_QUANTIDADE),0)
                FROM   MEGA.EST_MOVSUMARIZADO MVS
                WHERE  MVS.ORG_TAB_IN_CODIGO = PEST.ORG_TAB_IN_CODIGO
                  AND  MVS.ORG_PAD_IN_CODIGO = PEST.ORG_PAD_IN_CODIGO
                  AND  MVS.ORG_IN_CODIGO     = PEST.ORG_IN_CODIGO
                  AND  MVS.ORG_TAU_ST_CODIGO = PEST.ORG_TAU_ST_CODIGO
                  AND  MVS.FIL_IN_CODIGO     = PEST.FIL_IN_CODIGO
                  AND  MVS.PRO_TAB_IN_CODIGO = PEST.PRO_TAB_IN_CODIGO
                  AND  MVS.PRO_PAD_IN_CODIGO = PEST.PRO_PAD_IN_CODIGO
                  AND  MVS.PRO_IN_CODIGO     = PEST.PRO_IN_CODIGO
                  AND  MVS.ALM_IN_CODIGO     <> 4 --ALMOXARIFADO ACABADO
                  --AND  MVS.LOC_IN_CODIGO     = 1 --LOCAL ACABADO
                  AND  MVS.NAT_ST_CODIGO     <> 'ND'),0) "Est. Ori",
           --ALMOXARIFADO E LOCAL DESTINO
           4                                             ALM_IN_CODIGO,
           1                                             LOC_IN_CODIGO,
           'ACABADO'                                     "Almoxarifado",
           'PA010101'                                    "Localização"
    FROM   MEGA.EST_PRODUTOS        PRO,
           MEGA.EST_PROESTAT        PEST,
           MEGA.EST_ALMOXARIFADO    ALM,
           MEGA.EST_ALMOXLOCAL      LOC,
           (SELECT *
            FROM   MEGA.EST_PRODUTOLOCALIZA PL
            WHERE  PL.ALM_IN_CODIGO         = 4
              AND  PL.LOC_IN_CODIGO         = 1) PL,
          (
         SELECT PDV.ORG_IN_CODIGO, PDV.FIL_IN_CODIGO, ITP.PRO_TAB_IN_CODIGO, ITP.PRO_PAD_IN_CODIGO, ITP.PRO_IN_CODIGO,
                NVL(SUM((PPE.IPE_RE_QUANTIDADE - PPE.IPE_RE_QTDEFATURADA)),0) QTDE
          FROM   MEGA.VEN_PEDIDOVENDA     PDV,
                 MEGA.VEN_ITEMPEDIDOVENDA ITP,
                 MEGA.VEN_PEDPROGENTREGA  PPE
          WHERE  PDV.ORG_TAB_IN_CODIGO = ITP.ORG_TAB_IN_CODIGO
            AND  PDV.ORG_PAD_IN_CODIGO = ITP.ORG_PAD_IN_CODIGO
            AND  PDV.ORG_IN_CODIGO     = ITP.ORG_IN_CODIGO
            AND  PDV.ORG_TAU_ST_CODIGO = ITP.ORG_TAU_ST_CODIGO
            AND  PDV.SER_ST_CODIGO     = ITP.SER_ST_CODIGO
            AND  PDV.PED_IN_CODIGO     = ITP.PED_IN_CODIGO
            AND  ITP.ORG_TAB_IN_CODIGO = PPE.ORG_TAB_IN_CODIGO
            AND  ITP.ORG_PAD_IN_CODIGO = PPE.ORG_PAD_IN_CODIGO
            AND  ITP.ORG_IN_CODIGO     = PPE.ORG_IN_CODIGO
            AND  ITP.ORG_TAU_ST_CODIGO = PPE.ORG_TAU_ST_CODIGO
            AND  ITP.SER_ST_CODIGO     = PPE.SER_ST_CODIGO
            AND  ITP.PED_IN_CODIGO     = PPE.PED_IN_CODIGO
            AND  ITP.ITP_IN_SEQUENCIA  = PPE.ITP_IN_SEQUENCIA
            AND  PDV.PED_CH_SITUACAO   <> 'C'
            AND  PDV.PED_CH_SITUACAO   <> 'F'
            AND  PPE.IPE_CH_SITUACAO   <> 'C'
            AND  PPE.IPE_CH_SITUACAO   <> 'B'
            AND  ITP.ITP_ST_SITUACAO   <> 'F'
            AND  ITP.ITP_ST_SITUACAO   <> 'C'
            AND  PDV.ORG_TAB_IN_CODIGO = 53
            AND  PDV.ORG_PAD_IN_CODIGO = 1
            AND  PDV.ORG_IN_CODIGO     = 10
            AND  PDV.ORG_TAU_ST_CODIGO = 'G'
            AND  PDV.FIL_IN_CODIGO     = 100
            AND  ITP.PRO_TAB_IN_CODIGO = 100
            AND  PPE.IPE_RE_QUANTIDADE > PPE.IPE_RE_QTDEFATURADA
            GROUP BY PDV.ORG_IN_CODIGO, PDV.FIL_IN_CODIGO, ITP.PRO_TAB_IN_CODIGO, ITP.PRO_PAD_IN_CODIGO, ITP.PRO_IN_CODIGO
            ) SALDO_PEDIDO
    WHERE  PRO.PRO_TAB_IN_CODIGO = PEST.PRO_TAB_IN_CODIGO
      AND  PRO.PRO_PAD_IN_CODIGO = PEST.PRO_PAD_IN_CODIGO
      AND  PRO.PRO_IN_CODIGO     = PEST.PRO_IN_CODIGO
      AND  PEST.ORG_IN_CODIGO     = SALDO_PEDIDO.ORG_IN_CODIGO      (+)
      AND  PEST.FIL_IN_CODIGO     = SALDO_PEDIDO.FIL_IN_CODIGO      (+)
      AND  PEST.PRO_TAB_IN_CODIGO = SALDO_PEDIDO.PRO_TAB_IN_CODIGO  (+)
      AND  PEST.PRO_PAD_IN_CODIGO = SALDO_PEDIDO.PRO_PAD_IN_CODIGO  (+)
      AND  PEST.PRO_IN_CODIGO     = SALDO_PEDIDO.PRO_IN_CODIGO      (+)
      AND PRO.PRO_IN_CODIGO       = NVL(vPRODUTO, PRO.PRO_IN_CODIGO)
      AND  PEST.ORG_TAB_IN_CODIGO = PL.ORG_TAB_IN_CODIGO  (+)
      AND  PEST.ORG_PAD_IN_CODIGO = PL.ORG_PAD_IN_CODIGO  (+)
      AND  PEST.ORG_IN_CODIGO     = PL.ORG_IN_CODIGO      (+)
      AND  PEST.ORG_TAU_ST_CODIGO = PL.ORG_TAU_ST_CODIGO  (+)
      AND  PEST.FIL_IN_CODIGO     = PL.FIL_IN_CODIGO      (+)
      AND  PEST.PRO_TAB_IN_CODIGO = PL.PRO_TAB_IN_CODIGO  (+)
      AND  PEST.PRO_PAD_IN_CODIGO = PL.PRO_PAD_IN_CODIGO  (+)
      AND  PEST.PRO_IN_CODIGO     = PL.PRO_IN_CODIGO      (+)
      AND  PL.ALM_TAB_IN_CODIGO   = ALM.ALM_TAB_IN_CODIGO (+)
      AND  PL.ALM_PAD_IN_CODIGO   = ALM.ALM_PAD_IN_CODIGO (+)
      AND  PL.ALM_IN_CODIGO       = ALM.ALM_IN_CODIGO     (+)
      AND  PL.ALM_TAB_IN_CODIGO   = LOC.ALM_TAB_IN_CODIGO (+)
      AND  PL.ALM_PAD_IN_CODIGO   = LOC.ALM_PAD_IN_CODIGO (+)
      AND  PL.ALM_IN_CODIGO       = LOC.ALM_IN_CODIGO     (+)
      AND  PL.LOC_IN_CODIGO       = LOC.LOC_IN_CODIGO     (+)
      AND  (
            NVL(PL.PRL_RE_MINIMO,0) > 0 OR
            NVL(SALDO_PEDIDO.QTDE,0) > 0
           )
      --ESTOQUE MÍNIMO OU 0, MAIOR QUE (SALDO ESTOQUE NO DESTINO + QTDE EMPENHADA EM PEDIDO DE VENDA)
      AND  NVL(PL.PRL_RE_MINIMO,0) > (
                                      --SALDO EM ESTOQUE
                                      NVL((SELECT NVL(SUM(MVS.MVS_RE_QUANTIDADE),0)
                                              FROM   MEGA.EST_MOVSUMARIZADO MVS
                                              WHERE  MVS.ORG_TAB_IN_CODIGO = PEST.ORG_TAB_IN_CODIGO
                                                AND  MVS.ORG_PAD_IN_CODIGO = PEST.ORG_PAD_IN_CODIGO
                                                AND  MVS.ORG_IN_CODIGO     = PEST.ORG_IN_CODIGO
                                                AND  MVS.ORG_TAU_ST_CODIGO = PEST.ORG_TAU_ST_CODIGO
                                                AND  MVS.FIL_IN_CODIGO     = PEST.FIL_IN_CODIGO
                                                AND  MVS.PRO_TAB_IN_CODIGO = PEST.PRO_TAB_IN_CODIGO
                                                AND  MVS.PRO_PAD_IN_CODIGO = PEST.PRO_PAD_IN_CODIGO
                                                AND  MVS.PRO_IN_CODIGO     = PEST.PRO_IN_CODIGO
                                                AND  MVS.ALM_IN_CODIGO     = 4 -- ALMOXARIFADO ACABADO
                                                AND  MVS.LOC_IN_CODIGO     = 1 -- LOCAL ACABADO
                                                AND  MVS.NAT_ST_CODIGO     <> 'ND'),0) -
                                       --SALDO EM PEDIDO DE VENDA
                                       NVL(SALDO_PEDIDO.QTDE,0)
                                      )
                                      )T
                                     WHERE ((T."Estoque Mínimo" +  T."Req.")-T."Est. Des") > 0
                                     ;
     END IF;
  END;
   PROCEDURE P_CRUD_TRANSF(pUSUARIO NUMBER, pID NUMBER, pDESCRICAO VARCHAR2, pTIPO VARCHAR2,
    pAMXORI NUMBER,
    pLOCORI NUMBER,
    pAMXDES NUMBER,
    pLOCDES NUMBER,
    pRESULT OUT SYS_REFCURSOR)IS
    vID NUMBER;
    vEXISTE NUMBER;
    vRETORNO VARCHAR2(4000);
    vQTDE NUMBER;
    vSALDO_INSUFICIENTE VARCHAR2(4000);
  BEGIN
   IF pTIPO = 'D' THEN -- EXCLUI A REQUISIÇÃO
     -- VERIFICA SE JA FOI ENVIADA
     BEGIN
       SELECT COUNT(*)
       INTO vEXISTE
       FROM CCS_TB_TRANSF_APT_CAPA T WHERE T.TRC_IN_CODIGO = pID
       AND NVL(T.TRC_BO_ENVIADO,'N') = 'N';
     END;
     IF vEXISTE = 0 THEN
       OPEN pRESULT FOR
       SELECT 'ERRO' RETORNO,
            'Essa requisição já foi enviada! Não é possível excluir!' MSG
            FROM DUAL;
       RETURN;
     END IF;
     DELETE FROM CCS_TB_TRANSF_APT_CAPA T WHERE T.TRC_IN_CODIGO = pID
     AND NVL(T.TRC_BO_ENVIADO,'N') = 'N';
     OPEN pRESULT FOR
     SELECT 'OK' RETORNO,
            '' MSG,
            vID CODIGO
            FROM DUAL;
     RETURN;
   ELSIF pTIPO = 'I' THEN
    INSERT INTO CCS_TB_TRANSF_APT_CAPA(
                                       TRC_DT_DATA,
                                       TRC_ST_DESCRICAO,
                                       TRC_BO_ENVIADO,
                                       TRC_ST_RECEBIDO,
                                       USU_IN_CODIGO_CRIACAO,
                                       ALM_TAB_IN_CODIGO_ORI,
                                       ALM_PAD_IN_CODIGO_ORI,
                                       ALM_IN_CODIGO_ORI,
                                       LOC_IN_CODIGO_ORI,
                                       ALM_TAB_IN_CODIGO_DES,
                                       ALM_PAD_IN_CODIGO_DES,
                                       ALM_IN_CODIGO_DES,
                                       LOC_IN_CODIGO_DES
                                     )
                                     VALUES(
                                        SYSDATE,
                                        pDESCRICAO,
                                        'N',
                                        'N',
                                        pUSUARIO,
                                        105,1,pAMXORI, pLOCORI,
                                        105,1,pAMXDES, pLOCDES
                                       ) RETURNING TRC_IN_CODIGO INTO vID;
    OPEN pRESULT FOR
    SELECT 'OK' RETORNO,
           '' MSG,
           vID CODIGO
           FROM DUAL;
           RETURN;
  ELSIF pTIPO = 'ENV' THEN
  -- VERIFICA SE POSSUI ITENS
  BEGIN
    SELECT COUNT(*)
    INTO vEXISTE
    FROM CCS_TB_TRANSF_APT_ITENS I WHERE I.TRC_IN_CODIGO = pID;
  END;
   IF vEXISTE = 0 THEN
      OPEN pRESULT FOR
      SELECT 'ERRO' RETORNO,
             'Esse Ressuprimento não possui itens!' MSG
             FROM DUAL;
      RETURN;
    END IF;
  -- VARIFICA SE A CAPA JA FOI ENVIADA
    BEGIN
      SELECT COUNT(*)
      INTO vEXISTE
      FROM CCS_TB_TRANSF_APT_CAPA C
      WHERE C.TRC_BO_ENVIADO = 'N'
      AND C.TRC_IN_CODIGO = pID;
    END;
    IF vEXISTE = 0 THEN
      OPEN pRESULT FOR
      SELECT 'ERRO' RETORNO,
             'Esse Ressuprimento já foi enviado!' MSG
             FROM DUAL;
      RETURN;
    END IF;
     vSALDO_INSUFICIENTE:= null;
     -- VERIFICA SE OS ITENS POSSUEM ESTOQUE ANTES DE TRANSFERIR
     FOR C IN (SELECT I.*, P.PRO_ST_ALTERNATIVO, P.PRO_ST_DESCRICAO FROM CCS_TB_TRANSF_APT_ITENS I, EST_PRODUTOS P
       WHERE I.TRC_IN_CODIGO = pID
       AND NVL(I.TRI_BO_ENVIADO,'N') = 'N'
       AND I.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO
       AND I.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO
       AND I.PRO_IN_CODIGO     = P.PRO_IN_CODIGO
       )
      LOOP
      BEGIN
        SELECT NVL(SUM(M.MVS_RE_QUANTIDADE),0)
        INTO vQTDE
        FROM EST_MOVSUMARIZADO M
        WHERE M.PRO_IN_CODIGO = C.PRO_IN_CODIGO
        AND M.ALM_IN_CODIGO = C.ALM_IN_CODIGO_ORI
        AND M.LOC_IN_CODIGO = C.LOC_IN_CODIGO_ORI
        AND M.NAT_ST_CODIGO = 'DP'
        AND M.MVS_RE_QUANTIDADE >= C.TRI_RE_QTDE;
      END;
        IF vQTDE <= 0 THEN
          vSALDO_INSUFICIENTE:= vSALDO_INSUFICIENTE ||
          chr(13) || 'Id Mega: ' || C.PRO_IN_CODIGO || chr(13) || 'Alternativo: ' || c.PRO_ST_ALTERNATIVO
          || chr(13) || 'Produto: ' || C.PRO_ST_DESCRICAO || chr(13) || 'Saldo: ' || vQTDE || chr(13);
        END IF;
      END LOOP;
      IF vSALDO_INSUFICIENTE IS NOT NULL THEN
         OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 'O itens abaixo não possuem saldo suficiente em estoque!' || vSALDO_INSUFICIENTE MSG
               FROM DUAL;
               RETURN;
      END IF;
    -- VARRENDO ITENS PARA TRANSFERIR
    FOR C IN (SELECT *FROM CCS_TB_TRANSF_APT_ITENS I
      WHERE I.TRC_IN_CODIGO = pID
      AND NVL(I.TRI_BO_ENVIADO,'N') = 'N'
      ORDER BY I.PRO_IN_CODIGO)
      LOOP
       P_MOVIMENTA_ESTOQUE_RESSUP(pOPERACAO   => 15,
                                  pFILIAL     => 100,
                                  pPRODUTO    => C.PRO_IN_CODIGO,
                                  pAMX_ORI    => C.ALM_IN_CODIGO_ORI,
                                  pLOC_ORI    => C.LOC_IN_CODIGO_ORI,
                                  pAMX_DES    => 16, -- ALMOXARIFADO TEMPORARIO DE TRANSFERENCIA
                                  pLOC_DES    => 1, -- LOC TEMPORARIO DE TRANSFERENCIA
                                  pDOCUMENTO  => pID,
                                  pQUANTIDADE => C.TRI_RE_QTDE,
                                  pOBSERVACAO => C.TRI_ST_OBS,
                                  pUSUARIO    => pUSUARIO,
                                  pRESULT     => vRETORNO);
        IF vRETORNO <> 'OK' THEN
          ROLLBACK;
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 vRETORNO MSG
               FROM DUAL;
               RETURN;
        END IF;
          UPDATE CCS_TB_TRANSF_APT_ITENS IT
          SET IT.USU_IN_CODIGO_ENVIO = pUSUARIO
             ,IT.TRI_BO_ENVIADO = 'S'
             ,IT.TRI_DT_ENVIO = SYSDATE
          WHERE IT.TRI_IN_CODIGO = C.TRI_IN_CODIGO;
      END LOOP;
      UPDATE CCS_TB_TRANSF_APT_CAPA E
      SET E.TRC_BO_ENVIADO = 'S'
         ,E.USU_IN_CODIGO_ENVIO = pUSUARIO
         ,E.TRC_DT_DATA_ENVIO = SYSDATE
      WHERE E.TRC_IN_CODIGO = pID;
      OPEN pRESULT FOR
      SELECT 'OK' RETORNO,
             'Operação realizada com sucesso' RETORNO
      FROM DUAL;
      RETURN;
  END IF;
  END;
  PROCEDURE P_CRUD_TRANSF(pUSUARIO NUMBER, pID NUMBER, pDESCRICAO VARCHAR2, pTIPO VARCHAR2,
    pAMXORI NUMBER,
    pLOCORI NUMBER,
    pAMXDES NUMBER,
    pLOCDES NUMBER,
    pUSO_CONSUMO VARCHAR2,
    pRESULT OUT SYS_REFCURSOR)IS
    vID NUMBER;
    vEXISTE NUMBER;
    vRETORNO VARCHAR2(4000);
    vQTDE NUMBER;
    vSALDO_INSUFICIENTE VARCHAR2(4000);
  BEGIN
   IF pTIPO = 'D' THEN -- EXCLUI A REQUISIÇÃO
     -- VERIFICA SE JA FOI ENVIADA
     BEGIN
       SELECT COUNT(*)
       INTO vEXISTE
       FROM CCS_TB_TRANSF_APT_CAPA T WHERE T.TRC_IN_CODIGO = pID
       AND NVL(T.TRC_BO_ENVIADO,'N') = 'N';
     END;
     IF vEXISTE = 0 THEN
       OPEN pRESULT FOR
       SELECT 'ERRO' RETORNO,
            'Essa requisição já foi enviada! Não é possível excluir!' MSG
            FROM DUAL;
       RETURN;
     END IF;
     DELETE FROM CCS_TB_TRANSF_APT_CAPA T WHERE T.TRC_IN_CODIGO = pID
     AND NVL(T.TRC_BO_ENVIADO,'N') = 'N';
     OPEN pRESULT FOR
     SELECT 'OK' RETORNO,
            '' MSG,
            vID CODIGO
            FROM DUAL;
     RETURN;
   ELSIF pTIPO = 'I' THEN
    INSERT INTO CCS_TB_TRANSF_APT_CAPA(
                                       TRC_DT_DATA,
                                       TRC_ST_DESCRICAO,
                                       TRC_BO_ENVIADO,
                                       TRC_ST_RECEBIDO,
                                       USU_IN_CODIGO_CRIACAO,
                                       ALM_TAB_IN_CODIGO_ORI,
                                       ALM_PAD_IN_CODIGO_ORI,
                                       ALM_IN_CODIGO_ORI,
                                       LOC_IN_CODIGO_ORI,
                                       ALM_TAB_IN_CODIGO_DES,
                                       ALM_PAD_IN_CODIGO_DES,
                                       ALM_IN_CODIGO_DES,
                                       LOC_IN_CODIGO_DES,
                                       TRC_BO_USO_CONSUMO
                                     )
                                     VALUES(
                                        SYSDATE,
                                        pDESCRICAO,
                                        'N',
                                        'N',
                                        pUSUARIO,
                                        105,1,pAMXORI, pLOCORI,
                                        105,1,pAMXDES, pLOCDES,
                                        pUSO_CONSUMO
                                       ) RETURNING TRC_IN_CODIGO INTO vID;
    OPEN pRESULT FOR
    SELECT 'OK' RETORNO,
           '' MSG,
           vID CODIGO
           FROM DUAL;
           RETURN;
  ELSIF pTIPO = 'ENV' THEN
  -- VERIFICA SE POSSUI ITENS
  BEGIN
    SELECT COUNT(*)
    INTO vEXISTE
    FROM CCS_TB_TRANSF_APT_ITENS I WHERE I.TRC_IN_CODIGO = pID;
  END;
   IF vEXISTE = 0 THEN
      OPEN pRESULT FOR
      SELECT 'ERRO' RETORNO,
             'Esse Ressuprimento não possui itens!' MSG
             FROM DUAL;
      RETURN;
    END IF;
  -- VARIFICA SE A CAPA JA FOI ENVIADA
    BEGIN
      SELECT COUNT(*)
      INTO vEXISTE
      FROM CCS_TB_TRANSF_APT_CAPA C
      WHERE C.TRC_BO_ENVIADO = 'N'
      AND C.TRC_IN_CODIGO = pID;
    END;
    IF vEXISTE = 0 THEN
      OPEN pRESULT FOR
      SELECT 'ERRO' RETORNO,
             'Esse Ressuprimento já foi enviado!' MSG
             FROM DUAL;
      RETURN;
    END IF;
     vSALDO_INSUFICIENTE:= null;
     -- VERIFICA SE OS ITENS POSSUEM ESTOQUE ANTES DE TRANSFERIR
     FOR C IN (SELECT I.*, P.PRO_ST_ALTERNATIVO, P.PRO_ST_DESCRICAO FROM CCS_TB_TRANSF_APT_ITENS I, EST_PRODUTOS P
       WHERE I.TRC_IN_CODIGO = pID
       AND NVL(I.TRI_BO_ENVIADO,'N') = 'N'
       AND I.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO
       AND I.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO
       AND I.PRO_IN_CODIGO     = P.PRO_IN_CODIGO
       )
      LOOP
      BEGIN
        SELECT NVL(SUM(M.MVS_RE_QUANTIDADE),0)
        INTO vQTDE
        FROM EST_MOVSUMARIZADO M
        WHERE M.PRO_IN_CODIGO = C.PRO_IN_CODIGO
        AND M.ALM_IN_CODIGO = C.ALM_IN_CODIGO_ORI
        AND M.LOC_IN_CODIGO = C.LOC_IN_CODIGO_ORI
        AND M.NAT_ST_CODIGO = 'DP'
        AND M.MVS_RE_QUANTIDADE >= C.TRI_RE_QTDE;
      END;
        IF vQTDE <= 0 THEN
          vSALDO_INSUFICIENTE:= vSALDO_INSUFICIENTE ||
          chr(13) || 'Id Mega: ' || C.PRO_IN_CODIGO || chr(13) || 'Alternativo: ' || c.PRO_ST_ALTERNATIVO
          || chr(13) || 'Produto: ' || C.PRO_ST_DESCRICAO || chr(13) || 'Saldo: ' || vQTDE || chr(13);
        END IF;
      END LOOP;
      IF vSALDO_INSUFICIENTE IS NOT NULL THEN
         OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 'O itens abaixo não possuem saldo suficiente em estoque!' || vSALDO_INSUFICIENTE MSG
               FROM DUAL;
               RETURN;
      END IF;
    -- VARRENDO ITENS PARA TRANSFERIR
    FOR C IN (SELECT *FROM CCS_TB_TRANSF_APT_ITENS I
      WHERE I.TRC_IN_CODIGO = pID
      AND NVL(I.TRI_BO_ENVIADO,'N') = 'N'
      ORDER BY I.PRO_IN_CODIGO)
      LOOP
       P_MOVIMENTA_ESTOQUE_RESSUP(pOPERACAO   => 15,
                                  pFILIAL     => 100,
                                  pPRODUTO    => C.PRO_IN_CODIGO,
                                  pAMX_ORI    => C.ALM_IN_CODIGO_ORI,
                                  pLOC_ORI    => C.LOC_IN_CODIGO_ORI,
                                  pAMX_DES    => 16, -- ALMOXARIFADO TEMPORARIO DE TRANSFERENCIA
                                  pLOC_DES    => 1, -- LOC TEMPORARIO DE TRANSFERENCIA
                                  pDOCUMENTO  => pID,
                                  pQUANTIDADE => C.TRI_RE_QTDE,
                                  pOBSERVACAO => C.TRI_ST_OBS,
                                  pUSUARIO    => pUSUARIO,
                                  pRESULT     => vRETORNO);
        IF vRETORNO <> 'OK' THEN
          ROLLBACK;
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 vRETORNO MSG
               FROM DUAL;
               RETURN;
        END IF;
          UPDATE CCS_TB_TRANSF_APT_ITENS IT
          SET IT.USU_IN_CODIGO_ENVIO = pUSUARIO
             ,IT.TRI_BO_ENVIADO = 'S'
             ,IT.TRI_DT_ENVIO = SYSDATE
          WHERE IT.TRI_IN_CODIGO = C.TRI_IN_CODIGO;
      END LOOP;
      UPDATE CCS_TB_TRANSF_APT_CAPA E
      SET E.TRC_BO_ENVIADO = 'S'
         ,E.USU_IN_CODIGO_ENVIO = pUSUARIO
         ,E.TRC_DT_DATA_ENVIO = SYSDATE
      WHERE E.TRC_IN_CODIGO = pID;
      OPEN pRESULT FOR
      SELECT 'OK' RETORNO,
             'Operação realizada com sucesso' RETORNO
      FROM DUAL;
      RETURN;
  END IF;
  END;
  PROCEDURE P_GET_TRANSF_CAPA(pUSUARIO NUMBER, pDOCUMENTO NUMBER, pENV_REC VARCHAR2, pENCERRADAS VARCHAR2, pRESULT OUT SYS_REFCURSOR)IS
  BEGIN
  IF pENV_REC = 'ENV' THEN
  OPEN pRESULT FOR
    SELECT C.TRC_IN_CODIGO "Código",
           C.TRC_DT_DATA "Data",
           C.TRC_ST_DESCRICAO "Descrição",
           '(' || LO.ALM_IN_CODIGO || ')' || AO.ALM_ST_ALMOXAR || ' - (' || LO.LOC_IN_CODIGO || ')' || LO.LOC_ST_NOME "Origem",
           '(' || LD.ALM_IN_CODIGO || ')' || AD.ALM_ST_ALMOXAR || ' - (' || LD.LOC_IN_CODIGO || ')' || LD.LOC_ST_NOME "Destino",
           C.TRC_BO_ENVIADO "Encerrado",
           UC.GRU_IN_CODIGO || ' - ' || UC.GRU_ST_NOMECOMPLETO "Usuário que criou",
           UE.GRU_IN_CODIGO || ' - ' || UE.GRU_ST_NOMECOMPLETO "Usuário que enviou",
           (
             SELECT LISTAGG(DISTINCT UI.GRU_IN_CODIGO || ' - ' || UI.GRU_ST_NOMECOMPLETO, '/')
             FROM CCS_TB_TRANSF_APT_ITENS I, GLO_GRUPO_USUARIO UI
             WHERE I.TRC_IN_CODIGO = C.TRC_IN_CODIGO
             AND I.USU_IN_CODIGO_RECEB = UI.GRU_IN_CODIGO
           ) "Usuário que recebeu"
    FROM CCS_TB_TRANSF_APT_CAPA C
    , EST_ALMOXARIFADO AO, EST_ALMOXLOCAL LO --ORIGEM
    , EST_ALMOXARIFADO AD, EST_ALMOXLOCAL LD -- DESTINO
    , GLO_GRUPO_USUARIO UC -- USUARIO QUE CRIOU
    , GLO_GRUPO_USUARIO UE -- USUARIO QUE ENVIOU
    WHERE C.TRC_BO_ENVIADO = pENCERRADAS
    AND C.TRC_IN_CODIGO = NVL(pDOCUMENTO, C.TRC_IN_CODIGO)
    AND C.ALM_TAB_IN_CODIGO_ORI = LO.ALM_TAB_IN_CODIGO (+)
    AND C.ALM_PAD_IN_CODIGO_ORI = LO.ALM_PAD_IN_CODIGO (+)
    AND C.ALM_IN_CODIGO_ORI     = LO.ALM_IN_CODIGO     (+)
    AND C.LOC_IN_CODIGO_ORI     = LO.LOC_IN_CODIGO     (+)
    AND C.ALM_TAB_IN_CODIGO_DES = LD.ALM_TAB_IN_CODIGO (+)
    AND C.ALM_PAD_IN_CODIGO_DES = LD.ALM_PAD_IN_CODIGO (+)
    AND C.ALM_IN_CODIGO_DES     = LD.ALM_IN_CODIGO     (+)
    AND C.LOC_IN_CODIGO_DES     = LD.LOC_IN_CODIGO     (+)
    AND LO.ALM_TAB_IN_CODIGO    = AO.ALM_TAB_IN_CODIGO (+)
    AND LO.ALM_PAD_IN_CODIGO    = AO.ALM_PAD_IN_CODIGO (+)
    AND LO.ALM_IN_CODIGO        = AO.ALM_IN_CODIGO     (+)
    AND LD.ALM_TAB_IN_CODIGO    = AD.ALM_TAB_IN_CODIGO (+)
    AND LD.ALM_PAD_IN_CODIGO    = AD.ALM_PAD_IN_CODIGO (+)
    AND LD.ALM_IN_CODIGO        = AD.ALM_IN_CODIGO     (+)
    AND C.USU_IN_CODIGO_CRIACAO = UC.GRU_IN_CODIGO     (+)
    AND C.USU_IN_CODIGO_ENVIO   = UE.GRU_IN_CODIGO     (+)
    ORDER BY C.TRC_IN_CODIGO DESC;
  ELSE
    OPEN pRESULT FOR
    SELECT CA.TRC_IN_CODIGO "Código",
           CA.TRC_DT_DATA "Data",
           CA.TRC_ST_DESCRICAO "Descrição",
           '(' || LO.ALM_IN_CODIGO || ')' || AO.ALM_ST_ALMOXAR || ' - (' || LO.LOC_IN_CODIGO || ')' || LO.LOC_ST_NOME "Origem",
           '(' || LD.ALM_IN_CODIGO || ')' || AD.ALM_ST_ALMOXAR || ' - (' || LD.LOC_IN_CODIGO || ')' || LD.LOC_ST_NOME "Destino",
           CA.TRC_BO_ENVIADO "Encerrado",
           UC.GRU_IN_CODIGO || ' - ' || UC.GRU_ST_NOMECOMPLETO "Usuário que criou",
           UE.GRU_IN_CODIGO || ' - ' || UE.GRU_ST_NOMECOMPLETO "Usuário que enviou",
           (
             SELECT LISTAGG(DISTINCT UI.GRU_IN_CODIGO || ' - ' || UI.GRU_ST_NOMECOMPLETO, '/')
             FROM CCS_TB_TRANSF_APT_ITENS I, GLO_GRUPO_USUARIO UI
             WHERE I.TRC_IN_CODIGO = CA.TRC_IN_CODIGO
             AND I.USU_IN_CODIGO_RECEB = UI.GRU_IN_CODIGO
           ) "Usuário que recebeu",
           (
           select max(i.tri_dt_receb)
           from CCS_TB_TRANSF_APT_ITENS i
           where i.trc_in_codigo = ca.trc_in_codigo
           and i.tri_dt_receb is not null
           ) "Data Recebimento"
    FROM CCS_TB_TRANSF_APT_CAPA CA
         , EST_ALMOXARIFADO AO, EST_ALMOXLOCAL LO --ORIGEM
         , EST_ALMOXARIFADO AD, EST_ALMOXLOCAL LD -- DESTINO
         , GLO_GRUPO_USUARIO UC -- USUARIO QUE CRIOU
         , GLO_GRUPO_USUARIO UE -- USUARIO QUE ENVIOU
    WHERE CA.TRC_BO_ENVIADO = 'S'
    AND CA.TRC_ST_RECEBIDO = pENCERRADAS
    AND CA.TRC_IN_CODIGO = NVL(pDOCUMENTO, CA.TRC_IN_CODIGO)
    AND CA.ALM_TAB_IN_CODIGO_ORI = LO.ALM_TAB_IN_CODIGO (+)
    AND CA.ALM_PAD_IN_CODIGO_ORI = LO.ALM_PAD_IN_CODIGO (+)
    AND CA.ALM_IN_CODIGO_ORI     = LO.ALM_IN_CODIGO     (+)
    AND CA.LOC_IN_CODIGO_ORI     = LO.LOC_IN_CODIGO     (+)
    AND CA.ALM_TAB_IN_CODIGO_DES = LD.ALM_TAB_IN_CODIGO (+)
    AND CA.ALM_PAD_IN_CODIGO_DES = LD.ALM_PAD_IN_CODIGO (+)
    AND CA.ALM_IN_CODIGO_DES     = LD.ALM_IN_CODIGO     (+)
    AND CA.LOC_IN_CODIGO_DES     = LD.LOC_IN_CODIGO     (+)
    AND LO.ALM_TAB_IN_CODIGO    = AO.ALM_TAB_IN_CODIGO  (+)
    AND LO.ALM_PAD_IN_CODIGO    = AO.ALM_PAD_IN_CODIGO  (+)
    AND LO.ALM_IN_CODIGO        = AO.ALM_IN_CODIGO      (+)
    AND LD.ALM_TAB_IN_CODIGO    = AD.ALM_TAB_IN_CODIGO  (+)
    AND LD.ALM_PAD_IN_CODIGO    = AD.ALM_PAD_IN_CODIGO  (+)
    AND LD.ALM_IN_CODIGO        = AD.ALM_IN_CODIGO      (+)
    AND CA.USU_IN_CODIGO_CRIACAO = UC.GRU_IN_CODIGO     (+)
    AND CA.USU_IN_CODIGO_ENVIO   = UE.GRU_IN_CODIGO     (+)
    ORDER BY CA.TRC_IN_CODIGO DESC;
  END IF;
  END;
  PROCEDURE P_CRUD_TRANSF_ITEM(
       pUSUARIO NUMBER,
       pID NUMBER,
       pIDCAPA NUMBER,
       pTIPO VARCHAR2,
       pPRODUTO NUMBER,
       pAMXORI NUMBER,
       pLOCORI NUMBER,
       pAMXDES NUMBER,
       pLOCDES NUMBER,
       pQTDE NUMBER,
       pOBS VARCHAR2 ,
       pRESULT OUT SYS_REFCURSOR)IS
    vID NUMBER;
    vEXISTE NUMBER;
    vAMXORI NUMBER;
    vLOCORI NUMBER;
    vAMXDES NUMBER;
    vLOCDES NUMBER;
  BEGIN
   -- VERIFICA SE A CAPA JA ESTA ENCERRADA
   BEGIN
     SELECT COUNT(*)
     INTO vEXISTE
     FROM CCS_TB_TRANSF_APT_CAPA C
     WHERE C.TRC_IN_CODIGO = pIDCAPA
     AND C.TRC_BO_ENVIADO = 'S';
   END;
   IF vEXISTE > 0 THEN
      OPEN pRESULT FOR
      SELECT 'ERRO' RETORNO,
             'Essa transferência já foi encerrada!' MSG
             FROM DUAL;
      RETURN;
   END IF;
   IF pTIPO = 'I' THEN
     -- VERIFICA SE A CAPA ESTA MARCADA COMO USO E CONSUMO
     BEGIN
       SELECT COUNT(*)
       INTO vEXISTE
       FROM CCS_TB_TRANSF_APT_CAPA C
       WHERE C.TRC_IN_CODIGO = pIDCAPA
       AND NVL(C.TRC_BO_USO_CONSUMO,'N') = 'S';
     END;
     IF vEXISTE > 0 THEN
       -- VERIFICA SE O PRODUTO ESTA MARCADO COMO USO E CONSUMO
       BEGIN
         SELECT COUNT(*)
         INTO vEXISTE
         FROM EST_PRODUTOSCMPESP E
         WHERE E.PRO_IN_CODIGO = pPRODUTO
         --AND NVL(E.PRO_BO_USO_CONSUMO_APT,'N') = 'S'
         ;
       END;
       IF vEXISTE = 0 THEN
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 'Esse produto não está marcado para uso e consumo!' MSG
                 FROM DUAL;
          RETURN;
       END IF;
     END IF;
    -- VERIFICA SE O PRODUTO JA FOI INSERIDO
    BEGIN
       SELECT COUNT(*)
       INTO vEXISTE
       FROM CCS_TB_TRANSF_APT_ITENS E
       WHERE E.TRC_IN_CODIGO = pIDCAPA
       AND E.PRO_IN_CODIGO = pPRODUTO;
    END;
    IF vEXISTE > 0 THEN
      OPEN pRESULT FOR
      SELECT 'ERRO' RETORNO,
             'Esse produto já foi inserido' MSG
             FROM DUAL;
      RETURN;
    END IF;
    -- valida se existe almx x loc origem
    /*BEGIN
      SELECT COUNT(*)
      INTO vEXISTE
      FROM EST_ALMOXLOCAL E
      WHERE E.ALM_IN_CODIGO = pAMXORI
      AND E.LOC_IN_CODIGO = pLOCORI;
    END;
    IF vEXISTE = 0 THEN
      OPEN pRESULT FOR
      SELECT 'ERRO' RETORNO,
             'Almoxarifado ' || pAMXORI || ' e localização ' || pLOCORI || ' de origem não existe.'  MSG
             FROM DUAL;
      RETURN;
    END IF;
     -- valida se existe almx x loc destino
    BEGIN
      SELECT COUNT(*)
      INTO vEXISTE
      FROM EST_ALMOXLOCAL E
      WHERE E.ALM_IN_CODIGO = pAMXDES
      AND E.LOC_IN_CODIGO = pLOCDES;
    END;
    IF vEXISTE = 0 THEN
      OPEN pRESULT FOR
      SELECT 'ERRO' RETORNO,
             'Almoxarifado ' || pAMXDES || ' e localização ' || pLOCDES || ' de destino não existe.'  MSG
             FROM DUAL;
      RETURN;
    END IF;*/
    -- RECUPERA AMX/LOC DA CAPA
    BEGIN
      SELECT T.ALM_IN_CODIGO_ORI, T.LOC_IN_CODIGO_ORI, T.ALM_IN_CODIGO_DES, T.LOC_IN_CODIGO_DES
      INTO   vAMXORI            , vLOCORI            , vAMXDES            , vLOCDES
      FROM CCS_TB_TRANSF_APT_CAPA T
      WHERE T.TRC_IN_CODIGO = pIDCAPA;
    END;
    IF vAMXORI IS NULL OR vAMXDES IS NULL THEN
      OPEN pRESULT FOR
      SELECT 'ERRO' RETORNO,
             'Não foi definido os almoxarifados e localizações na capa da requisição! Verifique se o aplicativo está atualizado e crie uma nova requisição'  MSG
             FROM DUAL;
      RETURN;
    END IF;
    INSERT INTO CCS_TB_TRANSF_APT_ITENS(TRC_IN_CODIGO,
                                        TRI_RE_QTDE,
                                        PRO_TAB_IN_CODIGO,
                                        PRO_PAD_IN_CODIGO,
                                        PRO_IN_CODIGO,
                                        ALM_IN_CODIGO_ORI  ,
                                        LOC_IN_CODIGO_ORI  ,
                                        ALM_IN_CODIGO_DES  ,
                                        LOC_IN_CODIGO_DES  ,
                                        TRI_BO_ENVIADO,
                                        TRI_BO_RECEBIDO,
                                        TRI_ST_OBS
                                        )
                                        VALUES(
                                        pIDCAPA,
                                        pQTDE,
                                        100,
                                        1,
                                        pPRODUTO,
                                        vAMXORI,
                                        vLOCORI,
                                        vAMXDES,
                                        vLOCDES,
                                        'N',
                                        'N',
                                        pOBS
                                        );
    OPEN pRESULT FOR
    SELECT 'OK' RETORNO,
           '' MSG,
           vID CODIGO
           FROM DUAL;
  ELSE
    DELETE FROM CCS_TB_TRANSF_APT_ITENS I WHERE I.TRI_IN_CODIGO = pID
    AND I.TRI_BO_ENVIADO = 'N';
    OPEN pRESULT FOR
    SELECT 'OK' RETORNO,
           '' MSG,
           vID CODIGO
           FROM DUAL;
  END IF;
  END;
  PROCEDURE P_GET_TRANSF_ITEM(pDOCUMENTO NUMBER, pENV_REC VARCHAR2, pRESULT OUT SYS_REFCURSOR)IS
  BEGIN
    IF pENV_REC = 'ENV' THEN
    OPEN pRESULT FOR
      SELECT I.TRI_IN_CODIGO "Id",
             P.PRO_IN_CODIGO "Id Produto",
             P.PRO_ST_ALTERNATIVO "Alternativo",
             P.PRO_ST_DESCRICAO "Produto",
             I.TRI_RE_QTDE "Qtde",
             I.ALM_IN_CODIGO_ORI "Amx Origem",
             AO.ALM_ST_ALMOXAR "Amx Descr Origem",
             LO.LOC_IN_CODIGO "Loc Origem",
             LO.LOC_ST_NOME "Loc Descr Origem",
             I.ALM_IN_CODIGO_DES "Amx Destino",
             AD.ALM_ST_ALMOXAR "Amx Descr Destino",
             LD.LOC_IN_CODIGO "Loc Destino",
             LD.LOC_ST_NOME "Loc Descr Destino"
      FROM CCS_TB_TRANSF_APT_ITENS I, EST_PRODUTOS P
      , EST_ALMOXARIFADO AO, EST_ALMOXLOCAL LO
      , EST_ALMOXARIFADO AD, EST_ALMOXLOCAL LD
      WHERE 0=0
--      AND I.TRI_BO_RECEBIDO = 'N'
      AND I.TRC_IN_CODIGO = pDOCUMENTO
      AND I.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO
      AND I.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO
      AND I.PRO_IN_CODIGO     = P.PRO_IN_CODIGO
      -- AMX LOC ORIGEM
      AND AO.ALM_IN_CODIGO     = I.ALM_IN_CODIGO_ORI
      AND AO.ALM_TAB_IN_CODIGO = 105
      AND AO.ALM_PAD_IN_CODIGO = 1
      AND LO.ALM_TAB_IN_CODIGO = AO.ALM_TAB_IN_CODIGO
      AND LO.ALM_PAD_IN_CODIGO = AO.ALM_PAD_IN_CODIGO
      AND LO.ALM_IN_CODIGO     = AO.ALM_IN_CODIGO
      AND LO.LOC_IN_CODIGO     = I.LOC_IN_CODIGO_ORI
      -- AMX LOC DESTINO
      AND AD.ALM_IN_CODIGO     = I.ALM_IN_CODIGO_DES
      AND AD.ALM_TAB_IN_CODIGO = 105
      AND AD.ALM_PAD_IN_CODIGO = 1
      AND LD.ALM_TAB_IN_CODIGO = AD.ALM_TAB_IN_CODIGO
      AND LD.ALM_PAD_IN_CODIGO = AD.ALM_PAD_IN_CODIGO
      AND LD.ALM_IN_CODIGO     = AD.ALM_IN_CODIGO
      AND LD.LOC_IN_CODIGO     = I.LOC_IN_CODIGO_DES
      ORDER BY I.TRI_IN_CODIGO DESC;
    ELSE
    OPEN pRESULT FOR
      SELECT I.TRI_IN_CODIGO "Id",
             P.PRO_IN_CODIGO "Id Produto",
             P.PRO_ST_ALTERNATIVO "Alternativo",
             P.PRO_ST_DESCRICAO "Produto",
             I.TRI_RE_QTDE "Qtde",
             I.TRI_BO_RECEBIDO "Recebimento Confirmado",
             I.ALM_IN_CODIGO_ORI "Amx Origem",
             AO.ALM_ST_ALMOXAR "Amx Descr Origem",
             LO.LOC_IN_CODIGO "Loc Origem",
             LO.LOC_ST_NOME "Loc Descr Origem",
             I.ALM_IN_CODIGO_DES "Amx Destino",
             AD.ALM_ST_ALMOXAR "Amx Descr Destino",
             LD.LOC_IN_CODIGO "Loc Destino",
             LD.LOC_ST_NOME "Loc Descr Destino"
      FROM CCS_TB_TRANSF_APT_ITENS I, EST_PRODUTOS P
      , EST_ALMOXARIFADO AO, EST_ALMOXLOCAL LO
      , EST_ALMOXARIFADO AD, EST_ALMOXLOCAL LD
      WHERE I.TRI_BO_ENVIADO = 'S'
      AND I.TRC_IN_CODIGO = pDOCUMENTO
      AND I.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO
      AND I.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO
      AND I.PRO_IN_CODIGO     = P.PRO_IN_CODIGO
      -- AMX LOC ORIGEM
      AND AO.ALM_IN_CODIGO     = I.ALM_IN_CODIGO_ORI
      AND AO.ALM_TAB_IN_CODIGO = 105
      AND AO.ALM_PAD_IN_CODIGO = 1
      AND LO.ALM_TAB_IN_CODIGO = AO.ALM_TAB_IN_CODIGO
      AND LO.ALM_PAD_IN_CODIGO = AO.ALM_PAD_IN_CODIGO
      AND LO.ALM_IN_CODIGO     = AO.ALM_IN_CODIGO
      AND LO.LOC_IN_CODIGO     = I.LOC_IN_CODIGO_ORI
      -- AMX LOC DESTINO
      AND AD.ALM_IN_CODIGO     = I.ALM_IN_CODIGO_DES
      AND AD.ALM_TAB_IN_CODIGO = 105
      AND AD.ALM_PAD_IN_CODIGO = 1
      AND LD.ALM_TAB_IN_CODIGO = AD.ALM_TAB_IN_CODIGO
      AND LD.ALM_PAD_IN_CODIGO = AD.ALM_PAD_IN_CODIGO
      AND LD.ALM_IN_CODIGO     = AD.ALM_IN_CODIGO
      AND LD.LOC_IN_CODIGO     = I.LOC_IN_CODIGO_DES
      ORDER BY I.TRI_IN_CODIGO DESC;
    END IF;
  END;
  PROCEDURE P_RECEBE_ITEM(pUSUARIO NUMBER, pIDCAPA NUMBER, pIDITEM NUMBER, pRESULT OUT SYS_REFCURSOR)IS
    vEXISTE NUMBER;
    vRETORNO VARCHAR2(4000);
    vQTDE NUMBER;
    vALM_INTER NUMBER;
    vLOC_INTER NUMBER;
    vUSO_CONSUMO VARCHAR2(1):= 'N';
  BEGIN
  -- VARIFICA SE A CAPA JA FOI ENVIADA
    BEGIN
      SELECT COUNT(*)
      INTO vEXISTE
      FROM CCS_TB_TRANSF_APT_CAPA C
      WHERE C.TRC_ST_RECEBIDO = 'N'
      AND C.TRC_IN_CODIGO = pIDCAPA;
    END;
    IF vEXISTE = 0 THEN
      OPEN pRESULT FOR
      SELECT 'ERRO' RETORNO,
             'Esse Ressuprimento já foi recebido!' MSG
             FROM DUAL;
      RETURN;
    END IF;
    -- VALIDA SE A CAPA ESTA MARCADA COMO USO E COSUMO
     BEGIN
      SELECT NVL(C.TRC_BO_USO_CONSUMO,'N')
      INTO vUSO_CONSUMO
      FROM CCS_TB_TRANSF_APT_CAPA C
      WHERE 0=0
      AND C.TRC_IN_CODIGO = pIDCAPA;
    END;
     -- VERIFICA SE OS ITENS POSSUEM ESTOQUE ANTES DE TRANSFERIR O RECEBIMENTO
     FOR C IN (SELECT I.*, /*NVL(P.PRO_BO_USO_CONSUMO_APT,'N')*/ 'N' PRO_BO_USO_CONSUMO_APT
       FROM CCS_TB_TRANSF_APT_ITENS I, EST_PRODUTOSCMPESP P
       WHERE I.TRC_IN_CODIGO = pIDCAPA
       AND I.TRI_IN_CODIGO = pIDITEM
       AND NVL(I.TRI_BO_ENVIADO,'N') = 'S'
       AND NVL(I.TRI_BO_RECEBIDO,'N') = 'N'
       AND I.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO (+)
       AND I.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO (+)
       AND I.PRO_IN_CODIGO     = P.PRO_IN_CODIGO     (+)
       )
      LOOP
    IF vUSO_CONSUMO = 'S' AND C.PRO_BO_USO_CONSUMO_APT = 'N' THEN
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 'O item ' || c.pro_in_codigo || ' não permite requisições de uso e consumo!' MSG
               FROM DUAL;
          RETURN;
    END IF;
    vALM_INTER := NVL(C.ALM_IN_CODIGO_INTER, 16);
    vLOC_INTER := NVL(C.LOC_IN_CODIGO_INTER, 1);
      BEGIN
        SELECT SUM(M.MVS_RE_QUANTIDADE)
        INTO vQTDE
        FROM EST_MOVSUMARIZADO M
        WHERE M.PRO_IN_CODIGO = C.PRO_IN_CODIGO
        AND M.ALM_IN_CODIGO = vALM_INTER
        AND M.LOC_IN_CODIGO = vLOC_INTER
        AND M.NAT_ST_CODIGO = 'DP'
        AND M.MVS_RE_QUANTIDADE >= C.TRI_RE_QTDE - NVL(C.TRI_RE_QTDE_RECEBIDA,0);
      END;
        IF vQTDE <= 0 THEN
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 'O item ' || c.pro_in_codigo || ' não possui saldo suficiente no estoque INTERMEDIÁRIO DE TRANSFERÊNCIA(16,1)!' MSG
               FROM DUAL;
          RETURN;
        END IF;
      END LOOP;
    -- VARRENDO ITENS PARA TRANSFERIR
    FOR C IN (SELECT I.*, /*NVL(P.PRO_BO_USO_CONSUMO_APT,'N')*/ 'N' PRO_BO_USO_CONSUMO_APT
      FROM CCS_TB_TRANSF_APT_ITENS I , EST_PRODUTOSCMPESP P
      WHERE I.TRC_IN_CODIGO = pIDCAPA
      AND I.TRI_IN_CODIGO = pIDITEM
      AND NVL(I.TRI_BO_ENVIADO,'N') = 'S'
       AND NVL(I.TRI_BO_RECEBIDO,'N') = 'N'
       AND I.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO (+)
       AND I.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO (+)
       AND I.PRO_IN_CODIGO     = P.PRO_IN_CODIGO     (+)
      ORDER BY I.PRO_IN_CODIGO)
      LOOP
       vALM_INTER := NVL(C.ALM_IN_CODIGO_INTER, 16);
       vLOC_INTER := NVL(C.LOC_IN_CODIGO_INTER, 1);
       P_MOVIMENTA_ESTOQUE_RESSUP(pOPERACAO   => 15,
                                  pFILIAL     => 100,
                                  pPRODUTO    => C.PRO_IN_CODIGO,
                                  pAMX_ORI    => vALM_INTER,
                                  pLOC_ORI    => vLOC_INTER,
                                  pAMX_DES    => C.ALM_IN_CODIGO_DES, -- ALMOXARIFADO TEMPORARIO DE TRANSFERENCIA
                                  pLOC_DES    => C.LOC_IN_CODIGO_DES, -- LOC TEMPORARIO DE TRANSFERENCIA
                                  pDOCUMENTO  => pIDCAPA,
                                  pQUANTIDADE => C.TRI_RE_QTDE - NVL(C.TRI_RE_QTDE_RECEBIDA,0),
                                  pOBSERVACAO => C.TRI_ST_OBS,
                                  pUSUARIO    => pUSUARIO,
                                  pRESULT     => vRETORNO);
        IF vRETORNO <> 'OK' THEN
          ROLLBACK;
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 vRETORNO MSG
               FROM DUAL;
          RETURN;
        END IF;
        IF C.PRO_BO_USO_CONSUMO_APT = 'S' THEN
              -- DANDO BAIXA DO ITEM COMO USO E CONSUMO
              P_MOVIMENTA_ESTOQUE_RESSUP(pOPERACAO   => 1, -- OPERAÇÃO DE BAICA POR USO E CONSUMO
                                      pFILIAL     => 100,
                                      pPRODUTO    => C.PRO_IN_CODIGO,
                                      pAMX_ORI    => C.ALM_IN_CODIGO_DES,
                                      pLOC_ORI    => C.LOC_IN_CODIGO_DES,
                                      pAMX_DES    => C.ALM_IN_CODIGO_DES, -- ALMOXARIFADO TEMPORARIO DE TRANSFERENCIA
                                      pLOC_DES    => C.LOC_IN_CODIGO_DES, -- LOC TEMPORARIO DE TRANSFERENCIA
                                      pDOCUMENTO  => pIDCAPA,
                                      pQUANTIDADE => C.TRI_RE_QTDE - NVL(C.TRI_RE_QTDE_RECEBIDA, 0),
                                      pOBSERVACAO => C.TRI_ST_OBS,
                                      pUSUARIO    => pUSUARIO,
                                      pRESULT     => vRETORNO);
            IF vRETORNO <> 'OK' THEN
              ROLLBACK;
              OPEN pRESULT FOR
              SELECT 'ERRO' RETORNO,
                     vRETORNO MSG
                   FROM DUAL;
              RETURN;
            END IF;
        END IF;
          UPDATE CCS_TB_TRANSF_APT_ITENS IT
          SET IT.USU_IN_CODIGO_RECEB = pUSUARIO
             ,IT.TRI_BO_RECEBIDO = 'S'
             ,IT.TRI_DT_RECEB = SYSDATE
          WHERE IT.TRI_IN_CODIGO = C.TRI_IN_CODIGO;
      END LOOP;
      -- VERIFICA SE TODOS OS ITENS JA FORAM RECEBIDOS
      BEGIN
        SELECT COUNT(*)
        INTO vEXISTE
        FROM CCS_TB_TRANSF_APT_ITENS I
        WHERE I.TRC_IN_CODIGO = pIDCAPA
        AND I.TRI_BO_RECEBIDO = 'N';
      END;
      IF vEXISTE = 0 THEN
        UPDATE CCS_TB_TRANSF_APT_CAPA E
        SET E.TRC_ST_RECEBIDO = 'S'
           ,E.USU_IN_CODIGO_ENVIO = pUSUARIO
           ,E.TRC_DT_DATA_ENVIO = SYSDATE
        WHERE E.TRC_IN_CODIGO = pIDCAPA;
      END IF;
      COMMIT;
      OPEN pRESULT FOR
      SELECT 'OK' RETORNO,
             'Operação realizada com sucesso' RETORNO
      FROM DUAL;
      RETURN;
  END;
  PROCEDURE P_REL_FICHA_TRANSF(pIDCAPA NUMBER, pEXIBE_QTDE VARCHAR2, pRESULT OUT SYS_REFCURSOR)IS
  BEGIN
    OPEN pRESULT FOR
    SELECT ROWNUM LINHA, D.* FROM (
        SELECT  C.TRC_IN_CODIGO, TO_CHAR(C.TRC_DT_DATA, 'DD/MM/YYYY') TRC_DT_DATA, C.TRC_ST_DESCRICAO
        ,I.PRO_IN_CODIGO, P.PRO_ST_ALTERNATIVO, P.PRO_ST_DESCRICAO
        ,AO.ALM_IN_CODIGO || ' - ' || AO.ALM_ST_ALMOXAR ORIGEM_ALM
        ,LO.LOC_IN_CODIGO || ' - ' || LO.LOC_ST_NOME    ORIGEM_LOC
        ,AD.ALM_IN_CODIGO || ' - ' || AD.ALM_ST_ALMOXAR DESTINO_ALM
        ,LD.LOC_IN_CODIGO || ' - ' || LD.LOC_ST_NOME    DESTINO_LOC
        , I.TRI_RE_QTDE
        , pEXIBE_QTDE EXIBE_QTDE
        FROM CCS_TB_TRANSF_APT_CAPA C, CCS_TB_TRANSF_APT_ITENS I, EST_PRODUTOS P
        , EST_ALMOXARIFADO AO, EST_ALMOXLOCAL LO
        , EST_ALMOXARIFADO AD, EST_ALMOXLOCAL LD
        WHERE C.TRC_IN_CODIGO = I.TRC_IN_CODIGO
        AND I.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO
        AND I.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO
        AND I.PRO_IN_CODIGO     = P.PRO_IN_CODIGO
        AND C.TRC_BO_ENVIADO    = 'S'
        AND C.TRC_IN_CODIGO     = pIDCAPA
        -- AMX LOC ORIGEM
        AND AO.ALM_IN_CODIGO     = I.ALM_IN_CODIGO_ORI
        AND AO.ALM_TAB_IN_CODIGO = 105
        AND AO.ALM_PAD_IN_CODIGO = 1
        AND LO.ALM_TAB_IN_CODIGO = AO.ALM_TAB_IN_CODIGO
        AND LO.ALM_PAD_IN_CODIGO = AO.ALM_PAD_IN_CODIGO
        AND LO.ALM_IN_CODIGO     = AO.ALM_IN_CODIGO
        AND LO.LOC_IN_CODIGO     = I.LOC_IN_CODIGO_ORI
        -- AMX LOC DESTINO
        AND AD.ALM_IN_CODIGO     = I.ALM_IN_CODIGO_DES
        AND AD.ALM_TAB_IN_CODIGO = 105
        AND AD.ALM_PAD_IN_CODIGO = 1
        AND LD.ALM_TAB_IN_CODIGO = AD.ALM_TAB_IN_CODIGO
        AND LD.ALM_PAD_IN_CODIGO = AD.ALM_PAD_IN_CODIGO
        AND LD.ALM_IN_CODIGO     = AD.ALM_IN_CODIGO
        AND LD.LOC_IN_CODIGO     = I.LOC_IN_CODIGO_DES
        ORDER BY P.PRO_ST_DESCRICAO
        )D
        ;
  END;
  PROCEDURE P_REL_FICHA_TRANSF_MULTI(pIDSCAPA VARCHAR2, pEXIBE_QTDE VARCHAR2, pRESULT OUT SYS_REFCURSOR)IS
  BEGIN
    OPEN pRESULT FOR
    SELECT ROWNUM LINHA, D.* FROM (
        SELECT  C.TRC_IN_CODIGO, TO_CHAR(C.TRC_DT_DATA, 'DD/MM/YYYY') TRC_DT_DATA, C.TRC_ST_DESCRICAO
        ,I.PRO_IN_CODIGO, P.PRO_ST_ALTERNATIVO, P.PRO_ST_DESCRICAO
        ,AO.ALM_IN_CODIGO || ' - ' || AO.ALM_ST_ALMOXAR ORIGEM_ALM
        ,LO.LOC_IN_CODIGO || ' - ' || LO.LOC_ST_NOME    ORIGEM_LOC
        ,AD.ALM_IN_CODIGO || ' - ' || AD.ALM_ST_ALMOXAR DESTINO_ALM
        ,LD.LOC_IN_CODIGO || ' - ' || LD.LOC_ST_NOME    DESTINO_LOC
        , I.TRI_RE_QTDE
        , pEXIBE_QTDE EXIBE_QTDE
        FROM CCS_TB_TRANSF_APT_CAPA C, CCS_TB_TRANSF_APT_ITENS I, EST_PRODUTOS P
        , EST_ALMOXARIFADO AO, EST_ALMOXLOCAL LO
        , EST_ALMOXARIFADO AD, EST_ALMOXLOCAL LD
        WHERE C.TRC_IN_CODIGO = I.TRC_IN_CODIGO
        AND I.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO
        AND I.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO
        AND I.PRO_IN_CODIGO     = P.PRO_IN_CODIGO
        AND C.TRC_BO_ENVIADO    = 'S'
        AND C.TRC_IN_CODIGO     --= pIDCAPA
                                -- TRANSFORMA A VARIAVEM EM UMA STRING IN
                                IN (
                                      SELECT TO_NUMBER(REGEXP_SUBSTR(pIDSCAPA, '[^,]+', 1, LEVEL))
                                      FROM DUAL
                                      CONNECT BY LEVEL <= REGEXP_COUNT(pIDSCAPA, ',') + 1
                                   )
        -- AMX LOC ORIGEM
        AND AO.ALM_IN_CODIGO     = I.ALM_IN_CODIGO_ORI
        AND AO.ALM_TAB_IN_CODIGO = 105
        AND AO.ALM_PAD_IN_CODIGO = 1
        AND LO.ALM_TAB_IN_CODIGO = AO.ALM_TAB_IN_CODIGO
        AND LO.ALM_PAD_IN_CODIGO = AO.ALM_PAD_IN_CODIGO
        AND LO.ALM_IN_CODIGO     = AO.ALM_IN_CODIGO
        AND LO.LOC_IN_CODIGO     = I.LOC_IN_CODIGO_ORI
        -- AMX LOC DESTINO
        AND AD.ALM_IN_CODIGO     = I.ALM_IN_CODIGO_DES
        AND AD.ALM_TAB_IN_CODIGO = 105
        AND AD.ALM_PAD_IN_CODIGO = 1
        AND LD.ALM_TAB_IN_CODIGO = AD.ALM_TAB_IN_CODIGO
        AND LD.ALM_PAD_IN_CODIGO = AD.ALM_PAD_IN_CODIGO
        AND LD.ALM_IN_CODIGO     = AD.ALM_IN_CODIGO
        AND LD.LOC_IN_CODIGO     = I.LOC_IN_CODIGO_DES
        ORDER BY  C.TRC_IN_CODIGO, P.PRO_ST_DESCRICAO
        )D
        ;
  END;
  -- RETORNA LISTAGEM DE PRODUTIVIDADE
  PROCEDURE P_GET_PRODUTIVIDADE(pDTINI VARCHAR2, pDTFIM VARCHAR2, pCENTRO NUMBER, pCELULA NUMBER, pORDEM NUMBER, pRESULT OUT SYS_REFCURSOR)
    IS
  BEGIN
    OPEN pRESULT FOR
        SELECT
        M.DATA "Data",
        M.ORD_IN_CODIGO "Ordem",
        M.TURNO "Turno",
        CAST(PROD.PRO_ST_ALTERNATIVO AS VARCHAR2(15)) "Alternativo",
        CAST(PROD.PRO_ST_DESCRICAO AS VARCHAR2(70)) "Descrição Produto",
        M.CEN_IN_CODIGO "Centro",
        CAST(M.CEN_ST_DESCRICAO AS VARCHAR2(40)) "Centro Descrição",
        M.OPERADORES "Operadores",
        M.CTL_IN_CODIGO "Célula",
        CAST(M.CTL_ST_DESCRICAO AS VARCHAR2(15))"Célula Descrição",
        M.CTLO_DT_INICIO "Início",
        M.CTLO_DT_FIM "Fim",
        M.QTDE "Qtde Realizada",
        M.QTDE_PREVISTA "Qtde Prevista",
        M.TEMPO_GASTO "Tempo Gasto",
        M.CICLO_PADRAO "Ciclo Padrão",
        M.CICLO_REAL "Ciclo Real",
        M.PERC "Produtividade(%)"
        FROM CCS_TB_PRODUTIVIDADE M,
             mega.pro_ordens ord,
             mega.est_produtos prod
        WHERE 1=1
        AND M.ORD_IN_CODIGO = ORD.ORD_IN_CODIGO
        AND ORD.PRO_TAB_IN_CODIGO = PROD.PRO_TAB_IN_CODIGO
        AND ORD.PRO_PAD_IN_CODIGO = PROD.PRO_PAD_IN_CODIGO
        AND ORD.PRO_IN_CODIGO     = PROD.PRO_IN_CODIGO
        AND M.DATA BETWEEN TO_DATE(pDTINI, 'DD/MM/YYYY') AND TO_DATE(pDTFIM, 'DD/MM/YYYY')
        AND M.CEN_IN_CODIGO = NVL(DECODE(NVL(pCENTRO,0), 0, NULL, pCENTRO),  M.CEN_IN_CODIGO)
        AND M.CTL_IN_CODIGO = NVL(DECODE(NVL(pCELULA,0), 0, NULL, pCELULA), M.CTL_IN_CODIGO)
        AND M.ORD_IN_CODIGO = NVL(DECODE(NVL(pORDEM,0) , 0, NULL, pORDEM ), M.ORD_IN_CODIGO)
        ORDER BY M.DATA, M.CTL_ST_DESCRICAO, M.CTLO_DT_INICIO;
  END;
 -- RETORNA LISTAGEM DE PARADAS
  PROCEDURE P_GET_PARADAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pCENTRO NUMBER, pCELULA NUMBER, pRESULT OUT SYS_REFCURSOR)
    IS
  BEGIN
    OPEN pRESULT FOR
    SELECT *FROM(
        SELECT
        M.DT_MOVIMENTO "Data",
        M.CEN_IN_CODIGO "Centro",
        CAST(M.CEN_ST_DESCRICAO AS VARCHAR2(40)) "Centro Descrição",
        M.CTL_IN_CODIGO "Célula",
        CAST(M.CTL_ST_DESCRICAO AS VARCHAR2(15)) "Célula Descrição",
        CAST(M.MNT_ST_DESCRICAO AS VARCHAR2(20)) "Parada",
        M.CTLM_DT_DATE "Início",
        M.CTLM_DT_ENCERRAMENTO "Fim",
        M.TEMPO_GASTO "Gasto"
        FROM CCS_TB_PARADAS_MAQUINA M
        WHERE M.DT_MOVIMENTO BETWEEN TO_DATE(pDTINI, 'DD/MM/YYYY') AND TO_DATE(pDTFIM, 'DD/MM/YYYY')
        AND M.CEN_IN_CODIGO = NVL(DECODE(NVL(pCENTRO,0), 0, NULL, pCENTRO),  M.CEN_IN_CODIGO)
        AND M.CTL_IN_CODIGO = NVL(DECODE(NVL(pCELULA,0), 0, NULL, pCELULA), M.CTL_IN_CODIGO)
        UNION ALL
        SELECT
        TRUNC(T.FIM) "Data",
        CT.MAQ_IN_CODIGO "Centro",
        CAST(CT.MAQ_ST_NOME AS VARCHAR2(40)) "Centro Descrição",
        T.CTL_IN_CODIGO "Célula",
        CAST(MA.CMAQ_ST_DESCRICAO AS VARCHAR2(15)) "Célula Descrição",
        CAST('TEMPO MORTO' AS VARCHAR2(20)) "Parada",
        T.INICIO "Início",
        T.FIM "Fim",
        T.TMP_ST_TEMPO "Gasto"
        FROM
        CCS_TB_TEMPO_MORTO_SINC T, PRO_PERTMAQUINAS PE, PRO_MAQUINA CT, PRO_CADMAQUINAS MA
        WHERE TRUNC(T.FIM) BETWEEN TO_DATE(pDTINI, 'DD/MM/YYYY') AND TO_DATE(pDTFIM, 'DD/MM/YYYY')
        AND CT.MAQ_IN_CODIGO = NVL(DECODE(NVL(pCENTRO,0), 0, NULL, pCENTRO),  CT.MAQ_IN_CODIGO)
        AND T.CTL_IN_CODIGO = NVL(DECODE(NVL(pCELULA,0), 0, NULL, pCELULA), T.CTL_IN_CODIGO)
        AND T.CTL_IN_CODIGO = PE.CMAQ_IN_CODIGO
        AND PE.CMAQ_TAB_IN_CODIGO = 221
        AND PE.CMAQ_PAD_IN_CODIGO = 1
        AND PE.CTR_TAB_IN_CODIGO = CT.MAQ_TAB_IN_CODIGO
        AND PE.CTR_PAD_IN_CODIGO = CT.MAQ_PAD_IN_CODIGO
        AND PE.CTR_IN_CODIGO     = CT.MAQ_IN_CODIGO
        AND PE.CMAQ_IN_CODIGO     = MA.CMAQ_IN_CODIGO
        AND PE.CMAQ_TAB_IN_CODIGO = MA.CMAQ_TAB_IN_CODIGO
        AND PE.CMAQ_PAD_IN_CODIGO = MA.CMAQ_PAD_IN_CODIGO
        ) D
        ORDER BY D."Data", D."Centro Descrição", D."Célula Descrição", D."Início";
  END;
  PROCEDURE P_GET_DADOS_DASH(pRESULT OUT SYS_REFCURSOR)IS
  BEGIN
    OPEN pRESULT FOR
    SELECT count(*) QTDE_TRANSF
    FROM CCS_TB_TRANSF_APT_CAPA E
    WHERE E.TRC_BO_ENVIADO = 'S' AND E.TRC_ST_RECEBIDO = 'N';
  END;
  /***** IMPRESSÃO DE ETIQUETAS ******************/
   PROCEDURE P_REL_ESTOQUE(PORDEM NUMBER,  pRESULT OUT SYS_REFCURSOR)IS
  BEGIN
     OPEN PRESULT FOR
     SELECT
         PROD.PRO_IN_CODIGO
        ,PRO_ST_ALTERNATIVO
        ,TO_CHAR(SYSDATE, 'DD/MM/YYYY') AS DATA_PROD
        , LPAD(PROD.PRO_ST_ALTERNATIVO, 7, '0') || LPAD(ORD.ORD_IN_CODIGO, 6, '0') ||
           LPAD(nvl(/*ESP.PRO_RE_QTD_DUN*/ 1, 1) ,2, '0')    AS CODIGOBARRAS
        ,'( ' || nvl(/*ESP.PRO_RE_QTD_DUN*/ 1, 1) || ' P/CX)' QTD_CAIXA
      FROM PRO_ORDENS    ORD
           ,EST_PRODUTOS  PROD
           ,EST_PRODUTOSCMPESP ESP
           WHERE 1=1
           AND ORD.PRO_TAB_IN_CODIGO = PROD.PRO_TAB_IN_CODIGO
           AND ORD.PRO_PAD_IN_CODIGO = PROD.PRO_PAD_IN_CODIGO
           AND ORD.PRO_IN_CODIGO     = PROD.PRO_IN_CODIGO
           AND PROD.PRO_TAB_IN_CODIGO  = ESP.PRO_TAB_IN_CODIGO  (+)
           AND PROD.PRO_PAD_IN_CODIGO  = ESP.PRO_PAD_IN_CODIGO  (+)
           AND PROD.PRO_IN_CODIGO      = ESP.PRO_IN_CODIGO      (+)
          AND ORD.ORD_IN_CODIGO = PORDEM;
  END;
   PROCEDURE P_REL_EAN(PORDEM NUMBER, pRESULT OUT SYS_REFCURSOR)IS
  BEGIN
     OPEN PRESULT FOR
     SELECT   PRO_ST_DESCRICAO
        ,PROD.PRO_IN_CODIGO
        ,PRO_ST_ALTERNATIVO
        ,ORD.ORD_IN_CODIGO AS LOTE
        ,TO_CHAR(SYSDATE, 'DD/MM/YYYY') AS DATA_PROD
        ,COD.PCB_ST_CODIGOBARRA AS CODIGOBARRAS
      FROM PRO_ORDENS    ORD
           ,EST_PRODUTOS  PROD
           ,EST_PROCODBARRA COD
           WHERE 1=1
           AND ORD.PRO_TAB_IN_CODIGO = PROD.PRO_TAB_IN_CODIGO
           AND ORD.PRO_PAD_IN_CODIGO = PROD.PRO_PAD_IN_CODIGO
           AND ORD.PRO_IN_CODIGO     = PROD.PRO_IN_CODIGO
           AND PROD.PRO_TAB_IN_CODIGO  = COD.PRO_TAB_IN_CODIGO  (+)
           AND PROD.PRO_PAD_IN_CODIGO  = COD.PRO_PAD_IN_CODIGO  (+)
           AND PROD.PRO_IN_CODIGO      = COD.PRO_IN_CODIGO      (+)
          AND ORD.ORD_IN_CODIGO = PORDEM;
  END;
  PROCEDURE P_REL_SELO(PORDEM NUMBER, pRESULT OUT SYS_REFCURSOR)IS
  BEGIN
    OPEN PRESULT FOR
    SELECT LPAD(ORD_IN_CODIGO, 6, '0')  || TO_CHAR(SYSDATE, 'DDMMYY')
    AS CODIGOBARRAS
     FROM
    PRO_ORDENS WHERE ORD_IN_CODIGO = PORDEM;
  END;
  PROCEDURE P_GET_USUARIOS(pRESULT OUT SYS_REFCURSOR)IS
  BEGIN
      OPEN pRESULT FOR
      SELECT E.OPD_IN_CODIGO GRU_IN_CODIGO, E.OPD_ST_DESCRICAO GRU_ST_NOME 
      FROM PRO_CADOPERADOR E
      WHERE E.OPD_CH_INATIVO = 'N'
      ORDER BY E.OPD_ST_DESCRICAO;
  END;
  PROCEDURE P_APONTA_ORDEM_APP(
                             PORG_IN_CODIGO      IN MEGA.PRO_ORDENS.ORG_IN_CODIGO%TYPE,
                             PFIL_IN_CODIGO      IN MEGA.PRO_ORDENS.FIL_IN_CODIGO%TYPE,
                             PORD_IN_CODIGO      IN MEGA.PRO_ORDENS.ORD_IN_CODIGO%TYPE,
                             PORD_SEQ_IN_CODIGO  IN MEGA.PRO_ORDENS.ORD_SEQ_IN_CODIGO%TYPE,
                             PPFL_IN_SEQOPERACAO IN MEGA.PRO_PROG_ORDEM.PLF_IN_SQOPERACAO%TYPE,
                             PTIPO_OPERACAO      VARCHAR2,
                             PUSUARIO            NUMBER,
                             pOPERADOR           NUMBER,
                             pCENTRO             NUMBER,
                             pMAQUINA            VARCHAR2,
                             pOPERACAO           NUMBER,
                             pSENHA              VARCHAR2,
                             PRESULT IN OUT SYS_REFCURSOR
                             ) IS
    vORDEM NUMBER;
    VPRIORIDADE NUMBER;
    VPRIORIDADE_ORD_ABERTURA NUMBER;
    vOPD_FIM NUMBER;
    vAPO_IN_SEQUENCIA NUMBER;
    vAPO_RE_TEMPOINICIAL   NUMBER;
    vAPO_RE_TEMPOFINAL     NUMBER;
    vAPO_RE_TEMPOTOTAL     NUMBER;
    VERRO VARCHAR2(4000);
    vEXISTE NUMBER;
    vVALIDA_USUARIO VARCHAR2(500);
    vUSUARIO NUMBER;
    vVALIDA_APT VARCHAR2(4000);
    vOPERADOR NUMBER;
    vDTINICIO DATE;
    vCMAQ_TAB_IN_CODIGO   NUMBER;     
    vCMAQ_PAD_IN_CODIGO   NUMBER;
    vCMAQ_IN_CODIGO       NUMBER;
    vORDEMVW MEGA.CCS_VW_SALDO_PROG_ORDEM_APO%ROWTYPE;
    vORD_ST_SITUACAO MEGA.PRO_ORDENS.ORD_ST_SITUACAO%TYPE;
    vPOD_ST_SITUACAO MEGA.PRO_PROG_ORDEM.POD_ST_SITUACAO%TYPE;
   BEGIN
    -- RECUPERA INFORMAÇÕES DA ORDEM
      BEGIN
         SELECT * 
         INTO vORDEMVW
         FROM MEGA.CCS_VW_SALDO_PROG_ORDEM_APO A
         WHERE A.ORG_TAB_IN_CODIGO  = 53
           AND A.ORG_PAD_IN_CODIGO  = 1
           AND A.ORG_IN_CODIGO      = PORG_IN_CODIGO
           AND A.ORG_TAU_ST_CODIGO  = 'G'
           AND A.ORD_TAB_IN_CODIGO  = 218
           AND A.ORD_SEQ_IN_CODIGO  = 1
           AND A.ORD_IN_CODIGO      = PORD_IN_CODIGO
           AND A.PLF_IN_SQOPERACAO  = PPFL_IN_SEQOPERACAO;
      EXCEPTION WHEN OTHERS THEN
          /*--------------------------------------------------------------------
            [2026-09-08 - RONALDO FAJAN]
            A CCS_VW_SALDO_PROG_ORDEM_APO so lista ordem com ORD_ST_SITUACAO='AB'
            e operacao com POD_ST_SITUACAO diferente de 'EN'/'CA'. Quando o
            apontamento de quantidade completa a ordem, o proprio apontamento a
            encerra e a linha some da view; o fechamento do ciclo (FIM) caia
            aqui, devolvia ERRO, e a CCS_P_APONTA_ORDEM_APP_V2 transformava isso
            em RAISE_APPLICATION_ERROR - o app mostrava "nao foi possivel
            localizar a coluna 1" e o apontamento inteiro era desfeito (a ordem
            ficava com 1 peca a menos). Agora, se a ordem/operacao ja estiver
            encerrada, segue o fluxo lendo OPR_BO_APT_INIFIM direto do cadastro
            da operacao. Mesmo tratamento que ja existia na F_VALIDA_APT_CICLO.
          --------------------------------------------------------------------*/
          BEGIN
            SELECT ORD.ORD_ST_SITUACAO,
                   PR.POD_ST_SITUACAO,
                   NVL(OPRE.OPR_BO_APT_INIFIM, 'N')
            INTO   vORD_ST_SITUACAO,
                   vPOD_ST_SITUACAO,
                   vORDEMVW.OPR_BO_APT_INIFIM
            FROM   MEGA.PRO_ORDENS           ORD,
                   MEGA.PRO_PROG_ORDEM       PR,
                   MEGA.PRO_OPERACOESCMPESP  OPRE
            WHERE  ORD.ORG_TAB_IN_CODIGO = PR.ORG_TAB_IN_CODIGO
              AND  ORD.ORG_PAD_IN_CODIGO = PR.ORG_PAD_IN_CODIGO
              AND  ORD.ORG_IN_CODIGO     = PR.ORG_IN_CODIGO
              AND  ORD.ORG_TAU_ST_CODIGO = PR.ORG_TAU_ST_CODIGO
              AND  ORD.FIL_IN_CODIGO     = PR.FIL_IN_CODIGO
              AND  ORD.ORD_TAB_IN_CODIGO = PR.ORD_TAB_IN_CODIGO
              AND  ORD.ORD_SEQ_IN_CODIGO = PR.ORD_SEQ_IN_CODIGO
              AND  ORD.ORD_IN_CODIGO     = PR.ORD_IN_CODIGO
              AND  PR.OPR_TAB_IN_CODIGO  = OPRE.OPR_TAB_IN_CODIGO (+)
              AND  PR.OPR_PAD_IN_CODIGO  = OPRE.OPR_PAD_IN_CODIGO (+)
              AND  PR.OPR_IN_CODIGO      = OPRE.OPR_IN_CODIGO     (+)
              AND  ORD.ORG_TAB_IN_CODIGO = 53
              AND  ORD.ORG_PAD_IN_CODIGO = 1
              AND  ORD.ORG_IN_CODIGO     = PORG_IN_CODIGO
              AND  ORD.ORG_TAU_ST_CODIGO = 'G'
              AND  ORD.FIL_IN_CODIGO     = PFIL_IN_CODIGO
              AND  ORD.ORD_TAB_IN_CODIGO = 218
              AND  ORD.ORD_SEQ_IN_CODIGO = 1
              AND  ORD.ORD_IN_CODIGO     = PORD_IN_CODIGO
              AND  PR.PLF_IN_SQOPERACAO  = PPFL_IN_SEQOPERACAO;
          EXCEPTION WHEN OTHERS THEN
            vORD_ST_SITUACAO := NULL;
            vPOD_ST_SITUACAO := NULL;
          END;
          IF PTIPO_OPERACAO = 'FIM'
             AND (NVL(vORD_ST_SITUACAO,'X') IN ('EN','CA')
               OR NVL(vPOD_ST_SITUACAO,'X') IN ('EN','CA')) THEN
             NULL; --ORDEM/OPERACAO ENCERRADA PELO PROPRIO APONTAMENTO: SEGUE E FECHA O CICLO
          ELSE
             OPEN pRESULT FOR
             SELECT 'ERRO' RETORNO,
                    'NÃO FOI POSSÍVEL VERIFICAR INFORMAÇÕES DA ORDEM ' || PORD_IN_CODIGO MSG
             FROM DUAL;
             RETURN;
          END IF;
      END;
      IF PTIPO_OPERACAO IN ('INI', 'FIM') AND NVL(vORDEMVW.OPR_BO_APT_INIFIM, 'N') = 'N' THEN
          OPEN pRESULT FOR
          SELECT 'OK' RETORNO,
                 'OK' MSG
          FROM DUAL;
          RETURN;
      END IF; 
    -- VALIDA OPERADOR E SENHA
    BEGIN
      SELECT O.OPD_IN_CODIGO
      INTO vOPERADOR
      FROM MEGA.PRO_CADOPERADOR O, MEGA.PRO_CADOPERADORCMPESP E
      WHERE O.OPD_TAB_IN_CODIGO = E.OPD_TAB_IN_CODIGO
      AND O.OPD_PAD_IN_CODIGO = E.OPD_PAD_IN_CODIGO
      AND O.OPD_IN_CODIGO = E.OPD_IN_CODIGO
      AND UPPER(E.OPD_ST_SENHA) = UPPER(pSENHA);
    EXCEPTION WHEN NO_DATA_FOUND THEN
      vOPERADOR:= NULL;
    END; 
    IF vOPERADOR IS NULL THEN
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 'OPERADOR/SENHA INVÁLIDO' MSG
          FROM DUAL;
          RETURN;
    END IF;   
       IF pMAQUINA <> 'N' THEN
         IF PTIPO_OPERACAO = 'INI' THEN -- PARA O APONTAMENTO DE FIM DE CICLO, RECUPERA A MAQUINA QUE APONTOU NO INICIO
           IF NVL(pMAQUINA, '0') = '0' THEN
                OPEN pRESULT FOR
                SELECT 'ERRO' RETORNO,
                       'INFORME A MÁQUINA' MSG
                FROM DUAL;
                RETURN;
           END IF;
           vCMAQ_TAB_IN_CODIGO   := 221;     
           vCMAQ_PAD_IN_CODIGO   := 1;
           vCMAQ_IN_CODIGO       := TO_NUMBER(pMAQUINA);
         END IF;
       END IF;
     IF PTIPO_OPERACAO = 'INI' THEN
       -- VALIDA SE É PERMITIDO INICIA/FINALIZAR A OPERAÇÃO
       vVALIDA_APT:=
       F_VALIDA_APT_CICLO(pORG         => PORG_IN_CODIGO,
                          pFIL         => PFIL_IN_CODIGO,
                          pORDEM       => PORD_IN_CODIGO,
                          pSEQOPERACAO => PPFL_IN_SEQOPERACAO,
                          pOPERADOR    => vOPERADOR,
                          pTIPO        => PTIPO_OPERACAO,
                          pCENTRO      => pCENTRO,
                          pCMAQ_TAB_IN_CODIGO =>  vCMAQ_TAB_IN_CODIGO,
                          pCMAQ_PAD_IN_CODIGO =>  vCMAQ_PAD_IN_CODIGO,
                          pCMAQ_IN_CODIGO     =>  vCMAQ_IN_CODIGO    
                          );
       IF vVALIDA_APT <> 'OK' THEN
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 vVALIDA_APT MSG
          FROM DUAL;
          RETURN;
       END IF;
      vAPO_IN_SEQUENCIA      := MEGA.PCK_MEGA.PROXIMASEQUENCIATAB(226);
      vAPO_RE_TEMPOINICIAL := NVL(MEGA.MAN_PCK_UTIL.F_CONVERTESEGUNDOS(SUBSTR(TO_CHAR(SYSDATE, 'HH24:MI:SS'),0,8)),0);
      vAPO_RE_TEMPOFINAL   := NVL(MEGA.MAN_PCK_UTIL.F_CONVERTESEGUNDOS(SUBSTR(TO_CHAR(SYSDATE, 'HH24:MI:SS'),0,8)),0);            
      vAPO_RE_TEMPOTOTAL   := NVL((((SYSDATE - SYSDATE)*86400)+vAPO_RE_TEMPOFINAL-vAPO_RE_TEMPOINICIAL),0);
      --APONTANDO INÍCIO
       INSERT INTO MEGA.PRO_APONTAORDEM
        (
          APO_IN_SEQUENCIA,       ORG_TAB_IN_CODIGO,         ORG_PAD_IN_CODIGO,      ORG_IN_CODIGO,
          ORG_TAU_ST_CODIGO,      FIL_IN_CODIGO,             ORD_TAB_IN_CODIGO,      ORD_SEQ_IN_CODIGO,
          ORD_IN_CODIGO,          PLF_IN_SQOPERACAO,         COL_IN_CODIGO,          ATI_TAB_IN_CODIGO,
          ATI_PAD_IN_CODIGO,      ATI_IN_CODIGO,             APO_RE_QUANTIDADE,      APO_DT_APONTAMENTO,
          MAQ_TAB_IN_CODIGO,      MAQ_PAD_IN_CODIGO,         MAQ_IN_CODIGO,          FER_TAB_IN_CODIGO,
          FER_PAD_IN_CODIGO,      FER_IN_CODIGO,             GGM_ST_CODIGO,          GFE_ST_CODIGO,
          FML_TAB_IN_CODIGO,      FML_PAD_IN_CODIGO,         FML_IN_CODIGO,          APO_RE_TEMPOINICIAL,
          APO_RE_TEMPOFINAL,      APO_RE_TEMPOTOTAL,         APO_ST_DOCUMENTO,       USU_IN_APONTA,
          UNI_TAB_IN_CODIGO,      UNI_PAD_IN_CODIGO,         UNI_ST_UNIDADE,         APO_RE_QUANTIDADESEC,
          APO_BO_ENCERRA,         APO_IN_TURNO,              APO_IN_NRPESSOAS,       TMO_IN_CODIGO,
          APO_RE_QUANTIDADEREF,   APO_RE_QUANTIDADESECREF,   APO_RE_QUANTIDADEINT,   APO_RE_QUANTIDADESECINT,
          APO_IN_TABUNIDADESEC,   APO_IN_PADUNIDADESEC,      APO_ST_UNIDADESEC,      ALM_TAB_IN_CODIGO,
          ALM_PAD_IN_CODIGO,      ALM_IN_CODIGOP,            LOC_IN_CODIGOP,         ALM_IN_CODIGOB,
          LOC_IN_CODIGOB,         APO_CH_PROC,               NAT_TAB_IN_CODIGO,      NAT_PAD_IN_CODIGO,
          NAT_ST_CODIGOP,         NAT_ST_CODIGOB,            USU_IN_DIGITA,          OPD_TAB_IN_CODIGO,
          OPD_PAD_IN_CODIGO,      OPD_IN_CODIGO,             APO_ST_LOTEFORNE,       CMAQ_IN_CODIGO,
          APO_CH_ORIGEM,          CMAQ_TAB_IN_CODIGO,        CMAQ_PAD_IN_CODIGO
        )
        VALUES
        (
          vAPO_IN_SEQUENCIA,        53,                      1,                         PORG_IN_CODIGO,
          'G',                      PFIL_IN_CODIGO,            218,                    1,
          PORD_IN_CODIGO,           PPFL_IN_SEQOPERACAO,        NULL,                    204,
          1,                        1,                         0,                       SYSDATE,
          207,                      1,                         pCENTRO,                 NULL,
          NULL,                     NULL,                      NULL,                    NULL,
          NULL,                     NULL,                      NULL,                    vAPO_RE_TEMPOINICIAL,
          vAPO_RE_TEMPOFINAL,       vAPO_RE_TEMPOTOTAL,        NULL,                    1,
          103,                      1,                         'H',                    NULL,
          'N',                      1,                         NULL,                    NULL,
          0,                        0,                         0,                       0,
          NULL,                     NULL,                      NULL,                    NULL,
          NULL,                     NULL,                      NULL,                    NULL,
          NULL,                     'N',                       NULL,                    NULL,
          NULL,                     NULL,                      1,                       228,
          1,                        vOPERADOR,                 NULL,                    vCMAQ_IN_CODIGO,
          'M',                      vCMAQ_TAB_IN_CODIGO,       vCMAQ_PAD_IN_CODIGO);
          INSERT INTO MEGA.PRO_APONTAORDEMCMPESP
            (APO_IN_SEQUENCIA,
             APO_DT_INICIO,
             APO_DT_FIM,
             APO_BO_ENCERRADO,
             OPD_IN_CODIGO_AB,
             OPD_IN_CODIGO_EN,
             APO_DT_REGISTRO)
             VALUES(
             vAPO_IN_SEQUENCIA,
             SYSDATE,
             NULL,
             'N',
             vOPERADOR,
             NULL,
             SYSDATE
             );
     ELSE -- APONTANDO O FIM
      --vAPO_IN_SEQUENCIA:= NULL;
      BEGIN
        -- RECUPERA SEQUENCIA DA ORDEM
         SELECT E.APO_IN_SEQUENCIA, E.APO_DT_INICIO, APT.CMAQ_TAB_IN_CODIGO, APT.CMAQ_PAD_IN_CODIGO, APT.CMAQ_IN_CODIGO
         INTO vAPO_IN_SEQUENCIA, vDTINICIO, vCMAQ_TAB_IN_CODIGO, vCMAQ_PAD_IN_CODIGO, vCMAQ_IN_CODIGO
          FROM MEGA.PRO_APONTAORDEM APT, MEGA.PRO_APONTAORDEMCMPESP E
          WHERE 0=0
           AND APT.ORG_TAB_IN_CODIGO  = 53
           AND APT.ORG_PAD_IN_CODIGO  = 1
           AND APT.ORG_IN_CODIGO      = PORG_IN_CODIGO
           AND APT.ORG_TAU_ST_CODIGO  = 'G'
           AND APT.ORD_TAB_IN_CODIGO  = 218
           AND APT.ORD_SEQ_IN_CODIGO  = 1
           AND APT.ORD_IN_CODIGO      = PORD_IN_CODIGO
           AND APT.OPD_IN_CODIGO      = vOPERADOR
           and APT.PLF_IN_SQOPERACAO  = PPFL_IN_SEQOPERACAO
           AND APT.ATI_IN_CODIGO      = 1 
           AND APT.APO_IN_SEQUENCIA   = E.APO_IN_SEQUENCIA
           AND E.APO_DT_FIM           IS NULL;
      END;
      -- VALIDA SE É PERMITIDO INICIA/FINALIZAR A OPERAÇÃO
       vVALIDA_APT:=
       F_VALIDA_APT_CICLO(pORG         => PORG_IN_CODIGO,
                          pFIL         => PFIL_IN_CODIGO,
                          pORDEM       => PORD_IN_CODIGO,
                          pSEQOPERACAO => PPFL_IN_SEQOPERACAO,
                          pOPERADOR    => vOPERADOR,
                          pTIPO        => PTIPO_OPERACAO,
                          pCENTRO      => pCENTRO,
                          pCMAQ_TAB_IN_CODIGO =>  vCMAQ_TAB_IN_CODIGO,
                          pCMAQ_PAD_IN_CODIGO =>  vCMAQ_PAD_IN_CODIGO,
                          pCMAQ_IN_CODIGO     =>  vCMAQ_IN_CODIGO    
                          );
       IF vVALIDA_APT <> 'OK' THEN
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 vVALIDA_APT MSG
          FROM DUAL;
          RETURN;
       END IF;
      vAPO_RE_TEMPOINICIAL := NVL(MEGA.MAN_PCK_UTIL.F_CONVERTESEGUNDOS(SUBSTR(TO_CHAR(vDTINICIO, 'HH24:MI:SS'),0,8)),0);
      vAPO_RE_TEMPOFINAL   := NVL(MEGA.MAN_PCK_UTIL.F_CONVERTESEGUNDOS(SUBSTR(TO_CHAR(SYSDATE, 'HH24:MI:SS'),0,8)),0);            
      vAPO_RE_TEMPOTOTAL   := NVL((((SYSDATE - SYSDATE)*86400)+vAPO_RE_TEMPOFINAL-vAPO_RE_TEMPOINICIAL),0);
      UPDATE MEGA.PRO_APONTAORDEM E
      SET E.APO_RE_TEMPOINICIAL = vAPO_RE_TEMPOINICIAL,
          E.APO_RE_TEMPOFINAL   = vAPO_RE_TEMPOFINAL,  
          E.APO_RE_TEMPOTOTAL   = vAPO_RE_TEMPOTOTAL  
      WHERE E.APO_IN_SEQUENCIA  = vAPO_IN_SEQUENCIA;
      UPDATE MEGA.PRO_APONTAORDEMCMPESP E
      SET E.APO_DT_FIM = SYSDATE
         ,E.APO_BO_ENCERRADO = 'S'
         ,E.OPD_IN_CODIGO_EN = vOPERADOR
      WHERE E.APO_IN_SEQUENCIA = vAPO_IN_SEQUENCIA;
     END IF;
       MEGA.P_PROCESSOPENDENTEAPONTAMENTO(pApo_In_Sequencia  => vAPO_IN_SEQUENCIA,
                                         pOrg_In_Codigo     => PORG_IN_CODIGO,
                                         pFil_In_Codigo     => PFIL_IN_CODIGO,
                                         pOrd_Seq_In_Codigo => PORD_SEQ_IN_CODIGO,
                                         pOrd_In_Codigo     => PORD_IN_CODIGO) ;
     COMMIT;
     OPEN PRESULT FOR
     SELECT 'OK' RETORNO,
            'OPERAÇÃO REALIZADA COM SUCESSO' MSG
     FROM DUAL;
     RETURN;
   EXCEPTION WHEN OTHERS THEN
     VERRO:= SQLERRM;
     ROLLBACK;
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 'ERRO AO APONTAR ' || VERRO MSG
          FROM DUAL;
          RETURN;
   END;
  PROCEDURE P_APONTA_ORDEM_APP_BARRAS(
                             PORG_IN_CODIGO      IN MEGA.PRO_ORDENS.ORG_IN_CODIGO%TYPE,
                             PFIL_IN_CODIGO      IN MEGA.PRO_ORDENS.FIL_IN_CODIGO%TYPE,
                             PORD_IN_CODIGO      IN MEGA.PRO_ORDENS.ORD_IN_CODIGO%TYPE,
                             PORD_SEQ_IN_CODIGO  IN MEGA.PRO_ORDENS.ORD_SEQ_IN_CODIGO%TYPE,
                             PPFL_IN_SEQOPERACAO IN MEGA.PRO_PROG_ORDEM.PLF_IN_SQOPERACAO%TYPE,
                             PTIPO_OPERACAO      VARCHAR2,
                             PUSUARIO            NUMBER,
                             pOPERADOR           NUMBER,
                             pCENTRO             NUMBER,
                             pMAQUINA            VARCHAR2,
                             pOPERACAO           NUMBER,
                             pSENHA              VARCHAR2,
                             PRESULT IN OUT SYS_REFCURSOR
                             ) IS
    vORDEM NUMBER;
    VPRIORIDADE NUMBER;
    VPRIORIDADE_ORD_ABERTURA NUMBER;
    vOPD_FIM NUMBER;
    vAPO_IN_SEQUENCIA NUMBER;
    vAPO_RE_TEMPOINICIAL   NUMBER;
    vAPO_RE_TEMPOFINAL     NUMBER;
    vAPO_RE_TEMPOTOTAL     NUMBER;
    VERRO VARCHAR2(4000);
    vEXISTE NUMBER;
    vVALIDA_USUARIO VARCHAR2(500);
    vUSUARIO NUMBER;
    vVALIDA_APT VARCHAR2(4000);
    vOPERADOR NUMBER;
    vDTINICIO DATE;
    vCMAQ_TAB_IN_CODIGO   NUMBER;     
    vCMAQ_PAD_IN_CODIGO   NUMBER;
    vCMAQ_IN_CODIGO       NUMBER;
    vORDEMVW MEGA.CCS_VW_SALDO_PROG_ORDEM_APO%ROWTYPE;
    VFIL_IN_CODIGO        NUMBER:= 900;
    VORG_IN_CODIGO        NUMBER:= 10;
    VORD_SEQ_IN_CODIGO    NUMBER:= 1;
    VCENTRO               NUMBER;
    VMAQUINA              VARCHAR2(100):= pMAQUINA;
    VOPERACAO             NUMBER;
   BEGIN
    BEGIN
      SELECT 
           P.MAQ_IN_CODIGO AS CENTRO,
           P.OPR_IN_CODIGO AS OPERACAO
      INTO
           VCENTRO,
           VOPERACAO
      FROM MEGA.PRO_PROG_ORDEM P
      WHERE    P.ORD_IN_CODIGO      = PORD_IN_CODIGO
           AND P.PLF_IN_SQOPERACAO  = PPFL_IN_SEQOPERACAO
           AND P.FIL_IN_CODIGO      = VFIL_IN_CODIGO; 
    END ;
    -- RECUPERA INFORMAÇÕES DA ORDEM
      BEGIN
         SELECT * 
         INTO vORDEMVW
         FROM MEGA.CCS_VW_SALDO_PROG_ORDEM_APO A
         WHERE A.ORG_TAB_IN_CODIGO  = 53
           AND A.ORG_PAD_IN_CODIGO  = 1
           AND A.ORG_IN_CODIGO      = VORG_IN_CODIGO
           AND A.ORG_TAU_ST_CODIGO  = 'G'
           AND A.ORD_TAB_IN_CODIGO  = 218
           AND A.ORD_SEQ_IN_CODIGO  = 1
           AND A.ORD_IN_CODIGO      = PORD_IN_CODIGO
           AND A.PLF_IN_SQOPERACAO  = PPFL_IN_SEQOPERACAO
           AND A.FIL_IN_CODIGO      = VFIL_IN_CODIGO;
      EXCEPTION WHEN OTHERS THEN
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 'NÃO FOI POSSÍVEL VERIFICAR INFORMAÇÕES DA ORDEM ' || PORD_IN_CODIGO MSG
          FROM DUAL;
          RETURN;
      END;
      IF PTIPO_OPERACAO IN ('INI', 'FIM') AND NVL(vORDEMVW.OPR_BO_APT_INIFIM, 'N') = 'N' THEN
          OPEN pRESULT FOR
          SELECT 'OK' RETORNO,
                 'OK' MSG
          FROM DUAL;
          RETURN;
      END IF; 
    -- VALIDA OPERADOR E SENHA
    BEGIN
      SELECT O.OPD_IN_CODIGO
      INTO vOPERADOR
      FROM MEGA.PRO_CADOPERADOR O, MEGA.PRO_CADOPERADORCMPESP E
      WHERE O.OPD_TAB_IN_CODIGO = E.OPD_TAB_IN_CODIGO
      AND O.OPD_PAD_IN_CODIGO = E.OPD_PAD_IN_CODIGO
      AND O.OPD_IN_CODIGO = E.OPD_IN_CODIGO
      AND UPPER(E.OPD_ST_SENHA) = UPPER(pSENHA);
    EXCEPTION WHEN NO_DATA_FOUND THEN
      vOPERADOR:= NULL;
    END; 
    IF vOPERADOR IS NULL THEN
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 'OPERADOR/SENHA INVÁLIDO' MSG
          FROM DUAL;
          RETURN;
    END IF;   
       IF pMAQUINA <> 'N' THEN
         IF PTIPO_OPERACAO = 'INI' THEN -- PARA O APONTAMENTO DE FIM DE CICLO, RECUPERA A MAQUINA QUE APONTOU NO INICIO
           IF NVL(pMAQUINA, '0') = '0' THEN
                OPEN pRESULT FOR
                SELECT 'ERRO' RETORNO,
                       'INFORME A MÁQUINA' MSG
                FROM DUAL;
                RETURN;
           END IF;
           vCMAQ_TAB_IN_CODIGO   := 221;     
           vCMAQ_PAD_IN_CODIGO   := 1;
           vCMAQ_IN_CODIGO       := TO_NUMBER(pMAQUINA);
         END IF;
       END IF;
     IF PTIPO_OPERACAO = 'INI' THEN
       -- VALIDA SE É PERMITIDO INICIA/FINALIZAR A OPERAÇÃO
       vVALIDA_APT:=
       F_VALIDA_APT_CICLO(pORG         => VORG_IN_CODIGO,
                          pFIL         => VFIL_IN_CODIGO,
                          pORDEM       => PORD_IN_CODIGO,
                          pSEQOPERACAO => PPFL_IN_SEQOPERACAO,
                          pOPERADOR    => vOPERADOR,
                          pTIPO        => PTIPO_OPERACAO,
                          pCENTRO      => VCENTRO,
                          pCMAQ_TAB_IN_CODIGO =>  vCMAQ_TAB_IN_CODIGO,
                          pCMAQ_PAD_IN_CODIGO =>  vCMAQ_PAD_IN_CODIGO,
                          pCMAQ_IN_CODIGO     =>  vCMAQ_IN_CODIGO    
                          );
       IF vVALIDA_APT <> 'OK' THEN
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 vVALIDA_APT MSG
          FROM DUAL;
          RETURN;
       END IF;
      vAPO_IN_SEQUENCIA      := MEGA.PCK_MEGA.PROXIMASEQUENCIATAB(226);
      vAPO_RE_TEMPOINICIAL := NVL(MEGA.MAN_PCK_UTIL.F_CONVERTESEGUNDOS(SUBSTR(TO_CHAR(SYSDATE, 'HH24:MI:SS'),0,8)),0);
      vAPO_RE_TEMPOFINAL   := NVL(MEGA.MAN_PCK_UTIL.F_CONVERTESEGUNDOS(SUBSTR(TO_CHAR(SYSDATE, 'HH24:MI:SS'),0,8)),0);            
      vAPO_RE_TEMPOTOTAL   := NVL((((SYSDATE - SYSDATE)*86400)+vAPO_RE_TEMPOFINAL-vAPO_RE_TEMPOINICIAL),0);
      --APONTANDO INÍCIO
       INSERT INTO MEGA.PRO_APONTAORDEM
        (
          APO_IN_SEQUENCIA,       ORG_TAB_IN_CODIGO,         ORG_PAD_IN_CODIGO,      ORG_IN_CODIGO,
          ORG_TAU_ST_CODIGO,      FIL_IN_CODIGO,             ORD_TAB_IN_CODIGO,      ORD_SEQ_IN_CODIGO,
          ORD_IN_CODIGO,          PLF_IN_SQOPERACAO,         COL_IN_CODIGO,          ATI_TAB_IN_CODIGO,
          ATI_PAD_IN_CODIGO,      ATI_IN_CODIGO,             APO_RE_QUANTIDADE,      APO_DT_APONTAMENTO,
          MAQ_TAB_IN_CODIGO,      MAQ_PAD_IN_CODIGO,         MAQ_IN_CODIGO,          FER_TAB_IN_CODIGO,
          FER_PAD_IN_CODIGO,      FER_IN_CODIGO,             GGM_ST_CODIGO,          GFE_ST_CODIGO,
          FML_TAB_IN_CODIGO,      FML_PAD_IN_CODIGO,         FML_IN_CODIGO,          APO_RE_TEMPOINICIAL,
          APO_RE_TEMPOFINAL,      APO_RE_TEMPOTOTAL,         APO_ST_DOCUMENTO,       USU_IN_APONTA,
          UNI_TAB_IN_CODIGO,      UNI_PAD_IN_CODIGO,         UNI_ST_UNIDADE,         APO_RE_QUANTIDADESEC,
          APO_BO_ENCERRA,         APO_IN_TURNO,              APO_IN_NRPESSOAS,       TMO_IN_CODIGO,
          APO_RE_QUANTIDADEREF,   APO_RE_QUANTIDADESECREF,   APO_RE_QUANTIDADEINT,   APO_RE_QUANTIDADESECINT,
          APO_IN_TABUNIDADESEC,   APO_IN_PADUNIDADESEC,      APO_ST_UNIDADESEC,      ALM_TAB_IN_CODIGO,
          ALM_PAD_IN_CODIGO,      ALM_IN_CODIGOP,            LOC_IN_CODIGOP,         ALM_IN_CODIGOB,
          LOC_IN_CODIGOB,         APO_CH_PROC,               NAT_TAB_IN_CODIGO,      NAT_PAD_IN_CODIGO,
          NAT_ST_CODIGOP,         NAT_ST_CODIGOB,            USU_IN_DIGITA,          OPD_TAB_IN_CODIGO,
          OPD_PAD_IN_CODIGO,      OPD_IN_CODIGO,             APO_ST_LOTEFORNE,       CMAQ_IN_CODIGO,
          APO_CH_ORIGEM,          CMAQ_TAB_IN_CODIGO,        CMAQ_PAD_IN_CODIGO
        )
        VALUES
        (
          vAPO_IN_SEQUENCIA,        53,                      1,                         VORG_IN_CODIGO,
          'G',                      VFIL_IN_CODIGO,            218,                    1,
          PORD_IN_CODIGO,           PPFL_IN_SEQOPERACAO,        NULL,                    204,
          1,                        1,                         0,                       SYSDATE,
          207,                      1,                         VCENTRO,                 NULL,
          NULL,                     NULL,                      NULL,                    NULL,
          NULL,                     NULL,                      NULL,                    vAPO_RE_TEMPOINICIAL,
          vAPO_RE_TEMPOFINAL,       vAPO_RE_TEMPOTOTAL,        NULL,                    1,
          103,                      1,                         'H',                    NULL,
          'N',                      1,                         NULL,                    NULL,
          0,                        0,                         0,                       0,
          NULL,                     NULL,                      NULL,                    NULL,
          NULL,                     NULL,                      NULL,                    NULL,
          NULL,                     'N',                       NULL,                    NULL,
          NULL,                     NULL,                      1,                       228,
          1,                        vOPERADOR,                 NULL,                    vCMAQ_IN_CODIGO,
          'M',                      vCMAQ_TAB_IN_CODIGO,       vCMAQ_PAD_IN_CODIGO);
          INSERT INTO MEGA.PRO_APONTAORDEMCMPESP
            (APO_IN_SEQUENCIA,
             APO_DT_INICIO,
             APO_DT_FIM,
             APO_BO_ENCERRADO,
             OPD_IN_CODIGO_AB,
             OPD_IN_CODIGO_EN,
             APO_DT_REGISTRO)
             VALUES(
             vAPO_IN_SEQUENCIA,
             SYSDATE,
             NULL,
             'N',
             vOPERADOR,
             NULL,
             SYSDATE
             );
     ELSE -- APONTANDO O FIM
      --vAPO_IN_SEQUENCIA:= NULL;
      BEGIN
        -- RECUPERA SEQUENCIA DA ORDEM
         SELECT E.APO_IN_SEQUENCIA, E.APO_DT_INICIO, APT.CMAQ_TAB_IN_CODIGO, APT.CMAQ_PAD_IN_CODIGO, APT.CMAQ_IN_CODIGO
         INTO vAPO_IN_SEQUENCIA, vDTINICIO, vCMAQ_TAB_IN_CODIGO, vCMAQ_PAD_IN_CODIGO, vCMAQ_IN_CODIGO
          FROM MEGA.PRO_APONTAORDEM APT, MEGA.PRO_APONTAORDEMCMPESP E
          WHERE 0=0
           AND APT.ORG_TAB_IN_CODIGO  = 53
           AND APT.ORG_PAD_IN_CODIGO  = 1
           AND APT.ORG_IN_CODIGO      = VORG_IN_CODIGO
           AND APT.ORG_TAU_ST_CODIGO  = 'G'
           AND APT.ORD_TAB_IN_CODIGO  = 218
           AND APT.ORD_SEQ_IN_CODIGO  = 1
           AND APT.ORD_IN_CODIGO      = PORD_IN_CODIGO
           AND APT.OPD_IN_CODIGO      = vOPERADOR
           and APT.PLF_IN_SQOPERACAO  = PPFL_IN_SEQOPERACAO
           AND APT.ATI_IN_CODIGO      = 1 
           AND APT.APO_IN_SEQUENCIA   = E.APO_IN_SEQUENCIA
           AND E.APO_DT_FIM           IS NULL;
      END;
      -- VALIDA SE É PERMITIDO INICIA/FINALIZAR A OPERAÇÃO
       vVALIDA_APT:=
       F_VALIDA_APT_CICLO(pORG         => VORG_IN_CODIGO,
                          pFIL         => VFIL_IN_CODIGO,
                          pORDEM       => PORD_IN_CODIGO,
                          pSEQOPERACAO => PPFL_IN_SEQOPERACAO,
                          pOPERADOR    => vOPERADOR,
                          pTIPO        => PTIPO_OPERACAO,
                          pCENTRO      => VCENTRO,
                          pCMAQ_TAB_IN_CODIGO =>  vCMAQ_TAB_IN_CODIGO,
                          pCMAQ_PAD_IN_CODIGO =>  vCMAQ_PAD_IN_CODIGO,
                          pCMAQ_IN_CODIGO     =>  vCMAQ_IN_CODIGO    
                          );
       IF vVALIDA_APT <> 'OK' THEN
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 vVALIDA_APT MSG
          FROM DUAL;
          RETURN;
       END IF;
      vAPO_RE_TEMPOINICIAL := NVL(MEGA.MAN_PCK_UTIL.F_CONVERTESEGUNDOS(SUBSTR(TO_CHAR(vDTINICIO, 'HH24:MI:SS'),0,8)),0);
      vAPO_RE_TEMPOFINAL   := NVL(MEGA.MAN_PCK_UTIL.F_CONVERTESEGUNDOS(SUBSTR(TO_CHAR(SYSDATE, 'HH24:MI:SS'),0,8)),0);            
      vAPO_RE_TEMPOTOTAL   := NVL((((SYSDATE - SYSDATE)*86400)+vAPO_RE_TEMPOFINAL-vAPO_RE_TEMPOINICIAL),0);
      UPDATE MEGA.PRO_APONTAORDEM E
      SET E.APO_RE_TEMPOINICIAL = vAPO_RE_TEMPOINICIAL,
          E.APO_RE_TEMPOFINAL   = vAPO_RE_TEMPOFINAL,  
          E.APO_RE_TEMPOTOTAL   = vAPO_RE_TEMPOTOTAL  
      WHERE E.APO_IN_SEQUENCIA  = vAPO_IN_SEQUENCIA;
      UPDATE MEGA.PRO_APONTAORDEMCMPESP E
      SET E.APO_DT_FIM = SYSDATE
         ,E.APO_BO_ENCERRADO = 'S'
         ,E.OPD_IN_CODIGO_EN = vOPERADOR
      WHERE E.APO_IN_SEQUENCIA = vAPO_IN_SEQUENCIA;
     END IF;
       MEGA.P_PROCESSOPENDENTEAPONTAMENTO(pApo_In_Sequencia  => vAPO_IN_SEQUENCIA,
                                         pOrg_In_Codigo     => VORG_IN_CODIGO,
                                         pFil_In_Codigo     => VFIL_IN_CODIGO,
                                         pOrd_Seq_In_Codigo => VORD_SEQ_IN_CODIGO,
                                         pOrd_In_Codigo     => PORD_IN_CODIGO) ;
     COMMIT;
     OPEN PRESULT FOR
     SELECT 'OK' RETORNO,
            'OPERAÇÃO REALIZADA COM SUCESSO' MSG
     FROM DUAL;
     RETURN;
   EXCEPTION WHEN OTHERS THEN
     VERRO:= SQLERRM;
     ROLLBACK;
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 'ERRO AO APONTAR ' || VERRO MSG
          FROM DUAL;
          RETURN;
   END;
   /*PROCEDURE P_APONTA_ORDEM_APP(
                             PORG_IN_CODIGO      IN MEGA.PRO_ORDENS.ORG_IN_CODIGO%TYPE,
                             PFIL_IN_CODIGO      IN MEGA.PRO_ORDENS.FIL_IN_CODIGO%TYPE,
                             PORD_IN_CODIGO      IN MEGA.PRO_ORDENS.ORD_IN_CODIGO%TYPE,
                             PORD_SEQ_IN_CODIGO  IN MEGA.PRO_ORDENS.ORD_SEQ_IN_CODIGO%TYPE,
                             PPFL_IN_SEQOPERACAO IN MEGA.PRO_PROG_ORDEM.PLF_IN_SQOPERACAO%TYPE,
                             PTIPO_OPERACAO      VARCHAR2,
                             PUSUARIO            NUMBER,
                             pOPERADOR           NUMBER,
                             pCENTRO             NUMBER,
                             pMAQUINA            VARCHAR2,
                             pOPERACAO           NUMBER,
                             pSENHA              VARCHAR2,
                             PRESULT IN OUT SYS_REFCURSOR
                             ) IS
    vORDEM NUMBER;
    VPRIORIDADE NUMBER;
    VPRIORIDADE_ORD_ABERTURA NUMBER;
    vOPD_FIM NUMBER;
    vAPO_IN_SEQUENCIA NUMBER;
    vAPO_RE_TEMPOINICIAL   NUMBER;
    vAPO_RE_TEMPOFINAL     NUMBER;
    vAPO_RE_TEMPOTOTAL     NUMBER;
    VERRO VARCHAR2(4000);
    vEXISTE NUMBER;
    vVALIDA_USUARIO VARCHAR2(500);
    vUSUARIO NUMBER;
    vVALIDA_APT VARCHAR2(4000);
    vOPERADOR NUMBER;
    vDTINICIO DATE;
    vCMAQ_TAB_IN_CODIGO   NUMBER;     
    vCMAQ_PAD_IN_CODIGO   NUMBER;
    vCMAQ_IN_CODIGO       NUMBER;
    vORDEMVW MEGA.CCS_VW_SALDO_PROG_ORDEM_APO%ROWTYPE;
   BEGIN
    -- RECUPERA INFORMAÇÕES DA ORDEM
      BEGIN
         SELECT * 
         INTO vORDEMVW
         FROM MEGA.CCS_VW_SALDO_PROG_ORDEM_APO A
         WHERE A.ORG_TAB_IN_CODIGO  = 53
           AND A.ORG_PAD_IN_CODIGO  = 1
           AND A.ORG_IN_CODIGO      = PORG_IN_CODIGO
           AND A.ORG_TAU_ST_CODIGO  = 'G'
           AND A.ORD_TAB_IN_CODIGO  = 218
           AND A.ORD_SEQ_IN_CODIGO  = 1
           AND A.ORD_IN_CODIGO      = PORD_IN_CODIGO
           AND A.PLF_IN_SQOPERACAO  = PPFL_IN_SEQOPERACAO;
      EXCEPTION WHEN OTHERS THEN
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 'NÃO FOI POSSÍVEL VERIFICAR INFORMAÇÕES DA ORDEM ' || PORD_IN_CODIGO MSG
          FROM DUAL;
          RETURN;
      END;
      IF PTIPO_OPERACAO IN ('INI', 'FIM') AND NVL(vORDEMVW.OPR_BO_APT_INIFIM, 'N') = 'N' THEN
          OPEN pRESULT FOR
          SELECT 'OK' RETORNO,
                 'OK' MSG
          FROM DUAL;
          RETURN;
      END IF; 
    -- VALIDA OPERADOR E SENHA
    BEGIN
      SELECT O.OPD_IN_CODIGO
      INTO vOPERADOR
      FROM MEGA.PRO_CADOPERADOR O, MEGA.PRO_CADOPERADORCMPESP E
      WHERE O.OPD_TAB_IN_CODIGO = E.OPD_TAB_IN_CODIGO
      AND O.OPD_PAD_IN_CODIGO = E.OPD_PAD_IN_CODIGO
      AND O.OPD_IN_CODIGO = E.OPD_IN_CODIGO
      AND UPPER(E.OPD_ST_SENHA) = UPPER(pSENHA);
    EXCEPTION WHEN NO_DATA_FOUND THEN
      vOPERADOR:= NULL;
    END; 
    IF vOPERADOR IS NULL THEN
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 'OPERADOR/SENHA INVÁLIDO' MSG
          FROM DUAL;
          RETURN;
    END IF;   
       IF pMAQUINA <> 'N' THEN
         IF PTIPO_OPERACAO = 'INI' THEN -- PARA O APONTAMENTO DE FIM DE CICLO, RECUPERA A MAQUINA QUE APONTOU NO INICIO
           IF NVL(pMAQUINA, '0') = '0' THEN
                OPEN pRESULT FOR
                SELECT 'ERRO' RETORNO,
                       'INFORME A MÁQUINA' MSG
                FROM DUAL;
                RETURN;
           END IF;
           vCMAQ_TAB_IN_CODIGO   := 221;     
           vCMAQ_PAD_IN_CODIGO   := 1;
           vCMAQ_IN_CODIGO       := TO_NUMBER(pMAQUINA);
         END IF;
       END IF;
     IF PTIPO_OPERACAO = 'INI' THEN
       -- VALIDA SE É PERMITIDO INICIA/FINALIZAR A OPERAÇÃO
       vVALIDA_APT:=
       F_VALIDA_APT_CICLO(pORG         => PORG_IN_CODIGO,
                          pFIL         => PFIL_IN_CODIGO,
                          pORDEM       => PORD_IN_CODIGO,
                          pSEQOPERACAO => PPFL_IN_SEQOPERACAO,
                          pOPERADOR    => vOPERADOR,
                          pTIPO        => PTIPO_OPERACAO,
                          pCENTRO      => pCENTRO,
                          pCMAQ_TAB_IN_CODIGO =>  vCMAQ_TAB_IN_CODIGO,
                          pCMAQ_PAD_IN_CODIGO =>  vCMAQ_PAD_IN_CODIGO,
                          pCMAQ_IN_CODIGO     =>  vCMAQ_IN_CODIGO    
                          );
       IF vVALIDA_APT <> 'OK' THEN
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 vVALIDA_APT MSG
          FROM DUAL;
          RETURN;
       END IF;
      vAPO_IN_SEQUENCIA      := MEGA.PCK_MEGA.PROXIMASEQUENCIATAB(226);
      vAPO_RE_TEMPOINICIAL := NVL(MEGA.MAN_PCK_UTIL.F_CONVERTESEGUNDOS(SUBSTR(TO_CHAR(SYSDATE, 'HH24:MI:SS'),0,8)),0);
      vAPO_RE_TEMPOFINAL   := NVL(MEGA.MAN_PCK_UTIL.F_CONVERTESEGUNDOS(SUBSTR(TO_CHAR(SYSDATE, 'HH24:MI:SS'),0,8)),0);            
      vAPO_RE_TEMPOTOTAL   := NVL((((SYSDATE - SYSDATE)*86400)+vAPO_RE_TEMPOFINAL-vAPO_RE_TEMPOINICIAL),0);
      --APONTANDO INÍCIO
       INSERT INTO MEGA.PRO_APONTAORDEM
        (
          APO_IN_SEQUENCIA,       ORG_TAB_IN_CODIGO,         ORG_PAD_IN_CODIGO,      ORG_IN_CODIGO,
          ORG_TAU_ST_CODIGO,      FIL_IN_CODIGO,             ORD_TAB_IN_CODIGO,      ORD_SEQ_IN_CODIGO,
          ORD_IN_CODIGO,          PLF_IN_SQOPERACAO,         COL_IN_CODIGO,          ATI_TAB_IN_CODIGO,
          ATI_PAD_IN_CODIGO,      ATI_IN_CODIGO,             APO_RE_QUANTIDADE,      APO_DT_APONTAMENTO,
          MAQ_TAB_IN_CODIGO,      MAQ_PAD_IN_CODIGO,         MAQ_IN_CODIGO,          FER_TAB_IN_CODIGO,
          FER_PAD_IN_CODIGO,      FER_IN_CODIGO,             GGM_ST_CODIGO,          GFE_ST_CODIGO,
          FML_TAB_IN_CODIGO,      FML_PAD_IN_CODIGO,         FML_IN_CODIGO,          APO_RE_TEMPOINICIAL,
          APO_RE_TEMPOFINAL,      APO_RE_TEMPOTOTAL,         APO_ST_DOCUMENTO,       USU_IN_APONTA,
          UNI_TAB_IN_CODIGO,      UNI_PAD_IN_CODIGO,         UNI_ST_UNIDADE,         APO_RE_QUANTIDADESEC,
          APO_BO_ENCERRA,         APO_IN_TURNO,              APO_IN_NRPESSOAS,       TMO_IN_CODIGO,
          APO_RE_QUANTIDADEREF,   APO_RE_QUANTIDADESECREF,   APO_RE_QUANTIDADEINT,   APO_RE_QUANTIDADESECINT,
          APO_IN_TABUNIDADESEC,   APO_IN_PADUNIDADESEC,      APO_ST_UNIDADESEC,      ALM_TAB_IN_CODIGO,
          ALM_PAD_IN_CODIGO,      ALM_IN_CODIGOP,            LOC_IN_CODIGOP,         ALM_IN_CODIGOB,
          LOC_IN_CODIGOB,         APO_CH_PROC,               NAT_TAB_IN_CODIGO,      NAT_PAD_IN_CODIGO,
          NAT_ST_CODIGOP,         NAT_ST_CODIGOB,            USU_IN_DIGITA,          OPD_TAB_IN_CODIGO,
          OPD_PAD_IN_CODIGO,      OPD_IN_CODIGO,             APO_ST_LOTEFORNE,       CMAQ_IN_CODIGO,
          APO_CH_ORIGEM,          CMAQ_TAB_IN_CODIGO,        CMAQ_PAD_IN_CODIGO
        )
        VALUES
        (
          vAPO_IN_SEQUENCIA,        53,                      1,                         PORG_IN_CODIGO,
          'G',                      PFIL_IN_CODIGO,            218,                    1,
          PORD_IN_CODIGO,           PPFL_IN_SEQOPERACAO,        NULL,                    204,
          1,                        1,                         0,                       SYSDATE,
          207,                      1,                         pCENTRO,                 NULL,
          NULL,                     NULL,                      NULL,                    NULL,
          NULL,                     NULL,                      NULL,                    vAPO_RE_TEMPOINICIAL,
          vAPO_RE_TEMPOFINAL,       vAPO_RE_TEMPOTOTAL,        NULL,                    1,
          103,                      1,                         'H',                    NULL,
          'N',                      1,                         NULL,                    NULL,
          0,                        0,                         0,                       0,
          NULL,                     NULL,                      NULL,                    NULL,
          NULL,                     NULL,                      NULL,                    NULL,
          NULL,                     'N',                       NULL,                    NULL,
          NULL,                     NULL,                      1,                       228,
          1,                        vOPERADOR,                 NULL,                    vCMAQ_IN_CODIGO,
          'M',                      vCMAQ_TAB_IN_CODIGO,       vCMAQ_PAD_IN_CODIGO);
          INSERT INTO MEGA.PRO_APONTAORDEMCMPESP
            (APO_IN_SEQUENCIA,
             APO_DT_INICIO,
             APO_DT_FIM,
             APO_BO_ENCERRADO,
             OPD_IN_CODIGO_AB,
             OPD_IN_CODIGO_EN,
             APO_DT_REGISTRO)
             VALUES(
             vAPO_IN_SEQUENCIA,
             SYSDATE,
             NULL,
             'N',
             vOPERADOR,
             NULL,
             SYSDATE
             );
     ELSE -- APONTANDO O FIM
      --vAPO_IN_SEQUENCIA:= NULL;
      BEGIN
        -- RECUPERA SEQUENCIA DA ORDEM
         SELECT E.APO_IN_SEQUENCIA, E.APO_DT_INICIO, APT.CMAQ_TAB_IN_CODIGO, APT.CMAQ_PAD_IN_CODIGO, APT.CMAQ_IN_CODIGO
         INTO vAPO_IN_SEQUENCIA, vDTINICIO, vCMAQ_TAB_IN_CODIGO, vCMAQ_PAD_IN_CODIGO, vCMAQ_IN_CODIGO
          FROM MEGA.PRO_APONTAORDEM APT, MEGA.PRO_APONTAORDEMCMPESP E
          WHERE 0=0
           AND APT.ORG_TAB_IN_CODIGO  = 53
           AND APT.ORG_PAD_IN_CODIGO  = 1
           AND APT.ORG_IN_CODIGO      = PORG_IN_CODIGO
           AND APT.ORG_TAU_ST_CODIGO  = 'G'
           AND APT.ORD_TAB_IN_CODIGO  = 218
           AND APT.ORD_SEQ_IN_CODIGO  = 1
           AND APT.ORD_IN_CODIGO      = PORD_IN_CODIGO
           AND APT.OPD_IN_CODIGO      = vOPERADOR
           and APT.PLF_IN_SQOPERACAO  = PPFL_IN_SEQOPERACAO
           AND APT.ATI_IN_CODIGO      = 1 
           AND APT.APO_IN_SEQUENCIA   = E.APO_IN_SEQUENCIA
           AND E.APO_DT_FIM           IS NULL;
      END;
      -- VALIDA SE É PERMITIDO INICIA/FINALIZAR A OPERAÇÃO
       vVALIDA_APT:=
       F_VALIDA_APT_CICLO(pORG         => PORG_IN_CODIGO,
                          pFIL         => PFIL_IN_CODIGO,
                          pORDEM       => PORD_IN_CODIGO,
                          pSEQOPERACAO => PPFL_IN_SEQOPERACAO,
                          pOPERADOR    => vOPERADOR,
                          pTIPO        => PTIPO_OPERACAO,
                          pCENTRO      => pCENTRO,
                          pCMAQ_TAB_IN_CODIGO =>  vCMAQ_TAB_IN_CODIGO,
                          pCMAQ_PAD_IN_CODIGO =>  vCMAQ_PAD_IN_CODIGO,
                          pCMAQ_IN_CODIGO     =>  vCMAQ_IN_CODIGO    
                          );
       IF vVALIDA_APT <> 'OK' THEN
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 vVALIDA_APT MSG
          FROM DUAL;
          RETURN;
       END IF;
      vAPO_RE_TEMPOINICIAL := NVL(MEGA.MAN_PCK_UTIL.F_CONVERTESEGUNDOS(SUBSTR(TO_CHAR(vDTINICIO, 'HH24:MI:SS'),0,8)),0);
      vAPO_RE_TEMPOFINAL   := NVL(MEGA.MAN_PCK_UTIL.F_CONVERTESEGUNDOS(SUBSTR(TO_CHAR(SYSDATE, 'HH24:MI:SS'),0,8)),0);            
      vAPO_RE_TEMPOTOTAL   := NVL((((SYSDATE - SYSDATE)*86400)+vAPO_RE_TEMPOFINAL-vAPO_RE_TEMPOINICIAL),0);
      UPDATE MEGA.PRO_APONTAORDEM E
      SET E.APO_RE_TEMPOINICIAL = vAPO_RE_TEMPOINICIAL,
          E.APO_RE_TEMPOFINAL   = vAPO_RE_TEMPOFINAL,  
          E.APO_RE_TEMPOTOTAL   = vAPO_RE_TEMPOTOTAL  
      WHERE E.APO_IN_SEQUENCIA  = vAPO_IN_SEQUENCIA;
      UPDATE MEGA.PRO_APONTAORDEMCMPESP E
      SET E.APO_DT_FIM = SYSDATE
         ,E.APO_BO_ENCERRADO = 'S'
         ,E.OPD_IN_CODIGO_EN = vOPERADOR
      WHERE E.APO_IN_SEQUENCIA = vAPO_IN_SEQUENCIA;
     END IF;
       MEGA.P_PROCESSOPENDENTEAPONTAMENTO(pApo_In_Sequencia  => vAPO_IN_SEQUENCIA,
                                         pOrg_In_Codigo     => PORG_IN_CODIGO,
                                         pFil_In_Codigo     => PFIL_IN_CODIGO,
                                         pOrd_Seq_In_Codigo => PORD_SEQ_IN_CODIGO,
                                         pOrd_In_Codigo     => PORD_IN_CODIGO) ;
     COMMIT;
     OPEN PRESULT FOR
     SELECT 'OK' RETORNO,
            'OPERAÇÃO REALIZADA COM SUCESSO' MSG
     FROM DUAL;
     RETURN;
   EXCEPTION WHEN OTHERS THEN
     VERRO:= SQLERRM;
     ROLLBACK;
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 'ERRO AO APONTAR ' || VERRO MSG
          FROM DUAL;
          RETURN;
   END;*/
  FUNCTION F_VALIDA_APT_CICLO(
     pORG NUMBER, 
     pFIL NUMBER, 
     pORDEM NUMBER, 
     pSEQOPERACAO NUMBER,
     pOPERADOR NUMBER,
     pTIPO VARCHAR2,
     pCENTRO NUMBER,
     pCMAQ_TAB_IN_CODIGO   NUMBER,  
     pCMAQ_PAD_IN_CODIGO   NUMBER,
     pCMAQ_IN_CODIGO       NUMBER
     )
  RETURN VARCHAR2 IS
    vINICIO DATE;
    vFIM DATE;
    vOPERADOR NUMBER;
    vEXISTE NUMBER;
    vORDEMVW MEGA.CCS_VW_SALDO_PROG_ORDEM_APO%ROWTYPE;
    vOUTRAS_ORDENS VARCHAR2(4000);
    vORD_ST_SITUACAO MEGA.PRO_ORDENS.ORD_ST_SITUACAO%TYPE;
    vPOD_ST_SITUACAO MEGA.PRO_PROG_ORDEM.POD_ST_SITUACAO%TYPE;
  BEGIN
    /*
    VALIDA SE PODE INICIAR/FINALIZAR UM CICLO
    VALIDA SE O OPERADOR JA TEM OUTRA ORDEM EM ANDAMENTO
    */  
  /*  RETURN
     pORG 
    || '-' || pFIL 
    || '-' || pORDEM 
    || '-' || pSEQOPERACAO 
    || '-' || pOPERADOR 
    || '-' || pTIPO 
    || '-' || pCENTRO 
    || '-' || pCMAQ_TAB_IN_CODIGO    
    || '-' || pCMAQ_PAD_IN_CODIGO  
    || '-' || pCMAQ_IN_CODIGO  ;   */ 
      BEGIN
       SELECT COUNT(*)
       INTO vEXISTE
       FROM MEGA.PRO_APONTAORDEM P, MEGA.PRO_APONTAORDEMCMPESP E, MEGA.PRO_ATIVIDADE A
       WHERE P.APO_IN_SEQUENCIA = E.APO_IN_SEQUENCIA
       AND P.ATI_TAB_IN_CODIGO = A.ATI_TAB_IN_CODIGO
       AND P.ATI_PAD_IN_CODIGO = A.ATI_PAD_IN_CODIGO
       AND P.ATI_IN_CODIGO     = A.ATI_IN_CODIGO
       AND A.ATI_CH_PRODUTIVA  = 'I'
       AND E.APO_DT_FIM        IS NULL
       AND P.MAQ_TAB_IN_CODIGO = 207
       AND P.MAQ_PAD_IN_CODIGO = 1
       AND P.MAQ_IN_CODIGO     = pCENTRO
       AND NVL(P.CMAQ_TAB_IN_CODIGO, 0) = NVL(pCMAQ_TAB_IN_CODIGO, 0)
       AND NVL(P.CMAQ_PAD_IN_CODIGO, 0) = NVL(pCMAQ_PAD_IN_CODIGO, 0)
       AND NVL(P.CMAQ_IN_CODIGO, 0)     = NVL(pCMAQ_IN_CODIGO, 0);
     EXCEPTION WHEN NO_DATA_FOUND THEN
       vEXISTE:= 0;
     END;  
     IF vEXISTE > 0 THEN
       RETURN 'EXISTE UM APONTAMENTO IMPRODUTIVO EM ANDAMENTO QUE DEVE SER FINALIZADO';
     END IF;
      -- RECUPERA INFORMAÇÕES DA ORDEM
      BEGIN
         SELECT * 
         INTO vORDEMVW
         FROM MEGA.CCS_VW_SALDO_PROG_ORDEM_APO A
         WHERE A.ORG_TAB_IN_CODIGO  = 53
           AND A.ORG_PAD_IN_CODIGO  = 1
           AND A.ORG_IN_CODIGO      = PORG
           AND A.ORG_TAU_ST_CODIGO  = 'G'
           AND A.ORD_TAB_IN_CODIGO  = 218
           AND A.ORD_SEQ_IN_CODIGO  = 1
           AND A.ORD_IN_CODIGO      = pORDEM
           AND A.PLF_IN_SQOPERACAO  = pSEQOPERACAO;
      EXCEPTION WHEN OTHERS THEN
         IF pTIPO = 'FIM' THEN
            BEGIN
               SELECT ORD.ORD_ST_SITUACAO,
                      PR.POD_ST_SITUACAO
               INTO   vORD_ST_SITUACAO,
                      vPOD_ST_SITUACAO
               FROM   MEGA.PRO_ORDENS ORD,
                      MEGA.PRO_PROG_ORDEM PR
               WHERE  ORD.ORG_TAB_IN_CODIGO = PR.ORG_TAB_IN_CODIGO
                 AND  ORD.ORG_PAD_IN_CODIGO = PR.ORG_PAD_IN_CODIGO
                 AND  ORD.ORG_IN_CODIGO     = PR.ORG_IN_CODIGO
                 AND  ORD.ORG_TAU_ST_CODIGO = PR.ORG_TAU_ST_CODIGO
                 AND  ORD.ORD_TAB_IN_CODIGO = PR.ORD_TAB_IN_CODIGO
                 AND  ORD.ORD_SEQ_IN_CODIGO = PR.ORD_SEQ_IN_CODIGO
                 AND  ORD.ORD_IN_CODIGO     = PR.ORD_IN_CODIGO
                 AND  ORD.ORG_TAB_IN_CODIGO = 53
                 AND  ORD.ORG_PAD_IN_CODIGO = 1
                 AND  ORD.ORG_IN_CODIGO     = pORG
                 AND  ORD.ORG_TAU_ST_CODIGO = 'G'
                 AND  ORD.ORD_TAB_IN_CODIGO = 218
                 AND  ORD.ORD_SEQ_IN_CODIGO = 1
                 AND  ORD.ORD_IN_CODIGO     = pORDEM
                 AND  PR.PLF_IN_SQOPERACAO  = pSEQOPERACAO;
               IF vORD_ST_SITUACAO = 'EN' OR vPOD_ST_SITUACAO = 'EN' THEN
                  vORDEMVW.OPR_BO_APT_INIFIM := 'S';
               ELSE
                  RETURN 'NÃO FOI POSSÍVEL VERIFICAR INFORMAÇÕES DA ORDEM ' || pORDEM;
               END IF;
            EXCEPTION WHEN OTHERS THEN
               RETURN 'NÃO FOI POSSÍVEL VERIFICAR INFORMAÇÕES DA ORDEM ' || pORDEM;
            END;
         ELSE
            RETURN 'NÃO FOI POSSÍVEL VERIFICAR INFORMAÇÕES DA ORDEM ' || pORDEM;
         END IF;
      END;
      -- VERIFICA SE O OPERADOR TEM ALGUM CICLO INACABADO DE OUTRA ORDEM
      BEGIN
        SELECT LISTAGG(DISTINCT D.ORD_IN_CODIGO, '/')
        INTO vOUTRAS_ORDENS
        FROM (
        SELECT E.APO_DT_INICIO INICIO,
               E.APO_DT_FIM FIM,
               APT.OPD_IN_CODIGO USUARIO,
               APT.ORD_IN_CODIGO
        FROM MEGA.PRO_APONTAORDEM APT, MEGA.PRO_APONTAORDEMCMPESP E
        WHERE 0=0
         AND APT.ORG_TAB_IN_CODIGO  = 53
         AND APT.ORG_PAD_IN_CODIGO  = 1
         AND APT.ORG_IN_CODIGO      = PORG
         AND APT.ORG_TAU_ST_CODIGO  = 'G'
         AND APT.ORD_TAB_IN_CODIGO  = 218
         AND APT.ORD_SEQ_IN_CODIGO  = 1
         AND APT.ORD_IN_CODIGO      <> pORDEM
--         AND APT.USU_IN_APONTA      = 1 --pOPERADOR
         AND APT.OPD_IN_CODIGO      = pOPERADOR
         --and APT.PLF_IN_SQOPERACAO  = pSEQOPERACAO
         AND APT.ATI_IN_CODIGO      = 1 
         AND APT.APO_IN_SEQUENCIA = E.APO_IN_SEQUENCIA
        -- AND APT.APO_DT_APONTAMENTO >= TRUNC(SYSDATE - 5)
         AND NOT EXISTS(
             SELECT NULL FROM
             PRO_PROG_ORDEM PR
             WHERE 0=0
             AND APT.ORG_TAB_IN_CODIGO  = PR.ORG_TAB_IN_CODIGO 
             AND APT.ORG_PAD_IN_CODIGO  = PR.ORG_PAD_IN_CODIGO 
             AND APT.ORG_IN_CODIGO      = PR.ORG_IN_CODIGO     
             AND APT.ORG_TAU_ST_CODIGO  = PR.ORG_TAU_ST_CODIGO 
             AND APT.ORD_TAB_IN_CODIGO  = PR.ORD_TAB_IN_CODIGO 
             AND APT.ORD_SEQ_IN_CODIGO  = PR.ORD_SEQ_IN_CODIGO 
             AND APT.ORD_IN_CODIGO      = PR.ORD_IN_CODIGO     
             AND APT.PLF_IN_SQOPERACAO  = PR.PLF_IN_SQOPERACAO
             AND PR.POD_ST_SITUACAO     IN ('EN', 'CA') 
           )
          AND NOT EXISTS(
             SELECT NULL FROM
             PRO_ORDENS ORD
             WHERE 0=0
             AND APT.ORG_TAB_IN_CODIGO  = ORD.ORG_TAB_IN_CODIGO 
             AND APT.ORG_PAD_IN_CODIGO  = ORD.ORG_PAD_IN_CODIGO 
             AND APT.ORG_IN_CODIGO      = ORD.ORG_IN_CODIGO     
             AND APT.ORG_TAU_ST_CODIGO  = ORD.ORG_TAU_ST_CODIGO 
             AND APT.ORD_TAB_IN_CODIGO  = ORD.ORD_TAB_IN_CODIGO 
             AND APT.ORD_SEQ_IN_CODIGO  = ORD.ORD_SEQ_IN_CODIGO 
             AND APT.ORD_IN_CODIGO      = ORD.ORD_IN_CODIGO     
             AND ORD.ORD_ST_SITUACAO    IN ('EN', 'CA') 
           )
         ) D 
         WHERE D.FIM IS NULL;
      EXCEPTION WHEN NO_DATA_FOUND THEN
          vOUTRAS_ORDENS:= NULL;
      END;
    /*  IF vOUTRAS_ORDENS IS NOT NULL  THEN
        RETURN 'JÁ EXISTE OUTRA ORDEM(' || vOUTRAS_ORDENS || ') EM OPERAÇÃO PARA ESSE OPERADOR.';
      END IF;*/
        -- RECUPERA DADOS DO ULTIMO CICLO DA ORDEM
      BEGIN
        SELECT D.INICIO, D.FIM, D.USUARIO
        INTO vINICIO, vFIM, vOPERADOR
        FROM (
        SELECT E.APO_DT_INICIO INICIO,
             E.APO_DT_FIM FIM,
             APT.OPD_IN_CODIGO USUARIO
        FROM MEGA.PRO_APONTAORDEM APT, MEGA.PRO_APONTAORDEMCMPESP E
        WHERE 0=0
         AND APT.ORG_TAB_IN_CODIGO  = 53
         AND APT.ORG_PAD_IN_CODIGO  = 1
         AND APT.ORG_IN_CODIGO      = PORG
         AND APT.ORG_TAU_ST_CODIGO  = 'G'
         AND APT.ORD_TAB_IN_CODIGO  = 218
         AND APT.ORD_SEQ_IN_CODIGO  = 1
         AND APT.ORD_IN_CODIGO      = pORDEM
         --AND APT.USU_IN_APONTA      = pOPERADOR
         AND APT.OPD_IN_CODIGO      = pOPERADOR
         and APT.PLF_IN_SQOPERACAO  = pSEQOPERACAO
         AND APT.ATI_IN_CODIGO      = 1 
         AND APT.APO_IN_SEQUENCIA   = E.APO_IN_SEQUENCIA
--         AND APT.APO_DT_APONTAMENTO >= TRUNC(SYSDATE - 5)
         ) D 
         WHERE D.FIM IS NULL;
      EXCEPTION WHEN NO_DATA_FOUND THEN
          vINICIO:= NULL;
          vFIM:= NULL;
          vOPERADOR:= NULL;
      END;
      IF pTIPO IN ('INI', 'FIM') AND NVL(vORDEMVW.OPR_BO_APT_INIFIM, 'N') = 'N' THEN
        RETURN 'ESSA OPERAÇÃO NÃO PERMITE APONTAMENTO DE INÍCIO E FIM. APONTE APENAS A QUANTIDADE';
      END IF;     
      IF pTIPO = 'INI' THEN
        IF vINICIO IS NULL THEN
          RETURN 'OK';
        END IF;
        IF vFIM IS NULL THEN
          RETURN 'FINALIZE O CICLO ATUAL ANTES DE ABRIR UM NOVO';
        END IF;
        RETURN 'OK';
      ELSIF pTIPO = 'FIM' THEN
        IF vINICIO IS NULL THEN
          RETURN 'INICIE UM CICLO ANTES DE FINALIZAR.';
        END IF;
        IF vFIM IS NOT NULL THEN
          RETURN 'INICIE UM CICLO ANTES DE FINALIZAR.';
        END IF;
        IF NVL(vOPERADOR,0) <> NVL(POPERADOR,1) THEN
           RETURN 'O OPERADOR INFORMADO ESTÁ DIFERENTE DO QUE INICIOU O CICLO';
        END IF;
        RETURN 'OK';
      ELSIF pTIPO = 'QTDE' THEN  
        IF NVL(vORDEMVW.OPR_BO_APT_INIFIM, 'N') = 'N' THEN -- VERIFICA SE A OPERAÇÃO É DE APONTAMENTO DE QTDE A PENAS
          RETURN 'OK';
        END IF;
        IF vINICIO IS NULL THEN
          RETURN 'INICIE UM CICLO ANTES DE APONTAR QUANTIDADE.';
        END IF;
        IF vFIM IS NOT NULL THEN
          RETURN 'INICIE UM CICLO ANTES DE APONTAR QUANTIDADE..';
        END IF;
        IF NVL(vOPERADOR,0) <> NVL(POPERADOR,1) THEN
           RETURN 'O OPERADOR INFORMADO ESTÁ DIFERENTE DO QUE INICIOU O CICLO';
        END IF;
        RETURN 'OK';
      ELSE
        RETURN 'OPÇÃO INVALIDA';
      END IF;
  END;
  PROCEDURE P_GET_CICLOS_ORDEM(
       pORG NUMBER
      ,pSEQ NUMBER
      ,pFIL NUMBER
      ,pORDEM NUMBER
      ,pSEQOPERACAO NUMBER
      ,PCENTRO      NUMBER
      ,pRESULT OUT SYS_REFCURSOR)IS
  BEGIN
    /*----------------------------------------------------------------------------
      [2026-09-03 - RONALDO FAJAN]
      Passou a devolver o HISTORICO COMPLETO DA ORDEM: todos os ciclos, produtivos
      e improdutivos, em TODAS as operacoes e centros de trabalho, sem corte de data.
      Antes: 1a perna trazia so a operacao selecionada e so atividade produtiva
      (ATI_IN_CODIGO = 1); 2a perna trazia as paradas do CENTRO DE TRABALHO do dia
      (MAQ_IN_CODIGO = pCENTRO / APO_DT_INICIO >= TRUNC(SYSDATE)), que nem eram
      da ordem - por isso a tela misturava parada de maquina com ciclo da ordem.
      Colunas novas: "OPERAÇÃO" e "CENTRO DE TRABALHO".
      Colunas antigas mantidas (APO_IN_SEQUENCIA, INICIO, FIM, QTDE, OPERADOR,
      "MÁQUINA", "ATIVIDADE") porque os apps escondem/leem pelo nome.
      Parametros pSEQOPERACAO e pCENTRO ficam na assinatura por compatibilidade
      com Apontamento / ApontamentoInter.
    ----------------------------------------------------------------------------*/
    OPEN pRESULT FOR
    SELECT
       D.APO_IN_SEQUENCIA,
       D.INICIO,
       D.FIM,
       D.QTDE,
       D.OPERADOR,
       D.CMAQ_ST_DESCRICAO "MÁQUINA",
       D.ATI_ST_NOME       "ATIVIDADE",
       D.OPERACAO          "OPERAÇÃO",
       D.CENTRO            "CENTRO DE TRABALHO"
    FROM (
      SELECT
             D.APO_IN_SEQUENCIA,
             TO_CHAR(D.INICIO, 'DD/MM/YYYY HH24:MI:SS') INICIO,
             TO_CHAR(D.FIM,    'DD/MM/YYYY HH24:MI:SS') FIM,
             --QTDE APONTADA NO CICLO (parada nao tem quantidade)
             CASE
               WHEN D.ATI_CH_PRODUTIVA = 'I' THEN 0
               ELSE
               (
                 SELECT NVL(SUM(QT.APO_RE_QUANTIDADE),0)
                 FROM PRO_APONTAORDEM QT
                 WHERE 0=0
                 AND D.ORG_TAB_IN_CODIGO  = QT.ORG_TAB_IN_CODIGO
                 AND D.ORG_PAD_IN_CODIGO  = QT.ORG_PAD_IN_CODIGO
                 AND D.ORG_IN_CODIGO      = QT.ORG_IN_CODIGO
                 AND D.ORG_TAU_ST_CODIGO  = QT.ORG_TAU_ST_CODIGO
                 AND D.ORD_TAB_IN_CODIGO  = QT.ORD_TAB_IN_CODIGO
                 AND D.ORD_SEQ_IN_CODIGO  = QT.ORD_SEQ_IN_CODIGO
                 AND D.ORD_IN_CODIGO      = QT.ORD_IN_CODIGO
                 AND D.PLF_IN_SQOPERACAO  = QT.PLF_IN_SQOPERACAO
                 AND QT.APO_DT_APONTAMENTO BETWEEN D.INICIO AND NVL(D.FIM, SYSDATE)
                 AND QT.OPD_IN_CODIGO      = D.OPD_IN_CODIGO
               )
             END QTDE,
             D.OPERADOR,
             D.CMAQ_ST_DESCRICAO,
             D.ATI_ST_NOME,
             D.PLF_IN_SQOPERACAO || ' - ' || NVL(D.OPR_ST_OPERACAO,'-') OPERACAO,
             D.MAQ_IN_CODIGO     || ' - ' || NVL(D.MAQ_ST_NOME,'-')     CENTRO,
             D.INICIO INICIO_DT,
             D.PLF_IN_SQOPERACAO
      FROM (
          /*[2026-09-16 - RONALDO FAJAN] OR reescrito como UNION ALL.
            O predicado seletivo (ORD_IN_CODIGO = pORDEM) estava DENTRO de um OR; o unico
            predicado fora dele era ORG_IN_CODIGO = PORG. Quando o otimizador nao expandia
            esse OR, sobrava como acesso unico o indice IDX$$_00330002, sobre
            PRO_APONTAORDEM(ORG_IN_CODIGO) - coluna com UM unico valor distinto em 213 mil
            linhas. O range scan lia a tabela toda e o nested loop com 7 tabelas em cima
            gerava 232 MILHOES de buffer gets: 37 minutos por execucao, prendendo a thread
            do gateway ate a API parar de responder (503).
            As duas pernas sao mutuamente exclusivas (= pORDEM x IS NULL), entao UNION ALL
            devolve exatamente o mesmo conjunto - conferido em 4 ordens, mesma contagem e
            mesma assinatura de conteudo. E, sem OR, nao existe expansao para o otimizador
            deixar de fazer: o plano ruim deixa de ser alcancavel. */
          SELECT
                 E.APO_DT_INICIO   INICIO,
                 E.APO_DT_FIM      FIM,
                 U.OPD_ST_DESCRICAO OPERADOR,
                 APT.ORG_TAB_IN_CODIGO,
                 APT.ORG_PAD_IN_CODIGO,
                 APT.ORG_IN_CODIGO,
                 APT.ORG_TAU_ST_CODIGO,
                 APT.OPD_IN_CODIGO,
                 APT.ORD_TAB_IN_CODIGO,
                 APT.ORD_SEQ_IN_CODIGO,
                 APT.ORD_IN_CODIGO,
                 APT.PLF_IN_SQOPERACAO,
                 APT.MAQ_IN_CODIGO,
                 M.CMAQ_ST_DESCRICAO,
                 APT.APO_IN_SEQUENCIA,
                 A.ATI_ST_NOME,
                 A.ATI_CH_PRODUTIVA,
                 MAQ.MAQ_ST_NOME,
                 OPR.OPR_ST_OPERACAO
            FROM MEGA.PRO_APONTAORDEM APT, MEGA.PRO_APONTAORDEMCMPESP E,
                 MEGA.PRO_CADOPERADOR U,
                 MEGA.PRO_CADMAQUINAS M,
                 MEGA.PRO_ATIVIDADE   A,
                 MEGA.PRO_MAQUINA     MAQ,
                 MEGA.PRO_PROG_ORDEM  PO,
                 MEGA.PRO_OPERACOES   OPR
            WHERE 0=0
             AND APT.ORG_TAB_IN_CODIGO  = 53
             AND APT.ORG_PAD_IN_CODIGO  = 1
             AND APT.ORG_IN_CODIGO      = PORG
             AND APT.ORG_TAU_ST_CODIGO  = 'G'
             AND APT.APO_IN_SEQUENCIA   = E.APO_IN_SEQUENCIA
             AND APT.ATI_TAB_IN_CODIGO = A.ATI_TAB_IN_CODIGO
             AND APT.ATI_PAD_IN_CODIGO = A.ATI_PAD_IN_CODIGO
             AND APT.ATI_IN_CODIGO     = A.ATI_IN_CODIGO
             --[2026-09-16 - RONALDO FAJAN] PERNA 1: ciclos da ORDEM
             AND APT.ORD_TAB_IN_CODIGO = 218
             AND APT.ORD_SEQ_IN_CODIGO = 1
             AND APT.ORD_IN_CODIGO     = pORDEM
             AND APT.OPD_TAB_IN_CODIGO = U.OPD_TAB_IN_CODIGO
             AND APT.OPD_PAD_IN_CODIGO = U.OPD_PAD_IN_CODIGO
             AND APT.OPD_IN_CODIGO     = U.OPD_IN_CODIGO
             AND APT.CMAQ_TAB_IN_CODIGO = M.CMAQ_TAB_IN_CODIGO (+)
             AND APT.CMAQ_PAD_IN_CODIGO = M.CMAQ_PAD_IN_CODIGO (+)
             AND APT.CMAQ_IN_CODIGO     = M.CMAQ_IN_CODIGO     (+)
             --CENTRO DE TRABALHO DO APONTAMENTO
             AND APT.MAQ_TAB_IN_CODIGO = MAQ.MAQ_TAB_IN_CODIGO (+)
             AND APT.MAQ_PAD_IN_CODIGO = MAQ.MAQ_PAD_IN_CODIGO (+)
             AND APT.MAQ_IN_CODIGO     = MAQ.MAQ_IN_CODIGO     (+)
             --OPERACAO DA PROGRAMACAO DA ORDEM
             AND APT.ORG_TAB_IN_CODIGO = PO.ORG_TAB_IN_CODIGO (+)
             AND APT.ORG_PAD_IN_CODIGO = PO.ORG_PAD_IN_CODIGO (+)
             AND APT.ORG_IN_CODIGO     = PO.ORG_IN_CODIGO     (+)
             AND APT.ORG_TAU_ST_CODIGO = PO.ORG_TAU_ST_CODIGO (+)
             AND APT.ORD_TAB_IN_CODIGO = PO.ORD_TAB_IN_CODIGO (+)
             AND APT.ORD_SEQ_IN_CODIGO = PO.ORD_SEQ_IN_CODIGO (+)
             AND APT.ORD_IN_CODIGO     = PO.ORD_IN_CODIGO     (+)
             AND APT.PLF_IN_SQOPERACAO = PO.PLF_IN_SQOPERACAO (+)
             AND PO.OPR_TAB_IN_CODIGO  = OPR.OPR_TAB_IN_CODIGO (+)
             AND PO.OPR_PAD_IN_CODIGO  = OPR.OPR_PAD_IN_CODIGO (+)
             AND PO.OPR_IN_CODIGO      = OPR.OPR_IN_CODIGO     (+)

          UNION ALL
          SELECT
                 E.APO_DT_INICIO   INICIO,
                 E.APO_DT_FIM      FIM,
                 U.OPD_ST_DESCRICAO OPERADOR,
                 APT.ORG_TAB_IN_CODIGO,
                 APT.ORG_PAD_IN_CODIGO,
                 APT.ORG_IN_CODIGO,
                 APT.ORG_TAU_ST_CODIGO,
                 APT.OPD_IN_CODIGO,
                 APT.ORD_TAB_IN_CODIGO,
                 APT.ORD_SEQ_IN_CODIGO,
                 APT.ORD_IN_CODIGO,
                 APT.PLF_IN_SQOPERACAO,
                 APT.MAQ_IN_CODIGO,
                 M.CMAQ_ST_DESCRICAO,
                 APT.APO_IN_SEQUENCIA,
                 A.ATI_ST_NOME,
                 A.ATI_CH_PRODUTIVA,
                 MAQ.MAQ_ST_NOME,
                 OPR.OPR_ST_OPERACAO
            FROM MEGA.PRO_APONTAORDEM APT, MEGA.PRO_APONTAORDEMCMPESP E,
                 MEGA.PRO_CADOPERADOR U,
                 MEGA.PRO_CADMAQUINAS M,
                 MEGA.PRO_ATIVIDADE   A,
                 MEGA.PRO_MAQUINA     MAQ,
                 MEGA.PRO_PROG_ORDEM  PO,
                 MEGA.PRO_OPERACOES   OPR
            WHERE 0=0
             AND APT.ORG_TAB_IN_CODIGO  = 53
             AND APT.ORG_PAD_IN_CODIGO  = 1
             AND APT.ORG_IN_CODIGO      = PORG
             AND APT.ORG_TAU_ST_CODIGO  = 'G'
             AND APT.APO_IN_SEQUENCIA   = E.APO_IN_SEQUENCIA
             AND APT.ATI_TAB_IN_CODIGO = A.ATI_TAB_IN_CODIGO
             AND APT.ATI_PAD_IN_CODIGO = A.ATI_PAD_IN_CODIGO
             AND APT.ATI_IN_CODIGO     = A.ATI_IN_CODIGO
             --[2026-09-16 - RONALDO FAJAN] PERNA 2: paradas do CENTRO DE TRABALHO, do dia
             AND APT.ORD_IN_CODIGO      IS NULL
             AND APT.MAQ_TAB_IN_CODIGO  = 207
             AND APT.MAQ_PAD_IN_CODIGO  = 1
             AND APT.MAQ_IN_CODIGO      = PCENTRO
             AND APT.FIL_IN_CODIGO      = pFIL
             AND A.ATI_CH_PRODUTIVA     = 'I'
             AND E.APO_DT_INICIO        >= TRUNC(SYSDATE)
             AND APT.OPD_TAB_IN_CODIGO = U.OPD_TAB_IN_CODIGO
             AND APT.OPD_PAD_IN_CODIGO = U.OPD_PAD_IN_CODIGO
             AND APT.OPD_IN_CODIGO     = U.OPD_IN_CODIGO
             AND APT.CMAQ_TAB_IN_CODIGO = M.CMAQ_TAB_IN_CODIGO (+)
             AND APT.CMAQ_PAD_IN_CODIGO = M.CMAQ_PAD_IN_CODIGO (+)
             AND APT.CMAQ_IN_CODIGO     = M.CMAQ_IN_CODIGO     (+)
             --CENTRO DE TRABALHO DO APONTAMENTO
             AND APT.MAQ_TAB_IN_CODIGO = MAQ.MAQ_TAB_IN_CODIGO (+)
             AND APT.MAQ_PAD_IN_CODIGO = MAQ.MAQ_PAD_IN_CODIGO (+)
             AND APT.MAQ_IN_CODIGO     = MAQ.MAQ_IN_CODIGO     (+)
             --OPERACAO DA PROGRAMACAO DA ORDEM
             AND APT.ORG_TAB_IN_CODIGO = PO.ORG_TAB_IN_CODIGO (+)
             AND APT.ORG_PAD_IN_CODIGO = PO.ORG_PAD_IN_CODIGO (+)
             AND APT.ORG_IN_CODIGO     = PO.ORG_IN_CODIGO     (+)
             AND APT.ORG_TAU_ST_CODIGO = PO.ORG_TAU_ST_CODIGO (+)
             AND APT.ORD_TAB_IN_CODIGO = PO.ORD_TAB_IN_CODIGO (+)
             AND APT.ORD_SEQ_IN_CODIGO = PO.ORD_SEQ_IN_CODIGO (+)
             AND APT.ORD_IN_CODIGO     = PO.ORD_IN_CODIGO     (+)
             AND APT.PLF_IN_SQOPERACAO = PO.PLF_IN_SQOPERACAO (+)
             AND PO.OPR_TAB_IN_CODIGO  = OPR.OPR_TAB_IN_CODIGO (+)
             AND PO.OPR_PAD_IN_CODIGO  = OPR.OPR_PAD_IN_CODIGO (+)
             AND PO.OPR_IN_CODIGO      = OPR.OPR_IN_CODIGO     (+)
            ) D
         ) D
      ORDER BY D.INICIO_DT DESC, D.PLF_IN_SQOPERACAO DESC
      ;
  END;
  FUNCTION F_VERIFICA_CICLO_ABERTO(
       pORG NUMBER
      ,pSEQ NUMBER
      ,pFIL NUMBER
      ,pORDEM NUMBER
      ,pSEQOPERACAO NUMBER
      ) RETURN VARCHAR2 IS
  BEGIN
   FOR C IN (
          SELECT  E.APO_DT_INICIO INICIO,
                  E.APO_DT_FIM FIM
            FROM MEGA.PRO_APONTAORDEM APT, MEGA.PRO_APONTAORDEMCMPESP E, 
                 MEGA.PRO_CADOPERADOR U
            WHERE 0=0
             AND APT.ORG_TAB_IN_CODIGO  = 53
             AND APT.ORG_PAD_IN_CODIGO  = 1
             AND APT.ORG_IN_CODIGO      = PORG
             AND APT.ORG_TAU_ST_CODIGO  = 'G'
             AND APT.ORD_TAB_IN_CODIGO  = 218
             AND APT.ORD_SEQ_IN_CODIGO  = 1
             AND APT.ORD_IN_CODIGO      = pORDEM
             and APT.PLF_IN_SQOPERACAO  = pSEQOPERACAO
             AND APT.ATI_IN_CODIGO      = 1 
             AND APT.APO_IN_SEQUENCIA   = E.APO_IN_SEQUENCIA
             AND APT.OPD_TAB_IN_CODIGO = U.OPD_TAB_IN_CODIGO
             AND APT.OPD_PAD_IN_CODIGO = U.OPD_PAD_IN_CODIGO
             AND APT.OPD_IN_CODIGO     = U.OPD_IN_CODIGO
             ORDER BY E.APO_DT_INICIO DESC
         )
       LOOP
          IF C.FIM IS NULL THEN
            RETURN 'OK';
          END IF;
       END LOOP;
   RETURN 'N';
  END;
  -- RETORNA ATIVIDADES IMPRODUTIVAS VALIDANDO SE TEM PARADA ABERTA
  PROCEDURE P_GET_MOT_PARADAS_VAL_CICLO(pCENTRO NUMBER, pMAQUINA VARCHAR2, pRESULT OUT SYS_REFCURSOR)IS
    vCMAQ_TAB_IN_CODIGO   NUMBER;     
    vCMAQ_PAD_IN_CODIGO   NUMBER;
    vCMAQ_IN_CODIGO       NUMBER;
    vATI_IN_CODIGO_AB    NUMBER;
    vPARADA_ABERTA       VARCHAR2(3):= 'N';
  BEGIN
     IF pMAQUINA <> 'N' THEN
         IF NVL(pMAQUINA, '0') = '0' THEN
              OPEN pRESULT FOR
              SELECT 'ERRO' RETORNO,
                     'INFORME A MÁQUINA' MSG
              FROM DUAL;
              RETURN;
         END IF;
         vCMAQ_TAB_IN_CODIGO   := 221;     
         vCMAQ_PAD_IN_CODIGO   := 1;
         vCMAQ_IN_CODIGO       := TO_NUMBER(pMAQUINA);
     END IF;
     -- VERIFICANDO SE JA TEM UMA PARADA ABERTA
     BEGIN
       SELECT A.ATI_IN_CODIGO, 'S' PARADA_ABERTA
       INTO vATI_IN_CODIGO_AB, vPARADA_ABERTA
       FROM MEGA.PRO_APONTAORDEM P, MEGA.PRO_APONTAORDEMCMPESP E, MEGA.PRO_ATIVIDADE A
       WHERE P.APO_IN_SEQUENCIA = E.APO_IN_SEQUENCIA
       AND P.ATI_TAB_IN_CODIGO = A.ATI_TAB_IN_CODIGO
       AND P.ATI_PAD_IN_CODIGO = A.ATI_PAD_IN_CODIGO
       AND P.ATI_IN_CODIGO     = A.ATI_IN_CODIGO
       AND A.ATI_CH_PRODUTIVA  = 'I'
       AND E.APO_DT_FIM        IS NULL
       AND P.MAQ_TAB_IN_CODIGO = 207
       AND P.MAQ_PAD_IN_CODIGO = 1
       AND P.MAQ_IN_CODIGO     = pCENTRO
       AND NVL(P.CMAQ_TAB_IN_CODIGO, 0) = NVL(vCMAQ_TAB_IN_CODIGO, 0)
       AND NVL(P.CMAQ_PAD_IN_CODIGO, 0) = NVL(vCMAQ_PAD_IN_CODIGO, 0)
       AND NVL(P.CMAQ_IN_CODIGO, 0)     = NVL(vCMAQ_IN_CODIGO, 0);
     EXCEPTION WHEN NO_DATA_FOUND THEN
       vATI_IN_CODIGO_AB:= 0;
       vPARADA_ABERTA:= 'N';
     END; 
     OPEN pRESULT FOR
     SELECT D.*, 
            vATI_IN_CODIGO_AB ATI_IN_CODIGO_AB,
            vPARADA_ABERTA PARADA_ABERTA
     FROM (
         SELECT 0 ORDEM, 0 ATI_IN_CODIGO, '-- SELECIONE --' ATI_ST_NOME FROM DUAL
         UNION ALL 
         SELECT 1 ORDEM, A.ATI_IN_CODIGO, A.ATI_ST_NOME
         FROM MEGA.PRO_ATIVIDADE A WHERE A.ATI_CH_PRODUTIVA = 'I'
     ) D
     ORDER BY D.ORDEM, D.ATI_ST_NOME;
  END;
  PROCEDURE P_APONTAR_PARADA(pFILIAL NUMBER, pCENTRO NUMBER, pMAQUINA VARCHAR2, pATIVIDADE NUMBER, pSENHA VARCHAR2, pRESULT OUT SYS_REFCURSOR)IS
     vCMAQ_TAB_IN_CODIGO NUMBER;  
     vCMAQ_PAD_IN_CODIGO NUMBER;  
     vCMAQ_IN_CODIGO     NUMBER;  
     vAPO_IN_SEQUENCIA   NUMBER;
     vOPERADOR           NUMBER;
     vAPO_RE_TEMPOINICIAL NUMBER;
     vAPO_RE_TEMPOFINAL   NUMBER;
     vAPO_RE_TEMPOTOTAL   NUMBER;
     vDTINICIO            DATE;
     vOPD_INICIO          NUMBER;
     vOUTRAS_ORDENS       VARCHAR2(4000);
  BEGIN
     IF pMAQUINA <> 'N' THEN
         IF NVL(pMAQUINA, '0') = '0' THEN
              OPEN pRESULT FOR
              SELECT 'ERRO' RETORNO,
                     'INFORME A MÁQUINA' MSG
              FROM DUAL;
              RETURN;
         END IF;
         vCMAQ_TAB_IN_CODIGO   := 221;     
         vCMAQ_PAD_IN_CODIGO   := 1;
         vCMAQ_IN_CODIGO       := TO_NUMBER(pMAQUINA);
     END IF;
     -- VERIFICA SE TEM ALGUM CICLO PRODUTOVO EM ABERTO
     BEGIN
        SELECT LISTAGG(DISTINCT D.ORD_IN_CODIGO, '/')
        INTO vOUTRAS_ORDENS
        FROM (
        SELECT E.APO_DT_INICIO INICIO,
               E.APO_DT_FIM FIM,
               APT.OPD_IN_CODIGO USUARIO,
               APT.ORD_IN_CODIGO
        FROM MEGA.PRO_APONTAORDEM APT, MEGA.PRO_APONTAORDEMCMPESP E
        WHERE 0=0
         AND APT.ORG_TAB_IN_CODIGO  = 53
         AND APT.ORG_PAD_IN_CODIGO  = 1
         AND APT.ORG_IN_CODIGO      = 10
         AND APT.ORG_TAU_ST_CODIGO  = 'G'
         AND APT.ORD_TAB_IN_CODIGO  = 218
         AND APT.ORD_SEQ_IN_CODIGO  = 1
--         AND APT.USU_IN_APONTA      = 1 --pOPERADOR
         --and APT.PLF_IN_SQOPERACAO  = pSEQOPERACAO
         AND APT.ATI_IN_CODIGO      = 1 
         AND APT.APO_IN_SEQUENCIA = E.APO_IN_SEQUENCIA
--         AND APT.APO_DT_APONTAMENTO >= TRUNC(SYSDATE - 5)
         AND APT.MAQ_TAB_IN_CODIGO = 207
         AND APT.MAQ_PAD_IN_CODIGO = 1
         AND APT.MAQ_IN_CODIGO     = pCENTRO
         AND NVL(APT.CMAQ_TAB_IN_CODIGO, 0) = NVL(vCMAQ_TAB_IN_CODIGO, 0)
         AND NVL(APT.CMAQ_PAD_IN_CODIGO, 0) = NVL(vCMAQ_PAD_IN_CODIGO, 0)
         AND NVL(APT.CMAQ_IN_CODIGO, 0)     = NVL(vCMAQ_IN_CODIGO, 0)
         AND NOT EXISTS(
             SELECT NULL FROM
             PRO_PROG_ORDEM PR
             WHERE 0=0
             AND APT.ORG_TAB_IN_CODIGO  = PR.ORG_TAB_IN_CODIGO 
             AND APT.ORG_PAD_IN_CODIGO  = PR.ORG_PAD_IN_CODIGO 
             AND APT.ORG_IN_CODIGO      = PR.ORG_IN_CODIGO     
             AND APT.ORG_TAU_ST_CODIGO  = PR.ORG_TAU_ST_CODIGO 
             AND APT.ORD_TAB_IN_CODIGO  = PR.ORD_TAB_IN_CODIGO 
             AND APT.ORD_SEQ_IN_CODIGO  = PR.ORD_SEQ_IN_CODIGO 
             AND APT.ORD_IN_CODIGO      = PR.ORD_IN_CODIGO     
             AND APT.PLF_IN_SQOPERACAO  = PR.PLF_IN_SQOPERACAO
             AND PR.POD_ST_SITUACAO     IN ('EN', 'CA') 
           )
          AND NOT EXISTS(
             SELECT NULL FROM
             PRO_ORDENS ORD
             WHERE 0=0
             AND APT.ORG_TAB_IN_CODIGO  = ORD.ORG_TAB_IN_CODIGO 
             AND APT.ORG_PAD_IN_CODIGO  = ORD.ORG_PAD_IN_CODIGO 
             AND APT.ORG_IN_CODIGO      = ORD.ORG_IN_CODIGO     
             AND APT.ORG_TAU_ST_CODIGO  = ORD.ORG_TAU_ST_CODIGO 
             AND APT.ORD_TAB_IN_CODIGO  = ORD.ORD_TAB_IN_CODIGO 
             AND APT.ORD_SEQ_IN_CODIGO  = ORD.ORD_SEQ_IN_CODIGO 
             AND APT.ORD_IN_CODIGO      = ORD.ORD_IN_CODIGO     
             AND ORD.ORD_ST_SITUACAO    IN ('EN', 'CA') 
           )
         ) D 
         WHERE D.FIM IS NULL;
      EXCEPTION WHEN NO_DATA_FOUND THEN
          vOUTRAS_ORDENS:= NULL;
      END;
      IF vOUTRAS_ORDENS IS NOT NULL THEN
            OPEN pRESULT FOR
            SELECT 'ERRO' RETORNO,
                   'EXISTE UM CICLO INICADO PARA A ORDEM[' || vOUTRAS_ORDENS|| ']. FINALIZE ESSE CICLO PARA APONTAR UMA PARADA' MSG
            FROM DUAL;
            RETURN;
      END IF;
      -- VALIDA OPERADOR E SENHA
      BEGIN
        SELECT O.OPD_IN_CODIGO
        INTO vOPERADOR
        FROM MEGA.PRO_CADOPERADOR O, MEGA.PRO_CADOPERADORCMPESP E
        WHERE O.OPD_TAB_IN_CODIGO = E.OPD_TAB_IN_CODIGO
        AND O.OPD_PAD_IN_CODIGO = E.OPD_PAD_IN_CODIGO
        AND O.OPD_IN_CODIGO = E.OPD_IN_CODIGO
        AND UPPER(E.OPD_ST_SENHA) = UPPER(pSENHA);
      EXCEPTION WHEN NO_DATA_FOUND THEN
        vOPERADOR:= NULL;
      END; 
      IF vOPERADOR IS NULL THEN
            OPEN pRESULT FOR
            SELECT 'ERRO' RETORNO,
                   'OPERADOR/SENHA INVÁLIDO' MSG
            FROM DUAL;
            RETURN;
      END IF;  
    -- VERIFICANDO SE JA TEM UMA PARADA ABERTA
     BEGIN
       SELECT P.APO_IN_SEQUENCIA, E.APO_DT_INICIO, E.OPD_IN_CODIGO_AB
       INTO vAPO_IN_SEQUENCIA, vDTINICIO, vOPD_INICIO
       FROM MEGA.PRO_APONTAORDEM P, MEGA.PRO_APONTAORDEMCMPESP E, MEGA.PRO_ATIVIDADE A
       WHERE P.APO_IN_SEQUENCIA = E.APO_IN_SEQUENCIA
       AND P.ATI_TAB_IN_CODIGO = A.ATI_TAB_IN_CODIGO
       AND P.ATI_PAD_IN_CODIGO = A.ATI_PAD_IN_CODIGO
       AND P.ATI_IN_CODIGO     = A.ATI_IN_CODIGO
       AND A.ATI_CH_PRODUTIVA  = 'I'
       AND E.APO_DT_FIM        IS NULL
       AND P.MAQ_TAB_IN_CODIGO = 207
       AND P.MAQ_PAD_IN_CODIGO = 1
       AND P.MAQ_IN_CODIGO     = pCENTRO
       AND NVL(P.CMAQ_TAB_IN_CODIGO, 0) = NVL(vCMAQ_TAB_IN_CODIGO, 0)
       AND NVL(P.CMAQ_PAD_IN_CODIGO, 0) = NVL(vCMAQ_PAD_IN_CODIGO, 0)
       AND NVL(P.CMAQ_IN_CODIGO, 0)     = NVL(vCMAQ_IN_CODIGO, 0);
     EXCEPTION WHEN NO_DATA_FOUND THEN
       vAPO_IN_SEQUENCIA:= NULL;
       vDTINICIO:= NULL;
     END;  
     IF vAPO_IN_SEQUENCIA IS NULL THEN
      IF NVL(pATIVIDADE, 0) = 0 THEN
             OPEN pRESULT FOR
             SELECT 'ERRO' RETORNO,
                    'INFORME O MOTIVO' MSG
             FROM DUAL;
             RETURN;
      END IF;
      vAPO_IN_SEQUENCIA      := MEGA.PCK_MEGA.PROXIMASEQUENCIATAB(226);
      vAPO_RE_TEMPOINICIAL := NVL(MEGA.MAN_PCK_UTIL.F_CONVERTESEGUNDOS(SUBSTR(TO_CHAR(SYSDATE, 'HH24:MI:SS'),0,8)),0);
      vAPO_RE_TEMPOFINAL   := NVL(MEGA.MAN_PCK_UTIL.F_CONVERTESEGUNDOS(SUBSTR(TO_CHAR(SYSDATE, 'HH24:MI:SS'),0,8)),0);            
      vAPO_RE_TEMPOTOTAL   := NVL((((SYSDATE - SYSDATE)*86400)+vAPO_RE_TEMPOFINAL-vAPO_RE_TEMPOINICIAL),0);
      --APONTANDO INÍCIO
       INSERT INTO MEGA.PRO_APONTAORDEM
        (
          APO_IN_SEQUENCIA,       ORG_TAB_IN_CODIGO,         ORG_PAD_IN_CODIGO,      ORG_IN_CODIGO,
          ORG_TAU_ST_CODIGO,      FIL_IN_CODIGO,             ORD_TAB_IN_CODIGO,      ORD_SEQ_IN_CODIGO,
          ORD_IN_CODIGO,          PLF_IN_SQOPERACAO,         COL_IN_CODIGO,          ATI_TAB_IN_CODIGO,
          ATI_PAD_IN_CODIGO,      ATI_IN_CODIGO,             APO_RE_QUANTIDADE,      APO_DT_APONTAMENTO,
          MAQ_TAB_IN_CODIGO,      MAQ_PAD_IN_CODIGO,         MAQ_IN_CODIGO,          FER_TAB_IN_CODIGO,
          FER_PAD_IN_CODIGO,      FER_IN_CODIGO,             GGM_ST_CODIGO,          GFE_ST_CODIGO,
          FML_TAB_IN_CODIGO,      FML_PAD_IN_CODIGO,         FML_IN_CODIGO,          APO_RE_TEMPOINICIAL,
          APO_RE_TEMPOFINAL,      APO_RE_TEMPOTOTAL,         APO_ST_DOCUMENTO,       USU_IN_APONTA,
          UNI_TAB_IN_CODIGO,      UNI_PAD_IN_CODIGO,         UNI_ST_UNIDADE,         APO_RE_QUANTIDADESEC,
          APO_BO_ENCERRA,         APO_IN_TURNO,              APO_IN_NRPESSOAS,       TMO_IN_CODIGO,
          APO_RE_QUANTIDADEREF,   APO_RE_QUANTIDADESECREF,   APO_RE_QUANTIDADEINT,   APO_RE_QUANTIDADESECINT,
          APO_IN_TABUNIDADESEC,   APO_IN_PADUNIDADESEC,      APO_ST_UNIDADESEC,      ALM_TAB_IN_CODIGO,
          ALM_PAD_IN_CODIGO,      ALM_IN_CODIGOP,            LOC_IN_CODIGOP,         ALM_IN_CODIGOB,
          LOC_IN_CODIGOB,         APO_CH_PROC,               NAT_TAB_IN_CODIGO,      NAT_PAD_IN_CODIGO,
          NAT_ST_CODIGOP,         NAT_ST_CODIGOB,            USU_IN_DIGITA,          OPD_TAB_IN_CODIGO,
          OPD_PAD_IN_CODIGO,      OPD_IN_CODIGO,             APO_ST_LOTEFORNE,       CMAQ_IN_CODIGO,
          APO_CH_ORIGEM,          CMAQ_TAB_IN_CODIGO,        CMAQ_PAD_IN_CODIGO
        )
        VALUES
        (
          vAPO_IN_SEQUENCIA,        53,                      1,                         10,
          'G',                      NVL(pFILIAL,900),          NULL,                    NULL,
          NULL,                     NULL,                      NULL,                    204,
          1,                        pATIVIDADE,                0,                       SYSDATE,
          207,                      1,                         pCENTRO,                 NULL,
          NULL,                     NULL,                      NULL,                    NULL,
          NULL,                     NULL,                      NULL,                    vAPO_RE_TEMPOINICIAL,
          vAPO_RE_TEMPOFINAL,       vAPO_RE_TEMPOTOTAL,        NULL,                    1,
          103,                      1,                         'H',                    NULL,
          'N',                      1,                         NULL,                    NULL,
          0,                        0,                         0,                       0,
          NULL,                     NULL,                      NULL,                    NULL,
          NULL,                     NULL,                      NULL,                    NULL,
          NULL,                     'N',                       NULL,                    NULL,
          NULL,                     NULL,                      1,                       228,
          1,                        vOPERADOR,                 NULL,                    vCMAQ_IN_CODIGO,
          'M',                      vCMAQ_TAB_IN_CODIGO,       vCMAQ_PAD_IN_CODIGO);
          INSERT INTO MEGA.PRO_APONTAORDEMCMPESP
            (APO_IN_SEQUENCIA,
             APO_DT_INICIO,
             APO_DT_FIM,
             APO_BO_ENCERRADO,
             OPD_IN_CODIGO_AB,
             OPD_IN_CODIGO_EN,
             APO_DT_REGISTRO)
             VALUES(
             vAPO_IN_SEQUENCIA,
             SYSDATE,
             NULL,
             'N',
             vOPERADOR,
             NULL,
             SYSDATE
             );
     ELSE -- APONTANDO O FIM
          IF vOPD_INICIO <> vOPERADOR THEN
             OPEN pRESULT FOR
             SELECT 'ERRO' RETORNO,
                    'O OPERADOR QUE INICIOU A PARADA IMPRODUTIVA ESTÁ DIFERENTE DO QUE ESTÁ FINALIZANDO' MSG
             FROM DUAL;
             RETURN;
          END IF;
          vAPO_RE_TEMPOINICIAL := NVL(MEGA.MAN_PCK_UTIL.F_CONVERTESEGUNDOS(SUBSTR(TO_CHAR(vDTINICIO, 'HH24:MI:SS'),0,8)),0);
          vAPO_RE_TEMPOFINAL   := NVL(MEGA.MAN_PCK_UTIL.F_CONVERTESEGUNDOS(SUBSTR(TO_CHAR(SYSDATE, 'HH24:MI:SS'),0,8)),0);            
          vAPO_RE_TEMPOTOTAL   := NVL((((SYSDATE - SYSDATE)*86400)+vAPO_RE_TEMPOFINAL-vAPO_RE_TEMPOINICIAL),0);
          UPDATE MEGA.PRO_APONTAORDEM E
          SET E.APO_RE_TEMPOINICIAL = vAPO_RE_TEMPOINICIAL,
              E.APO_RE_TEMPOFINAL   = vAPO_RE_TEMPOFINAL,  
              E.APO_RE_TEMPOTOTAL   = vAPO_RE_TEMPOTOTAL  
          WHERE E.APO_IN_SEQUENCIA  = vAPO_IN_SEQUENCIA;
          UPDATE MEGA.PRO_APONTAORDEMCMPESP E
          SET E.APO_DT_FIM = SYSDATE
             ,E.APO_BO_ENCERRADO = 'S'
             ,E.OPD_IN_CODIGO_EN = vOPERADOR
          WHERE E.APO_IN_SEQUENCIA = vAPO_IN_SEQUENCIA;
     END IF;
           COMMIT;
           OPEN pRESULT FOR
           SELECT 'OK' RETORNO,
                  'OPERAÇÃO REALIZADA COM SUCESSO' MSG
           FROM DUAL;
           RETURN;
  END;
    PROCEDURE P_GET_DADOS_ETIQUETA(pORD_IN_CODIGO    NUMBER,
                                   pRESULT         IN OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN pRESULT FOR
       SELECT D.ORD_IN_CODIGO      AS "Ordem",
              D.PRO_ST_DESCRICAO   AS "Descrição",
              D.PRO_ST_ALTERNATIVO AS "Alternativo",
              D.ORD_RE_QTDE_ORDEM AS "Qtde",
              D.PRO_IN_CODIGO        AS "Id Prod",
              D.ord_dt_abertura_real AS "Dt. Abertura",
              -- PEDIDOS VINCULADOS
              (SELECT O.PED_IN_CODIGO 
                 FROM MEGA.PRO_ORIGEM O
                WHERE O.ORD_IN_CODIGO = D.ORD_IN_CODIGO
                  AND ROWNUM = 1
                  AND O.PED_IN_CODIGO IS NOT NULL) "Pedidos",
              --[2026-10-05 - RONALDO FAJAN] COR DA ETIQUETA: ordem de injetado (-I) usa produto sem
              --narrativa; herda a do produto da ORDEM PRINCIPAL (acabado), mesma regra da
              --CUS_VW_ORDENS e do grid do sequenciamento (CCS_P_LISTA_PO).
              COALESCE(D.PRO_ST_NARRATIVA,
                       (SELECT PP.PRO_ST_NARRATIVA
                          FROM MEGA.PRO_ORDENSCMPESP OCE, MEGA.PRO_ORDENS OP, MEGA.EST_PRODUTOS PP
                         WHERE OCE.ORG_IN_CODIGO       = D.ORG_IN_CODIGO
                           AND OCE.ORD_SEQ_IN_CODIGO   = D.ORD_SEQ_IN_CODIGO
                           AND OCE.ORD_IN_CODIGO       = D.ORD_IN_CODIGO
                           AND OCE.ORD_IN_CODIGO_PRINC > 0
                           AND OCE.ORD_IN_CODIGO_PRINC <> D.ORD_IN_CODIGO
                           AND OP.ORG_TAB_IN_CODIGO    = OCE.ORG_TAB_IN_CODIGO
                           AND OP.ORG_PAD_IN_CODIGO    = OCE.ORG_PAD_IN_CODIGO
                           AND OP.ORG_IN_CODIGO        = OCE.ORG_IN_CODIGO
                           AND OP.ORG_TAU_ST_CODIGO    = OCE.ORG_TAU_ST_CODIGO
                           AND OP.FIL_IN_CODIGO        = D.FIL_IN_CODIGO
                           AND OP.ORD_TAB_IN_CODIGO    = OCE.ORD_TAB_IN_CODIGO
                           AND OP.ORD_SEQ_IN_CODIGO    = OCE.ORD_SEQ_IN_CODIGO
                           AND OP.ORD_IN_CODIGO        = OCE.ORD_IN_CODIGO_PRINC
                           AND PP.PRO_TAB_IN_CODIGO    = OP.PRO_TAB_IN_CODIGO
                           AND PP.PRO_PAD_IN_CODIGO    = OP.PRO_PAD_IN_CODIGO
                           AND PP.PRO_IN_CODIGO        = OP.PRO_IN_CODIGO
                           AND ROWNUM = 1)) PRO_ST_NARRATIVA,
              (SELECT SUBSTR(AGN.AGN_ST_FANTASIA,1,40)
                 FROM MEGA.PRO_ORIGEM O, MEGA.GLO_AGENTES AGN
                WHERE O.ORD_IN_CODIGO = D.ORD_IN_CODIGO
                  AND O.AGN_TAB_IN_CODIGO = AGN.AGN_TAB_IN_CODIGO
                  AND O.AGN_PAD_IN_CODIGO = AGN.AGN_PAD_IN_CODIGO
                  AND O.AGN_IN_CODIGO = AGN.AGN_IN_CODIGO
                  AND ROWNUM = 1
                  AND O.PED_IN_CODIGO IS NOT NULL) "CLIENTE"
         FROM (SELECT DISTINCT A.ORD_RE_QTDE_ORDEM,
                               P.PRO_ST_ALTERNATIVO,
                               P.PRO_ST_DESCRICAO,
                               P.PRO_ST_NARRATIVA,
                               A.PRO_IN_CODIGO,
                               A.ORG_IN_CODIGO,
                               A.ORD_IN_CODIGO,
                               A.FIL_IN_CODIGO,
                               A.ORD_SEQ_IN_CODIGO,
                               A.ORD_DT_ABERTURA_REAL
                 FROM MEGA.PRO_ORDENS A, MEGA.EST_PRODUTOS P
                WHERE 1 = 1
                  AND A.PRO_TAB_IN_CODIGO = P.PRO_TAB_IN_CODIGO
                  AND A.PRO_PAD_IN_CODIGO = P.PRO_PAD_IN_CODIGO
                  AND A.PRO_IN_CODIGO = P.PRO_IN_CODIGO
                  AND A.ORD_ST_SITUACAO = 'AB'
                  AND A.ORD_IN_CODIGO = pORD_IN_CODIGO
                ORDER BY A.ORD_IN_CODIGO, A.PRO_IN_CODIGO
               ) D;
  END;
PROCEDURE P_GET_LISTA_ORDEM(PRESULT IN OUT SYS_REFCURSOR) IS
BEGIN
  OPEN PRESULT FOR
    SELECT T.ORD_IN_CODIGO
      FROM MEGA.PRO_ORDENS T
     WHERE T.ORD_ST_SITUACAO = 'AB';
END;
PROCEDURE P_GET_PERMITE_ETIQUETA(PMAQ_IN_CODIGO NUMBER, PRESULT IN OUT SYS_REFCURSOR) IS
BEGIN
  OPEN PRESULT FOR
    SELECT 1
      FROM MEGA.PRO_MAQUINACMPESP T
     WHERE T.MAQ_BO_IMPRIME_ETIQUETA = 'S'
       AND T.MAQ_IN_CODIGO = PMAQ_IN_CODIGO;
END;
PROCEDURE P_GET_DADOS_ORDEM(pFILIAL NUMBER, pORDEM NUMBER, pPLF_IN_SEQOPERACAO NUMBER,  pRESULT OUT SYS_REFCURSOR)IS
  vSEQ_ULTIMA_OPERACAO NUMBER;
  vSYS_GUID VARCHAR2(100);
  vPERMITE_REFUGO VARCHAR2(1);
BEGIN
 -- RETORNA ID PARA O APONTAMENTO EM ANDAMENTO, ID DA OPERAÇÃO
 BEGIN
   vSYS_GUID:= SYS_GUID();
 END;
 -- RECUPERA ULTIMA SEQUENCIA DA OPERACAO DA ORDEM
 BEGIN
     SELECT NVL(MAX(P.PLF_IN_SQOPERACAO),10)
     INTO vSEQ_ULTIMA_OPERACAO
     FROM MEGA.PRO_PROG_ORDEM P
     WHERE P.ORD_IN_CODIGO = pORDEM
     AND P.FIL_IN_CODIGO = pFILIAL;
 END;
 /*--------------------------------------------------------------------------
   [2026-09-16 - RONALDO FAJAN] Refugo por operacao.
   Antes a aba de refugo so aparecia quando a operacao apontada era a ULTIMA da
   ordem (vSEQ_ULTIMA_OPERACAO = pPLF_IN_SEQOPERACAO) - refugo em etapa
   intermediaria nao tinha por onde ser registrado.
   Agora e liberado em toda operacao PRODUTIVA, identificada por
   OPR_BO_CONTROLASALDO = 'S': sao as que controlam saldo entre etapas, e para
   as quais CCS_F_SALDO_ORD_OP_APO ja entrega apenas o produzido a operacao
   seguinte. As opcionais (remessa/retorno de industrializacao) seguem sem a aba,
   por serem so movimentacao.
   O nome da coluna PERMITE_REGUGO foi mantido com o erro de digitacao original:
   e por ele que o app le o retorno (frmApontaOrdem.getDadosOrdem).
 --------------------------------------------------------------------------*/
 BEGIN
     SELECT NVL(MAX(NVL(OC.OPR_BO_CONTROLASALDO,'N')),'N')
     INTO vPERMITE_REFUGO
     FROM MEGA.PRO_PROG_ORDEM P,
          MEGA.PRO_OPERACOESCMPESP OC
     WHERE P.ORD_IN_CODIGO      = pORDEM
       AND P.FIL_IN_CODIGO      = pFILIAL
       AND P.PLF_IN_SQOPERACAO  = pPLF_IN_SEQOPERACAO
       AND OC.OPR_TAB_IN_CODIGO = P.OPR_TAB_IN_CODIGO
       AND OC.OPR_PAD_IN_CODIGO = P.OPR_PAD_IN_CODIGO
       AND OC.OPR_IN_CODIGO     = P.OPR_IN_CODIGO;
 EXCEPTION WHEN OTHERS THEN
     vPERMITE_REFUGO := 'N';
 END;
 OPEN pRESULT FOR
 SELECT vPERMITE_REFUGO PERMITE_REGUGO
        ,vSYS_GUID SYS_GUID
  FROM DUAL;
END;
  /*--------------------------------------------------------------------------
    [2026-09-03 - RONALDO FAJAN] Aba Estatisticas do Apontamento.
    Um registro por CENTRO DE TRABALHO, com a carga que ainda tem trabalho:
      - FIRMES/PLANEJADAS: ordens em FP ou PL (ainda vao chegar ao CT);
      - ABERTAS          : ordens em AB (liberadas para apontar);
      - ATRASADAS/EM DIA : recorte das ABERTAS pela mesma regra da grid de
                           Ordens Abertas (mais de 1 dia em aberto = atrasada);
      - CICLOS           : ciclos que faltam, so nos CTs que controlam ciclo
                           (MAQ_BO_CICLOS = 'S'), pelo fator de execucao.
    Considera apenas operacao nao encerrada e com saldo a fazer, igual a tela.
  --------------------------------------------------------------------------*/
  PROCEDURE P_GET_ESTATISTICA_CT(pRESULT OUT SYS_REFCURSOR) IS
  BEGIN
    /*------------------------------------------------------------------------
      [2026-09-03 - RONALDO FAJAN] v2: agrupado por SETOR.
      GROUPING SETS devolve, na mesma consulta, a linha de cada centro de
      trabalho, o subtotal do setor e o total geral. A coluna TIPO_LINHA
      identifica cada caso para a tela pintar: D=detalhe, T=total do setor,
      G=total geral.
    ------------------------------------------------------------------------*/
    OPEN pRESULT FOR
    SELECT CASE
             WHEN GROUPING(CEL.CEL_IN_CODIGO) = 1 THEN 'G'
             WHEN GROUPING(MAQ.MAQ_IN_CODIGO) = 1 THEN 'T'
             ELSE 'D'
           END                                                          TIPO_LINHA,
           CEL.CEL_IN_CODIGO                                            CEL_IN_CODIGO,
           CASE
             WHEN GROUPING(CEL.CEL_IN_CODIGO) = 1 THEN 'TOTAL GERAL'
             ELSE CEL.CEL_ST_NOME
           END                                                          "Setor",
           MAQ.MAQ_IN_CODIGO                                            MAQ_IN_CODIGO,
           CASE
             WHEN GROUPING(CEL.CEL_IN_CODIGO) = 1 THEN ' '
             WHEN GROUPING(MAQ.MAQ_IN_CODIGO) = 1 THEN 'TOTAL DO SETOR'
             ELSE MAQ.MAQ_ST_NOME
           END                                                          "Centro de Trabalho",
           SUM(CASE WHEN A.ORD_ST_SITUACAO IN ('FP','PL') THEN 1 ELSE 0 END) "Firmes/Plan.",
           SUM(CASE WHEN A.ORD_ST_SITUACAO = 'AB'         THEN 1 ELSE 0 END) "Abertas",
           SUM(CASE WHEN A.ORD_ST_SITUACAO = 'AB'
                     AND TRUNC(SYSDATE) - TRUNC(A.ORD_DT_ABERTURA_REAL) > 1
                    THEN 1 ELSE 0 END)                                  "Atrasadas",
           SUM(CASE WHEN A.ORD_ST_SITUACAO = 'AB'
                     AND NVL(TRUNC(SYSDATE) - TRUNC(A.ORD_DT_ABERTURA_REAL), 0) <= 1
                    THEN 1 ELSE 0 END)                                  "Em Dia",
           SUM(CASE WHEN A.ORD_ST_SITUACAO IN ('FP','PL')
                     AND NVL(MCE.MAQ_BO_CICLOS,'N') = 'S'
                     --[2026-09-08 - RONALDO FAJAN] fator 1 = operacao sem ciclo configurado
                     AND NVL(PR.TMP_RE_FATOREXEC,0) > 1
                    THEN CEIL((NVL(PR.POD_RE_QTDENECESSARIA,0)
                             - NVL(PR.POD_RE_QTDEREAL,0)
                             - NVL(PR.POD_RE_QTDEREFUGADA,0))
                             / NULLIF(PR.TMP_RE_FATOREXEC,0))
                    ELSE 0 END)                                         "Ciclos Firmes",
           SUM(CASE WHEN A.ORD_ST_SITUACAO = 'AB'
                     AND NVL(MCE.MAQ_BO_CICLOS,'N') = 'S'
                     --[2026-09-08 - RONALDO FAJAN] fator 1 = operacao sem ciclo configurado
                     AND NVL(PR.TMP_RE_FATOREXEC,0) > 1
                    THEN CEIL((NVL(PR.POD_RE_QTDENECESSARIA,0)
                             - NVL(PR.POD_RE_QTDEREAL,0)
                             - NVL(PR.POD_RE_QTDEREFUGADA,0))
                             / NULLIF(PR.TMP_RE_FATOREXEC,0))
                    ELSE 0 END)                                         "Ciclos Abertos"
    FROM   MEGA.PRO_ORDENS          A,
           MEGA.PRO_PROG_ORDEM      PR,
           MEGA.PRO_MAQUINA         MAQ,
           MEGA.PRO_MAQUINACMPESP   MCE,
           MEGA.PRO_CELULA          CEL
    WHERE  A.ORG_TAB_IN_CODIGO  = PR.ORG_TAB_IN_CODIGO
      AND  A.ORG_PAD_IN_CODIGO  = PR.ORG_PAD_IN_CODIGO
      AND  A.ORG_IN_CODIGO      = PR.ORG_IN_CODIGO
      AND  A.ORG_TAU_ST_CODIGO  = PR.ORG_TAU_ST_CODIGO
      AND  A.ORD_TAB_IN_CODIGO  = PR.ORD_TAB_IN_CODIGO
      AND  A.ORD_SEQ_IN_CODIGO  = PR.ORD_SEQ_IN_CODIGO
      AND  A.ORD_IN_CODIGO      = PR.ORD_IN_CODIGO
      AND  PR.MAQ_TAB_IN_CODIGO = MAQ.MAQ_TAB_IN_CODIGO
      AND  PR.MAQ_PAD_IN_CODIGO = MAQ.MAQ_PAD_IN_CODIGO
      AND  PR.MAQ_IN_CODIGO     = MAQ.MAQ_IN_CODIGO
      AND  MAQ.MAQ_TAB_IN_CODIGO = MCE.MAQ_TAB_IN_CODIGO
      AND  MAQ.MAQ_PAD_IN_CODIGO = MCE.MAQ_PAD_IN_CODIGO
      AND  MAQ.MAQ_IN_CODIGO     = MCE.MAQ_IN_CODIGO
      AND  MAQ.CEL_TAB_IN_CODIGO = CEL.CEL_TAB_IN_CODIGO
      AND  MAQ.CEL_PAD_IN_CODIGO = CEL.CEL_PAD_IN_CODIGO
      AND  MAQ.CEL_IN_CODIGO     = CEL.CEL_IN_CODIGO
      AND  A.ORD_ST_SITUACAO IN ('AB','FP','PL')
      AND  PR.POD_ST_SITUACAO NOT IN ('EN','CA')
      --so o que ainda tem trabalho na operacao, igual a grid de Ordens Abertas
      AND  (NVL(PR.POD_RE_QTDENECESSARIA,0)
          - (NVL(PR.POD_RE_QTDEREAL,0) + NVL(PR.POD_RE_QTDEREFUGADA,0))) > 0
    GROUP BY GROUPING SETS ( (CEL.CEL_IN_CODIGO, CEL.CEL_ST_NOME, MAQ.MAQ_IN_CODIGO, MAQ.MAQ_ST_NOME)
                           , (CEL.CEL_IN_CODIGO, CEL.CEL_ST_NOME)
                           , () )
    ORDER BY GROUPING(CEL.CEL_IN_CODIGO),
             CEL.CEL_IN_CODIGO,
             GROUPING(MAQ.MAQ_IN_CODIGO),
             MAQ.MAQ_IN_CODIGO;
  END;
  /*--------------------------------------------------------------------------
    [2026-09-03 - RONALDO FAJAN] Aba Estatisticas > Paradas.
    ATENCAO ao escopo: parada NAO tem vinculo com ordem - o apontamento de
    parada e gravado contra o CENTRO DE TRABALHO (P_APONTAR_PARADA recebe
    filial/centro/maquina/atividade) e sai com ORD_IN_CODIGO = 0. Por isso o
    recorte "ordens abertas" e aplicado no CENTRO: so entram as paradas dos
    centros que hoje tem ordem aberta com trabalho a fazer, que sao os centros
    que aparecem no aplicativo.
    Janela: ultimos 30 dias. Parada ainda aberta conta ate SYSDATE.
  --------------------------------------------------------------------------*/
  PROCEDURE P_GET_PARADAS_SETOR(pRESULT OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN pRESULT FOR
    SELECT CASE
             WHEN GROUPING(CEL.CEL_IN_CODIGO) = 1 THEN 'G'
             WHEN GROUPING(A.ATI_ST_NOME)     = 1 THEN 'T'
             ELSE 'D'
           END                                                          TIPO_LINHA,
           CEL.CEL_IN_CODIGO                                            CEL_IN_CODIGO,
           CASE
             WHEN GROUPING(CEL.CEL_IN_CODIGO) = 1 THEN 'TOTAL GERAL'
             ELSE CEL.CEL_ST_NOME
           END                                                          "Setor",
           CASE
             WHEN GROUPING(CEL.CEL_IN_CODIGO) = 1 THEN ' '
             WHEN GROUPING(A.ATI_ST_NOME)     = 1 THEN 'TOTAL DO SETOR'
             ELSE A.ATI_ST_NOME
           END                                                          "Motivo",
           CASE
             WHEN GROUPING(A.ATI_ST_NOME) = 1 THEN ' '
             ELSE NVL(U.OPD_ST_DESCRICAO, '(sem operador)')
           END                                                          "Operador",
           COUNT(*)                                                     "Paradas",
           ROUND(SUM((NVL(E.APO_DT_FIM, SYSDATE) - E.APO_DT_INICIO) * 24 * 60))  "Minutos",
           --tempo total no formato HH:MM
           TO_CHAR(TRUNC(ROUND(SUM((NVL(E.APO_DT_FIM, SYSDATE) - E.APO_DT_INICIO) * 24 * 60)) / 60))
           || ':' ||
           LPAD(TO_CHAR(MOD(ROUND(SUM((NVL(E.APO_DT_FIM, SYSDATE) - E.APO_DT_INICIO) * 24 * 60)), 60)), 2, '0')
                                                                        "Tempo (h:mm)",
           SUM(CASE WHEN E.APO_DT_FIM IS NULL THEN 1 ELSE 0 END)        "Em Aberto"
    FROM   MEGA.PRO_APONTAORDEM        APT,
           MEGA.PRO_APONTAORDEMCMPESP  E,
           MEGA.PRO_ATIVIDADE          A,
           MEGA.PRO_CADOPERADOR        U,
           MEGA.PRO_MAQUINA            MAQ,
           MEGA.PRO_CELULA             CEL
    WHERE  APT.APO_IN_SEQUENCIA  = E.APO_IN_SEQUENCIA
      AND  APT.ATI_TAB_IN_CODIGO = A.ATI_TAB_IN_CODIGO
      AND  APT.ATI_PAD_IN_CODIGO = A.ATI_PAD_IN_CODIGO
      AND  APT.ATI_IN_CODIGO     = A.ATI_IN_CODIGO
      AND  APT.OPD_TAB_IN_CODIGO = U.OPD_TAB_IN_CODIGO (+)
      AND  APT.OPD_PAD_IN_CODIGO = U.OPD_PAD_IN_CODIGO (+)
      AND  APT.OPD_IN_CODIGO     = U.OPD_IN_CODIGO     (+)
      AND  APT.MAQ_TAB_IN_CODIGO = MAQ.MAQ_TAB_IN_CODIGO
      AND  APT.MAQ_PAD_IN_CODIGO = MAQ.MAQ_PAD_IN_CODIGO
      AND  APT.MAQ_IN_CODIGO     = MAQ.MAQ_IN_CODIGO
      AND  MAQ.CEL_TAB_IN_CODIGO = CEL.CEL_TAB_IN_CODIGO
      AND  MAQ.CEL_PAD_IN_CODIGO = CEL.CEL_PAD_IN_CODIGO
      AND  MAQ.CEL_IN_CODIGO     = CEL.CEL_IN_CODIGO
      AND  A.ATI_CH_PRODUTIVA = 'I'
      AND  E.APO_DT_INICIO   >= TRUNC(SYSDATE) - 30
      --so centros que hoje tem ordem aberta com trabalho a fazer
      AND  EXISTS (SELECT 1
                     FROM MEGA.PRO_ORDENS O, MEGA.PRO_PROG_ORDEM PO
                    WHERE O.ORG_TAB_IN_CODIGO = PO.ORG_TAB_IN_CODIGO
                      AND O.ORG_PAD_IN_CODIGO = PO.ORG_PAD_IN_CODIGO
                      AND O.ORG_IN_CODIGO     = PO.ORG_IN_CODIGO
                      AND O.ORG_TAU_ST_CODIGO = PO.ORG_TAU_ST_CODIGO
                      AND O.ORD_TAB_IN_CODIGO = PO.ORD_TAB_IN_CODIGO
                      AND O.ORD_SEQ_IN_CODIGO = PO.ORD_SEQ_IN_CODIGO
                      AND O.ORD_IN_CODIGO     = PO.ORD_IN_CODIGO
                      AND PO.MAQ_TAB_IN_CODIGO = APT.MAQ_TAB_IN_CODIGO
                      AND PO.MAQ_PAD_IN_CODIGO = APT.MAQ_PAD_IN_CODIGO
                      AND PO.MAQ_IN_CODIGO     = APT.MAQ_IN_CODIGO
                      AND O.ORD_ST_SITUACAO    = 'AB'
                      AND PO.POD_ST_SITUACAO NOT IN ('EN','CA')
                      AND (NVL(PO.POD_RE_QTDENECESSARIA,0)
                         - (NVL(PO.POD_RE_QTDEREAL,0) + NVL(PO.POD_RE_QTDEREFUGADA,0))) > 0)
    GROUP BY GROUPING SETS ( (CEL.CEL_IN_CODIGO, CEL.CEL_ST_NOME, A.ATI_ST_NOME, U.OPD_ST_DESCRICAO)
                           , (CEL.CEL_IN_CODIGO, CEL.CEL_ST_NOME)
                           , () )
    ORDER BY GROUPING(CEL.CEL_IN_CODIGO),
             CEL.CEL_IN_CODIGO,
             GROUPING(A.ATI_ST_NOME),
             SUM((NVL(E.APO_DT_FIM, SYSDATE) - E.APO_DT_INICIO) * 24 * 60) DESC;
  END;
  /*--------------------------------------------------------------------------
    [2026-09-03 - RONALDO FAJAN] Base dos graficos da aba Paradas: tempo por
    setor, centro de trabalho e motivo. Mesmo escopo da P_GET_PARADAS_SETOR.
  --------------------------------------------------------------------------*/
  PROCEDURE P_GET_PARADAS_CT(pRESULT OUT SYS_REFCURSOR) IS
  BEGIN
    OPEN pRESULT FOR
    SELECT CEL.CEL_ST_NOME                                              "Setor",
           MAQ.MAQ_ST_NOME                                              "Centro de Trabalho",
           A.ATI_ST_NOME                                                "Motivo",
           COUNT(*)                                                     "Paradas",
           ROUND(SUM((NVL(E.APO_DT_FIM, SYSDATE) - E.APO_DT_INICIO) * 24 * 60))  "Minutos"
    FROM   MEGA.PRO_APONTAORDEM        APT,
           MEGA.PRO_APONTAORDEMCMPESP  E,
           MEGA.PRO_ATIVIDADE          A,
           MEGA.PRO_MAQUINA            MAQ,
           MEGA.PRO_CELULA             CEL
    WHERE  APT.APO_IN_SEQUENCIA  = E.APO_IN_SEQUENCIA
      AND  APT.ATI_TAB_IN_CODIGO = A.ATI_TAB_IN_CODIGO
      AND  APT.ATI_PAD_IN_CODIGO = A.ATI_PAD_IN_CODIGO
      AND  APT.ATI_IN_CODIGO     = A.ATI_IN_CODIGO
      AND  APT.MAQ_TAB_IN_CODIGO = MAQ.MAQ_TAB_IN_CODIGO
      AND  APT.MAQ_PAD_IN_CODIGO = MAQ.MAQ_PAD_IN_CODIGO
      AND  APT.MAQ_IN_CODIGO     = MAQ.MAQ_IN_CODIGO
      AND  MAQ.CEL_TAB_IN_CODIGO = CEL.CEL_TAB_IN_CODIGO
      AND  MAQ.CEL_PAD_IN_CODIGO = CEL.CEL_PAD_IN_CODIGO
      AND  MAQ.CEL_IN_CODIGO     = CEL.CEL_IN_CODIGO
      AND  A.ATI_CH_PRODUTIVA = 'I'
      AND  E.APO_DT_INICIO   >= TRUNC(SYSDATE) - 30
      AND  EXISTS (SELECT 1
                     FROM MEGA.PRO_ORDENS O, MEGA.PRO_PROG_ORDEM PO
                    WHERE O.ORG_TAB_IN_CODIGO = PO.ORG_TAB_IN_CODIGO
                      AND O.ORG_PAD_IN_CODIGO = PO.ORG_PAD_IN_CODIGO
                      AND O.ORG_IN_CODIGO     = PO.ORG_IN_CODIGO
                      AND O.ORG_TAU_ST_CODIGO = PO.ORG_TAU_ST_CODIGO
                      AND O.ORD_TAB_IN_CODIGO = PO.ORD_TAB_IN_CODIGO
                      AND O.ORD_SEQ_IN_CODIGO = PO.ORD_SEQ_IN_CODIGO
                      AND O.ORD_IN_CODIGO     = PO.ORD_IN_CODIGO
                      AND PO.MAQ_TAB_IN_CODIGO = APT.MAQ_TAB_IN_CODIGO
                      AND PO.MAQ_PAD_IN_CODIGO = APT.MAQ_PAD_IN_CODIGO
                      AND PO.MAQ_IN_CODIGO     = APT.MAQ_IN_CODIGO
                      AND O.ORD_ST_SITUACAO    = 'AB'
                      AND PO.POD_ST_SITUACAO NOT IN ('EN','CA')
                      AND (NVL(PO.POD_RE_QTDENECESSARIA,0)
                         - (NVL(PO.POD_RE_QTDEREAL,0) + NVL(PO.POD_RE_QTDEREFUGADA,0))) > 0)
    GROUP BY CEL.CEL_ST_NOME, MAQ.MAQ_ST_NOME, A.ATI_ST_NOME
    ORDER BY 5 DESC;
  END;

  /*--------------------------------------------------------------------------
    [2026-09-08 - RONALDO FAJAN] Resumo da aba Ordens Apontadas (uma linha so),
    com os mesmos filtros da grid:
      PLANEJADO = ciclos das operacoes de ordens ABERTAS cuja abertura
                  (ORD_DT_ABERTURA_REAL) cai no periodo filtrado;
      PRODUZIDO = ciclos apontados no periodo (apontamento de quantidade);
      ATRASO    = ciclos ainda nao apontados de ordens ABERTAS ha mais de um
                  dia - mesma regra da aba Estatisticas
                  (TRUNC(SYSDATE) - TRUNC(ORD_DT_ABERTURA_REAL) > 1). O periodo
                  NAO se aplica aqui, por definicao o atraso e anterior a ele;
                  os demais filtros valem. O filtro de operador so se aplica ao
                  produzido - ordem nao tem operador.
    Ciclo so existe onde o centro de trabalho controla ciclo (MAQ_BO_CICLOS=S)
    e o fator da operacao (TMP_RE_FATOREXEC) e maior que zero.
    [2026-10-28 - RONALDO FAJAN] PLANEJADO e ATRASO substituidos pela regra da Data
    Prevista PCP (view CCS_VW_PCP_OPERACAO_CICLO) - ver comentario dentro da procedure.
  --------------------------------------------------------------------------*/
  PROCEDURE P_GET_RESUMO_APONTADAS
    (
       pDTINI    VARCHAR2
      ,pDTFIM    VARCHAR2
      ,pORDEM    VARCHAR2
      ,pPEDIDO   VARCHAR2
      ,pPRODUTO  VARCHAR2
      ,pOPERADOR VARCHAR2
      ,pSETOR    VARCHAR2
      ,pCENTRO   VARCHAR2
      ,pRESULT   OUT SYS_REFCURSOR
    ) IS
    --[2026-10-28 - RONALDO FAJAN] Regra unica com o painel Acompanhamento Producao
    --(CCS_PCK_PAINEL_PRODUCAO v13). Planejado e atraso deixam de olhar a data de ABERTURA da
    --ordem contra HOJE e passam a usar a Data Prevista PCP da operacao contra a data inicial
    --do filtro, pela view MEGA.CCS_VW_PCP_OPERACAO_CICLO (so Injecao e Montagem):
    --  planejado      = operacoes de ordens AB/EN com Data PCP no periodo (ciclos da quantidade
    --                   necessaria);
    --  atraso         = operacoes de ordens AB/FP com Data PCP anterior a data inicial, operacao
    --                   nao encerrada e saldo > 0 (saldo atual, real = maior entre Mega e soma
    --                   dos apontamentos);
    --  em aberto      = saldo de todas as operacoes programadas ainda pendentes (base do indice);
    --  produzido      = apontado no periodo, como antes (quantidade / fator); "do plano" e
    --                   "do atraso" = Data PCP da operacao apontada no periodo / antes dele.
    --Antes: atraso = ordem aberta ha mais de 1 dia em relacao a SYSDATE, o que num filtro de
    --data passada jogava tudo para o atraso (26/10: 19.050 de 19.050 produzidos).
    vDTINI DATE := TO_DATE(pDTINI,'DD/MM/YYYY');
    vDTFIM DATE := TO_DATE(pDTFIM,'DD/MM/YYYY');
  BEGIN
    OPEN pRESULT FOR
    WITH PCP AS (
      --ordem com fator <= 1 (sem ciclo configurado) conta como ordem, mas com 0 ciclos
      SELECT V.ORD_IN_CODIGO, V.SIT, V.SIT_OPR, V.DT_PCP,
             CASE WHEN NVL(V.FAT,0) > 1 THEN CEIL(V.NEC / V.FAT) ELSE 0 END             CIC_NEC,
             CASE WHEN NVL(V.FAT,0) > 1
                  THEN CEIL(GREATEST(V.NEC - V.RQ - V.RF, 0) / V.FAT) ELSE 0 END        CIC_SALDO
        FROM MEGA.CCS_VW_PCP_OPERACAO_CICLO V
       WHERE V.ORG_IN_CODIGO = 10
         AND V.FIL_IN_CODIGO = 900
         AND NVL(V.ORD_IN_CODIGO,0)  = NVL(DECODE(NVL(pORDEM,0),0,NULL,pORDEM), NVL(V.ORD_IN_CODIGO,0))
         AND NVL(V.PRO_IN_CODIGO,0)  = NVL(DECODE(NVL(pPRODUTO,0),0,NULL,pPRODUTO), NVL(V.PRO_IN_CODIGO,0))
         AND NVL(V.MAQ,0)            = NVL(DECODE(NVL(pCENTRO,0),0,NULL,pCENTRO), NVL(V.MAQ,0))
         AND NVL(V.CEL,0)            = NVL(DECODE(NVL(pSETOR,0),0,NULL,pSETOR), NVL(V.CEL,0))
         AND (pPEDIDO IS NULL OR EXISTS (SELECT NULL FROM MEGA.PRO_ORIGEM ORI
                                             WHERE ORI.ORD_IN_CODIGO = V.ORD_IN_CODIGO
                                               AND ORI.PED_IN_CODIGO = TO_NUMBER(pPEDIDO)))
    ),
    PLANEJ AS (
      SELECT NVL(SUM(CIC_NEC),0)              CICLOS,
             COUNT(DISTINCT ORD_IN_CODIGO)    ORDENS
        FROM PCP
       WHERE SIT IN ('AB','EN')
         AND DT_PCP BETWEEN vDTINI AND vDTFIM
    ),
    PRODUZ AS (
      SELECT NVL(SUM(CASE WHEN NVL(MCE.MAQ_BO_CICLOS,'N') = 'S' AND NVL(F.FATOR,0) > 1
                          THEN AP.APO_RE_QUANTIDADE / F.FATOR ELSE 0 END),0) CICLOS,
             NVL(SUM(AP.APO_RE_QUANTIDADE),0)     QTDE,
             COUNT(DISTINCT AP.ORD_IN_CODIGO)     ORDENS,
             --[2026-10-28 - RONALDO FAJAN] quebra pela Data PCP da operacao apontada
             NVL(SUM(CASE WHEN NVL(MCE.MAQ_BO_CICLOS,'N') = 'S' AND NVL(F.FATOR,0) > 1
                           AND V.DT_PCP BETWEEN vDTINI AND vDTFIM
                          THEN AP.APO_RE_QUANTIDADE / F.FATOR ELSE 0 END),0) CICLOS_DIA,
             NVL(SUM(CASE WHEN NVL(MCE.MAQ_BO_CICLOS,'N') = 'S' AND NVL(F.FATOR,0) > 1
                           AND V.DT_PCP < vDTINI
                          THEN AP.APO_RE_QUANTIDADE / F.FATOR ELSE 0 END),0) CICLOS_ATRASO
        FROM MEGA.PRO_APONTAORDEM    AP,
             MEGA.PRO_ORDENS         A,
             MEGA.PRO_MAQUINA        MAQ,
             MEGA.PRO_MAQUINACMPESP  MCE,
             (SELECT PO.FIL_IN_CODIGO, PO.ORD_IN_CODIGO, PO.PLF_IN_SQOPERACAO,
                     MAX(PO.TMP_RE_FATOREXEC) FATOR
                FROM MEGA.PRO_PROG_ORDEM PO
               GROUP BY PO.FIL_IN_CODIGO, PO.ORD_IN_CODIGO, PO.PLF_IN_SQOPERACAO) F,
             (SELECT ORG_IN_CODIGO, ORD_SEQ_IN_CODIGO, ORD_IN_CODIGO, PLF_IN_SQOPERACAO,
                     MAX(DT_PCP) DT_PCP
                FROM MEGA.CCS_VW_PCP_OPERACAO_CICLO
               GROUP BY ORG_IN_CODIGO, ORD_SEQ_IN_CODIGO, ORD_IN_CODIGO, PLF_IN_SQOPERACAO) V
       WHERE AP.ORG_TAB_IN_CODIGO = 53
         AND AP.ORG_PAD_IN_CODIGO = 1
         AND AP.ORG_IN_CODIGO     = 10
         AND AP.ORG_TAU_ST_CODIGO = 'G'
         AND AP.FIL_IN_CODIGO     = 900
         AND AP.ORD_IN_CODIGO     = A.ORD_IN_CODIGO(+)
         AND AP.FIL_IN_CODIGO     = A.FIL_IN_CODIGO(+)
         AND AP.ORD_SEQ_IN_CODIGO = A.ORD_SEQ_IN_CODIGO(+)
         AND AP.MAQ_TAB_IN_CODIGO = MAQ.MAQ_TAB_IN_CODIGO
         AND AP.MAQ_PAD_IN_CODIGO = MAQ.MAQ_PAD_IN_CODIGO
         AND AP.MAQ_IN_CODIGO     = MAQ.MAQ_IN_CODIGO
         AND MAQ.MAQ_TAB_IN_CODIGO = MCE.MAQ_TAB_IN_CODIGO(+)
         AND MAQ.MAQ_PAD_IN_CODIGO = MCE.MAQ_PAD_IN_CODIGO(+)
         AND MAQ.MAQ_IN_CODIGO     = MCE.MAQ_IN_CODIGO(+)
         AND AP.FIL_IN_CODIGO     = F.FIL_IN_CODIGO(+)
         AND AP.ORD_IN_CODIGO     = F.ORD_IN_CODIGO(+)
         AND AP.PLF_IN_SQOPERACAO = F.PLF_IN_SQOPERACAO(+)
         AND AP.ORG_IN_CODIGO     = V.ORG_IN_CODIGO(+)
         AND AP.ORD_SEQ_IN_CODIGO = V.ORD_SEQ_IN_CODIGO(+)
         AND AP.ORD_IN_CODIGO     = V.ORD_IN_CODIGO(+)
         AND AP.PLF_IN_SQOPERACAO = V.PLF_IN_SQOPERACAO(+)
         AND NVL(AP.APO_RE_QUANTIDADE,0) > 0
         AND TRUNC(AP.APO_DT_APONTAMENTO)
             BETWEEN vDTINI AND vDTFIM
         AND NVL(AP.ORD_IN_CODIGO,0)   = NVL(DECODE(NVL(pORDEM,0),0,NULL,pORDEM), NVL(AP.ORD_IN_CODIGO,0))
         AND NVL(AP.MAQ_IN_CODIGO,0)   = NVL(DECODE(NVL(pCENTRO,0),0,NULL,pCENTRO), NVL(AP.MAQ_IN_CODIGO,0))
         AND NVL(AP.OPD_IN_CODIGO,0)   = NVL(DECODE(NVL(pOPERADOR,0),0,NULL,pOPERADOR), NVL(AP.OPD_IN_CODIGO,0))
         AND NVL(A.PRO_IN_CODIGO,0)    = NVL(DECODE(NVL(pPRODUTO,0),0,NULL,pPRODUTO), NVL(A.PRO_IN_CODIGO,0))
         AND NVL(MAQ.CEL_IN_CODIGO,0)  = NVL(DECODE(NVL(pSETOR,0),0,NULL,pSETOR), NVL(MAQ.CEL_IN_CODIGO,0))
         AND (pPEDIDO IS NULL OR EXISTS (SELECT NULL FROM MEGA.PRO_ORIGEM ORI
                                             WHERE ORI.ORD_IN_CODIGO = AP.ORD_IN_CODIGO
                                               AND ORI.PED_IN_CODIGO = TO_NUMBER(pPEDIDO)))
    ),
    ATRASO AS (
      SELECT NVL(SUM(CASE WHEN DT_PCP < vDTINI THEN CIC_SALDO ELSE 0 END),0)     CICLOS_ATRASO,
             COUNT(DISTINCT CASE WHEN DT_PCP < vDTINI THEN ORD_IN_CODIGO END)    ORDENS_ATRASO,
             NVL(SUM(CIC_SALDO),0)                                                CICLOS_ABERTO
        FROM PCP
       WHERE SIT IN ('AB','FP')
         AND NVL(SIT_OPR,'X') NOT IN ('EN','CA')
         AND CIC_SALDO > 0
    )
    SELECT P.CICLOS   "Ciclos Planejados",
           P.ORDENS   "Ordens Abertas",
           ROUND(D.CICLOS,2) "Ciclos Produzidos",
           D.QTDE     "Qtde Produzida",
           ROUND(CASE WHEN P.CICLOS > 0 THEN D.CICLOS * 100 / P.CICLOS END,1) "Aderencia %",
           T.CICLOS_ATRASO  "Ciclos Atrasados",
           T.ORDENS_ATRASO  "Ordens Atrasadas",
           T.CICLOS_ABERTO  "Ciclos em Aberto",
           ROUND(CASE WHEN T.CICLOS_ABERTO > 0
                      THEN T.CICLOS_ATRASO * 100 / T.CICLOS_ABERTO END,1) "Indice Atraso %",
           ROUND(D.CICLOS_DIA,2)    "Produzido do Dia",
           ROUND(D.CICLOS_ATRASO,2) "Produzido do Atraso"
      FROM PLANEJ P, PRODUZ D, ATRASO T
    ;
  END;
end;
