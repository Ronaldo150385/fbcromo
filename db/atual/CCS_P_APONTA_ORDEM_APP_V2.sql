CREATE OR REPLACE PROCEDURE MEGA.CCS_P_APONTA_ORDEM_APP_V2(
                                                         PORG_IN_CODIGO      IN MEGA.PRO_ORDENS.ORG_IN_CODIGO%TYPE,
                                                         PFIL_IN_CODIGO      IN MEGA.PRO_ORDENS.FIL_IN_CODIGO%TYPE,
                                                         PORD_IN_CODIGO      IN MEGA.PRO_ORDENS.ORD_IN_CODIGO%TYPE,
                                                         PORD_SEQ_IN_CODIGO  IN MEGA.PRO_ORDENS.ORD_SEQ_IN_CODIGO%TYPE,
                                                         PPFL_IN_SEQOPERACAO IN MEGA.PRO_PROG_ORDEM.PLF_IN_SQOPERACAO%TYPE,
                                                         PQUANTIDADE         NUMBER,
                                                         PTIPO_OPERACAO      VARCHAR2,
                                                         PUSUARIO            NUMBER,
                                                         POPERADOR           NUMBER,
                                                         pSENHA              VARCHAR2,
                                                         pSYS_GUID           VARCHAR2,
                                                        -- pCENTRO             NUMBER,
                                                        -- PMAQUINA            VARCHAR2,
                                                         PRESULT IN OUT SYS_REFCURSOR
                                                         ) AS
--COMPILADA EM 08/05/2026
--INCLUSÃO DE REGRA DE VALIDAÇÃO DE QUANTIDADES ENTRE OPERAÇÕES E ENTRE ORDENS, CONFORME SOLICITAÇÃO DE RENATO E FABRICIO EM 08/05/2026
  VQUANTIDADE        NUMBER;
  VULTIMAOPERACAO    NUMBER;
  VMAQTAB            NUMBER:= NULL;
  VMAQPAD            NUMBER:= NULL;
  VMAQCOD            NUMBER:= NULL;
  VPRIMEIRAPERACAO   NUMBER;
  VEXISTE            NUMBER;
  VQTDE_APONTADA     NUMBER;
  VQTDE_PRIMEIRA     NUMBER;
  VQTDE_ULTIMA       NUMBER;
  vQTDE_MAXIMO       NUMBER;
  VSEQ_ANTERIOR      NUMBER;
  VQTDE_SALDO_OP     NUMBER;
  VAPO_SEQUENCIA     NUMBER:= 0;
  VQTDEOPERACOES     NUMBER:= 0;  
  vRESULT               SYS_REFCURSOR;
  vAPO_IN_SEQUENCIA_SD  NUMBER;
  vSITUACAO             VARCHAR2(5);
  vUSUARIO              NUMBER:= 1;
  vOPERADOR             NUMBER:= 1;
  vVALIDA_APT_CICLO     VARCHAR2(4000);
  vSIT_PROG             VARCHAR2(10);
  vOPERACOES_ANTERIORES VARCHAR2(1000);
  vVALIDA_ULTIMA_OPERACAO NUMBER;
  vCMAQ_TAB_IN_CODIGO     NUMBER;     
  vCMAQ_PAD_IN_CODIGO     NUMBER;
  vCMAQ_IN_CODIGO         NUMBER;
  VMAQUINA                VARCHAR2(30):='N';
  VCENTRO                 NUMBER;
  vQTDE_REF               NUMBER := 0;
  vRETORNO_FIM            VARCHAR2(100);
  vMSG_FIM                VARCHAR2(4000);
  vOPR_BO_APT_INIFIM      VARCHAR2(1) := 'S';
  vMSG_ENC                VARCHAR2(1000);          --[2026-10-07 - RONALDO FAJAN] trava de encerramento
  vOPR_REPOS              NUMBER;                  --[2026-10-07 - RONALDO FAJAN] reposicao do refugo
  vRET_REPOS              VARCHAR2(20);
  vMSG_REPOS              VARCHAR2(4000);
