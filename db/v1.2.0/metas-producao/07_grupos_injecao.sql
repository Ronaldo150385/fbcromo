--****************************************************************************************************--
--[2026-12-02 - RONALDO FAJAN] METAS: Injecao em dois grupos - Injecao FB (IFB) e Injecao MB (IMB = injetoras do
--  grupo MB na MEGA.CCS_TB_INJ_GRUPO: 201 e 202). Pedido do usuario: a injecao sai da tela de Metas (fica Montagem,
--  Metalizacao e Desgalho) e vai para uma tela propria (menu), com dois relogios FB e MB.
--  Meta inicial = a meta da injecao (12.000) dividida pela participacao real dos ultimos 30 dias (FB 61,4% / MB 38,6%).
--  O setor INJ fica inativo (historico). Separador de comandos: linha com "/".
--****************************************************************************************************--
ALTER TABLE MEGA.CCS_TB_META_PRODUCAO DROP CONSTRAINT CCS_CK_META_PRODUCAO_SETOR
/
ALTER TABLE MEGA.CCS_TB_META_PRODUCAO ADD CONSTRAINT CCS_CK_META_PRODUCAO_SETOR CHECK (MTA_ST_SETOR IN ('INJ', 'IFB', 'IMB', 'MON', 'MET', 'DES'))
/
INSERT INTO MEGA.CCS_TB_META_PRODUCAO (MTA_ST_SETOR, MTA_ST_NOME, MAQ_IN_CODIGO, MTA_RE_META, MTA_BO_ATIVO, MTA_IN_ORDEM, MTA_ST_OBS)
VALUES ('IFB', UNISTR('Inje\00E7\00E3o FB'), 10101, 7370, 'S', 11, 'Meta inicial = 61,4% da meta da injecao (participacao 30 dias); ajustar')
/
INSERT INTO MEGA.CCS_TB_META_PRODUCAO (MTA_ST_SETOR, MTA_ST_NOME, MAQ_IN_CODIGO, MTA_RE_META, MTA_BO_ATIVO, MTA_IN_ORDEM, MTA_ST_OBS)
VALUES ('IMB', UNISTR('Inje\00E7\00E3o MB'), 1010117, 4630, 'S', 12, 'Injetoras 201 e 202 (CCS_TB_INJ_GRUPO). Meta inicial = 38,6% da meta da injecao; ajustar')
/
UPDATE MEGA.CCS_TB_META_PRODUCAO
   SET MTA_BO_ATIVO = 'N',
       MTA_ST_OBS   = 'Substituida por Injecao FB (IFB) e Injecao MB (IMB) em 02/12/2026'
 WHERE MTA_ST_SETOR = 'INJ'
/
ALTER TABLE MEGA.CCS_TB_META_DIA ADD (MTD_RE_IFB NUMBER, MTD_RE_IMB NUMBER)
/
ALTER TABLE MEGA.CCS_TB_META_SNAP_INJ ADD (SETOR VARCHAR2(3))
/
