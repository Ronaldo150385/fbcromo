PROCEDURE      CCS_P_ATUAPONTA_ESTOQUE_ORD(PORG_IN_CODIGO      IN MEGA.PRO_ORDENS.ORG_IN_CODIGO%TYPE,
                                                        PFIL_IN_CODIGO      IN MEGA.PRO_ORDENS.FIL_IN_CODIGO%TYPE,
                                                        PORD_IN_CODIGO      IN MEGA.PRO_ORDENS.ORD_IN_CODIGO%TYPE,
                                                        PORD_SEQ_IN_CODIGO  IN MEGA.PRO_ORDENS.ORD_SEQ_IN_CODIGO%TYPE,
                                                        PPFL_IN_SEQOPERACAO IN MEGA.PRO_PROG_ORDEM.PLF_IN_SQOPERACAO%TYPE,
                                                        PQUANTIDADE         NUMBER,
                                                        PUSUARIO            NUMBER,
                                                        pOPD_IN_CODIGO      NUMBER ,
                                                        pAPO_IN_SEQUENCIA   NUMBER DEFAULT NULL,
                                                        pALM_IN_CODIGO      NUMBER DEFAULT NULL,
                                                        pLOC_IN_CODIGO      NUMBER DEFAULT NULL,
                                                        PCENTRO             NUMBER,
                                                        pCMAQ_TAB_IN_CODIGO   NUMBER,     
                                                        pCMAQ_PAD_IN_CODIGO   NUMBER,
                                                        pCMAQ_IN_CODIGO       NUMBER,
                                                        pSYS_GUID              VARCHAR2 DEFAULT NULL
                                                        ) Is

--OBJETIVO
--1: REALIZAR APONTAMENTO DE RECEBIMENTO DE ORDEM >> ENTRADA DE PRODUTO NO ESTOQUE
--05-03-2022
--ALEXANDRE CARVALHO


  Cursor C_Apt Is
    SELECT

    PQUANTIDADE   APT_RE_QUANTIDADE,
    0 APT_RE_QUANTIDADEREF,

    NVL(B.ORG_TAB_IN_CODIGO,53)  ORG_TAB_IN_CODIGO,
    NVL(B.ORG_PAD_IN_CODIGO,1)   ORG_PAD_IN_CODIGO,
    NVL(B.ORG_IN_CODIGO,10)      ORG_IN_CODIGO,
    NVL(B.ORG_TAU_ST_CODIGO,'G') ORG_TAU_ST_CODIGO,
    NVL(B.FIL_IN_CODIGO,11)      FIL_IN_CODIGO,
    B.ORD_TAB_IN_CODIGO,
    B.ORD_SEQ_IN_CODIGO,
    B.ORD_IN_CODIGO,
    B.PLF_IN_SQOPERACAO,
    B.TMP_CH_BXDEMANDA,
    B.CMAQ_IN_CODIGO,
    B.POD_RE_TEMPO_EXEC_PREV,
    C.PRO_TAB_IN_CODIGO,
    C.PRO_PAD_IN_CODIGO,
    C.PRO_IN_CODIGO,
    C.TPO_TAB_IN_CODIGO,
    C.TPO_PAD_IN_CODIGO,
    C.TPO_ST_CODIGO_TIPO,
    C.ORD_ST_SITUACAO,
    C.ORD_RE_QTDE_RECEBIDA,
    C.ORD_RE_QTDE_REFUGADA,
    D.PRO_BO_CONTROLADTENTRADA,
    D.PRO_BO_CONTROLAVALIDADE,
    D.PRO_BO_CONTROLALOTES,
    D.PRO_ST_CALCVALTPPER,
    D.PRO_RE_CALCVALQTDREF,

    'N' PRO_BO_CONTROLADTENTRADA_SUB,
    'N'  PRO_BO_CONTROLAVALIDADE_SUB,
    'N'     PRO_BO_CONTROLALOTES_SUB,
    'N'      PRO_ST_CALCVALTPPER_SUB,
    'N'     PRO_RE_CALCVALQTDREF_SUB,

    B.UNI_TAB_IN_CODIGO,
    B.UNI_PAD_IN_CODIGO,
    B.UNI_ST_UNIDADE,
    0 APT_LOTE_IN_CODIGO,
    0 PRO_IN_CODIGO_SEGUNDA,
    0 PRO_RE_SEGUNDA,
    B.MAQ_TAB_IN_CODIGO,
    B.MAQ_PAD_IN_CODIGO,
    B.MAQ_IN_CODIGO


    FROM
         MEGA.PRO_PROG_ORDEM  B,
         MEGA.PRO_ORDENS      C,
         MEGA.EST_PRODUTOS    D

    WHERE

          B.ORG_IN_CODIGO          = PORG_IN_CODIGO
      AND B.ORD_SEQ_IN_CODIGO      = PORD_SEQ_IN_CODIGO
      AND B.ORD_IN_CODIGO          = PORD_IN_CODIGO
      AND B.PLF_IN_SQOPERACAO      = PPFL_IN_SEQOPERACAO

      AND B.ORG_TAB_IN_CODIGO     = C.ORG_TAB_IN_CODIGO
      AND B.ORG_PAD_IN_CODIGO     = C.ORG_PAD_IN_CODIGO
      AND B.ORG_IN_CODIGO         = C.ORG_IN_CODIGO
      AND B.ORG_TAU_ST_CODIGO     = C.ORG_TAU_ST_CODIGO
      AND B.ORD_TAB_IN_CODIGO     = C.ORD_TAB_IN_CODIGO
      AND B.ORD_SEQ_IN_CODIGO     = C.ORD_SEQ_IN_CODIGO
      AND B.ORD_IN_CODIGO         = C.ORD_IN_CODIGO

      AND C.PRO_TAB_IN_CODIGO     = D.PRO_TAB_IN_CODIGO
      AND C.PRO_PAD_IN_CODIGO     = D.PRO_PAD_IN_CODIGO
      AND C.PRO_IN_CODIGO         = D.PRO_IN_CODIGO



    ORDER BY B.PLF_IN_SQOPERACAO;

  V_Apt        C_Apt%Rowtype;

  Cursor C_OrdLot Is
     SELECT ROWNUM LINHA,
            A.*,
            (A.ORL_RE_QTDLOTE - A.ORL_RE_QTDRECEBIDA - A.ORL_RE_QTDREFUGADA) AS ORL_RE_SALDO
     FROM MEGA.PRO_ORDEMLOTESUB A
     WHERE A.ORG_TAB_IN_CODIGO     = V_APT.ORG_TAB_IN_CODIGO
       AND A.ORG_PAD_IN_CODIGO     = V_APT.ORG_PAD_IN_CODIGO
       AND A.ORG_TAU_ST_CODIGO     = V_APT.ORG_TAU_ST_CODIGO
       AND A.ORG_IN_CODIGO         = V_APT.ORG_IN_CODIGO
       AND A.ORD_TAB_IN_CODIGO     = V_APT.ORD_TAB_IN_CODIGO
       AND A.ORD_SEQ_IN_CODIGO     = V_APT.ORD_SEQ_IN_CODIGO
       AND A.ORD_IN_CODIGO         = V_APT.ORD_IN_CODIGO
       AND A.ORL_ST_LOTEFABRICACAO = V_APT.APT_LOTE_IN_CODIGO
       AND ( A.ORL_RE_QTDLOTE     -
             A.ORL_RE_QTDRECEBIDA -
             A.ORL_RE_QTDREFUGADA ) > 0;
   --  ORDER BY TO_NUMBER(A.ORL_ST_SLOTEFABRICACAO);

  V_OrdLot                     C_OrdLot%Rowtype;

  v_osp_in_sequencia Number;


  vUSUARIO                     NUMBER:= PUSUARIO;


  v_perda                      Number;

  v_plf_in_sqoperacao          Number;
  v_ord_in_codigo              Number;
  v_apo_in_sequencia           Number;
  v_apo_re_qtde_base_bx        Number;

  v_apo_dt_inicioreal          Date;
  v_apo_dt_terminoreal         Date;
  v_apo_re_qtdereal            Number;
  v_apo_re_qtderef             Number;
  v_apo_re_setup               Number;
  v_apo_re_fila                Number;
  v_apo_re_movto               Number;
  v_apo_re_produtiva           Number;
  v_apo_re_improdutiva         Number;

  v_tempo_ini                  Number;
  v_tempo_fin                  Number;
  v_tempo_total                Number;

  v_mvt_in_lancam              Number;
  v_ord_st_situacao            Varchar2(2);
  v_dde_re_demanda             Number;
  v_dde_re_demanda_saldo       Number;
  v_ultoperacao                Number;
  v_int_in_sequencia           Number;

  v_acao_tab_in_codigo         Number;
  v_acao_pad_in_codigo         Number;
  v_acao_in_codigo             Number;
  v_apl_tab_in_codigo          Number;
  v_apl_pad_in_codigo          Number;
  v_apl_in_codigo              Number;
  v_tpm_tab_in_codigo          Number;
  v_tpm_pad_in_codigo          Number;
  v_tpm_in_codigo              Number;
  v_alm_tab_in_codigo          Number;
  v_alm_pad_in_codigo          Number;
  v_alm_in_codigo              Number;  --:=4;
  v_loc_in_codigo              Number;  --:=1;
  v_tmo_in_codigo              Number;

  v_ald_tab_in_codigo          MEGA.pro_tipoordens.ald_tab_in_codigo%Type;
  v_ald_pad_in_codigo          MEGA.pro_tipoordens.ald_pad_in_codigo%Type;
  v_ald_in_codigo              MEGA.pro_tipoordens.ald_in_codigo%Type;
  v_lod_in_codigo              MEGA.pro_tipoordens.lod_in_codigo%Type;
  v_nat_tab_in_codigod         MEGA.pro_tipoordens.nat_tab_in_codigod%Type;
  v_nat_pad_in_codigod         MEGA.pro_tipoordens.nat_pad_in_codigod%Type;
  v_nat_st_codigod             MEGA.pro_tipoordens.nat_st_codigod%Type;
  v_tpo_bo_transf_dem          MEGA.pro_tipoordens.tpo_bo_transf_dem%Type;

  v_qtdelote                   Number;
  v_qtderefugada               Number;
  v_qtdeapontada               Number;
  v_dataentrada                date;
  v_datavalidade               date;
  v_temlote                    Varchar2(1);
  v_controla_lote              MEGA.pro_ordemlotesub.orl_st_lotefabricacao%Type;

  v_acao_tab_in_codigo_dd      MEGA.glo_acao.acao_tab_in_codigo%Type;
  v_acao_pad_in_codigo_dd      MEGA.glo_acao.acao_pad_in_codigo%Type;
  v_acao_in_codigo_dd          MEGA.glo_acao.acao_in_codigo%Type;
  v_tpm_tab_in_codigo_dd       MEGA.est_tipomovto.tpm_tab_in_codigo%Type;
  v_tpm_pad_in_codigo_dd       MEGA.est_tipomovto.tpm_pad_in_codigo%Type;
  v_tpm_in_codigo_dd           MEGA.est_tipomovto.tpm_in_codigo%Type;
  v_apl_tab_in_codigo_dd       MEGA.trf_aplicacao.apl_tab_in_codigo%Type;
  v_apl_pad_in_codigo_dd       MEGA.trf_aplicacao.apl_pad_in_codigo%Type;
  v_apl_in_codigo_dd           MEGA.trf_aplicacao.apl_in_codigo%Type;
  v_mvt_in_lancam_dd           MEGA.est_movimento.mvt_in_lancam%Type;
  vcont                        Number;
  v_mvs_re_quantidade          Number;
  v_int_in_sequencia_dd        Number;
  v_emm_in_sequencia_dd        Number;


  vACAO_SUB                    NUMBER;
  vTPM_SUB                     NUMBER;
  vALM_SUB                     NUMBER;
  vLOC_SUB                     NUMBER;

  vQTDE_APT_REFUGO             NUMBER;

