-- [2026-11-30 - RONALDO FAJAN] Desfazer apontamento de terceiros pelo app.
-- O registro da banca nao e apagado: vira situacao 'D' (desfeito) e guarda o codigo do
-- desfazer (CCS_TB_APT_DESFEITO.DES_IN_CODIGO). Todas as consultas usam so 'C'.
-- Executar cada comando separadamente.
ALTER TABLE MEGA.CCS_TB_APT_BANCA DROP CONSTRAINT CK_CCS_APT_BANCA_SIT;
ALTER TABLE MEGA.CCS_TB_APT_BANCA ADD CONSTRAINT CK_CCS_APT_BANCA_SIT CHECK (APB_CH_SITUACAO IN ('P','C','D'));
ALTER TABLE MEGA.CCS_TB_APT_BANCA ADD (DES_IN_CODIGO NUMBER);