BEGIN
   /*  OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
       PORG_IN_CODIGO      
      || '-' || PFIL_IN_CODIGO      
      || '-' || PORD_IN_CODIGO      
      || '-' || PORD_SEQ_IN_CODIGO  
      || '-' || PPFL_IN_SEQOPERACAO 
      || '-' || PQUANTIDADE         
      || '-' || PTIPO_OPERACAO      
      || '-' || PUSUARIO            
      || '-' || POPERADOR           
      || '-' || pSENHA              
      || '-' || pSYS_GUID             
            MSG
          FROM DUAL;
          RETURN;*/
  BEGIN
    MEGA.CCS_PCK_INTEGRACAO_ORDEM.P_ATUALIZA_PROG_ORDEM(PORG_IN_CODIGO,
                                                        PFIL_IN_CODIGO,
                                                        PORD_IN_CODIGO);
  EXCEPTION WHEN OTHERS THEN
    NULL;
  END;
  IF PQUANTIDADE > 0 THEN
     -- RECUPERA SALDO DISPONIVEL PARA APONTAMENTO
     BEGIN
       SELECT NVL(A.POD_RE_QTDE_SALDO_APO, 0)
       INTO   VQTDE_SALDO_OP
       FROM   MEGA.CCS_VW_SALDO_PROG_ORDEM_APO_NEW A
       WHERE  A.ORG_IN_CODIGO     = PORG_IN_CODIGO
         AND  A.FIL_IN_CODIGO     = PFIL_IN_CODIGO
         AND  A.ORD_IN_CODIGO     = PORD_IN_CODIGO
         AND  A.ORD_SEQ_IN_CODIGO = PORD_SEQ_IN_CODIGO
         AND  A.PLF_IN_SQOPERACAO = PPFL_IN_SEQOPERACAO;
     EXCEPTION WHEN OTHERS THEN
       /*------------------------------------------------------------------
         [2026-09-08 - RONALDO FAJAN]
         Sem linha na view = ordem/operacao ja encerrada ou cancelada (a view
         so lista ordem AB e operacao nao encerrada). Antes subia ORA-01403
         cru e o app quebrava em "nao foi possivel localizar a coluna 1".
       ------------------------------------------------------------------*/
       VQTDE_SALDO_OP := -1;
     END;
     IF VQTDE_SALDO_OP < 0 THEN
       OPEN pRESULT FOR
       SELECT 'ERRO' RETORNO,
              'ORDEM OU OPERAÇÃO JÁ ENCERRADA/CANCELADA. NÃO HÁ SALDO PARA APONTAMENTO.' MSG
         FROM DUAL;
       RETURN;
     END IF;
     IF PQUANTIDADE > VQTDE_SALDO_OP  THEN
       OPEN pRESULT FOR
       SELECT 'ERRO' RETORNO,
              'A quantidade apontada não pode ser maior do que o saldo da ordem x operação. Verificar apontamento das operações anteriores e/ou ordens filhas. Saldo disponível: ' || VQTDE_SALDO_OP MSG
         FROM DUAL;
       RETURN;
     END IF;
     /*------------------------------------------------------------------
       [2026-11-17 - RONALDO FAJAN]
       OPERACAO SEM CONTROLE DE SALDO DEPOIS DE CT COM REFUGO.
       A operacao sem saldo (ex.: 204 PESAGEM, 104 DESMONTAGEM) nao olha o CT
       anterior. Ex.: 109934, desgalho fechou 12.890 boas + 198 refugo e a
       pesagem aceitou 13.088. Decisao do cliente: so trava quando algum CT
       anterior com saldo teve refugo; ai o limite sao as boas do ultimo CT com
       saldo antes dela. Sem refugo antes, nada muda (a pesagem da injecao passa
       do injetado pela balanca/acrescimo e continua livre).
     ------------------------------------------------------------------*/
     DECLARE
       vCS_OP    VARCHAR2(1);
       vFEITO_OP NUMBER;
       vREF_ANT  NUMBER;
       vSEQ_ANT  NUMBER;
       vBOAS_ANT NUMBER;
       vLIM      NUMBER;
     BEGIN
       SELECT NVL(MAX(OC.OPR_BO_CONTROLASALDO), 'N'),
              NVL(MAX(NVL(P.POD_RE_QTDEREAL, 0) + NVL(P.POD_RE_QTDEREFUGADA, 0)), 0)
         INTO vCS_OP, vFEITO_OP
         FROM MEGA.PRO_PROG_ORDEM P, MEGA.PRO_OPERACOESCMPESP OC
        WHERE P.ORG_IN_CODIGO      = PORG_IN_CODIGO
          AND P.FIL_IN_CODIGO      = PFIL_IN_CODIGO
          AND P.ORD_SEQ_IN_CODIGO  = PORD_SEQ_IN_CODIGO
          AND P.ORD_IN_CODIGO      = PORD_IN_CODIGO
          AND P.PLF_IN_SQOPERACAO  = PPFL_IN_SEQOPERACAO
          AND OC.OPR_TAB_IN_CODIGO (+) = P.OPR_TAB_IN_CODIGO
          AND OC.OPR_PAD_IN_CODIGO (+) = P.OPR_PAD_IN_CODIGO
          AND OC.OPR_IN_CODIGO     (+) = P.OPR_IN_CODIGO;
       IF vCS_OP <> 'S' THEN
         SELECT NVL(SUM(NVL(P.POD_RE_QTDEREFUGADA, 0)), 0), MAX(P.PLF_IN_SQOPERACAO)
           INTO vREF_ANT, vSEQ_ANT
           FROM MEGA.PRO_PROG_ORDEM P, MEGA.PRO_OPERACOESCMPESP OC
          WHERE P.ORG_IN_CODIGO      = PORG_IN_CODIGO
            AND P.FIL_IN_CODIGO      = PFIL_IN_CODIGO
            AND P.ORD_SEQ_IN_CODIGO  = PORD_SEQ_IN_CODIGO
            AND P.ORD_IN_CODIGO      = PORD_IN_CODIGO
            AND P.PLF_IN_SQOPERACAO  < PPFL_IN_SEQOPERACAO
            AND P.TMP_CH_APONTA      = 'S'
            AND OC.OPR_TAB_IN_CODIGO = P.OPR_TAB_IN_CODIGO
            AND OC.OPR_PAD_IN_CODIGO = P.OPR_PAD_IN_CODIGO
            AND OC.OPR_IN_CODIGO     = P.OPR_IN_CODIGO
            AND OC.OPR_BO_CONTROLASALDO = 'S';
         IF vREF_ANT > 0 AND vSEQ_ANT IS NOT NULL THEN
           SELECT NVL(MAX(NVL(P.POD_RE_QTDEREAL, 0)), 0)
             INTO vBOAS_ANT
             FROM MEGA.PRO_PROG_ORDEM P
            WHERE P.ORG_IN_CODIGO     = PORG_IN_CODIGO
              AND P.FIL_IN_CODIGO     = PFIL_IN_CODIGO
              AND P.ORD_SEQ_IN_CODIGO = PORD_SEQ_IN_CODIGO
              AND P.ORD_IN_CODIGO     = PORD_IN_CODIGO
              AND P.PLF_IN_SQOPERACAO = vSEQ_ANT;
           vLIM := GREATEST(vBOAS_ANT - vFEITO_OP, 0);
           IF PQUANTIDADE > vLIM THEN
             OPEN pRESULT FOR
             SELECT 'ERRO' RETORNO,
                    'A quantidade apontada não pode ser maior do que as peças boas da operação anterior (houve refugo nos CTs anteriores). Boas da seq. ' || vSEQ_ANT || ': ' || vBOAS_ANT || ' / já apontado nesta operação: ' || vFEITO_OP || '. Saldo disponível: ' || vLIM MSG
               FROM DUAL;
             RETURN;
           END IF;
         END IF;
       END IF;
     EXCEPTION
       WHEN NO_DATA_FOUND THEN NULL;
     END;
  END IF;
  -- VERIFICA A ULTIMA OPERACAO
  BEGIN
        SELECT MAX(B.PLF_IN_SQOPERACAO)
          INTO VULTIMAOPERACAO
          FROM MEGA.PRO_ORDENS A, 
               MEGA.PRO_PROG_ORDEM B
         WHERE A.ORG_IN_CODIGO     = B.ORG_IN_CODIGO
           AND A.ORD_IN_CODIGO     = B.ORD_IN_CODIGO
           AND A.ORG_IN_CODIGO     = PORG_IN_CODIGO
           AND A.FIL_IN_CODIGO     = PFIL_IN_CODIGO
           AND A.ORD_IN_CODIGO     = PORD_IN_CODIGO
           AND A.ORD_SEQ_IN_CODIGO = PORD_SEQ_IN_CODIGO;
  EXCEPTION
         WHEN NO_DATA_FOUND THEN
            VULTIMAOPERACAO := 0;
  END;
  -- VERIFICA QUANTAS OPERACOES O ORDEM TEM
  BEGIN
        SELECT COUNT(B.PLF_IN_SQOPERACAO)
        INTO VQTDEOPERACOES
        FROM MEGA.PRO_ORDENS     A, 
             MEGA.PRO_PROG_ORDEM B
       WHERE A.ORG_IN_CODIGO     = B.ORG_IN_CODIGO
         AND A.ORD_IN_CODIGO     = B.ORD_IN_CODIGO
         AND A.ORG_IN_CODIGO     = PORG_IN_CODIGO
         AND A.FIL_IN_CODIGO     = PFIL_IN_CODIGO
         AND A.ORD_IN_CODIGO     = PORD_IN_CODIGO
         AND A.ORD_SEQ_IN_CODIGO = PORD_SEQ_IN_CODIGO;
  EXCEPTION
         WHEN NO_DATA_FOUND THEN
            VQTDEOPERACOES := 0;
  END;
  -- VALIDA OPERADOR E SENHA
  BEGIN
      SELECT O.OPD_IN_CODIGO
      INTO vOPERADOR
      FROM MEGA.PRO_CADOPERADOR O, 
           MEGA.PRO_CADOPERADORCMPESP E
      WHERE O.OPD_TAB_IN_CODIGO       = E.OPD_TAB_IN_CODIGO
      AND O.OPD_PAD_IN_CODIGO         = E.OPD_PAD_IN_CODIGO
      AND O.OPD_IN_CODIGO             = E.OPD_IN_CODIGO
      AND UPPER(E.OPD_ST_SENHA)       = UPPER(pSENHA);
  EXCEPTION WHEN NO_DATA_FOUND THEN
      vOPERADOR:= NULL;
  END;
  -- SE OPERADOR NULO INTERROMPE 
  IF vOPERADOR IS NULL THEN
          OPEN pRESULT FOR
          SELECT 'ERRO' RETORNO,
                 'OPERADOR/SENHA INVÁLIDO' MSG
          FROM DUAL;
          RETURN;
  END IF; 
  -- SE DEU CERTO COM A SENHA VERIFICA TIPO DA OPERACAO PARA APONTAMENTO = 'APT' DE QTDE
  BEGIN
    SELECT NVL(A.OPR_BO_APT_INIFIM, 'S')
      INTO vOPR_BO_APT_INIFIM
      FROM MEGA.CCS_VW_SALDO_PROG_ORDEM_APO_NEW A
     WHERE A.ORG_IN_CODIGO     = PORG_IN_CODIGO
       AND A.FIL_IN_CODIGO     = PFIL_IN_CODIGO
       AND A.ORD_IN_CODIGO     = PORD_IN_CODIGO
       AND A.ORD_SEQ_IN_CODIGO = PORD_SEQ_IN_CODIGO
       AND A.PLF_IN_SQOPERACAO = PPFL_IN_SEQOPERACAO;
  EXCEPTION WHEN OTHERS THEN
    vOPR_BO_APT_INIFIM := 'S';
  END;
  IF PTIPO_OPERACAO = 'APT' THEN
      IF PQUANTIDADE = 0 THEN
         -- VERIFICA SE TEVE APONTAMENTO DE REFUGO
         BEGIN
            SELECT NVL(SUM(REF.APTS_IN_QDTE),0) 
            INTO vQTDE_REF
            FROM MEGA.CCS_TB_APT_SUBPRODUTO REF 
            WHERE REF.APTS_ST_SYSGUID = pSYS_GUID;
         END;
         IF vQTDE_REF = 0 THEN
                OPEN pRESULT FOR
                SELECT 'ERRO' RETORNO,
                       'INFORME QUANTIDADE NA ORDEM OU A QUANTIDADE DO REFUGO' MSG
                FROM DUAL;
                RETURN;
         END IF;
      END IF;
      /*------------------------------------------------------------------
        [2026-11-17 - RONALDO FAJAN] OPERACAO CONCLUIDA NAO ACEITA MAIS APONTAMENTO.
        Concluida = boas + refugo desta operacao >= qtde da ordem - refugo das
        operacoes anteriores (CCS_F_APT_OPER_CONCLUIDA). Ex.: ordem de 400 com 20
        refugadas no verniz top: o desgalho conclui com 380.
        Antes, nas operacoes com tolerancia (102, 106, 205), a trava comparava cada
        apontamento com o TOTAL da ordem x 1,05. E so-refugo (quantidade 0) nunca
        era barrado. A operacao continuava aceitando apontamento depois de cumprida.
        Saldo 0 com a etapa anterior ainda no meio NAO e concluida: segue a trava de
        saldo abaixo e o aviso do app.
      ------------------------------------------------------------------*/
      IF NVL(MEGA.CCS_F_APT_OPER_CONCLUIDA(PORG_IN_CODIGO, PFIL_IN_CODIGO, PORD_SEQ_IN_CODIGO,
                                           PORD_IN_CODIGO, PPFL_IN_SEQOPERACAO), 'N') = 'S' THEN
         OPEN pRESULT FOR
         SELECT 'ERRO' RETORNO,
                'OPERAÇÃO JÁ CONCLUÍDA: as peças boas e o refugo desta etapa já somam tudo o que '
                || 'chegou a ela. Não é possível apontar mais nesta operação.' MSG
         FROM DUAL;
         RETURN;
      END IF;
      -- APONTA QUANTIDADE
      -- VALIDA MAQUINA RECEBIDA NO PARAMETRO E RECUPERA A SEQ DA ORDEM
      IF VMAQUINA <> 'N' THEN
           IF NVL(VMAQUINA, '0') = '0' THEN
                OPEN pRESULT FOR
                SELECT 'ERRO' RETORNO,
                       'INFORME A MÁQUINA' MSG
                FROM DUAL;
                RETURN;
           END IF;
           vCMAQ_TAB_IN_CODIGO   := 221;     
           vCMAQ_PAD_IN_CODIGO   := 1;
           vCMAQ_IN_CODIGO       := TO_NUMBER(VMAQUINA);
       ELSE -- RECUPERA A MAQUINA DO CICLO QUE ESTA ABERTO
          BEGIN
            -- RECUPERA SEQUENCIA DA ORDEM
             SELECT APT.CMAQ_TAB_IN_CODIGO, APT.CMAQ_PAD_IN_CODIGO, APT.CMAQ_IN_CODIGO , APT.MAQ_IN_CODIGO
             INTO VCMAQ_TAB_IN_CODIGO, VCMAQ_PAD_IN_CODIGO, VCMAQ_IN_CODIGO, VCENTRO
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
          EXCEPTION WHEN NO_DATA_FOUND THEN
            VCMAQ_TAB_IN_CODIGO:= null;
            VCMAQ_PAD_IN_CODIGO:= null; 
            VCMAQ_IN_CODIGO    := null;
          END;
       END IF;
      -- VALIDA O CICLO ANTES DE APONTAR 
      IF (PQUANTIDADE > 0 OR NVL(vQTDE_REF,0) > 0) AND NVL(vOPR_BO_APT_INIFIM, 'S') = 'S' THEN
      BEGIN
          vVALIDA_APT_CICLO:= 
          CCS_PCK_APONTAMENTO.F_VALIDA_APT_CICLO(pORG                  => PORG_IN_CODIGO,
                                                 pFIL                  => PFIL_IN_CODIGO,
                                                 pORDEM                => PORD_IN_CODIGO,
                                                 pSEQOPERACAO          => PPFL_IN_SEQOPERACAO,
                                                 pOPERADOR             => vOPERADOR,
                                                 pTIPO                 => 'QTDE',
                                                 pCENTRO               => VCENTRO ,
                                                 pCMAQ_TAB_IN_CODIGO   => vCMAQ_TAB_IN_CODIGO,
                                                 pCMAQ_PAD_IN_CODIGO   => vCMAQ_PAD_IN_CODIGO,
                                                 pCMAQ_IN_CODIGO       => vCMAQ_IN_CODIGO    
                                                 );
           IF vVALIDA_APT_CICLO <> 'OK' THEN
              OPEN pRESULT FOR
              SELECT 'ERRO' RETORNO, vVALIDA_APT_CICLO MSG
              FROM DUAL;
              RETURN;
           END IF;
       END;
     END IF;
    -- INICIA O APONTAMENTO LISTANDO A SEQ DA OPERACAO DA ORDEM
    FOR C IN (SELECT B.*, 
                     A.ORD_RE_QTDE_ORDEM
                FROM MEGA.PRO_ORDENS A, 
                     MEGA.PRO_PROG_ORDEM B
               WHERE A.ORG_IN_CODIGO     = B.ORG_IN_CODIGO
                 AND A.ORD_IN_CODIGO     = B.ORD_IN_CODIGO
                 AND A.ORG_IN_CODIGO     = PORG_IN_CODIGO
                 AND A.FIL_IN_CODIGO     = PFIL_IN_CODIGO
                 AND A.ORD_IN_CODIGO     = PORD_IN_CODIGO
                 AND A.ORD_SEQ_IN_CODIGO = PORD_SEQ_IN_CODIGO
                 AND B.PLF_IN_SQOPERACAO = PPFL_IN_SEQOPERACAO) LOOP
      -- BLOCO QUE USA OS DADOS DO LOOP PARA TESTAR E EFETUAR O APONTAMENTO           
      BEGIN
        VQUANTIDADE := PQUANTIDADE;
         -- OBTEM A PRIMEIRA OPERACAO DA ORDEM
         BEGIN
                SELECT MIN(O.PLF_IN_SQOPERACAO)
                INTO VPRIMEIRAPERACAO
                FROM PRO_PROG_ORDEM O
                WHERE 0=0
                AND O.ORD_TAB_IN_CODIGO = C.ORD_TAB_IN_CODIGO
                AND O.ORG_PAD_IN_CODIGO = C.ORG_PAD_IN_CODIGO
                AND O.ORD_IN_CODIGO     = C.ORD_IN_CODIGO ;
              IF PQUANTIDADE > C.ORD_RE_QTDE_ORDEM THEN
                OPEN pRESULT FOR
                SELECT 'ERRO' RETORNO,
                       'Aponte a quantidade menor que o total da ordem. Total da ordem: ' || C.ORD_RE_QTDE_ORDEM MSG
                  FROM DUAL;
                RETURN;
              END IF;
          END;
            -- TRAVA PARA NAO DEIXAR APONTAR QUANTIDADE MAIOR QUE A SEQUENCIA ANTERIOR
            IF PPFL_IN_SEQOPERACAO > VPRIMEIRAPERACAO THEN
            -- VERIFICA QUANTIDADE JA APONTADA
                BEGIN
                  SELECT NVL(SUM(NVL(O.APO_RE_QUANTIDADE,0)),0)
                  INTO vQTDE_APONTADA
                  FROM PRO_APONTAORDEM O
                  WHERE O.PLF_IN_SQOPERACAO = PPFL_IN_SEQOPERACAO
                  AND O.ORD_TAB_IN_CODIGO = C.ORD_TAB_IN_CODIGO
                  AND O.ORD_SEQ_IN_CODIGO = C.ORD_SEQ_IN_CODIGO
                  AND O.ORD_IN_CODIGO = C.ORD_IN_CODIGO
                  AND O.ATI_IN_CODIGO = 10
                  ;
                EXCEPTION WHEN OTHERS THEN
                  vQTDE_APONTADA:= 0;
                END;
                -- RECUPERA SALDO DISPONIVEL PARA APONTAMENTO
                BEGIN
                  SELECT NVL(A.POD_RE_QTDE_APO_MAX, 0)
                  INTO vQTDE_MAXIMO
                  FROM MEGA.CCS_VW_SALDO_PROG_ORDEM_APO_NEW A
                  WHERE A.ORG_IN_CODIGO = PORG_IN_CODIGO
                    AND A.FIL_IN_CODIGO = PFIL_IN_CODIGO
                    AND A.ORD_IN_CODIGO = PORD_IN_CODIGO
                    AND A.ORD_SEQ_IN_CODIGO = PORD_SEQ_IN_CODIGO
                    AND A.PLF_IN_SQOPERACAO = PPFL_IN_SEQOPERACAO;
                EXCEPTION WHEN OTHERS THEN
                  --[2026-09-08 - RONALDO FAJAN] mesmo motivo do bloco de saldo acima
                  vQTDE_MAXIMO := 0;
                END;
                IF PQUANTIDADE/* + vQTDE_APONTADA */> vQTDE_MAXIMO  THEN
                  OPEN pRESULT FOR
                  SELECT 'ERRO' RETORNO,
                         'A quantidade apontada não pode ser maior do que o saldo máximo da ordem. Saldo máximo permitido: ' || vQTDE_MAXIMO MSG
                    FROM DUAL;
                  RETURN;
                END IF;
            END IF;
        IF 1=1 THEN -- APONTAMENTO SEM BAIXA DA DEMANDA
              IF PPFL_IN_SEQOPERACAO <> VULTIMAOPERACAO THEN -- JA PAPONTA A pro_apontaordem NA CCS_P_ATUAPONTA_ESTOQUE_ORD
                  MEGA.CCS_P_APONTA_SEMDDE_ORDEM(C.ORG_IN_CODIGO,
                                                 C.FIL_IN_CODIGO,
                                                 C.ORD_IN_CODIGO,
                                                 C.ORD_SEQ_IN_CODIGO,
                                                 C.PLF_IN_SQOPERACAO,
                                                 PQUANTIDADE,
                                                 vUSUARIO,
                                                 vOPERADOR,
                                                 vCMAQ_TAB_IN_CODIGO,  
                                                 vCMAQ_PAD_IN_CODIGO,
                                                 vCMAQ_IN_CODIGO);
                  --[2026-11-17 - RONALDO FAJAN] Refugo nas operacoes intermediarias.
                  --A SEMDDE grava APO_RE_QUANTIDADEREF = 0 fixo, e o refugo lancado no app
                  --nessas etapas ficava pendente para sempre. Esta rotina grava o refugo e
                  --os motivos no apontamento recem-criado, recalcula o refugado da ordem e
                  --encerra a ordem se boas + refugo >= qtde. Sem estoque e sem baixa.
                  --Precisa vir ANTES da P_ATUALIZA_PROG_ORDEM, que leva o refugo para o
                  --POD_RE_QTDEREFUGADA e, com ele, para o saldo da operacao seguinte.
                  MEGA.CCS_P_APT_GRAVA_REFUGO_OPER(C.ORG_IN_CODIGO,
                                                   C.FIL_IN_CODIGO,
                                                   C.ORD_SEQ_IN_CODIGO,
                                                   C.ORD_IN_CODIGO,
                                                   C.PLF_IN_SQOPERACAO,
                                                   pSYS_GUID);
                   MEGA.CCS_PCK_INTEGRACAO_ORDEM. P_ATUALIZA_PROG_ORDEM(C.ORG_IN_CODIGO,
                                                                        C.FIL_IN_CODIGO,
                                                                        C.ORD_IN_CODIGO);
              END IF;
            -- APONTA ENTRADA NO ESTOQUE NA ULTIMA OPERAÇÃO
            IF PPFL_IN_SEQOPERACAO = VULTIMAOPERACAO THEN
              BEGIN
                MEGA.CCS_P_ATUAPONTA_ESTOQUE_ORD(C.ORG_IN_CODIGO,
                                                 C.FIL_IN_CODIGO,
                                                 C.ORD_IN_CODIGO,
                                                 C.ORD_SEQ_IN_CODIGO,
                                                 C.PLF_IN_SQOPERACAO,
                                                 vQUANTIDADE,
                                                 vUSUARIO,
                                                 vOPERADOR,
                                                 NULL,
                                                 pCENTRO                => VCENTRO,
                                                 pCMAQ_TAB_IN_CODIGO    => VCMAQ_TAB_IN_CODIGO,
                                                 pCMAQ_PAD_IN_CODIGO    => VCMAQ_PAD_IN_CODIGO,
                                                 pCMAQ_IN_CODIGO        => VCMAQ_IN_CODIGO ,
                                                 pSYS_GUID              => pSYS_GUID
                                                    );
                 -- recupera ultima sequencia do apontamento referente a ordem/operação
                 BEGIN
                    SELECT NVL(MAX(E.APO_IN_SEQUENCIA),0)
                    INTO vAPO_SEQUENCIA
                    FROM pro_apontaordem E
                    WHERE E.ORD_IN_CODIGO = C.ORD_IN_CODIGO
                    AND E.PLF_IN_SQOPERACAO = C.PLF_IN_SQOPERACAO
                    AND E.FIL_IN_CODIGO = C.FIL_IN_CODIGO
                    --AND E.USU_IN_APONTA = 45
                    ;
                 END;
              END;
              -- ATUALIZA A PROGRAMACAO
              BEGIN
                MEGA.CCS_PCK_INTEGRACAO_ORDEM.P_ATUALIZA_PROG_ORDEM(C.ORG_IN_CODIGO,
                                                                    C.FIL_IN_CODIGO,
                                                                    C.ORD_IN_CODIGO);
              END;
            END IF;
            IF (PQUANTIDADE > 0 OR NVL(vQTDE_REF,0) > 0) AND NVL(vOPR_BO_APT_INIFIM, 'S') = 'S' THEN
              CCS_PCK_APONTAMENTO.P_APONTA_ORDEM_APP(PORG_IN_CODIGO      => PORG_IN_CODIGO,
                                                     PFIL_IN_CODIGO      => PFIL_IN_CODIGO,
                                                     PORD_IN_CODIGO      => PORD_IN_CODIGO,
                                                     PORD_SEQ_IN_CODIGO  => PORD_SEQ_IN_CODIGO,
                                                     PPFL_IN_SEQOPERACAO => PPFL_IN_SEQOPERACAO,
                                                     PTIPO_OPERACAO      => 'FIM',
                                                     PUSUARIO            => vUSUARIO,
                                                     pOPERADOR           => vOPERADOR,
                                                     pCENTRO             => NULL,
                                                     pMAQUINA            => NULL,
                                                     pOPERACAO           => NULL,
                                                     pSENHA              => pSENHA,
                                                     PRESULT             => vRESULT);
              FETCH vRESULT INTO vRETORNO_FIM, vMSG_FIM;
              CLOSE vRESULT;
              IF NVL(vRETORNO_FIM, 'ERRO') <> 'OK' THEN
                /*----------------------------------------------------------------
                  [2026-09-08 - RONALDO FAJAN]
                  Antes: RAISE_APPLICATION_ERROR. A excecao saia da procedure sem
                  cursor, o web service devolvia tabela de 1 coluna e o app
                  quebrava com "nao foi possivel localizar a coluna 1", escondendo
                  a mensagem real. Agora devolve o padrao RETORNO/MSG (2 colunas).
                ----------------------------------------------------------------*/
                ROLLBACK;
                OPEN pRESULT FOR
                SELECT 'ERRO' RETORNO,
                       NVL(vMSG_FIM, 'Erro ao finalizar ciclo apos apontamento de quantidade/refugo.') MSG
                  FROM DUAL;
                RETURN;
              END IF;
            END IF;
        END IF;
            -- VERIFICA SE A ORDEM ESTA ENCERRADA
              BEGIN
               SELECT P.ORD_ST_SITUACAO 
                 INTO vSITUACAO
                 FROM MEGA.PRO_ORDENS P 
                WHERE P.ORD_IN_CODIGO = PORD_IN_CODIGO
                  AND P.FIL_IN_CODIGO = PFIL_IN_CODIGO;
              END;
           -- VERIFICA SE A PROGRAMAÇÃO FOI ENCERRADA
              BEGIN
                SELECT P.POD_ST_SITUACAO 
                  INTO vSIT_PROG
                  FROM MEGA.PRO_PROG_ORDEM P 
                 WHERE P.ORG_IN_CODIGO     = PORG_IN_CODIGO
                   AND P.ORD_SEQ_IN_CODIGO = PORD_SEQ_IN_CODIGO
                   AND P.ORD_IN_CODIGO     = PORD_IN_CODIGO
                   AND P.PLF_IN_SQOPERACAO = PPFL_IN_SEQOPERACAO
                   AND P.FIL_IN_CODIGO     = PFIL_IN_CODIGO;
              END;      
      END;
    END LOOP;
  -- SE NAO FOR APONTAMENTO VERIFICA SE E ENCERRAMENTO 'ENC'
  ELSIF PTIPO_OPERACAO = 'ENC' THEN
        /*------------------------------------------------------------------
          [2026-10-07 - RONALDO FAJAN]
          TRAVA DE ENCERRAMENTO: este ramo encerra a ORDEM inteira, de
          qualquer operacao. So segue se produzido + refugo cobrir a qtde da
          ordem (sem o acrescimo de %); a diferenca tem que ser apontada como
          refugo, que e o que dispara a reposicao. Regra em
          CCS_F_VALIDA_ENC_ORDEM. A mensagem vai na 1a coluna porque o app
          mostra so dt.Rows[0][0]. Nada foi gravado ate aqui.
        ------------------------------------------------------------------*/
        vMSG_ENC := MEGA.CCS_F_VALIDA_ENC_ORDEM(PORG_IN_CODIGO, PFIL_IN_CODIGO,
                                                PORD_SEQ_IN_CODIGO, PORD_IN_CODIGO);
        IF vMSG_ENC IS NOT NULL THEN
          OPEN PRESULT FOR SELECT vMSG_ENC RETORNO, vMSG_ENC MSG FROM DUAL;
          RETURN;
        END IF;
        BEGIN
          --SELECT NVL(LISTAGG(P.PLF_IN_SQOPERACAO, '/'),'N')
          SELECT P.PLF_IN_SQOPERACAO
          INTO   vVALIDA_ULTIMA_OPERACAO
          FROM   MEGA.PRO_PROG_ORDEM                  P, 
                 MEGA.CCS_VW_SALDO_PROG_ORDEM_APO_NEW A
          WHERE P.ORG_IN_CODIGO     = PORG_IN_CODIGO
            AND P.FIL_IN_CODIGO     = PFIL_IN_CODIGO
            AND P.ORD_IN_CODIGO     = PORD_IN_CODIGO
            AND P.ORD_SEQ_IN_CODIGO = PORD_SEQ_IN_CODIGO
            --AND P.PLF_IN_SQOPERACAO < PPFL_IN_SEQOPERACAO
            AND P.PLF_IN_SQOPERACAO =  PPFL_IN_SEQOPERACAO
            AND P.POD_ST_SITUACAO NOT IN ('EN')
            AND A.ORG_TAB_IN_CODIGO  = P.ORG_TAB_IN_CODIGO
            AND A.ORG_PAD_IN_CODIGO  = P.ORG_PAD_IN_CODIGO
            AND A.ORG_IN_CODIGO      = P.ORG_IN_CODIGO    
            AND A.ORG_TAU_ST_CODIGO  = P.ORG_TAU_ST_CODIGO
            AND A.ORD_TAB_IN_CODIGO  = P.ORD_TAB_IN_CODIGO
            AND A.ORD_SEQ_IN_CODIGO  = P.ORD_SEQ_IN_CODIGO
            AND A.ORD_IN_CODIGO      = P.ORD_IN_CODIGO    
            AND A.PLF_IN_SQOPERACAO  = P.PLF_IN_SQOPERACAO
            AND A.OPR_BO_CONTROLASALDO = 'S'
            AND A.OPR_BO_OPCIONAL      = 'N'
            ;
        EXCEPTION WHEN OTHERS THEN 
            vVALIDA_ULTIMA_OPERACAO := 99999999;
        END;
