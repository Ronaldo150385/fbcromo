using AcompanhamentoEXP.src.Model;
using Apontamento.src.Model;
using CrystalDecisions.CrystalReports.Engine;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Drawing.Printing;
using System.IO;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace AcompanhamentoEXP.src.Screens
{
    public partial class frmRelatorio : Form
    {
        public string report;
        public List<string> parametros;
        public List<object> valores;
        //[2026-11-05 - RONALDO FAJAN] Ordem de Producao com quantidade digitada (frmOrdemQtde):
        //quando informado, substitui so o ORD_RE_QTDE_ORDEM do cabecalho.
        public decimal? qtdeImpressa;

        string impressora1 = string.Empty;
        string impressora2 = string.Empty;

        public frmRelatorio()
        {
            InitializeComponent();
            //[2026-12-02 - RONALDO FAJAN] ajuda "?" (pedido do usuario: em todas as telas), na ponta direita da barra do Crystal
            global::Apontamento.src.Model.Ajuda.Instala(this, "RELATORIO", new System.Drawing.Point(ClientSize.Width - 37, 1));

            //[2026-10-08 - RONALDO FAJAN] Fecha o relatorio ao sair da tela. Sem isso o Crystal
            //deixava uma copia do .rpt na pasta temp a cada abertura e, com o app aberto o dia
            //todo, chegava ao limite de relatorios abertos por processo.
            this.FormClosed += (s, e) => FechaRelatorio();
        }

        private void FechaRelatorio()
        {
            try
            {
                ReportDocument vRPT = crystalReportViewer1.ReportSource as ReportDocument;
                crystalReportViewer1.ReportSource = null;

                if (vRPT != null)
                {
                    vRPT.Close();
                    vRPT.Dispose();
                }
            }
            catch
            {
                //fechar o relatorio nunca pode impedir a tela de fechar
            }
        }

        private void setImpressora()
        {
            string filePath = @"C:\CCSTecno\impressoras.txt"; // Caminho do arquivo
           

            // Ler o arquivo linha por linha
            if (File.Exists(filePath))
            {
                string[] lines = File.ReadAllLines(filePath);

                foreach (string line in lines)
                {
                    if (line.StartsWith("IMPRESSORA1:"))
                    {
                        impressora1 = line.Substring("IMPRESSORA1:".Length).Trim();
                    }
                    else if (line.StartsWith("IMPRESSORA2:"))
                    {
                        impressora2 = line.Substring("IMPRESSORA2:".Length).Trim();
                    }
                }

               
            }
        }
        #region [2026-09-03 - RONALDO FAJAN] Parametros do modelo

        /// <summary>
        /// O Ordem_Producao_CCS.rpt ainda declara os parametros ORG_IN_CODIGO,
        /// FIL_IN_CODIGO e ORD_IN_CODIGO - heranca de quando o proprio relatorio
        /// buscava os dados no Oracle. Hoje os dados vao empurrados por SetDataSource,
        /// entao esses parametros ficavam sem valor e o Crystal parava pedindo que o
        /// operador digitasse. Aqui eles recebem os mesmos valores da consulta, lidos
        /// do proprio DataTable (org 10 / filial 900 na FB Cromo).
        /// </summary>
        /// <summary>
        /// [2026-09-03 - RONALDO FAJAN] Empurra o DataTable no subrelatorio identificado
        /// pelo nome. Amarrar por indice (Subreports[0], [1]) trocava as fontes quando o
        /// modelo ganhou subrelatorios novos.
        /// </summary>
        private void AplicaFonteSubRelatorio(ReportDocument rpt, string nomeSub, DataTable dados)
        {
            foreach (ReportDocument sub in rpt.Subreports)
            {
                if (!sub.Name.Equals(nomeSub, StringComparison.OrdinalIgnoreCase))
                {
                    continue;
                }

                sub.DataSourceConnections.Clear();
                sub.SetDataSource(dados);
                return;
            }
        }

        private void DefineParametrosOrdem(ReportDocument rpt, DataTable dados, string ordem)
        {
            string org = "10";
            string fil = "900";
            string seq = "1";

            if (dados != null && dados.Rows.Count > 0)
            {
                if (dados.Columns.Contains("ORG_IN_CODIGO"))     org = dados.Rows[0]["ORG_IN_CODIGO"].ToString();
                if (dados.Columns.Contains("FIL_IN_CODIGO"))     fil = dados.Rows[0]["FIL_IN_CODIGO"].ToString();
                if (dados.Columns.Contains("ORD_SEQ_IN_CODIGO")) seq = dados.Rows[0]["ORD_SEQ_IN_CODIGO"].ToString();
            }

            Dictionary<string, string> vPar = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
            vPar.Add("ORG_IN_CODIGO", org);
            vPar.Add("FIL_IN_CODIGO", fil);
            vPar.Add("ORD_IN_CODIGO", ordem);
            vPar.Add("ORD_SEQ_IN_CODIGO", seq);

            AplicaParametros(rpt, rpt, null, vPar);

            foreach (ReportDocument sub in rpt.Subreports)
            {
                AplicaParametros(rpt, sub, sub.Name, vPar);
            }
        }

        private void AplicaParametros(ReportDocument principal, ReportDocument alvo, string nomeSub,
                                      Dictionary<string, string> vPar)
        {
            foreach (ParameterFieldDefinition def in alvo.DataDefinition.ParameterFields)
            {
                //parametro de ligacao entre relatorio e subrelatorio quem resolve e o Crystal
                if (def.ParameterType != CrystalDecisions.Shared.ParameterType.ReportParameter)
                {
                    continue;
                }

                string valor;
                if (!vPar.TryGetValue(def.Name, out valor))
                {
                    continue;
                }

                try
                {
                    object v = valor;

                    if (def.ValueType == CrystalDecisions.Shared.FieldValueType.NumberField ||
                        def.ValueType == CrystalDecisions.Shared.FieldValueType.CurrencyField)
                    {
                        decimal n;
                        if (!decimal.TryParse(valor, out n))
                        {
                            continue;
                        }
                        v = n;
                    }

                    if (string.IsNullOrEmpty(nomeSub))
                    {
                        principal.SetParameterValue(def.Name, v);
                    }
                    else
                    {
                        principal.SetParameterValue(def.Name, v, nomeSub);
                    }
                }
                catch (Exception)
                {
                }
            }
        }

        #endregion

        private void frmRelatorio_Shown(object sender, EventArgs e)
        {
            //[2026-09-03 - RONALDO FAJAN] Os modelos .rpt ficam na pasta 'Rel', ao lado do
            //executavel. Sem eles o cryRpt.Load estourava excecao nao tratada do Crystal
            //("O sistema nao pode encontrar o caminho especificado") com a tela em branco.
            //Aqui a falta vira mensagem clara dizendo qual arquivo esta faltando e onde.
            string vArquivoRpt = Path.Combine(Path.GetDirectoryName(Application.ExecutablePath), "Rel", report);

            if (!File.Exists(vArquivoRpt))
            {
                MessageBox.Show("Modelo do relatorio nao encontrado:" + Environment.NewLine +
                                vArquivoRpt + Environment.NewLine + Environment.NewLine +
                                "Copie a pasta 'Rel' com os arquivos .rpt para junto do executavel.",
                                "CCSTecno", MessageBoxButtons.OK, MessageBoxIcon.Error);
                this.Close();
                return;
            }

            Controller ct = new Controller();

            if (report.Equals("Ordem_Producao_CCS.rpt"))
            {
                DataTable dtOrdens = ct.GetOrdemImp(valores[0].ToString());
                dtOrdens.TableName = "CUS_VW_ORDENS";

                //[2026-11-05 - RONALDO FAJAN] Quantidade digitada: so o "QTD." do cabecalho.
                //Materiais (Sub_DemandaDep) e roteiro (Sub_Processos) seguem com a ordem inteira.
                if (qtdeImpressa.HasValue && dtOrdens.Columns.Contains("ORD_RE_QTDE_ORDEM"))
                {
                    DataColumn colQtde = dtOrdens.Columns["ORD_RE_QTDE_ORDEM"];
                    colQtde.ReadOnly = false;
                    object vQtde = colQtde.DataType == typeof(string)
                                 ? (object)qtdeImpressa.Value.ToString(System.Globalization.CultureInfo.InvariantCulture)
                                 : Convert.ChangeType(qtdeImpressa.Value, colQtde.DataType);
                    foreach (DataRow r in dtOrdens.Rows)
                    {
                        r[colQtde] = vQtde;
                    }
                }

                //[2026-09-03 - RONALDO FAJAN] O modelo tem QUATRO subrelatorios
                //(Sub_DemandaDep, Sub_Especificacoes, Sub_Origens e Sub_Processos).
                //O codigo alimentava so dois, e por indice: o dtOrdensPROG caia no
                //Sub_Especificacoes, e Sub_Origens/Sub_Processos continuavam apontando
                //para o Oracle - o Crystal tentava abrir conexao propria e devolvia
                //"Falha ao abrir a conexao / 12154" (TNS nao resolvido na estacao).
                DataTable dtOrdensDDE = ct.GetOrdemDDEImp(valores[0].ToString());
                dtOrdensDDE.TableName = "CUS_VW_ORDENS_DDE";

                DataTable dtOrdensESPEC = ct.GetOrdemESPECImp(valores[0].ToString());
                dtOrdensESPEC.TableName = "CUS_VW_ORDENS_ESPEC_IT";

                DataTable dtOrdensORI = ct.GetOrdemORIImp(valores[0].ToString());
                dtOrdensORI.TableName = "CUS_VW_ORDENS_ORI";

                DataTable dtOrdensPROG = ct.GetOrdemPROGImp(valores[0].ToString());
                dtOrdensPROG.TableName = "CUS_VW_ORDENS_PROG";

                ReportDocument cryRpt = new ReportDocument();
                PageSettings page = new PageSettings();

                //cryRpt.PrintOptions.PrinterName = "Samsung Logistica";
                //cryRpt.PrintOptions.PaperSize = CrystalDecisions.Shared.PaperSize.PaperA4;
                //cryRpt.PrintOptions.PageContentHeight = 30



                string rpt = Path.GetDirectoryName(Application.ExecutablePath) + "\\Rel\\" + report;
                cryRpt.Load(rpt);


                cryRpt.DataSourceConnections.Clear();
                cryRpt.SetDataSource(dtOrdens);
                //cada subrelatorio pelo NOME, nao pelo indice
                AplicaFonteSubRelatorio(cryRpt, "Sub_DemandaDep",    dtOrdensDDE);
                AplicaFonteSubRelatorio(cryRpt, "Sub_Especificacoes", dtOrdensESPEC);
                AplicaFonteSubRelatorio(cryRpt, "Sub_Origens",        dtOrdensORI);
                AplicaFonteSubRelatorio(cryRpt, "Sub_Processos",      dtOrdensPROG);

                //[2026-09-03 - RONALDO FAJAN] Preenche os parametros do modelo antes de
                //exibir, senao o visualizador abre a janela "Digitar Valores de Parametro".
                DefineParametrosOrdem(cryRpt, dtOrdens, valores[0].ToString());

                crystalReportViewer1.ReportSource = cryRpt;
                crystalReportViewer1.Refresh();
            }

            else if (report.Equals("CCS_POSICAO_REALIZADO.rpt"))
            {

                DataTable dt = ct.GetProdutividade(valores[1].ToString(), valores[2].ToString());

                ReportDocument cryRpt = new ReportDocument();
                PageSettings page = new PageSettings();

                string rpt = Path.GetDirectoryName(Application.ExecutablePath) + "\\Rel\\" + report;
                cryRpt.Load(rpt);


                cryRpt.DataSourceConnections.Clear();
                cryRpt.SetDataSource(dt);




                for (int i = 0; i < parametros.Count; i++)
                {
                    cryRpt.SetParameterValue(parametros[i], valores[i]);
                }

                crystalReportViewer1.ReportSource = cryRpt;
                crystalReportViewer1.Refresh();

            }


            else if (report.Equals("ficha_transf_multi.rpt"))
            {

                DataTable dt = ct.RelFichaTransMulti(valores[0].ToString(), valores[1].ToString());

                ReportDocument cryRpt = new ReportDocument();
                PageSettings page = new PageSettings();

                string rpt = Path.GetDirectoryName(Application.ExecutablePath) + "\\Rel\\" + report;
                cryRpt.Load(rpt);


                cryRpt.DataSourceConnections.Clear();
                cryRpt.SetDataSource(dt);




                /*for (int i = 0; i < parametros.Count; i++)
                {
                    cryRpt.SetParameterValue(parametros[i], valores[i]);
                }
                */
                crystalReportViewer1.ReportSource = cryRpt;
                crystalReportViewer1.Refresh();

            }


            else if (report.Equals("ficha_inventario.rpt"))
            {

                DataTable dt = ct.RelFichaInventario(valores[0].ToString(), valores[1].ToString());

                ReportDocument cryRpt = new ReportDocument();
                PageSettings page = new PageSettings();

                string rpt = Path.GetDirectoryName(Application.ExecutablePath) + "\\Rel\\" + report;
                cryRpt.Load(rpt);


                cryRpt.DataSourceConnections.Clear();
                cryRpt.SetDataSource(dt);




                /*for (int i = 0; i < parametros.Count; i++)
                {
                    cryRpt.SetParameterValue(parametros[i], valores[i]);
                }
                */
                crystalReportViewer1.ReportSource = cryRpt;
                crystalReportViewer1.Refresh();

            }


            else if (report.Equals("ETQ_SELO.rpt"))
            {

                /* DataTable dt = ct.RelEtiquetaSelo(valores[0].ToString());

                 ReportDocument cryRpt = new ReportDocument();
                 PageSettings page = new PageSettings();

                 string rpt = Path.GetDirectoryName(Application.ExecutablePath) + "\\Rel\\" + report;
                 cryRpt.Load(rpt);


                 cryRpt.DataSourceConnections.Clear();
                 cryRpt.SetDataSource(dt);

                 crystalReportViewer1.ReportSource = cryRpt;
                 crystalReportViewer1.Refresh();*/

                setImpressora();

                // Suponha que 'report' é o nome do arquivo .rpt que você quer carregar
                string rpt = Path.GetDirectoryName(Application.ExecutablePath) + "\\Rel\\" + report;

                // Carrega o relatório
                ReportDocument cryRpt = new ReportDocument();
                cryRpt.Load(rpt);

                // Define a fonte de dados
                DataTable dt = ct.RelEtiquetaEAN(valores[0].ToString());
                cryRpt.SetDataSource(dt);

                // Configuração da página
                PrintDocument printDoc = new PrintDocument();
                PageSettings pageSettings = new PageSettings(printDoc.PrinterSettings);

                // Configurar a impressora antes de exibir o relatório
                if (string.IsNullOrEmpty(impressora1))
                {
                    MessageBox.Show("Falta um arquivo de configuração da impressora!(c:/ccstecno/impressoras.txt)", "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
                else
                {

                    try
                    {
                        PrinterSettings printerSettings = new PrinterSettings();
                        printerSettings.PrinterName = impressora2;// "Zebra_Z4M_Plus"; // Substitua pelo nome da impressora desejada

                        cryRpt.PrintOptions.PrinterName = printerSettings.PrinterName;
                    }
                    catch (Exception ex)
                    {
                        MessageBox.Show("Falha ao setar impressora." + ex.Message, "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    }
                }

                int larguraEm100thOfAnInch = 276; // 70mm convertido para centésimos de polegada
                int alturaEm100thOfAnInch = 157;  // 40mm convertido para centésimos de polegada

                // Se precisar de um tamanho de página personalizado, você pode definir assim:
                pageSettings.PaperSize = new PaperSize("Custom", larguraEm100thOfAnInch, alturaEm100thOfAnInch);

                // Definir orientação (Retrato ou Paisagem)
                pageSettings.Landscape = false; // true para paisagem, false para retrato

                // Configurar margens, se necessário
                pageSettings.Margins = new Margins(50, 50, 50, 50); // Definindo as margens (em 100th of an inch)

                // Aplicar as configurações ao relatório
                //    cryRpt.PrintOptions.ApplyPageMargins(pageSettings.Margins);
                cryRpt.PrintOptions.PaperSize = (CrystalDecisions.Shared.PaperSize)pageSettings.PaperSize.Kind;
                cryRpt.PrintOptions.PaperOrientation = pageSettings.Landscape ? CrystalDecisions.Shared.PaperOrientation.Landscape : CrystalDecisions.Shared.PaperOrientation.Portrait;

                // Definir o relatório no visualizador
                crystalReportViewer1.ReportSource = cryRpt;
                crystalReportViewer1.Refresh();

            }


            else if (report.Equals("ETQ_EAN.rpt"))
            {

                /*  DataTable dt = ct.RelEtiquetaEAN(valores[0].ToString());

                  ReportDocument cryRpt = new ReportDocument();
                  PageSettings page = new PageSettings();

                  string rpt = Path.GetDirectoryName(Application.ExecutablePath) + "\\Rel\\" + report;
                  cryRpt.Load(rpt);


                  cryRpt.DataSourceConnections.Clear();
                  cryRpt.SetDataSource(dt);

                  crystalReportViewer1.ReportSource = cryRpt;
                  crystalReportViewer1.Refresh();*/

                setImpressora();

                // Suponha que 'report' é o nome do arquivo .rpt que você quer carregar
                string rpt = Path.GetDirectoryName(Application.ExecutablePath) + "\\Rel\\" + report;

                // Carrega o relatório
                ReportDocument cryRpt = new ReportDocument();
                cryRpt.Load(rpt);

                // Define a fonte de dados
                DataTable dt = ct.RelEtiquetaEAN(valores[0].ToString());
                cryRpt.SetDataSource(dt);

                // Configuração da página
                PrintDocument printDoc = new PrintDocument();
                PageSettings pageSettings = new PageSettings(printDoc.PrinterSettings);

                // Configurar a impressora antes de exibir o relatório
                if (string.IsNullOrEmpty(impressora1))
                {
                    MessageBox.Show("Falta um arquivo de configuração da impressora!(c:/ccstecno/impressoras.txt)", "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
                else
                {

                    try
                    {
                        PrinterSettings printerSettings = new PrinterSettings();
                        printerSettings.PrinterName = impressora1;// "Zebra_Z4M_Plus"; // Substitua pelo nome da impressora desejada

                        cryRpt.PrintOptions.PrinterName = printerSettings.PrinterName;
                    }
                    catch (Exception ex)
                    {
                        MessageBox.Show("Falha ao setar impressora." + ex.Message, "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    }
                }

                int larguraEm100thOfAnInch = 276; // 70mm convertido para centésimos de polegada
                int alturaEm100thOfAnInch = 157;  // 40mm convertido para centésimos de polegada

                // Se precisar de um tamanho de página personalizado, você pode definir assim:
                pageSettings.PaperSize = new PaperSize("Custom", larguraEm100thOfAnInch, alturaEm100thOfAnInch);

                // Definir orientação (Retrato ou Paisagem)
                pageSettings.Landscape = false; // true para paisagem, false para retrato

                // Configurar margens, se necessário
                pageSettings.Margins = new Margins(50, 50, 50, 50); // Definindo as margens (em 100th of an inch)

                // Aplicar as configurações ao relatório
                //    cryRpt.PrintOptions.ApplyPageMargins(pageSettings.Margins);
                cryRpt.PrintOptions.PaperSize = (CrystalDecisions.Shared.PaperSize)pageSettings.PaperSize.Kind;
                cryRpt.PrintOptions.PaperOrientation = pageSettings.Landscape ? CrystalDecisions.Shared.PaperOrientation.Landscape : CrystalDecisions.Shared.PaperOrientation.Portrait;

                // Definir o relatório no visualizador
                crystalReportViewer1.ReportSource = cryRpt;
                crystalReportViewer1.Refresh();

            }


            else if (report.Equals("ETQ_ESTOQUE.rpt"))
            {
                /* DataTable dt = ct.RelEtiquetaEstoque(valores[0].ToString());

                 ReportDocument cryRpt = new ReportDocument();
                 PageSettings page = new PageSettings();

                 string rpt = Path.GetDirectoryName(Application.ExecutablePath) + "\\Rel\\" + report;
                 cryRpt.Load(rpt);


                 cryRpt.DataSourceConnections.Clear();
                 cryRpt.SetDataSource(dt);

                 crystalReportViewer1.ReportSource = cryRpt;
                 crystalReportViewer1.Refresh();*/


                setImpressora();

                // Suponha que 'report' é o nome do arquivo .rpt que você quer carregar
                string rpt = Path.GetDirectoryName(Application.ExecutablePath) + "\\Rel\\" + report;

                // Carrega o relatório
                ReportDocument cryRpt = new ReportDocument();
                cryRpt.Load(rpt);

                // Define a fonte de dados
                DataTable dt = ct.RelEtiquetaEAN(valores[0].ToString());
                cryRpt.SetDataSource(dt);

                // Configuração da página
                PrintDocument printDoc = new PrintDocument();
                PageSettings pageSettings = new PageSettings(printDoc.PrinterSettings);

                // Configurar a impressora antes de exibir o relatório
                if (string.IsNullOrEmpty(impressora1))
                {
                    MessageBox.Show("Falta um arquivo de configuração da impressora!(c:/ccstecno/impressoras.txt)", "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
                else
                {

                    try
                    {
                        PrinterSettings printerSettings = new PrinterSettings();
                        printerSettings.PrinterName = impressora1;// "Zebra_Z4M_Plus"; // Substitua pelo nome da impressora desejada

                        cryRpt.PrintOptions.PrinterName = printerSettings.PrinterName;
                    }
                    catch (Exception ex)
                    {
                        MessageBox.Show("Falha ao setar impressora." + ex.Message, "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    }
                }

                int larguraEm100thOfAnInch = 276; // 70mm convertido para centésimos de polegada
                int alturaEm100thOfAnInch = 157;  // 40mm convertido para centésimos de polegada

                // Se precisar de um tamanho de página personalizado, você pode definir assim:
                pageSettings.PaperSize = new PaperSize("Custom", larguraEm100thOfAnInch, alturaEm100thOfAnInch);

                // Definir orientação (Retrato ou Paisagem)
                pageSettings.Landscape = false; // true para paisagem, false para retrato

                // Configurar margens, se necessário
                pageSettings.Margins = new Margins(50, 50, 50, 50); // Definindo as margens (em 100th of an inch)

                // Aplicar as configurações ao relatório
                //    cryRpt.PrintOptions.ApplyPageMargins(pageSettings.Margins);
                cryRpt.PrintOptions.PaperSize = (CrystalDecisions.Shared.PaperSize)pageSettings.PaperSize.Kind;
                cryRpt.PrintOptions.PaperOrientation = pageSettings.Landscape ? CrystalDecisions.Shared.PaperOrientation.Landscape : CrystalDecisions.Shared.PaperOrientation.Portrait;

                // Definir o relatório no visualizador
                crystalReportViewer1.ReportSource = cryRpt;
                crystalReportViewer1.Refresh();

            }
        }
    }
}
