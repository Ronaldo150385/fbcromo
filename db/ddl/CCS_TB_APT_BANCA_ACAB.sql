-- [2026-11-30 - RONALDO FAJAN] Acabamento terceiro (Resina/Strass).
-- Preco por item na tabela de preco 2 / tipo 1 do Mega (VEN_PRECOPRODUTO). Somado ao servico
-- da remessa; cobrado uma vez por ordem (a operacao de remessa em que o operador marcou).
--   APB_CH_ACAB        'S' = acabamento cobrado nesta remessa, 'N' = nao cobrado,
--                      NULL = remessa anterior a implantacao (fica sem acabamento).
--   APB_RE_PRECO_ACAB  valor por peca cobrado (0 quando 'N').
--   APB_ST_ORIGEM_ACAB de onde veio o preco (item, modelo, familia) ou o motivo de nao cobrar.
-- No fechamento, BFI_RE_PRECO passa a ser o preco unitario total (servico + acabamento) e
-- BFI_RE_PRECO_ACAB guarda a parte do acabamento.
-- Executar cada comando separadamente.
ALTER TABLE MEGA.CCS_TB_APT_BANCA ADD (
  APB_CH_ACAB CHAR(1),
  APB_RE_PRECO_ACAB NUMBER(18,6),
  APB_ST_ORIGEM_ACAB VARCHAR2(300)
);
ALTER TABLE MEGA.CCS_TB_APT_BANCA ADD CONSTRAINT CK_CCS_APB_ACAB CHECK (APB_CH_ACAB IN ('S','N'));
ALTER TABLE MEGA.CCS_TB_BANCA_FECHA_ITEM ADD (BFI_RE_PRECO_ACAB NUMBER(18,6));
