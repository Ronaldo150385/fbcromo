-- [2026-12-01 - RONALDO FAJAN] Expedicao v2: CCS_VW_ESTAT_EXP_ITEM e CCS_VW_ESTAT_EXP_APT (v1, por pedido e com valores)
-- foram removidas; a pesagem por item acabado esta em 07_view_expedicao_pesagem.sql.

CREATE OR REPLACE VIEW MEGA.CCS_VW_ESTAT_EXP_FAT AS
/*--------------------------------------------------------------------------
  [2026-12-01 - RONALDO FAJAN] Estatisticas por Setor > Expedicao: FATURADO = itens das notas da filial 900
  (series 0 e RV, nao canceladas) ligados ao item do pedido PVPT (VEN_ITEMPEDI_VEN_ITEMNOT). A NF fiscal
  da serie 0 nasce de pedido PVF e nao entra aqui (seria a mesma venda contada duas vezes).
  Valor = quantidade faturada x preco do item do pedido (mesma base do % faturado).
--------------------------------------------------------------------------*/
SELECT N.NOT_DT_EMISSAO          DT,
       TRUNC(N.NOT_DT_EMISSAO)   DIA,
       N.NOT_IN_CODIGO           NF,
       X.PE_ORG_IN_CODIGO        ORG,
       X.PE_SER_ST_CODIGO        SER,
       X.PE_PED_IN_CODIGO        PED,
       X.PE_ITP_IN_SEQUENCIA     ITP,
       NVL(X.IPN_RE_QUANTIDADE, 0) QTD,
       NVL(X.IPN_RE_QUANTIDADE, 0) * NVL(I.ITP_RE_VALORTOTAL, 0) / NULLIF(I.ITP_RE_QUANTIDADE, 0) VAL
FROM   MEGA.VEN_ITEMPEDI_VEN_ITEMNOT X,
       MEGA.VEN_NOTAFISCAL           N,
       MEGA.VEN_ITEMPEDIDOVENDA      I
WHERE  X.PE_SER_ST_CODIGO   = 'PVPT'
  AND  N.ORG_TAB_IN_CODIGO  = X.NF_ORG_TAB_IN_CODIGO
  AND  N.ORG_PAD_IN_CODIGO  = X.NF_ORG_PAD_IN_CODIGO
  AND  N.ORG_IN_CODIGO      = X.NF_ORG_IN_CODIGO
  AND  N.ORG_TAU_ST_CODIGO  = X.NF_ORG_TAU_ST_CODIGO
  AND  N.SEQ_TAB_IN_CODIGO  = X.NF_SEQ_TAB_IN_CODIGO
  AND  N.SEQ_IN_CODIGO      = X.NF_SEQ_IN_CODIGO
  AND  N.NOT_IN_CODIGO      = X.NF_NOT_IN_CODIGO
  AND  N.NOT_CH_SITUACAO   <> 'C'
  AND  I.ORG_TAB_IN_CODIGO  = X.PE_ORG_TAB_IN_CODIGO
  AND  I.ORG_PAD_IN_CODIGO  = X.PE_ORG_PAD_IN_CODIGO
  AND  I.ORG_IN_CODIGO      = X.PE_ORG_IN_CODIGO
  AND  I.ORG_TAU_ST_CODIGO  = X.PE_ORG_TAU_ST_CODIGO
  AND  I.SER_ST_CODIGO      = X.PE_SER_ST_CODIGO
  AND  I.PED_IN_CODIGO      = X.PE_PED_IN_CODIGO
  AND  I.ITP_IN_SEQUENCIA   = X.PE_ITP_IN_SEQUENCIA
/
