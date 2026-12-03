--****************************************************************************************************--
--[2026-12-02 - RONALDO FAJAN] GRUPOS DA INJECAO: Injecao FB x Injecao MB (pedido do usuario: as injetoras 201 e 202
--  estao sob outra tutela; avaliacao em dois grupos, nas Estatisticas por Setor e nas Metas). Injetora cadastrada aqui
--  com GRU_ST_GRUPO = 'MB' e da Injecao MB; as demais (e o representativo 10101) sao da Injecao FB.
--****************************************************************************************************--
CREATE TABLE MEGA.CCS_TB_INJ_GRUPO
( MAQ_IN_CODIGO   NUMBER       NOT NULL
, GRU_ST_GRUPO    VARCHAR2(3)  NOT NULL
, GRU_ST_OBS      VARCHAR2(250)
, CONSTRAINT CCS_PK_INJ_GRUPO PRIMARY KEY (MAQ_IN_CODIGO)
, CONSTRAINT CCS_CK_INJ_GRUPO CHECK (GRU_ST_GRUPO IN ('FB', 'MB'))
)
/
COMMENT ON TABLE MEGA.CCS_TB_INJ_GRUPO IS 'Grupo da injetora: MB (outra tutela) x FB (demais). Estatisticas por Setor e Metas. [2026-12-02 - RONALDO FAJAN]'
/
INSERT INTO MEGA.CCS_TB_INJ_GRUPO (MAQ_IN_CODIGO, GRU_ST_GRUPO, GRU_ST_OBS) VALUES (1010116, 'MB', 'INJETORA 201')
/
INSERT INTO MEGA.CCS_TB_INJ_GRUPO (MAQ_IN_CODIGO, GRU_ST_GRUPO, GRU_ST_OBS) VALUES (1010117, 'MB', 'INJETORA 202')
/
