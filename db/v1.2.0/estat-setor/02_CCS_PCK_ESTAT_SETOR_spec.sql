CREATE OR REPLACE PACKAGE MEGA.CCS_PCK_ESTAT_SETOR IS
/*==============================================================================
  [2026-12-01 - RONALDO FAJAN] App de apontamento - aba "Estatisticas por Setor".
  1a sub-aba: INJECAO - programado x realizado por periodo da Data Prevista PCP, com
  percentuais, saldos e previsao de conclusao pela media dos ultimos 30 dias.

  Conceitos (unidade = injetadas = ciclos = quantidade / pecas por ciclo):
    Programado        = operacoes de injecao com Data Prevista PCP no periodo
                        (MEGA.CCS_VW_ESTAT_INJ_OPER, regra unica do PCP).
    Realizado         = tudo o que foi apontado no setor Injecao no periodo
                        (MEGA.CCS_VW_ESTAT_INJ_APT, mesma conta da aba Ordens Apontadas).
    Realizado do dia  = [2026-12-01] so o apontado em operacoes com Data PCP = dia do apontamento
                        (MEGA.CCS_VW_ESTAT_INJ_APT_PCP, classe D). Ficam separados (REAL_AND_*, REAL_ATR_*,
                        REAL_OUT_*): EM ANDAMENTO (E) = Data PCP anterior, mas o dia ainda esta dentro do fim
                        planejado da operacao; ATRASADA (A) = depois do fim planejado; adiantada/sem PCP (F/S).
    Fim planejado     = Data PCP + (injetadas necessarias / media diaria da injetora nos 30 dias), em
                        dias de trabalho (F_DATA_FIM).
    Programado        = [2026-12-01] COTA pelo ritmo da injetora: cada operacao e distribuida da Data PCP ao
                        fim planejado, na media diaria da injetora x peso do dia (soma = necessario). Programado
                        do dia = novas (Data PCP no dia) + continuacao. PROG_INI_CIC = necessario inteiro das
                        operacoes com Data PCP no periodo (base do Concluido e da Aderencia).
    Atingimento %     = Realizado do programado (D + E) / Programado (cota). ATING_TOTAL_PCT = total / programado.
    Aderencia %       = apontado no periodo nas proprias operacoes programadas (limitado ao
                        necessario de cada uma) / Programado (cumprimento do mix).
    Concluido %       = ja feito das operacoes programadas (em qualquer data) / Programado.
    Saldo             = falta das operacoes programadas; Atraso = saldo das programadas antes
                        do periodo, que ainda vem na frente na fila das maquinas.
    Media 30 dias     = injetadas por dia trabalhado, de D-30 ate ontem. Peso do dia da semana
                        = media daquele dia da semana / media geral (domingo e feriado = 0).
                        Fracao do dia = parte das injetadas que, nos 30 dias, ja estava apontada
                        ate a hora atual (perfil por hora) - usada na projecao de hoje.
    Previsao          = fila de cada maquina (Data PCP, Prior. Seq., ordem) / media diaria da
                        maquina nos 30 dias (por dia com apontamento), andando pelos dias de
                        trabalho a partir de agora.
  Todas as procedures sao de leitura (nao gravam nada).

  [2026-12-01 - RONALDO FAJAN] 2a sub-aba: MONTAGEM, mesma tela e mesmas regras, por setor:
    pSETOR = 'INJ' injecao   (op. 102, setor 101, representativo 10101; views CCS_VW_ESTAT_INJ_*)
             'MON' montagem  (op. 103, setor 102, CTs 1020101 + representativo 10201; CCS_VW_ESTAT_MON_*)
             'MET' metalizacao (op. 107, CT 10203; programado = liberacao pela montagem; CCS_VW_ESTAT_MET_*)
  Media, pesos dos dias da semana e perfil por hora sao calculados por setor (cada um com o seu
  calendario real). As funcoes de calendario recebem o setor (padrao 'INJ', as views da injecao
  continuam iguais). Montagem: Data PCP ignora a reprogramacao automatica da fila (REPROG_FILA).
==============================================================================*/

  -- Peso do dia para a capacidade (0 = nao trabalha: domingo/feriado/dia sem historico).
  FUNCTION F_PESO_DIA(pDATA DATE, pSETOR VARCHAR2 DEFAULT 'INJ') RETURN NUMBER;

  -- Data em que se completam pDIAS "dias medios" de trabalho a partir de agora (hoje conta so o
  -- que falta do dia). Nulo se pDIAS nulo ou se passar de 2 anos.
  FUNCTION F_DATA_PREVISTA(pDIAS NUMBER, pSETOR VARCHAR2 DEFAULT 'INJ') RETURN DATE;

  -- [2026-12-01] Fim planejado: dia em que se completam pDIAS dias medios de trabalho comecando no
  -- dia pINICIO inteiro (Data PCP). Usado para separar "em andamento" de "atrasada".
  FUNCTION F_DATA_FIM(pINICIO DATE, pDIAS NUMBER, pSETOR VARCHAR2 DEFAULT 'INJ') RETURN DATE;

  -- [2026-12-01] Soma dos pesos dos dias de pINI a pFIM (0 se pFIM < pINI): dias medios de trabalho.
  FUNCTION F_SOMA_PESO(pINI DATE, pFIM DATE, pSETOR VARCHAR2 DEFAULT 'INJ') RETURN NUMBER;

  -- Uma linha: cartoes do periodo (pDTINI/pDTFIM = DD/MM/AAAA; sem data = hoje).
  PROCEDURE P_GET_INJ_RESUMO(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);

  -- Uma linha por dia do periodo: programado x realizado, capacidade prevista e situacao.
  PROCEDURE P_GET_INJ_DIAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);

  -- Uma linha por injetora: programado, realizado, saldo, fila, media e previsao.
  PROCEDURE P_GET_INJ_MAQUINAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);

  -- Uma linha por operacao programada no periodo + as atrasadas (antes do periodo, com saldo).
  PROCEDURE P_GET_INJ_ORDENS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  -- [2026-12-02 - RONALDO FAJAN] Injecao FB (IFB) e Injecao MB (IMB): mesma tela da Injecao, separada pelo grupo da
  -- injetora (MEGA.CCS_TB_INJ_GRUPO: 201 e 202 = MB, pedido do usuario); o representativo 10101 fica com a FB.
  PROCEDURE P_GET_IFB_RESUMO(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  PROCEDURE P_GET_IFB_DIAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  PROCEDURE P_GET_IFB_MAQUINAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  PROCEDURE P_GET_IFB_ORDENS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  PROCEDURE P_GET_IMB_RESUMO(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  PROCEDURE P_GET_IMB_DIAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  PROCEDURE P_GET_IMB_MAQUINAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  PROCEDURE P_GET_IMB_ORDENS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);

  -- [2026-12-01] Montagem: mesmos cursores (mesmas colunas) da injecao.
  PROCEDURE P_GET_MON_RESUMO(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  PROCEDURE P_GET_MON_DIAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  PROCEDURE P_GET_MON_MAQUINAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  PROCEDURE P_GET_MON_ORDENS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);

  -- [2026-12-01] Metalizacao (op. 107, CT 10203): "Data PCP" = liberacao pela montagem (dia em que a montagem
  -- da ordem terminou). Mesmos cursores + ETAPAS (cadeia apos a montagem, em pecas).
  PROCEDURE P_GET_MET_RESUMO(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  PROCEDURE P_GET_MET_DIAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  PROCEDURE P_GET_MET_MAQUINAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  PROCEDURE P_GET_MET_ORDENS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  PROCEDURE P_GET_MET_ETAPAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);

  -- [2026-12-01] Expedicao (v2, sem valores): o que foi PESADO na expedicao (op. 205, CT 20202 - item acabado)
  -- foi FATURADO? Por item do pedido, FIFO (o faturado quita as pesagens mais antigas). Pecas.
  PROCEDURE P_GET_EXP_RESUMO(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  PROCEDURE P_GET_EXP_DIAS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  PROCEDURE P_GET_EXP_ITENS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);
  PROCEDURE P_GET_EXP_ORDENS(pDTINI VARCHAR2, pDTFIM VARCHAR2, pRESULT OUT SYS_REFCURSOR);

  -- [2026-12-03 - RONALDO FAJAN] FOTO PRONTA: todas as P_GET_* leem a foto gravada (CCS_TB_ESTAT_FOTO*) quando recente;
  -- o job CCS_JOB_ESTAT_FOTO chama P_ATUALIZA_FOTO a cada 10 min (periodo padrao do app = hoje).
  PROCEDURE P_ATUALIZA_FOTO;

END CCS_PCK_ESTAT_SETOR;
/