/*        IF vVALIDA_ULTIMA_OPERACAO <> VULTIMAOPERACAO THEN
         -- RAISE_APPLICATION_ERROR(-20000, chr(13) ||chr(13) ||chr(13) || 'Encerre as operações anteriores. Operações: ' || vOPERACOES_ANTERIORES
          RAISE_APPLICATION_ERROR(-20000, chr(13) ||chr(13) ||chr(13) || 'Encerre apenas a última operação. Operação:  ' || vVALIDA_ULTIMA_OPERACAO
          || chr(13) ||chr(13) ||chr(13)
          );
        END IF;*/
      UPDATE MEGA.PRO_PROG_ORDEM P 
      SET    P.POD_ST_SITUACAO     = 'EN'
             ,P.POD_DT_TERMINOREAL = SYSDATE
      WHERE  P.ORG_IN_CODIGO     = PORG_IN_CODIGO
        AND  P.FIL_IN_CODIGO     = PFIL_IN_CODIGO
        AND  P.ORD_IN_CODIGO     = PORD_IN_CODIGO
        AND  P.ORD_SEQ_IN_CODIGO = PORD_SEQ_IN_CODIGO
        AND  P.PLF_IN_SQOPERACAO = PPFL_IN_SEQOPERACAO
     ;
     -- COMMIT;
      -- ATUALIZA FIM DA OPERAÇÃO NA TABELA DE APONTAMENTO
      CCS_PCK_APONTAMENTO.P_APONTA_ORDEM_APP(PORG_IN_CODIGO      => PORG_IN_CODIGO,
                                             PFIL_IN_CODIGO      => PFIL_IN_CODIGO,
                                             PORD_IN_CODIGO      => PORD_IN_CODIGO,
                                             PORD_SEQ_IN_CODIGO  => PORD_SEQ_IN_CODIGO,
                                             PPFL_IN_SEQOPERACAO => PPFL_IN_SEQOPERACAO,
                                             PTIPO_OPERACAO      => 'FIM',
                                             PUSUARIO            => vUSUARIO,
                                             pOPERADOR           => vOPERADOR,
                                             pCENTRO             => NULL,
                                             pMAQUINA            => NULL,
                                             pOPERACAO           => NULL,
                                             pSENHA              => pSENHA,
                                             PRESULT             => vRESULT);
    UPDATE MEGA.PRO_ORDENS ORD
    SET    ORD.ORD_ST_SITUACAO = 'EN',
           ORD.ORD_RE_QTDE_ORDEM = (NVL(ORD.ORD_RE_QTDE_RECEBIDA,0) + NVL(ORD.ORD_RE_QTDE_REFUGADA,0)),
           ORD.ORD_DT_ENCERRAMENTO_REAL = SYSDATE
    WHERE  ORD.ORG_TAB_IN_CODIGO = 53
      AND  ORD.ORG_PAD_IN_CODIGO = 1
      AND  ORD.ORG_IN_CODIGO     = pORG_IN_CODIGO
      AND  ORD.ORG_TAU_ST_CODIGO = 'G'
      AND  ORD.FIL_IN_CODIGO     = pFIL_IN_CODIGO
      AND  ORD.ORD_TAB_IN_CODIGO = 218
      AND  ORD.ORD_SEQ_IN_CODIGO = MEGA.PCK_MEGA.ACHAPADRAODATABELA(pFIL_IN_CODIGO,218,TRUNC(SYSDATE))
