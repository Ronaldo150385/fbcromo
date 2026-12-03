CREATE OR REPLACE VIEW MEGA.CCS_VW_META_DESEMPENHO AS
/*--------------------------------------------------------------------------
  [2026-12-02 - RONALDO FAJAN] Consulta de desempenho das metas de producao (uma linha por dia e setor), a partir
  do FECHAMENTO diario (CCS_TB_META_FECHAMENTO): meta do dia (calendario), realizado no fechamento (22h50) e
  depois da releitura (05h do dia seguinte), % e se bateu. ENTROU_DEPOIS = ciclos apontados com atraso (depois
  do fechamento). ORIGEM_META: RETROATIVA (carga inicial com a meta padrao), PADRAO (gerado) ou MANUAL.
  Dia sem meta (META nula) nao entra na conta de "bateu".
--------------------------------------------------------------------------*/
SELECT F.DIA,
       TO_CHAR(F.DIA, 'YYYY-MM') MES,
       F.SETOR,
       M.MTA_ST_NOME SETOR_NOME,
       M.MTA_IN_ORDEM ORDEM,
       F.META,
       NVL(F.REALIZADO_FINAL, F.REALIZADO_FECH) REALIZADO,
       NVL(F.PERC_FINAL, F.PERC_FECH) PERC,
       CASE WHEN F.META > 0 THEN CASE WHEN NVL(F.REALIZADO_FINAL, F.REALIZADO_FECH) >= F.META THEN 'S' ELSE 'N' END END BATEU,
       F.REALIZADO_FECH,
       F.PERC_FECH,
       F.REALIZADO_FINAL,
       F.PERC_FINAL,
       NVL(F.REALIZADO_FINAL, F.REALIZADO_FECH) - F.REALIZADO_FECH ENTROU_DEPOIS,
       F.DT_FECH,
       F.DT_FINAL,
       F.FECH_ATRASADO,
       D.MTD_ST_ORIGEM ORIGEM_META,
       D.MTD_ST_OBS OBS
FROM   MEGA.CCS_TB_META_FECHAMENTO F,
       MEGA.CCS_TB_META_PRODUCAO   M,
       MEGA.CCS_TB_META_DIA        D
WHERE  M.MTA_ST_SETOR (+) = F.SETOR
  AND  D.MTD_DT_DIA   (+) = F.DIA
/