Begin

  begin
  v_emm_in_sequencia_dd := 0;
  end;

      Open C_Apt;
      Loop
        Fetch C_Apt Into V_Apt;
        Exit When C_Apt%Notfound;

        v_tempo_ini   := 0;
        v_tempo_fin   := 0;
        v_tempo_total := 0;
        v_ord_in_codigo     := V_apt.ord_in_codigo;
        v_plf_in_sqoperacao := V_apt.plf_in_sqoperacao;

        Update MEGA.pro_ordens
        Set ord_ch_travaprog    = 'S'
        Where org_tab_in_codigo = V_Apt.org_tab_in_codigo
          And org_pad_in_codigo = V_Apt.org_pad_in_codigo
          And org_in_codigo     = V_Apt.org_in_codigo
          And org_tau_st_codigo = V_Apt.org_tau_st_codigo
          And fil_in_codigo     = V_Apt.fil_in_codigo
          And ord_tab_in_codigo = V_Apt.ord_tab_in_codigo
          And ord_seq_in_codigo = V_Apt.ord_seq_in_codigo
          And ord_in_codigo     = V_Apt.ord_in_codigo;

        If V_Apt.Ord_St_Situacao = 'LB' Then
          Update MEGA.pro_ordens
          Set    ord_st_situacao = 'AB'
          Where org_tab_in_codigo = V_Apt.org_tab_in_codigo
            And org_pad_in_codigo = V_Apt.org_pad_in_codigo
            And org_in_codigo     = V_Apt.org_in_codigo
            And org_tau_st_codigo = V_Apt.org_tau_st_codigo
            And fil_in_codigo     = V_Apt.fil_in_codigo
            And ord_tab_in_codigo = V_Apt.ord_tab_in_codigo
            And ord_seq_in_codigo = V_Apt.ord_seq_in_codigo
            And ord_in_codigo     = V_Apt.ord_in_codigo;
        End if;


        Select Max(a.plf_in_sqoperacao)
        Into v_ultoperacao
        From MEGA.pro_prog_ordem a
        Where a.org_tab_in_codigo = V_Apt.org_tab_in_codigo
          And a.org_pad_in_codigo = V_Apt.org_pad_in_codigo
          And a.org_in_codigo     = V_Apt.org_in_codigo
          And a.org_tau_st_codigo = V_Apt.org_tau_st_codigo
          And a.fil_in_codigo     = V_Apt.fil_in_codigo
          And a.ord_tab_in_codigo = V_Apt.ord_tab_in_codigo
          And a.ord_seq_in_codigo = V_Apt.ord_seq_in_codigo
          And a.ord_in_codigo     = V_Apt.ord_in_codigo
          And a.tmp_ch_aponta     = 'S';

        v_int_in_sequencia := Null;

        If (v_plf_in_sqoperacao = v_ultoperacao) Then
           v_tmo_in_codigo := 10;
        Else
           v_tmo_in_codigo := Null;
        End If;

        IF pAPO_IN_SEQUENCIA IS NULL THEN

          -- VERIFICA SE TEVE APONTAMENTO DE REFUGO
          BEGIN
            SELECT NVL(SUM(REF.APTS_IN_QDTE),0) 
            INTO vQTDE_APT_REFUGO
            FROM MEGA.CCS_TB_APT_SUBPRODUTO REF 
            WHERE REF.APTS_ST_SYSGUID = pSYS_GUID
            AND NVL(REF.APTS_CH_REFUGO, 'N') = 'S';
          EXCEPTION WHEN NO_DATA_FOUND THEN
            vQTDE_APT_REFUGO:= 0;
          END;

          --IDENTIFICA O RECURSO E CENTRO DE TRABALHO DA OPERAÇÃO EM APONTAMENTO


            Select nvl(max(a.apo_in_sequencia),0) + 1
            Into v_apo_in_sequencia
            From MEGA.pro_apontaordem a;

            Insert Into MEGA.pro_apontaordem
              ( apo_in_sequencia    , org_tab_in_codigo      , org_pad_in_codigo   , org_in_codigo,
                org_tau_st_codigo   , fil_in_codigo          , ord_tab_in_codigo   , ord_seq_in_codigo,
                ord_in_codigo       , plf_in_sqoperacao      , col_in_codigo       , ati_tab_in_codigo,
                ati_pad_in_codigo   , ati_in_codigo          , apo_re_quantidade   , apo_dt_apontamento,
                maq_tab_in_codigo   , maq_pad_in_codigo      , maq_in_codigo       , fer_tab_in_codigo,
                fer_pad_in_codigo   , fer_in_codigo          , ggm_st_codigo       , gfe_st_codigo,
                fml_tab_in_codigo   , fml_pad_in_codigo      , fml_in_codigo       , apo_re_tempoinicial,
                apo_re_tempofinal   , apo_re_tempototal      , apo_st_documento    , usu_in_aponta,
                uni_tab_in_codigo   , uni_pad_in_codigo      , uni_st_unidade      , apo_re_quantidadesec,
                apo_bo_encerra      , apo_in_turno           , apo_in_nrpessoas    , tmo_in_codigo,
                apo_re_quantidaderef, apo_re_quantidadesecref, apo_re_quantidadeint, apo_re_quantidadesecint,
                apo_in_tabunidadesec, apo_in_padunidadesec   , apo_st_unidadesec   , alm_tab_in_codigo,
                alm_pad_in_codigo   , alm_in_codigop         , loc_in_codigop      , alm_in_codigob,
                loc_in_codigob      , apo_ch_proc            , usu_in_digita       , opd_tab_in_codigo,
                opd_pad_in_codigo   , opd_in_codigo          , CMAQ_TAB_IN_CODIGO  , CMAQ_PAD_IN_CODIGO,
                CMAQ_IN_CODIGO)
            Values
              ( v_apo_in_sequencia        , V_Apt.org_tab_in_codigo,V_Apt.org_pad_in_codigo  , V_Apt.org_in_codigo,
                V_Apt.org_tau_st_codigo   , V_Apt.fil_in_codigo    , V_Apt.ord_tab_in_codigo , V_Apt.ord_seq_in_codigo,
                v_ord_in_codigo           , v_plf_in_sqoperacao    , 1 , 204,
                1                         , 10, V_Apt.apt_re_quantidade , SYSDATE,
                207                       , 1                      , pcentro,                Null,
                Null                      , Null                   , Null                    , Null,
                Null                      , Null                   , Null                    , v_tempo_ini,
                v_tempo_fin               , v_tempo_total          , v_ord_in_codigo         , vUSUARIO,
                V_Apt.uni_tab_in_codigo   , V_Apt.uni_pad_in_codigo, V_Apt.uni_st_unidade    , Null,
                'N'                       , Null                   , Null                    , v_tmo_in_codigo,
                --V_Apt.apt_re_quantidaderef, Null                   , Null                    , Null,
                vQTDE_APT_REFUGO          , Null                   , Null                    , Null,
                Null                      , Null                   , Null                    , Null,
                Null                      , Null                   , Null                    , Null,
                Null                      , 'N'                    , vUSUARIO                , 228,
                1                         , pOPD_IN_CODIGO         , pCMAQ_TAB_IN_CODIGO,    pCMAQ_PAD_IN_CODIGO,
                pCMAQ_IN_CODIGO);

        ELSE
          v_apo_in_sequencia:= pAPO_IN_SEQUENCIA;
        END IF;

        IF vQTDE_APT_REFUGO > 0 THEN
          -- INSERINDO NA TABELA DE REFUGO
          FOR APTR IN (
              SELECT *
              FROM MEGA.CCS_TB_APT_SUBPRODUTO REF 
              WHERE REF.APTS_ST_SYSGUID = pSYS_GUID
              AND NVL(REF.APTS_CH_REFUGO, 'N') = 'S'
              AND NVL(REF.APTS_CH_APONTADO,'N') = 'N'
          ) LOOP
            -- INSERE APONTAMENTO NA TABELA DE OCORRENCIAS DO REFUGO
            INSERT INTO MEGA.PRO_APONTAREFUGO(APO_IN_SEQUENCIA,
                                              REF_TAB_IN_CODIGO,
                                              REF_PAD_IN_CODIGO,
                                              REF_IN_CODIGO,
                                              REF_RE_QUANTIDADE,
                                              REF_ST_OBSERVACAO)
                                              VALUES(
                                              v_apo_in_sequencia,
                                              137,1, APTR.REF_IN_CODIGO,
                                              APTR.APTS_IN_QDTE, NULL
                                              );
             UPDATE MEGA.CCS_TB_APT_SUBPRODUTO  R
             SET R.APTS_CH_APONTADO   = 'S',
                 R.APO_IN_SEQUENCIA   = v_apo_in_sequencia
             WHERE R.APTS_IN_CODIGO = APTR.APTS_IN_CODIGO;
         END LOOP;

         /*---------------------------------------------------------------------
           [2026-09-16 - RONALDO FAJAN] Total de refugo da ORDEM.
           Antes isso era feito so no fechamento da ultima operacao e por
           ATRIBUICAO (ord_re_qtde_refugada = refugo daquela operacao), com o
           acumulo comentado. Com o refugo liberado em todas as operacoes
           produtivas, o total da ordem passaria a valer o refugo da ultima
           operacao que apontou. Aqui ele e RECALCULADO a partir dos
           apontamentos, o que e idempotente: reexecutar nao duplica, e o
           estorno (que apaga o apontamento) se reflete sozinho.
         ---------------------------------------------------------------------*/
         Update MEGA.pro_ordens o
         Set    o.ord_re_qtde_refugada = (Select Nvl(Sum(apo.apo_re_quantidaderef),0)
                                            From MEGA.pro_apontaordem apo
                                           Where apo.org_tab_in_codigo = o.org_tab_in_codigo
                                             And apo.org_pad_in_codigo = o.org_pad_in_codigo
                                             And apo.org_in_codigo     = o.org_in_codigo
                                             And apo.org_tau_st_codigo = o.org_tau_st_codigo
                                             And apo.fil_in_codigo     = o.fil_in_codigo
                                             And apo.ord_tab_in_codigo = o.ord_tab_in_codigo
                                             And apo.ord_seq_in_codigo = o.ord_seq_in_codigo
                                             And apo.ord_in_codigo     = o.ord_in_codigo)
         Where  o.org_tab_in_codigo = V_Apt.org_tab_in_codigo
           And  o.org_pad_in_codigo = V_Apt.org_pad_in_codigo
           And  o.org_in_codigo     = V_Apt.org_in_codigo
           And  o.org_tau_st_codigo = V_Apt.org_tau_st_codigo
           And  o.fil_in_codigo     = V_Apt.fil_in_codigo
           And  o.ord_tab_in_codigo = V_Apt.ord_tab_in_codigo
           And  o.ord_seq_in_codigo = V_Apt.ord_seq_in_codigo
           And  o.ord_in_codigo     = V_Apt.ord_in_codigo;

        END IF;

        Select Min (apo.apo_dt_apontamento),
               Max(apo.apo_dt_apontamento),
               Sum(nvl(apo.apo_re_quantidade,0)),
               Sum(nvl(apo.apo_re_quantidaderef,0)),
               nvl(Sum(decode(ati.ati_ch_tipotempo     ,'S',apo.apo_re_tempototal,0)),0),
               nvl(Sum(decode(ati.ati_ch_tipotempo     ,'F',apo.apo_re_tempototal,0)),0),
               nvl(Sum(decode(ati.ati_ch_tipotempo     ,'M',apo.apo_re_tempototal,0)),0),
               nvl(Sum(decode(ati.ati_ch_tipotempo||ati.ati_ch_produtiva,'EP',apo.apo_re_tempototal,0)),0),
               nvl(Sum(decode(ati.ati_ch_tipotempo||ati.ati_ch_produtiva,'EI',apo.apo_re_tempototal,0)),0)
        Into v_apo_dt_inicioreal,
             v_apo_dt_terminoreal,
             v_apo_re_qtdereal,
             v_apo_re_qtderef,
             v_apo_re_setup,
             v_apo_re_fila,
             v_apo_re_movto,
             v_apo_re_produtiva,
             v_apo_re_improdutiva
        From MEGA.pro_apontaordem apo,
             MEGA.pro_atividade ati
        Where apo.org_tab_in_codigo = V_Apt.org_tab_in_codigo
          And apo.org_pad_in_codigo = V_Apt.org_pad_in_codigo
          And apo.org_in_codigo     = V_Apt.org_in_codigo
          And apo.org_tau_st_codigo = V_Apt.org_tau_st_codigo
          And apo.fil_in_codigo     = V_Apt.fil_in_codigo
          And apo.ord_tab_in_codigo = V_Apt.ord_tab_in_codigo
          And apo.ord_seq_in_codigo = V_Apt.ord_seq_in_codigo
          And apo.ord_in_codigo     = V_Apt.ord_in_codigo
          And apo.plf_in_sqoperacao = V_Apt.plf_in_sqoperacao
          And ati.ati_tab_in_codigo = apo.ati_tab_in_codigo
          And ati.ati_pad_in_codigo = apo.ati_pad_in_codigo
          And ati.ati_in_codigo     = apo.ati_in_codigo;

        update MEGA.pro_prog_ordem a
        set a.pod_dt_inicioreal      = v_apo_dt_inicioreal,
            a.pod_dt_terminoreal     = v_apo_dt_terminoreal,
            a.pod_re_qtdereal        = v_apo_re_qtdereal,
            a.pod_re_tempo_setu_real = v_apo_re_setup,
            a.pod_re_tempo_eXec_real = v_apo_re_produtiva,
            a.pod_re_tempo_fila_real = v_apo_re_fila,
            a.pod_re_tempo_mov_real  = v_apo_re_movto

            --,a.pod_st_situacao        = decode(a.pod_re_qtdenecessaria,v_apo_re_qtdereal + v_apo_re_qtderef,'EN','AB')
        Where a.org_tab_in_codigo = V_Apt.org_tab_in_codigo
          And a.org_pad_in_codigo = V_Apt.org_pad_in_codigo
          And a.org_in_codigo     = V_Apt.org_in_codigo
          And a.org_tau_st_codigo = V_Apt.org_tau_st_codigo
          And a.fil_in_codigo     = V_Apt.fil_in_codigo
          And a.ord_tab_in_codigo = V_Apt.ord_tab_in_codigo
          And a.ord_seq_in_codigo = V_Apt.ord_seq_in_codigo
          And a.ord_in_codigo     = V_Apt.ord_in_codigo
          And a.plf_in_sqoperacao = V_Apt.plf_in_sqoperacao
          And a.tmp_ch_aponta     = 'S';


        /*----------------------------------------------------------------------
          [2026-09-16 - RONALDO FAJAN] Refugo por operacao.
          Abater o refugo da quantidade NECESSARIA das operacoes seguintes so faz
          sentido onde a operacao NAO controla saldo: ali o saldo e calculado como
          (necessaria - real), entao e essa subtracao que faz a operacao seguinte
          receber apenas o produzido (regra 2).
          Onde OPR_BO_CONTROLASALDO = 'S' o saldo vem de CCS_F_SALDO_ORD_OP_APO,
          que ja entrega apenas o POD_RE_QTDEREAL da operacao anterior - a
          subtracao aqui nao mudava o saldo, so reescrevia o plano original,
          sem rastro e sem volta no estorno. Com o refugo liberado em todas as
          operacoes produtivas isso passaria a corroer o plano a cada apontamento.
        ----------------------------------------------------------------------*/
        Update MEGA.pro_prog_ordem a
        Set a.pod_re_qtdenecessaria = a.pod_re_qtdenecessaria - v_apo_re_qtderef
        Where a.org_tab_in_codigo = V_Apt.org_tab_in_codigo
          And a.org_pad_in_codigo = V_Apt.org_pad_in_codigo
          And a.org_in_codigo     = V_Apt.org_in_codigo
          And a.org_tau_st_codigo = V_Apt.org_tau_st_codigo
          And a.fil_in_codigo     = V_Apt.fil_in_codigo
          And a.ord_tab_in_codigo = V_Apt.ord_tab_in_codigo
          And a.ord_seq_in_codigo = V_Apt.ord_seq_in_codigo
          And a.ord_in_codigo     = V_Apt.ord_in_codigo
          And a.plf_in_sqoperacao > V_Apt.plf_in_sqoperacao
          And Exists (Select 1
                        From MEGA.pro_operacoescmpesp oc
                       Where oc.opr_tab_in_codigo = a.opr_tab_in_codigo
                         And oc.opr_pad_in_codigo = a.opr_pad_in_codigo
                         And oc.opr_in_codigo     = a.opr_in_codigo
                         And Nvl(oc.opr_bo_controlasaldo,'N') = 'N');


        If v_plf_in_sqoperacao = v_ultoperacao Then

           v_mvt_in_lancam := MEGA.CCS_f_retornalancam( V_Apt.Org_In_Codigo);

           Select MEGA.s_movtomanuf.Nextval
           Into v_int_in_sequencia
           From dual;


           Update MEGA.pro_ordens
           Set ord_re_qtde_recebida    = ord_re_qtde_recebida    + nvl(V_Apt.apt_re_quantidade,0) + Nvl(V_Apt.Pro_Re_Segunda,0),
               --[2026-09-16 - RONALDO FAJAN] ord_re_qtde_refugada saiu daqui: passou a ser
               --recalculado por soma dos apontamentos, logo apos o loop de refugo, para
               --valer em qualquer operacao e nao so no fechamento da ultima.
               ord_re_qtde_interditada = ord_re_qtde_interditada + 0
           Where org_tab_in_codigo = v_apt.org_tab_in_codigo
             And org_pad_in_codigo = v_apt.org_pad_in_codigo
             And org_in_codigo     = v_apt.org_in_codigo
             And org_tau_st_codigo = v_apt.org_tau_st_codigo
             And fil_in_codigo     = v_apt.fil_in_codigo
             And ord_tab_in_codigo = v_apt.ord_tab_in_codigo
             And ord_seq_in_codigo = v_apt.ord_seq_in_codigo
             And ord_in_codigo     = v_apt.ord_in_codigo;


           If V_Apt.apt_re_quantidade > 0 Then
              Begin
                MEGA.man_pck_ordem.p_movimentaordem(v_apt.org_pad_in_codigo,
                                                     v_apt.org_in_codigo,
                                                     v_apt.fil_in_codigo,
                                                     v_apt.ord_seq_in_codigo,
                                                     v_apt.ord_in_codigo,
                                                     v_apt.pro_pad_in_codigo,
                                                     V_Apt.apt_re_quantidade,
                                                     Null,
                                                     Null,
                                                     Null,
                                                     Null,
                                                     1,
                                                     v_mvt_in_lancam,
                                                     10,
                                                     TRUNC(SYSDATE),
                                                     TRUNC(SYSDATE),
                                                     0,
                                                     Null,
                                                     Null,
                                                     v_apo_in_sequencia,
                                                     v_int_in_sequencia,
                                                     v_int_in_sequencia );
              End;



               Select a.acao_tab_in_codigo, a.acao_pad_in_codigo, a.acao_in_codigo,
                      a.apl_tab_in_codigo , a.apl_pad_in_codigo , a.apl_in_codigo,
                      a.tpm_tab_in_codigo , a.tpm_pad_in_codigo , a.tpm_in_codigo
               Into   v_acao_tab_in_codigo, v_acao_pad_in_codigo, v_acao_in_codigo,
                      v_apl_tab_in_codigo , v_apl_pad_in_codigo , v_apl_in_codigo,
                      v_tpm_tab_in_codigo , v_tpm_pad_in_codigo , v_tpm_in_codigo
               From MEGA.pro_tipomovto a
               Where a.tmo_in_codigo = 10;

              /* Begin
                 Select a.alm_tab_in_codigo, a.alm_pad_in_codigo, a.alm_in_codigo, a.loc_in_codigo
                 Into v_alm_tab_in_codigo, v_alm_pad_in_codigo, v_alm_in_codigo, v_loc_in_codigo
                 From MEGA.est_produtolocaliza a
                 Where a.org_tab_in_codigo = v_apt.org_tab_in_codigo
                   And a.org_pad_in_codigo = v_apt.org_pad_in_codigo
                   And a.org_in_codigo     = v_apt.org_in_codigo
                   And a.org_tau_st_codigo = v_apt.org_tau_st_codigo
                   And a.fil_in_codigo     = v_apt.fil_in_codigo
                   And a.pro_tab_in_codigo = v_apt.pro_tab_in_codigo
                   And a.pro_pad_in_codigo = v_apt.pro_pad_in_codigo
                   And a.pro_in_codigo     = v_apt.pro_in_codigo
                   And a.prl_in_prioridade = 1;
               Exception
               When no_data_found Then
                 Raise_application_error(-20000, 'O item: ' || v_apt.pro_in_codigo || ' está sem almoxarifado definido para a Filial: ' || v_apt.fil_in_codigo );
               End;*/

               -- CAPTURANDO ALMOXARIFADO DO CENTRO DE TRABALHO - ALEX 23/01/2023
               BEGIN
                 SELECT 105, 1, NVL(M.MAQ_IN_ENTRADA_AMX,v_alm_in_codigo), NVL(M.MAQ_IN_ENTRADA_LOC,v_loc_in_codigo)
                 INTO v_alm_tab_in_codigo, v_alm_pad_in_codigo, v_alm_in_codigo, v_loc_in_codigo
                 FROM PRO_MAQUINACMPESP M
                 WHERE M.MAQ_TAB_IN_CODIGO = V_APT.MAQ_TAB_IN_CODIGO
                 AND M.MAQ_PAD_IN_CODIGO = V_APT.MAQ_PAD_IN_CODIGO
                 AND M.MAQ_IN_CODIGO = V_APT.MAQ_IN_CODIGO;
               EXCEPTION WHEN OTHERS THEN
                 v_alm_tab_in_codigo:= 105;
                 v_alm_pad_in_codigo:= 1;
                 v_alm_in_codigo:= NULL ;-- 4;
                 v_loc_in_codigo := NULL; --1 ;
                 ---- @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@22222


               END;

                -- VERIFICA SE O PRODUTO TEM ALMOXARIFADO VINCULADO PARA FAZER AS MOVIMENTAÇÕES
                BEGIN
                  SELECT 105, 1, NVL(E.ALM_IN_CODIGO_ED, v_alm_in_codigo), NVL(E.LOC_IN_CODIGO_ED, v_loc_in_codigo)
                  INTO  v_alm_tab_in_codigo, v_alm_pad_in_codigo, v_alm_in_codigo, v_loc_in_codigo
                  FROM EST_PRODUTOSCMPESP E
                  WHERE E.PRO_TAB_IN_CODIGO = V_APT.Pro_Tab_In_Codigo
                    AND E.PRO_PAD_IN_CODIGO = V_APT.Pro_Pad_In_Codigo
                    AND E.PRO_IN_CODIGO     = V_APT.Pro_In_Codigo;
                EXCEPTION WHEN OTHERS THEN
                  NULL; -- FAZ NADA, VARIAVEIS DE ALMOXARIFADO JA ESTAO ALIMENTADAS NA CONSULTA DO CENTRO DE TRABALHO ACIMA
                END;


                -- ALEX 15/03/2025, VERIRICA SE VEIO AMX/LOC POR PARAMETRO E CONIDERA ELE
               IF pALM_IN_CODIGO IS NOT NULL
                  AND pLOC_IN_CODIGO IS NOT NULL THEN
                  v_alm_tab_in_codigo:= 105;
                  v_alm_pad_in_codigo:= 1;
                  v_alm_in_codigo:= pALM_IN_CODIGO;
                  v_loc_in_codigo:= pLOC_IN_CODIGO;
               END IF;

               IF v_loc_in_codigo IS NULL THEN
                 RAISE_APPLICATION_ERROR(-20000, 'O almoxarifado/localização de entrada para o centro de trabalho ' || V_APT.MAQ_IN_CODIGO || ' não está configurado!' );
               END IF;

               --RAISE_APPLICATION_ERROR(-20000, 'AMX ' || v_alm_in_codigo || ' LOC' || v_loc_in_codigo );

               MEGA.adm_pck_movimentoestoque.inicializa;
               MEGA.adm_pck_movimentoestoque.addmov(MEGA.adm_pck_movimentoestoque.vtabmovestoque);
               vcont := MEGA.adm_pck_movimentoestoque.vtabmovestoque.last;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).org_tab_in_codigo    := V_Apt.org_tab_in_codigo;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).org_pad_in_codigo    := V_Apt.org_pad_in_codigo;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).org_in_codigo        := V_Apt.org_in_codigo;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).org_tau_st_codigo    := V_Apt.org_tau_st_codigo;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).ser_tab_in_codigo    := 102;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).ser_in_sequencia     := 1;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_in_lancam        := v_mvt_in_lancam;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).fil_in_codigo        := V_Apt.fil_in_codigo;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).acao_tab_in_codigo   := v_acao_tab_in_codigo;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).acao_pad_in_codigo   := v_acao_pad_in_codigo;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).acao_in_codigo       := v_acao_in_codigo;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).acaom_in_sequencia   := Null;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_ch_origem        := 'P';
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_st_entrsaida     := 'ED';
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).tpm_tab_in_codigo    := v_tpm_tab_in_codigo;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).tpm_pad_in_codigo    := v_tpm_pad_in_codigo;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).tpm_in_codigo        := v_tpm_in_codigo;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_st_numdoc        := v_apt.ord_in_codigo;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_dt_documento     := to_date(to_char(TRUNC(SYSDATE)),'dd/mm/yy');
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_dt_movimento     := to_date(to_char(TRUNC(SYSDATE)),'dd/mm/yy');
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).usu_in_inclusao      := vUSUARIO;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_dt_inclusao      := to_date(to_char(TRUNC(SYSDATE)),'dd/mm/yy');
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).usu_in_altera        := vUSUARIO;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_dt_altera        := to_date(to_char(TRUNC(SYSDATE)),'dd/mm/yy');
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_in_vinculo       := 0;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).pro_tab_in_codigo    := V_Apt.pro_tab_in_codigo;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).pro_pad_in_codigo    := V_Apt.pro_pad_in_codigo;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).pro_in_codigo        := V_Apt.pro_in_codigo;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).apl_tab_in_codigo    := v_apl_tab_in_codigo;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).apl_pad_in_codigo    := v_apl_pad_in_codigo;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).apl_in_codigo        := v_apl_in_codigo;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_re_quantidade    := V_Apt.apt_re_quantidade;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_re_aquisicao     := 0;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_re_vlunitario    := 0;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).cus_tab_in_codigo    := Null;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).cus_pad_in_codigo    := Null;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).cus_ide_st_codigo    := Null;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).cus_in_reduzido      := Null;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).proj_tab_in_codigo   := Null;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).proj_pad_in_codigo   := Null;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).proj_ide_st_codigo   := Null;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).proj_in_reduzido     := Null;
               MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvs_in_reserva       := 0;

              /* Update MEGA.pro_ordens a
               Set a.ord_st_situacao ='EN',
               A.ORD_DT_ENCERRAMENTO_REAL = SYSDATE
               Where org_tab_in_codigo = v_apt.org_tab_in_codigo
                 And org_pad_in_codigo = v_apt.org_pad_in_codigo
                 And org_in_codigo     = v_apt.org_in_codigo
                 And org_tau_st_codigo = v_apt.org_tau_st_codigo
                 And fil_in_codigo     = v_apt.fil_in_codigo
                 And ord_tab_in_codigo = v_apt.ord_tab_in_codigo
                 And ord_seq_in_codigo = v_apt.ord_seq_in_codigo
                 And ord_in_codigo     = v_apt.ord_in_codigo
                 AND a.ord_st_situacao <> 'EN'
                 And ( a.ord_re_qtde_recebida +
                       a.ord_re_qtde_refugada ) >= a.ord_re_qtde_ordem;*/


               v_qtdeapontada := V_Apt.apt_re_quantidade;
               v_qtderefugada := nvl(vQTDE_APT_REFUGO,0); --V_Apt.apt_re_quantidaderef;



               if v_apt.pro_bo_controlalotes = 'N' then
                  v_controla_lote := '*';
                  v_temlote       := 'N';
                 Else
                  v_controla_lote := PORD_IN_CODIGO;
                  v_temlote       := 'S';
                  RAISE_APPLICATION_ERROR(-20000, 'O produto está marcado para controlar lote, esse apontamento não está parametrizado para movimetar com lote');
               end if;

               Open C_OrdLot;
               Loop
                 Fetch C_OrdLot Into V_OrdLot;
                 Exit When C_OrdLot%Notfound;
                 Exit When v_qtdeapontada = 0;

                    v_qtdelote     := v_qtdeapontada;
                    v_qtdeapontada := 0;

                 Begin
                   Update MEGA.pro_ordemlotesub a
                   Set a.orl_re_qtdrecebida = a.orl_re_qtdrecebida + v_qtdelote,
                       a.orl_re_qtdrefugada = a.orl_re_qtdrefugada + v_qtderefugada

                   Where a.org_tab_in_codigo      = V_OrdLot.org_tab_in_codigo
                     And a.org_pad_in_codigo      = V_OrdLot.org_pad_in_codigo
                     And a.org_tau_st_codigo      = V_OrdLot.org_tau_st_codigo
                     And a.org_in_codigo          = V_OrdLot.org_in_codigo
                     And a.ord_tab_in_codigo      = V_OrdLot.ord_tab_in_codigo
                     And a.ord_seq_in_codigo      = V_OrdLot.ord_seq_in_codigo
                     And a.ord_in_codigo          = V_OrdLot.ord_in_codigo;
                 --    And a.orl_st_lotefabricacao  = V_OrdLot.orl_st_lotefabricacao
                 --    And a.orl_st_slotefabricacao = V_OrdLot.orl_st_slotefabricacao;
                 End;

                 v_dataentrada := To_Date('01/01/2000','dd/mm/yyyy');
                 if V_Apt.pro_bo_controladtentrada = 'S' then
                    v_dataentrada := trunc(sysdate);
                 end if;

                 v_datavalidade := To_Date('01/01/2000','dd/mm/yyyy');
                 if V_Apt.pro_bo_controlavalidade = 'S' then
                    select case V_Apt.Pro_St_Calcvaltpper
                             when 'D' Then Trunc(sysdate + V_Apt.pro_re_calcvalqtdref)
                             when 'M' Then Trunc(Add_Months(sysdate,V_Apt.pro_re_calcvalqtdref))
                             when 'A' Then Trunc(Add_Months(sysdate,12 * V_Apt.pro_re_calcvalqtdref))
                           end
                    into v_datavalidade
                    from dual;
                 end if;

                 if v_apt.pro_bo_controlalotes = 'N' then
                    v_controla_lote := '*';
                 Else
                    v_controla_lote := PORD_IN_CODIGO;
                 end if;

                BEGIN
                 MEGA.adm_pck_movimentoestoque.addlotesmov(MEGA.adm_pck_movimentoestoque.vtablotes);
                 vcont := MEGA.adm_pck_movimentoestoque.vtablotes.last;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_tab_in_codigo  := V_Apt.org_tab_in_codigo;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_pad_in_codigo  := V_Apt.org_pad_in_codigo;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_in_codigo      := V_Apt.org_in_codigo;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_tau_st_codigo  := V_Apt.org_tau_st_codigo;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).ser_tab_in_codigo  := 102;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).ser_in_sequencia   := 1;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvt_in_lancam      := v_mvt_in_lancam;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).fil_in_codigo      := V_Apt.fil_in_codigo;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_st_loteforne   := v_controla_lote;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvt_dt_movimento   := to_date(to_char(TRUNC(SYSDATE)),'dd/mm/yy');
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvt_dt_validade    := to_date(to_char(v_datavalidade),'dd/mm/yy');
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).pro_tab_in_codigo  := V_Apt.pro_tab_in_codigo;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).pro_pad_in_codigo  := V_Apt.pro_pad_in_codigo;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).pro_in_codigo      := V_Apt.pro_in_codigo;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).alm_tab_in_codigo  := v_alm_tab_in_codigo;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).alm_pad_in_codigo  := v_alm_pad_in_codigo;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).alm_in_codigo      := v_alm_in_codigo;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).loc_in_codigo      := v_loc_in_codigo;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_re_quantidade  := v_qtdelote;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).nat_tab_in_codigo  := 143;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).nat_pad_in_codigo  := 1;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).nat_st_codigo      := 'DP';
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_dt_entrada     := to_date(to_char(v_dataentrada),'dd/mm/yy');
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_st_referencia  := V_OrdLot.Orl_St_Referencia;
                 MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_in_reserva     := 0;
                 END;
                 v_temlote := 'S';
               End Loop;
               Close C_OrdLot;

               --Se não houver registro de lote
               If v_temlote = 'N' Then

                  v_dataentrada := To_Date('01/01/2000','dd/mm/yyyy');
                  if V_Apt.pro_bo_controladtentrada = 'S' then
                     v_dataentrada := trunc(sysdate);
                  end if;

                  v_datavalidade := To_Date('01/01/2000','dd/mm/yyyy');
                  if V_Apt.pro_bo_controlavalidade = 'S' then
                     select case V_Apt.Pro_St_Calcvaltpper
                              when 'D' Then Trunc(sysdate + V_Apt.pro_re_calcvalqtdref)
                              when 'M' Then Trunc(Add_Months(sysdate,V_Apt.pro_re_calcvalqtdref))
                              when 'A' Then Trunc(Add_Months(sysdate,12 * V_Apt.pro_re_calcvalqtdref))
                            end
                     into v_datavalidade
                     from dual;
                  end if;


                  MEGA.adm_pck_movimentoestoque.addlotesmov(MEGA.adm_pck_movimentoestoque.vtablotes);
                  vcont := MEGA.adm_pck_movimentoestoque.vtablotes.last;
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_tab_in_codigo  := V_Apt.org_tab_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_pad_in_codigo  := V_Apt.org_pad_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_in_codigo      := V_Apt.org_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_tau_st_codigo  := V_Apt.org_tau_st_codigo;
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).ser_tab_in_codigo  := 102;
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).ser_in_sequencia   := 1;
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvt_in_lancam      := v_mvt_in_lancam;
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).fil_in_codigo      := V_Apt.fil_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_st_loteforne   := v_controla_lote;
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvt_dt_movimento   := to_date(to_char(TRUNC(SYSDATE)),'dd/mm/yy');
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvt_dt_validade    := to_date(to_char(v_datavalidade),'dd/mm/yy');
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).pro_tab_in_codigo  := V_Apt.pro_tab_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).pro_pad_in_codigo  := V_Apt.pro_pad_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).pro_in_codigo      := V_Apt.pro_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).alm_tab_in_codigo  := v_alm_tab_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).alm_pad_in_codigo  := v_alm_pad_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).alm_in_codigo      := v_alm_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).loc_in_codigo      := v_loc_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_re_quantidade  := v_qtdeapontada;
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).nat_tab_in_codigo  := 143;
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).nat_pad_in_codigo  := 1;
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).nat_st_codigo      := 'DP';
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_dt_entrada     := to_date(to_char(v_dataentrada),'dd/mm/yy');
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_st_referencia  := '*';
                  MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_in_reserva     := 0;

               End If;

            /*   RAISE_APPLICATION_ERROR(-20000,
               v_alm_tab_in_codigo || '-' ||
               v_alm_pad_in_codigo || '-' ||
               v_alm_in_codigo     || '-' ||
               v_loc_in_codigo
               );*/
               MEGA.adm_pck_movimentoestoque.atualizamovestq('I');

               Begin
                 Update MEGA.est_valorizaprodutos
                 Set vpro_dt_movto       = TRUNC(SYSDATE),
                     vpro_ch_estatistica = 'S',
                     vpro_in_metodocmd   = 'S',
                     vpro_in_metodocmm   = 'S',
                     vpro_in_metodopep   = 'S',
                     vpro_in_metodouep   = 'S',
                     vpro_in_metodopme   = 'N',
                     org_in_codigo       = V_Apt.org_in_codigo
                 Where pro_tab_in_codigo = V_Apt.pro_tab_in_codigo
                   And pro_pad_in_codigo = V_Apt.pro_pad_in_codigo
                   And pro_in_codigo     = V_Apt.pro_in_codigo
                   And org_tab_in_codigo = V_Apt.org_tab_in_codigo
                   And org_pad_in_codigo = V_Apt.org_pad_in_codigo
                   And fil_in_codigo     = V_Apt.fil_in_codigo
                   And org_tau_st_codigo = V_Apt.org_tau_st_codigo;
                 If Sql%Notfound Then
                   Insert Into MEGA.est_valorizaprodutos
                    ( pro_tab_in_codigo, pro_pad_in_codigo, pro_in_codigo    , org_in_codigo    ,
                      org_tab_in_codigo, org_pad_in_codigo, fil_in_codigo    , org_tau_st_codigo,
                      vpro_in_metodocmd, vpro_in_metodocmm, vpro_in_metodopep, vpro_in_metodouep,
                      vpro_in_metodopme, vpro_dt_movto    , vpro_ch_estatistica )
                   Values
                    ( V_Apt.pro_tab_in_codigo, V_Apt.pro_pad_in_codigo , V_Apt.pro_in_codigo, V_Apt.org_in_codigo,
                      V_Apt.org_tab_in_codigo, V_Apt.org_pad_in_codigo , V_Apt.fil_in_codigo, V_Apt.org_tau_st_codigo,
                      'S'                    , 'S'                     , 'S'                , 'S',
                      'N'                    , TRUNC(SYSDATE), 'S' );
                 End If;
               End;


               -- TRATA MOVIMENTAÇÃO SEGUNDA QUALIDADE
               If V_Apt.Pro_Re_Segunda > 0 Then
                  RAISE_APPLICATION_ERROR(-20000, 'APONTAMENTO DE SEGUNDA QUALIDADE NAO ESTÁ CONFIGURADO');
                  v_mvt_in_lancam := MEGA.CCS_f_retornalancam(V_Apt.Org_In_Codigo);

                  MEGA.adm_pck_movimentoestoque.inicializa;
                  MEGA.adm_pck_movimentoestoque.addmov(MEGA.adm_pck_movimentoestoque.vtabmovestoque);
                  vcont := MEGA.adm_pck_movimentoestoque.vtabmovestoque.last;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).org_tab_in_codigo    := V_Apt.org_tab_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).org_pad_in_codigo    := V_Apt.org_pad_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).org_in_codigo        := V_Apt.org_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).org_tau_st_codigo    := V_Apt.org_tau_st_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).ser_tab_in_codigo    := 102;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).ser_in_sequencia     := 1;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_in_lancam        := v_mvt_in_lancam;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).fil_in_codigo        := V_Apt.fil_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).acao_tab_in_codigo   := v_acao_tab_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).acao_pad_in_codigo   := v_acao_pad_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).acao_in_codigo       := 933;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).acaom_in_sequencia   := Null;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_ch_origem        := 'P';
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_st_entrsaida     := 'ED';
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).tpm_tab_in_codigo    := v_tpm_tab_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).tpm_pad_in_codigo    := v_tpm_pad_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).tpm_in_codigo        := 933;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_st_numdoc        := v_apt.ord_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_dt_documento     := to_date(to_char(TRUNC(SYSDATE)),'dd/mm/yy');
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_dt_movimento     := to_date(to_char(TRUNC(SYSDATE)),'dd/mm/yy');
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).usu_in_inclusao      := vUSUARIO;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_dt_inclusao      := to_date(to_char(TRUNC(SYSDATE)),'dd/mm/yy');
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).usu_in_altera        := vUSUARIO;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_dt_altera        := to_date(to_char(TRUNC(SYSDATE)),'dd/mm/yy');
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_in_vinculo       := 0;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).pro_tab_in_codigo    := V_Apt.pro_tab_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).pro_pad_in_codigo    := V_Apt.pro_pad_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).pro_in_codigo        := V_Apt.Pro_In_Codigo_Segunda;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).apl_tab_in_codigo    := v_apl_tab_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).apl_pad_in_codigo    := v_apl_pad_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).apl_in_codigo        := v_apl_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_re_quantidade    := V_Apt.Pro_Re_Segunda;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_re_aquisicao     := 0;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_re_vlunitario    := 0;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).cus_tab_in_codigo    := Null;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).cus_pad_in_codigo    := Null;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).cus_ide_st_codigo    := Null;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).cus_in_reduzido      := Null;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).proj_tab_in_codigo   := Null;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).proj_pad_in_codigo   := Null;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).proj_ide_st_codigo   := Null;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).proj_in_reduzido     := Null;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvs_in_reserva       := 0;

                  v_qtdeapontada := V_Apt.Pro_Re_Segunda;
                  v_qtderefugada := 0;

                  v_temlote := 'N';

                  Open C_OrdLot;
                  Loop
                    Fetch C_OrdLot Into V_OrdLot;
                    Exit When C_OrdLot%Notfound;
                    Exit When v_qtdeapontada = 0;

                    If v_qtdeapontada > V_OrdLot.orl_re_saldo Then
                       v_qtdelote := V_OrdLot.orl_re_saldo;
                       v_qtdeapontada := v_qtdeapontada - V_OrdLot.orl_re_saldo;
                    Else
                       v_qtdelote     := v_qtdeapontada;
                       v_qtdeapontada := 0;
                    End If;

                    Begin
                      Update MEGA.pro_ordemlotesub a
                      Set a.orl_re_qtdrecebida = a.orl_re_qtdrecebida + v_qtdelote,
                          a.orl_re_qtdrefugada = v_qtderefugada

                      Where a.org_tab_in_codigo      = V_OrdLot.org_tab_in_codigo
                        And a.org_pad_in_codigo      = V_OrdLot.org_pad_in_codigo
                        And a.org_tau_st_codigo      = V_OrdLot.org_tau_st_codigo
                        And a.org_in_codigo          = V_OrdLot.org_in_codigo
                        And a.ord_tab_in_codigo      = V_OrdLot.ord_tab_in_codigo
                        And a.ord_seq_in_codigo      = V_OrdLot.ord_seq_in_codigo
                        And a.ord_in_codigo          = V_OrdLot.ord_in_codigo;
                       -- And a.orl_st_lotefabricacao  = V_OrdLot.orl_st_lotefabricacao
                       -- And a.orl_st_slotefabricacao = V_OrdLot.orl_st_slotefabricacao;
                    End;

                    v_dataentrada := To_Date('01/01/2000','dd/mm/yyyy');
                    if V_Apt.Pro_Bo_Controladtentrada_Sub = 'S' then
                       v_dataentrada := trunc(sysdate);
                    end if;

                    v_datavalidade := To_Date('01/01/2000','dd/mm/yyyy');
                    if V_Apt.Pro_Bo_Controlavalidade_Sub = 'S' then
                       select case V_Apt.Pro_St_Calcvaltpper_Sub
                                when 'D' Then Trunc(sysdate + V_Apt.Pro_Re_Calcvalqtdref_Sub)
                                when 'M' Then Trunc(Add_Months(sysdate,V_Apt.Pro_Re_Calcvalqtdref_Sub))
                                when 'A' Then Trunc(Add_Months(sysdate,12 * V_Apt.Pro_Re_Calcvalqtdref_Sub))
                              end
                       into v_datavalidade
                       from dual;
                    end if;


                    if v_apt.pro_bo_controlalotes_sub = 'N' then
                       v_controla_lote := '*';
                    Else
                       v_controla_lote := V_OrdLot.orl_st_lotefabricacao;
                    end if;

                    MEGA.adm_pck_movimentoestoque.addlotesmov(MEGA.adm_pck_movimentoestoque.vtablotes);
                    vcont := MEGA.adm_pck_movimentoestoque.vtablotes.last;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_tab_in_codigo  := V_Apt.org_tab_in_codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_pad_in_codigo  := V_Apt.org_pad_in_codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_in_codigo      := V_Apt.org_in_codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_tau_st_codigo  := V_Apt.org_tau_st_codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).ser_tab_in_codigo  := 102;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).ser_in_sequencia   := 1;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvt_in_lancam      := v_mvt_in_lancam;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).fil_in_codigo      := V_Apt.fil_in_codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_st_loteforne   := v_controla_lote;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvt_dt_movimento   := to_date(to_char(TRUNC(SYSDATE)),'dd/mm/yy');
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvt_dt_validade    := to_date(to_char(v_datavalidade),'dd/mm/yy');
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).pro_tab_in_codigo  := V_Apt.pro_tab_in_codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).pro_pad_in_codigo  := V_Apt.pro_pad_in_codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).pro_in_codigo      := V_Apt.Pro_In_Codigo_Segunda;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).alm_tab_in_codigo  := v_alm_tab_in_codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).alm_pad_in_codigo  := v_alm_pad_in_codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).alm_in_codigo      := v_alm_in_codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).loc_in_codigo      := v_loc_in_codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_re_quantidade  := v_qtdelote;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).nat_tab_in_codigo  := 143;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).nat_pad_in_codigo  := 1;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).nat_st_codigo      := 'DP';
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_dt_entrada     := to_date(to_char(v_dataentrada),'dd/mm/yy');
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_st_referencia  := V_OrdLot.Orl_St_Referencia;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_in_reserva     := 0;

                    v_temlote := 'S';
                  End Loop;
                  Close C_OrdLot;

                  If v_temlote = 'N' Then
                     v_dataentrada := To_Date('01/01/2000','dd/mm/yyyy');
                     if V_Apt.Pro_Bo_Controladtentrada_Sub = 'S' then
                        v_dataentrada := trunc(sysdate);
                     end if;

                     v_datavalidade := To_Date('01/01/2000','dd/mm/yyyy');
                     if V_Apt.Pro_Bo_Controlavalidade_Sub = 'S' then
                        select case V_Apt.Pro_St_Calcvaltpper_Sub
                                 when 'D' Then Trunc(sysdate + V_Apt.Pro_Re_Calcvalqtdref_Sub)
                                 when 'M' Then Trunc(Add_Months(sysdate,V_Apt.Pro_Re_Calcvalqtdref_Sub))
                                 when 'A' Then Trunc(Add_Months(sysdate,12 * V_Apt.Pro_Re_Calcvalqtdref_Sub))
                               end
                        into v_datavalidade
                        from dual;
                     end if;


                     MEGA.adm_pck_movimentoestoque.addlotesmov(MEGA.adm_pck_movimentoestoque.vtablotes);
                     vcont := MEGA.adm_pck_movimentoestoque.vtablotes.last;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_tab_in_codigo  := V_Apt.org_tab_in_codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_pad_in_codigo  := V_Apt.org_pad_in_codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_in_codigo      := V_Apt.org_in_codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_tau_st_codigo  := V_Apt.org_tau_st_codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).ser_tab_in_codigo  := 102;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).ser_in_sequencia   := 1;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvt_in_lancam      := v_mvt_in_lancam;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).fil_in_codigo      := V_Apt.fil_in_codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_st_loteforne   := '*';
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvt_dt_movimento   := to_date(to_char(TRUNC(SYSDATE)),'dd/mm/yy');
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvt_dt_validade    := to_date(to_char(v_datavalidade),'dd/mm/yy');
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).pro_tab_in_codigo  := V_Apt.pro_tab_in_codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).pro_pad_in_codigo  := V_Apt.pro_pad_in_codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).pro_in_codigo      := V_Apt.Pro_In_Codigo_Segunda;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).alm_tab_in_codigo  := v_alm_tab_in_codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).alm_pad_in_codigo  := v_alm_pad_in_codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).alm_in_codigo      := v_alm_in_codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).loc_in_codigo      := v_loc_in_codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_re_quantidade  := v_qtdeapontada;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).nat_tab_in_codigo  := 143;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).nat_pad_in_codigo  := 1;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).nat_st_codigo      := 'DP';
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_dt_entrada     := to_date(to_char(v_dataentrada),'dd/mm/yy');
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_st_referencia  := '*';
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_in_reserva     := 0;
                  End If;

                  MEGA.adm_pck_movimentoestoque.atualizamovestq('I');

                  Begin
                    Update MEGA.est_valorizaprodutos
                    Set vpro_dt_movto       = TRUNC(SYSDATE),
                        vpro_ch_estatistica = 'S',
                        vpro_in_metodocmd   = 'S',
                        vpro_in_metodocmm   = 'S',
                        vpro_in_metodopep   = 'S',
                        vpro_in_metodouep   = 'S',
                        vpro_in_metodopme   = 'N',
                        org_in_codigo       = V_Apt.org_in_codigo
                    Where pro_tab_in_codigo = V_Apt.pro_tab_in_codigo
                      And pro_pad_in_codigo = V_Apt.pro_pad_in_codigo
                      And pro_in_codigo     = V_Apt.Pro_In_Codigo_Segunda
                      And org_tab_in_codigo = V_Apt.org_tab_in_codigo
                      And org_pad_in_codigo = V_Apt.org_pad_in_codigo
                      And fil_in_codigo     = V_Apt.fil_in_codigo
                      And org_tau_st_codigo = V_Apt.org_tau_st_codigo;
                    If Sql%Notfound Then
                      Insert Into MEGA.est_valorizaprodutos
                       ( pro_tab_in_codigo, pro_pad_in_codigo, pro_in_codigo    , org_in_codigo    ,
                         org_tab_in_codigo, org_pad_in_codigo, fil_in_codigo    , org_tau_st_codigo,
                         vpro_in_metodocmd, vpro_in_metodocmm, vpro_in_metodopep, vpro_in_metodouep,
                         vpro_in_metodopme, vpro_dt_movto    , vpro_ch_estatistica )
                      Values
                       ( V_Apt.pro_tab_in_codigo, V_Apt.pro_pad_in_codigo , V_Apt.Pro_In_Codigo_Segunda, V_Apt.org_in_codigo,
                         V_Apt.org_tab_in_codigo, V_Apt.org_pad_in_codigo , V_Apt.fil_in_codigo,         V_Apt.org_tau_st_codigo,
                         'S'                    , 'S'                     , 'S'                ,         'S',
                         'N'                    , TRUNC(SYSDATE), 'S' );
                    End If;
                  End;


               Select Max(osp_in_sequencia)+1
               Into v_osp_in_sequencia
               From MEGA.pro_ordemsubprod;

               insert into MEGA.pro_ordemsubprod
               ( int_in_sequencia,  apo_in_sequencia,  osp_in_sequencia,      org_tab_in_codigo,
                 org_pad_in_codigo, org_in_codigo,     org_tau_st_codigo,     ord_tab_in_codigo,
                 ord_seq_in_codigo, ord_in_codigo,     pro_tab_in_codigo,     pro_pad_in_codigo,
                 pro_in_codigo,     cps_in_codigo,     tpm_tab_in_codigo,     tpm_pad_in_codigo,
                 tpm_in_codigo,     alm_tab_in_codigo, alm_pad_in_codigo,     alm_in_codigo,
                 loc_in_codigo,     mvl_st_loteforne,  mvt_dt_movimento,      mvt_dt_validade,
                 mvl_st_referencia, osp_re_qtde,       osp_ch_partcalcdde,    ser_tab_in_codigo,
                 ser_in_sequencia,  mvt_in_lancam,     nat_tab_in_codigo,     nat_pad_in_codigo,
                 nat_st_codigo,     osp_re_qtdesec,    osp_tab_in_unidadesec, osp_pad_in_unidadesec,
                 osp_st_unidadesec )

               Values
               ( Null,                        v_apo_in_sequencia,   v_osp_in_sequencia,       V_Apt.Org_Tab_In_Codigo,
                 V_Apt.Org_Pad_In_Codigo,     V_Apt.Org_In_Codigo,  V_Apt.Org_Tau_St_Codigo,  V_Apt.Ord_Tab_In_Codigo,
                 V_Apt.Ord_Seq_In_Codigo,     V_Apt.Ord_In_Codigo,  V_Apt.Pro_Tab_In_Codigo,  V_Apt.Pro_Pad_In_Codigo,
                 V_Apt.Pro_In_Codigo_Segunda, Null,                 121,                      1,
                 933,                         v_alm_tab_in_codigo,  v_alm_pad_in_codigo,      v_alm_in_codigo,
                 v_loc_in_codigo,             Null,                 TRUNC(SYSDATE), Null,
                 Null,                        V_Apt.Pro_Re_Segunda, 'S',                      102,
                 1,                           v_mvt_in_lancam,      143,                      1,
                 'DP',                        0,                    Null,                     Null,
                 Null );

               End If;
               -- *************************************************************

                 -- TRATA MOVIMENTAÇÃO SUBPRODUTO

               /*[2026-09-16 - RONALDO FAJAN] Filtro pelo GUID DA TRANSACAO CORRENTE.
                 Antes este laco olhava so ORDEM + OPERACAO, sem GUID, enquanto o bloco
                 que CONSOME o refugo (linha ~339) filtra por APTS_ST_SYSGUID. A assimetria
                 fazia um apontamento correto quebrar por pendencia ALHEIA:
                   - pendencia de uma tentativa anterior abandonada travava a ordem
                     (caso 92014: recusou 162 pecas por um lancamento de 100 em aberto);
                   - e, com dois operadores na mesma ordem/operacao, quem confirmasse
                     primeiro levava o erro pela linha ainda pendente do outro.
                 Com o GUID, cada apontamento so se importa com o proprio refugo. */
               FOR SUB IN (SELECT *FROM CCS_TB_APT_SUBPRODUTO E
                 WHERE E.ORD_IN_CODIGO = PORD_IN_CODIGO
                 AND E.PLF_IN_SQOPERACAO = PPFL_IN_SEQOPERACAO
                 AND E.APTS_ST_SYSGUID = pSYS_GUID
                 AND NVL(E.APTS_CH_APONTADO,'N') = 'N'
                 AND E.APO_IN_SEQUENCIA IS NULL
                 )  LOOP
                 /*[2026-09-16 - RONALDO FAJAN] Mensagem reescrita.
                   A anterior era 'APONTAMENTO DE SUBPRODUTO NAO ESTA CONFIGURADO', que
                   nao dizia ao operador o que fazer nem mencionava refugo. Este RAISE e a
                   PRIMEIRA linha do laco (todo o tratamento abaixo dele e inalcancavel),
                   entao basta UMA linha pendente em CCS_TB_APT_SUBPRODUTO para a ordem
                   inteira parar de aceitar apontamento - com ou sem refugo novo.
                   Caso real: a ordem 92014 recusou 162 pecas por causa de um lancamento
                   de 100 aberto na mesma operacao. */
                 RAISE_APPLICATION_ERROR(-20000,
                   'EXISTE REFUGO PENDENTE NESTA OPERACAO: ' || SUB.APTS_IN_QDTE ||
                   ' un (motivo ' || SUB.REF_IN_CODIGO || ', lancamento ' || SUB.APTS_IN_CODIGO ||
                   '). Conclua o apontamento desse refugo ou remova o lancamento antes de apontar.');
                 IF NVL(SUB.APTS_CH_REFUGO,'N') = 'N' THEN
                    vACAO_SUB  := 485;
                    vTPM_SUB   := 770;
                    vALM_SUB   := v_alm_in_codigo;
                    vLOC_SUB   := v_loc_in_codigo;
                 ELSE -- ALMOXARIFADO E LANÇAMENTOS DE REPROVA/REFUGO
                    vACAO_SUB  := 464;
                    vTPM_SUB   := 17;
                    vALM_SUB   := 12;
                    vLOC_SUB   := 1;
                 END IF;

                  v_mvt_in_lancam := MEGA.CCS_f_retornalancam(V_Apt.Org_In_Codigo);

                  MEGA.adm_pck_movimentoestoque.inicializa;
                  MEGA.adm_pck_movimentoestoque.addmov(MEGA.adm_pck_movimentoestoque.vtabmovestoque);
                  vcont := MEGA.adm_pck_movimentoestoque.vtabmovestoque.last;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).org_tab_in_codigo    := V_Apt.org_tab_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).org_pad_in_codigo    := V_Apt.org_pad_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).org_in_codigo        := V_Apt.org_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).org_tau_st_codigo    := V_Apt.org_tau_st_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).ser_tab_in_codigo    := 102;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).ser_in_sequencia     := 1;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_in_lancam        := v_mvt_in_lancam;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).fil_in_codigo        := V_Apt.fil_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).acao_tab_in_codigo   := v_acao_tab_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).acao_pad_in_codigo   := v_acao_pad_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).acao_in_codigo       := vACAO_SUB;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).acaom_in_sequencia   := Null;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_ch_origem        := 'P';
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_st_entrsaida     := 'ED';
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).tpm_tab_in_codigo    := v_tpm_tab_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).tpm_pad_in_codigo    := v_tpm_pad_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).tpm_in_codigo        := vTPM_SUB;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_st_numdoc        := v_apt.ord_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_dt_documento     := to_date(to_char(TRUNC(SYSDATE)),'dd/mm/yy');
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_dt_movimento     := to_date(to_char(TRUNC(SYSDATE)),'dd/mm/yy');
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).usu_in_inclusao      := vUSUARIO;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_dt_inclusao      := to_date(to_char(TRUNC(SYSDATE)),'dd/mm/yy');
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).usu_in_altera        := vUSUARIO;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_dt_altera        := to_date(to_char(TRUNC(SYSDATE)),'dd/mm/yy');
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_in_vinculo       := 0;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).pro_tab_in_codigo    := SUB.pro_tab_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).pro_pad_in_codigo    := SUB.pro_pad_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).pro_in_codigo        := SUB.Pro_In_Codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).apl_tab_in_codigo    := v_apl_tab_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).apl_pad_in_codigo    := v_apl_pad_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).apl_in_codigo        := v_apl_in_codigo;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_re_quantidade    := SUB.APTS_IN_QDTE;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_re_aquisicao     := 0;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvt_re_vlunitario    := 0;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).cus_tab_in_codigo    := Null;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).cus_pad_in_codigo    := Null;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).cus_ide_st_codigo    := Null;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).cus_in_reduzido      := Null;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).proj_tab_in_codigo   := Null;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).proj_pad_in_codigo   := Null;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).proj_ide_st_codigo   := Null;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).proj_in_reduzido     := Null;
                  MEGA.adm_pck_movimentoestoque.vtabmovestoque(vcont).mvs_in_reserva       := 0;

                  v_qtdeapontada := SUB.APTS_IN_QDTE;
                  v_qtderefugada := 0;

                  v_temlote := 'N';

                  Open C_OrdLot;
                  Loop
                    Fetch C_OrdLot Into V_OrdLot;
                    Exit When C_OrdLot%Notfound;
                    Exit When v_qtdeapontada = 0;

                    If v_qtdeapontada > V_OrdLot.orl_re_saldo Then
                       v_qtdelote := V_OrdLot.orl_re_saldo;
                       v_qtdeapontada := v_qtdeapontada - V_OrdLot.orl_re_saldo;
                    Else
                       v_qtdelote     := v_qtdeapontada;
                       v_qtdeapontada := 0;
                    End If;

                    Begin
                      Update MEGA.pro_ordemlotesub a
                      Set a.orl_re_qtdrecebida = a.orl_re_qtdrecebida + v_qtdelote,
                          a.orl_re_qtdrefugada = v_qtderefugada

                      Where a.org_tab_in_codigo      = V_OrdLot.org_tab_in_codigo
                        And a.org_pad_in_codigo      = V_OrdLot.org_pad_in_codigo
                        And a.org_tau_st_codigo      = V_OrdLot.org_tau_st_codigo
                        And a.org_in_codigo          = V_OrdLot.org_in_codigo
                        And a.ord_tab_in_codigo      = V_OrdLot.ord_tab_in_codigo
                        And a.ord_seq_in_codigo      = V_OrdLot.ord_seq_in_codigo
                        And a.ord_in_codigo          = V_OrdLot.ord_in_codigo;
                     --   And a.orl_st_lotefabricacao  = V_OrdLot.orl_st_lotefabricacao
                    --    And a.orl_st_slotefabricacao = V_OrdLot.orl_st_slotefabricacao;
                    End;

                    v_dataentrada := To_Date('01/01/2000','dd/mm/yyyy');
                    if V_Apt.Pro_Bo_Controladtentrada_Sub = 'S' then
                       v_dataentrada := trunc(sysdate);
                    end if;

                    v_datavalidade := To_Date('01/01/2000','dd/mm/yyyy');
                    if V_Apt.Pro_Bo_Controlavalidade_Sub = 'S' then
                       select case V_Apt.Pro_St_Calcvaltpper_Sub
                                when 'D' Then Trunc(sysdate + V_Apt.Pro_Re_Calcvalqtdref_Sub)
                                when 'M' Then Trunc(Add_Months(sysdate,V_Apt.Pro_Re_Calcvalqtdref_Sub))
                                when 'A' Then Trunc(Add_Months(sysdate,12 * V_Apt.Pro_Re_Calcvalqtdref_Sub))
                              end
                       into v_datavalidade
                       from dual;
                    end if;


                    if v_apt.pro_bo_controlalotes_sub = 'N' then
                       v_controla_lote := '*';
                    Else
                       v_controla_lote := V_OrdLot.orl_st_lotefabricacao;
                       v_temlote := 'S';
                    end if;

                    MEGA.adm_pck_movimentoestoque.addlotesmov(MEGA.adm_pck_movimentoestoque.vtablotes);
                    vcont := MEGA.adm_pck_movimentoestoque.vtablotes.last;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_tab_in_codigo  := V_Apt.org_tab_in_codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_pad_in_codigo  := V_Apt.org_pad_in_codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_in_codigo      := V_Apt.org_in_codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_tau_st_codigo  := V_Apt.org_tau_st_codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).ser_tab_in_codigo  := 102;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).ser_in_sequencia   := 1;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvt_in_lancam      := v_mvt_in_lancam;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).fil_in_codigo      := V_Apt.fil_in_codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_st_loteforne   := v_controla_lote;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvt_dt_movimento   := to_date(to_char(TRUNC(SYSDATE)),'dd/mm/yy');
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvt_dt_validade    := to_date(to_char(v_datavalidade),'dd/mm/yy');
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).pro_tab_in_codigo  := SUB.pro_tab_in_codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).pro_pad_in_codigo  := SUB.pro_pad_in_codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).pro_in_codigo      := SUB.Pro_In_Codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).alm_tab_in_codigo  := v_alm_tab_in_codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).alm_pad_in_codigo  := v_alm_pad_in_codigo;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).alm_in_codigo      := vALM_SUB;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).loc_in_codigo      := vLOC_SUB;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_re_quantidade  := v_qtdelote;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).nat_tab_in_codigo  := 143;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).nat_pad_in_codigo  := 1;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).nat_st_codigo      := 'DP';
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_dt_entrada     := to_date(to_char(v_dataentrada),'dd/mm/yy');
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_st_referencia  := V_OrdLot.Orl_St_Referencia;
                    MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_in_reserva     := 0;

                    v_temlote := 'S';
                  End Loop;
                  Close C_OrdLot;

                  If v_temlote = 'N' Then
                     v_dataentrada := To_Date('01/01/2000','dd/mm/yyyy');
                     if V_Apt.Pro_Bo_Controladtentrada_Sub = 'S' then
                        v_dataentrada := trunc(sysdate);
                     end if;

                     v_datavalidade := To_Date('01/01/2000','dd/mm/yyyy');
                     if V_Apt.Pro_Bo_Controlavalidade_Sub = 'S' then
                        select case V_Apt.Pro_St_Calcvaltpper_Sub
                                 when 'D' Then Trunc(sysdate + V_Apt.Pro_Re_Calcvalqtdref_Sub)
                                 when 'M' Then Trunc(Add_Months(sysdate,V_Apt.Pro_Re_Calcvalqtdref_Sub))
                                 when 'A' Then Trunc(Add_Months(sysdate,12 * V_Apt.Pro_Re_Calcvalqtdref_Sub))
                               end
                        into v_datavalidade
                        from dual;
                     end if;


                     MEGA.adm_pck_movimentoestoque.addlotesmov(MEGA.adm_pck_movimentoestoque.vtablotes);
                     vcont := MEGA.adm_pck_movimentoestoque.vtablotes.last;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_tab_in_codigo  := V_Apt.org_tab_in_codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_pad_in_codigo  := V_Apt.org_pad_in_codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_in_codigo      := V_Apt.org_in_codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).org_tau_st_codigo  := V_Apt.org_tau_st_codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).ser_tab_in_codigo  := 102;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).ser_in_sequencia   := 1;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvt_in_lancam      := v_mvt_in_lancam;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).fil_in_codigo      := V_Apt.fil_in_codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_st_loteforne   := '*';
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvt_dt_movimento   := to_date(to_char(TRUNC(SYSDATE)),'dd/mm/yy');
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvt_dt_validade    := to_date(to_char(v_datavalidade),'dd/mm/yy');
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).pro_tab_in_codigo  := SUB.pro_tab_in_codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).pro_pad_in_codigo  := SUB.pro_pad_in_codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).pro_in_codigo      := SUB.Pro_In_Codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).alm_tab_in_codigo  := v_alm_tab_in_codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).alm_pad_in_codigo  := v_alm_pad_in_codigo;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).alm_in_codigo      := vALM_SUB;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).loc_in_codigo      := vLOC_SUB;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_re_quantidade  := v_qtdeapontada;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).nat_tab_in_codigo  := 143;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).nat_pad_in_codigo  := 1;
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).nat_st_codigo      := 'DP';
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_dt_entrada     := to_date(to_char(v_dataentrada),'dd/mm/yy');
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_st_referencia  := '*';
                     MEGA.adm_pck_movimentoestoque.vtablotes(vcont).mvl_in_reserva     := 0;
                  End If;

                  MEGA.adm_pck_movimentoestoque.atualizamovestq('I');

                  Begin
                    Update MEGA.est_valorizaprodutos
                    Set vpro_dt_movto       = TRUNC(SYSDATE),
                        vpro_ch_estatistica = 'S',
                        vpro_in_metodocmd   = 'S',
                        vpro_in_metodocmm   = 'S',
                        vpro_in_metodopep   = 'S',
                        vpro_in_metodouep   = 'S',
                        vpro_in_metodopme   = 'N',
                        org_in_codigo       = V_Apt.org_in_codigo
                    Where pro_tab_in_codigo = SUB.pro_tab_in_codigo
                      And pro_pad_in_codigo = SUB.pro_pad_in_codigo
                      And pro_in_codigo     = SUB.Pro_In_Codigo
                      And org_tab_in_codigo = V_Apt.org_tab_in_codigo
                      And org_pad_in_codigo = V_Apt.org_pad_in_codigo
                      And fil_in_codigo     = V_Apt.fil_in_codigo
                      And org_tau_st_codigo = V_Apt.org_tau_st_codigo;
                    If Sql%Notfound Then
                      Insert Into MEGA.est_valorizaprodutos
                       ( pro_tab_in_codigo, pro_pad_in_codigo, pro_in_codigo    , org_in_codigo    ,
                         org_tab_in_codigo, org_pad_in_codigo, fil_in_codigo    , org_tau_st_codigo,
                         vpro_in_metodocmd, vpro_in_metodocmm, vpro_in_metodopep, vpro_in_metodouep,
                         vpro_in_metodopme, vpro_dt_movto    , vpro_ch_estatistica )
                      Values
                       ( SUB.pro_tab_in_codigo, SUB.pro_pad_in_codigo , SUB.Pro_In_Codigo, V_Apt.org_in_codigo,
                         V_Apt.org_tab_in_codigo, V_Apt.org_pad_in_codigo , V_Apt.fil_in_codigo,         V_Apt.org_tau_st_codigo,
                         'S'                    , 'S'                     , 'S'                ,         'S',
                         'N'                    , TRUNC(SYSDATE), 'S' );
                    End If;
                  End;


               Select Max(osp_in_sequencia)+1
               Into v_osp_in_sequencia
               From MEGA.pro_ordemsubprod;

               insert into MEGA.pro_ordemsubprod
               ( int_in_sequencia,  apo_in_sequencia,  osp_in_sequencia,      org_tab_in_codigo,
                 org_pad_in_codigo, org_in_codigo,     org_tau_st_codigo,     ord_tab_in_codigo,
                 ord_seq_in_codigo, ord_in_codigo,     pro_tab_in_codigo,     pro_pad_in_codigo,
                 pro_in_codigo,     cps_in_codigo,     tpm_tab_in_codigo,     tpm_pad_in_codigo,
                 tpm_in_codigo,     alm_tab_in_codigo, alm_pad_in_codigo,     alm_in_codigo,
                 loc_in_codigo,     mvl_st_loteforne,  mvt_dt_movimento,      mvt_dt_validade,
                 mvl_st_referencia, osp_re_qtde,       osp_ch_partcalcdde,    ser_tab_in_codigo,
                 ser_in_sequencia,  mvt_in_lancam,     nat_tab_in_codigo,     nat_pad_in_codigo,
                 nat_st_codigo,     osp_re_qtdesec,    osp_tab_in_unidadesec, osp_pad_in_unidadesec,
                 osp_st_unidadesec )

               Values
               ( Null,                        v_apo_in_sequencia,   v_osp_in_sequencia,       V_Apt.Org_Tab_In_Codigo,
                 V_Apt.Org_Pad_In_Codigo,     V_Apt.Org_In_Codigo,  V_Apt.Org_Tau_St_Codigo,  V_Apt.Ord_Tab_In_Codigo,
                 V_Apt.Ord_Seq_In_Codigo,     V_Apt.Ord_In_Codigo,  SUB.Pro_Tab_In_Codigo,    SUB.Pro_Pad_In_Codigo,
                 SUB.Pro_In_Codigo            , Null,                 121,                      1,
                 vTPM_SUB,                    v_alm_tab_in_codigo,  v_alm_pad_in_codigo,      vALM_SUB,
                 vLOC_SUB,                    Null,                 TRUNC(SYSDATE), Null,
                 Null,                        SUB.APTS_IN_QDTE      , 'S',                      102,
                 1,                           v_mvt_in_lancam,      143,                      1,
                 'DP',                        0,                    Null,                     Null,
                 Null );

                 UPDATE CCS_TB_APT_SUBPRODUTO E
                 SET E.APO_IN_SEQUENCIA = v_apo_in_sequencia
                    ,E.APTS_CH_APONTADO = 'S'
                 WHERE E.APTS_IN_CODIGO = SUB.APTS_IN_CODIGO;

               End LOOP;
               -- *************************************************************

           END IF;

           Begin
             MEGA.man_pck_ordem.p_verificaencordem(V_Apt.org_pad_in_codigo,
                                                   V_Apt.org_in_codigo,
                                                   V_Apt.Ord_Seq_In_Codigo,
                                                   v_apt.ord_in_codigo,
                                                   V_Apt.Pro_Pad_In_Codigo,
                                                   V_Apt.apt_re_quantidade);
           End;

        End If;



        --****************************************************************************************************--
        --PROCESSO DE BAIXA DE DEMANDA POR OPERAÇÃO
        --Incluído condição para realizar baixa de demandas apenas na última operação da ordem
        If (v_plf_in_sqoperacao = v_ultoperacao) Then



             --Executa processo de interface MEGA x WIS >> Baixa de Demandas do tipo Kanban
             --Este processo necessita ser executado antes da baixa da demanda
             -------------------------------------------------------------------------------------------------------
             v_apo_re_qtde_base_bx := Nvl(V_Apt.Apt_Re_Quantidade,0) 
             --+ Nvl(V_Apt.Apt_Re_Quantidaderef,0) 
             + nvl(vQTDE_APT_REFUGO,0)
             + Nvl(V_Apt.Pro_Re_Segunda,0);




             Select a.ord_st_situacao
             Into v_ord_st_situacao
             From MEGA.pro_ordens a
             Where a.org_tab_in_codigo = V_apt.org_tab_in_codigo
               And a.org_pad_in_codigo = V_apt.org_pad_in_codigo
               And a.org_in_codigo     = V_apt.org_in_codigo
               And a.org_tau_st_codigo = V_apt.org_tau_st_codigo
               And a.fil_in_codigo     = V_apt.fil_in_codigo
               And a.ord_tab_in_codigo = V_apt.ord_tab_in_codigo
               And a.ord_seq_in_codigo = V_apt.ord_seq_in_codigo
               And a.ord_in_codigo     = V_apt.ord_in_codigo;


             Select a.acao_tab_in_codigo, a.acao_pad_in_codigo, a.acao_in_codigo,
                    a.tpm_tab_in_codigo,  a.tpm_pad_in_codigo,  a.tpm_in_codigo,
                    a.apl_tab_in_codigo,  a.apl_pad_in_codigo,  a.apl_in_codigo,
                    a.tmo_in_codigo
             Into v_acao_tab_in_codigo_dd, v_acao_pad_in_codigo_dd, v_acao_in_codigo_dd,
                  v_tpm_tab_in_codigo_dd,  v_tpm_pad_in_codigo_dd,  v_tpm_in_codigo_dd,
                  v_apl_tab_in_codigo_dd,  v_apl_pad_in_codigo_dd,  v_apl_in_codigo_dd,
                  v_tmo_in_codigo
             From MEGA.pro_tipomovto a
             Where a.pai_tmo_in_codigo = 10
               And a.tmo_ch_tpdoc      = 'D'
               And a.tmo_ch_tpmovord   = 'SD';

             Select a.ald_tab_in_codigo , a.ald_pad_in_codigo , a.ald_in_codigo , a.lod_in_codigo,
                    a.nat_tab_in_codigod, a.nat_pad_in_codigod, a.nat_st_codigod, a.tpo_bo_transf_dem
             Into v_ald_tab_in_codigo , v_ald_pad_in_codigo , v_ald_in_codigo , v_lod_in_codigo,
                  v_nat_tab_in_codigod, v_nat_pad_in_codigod, v_nat_st_codigod, v_tpo_bo_transf_dem
             From MEGA.pro_tipoordens a
             Where a.tpo_tab_in_codigo  = V_apt.tpo_tab_in_codigo
               And a.tpo_pad_in_codigo  = V_apt.tpo_pad_in_codigo
               And a.tpo_st_codigo_tipo = V_apt.tpo_st_codigo_tipo;

             --Atualiza tipo de movimento no apontamento caso esteja nulo
             Begin
               Update MEGA.pro_apontaordem apo
               Set    apo.tmo_in_codigo    = 10
               Where  apo.apo_in_sequencia = v_apo_in_sequencia
                 and  nvl(apo.tmo_in_codigo,0) = 0;
             End;



        End if;
        --****************************************************************************************************--

        MEGA.man_pck_crp.p_sincrinizaapontordem(V_Apt.org_pad_in_codigo,
                                                 V_Apt.org_in_codigo,
                                                 V_Apt.Ord_Seq_In_Codigo,
                                                 v_ord_in_codigo,
                                                 v_ord_in_codigo,
                                                 V_Apt.fil_in_codigo);

        -- apenas aqui nao troca para nvl(vQTDE_APT_REFUGO,0) pois nao e pra movimentae estoque
        If (V_Apt.apt_re_quantidaderef Is Not Null) And (V_apt.apt_re_quantidaderef <> 0) Then

           If v_plf_in_sqoperacao = v_ultoperacao Then
                 Begin
                   Select a.tmo_in_codigo
                   Into v_tmo_in_codigo
                   From MEGA.pro_tipomovto a
                   Where a.pai_tmo_in_codigo = 10
                     And a.tmo_ch_tpdoc      = 'O'
                     And a.tmo_ch_tpmovord   = 'RF';
                   Select MEGA.s_movtomanuf.Nextval
                   Into v_int_in_sequencia
                   From dual;
                   MEGA.man_pck_ordem.p_movimentaordem(V_Apt.org_pad_in_codigo,
                                                        V_Apt.org_in_codigo,
                                                        V_Apt.fil_in_codigo,
                                                        V_Apt.ord_seq_in_codigo,
                                                        V_Apt.ord_in_codigo,
                                                        V_Apt.pro_pad_in_codigo,
                                                        V_Apt.apt_re_quantidaderef,
                                                        0,
                                                        1,
                                                        Null,
                                                        Null,
                                                        1,
                                                        Null,
                                                        v_tmo_in_codigo,
                                                        TRUNC(SYSDATE),
                                                        TRUNC(SYSDATE),
                                                        0,
                                                        Null,
                                                        Null,
                                                        v_apo_in_sequencia,
                                                        v_int_in_sequencia,
                                                        v_int_in_sequencia );
                 End;
           End If;
        End If;




      MEGA.P_PROCESSOPENDENTEAPONTAMENTO(pApo_In_Sequencia  => v_apo_in_sequencia,
                                         pOrg_In_Codigo     => V_Apt.ORG_IN_CODIGO,
                                         pFil_In_Codigo     => V_Apt.FIL_IN_CODIGO,
                                         pOrd_Seq_In_Codigo => V_Apt.ORD_SEQ_IN_CODIGO,
                                         pOrd_In_Codigo     => V_Apt.ORD_IN_CODIGO) ;

      End Loop;

      Close C_Apt;


  BEGIN
   UPDATE MEGA.GLO_TABSEQUENCIA A
   SET    A.TSEQ_IN_SEQUENCIA = (SELECT MAX(T.APO_IN_SEQUENCIA)
                                 FROM   MEGA.PRO_APONTAORDEM T)
   WHERE  A.TAB_IN_CODIGO = 226;
  END;

--  COMMIT;

END;