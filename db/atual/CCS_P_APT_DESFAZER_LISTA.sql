CREATE OR REPLACE PROCEDURE MEGA.CCS_P_APT_DESFAZER_LISTA(pORG     IN NUMBER,
                                                        pFILIAL  IN NUMBER,
                                                        pORDEM   IN NUMBER,
                                                        pSEQ     IN NUMBER,
                                                        pRESULT  OUT SYS_REFCURSOR) IS
/*==============================================================================
  [2026-11-17 - RONALDO FAJAN]
  Lista dos apontamentos de quantidade (ATI 10) da ordem para a tela
  "Desfazer apontamento" do app. So o mais novo de cada operacao e avaliado
  pela CCS_F_APT_DESFAZER_BLOQUEIO; os demais saem como "desfaca antes o ultimo".
  PODE = 'S' quando pode ser desfeito.
==============================================================================*/
BEGIN
  OPEN pRESULT FOR
    SELECT X.APO_IN_SEQUENCIA,
           X.PODE,
           X.PLF_IN_SQOPERACAO                         AS "Seq",
           X.OPERACAO                                  AS "Operação",
           TO_CHAR(X.APO_DT_APONTAMENTO, 'DD/MM/YYYY HH24:MI:SS') AS "Data",
           X.BOAS                                      AS "Boas",
           X.REFUGO                                    AS "Refugo",
           X.ESTOQUE                                   AS "Estoque",
           X.OPERADOR                                  AS "Operador",
           CASE WHEN X.PODE = 'S' THEN 'PODE DESFAZER' ELSE X.MOTIVO END AS "Situação"
      FROM (SELECT A.APO_IN_SEQUENCIA,
                   A.PLF_IN_SQOPERACAO,
                   A.APO_DT_APONTAMENTO,
                   NVL(A.APO_RE_QUANTIDADE, 0)    BOAS,
                   NVL(A.APO_RE_QUANTIDADEREF, 0) REFUGO,
                   P.OPR_IN_CODIGO || ' - ' || NVL(OPR.OPR_ST_OPERACAO, '-') OPERACAO,
                   NVL(U.OPD_ST_DESCRICAO, TO_CHAR(A.OPD_IN_CODIGO)) OPERADOR,
                   CASE WHEN EXISTS (SELECT 1 FROM MEGA.PRO_MOVTOMANUF M
                                      WHERE M.ORG_IN_CODIGO = A.ORG_IN_CODIGO AND M.FIL_IN_CODIGO = A.FIL_IN_CODIGO
                                        AND M.ORD_IN_CODIGO = A.ORD_IN_CODIGO AND M.APO_IN_SEQUENCIA = A.APO_IN_SEQUENCIA
                                        AND M.MVO_ST_TIPOMOVTO = 'EDO')
                        THEN 'S' ELSE 'N' END ESTOQUE,
                   CASE WHEN A.APO_IN_SEQUENCIA = MAX(A.APO_IN_SEQUENCIA) OVER (PARTITION BY A.PLF_IN_SQOPERACAO)
                        THEN MEGA.CCS_F_APT_DESFAZER_BLOQUEIO(pORG, pFILIAL, pSEQ, pORDEM, A.APO_IN_SEQUENCIA)
                        ELSE 'Desfaça antes o último apontamento desta operação.' END MOTIVO,
                   CASE WHEN A.APO_IN_SEQUENCIA = MAX(A.APO_IN_SEQUENCIA) OVER (PARTITION BY A.PLF_IN_SQOPERACAO)
                         AND MEGA.CCS_F_APT_DESFAZER_BLOQUEIO(pORG, pFILIAL, pSEQ, pORDEM, A.APO_IN_SEQUENCIA) IS NULL
                        THEN 'S' ELSE 'N' END PODE
              FROM MEGA.PRO_APONTAORDEM A, MEGA.PRO_PROG_ORDEM P, MEGA.PRO_OPERACOES OPR, MEGA.PRO_CADOPERADOR U
             WHERE A.ORG_TAB_IN_CODIGO = 53 AND A.ORG_PAD_IN_CODIGO = 1
               AND A.ORG_IN_CODIGO = pORG AND A.ORG_TAU_ST_CODIGO = 'G'
               AND A.FIL_IN_CODIGO = pFILIAL AND A.ORD_TAB_IN_CODIGO = 218
               AND A.ORD_SEQ_IN_CODIGO = pSEQ AND A.ORD_IN_CODIGO = pORDEM
               AND A.ATI_IN_CODIGO = 10
               AND P.ORG_IN_CODIGO = A.ORG_IN_CODIGO AND P.FIL_IN_CODIGO = A.FIL_IN_CODIGO
               AND P.ORD_TAB_IN_CODIGO = A.ORD_TAB_IN_CODIGO AND P.ORD_SEQ_IN_CODIGO = A.ORD_SEQ_IN_CODIGO
               AND P.ORD_IN_CODIGO = A.ORD_IN_CODIGO AND P.PLF_IN_SQOPERACAO = A.PLF_IN_SQOPERACAO
               AND OPR.OPR_TAB_IN_CODIGO (+) = P.OPR_TAB_IN_CODIGO
               AND OPR.OPR_PAD_IN_CODIGO (+) = P.OPR_PAD_IN_CODIGO
               AND OPR.OPR_IN_CODIGO     (+) = P.OPR_IN_CODIGO
               AND U.OPD_TAB_IN_CODIGO (+) = A.OPD_TAB_IN_CODIGO
               AND U.OPD_PAD_IN_CODIGO (+) = A.OPD_PAD_IN_CODIGO
               AND U.OPD_IN_CODIGO     (+) = A.OPD_IN_CODIGO) X
     ORDER BY X.APO_IN_SEQUENCIA DESC;
END CCS_P_APT_DESFAZER_LISTA;
