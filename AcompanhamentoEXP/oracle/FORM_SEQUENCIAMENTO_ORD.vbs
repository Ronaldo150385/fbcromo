Dim iSummaryItens
Dim vFORM
Dim vOptions
Dim vORG_IN_CODIGO
Dim vFIL_IN_CODIGO
Dim Cl_Temp


Sub OnFormCreate
    '//Descomente o código abaixo para implementar utilizando as propriedades do form
    with FORM_SEQUENCIAMENTO_ORD

         vORG_IN_CODIGO = DMMega.Organizacao
         vFIL_IN_CODIGO = DMMega.Filial

         Mn_Seq_Individual.OnClick           = Addressof Mn_Seq_Individual_OnClick
         Mn_Seq_Geral.OnClick                = Addressof Mn_Seq_Geral_OnClick
         Mn_Rel_Individual.OnClick           = Addressof Mn_Rel_Individual_OnClick
         Mn_Rel_Geral.OnClick                = Addressof Mn_Rel_Geral_OnClick

         Bt_Filtrar.OnAfterClick             = Addressof Bt_Filtrar_OnClick
         Bt_Atualizar_Ordenacao.OnAfterClick = Addressof Bt_Atualizar_Ordenacao_OnAfterClick
         Bt_ALterar_CT.OnAfterClick          = Addressof Bt_Alterar_CT_OnAfterCLick
         Bt_Rel_Ordem.OnAfterClick           = Addressof Bt_Rel_Ordem_OnAfterClick
         Bt_Consulta_DDE.OnAfterClick        = Addressof Bt_Consulta_DDE_OnAfterClick

         '//Marcar / Desmarcar Todos os Registros
         CK_MARCAR_DESMARCAR.OnAfterClick   = Addressof CK_MARCAR_DESMARCAR_OAC

         Cl_Centros.OnAfterScroll     = Addressof Cl_Centros_OnAfterScroll
         Gd_Centros.OnDblClick        = Addressof Gd_Centros_OnDblCLick


         Gd_Centros.ModuloAtual       = "GLOBAL"
         Gd_Centros.KeyField          = "ID"
         '//Gd_Centros.ShowGroupPanel    = True
         Gd_Centros.ShowGroupPanel    = False
         Gd_Centros.DefaultFields     = False
         Gd_Centros.ShowRowFooter     = True
         Gd_Centros.ShowSummaryFooter = True

 	       Gd_Centros.GroupPanelFontColor = Gd_Centros.GroupPanelColor
         Gd_Centros.LookAndFeel         = 1
         Gd_Centros.Filter.Active       = True
         vOptions                       = egoLoadAllRecords
         Gd_Centros.Options             = Gd_Centros.Options + vOptions
         vOptions                       = egoIndicator
         Gd_Centros.Options             = Gd_Centros.Options + vOptions

         Gd_Centros.SummaryGroups.Clear
         Gd_Centros.SummaryGroups.Add
         '//TdxDBGridSummaryGroup(Gd_Centros.SummaryGroups[0]).DefaultGroup = True

         Gd_Centros.Bands.Clear
         Gd_Centros.Bands.Add

         '//Monta as Colunas
         S_AddColumn(FormAtivo.Gd_Centros , "Cód. Setor"       , "CEL_IN_CODIGO"                , 80  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Centros , "Setor"            , "CEL_ST_NOME"                  , 250 , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Centros , "Cód. CT"          , "MAQ_IN_CODIGO"                , 80  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Centros , "Centro Trabalho"  , "MAQ_ST_NOME"                  , 250 , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Centros , "Recurso"          , "UNI_ST_UNIDADE"               , 80  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Centros , "Tempo Total"      , "POD_ST_TEMPO_TOTAL"           , 90  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Centros , "Qtde"             , "POD_RE_QUANTIDADE_SALDO"      , 90  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Centros , "Ciclos"           , "MAQ_RE_CICLOS"                , 90  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)

         S_AddColumn(FormAtivo.Gd_Centros , "Ocupação"         , "POD_DT_CARGA_MAX"             , 120 , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)



         '//Atualiza o Agrupamento e Sumarizador
         FormAtivo.Gd_Centros.RefreshGroupColumns



         Gd_Programacao.ModuloAtual       = "GLOBAL"
         Gd_Programacao.KeyField          = "ID"
         '//Gd_Programacao.ShowGroupPanel    = True
         Gd_Programacao.ShowGroupPanel    = False
         Gd_Programacao.DefaultFields     = False
         Gd_Programacao.ShowRowFooter     = True
         Gd_Programacao.ShowSummaryFooter = True

 	       Gd_Programacao.GroupPanelFontColor = Gd_Programacao.GroupPanelColor
         Gd_Programacao.LookAndFeel         = 1
         Gd_Programacao.Filter.Active       = True
         vOptions                           = egoLoadAllRecords
         Gd_Programacao.Options             = Gd_Programacao.Options + vOptions
         vOptions                           = egoIndicator
         Gd_Programacao.Options             = Gd_Programacao.Options + vOptions

         Gd_Programacao.SummaryGroups.Clear
         Gd_Programacao.SummaryGroups.Add
         '//TdxDBGridSummaryGroup(Gd_Programacao.SummaryGroups[0]).DefaultGroup = True

         Gd_Programacao.Bands.Clear
         Gd_Programacao.Bands.Add

         '//Monta as Colunas
         S_AddColumn(FormAtivo.Gd_Programacao , "Sel"              , "REG_BO_SELECIONADO"           , 40  , False, TdxDBGridCheckColumn, "S", "N", null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Ordem"            , "ORD_IN_CODIGO"                , 80  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Alt. Ordem"       , "ORD_ST_ALTERNATIVO"           , 120 , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Tipo"             , "TPO_ST_CODIGO_TIPO"           , 40  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)

         '//S_AddColumn(FormAtivo.Gd_Programacao , "Ordem Princ."     , "ORD_IN_CODIGO_PRINC"          , 80  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Sit."             , "ORD_ST_SITUACAO"              , 40  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Prog."            , "ORD_ST_PROGRAMACAO"           , 40  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Cód. Produto"     , "PRO_ST_ALTERNATIVO"           , 80  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Descrição"        , "PRO_ST_DESCRICAO"             , 220 , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Un"               , "PRO_UNI_ST_UNIDADE"           , 40  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Qtde"             , "PO_RE_QTDE"                   , 90  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Ciclos"           , "POD_RE_CICLOS"                , 90  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Qtde Apo."        , "PO_RE_QTDE_APO"               , 90  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Qtde Sld."        , "PO_RE_QTDE_SALDO"             , 90  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Tempo Exec."      , "POD_ST_TEMPO_EXEC_PREV"       , 90  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Prior. Seq."      , "POD_IN_PRIORIDADE_CRP"        , 90  , False, TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Cliente"          , "ORD_ST_CLIENTE"               , 150 , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)

         S_AddColumn(FormAtivo.Gd_Programacao , "Operação"         , "OPR_ST_OPERACAO"              , 150 , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Data Prazo"       , "ORD_DT_RECEBIMENTO"           , 90  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Inicio Prev."     , "POD_DT_INICIOPREVISTO"        , 130 , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Término Prev."    , "POD_DT_TERMINOPREVISTO"       , 130 , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Prior. Ord."      , "ORD_IN_PRIORIDADE"            , 90  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Disp. Mat."       , "ORD_BO_DISPMAT"               , 90  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Data Seq."        , "POD_DT_ABERTURA_CRP"          , 90  , False, TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Em Proc."         , "PLF_BO_PROCESSO"              , 90  , True,  TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Seq. Op."         , "PLF_IN_SQOPERACAO"            , 70  , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)
         S_AddColumn(FormAtivo.Gd_Programacao , "Observações"      , "ORD_ST_OBSERVACAO"            , 200 , True , TdxDBGridMaskColumn , "" , "" , null , False , "#"      , taLeftJustify)

         '//Atualiza o Agrupamento e Sumarizador
         FormAtivo.Gd_Programacao.RefreshGroupColumns

         Cl_Centros.Close
         Cl_Centros.ParamByName("PORG_IN_CODIGO").AsString = vORG_IN_CODIGO
         Cl_Centros.ParamByName("PFIL_IN_CODIGO").AsString = vFIL_IN_CODIGO
         Cl_Centros.ParamByName("PCEL_IN_CODIGO").AsString = ED_SETOR.Text
         Cl_Centros.ParamByName("PMAQ_IN_CODIGO").AsString = ED_CENTRO.Text
         Cl_Centros.ParamByName("PDATA_INI").AsString      = ED_DATA_INICIAL.DateValue
         Cl_Centros.ParamByName("PDATA_FIN").AsString      = ED_DATA_FINAL.DateValue
         Cl_Centros.Open

         Atualiza_Data_Prevista

    end with
End Sub


'//Função para montar a GRID
Sub S_AddColumn( pGrid           as TMgDxDBGrid _
               , pCaption        as string _
               , pFieldName      as string _
               , pWidth          as integer _
               , pReadOnly       as boolean _
               , pTypeColumn     as TDxDBTreeListColumn _
               , pValueChecked   as string _
               , pValueUnChecked as string _
               , pGroupIndex     as integer _
               , pSummary        as boolean _
               , pSummaryFormat  as string _
               , pAlignment      as TAlignment _
               )

    with FormAtivo

        if pTypeColumn is TdxDBGridMaskColumn then

            with pGrid.CreateColumn(pTypeColumn)
                 FieldName  = pFieldName
                 Name       = pGrid.Name & pFieldName
                 Caption    = pCaption
                 Width      = pWidth
                 ReadOnly   = pReadOnly
                 Alignment  = pAlignment
                 If pReadOnly = False Then
                    Color     = clAqua
                 End if
                 if pSummary then
                     SummaryFooterFormat = pSummaryFormat
                     SummaryFooterType   = cstSum
                     SummaryFooterField  = pFieldName
                 end if
            end with

            if pGroupIndex <> null then
                TdxDBGridMaskColumn(pGrid.ColumnByName(pGrid.Name & pFieldName)).GroupIndex = pGroupIndex
            end if

            if pSummary then
                TdxDBGridSummaryGroup(pGrid.SummaryGroups[0]).SummaryItems.Add
                TdxDBGridSummaryItem(TdxDBGridSummaryGroup(pGrid.SummaryGroups[0]).SummaryItems[iSummaryItens]).ColumnName    = pGrid.Name & pFieldName
                TdxDBGridSummaryItem(TdxDBGridSummaryGroup(pGrid.SummaryGroups[0]).SummaryItems[iSummaryItens]).SummaryField  = pFieldName
                TdxDBGridSummaryItem(TdxDBGridSummaryGroup(pGrid.SummaryGroups[0]).SummaryItems[iSummaryItens]).SummaryType   = cstSum
                TdxDBGridSummaryItem(TdxDBGridSummaryGroup(pGrid.SummaryGroups[0]).SummaryItems[iSummaryItens]).SummaryFormat = pSummaryFormat
                iSummaryItens = iSummaryItens + 1
            end if

        end if

        if pTypeColumn is TdxDBGridCheckColumn then

            with pGrid.CreateColumn(pTypeColumn)
                 FieldName      = pFieldName
                 Name           = pGrid.Name & pFieldName
                 Caption        = pCaption
                 Width          = pWidth
                 ReadOnly       = pReadOnly
                 TdxDBGridCheckColumn(pGrid.ColumnByName(Name)).ValueChecked   = pValueChecked
                 TdxDBGridCheckColumn(pGrid.ColumnByName(Name)).ValueUnChecked = pValueUnChecked
            end with

        end if

    end with

End Sub

Sub Cl_Centros_OnAfterScroll

    '//FormAtivo.Cl_Programacao.DisableControls

    FormAtivo.Cl_Programacao.Close
    '//FormAtivo.Cl_Programacao.ParamByName("PORG_IN_CODIGO").AsInteger = vORG_IN_CODIGO
    '//FormAtivo.Cl_Programacao.ParamByName("PFIL_IN_CODIGO").AsInteger = vFIL_IN_CODIGO
    '//FormAtivo.Cl_Programacao.ParamByName("PMAQ_IN_CODIGO").AsInteger = FormAtivo.Cl_Centros.FieldByName("MAQ_IN_CODIGO").AsInteger
    '//FormAtivo.Cl_Programacao.Open

    '//FormAtivo.Cl_Programacao.EnableControls

End Sub

Sub Gd_Centros_OnDblCLick

    FormAtivo.Cl_Programacao.DisableControls

    FormAtivo.Cl_Programacao.Close
    FormAtivo.Cl_Programacao.ParamByName("PORG_IN_CODIGO").AsInteger = vORG_IN_CODIGO
    FormAtivo.Cl_Programacao.ParamByName("PFIL_IN_CODIGO").AsInteger = vFIL_IN_CODIGO
    FormAtivo.Cl_Programacao.ParamByName("PMAQ_IN_CODIGO").AsInteger = FormAtivo.Cl_Centros.FieldByName("MAQ_IN_CODIGO").AsInteger
    FormAtivo.Cl_Programacao.Open

    FormAtivo.Cl_Programacao.EnableControls

End Sub


Sub Mn_Seq_Individual_OnClick

    If MgMessageDlg("Confirma o sequenciamento de ordens apenas para o Centro de Trabalho selecionado?", mtConfirmation, 3, 0) = mrNo Then
       ShowMessage("Operação Cancelada")
       Exit
    End if

    Cl_Temp = New TmgClientDataSet(FormAtivo)
    With Cl_Temp
         Close
         PacketRecords = -1
         ProviderName  = ""
         TableName     = "DUAL"
         SQL.Clear
         SQL.ADD("BEGIN                                  ")
         SQL.ADD("  CCS_P_PLANO_CRP_CALC(:ORG_IN_CODIGO, ")
         SQL.ADD("                       :FIL_IN_CODIGO, ")
         SQL.ADD("                       :MAQ_IN_CODIGO, ")
         SQL.ADD("                       :DEPENDENCIA,   ")
         SQL.ADD("                       :HORIZONTE,     ")
         SQL.ADD("                       :DATA_INICIAL,  ")
         SQL.ADD("                       :DATA_FINAL);   ")
         SQL.ADD("END;                                   ")
         ParamByName("ORG_IN_CODIGO").AsInteger = vORG_IN_CODIGO
         ParamByName("FIL_IN_CODIGO").AsInteger = vFIL_IN_CODIGO
         ParamByName("MAQ_IN_CODIGO").AsInteger = FormAtivo.Cl_Centros.FieldByName("MAQ_IN_CODIGO").AsInteger
         ParamByName("DEPENDENCIA").AsString    = FormAtivo.ED_DEPENDENCIA.Text
         ParamByName("HORIZONTE").AsString      = FormAtivo.ED_HORIZONTE.Text
         ParamByName("DATA_INICIAL").AsString   = FormAtivo.ED_DATA_INICIAL.DateValue
         ParamByName("DATA_FINAL").AsString     = FormAtivo.ED_DATA_FINAL.DateValue
         ExecSql
         ShowMessage("Processo Concluído")
         FormAtivo.Cl_Centros.Close
         FormAtivo.Cl_Programacao.Close
         FormAtivo.Cl_Centros.Open
         FormAtivo.Cl_Programacao.Open
    End With

    Atualiza_Data_Prevista

End Sub


Sub Mn_Seq_Geral_OnClick

    If MgMessageDlg("Confirma o sequenciamento de ordens para todos os Centros de Trabalho?", mtConfirmation, 3, 0) = mrNo Then
       ShowMessage("Operação Cancelada")
       Exit
    End if

    Cl_Temp = New TmgClientDataSet(FormAtivo)
    With Cl_Temp
         Close
         PacketRecords = -1
         ProviderName  = ""
         TableName     = "DUAL"
         SQL.Clear
         SQL.ADD("BEGIN                                  ")
         SQL.ADD("  CCS_P_PLANO_CRP_CALC(:ORG_IN_CODIGO, ")
         SQL.ADD("                       :FIL_IN_CODIGO, ")
         SQL.ADD("                       :MAQ_IN_CODIGO, ")
         SQL.ADD("                       :DEPENDENCIA,   ")
         SQL.ADD("                       :HORIZONTE,     ")
         SQL.ADD("                       :DATA_INICIAL,  ")
         SQL.ADD("                       :DATA_FINAL);   ")
         SQL.ADD("END;                                   ")
         ParamByName("ORG_IN_CODIGO").AsInteger = vORG_IN_CODIGO
         ParamByName("FIL_IN_CODIGO").AsInteger = vFIL_IN_CODIGO
         ParamByName("MAQ_IN_CODIGO").AsInteger = 0
         ParamByName("DEPENDENCIA").AsString    = FormAtivo.ED_DEPENDENCIA.Text
         ParamByName("HORIZONTE").AsString      = FormAtivo.ED_HORIZONTE.Text
         ParamByName("DATA_INICIAL").AsString   = FormAtivo.ED_DATA_INICIAL.DateValue
         ParamByName("DATA_FINAL").AsString     = FormAtivo.ED_DATA_FINAL.DateValue
         ExecSql
    End With
    ShowMessage("Processo Concluído")
    FormAtivo.Cl_Centros.Close
    FormAtivo.Cl_Programacao.Close
    FormAtivo.Cl_Centros.Open
    FormAtivo.Cl_Programacao.Open

    Atualiza_Data_Prevista

End Sub


Sub Mn_Rel_Individual_OnClick

    Dim vParam

    vParam = "DATA_INI="  & "01/01/2000" & _
             ";DATA_FIN="  & DateToStr(DateAdd("D",StrToInt(FormAtivo.ED_HORIZONTE.Text),Now)) & _
             ";MAQ_IN_CODIGO=" & IntToStr(FormAtivo.Cl_Centros.FieldByName("MAQ_IN_CODIGO").AsInteger)

    ExecutaRelatorioVersao(FormAtivo,_
                           "V",_
                           "CUS_ORDEM_CENTRO_TRABALHO.rpt",_
                           "",_
                           vParam,_
                           "Manufat",_
                           false,_
                           0,_
                           "",_
                           1)

End Sub


Sub Mn_Rel_Geral_OnClick

    Dim vParam

    vParam = "DATA_INI="  & "01/01/2000" & _
             ";DATA_FIN="  & DateToStr(DateAdd("D",StrToInt(FormAtivo.ED_HORIZONTE.Text),Now)) & _
             ";MAQ_IN_CODIGO=" & "0"

    ExecutaRelatorioVersao(FormAtivo,_
                           "V",_
                           "CUS_ORDEM_CENTRO_TRABALHO.rpt",_
                           "",_
                           vParam,_
                           "Manufat",_
                           false,_
                           0,_
                           "",_
                           1)

End Sub


Sub Bt_Filtrar_OnClick

    FormAtivo.Cl_Centros.Close
    FormAtivo.Cl_Programacao.Close

    FormAtivo.Cl_Centros.Close
    FormAtivo.Cl_Centros.ParamByName("PORG_IN_CODIGO").AsString = vORG_IN_CODIGO
    FormAtivo.Cl_Centros.ParamByName("PFIL_IN_CODIGO").AsString = vFIL_IN_CODIGO
    FormAtivo.Cl_Centros.ParamByName("PCEL_IN_CODIGO").AsString = FormAtivo.ED_SETOR.Text
    FormAtivo.Cl_Centros.ParamByName("PMAQ_IN_CODIGO").AsString = FormAtivo.ED_CENTRO.Text
    FormAtivo.Cl_Centros.ParamByName("PDATA_INI").AsString      = FormAtivo.ED_DATA_INICIAL.DateValue
    FormAtivo.Cl_Centros.ParamByName("PDATA_FIN").AsString      = FormAtivo.ED_DATA_FINAL.DateValue
    FormAtivo.Cl_Centros.Open

    FormAtivo.Cl_Programacao.Open
End Sub

Sub Bt_Atualizar_Ordenacao_OnAfterClick

    FormAtivo.Cl_Programacao.DisableControls
    FormAtivo.Cl_Programacao.First
    While Not(FormAtivo.Cl_Programacao.Eof)
          Cl_Temp = New TmgClientDataSet(FormAtivo)
          With Cl_Temp
               Close
               PacketRecords = -1
               ProviderName  = ""
               TableName     = "DUAL"
               SQL.Clear
               SQL.ADD("BEGIN                                                                            ")
               SQL.ADD("  CCS_PCK_PAINEL_SEQUENCIAMENTO_ORD.CCS_P_ATUALIZA_SEQ_PO(:ORG_IN_CODIGO,        ")
               SQL.ADD("                                                          :FIL_IN_CODIGO,        ")
               SQL.ADD("                                                          :ORD_IN_CODIGO,        ")
               SQL.ADD("                                                          :PLF_IN_SQOPERACAO,    ")
               SQL.ADD("                                                          :POD_IN_PRIORIDADE_CRP,")
               SQL.ADD("                                                          :POD_DT_ABERTURA_CRP,  ")
               SQL.ADD("                                                          :POD_ST_OBSERVACAO);   ")
               SQL.ADD("END;                                                                             ")
               ParamByName("ORG_IN_CODIGO").AsInteger         = vORG_IN_CODIGO
               ParamByName("FIL_IN_CODIGO").AsInteger         = vFIL_IN_CODIGO
               ParamByName("ORD_IN_CODIGO").AsInteger         = FormAtivo.Cl_Programacao.FieldByName("ORD_IN_CODIGO").AsInteger
               ParamByName("PLF_IN_SQOPERACAO").AsInteger     = FormAtivo.Cl_Programacao.FieldByName("PLF_IN_SQOPERACAO").AsInteger
               ParamByName("POD_IN_PRIORIDADE_CRP").AsString  = FormAtivo.Cl_Programacao.FieldByName("POD_IN_PRIORIDADE_CRP").AsString
               ParamByName("POD_DT_ABERTURA_CRP").AsString    = FormAtivo.Cl_Programacao.FieldByName("POD_DT_ABERTURA_CRP").AsString
               ParamByName("POD_ST_OBSERVACAO").AsString      = FormAtivo.Cl_Programacao.FieldByName("POD_ST_OBSERVACAO").AsString
               ExecSql
          End With
          FormAtivo.Cl_Programacao.Next
          Wend
          FormAtivo.Cl_Programacao.EnableControls
          FormAtivo.Cl_Programacao.First

End Sub


'//Alterar Centro de Trabalho
Sub Bt_Alterar_CT_OnAFterClick
    with FormAtivo

        if FormAtivo.Cl_Programacao.FieldByName("POD_BO_PERMITEMANUTENCAO").AsString = "N" then
            MgMessageDlg("Manutenção não permitida para a programação. Já existe apontamento.", mtError, mbOk, 0)
            exit
        end if

        vFORM = ExecutaForm("FORM_TROCA_CENTRO_TRABALHO_SEQ")
        if vFORM <> nil then
            vFORM.ShowModal
        end if
    end with
End Sub


Sub Bt_Rel_Ordem_OnAfterClick

Dim vParam

    vParam = "ORG_IN_CODIGO="  & FormAtivo.Cl_Programacao.FieldByName("ORG_IN_CODIGO").AsString & _
             ";FIL_IN_CODIGO=" & FormAtivo.Cl_Programacao.FieldByName("FIL_IN_CODIGO").AsString & _
             ";ORD_IN_CODIGO=" & FormAtivo.Cl_Programacao.FieldByName("ORD_IN_CODIGO_PRINC").AsString

    If MgMessageDlg("Confirma a visualização da Ordem?",mtConfirmation,3,0) = mrNo then
        Exit
    End if

    ExecutaRelatorio(FORMATIVO,_
                     "V",_
                     "ORDEM_PRODUCAO_CCS.rpt",_
                     "",_
                     vParam,_
                     "Manufat",_
                     false,_
                     0)

End Sub

Sub Bt_Consulta_DDE_OnAfterClick

    vFORM = ExecutaForm("FORM_CONSULTA_DDE_ORD_SEQ")
    if vFORM <> nil then
        vFORM.ShowModal
    end if

End Sub

Sub CK_MARCAR_DESMARCAR_OAC

Dim vSEL

    If FormAtivo.CK_MARCAR_DESMARCAR.Checked = True Then
       vSEL = "S"
    Else
       vSEL = "N"
    End if

    FormAtivo.Cl_Programacao.DisableControls
    FormAtivo.Cl_Programacao.First
    While Not FormAtivo.Cl_Programacao.EOF
          If Not (FormAtivo.Cl_Programacao.State = dsEdit ) Then
                  FormAtivo.Cl_Programacao.Edit
          End If
          FormAtivo.Cl_Programacao.FieldByName("REG_BO_SELECIONADO").AsString = vSEL
          FormAtivo.Cl_Programacao.Next
    Wend
    FormAtivo.Cl_Programacao.First
    FormAtivo.Cl_Programacao.EnableControls

End Sub

Sub Atualiza_Data_Prevista

    Cl_Temp = New TmgClientDataSet(FormAtivo)
    With Cl_Temp
         Close
         PacketRecords = -1
         ProviderName  = ""
         TableName     = "DUAL"
         SQL.Clear
         SQL.ADD("BEGIN                                               ")
         SQL.ADD("  P_CCS_RETORNA_PRAZO_ENTREGA_DIN(:P_CR_RESULTADO,  ")
         SQL.ADD("                                  :DATA_PREVISTA);  ")
         SQL.ADD("END;                                                ")
         Open
    End With

    FormAtivo.Lb_Data_Prevista.Caption = Cl_Temp.FieldByName("RESULTADO").AsString

End Sub

