CREATE OR REPLACE
FUNCTION      CCS_F_QTDE_APONT_REF (
                P_ORDEM     IN NUMBER,
                P_TURNO     IN NUMBER,
                P_OPERACAO  IN NUMBER,
                P_DATA      IN DATE
            ) RETURN NUMBER
            IS
                V_QTDE NUMBER := 0;
            BEGIN
                SELECT NVL(SUM(R.APO_RE_QUANTIDADEREF), 0)
                  INTO V_QTDE
                  FROM MEGA.PRO_APONTAORDEM R
                  LEFT JOIN MEGA.GLO_GRUPO_USUARIOCMPESP USU
                    ON R.USU_IN_APONTA = USU.GRU_IN_CODIGO
                 WHERE R.ORD_IN_CODIGO       = P_ORDEM
                   AND R.PLF_IN_SQOPERACAO   = P_OPERACAO
                   AND TRUNC(R.APO_DT_APONTAMENTO) = TRUNC(P_DATA)
                   AND (NVL(USU.GRU_IN_TURNO, 0) = P_TURNO OR P_TURNO = 0);
                RETURN V_QTDE;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN RETURN 0;
                WHEN OTHERS THEN RETURN 0;
            END
        