--      AND  ORD.ORD_RE_QTDE_RECEBIDA >0
      AND  ORD.ORD_ST_SITUACAO = 'AB'
      AND  ORD.ORD_IN_CODIGO   = PORD_IN_CODIGO
      AND  ORD.ORD_SEQ_IN_CODIGO = PORD_SEQ_IN_CODIGO;
      /*------------------------------------------------------------------
        [2026-10-07 - RONALDO FAJAN]
        REPOSICAO DO REFUGO: ordem componente encerrada com refugo gera a OPR
        complementar para a principal (CCS_P_GERA_OPR_COMPL_REFUGO; sem refugo
        ou sem principal aberta ela devolve 'NADA'). O COMMIT vem ANTES: a
        rotina faz ROLLBACK no proprio erro e nao pode desfazer o
        encerramento. Ela nao propaga excecao; o WHEN OTHERS e so garantia.
      ------------------------------------------------------------------*/
      COMMIT;
      BEGIN
        MEGA.CCS_P_GERA_OPR_COMPL_REFUGO(PORG_IN_CODIGO, PFIL_IN_CODIGO,
                                         PORD_SEQ_IN_CODIGO, PORD_IN_CODIGO,
                                         PUSUARIO,
                                         vOPR_REPOS, vRET_REPOS, vMSG_REPOS);
      EXCEPTION WHEN OTHERS THEN
        NULL;
      END;
      OPEN PRESULT FOR SELECT 'OK' RETORNO, vAPO_SEQUENCIA APO_IN_SEQUENCIA FROM DUAL;
      RETURN;
    MEGA.CCS_P_ENCERRA_ORDEM( PORG_IN_CODIGO,
                              PFIL_IN_CODIGO,
                              PORD_IN_CODIGO,
                              PORD_SEQ_IN_CODIGO,
                              PORD_SEQ_IN_CODIGO
                              );
       -- VERIFICA SE A ORDEM ESTA ENCERRADA
              BEGIN
                SELECT P.ORD_ST_SITUACAO 
                INTO vSITUACAO
                FROM PRO_ORDENS P WHERE P.ORD_IN_CODIGO = PORD_IN_CODIGO
                AND P.FIL_IN_CODIGO = PFIL_IN_CODIGO;
              END;
           -- VERIFICA SE A PROGRAMAÇÃO FOI ENCERRADA
              BEGIN
                SELECT P.POD_ST_SITUACAO 
                INTO vSIT_PROG
                FROM PRO_PROG_ORDEM P 
                WHERE P.ORG_IN_CODIGO = PORG_IN_CODIGO
                AND P.ORD_SEQ_IN_CODIGO = PORD_SEQ_IN_CODIGO
                AND P.ORD_IN_CODIGO = PORD_IN_CODIGO
                AND P.PLF_IN_SQOPERACAO = PPFL_IN_SEQOPERACAO
                AND P.FIL_IN_CODIGO = PFIL_IN_CODIGO
                ;
              END;      
              IF vSITUACAO = 'EN' OR vSIT_PROG = 'EN' THEN
                -- ATUALIZA FIM DA ORDEM NA TABELA DE APONTAMENTO
                CCS_PCK_APONTAMENTO.P_APONTA_ORDEM_APP(PORG_IN_CODIGO      => PORG_IN_CODIGO,
                                                       PFIL_IN_CODIGO      => PFIL_IN_CODIGO,
                                                       PORD_IN_CODIGO      => PORD_IN_CODIGO,
                                                       PORD_SEQ_IN_CODIGO  => PORD_SEQ_IN_CODIGO,
                                                       PPFL_IN_SEQOPERACAO => PPFL_IN_SEQOPERACAO,
                                                       PTIPO_OPERACAO      => 'FIM',
                                                       PUSUARIO            => vUSUARIO,
                                                       pOPERADOR           => vOPERADOR,
                                                       pCENTRO             => NULL,
                                                       pMAQUINA            => NULL,
                                                       pOPERACAO           => NULL,
                                                       pSENHA              => pSENHA,
                                                       PRESULT             => vRESULT);
              END IF;
  END IF;
  /*------------------------------------------------------------------
    [2026-11-05 - RONALDO FAJAN]
    ENVIADO A BANCA: na remessa para terceiros confirma o fornecedor que o
    app gravou como pendente para este SYS_GUID; no retorno grava a
    conferencia com a banca da remessa. Antes do COMMIT de proposito: se o
    apontamento for desfeito, a banca e desfeita junto. Fora dos CTs de
    CCS_TB_APT_BANCA_CT nao faz nada. So o -20951 (banca obrigatoria nao
    informada) barra o apontamento; qualquer outra falha aqui (package
    invalido, etc.) nao pode parar o apontamento das demais operacoes.
  ------------------------------------------------------------------*/
  IF PTIPO_OPERACAO = 'APT' THEN
    BEGIN
      MEGA.CCS_PCK_APT_BANCA.P_CONFIRMA_BANCA(PORG_IN_CODIGO, PFIL_IN_CODIGO,
                                              PORD_IN_CODIGO, PPFL_IN_SEQOPERACAO,
                                              PQUANTIDADE, PUSUARIO, vOPERADOR,
                                              pSYS_GUID);
    EXCEPTION WHEN OTHERS THEN
      IF SQLCODE = -20951 THEN
        RAISE;
      END IF;
    END;
  END IF;
  COMMIT;
  /*------------------------------------------------------------------
    [2026-10-28 - RONALDO FAJAN]
    REPOSICAO DO REFUGO TAMBEM NO APONTAMENTO NORMAL: a ordem que fecha porque
    o refugo apontado na ultima operacao completou a quantidade (caso 101340)
    nao passa pelo ENC e ficava sem OPR - nenhuma foi gerada de 07/10 a 28/10.
    A rotina devolve 'NADA' se a ordem nao fechou, nao teve refugo, nao e
    componente ou a principal ja fechou; e idempotente e nao propaga excecao.
    Roda depois do COMMIT para nunca desfazer o apontamento.
  ------------------------------------------------------------------*/
  IF PTIPO_OPERACAO = 'APT' THEN
    BEGIN
      MEGA.CCS_P_GERA_OPR_COMPL_REFUGO(PORG_IN_CODIGO, PFIL_IN_CODIGO,
                                       PORD_SEQ_IN_CODIGO, PORD_IN_CODIGO,
                                       PUSUARIO,
                                       vOPR_REPOS, vRET_REPOS, vMSG_REPOS);
    EXCEPTION WHEN OTHERS THEN
      NULL;
    END;
  END IF;
  OPEN PRESULT FOR SELECT 'OK' RETORNO, vAPO_SEQUENCIA APO_IN_SEQUENCIA FROM DUAL;
/*--------------------------------------------------------------------------
  [2026-09-08 - RONALDO FAJAN]
  Rede de seguranca: qualquer excecao nao tratada saia da procedure sem cursor
  e o app estourava "nao foi possivel localizar a coluna 1", perdendo a
  mensagem do banco. Passa a devolver sempre RETORNO/MSG em 2 colunas, com o
  SQLERRM e o backtrace, que e o que a tela precisa mostrar ao operador.
--------------------------------------------------------------------------*/
EXCEPTION WHEN OTHERS THEN
  vMSG_FIM := SUBSTR('ERRO NO APONTAMENTO: ' || SQLERRM || ' | ' ||
                     DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 1, 3900);
  ROLLBACK;
  OPEN PRESULT FOR
  SELECT 'ERRO' RETORNO,
         vMSG_FIM MSG
    FROM DUAL;
END;
