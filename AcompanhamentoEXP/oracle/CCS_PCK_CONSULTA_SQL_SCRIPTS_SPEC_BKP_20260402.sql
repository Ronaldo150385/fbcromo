CREATE OR REPLACE
PACKAGE      "CCS_PCK_CONSULTA_SQL_SCRIPTS" IS

--COMPILAÇÃO DE SCRIPTS SQL UTILIZADOS NA CUSTOMIZAÇÃO DE CONSULTAS SQL

--**********************************************************************--
--PROCEDEURE DE EXEMPLO
PROCEDURE CCS_P_DUAL(P_CR_RESULTADO OUT SYS_REFCURSOR);

--EXEMPLO DA CHAMADA NA CONSULTA SQL
/*
  BEGIN
    CCS_PCK_CONSULTA_SQL_SCRIPTS.CCS_P_DUAL(:P_CR_RESULTADO);
  END;
*/
--**********************************************************************--
-- PROCEDUCER QUE TRATA ANDAMENTO DE OP
PROCEDURE CCS_P_REL_REFUGO_DECOR(PRESULT    OUT SYS_REFCURSOR,
                                                        P_ORDEM    IN NUMBER,
                                                        P_TURNO    IN NUMBER,
                                                        P_DATA_INI IN VARCHAR,
                                                        P_DATA_FIN IN VARCHAR);
                                                        
--**********************************************************************--
--PROCEDURE DE DADOS DE FATURAMENTO E DEVOLUÇÕES
PROCEDURE P_CCS_REL_FATURAMENTO_SQL(P_CR_RESULTADO  OUT SYS_REFCURSOR,
                                    P_DATA_INICIAL  IN DATE,
                                    P_DATA_FINAL    IN DATE);
--**********************************************************************--

END;

