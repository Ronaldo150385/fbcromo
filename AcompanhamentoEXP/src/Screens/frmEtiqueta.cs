using System;
using System.Data;
using System.Windows.Forms;
using Apontamento.src.Model;

namespace Apontamento
{
    public partial class frmEtiqueta : Form
    {
        private Controller controller = new Controller();
        private string referencia = "";
        private string cliente = "";
        private string pedido = "";
        private string cor = "";
        private string descricao = "";
        private string idProd = "";

        //[2026-10-21 - RONALDO FAJAN] Etiqueta simplificada (menu "Imprimir Etiqueta Simplificada"):
        //mesmas dimensoes, sem codigo de barras e sem avisos. Dados de CCS_P_GET_DADOS_ETIQ_SIMPL.
        private bool simplificada = false;
        private string ordemPai = "";
        private string satelite = "";
        private string narrativa = "";
        //[2026-11-30 - RONALDO FAJAN] Simplificada: referencia do acabado (item da ordem pai).
        private string referenciaAcabado = "";

        public frmEtiqueta(string ordem, string produto, string qtde)
            : this(ordem, produto, qtde, false)
        {
        }

        public frmEtiqueta(string ordem, string produto, string qtde, bool simplificada)
        {
            InitializeComponent();
            //[2026-12-02 - RONALDO FAJAN] ajuda "?" (pedido do usuario: em todas as telas)
            global::Apontamento.src.Model.Ajuda.Instala(this, "ETIQUETA");

            this.simplificada = simplificada;
            if (simplificada)
                this.Text = "Impressão de Etiqueta Simplificada";

            cmbOrdem.AutoCompleteMode = AutoCompleteMode.None;//AutoCompleteMode.SuggestAppend;
            cmbOrdem.AutoCompleteSource = AutoCompleteSource.None;//AutoCompleteSource.ListItems;
            cmbOrdem.DropDownStyle = ComboBoxStyle.DropDown;

            cmbImpressora.DataSource = Controller.ConfigHelper.GetImpressorasDisponiveis();

            txtProduto.Visible = false;
            lblProduto.Visible = false;

            //CarregarOrdens();
            cmbOrdem.KeyDown += cmbOrdem_KeyDown;
            cmbOrdem.Leave += cmbOrdem_Leave;

            if (!string.IsNullOrEmpty(ordem))
            {
                cmbOrdem.Text = ordem;
                txtProduto.Text = produto;
                txtQtde.Text = qtde;
                //cmbOrdem_SelectedIndexChanged(cmbOrdem, EventArgs.Empty);

                //[2026-10-21 - RONALDO FAJAN] Na simplificada a previa ja abre preenchida.
                if (simplificada)
                    BuscarOrdemSimplificada();
            }


        }

        private void cmbOrdem_Leave(object sender, EventArgs e)
        {
            BuscarOrdem();
        }

        private void cmbOrdem_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                BuscarOrdem();
                e.Handled = true;
                e.SuppressKeyPress = true;
            }
        }

        private void BuscarOrdem()
        {
            if (simplificada)
            {
                BuscarOrdemSimplificada();
                return;
            }

            string ordem = cmbOrdem.Text.Trim();

            if (string.IsNullOrEmpty(ordem))
            {
                LimparCampos();
                return;
            }

            try
            {
                DataTable dt = controller.GetDadosEtiqueta(ordem);

                if (dt.Rows.Count == 0)
                {
                    MessageBox.Show("Ordem não encontrada.");
                    LimparCampos();
                    return;
                }

                var row = dt.Rows[0];

                // Validação segura de idProd
                idProd = row["Id Prod"]?.ToString()?.Trim();
                if (!int.TryParse(idProd, out _))
                    if (!int.TryParse(idProd, out int idProdInt))
                    {
                        MessageBox.Show("ID do produto inválido.");
                        return;
                    }


                txtProduto.Text = row["Descrição"].ToString();
                if (string.IsNullOrEmpty(txtQtde.Text))
                    txtQtde.Text = "1"; 

                referencia = row["Alternativo"].ToString();
                descricao = row["Descrição"].ToString();
                pedido = row["Pedidos"].ToString();
                cliente = row["CLIENTE"].ToString();
                cor = row["PRO_ST_NARRATIVA"].ToString();

                txtPreview.Text = $@"
DATA: {DateTime.Now:dd/MM/yyyy}
PEDIDO: {pedido} {cliente}
REFERÊNCIA: {referencia}
COR: {cor}
ORDEM: {ordem}
";
            }
            catch (Exception ex)
            {
                MessageBox.Show("Erro ao buscar dados da ordem: " + ex.Message);
                LimparCampos();
            }
        }



        private void CarregarOrdens()
        {
            try
            {
                var dt = controller.GetListaOrdens();
                cmbOrdem.Items.Clear();
                cmbOrdem.Items.Add("");

                foreach (DataRow row in dt.Rows)
                    cmbOrdem.Items.Add(row["ORD_IN_CODIGO"].ToString());
            }
            catch (Exception ex)
            {
                MessageBox.Show("Erro ao carregar ordens: " + ex.Message);
            }
        }

        //[2026-10-21 - RONALDO FAJAN] Dados da etiqueta simplificada. A quantidade e sempre o total
        //da ordem (refeita a cada busca); o operador ainda pode alterar antes de imprimir.
        private void BuscarOrdemSimplificada()
        {
            string ordem = cmbOrdem.Text.Trim();

            if (string.IsNullOrEmpty(ordem))
            {
                LimparCampos();
                return;
            }

            try
            {
                DataTable dt = controller.GetDadosEtiquetaSimplificada(ordem);

                if (dt.Rows.Count == 0)
                {
                    MessageBox.Show("Ordem não encontrada.");
                    LimparCampos();
                    return;
                }

                var row = dt.Rows[0];

                ordemPai = ValorColuna(row, "Ordem Pai");
                pedido = ValorColuna(row, "Pedido");
                cliente = ValorColuna(row, "Cliente");
                referencia = ValorColuna(row, "Referencia");
                satelite = ValorColuna(row, "Satelite");
                narrativa = ValorColuna(row, "Narrativa");
                //[2026-11-30 - RONALDO FAJAN] "Referencia" = item da ordem; "Referencia Acabado" = item da pai.
                referenciaAcabado = ValorColuna(row, "Referencia Acabado");

                decimal qtdeOrdem;
                string qtdeTxt = ValorColuna(row, "Qtde");
                txtQtde.Text = decimal.TryParse(qtdeTxt, out qtdeOrdem) ? qtdeOrdem.ToString("0.###") : qtdeTxt;

                txtPreview.Text =
                    "PEDIDO: " + pedido + Environment.NewLine +
                    "CLIENTE: " + cliente + Environment.NewLine +
                    "REF. ORDEM: " + referencia + Environment.NewLine +
                    "REF. ACABADO: " + referenciaAcabado + Environment.NewLine +
                    "ORDEM: " + ordem + "   ORDEM PAI: " + ordemPai + Environment.NewLine +
                    "SAT: " + satelite + Environment.NewLine +
                    "QUANT.: " + txtQtde.Text + Environment.NewLine +
                    "NARRATIVA: " + narrativa;
            }
            catch (Exception ex)
            {
                MessageBox.Show("Erro ao buscar dados da ordem: " + ex.Message);
                LimparCampos();
            }
        }

        //coluna ausente (gateway omite coluna toda nula) ou DBNull = ""
        private static string ValorColuna(DataRow row, string coluna)
        {
            if (!row.Table.Columns.Contains(coluna) || row[coluna] == DBNull.Value)
                return "";
            return row[coluna].ToString().Trim();
        }

        private void cmbOrdem_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (simplificada)
            {
                BuscarOrdemSimplificada();
                return;
            }

            string ordem = cmbOrdem.Text.Trim();
            if (string.IsNullOrEmpty(ordem)) return;

            try
            {
                DataTable dt = controller.GetDadosEtiqueta(ordem);
                if (dt.Rows.Count > 0)
                {
                    var row = dt.Rows[0];
                    txtProduto.Text = row["Descrição"].ToString();
                    txtQtde.Text = ""; // qtde será digitada manualmente
                    referencia = row["Alternativo"].ToString();
                    descricao = row["Descrição"].ToString();
                    idProd = row["Id Prod"].ToString();
                    pedido = row["Pedidos"].ToString();
                    cliente = row["CLIENTE"].ToString();
                    cor = row["PRO_ST_NARRATIVA"].ToString();

                    txtPreview.Text = $@"
                    DATA: {DateTime.Now:dd/MM/yyyy}
                    PEDIDO: {pedido} {cliente}
                    REFERÊNCIA: {referencia}
                    COR: {cor}
                    ORDEM: {ordem}
                    ";
                }
                else
                {
                    MessageBox.Show("Ordem não encontrada.");
                    LimparCampos();
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Erro ao buscar dados da ordem: " + ex.Message);
            }
        }

        private void btnImprimir_Click(object sender, EventArgs e)
        {
            string ordem = cmbOrdem.Text;
            string produto = txtProduto.Text;
            string qtde = txtQtde.Text;
            string lote = DateTime.Now.ToString("MM/yyyy");

            //[2026-10-21 - RONALDO FAJAN] Simplificada: sem codigo de barras, a quantidade nao precisa ser inteira.
            if (simplificada)
            {
                ordem = ordem.Trim();
                qtde = qtde.Trim();

                if (string.IsNullOrEmpty(ordem) || string.IsNullOrEmpty(referencia))
                {
                    MessageBox.Show("Informe uma ordem válida.");
                    return;
                }
                if (string.IsNullOrEmpty(qtde))
                {
                    MessageBox.Show("Quantidade inválida.");
                    return;
                }

                EnviarEtiqueta(MontarZPLSimplificada(ordem, qtde), () => MontarEPLSimplificada(ordem, qtde));
                return;
            }

            if (!int.TryParse(qtde, out int qtdeInt))
            {
                MessageBox.Show("Quantidade inválida.");
                return;
            }

            string idProd6 = Convert.ToInt32(idProd).ToString("D6");
            string qtde6 = qtdeInt.ToString("D6");

            string zpl = $@"
                        ^XA
                        ^CI28
                        ^PW800
                        ^LL600
                        ^CF0,25

                        ^FO20,20^GB760,520,2^FS

                        // 1. Ordem movida para o cabeçalho
                        ^FO30,30^FDData: {DateTime.Now:dd/MM/yyyy}  Ped: {pedido}  Qtde: {qtde}  Ord: {ordem}^FS

                        ^FO30,70^FDCliente:^FS
                        ^FO200,70^FD{cliente}^FS

                        ^FO30,110^FDReferência:^FS
                        ^FO200,110^FD{referencia} - {descricao}^FS

                        // 2. Ajuste da Cor com alinhamento à esquerda e quebra automática (^FB)
                        // FO100: Começa mais perto do rótulo 'Cor:'
                        // FB650,3: Permite até 3 linhas com 650 pixels de largura
                        ^FO30,150^FDCor:^FS
                        ^FO100,150^FB650,3,0,L,0^FD{cor}^FS

                        // 3. Código de barras empurrado para baixo (Y=280) para dar espaço às linhas de cor
                        ^FO200,280^BY2
                        ^BCN,80,Y,N,N
                        ^FD{idProd6}{qtde6}^FS

                        ^CF0,26
                        // Texto de atenção também deslocado para baixo (Y=380 em diante)
                        ^FO30,380^FDATENÇÃO: RECLAMAÇÕES EM ATÉ 24H DO RECEBIMENTO^FS
                        ^FO30,405^FDEVITAR CONTATO COM PRODUTOS QUÍMICOS/FRÁGIL–EVITE TORÇÕES^FS
                        ^FO30,430^FDGARANTIA/TROCA APENAS DAS PEÇAS OU SERVIÇOS^FS
                        ^FO30,455^FDPODE HAVER VARIAÇÃO DE COR ENTRE LOTES^FS
                        ^XZ
                        ";

            EnviarEtiqueta(zpl, () => MontarEPL(ordem, qtde, idProd6, qtde6));
        }

        //[2026-10-21 - RONALDO FAJAN] Envio separado do btnImprimir_Click para servir as duas etiquetas
        //(completa e simplificada). O EPL so e montado se a impressora for EPL.
        private void EnviarEtiqueta(string zpl, Func<byte[]> montarEPL)
        {
            string impressora = cmbImpressora.SelectedItem?.ToString();

            bool enviado = false;

            if (rbDireto.Checked)
            {
                if (string.IsNullOrWhiteSpace(impressora) ||
                    impressora.Equals(Controller.ConfigHelper.TEXTO_SEM_IMPRESSORA))
                {
                    MessageBox.Show("Nenhuma impressora selecionada." + Environment.NewLine + Environment.NewLine +
                                    "A lista vem do arquivo C:\\CCSTecno\\impressoras.txt (uma impressora por linha)." + Environment.NewLine +
                                    "Na falta dele, sao listadas as impressoras instaladas no Windows.",
                                    "CCSTecno", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    return;
                }

                //[2026-09-03 - RONALDO FAJAN] O nome pode constar no arquivo e nao existir nesta
                //estacao: o OpenPrinter falhava e a mensagem nao dizia o motivo.
                bool instalada = false;
                foreach (string p in System.Drawing.Printing.PrinterSettings.InstalledPrinters)
                {
                    if (p.Equals(impressora, StringComparison.OrdinalIgnoreCase))
                    {
                        instalada = true;
                        break;
                    }
                }

                if (!instalada)
                {
                    MessageBox.Show("A impressora \"" + impressora + "\" nao esta instalada nesta estacao." +
                                    Environment.NewLine + Environment.NewLine +
                                    "Confira o nome em C:\\CCSTecno\\impressoras.txt ou instale a impressora no Windows.",
                                    "CCSTecno", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    return;
                }

                //[2026-10-05 - RONALDO FAJAN] Zebra LP/TLP 28xx sem "-Z" (ex.: TLP2844) so entende
                //EPL2: o ZPL nao imprime nada nela. Mesma etiqueta, montada em EPL.
                if (RawPrinterHelper.UsaEPL(impressora))
                    enviado = RawPrinterHelper.SendBytesToPrinter(impressora, montarEPL());
                else
                    enviado = RawPrinterHelper.SendStringToPrinter(impressora, zpl);
            }
            else if (rbPDF.Checked)
            {
                enviado = RawPrinterHelper.SendStringToPrinter("PDF24", zpl);
            }

            if (enviado)
            {
                MessageBox.Show("Etiqueta impressa com sucesso!");
            }
            else
            {
                //[2026-09-03 - RONALDO FAJAN] Mostra o erro do spooler do Windows em vez da
                //mensagem generica: sem ele nao da para saber se e nome errado, fila parada
                //ou falta de permissao.
                int erro = System.Runtime.InteropServices.Marshal.GetLastWin32Error();
                string detalhe = erro == 0 ? "" : Environment.NewLine + Environment.NewLine +
                                 "Erro do Windows: " + erro + " - " +
                                 new System.ComponentModel.Win32Exception(erro).Message;

                MessageBox.Show("Erro ao enviar para a impressora \"" + impressora + "\"." + detalhe,
                                "CCSTecno", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        //[2026-10-05 - RONALDO FAJAN] Etiqueta em EPL2 (Zebra LP/TLP 28xx sem "-Z"), espelho da ZPL:
        //mesmas posicoes em pontos (203 dpi), fonte 3 (12x20), Code128 com idProd(6)+qtde(6).
        //Codificacao DOS 850 (I8,1) para os acentos; EPL nao quebra texto, entao a cor e quebrada aqui.
        private byte[] MontarEPL(string ordem, string qtde, string idProd6, string qtde6)
        {
            var sb = new System.Text.StringBuilder();
            //[2026-10-05 - RONALDO FAJAN] Etiqueta da TLP2844 = 100 x 60 mm (800 x 480 pontos a 203 dpi).
            //Q480,24 informa a altura e o espaco (~3 mm) entre etiquetas; sem ele o conteudo
            //invadia a etiqueta seguinte. Layout compactado para caber em 60 mm.
            sb.Append("\n");
            sb.Append("N\n");
            sb.Append("I8,1,001\n");
            sb.Append("q800\n");
            sb.Append("Q480,24\n");
            sb.Append("X12,12,2,788,468\n");

            sb.Append(TextoEPL(24, 24, $"Data: {DateTime.Now:dd/MM/yyyy}  Ped: {pedido}  Qtde: {qtde}  Ord: {ordem}", 63));

            sb.Append(TextoEPL(24, 54, "Cliente:", 12));
            sb.Append(TextoEPL(168, 54, cliente, 51));

            sb.Append(TextoEPL(24, 84, "Referência:", 12));
            sb.Append(TextoEPL(168, 84, $"{referencia} - {descricao}", 51));

            sb.Append(TextoEPL(24, 114, "Cor:", 12));
            var linhasCor = QuebrarTexto(cor, 57, 3);
            for (int i = 0; i < linhasCor.Count; i++)
                sb.Append(TextoEPL(84, 114 + i * 26, linhasCor[i], 57));

            sb.Append($"B200,198,0,1,2,4,70,B,\"{idProd6}{qtde6}\"\n");

            //avisos em fonte 2 (10x16)
            sb.Append(TextoEPL(24, 340, "ATENÇÃO: RECLAMAÇÕES EM ATÉ 24H DO RECEBIMENTO", 75, 2));
            sb.Append(TextoEPL(24, 370, "EVITAR CONTATO COM PRODUTOS QUÍMICOS/FRÁGIL-EVITE TORÇÕES", 75, 2));
            sb.Append(TextoEPL(24, 400, "GARANTIA/TROCA APENAS DAS PEÇAS OU SERVIÇOS", 75, 2));
            sb.Append(TextoEPL(24, 430, "PODE HAVER VARIAÇÃO DE COR ENTRE LOTES", 75, 2));

            sb.Append("P1\n");

            return System.Text.Encoding.GetEncoding(850).GetBytes(sb.ToString());
        }

        private static string TextoEPL(int x, int y, string texto, int maxChars, int fonte = 3)
        {
            string t = (texto ?? "").Replace("\r", " ").Replace("\n", " ").Replace("–", "-").Trim();
            if (t.Length > maxChars)
                t = t.Substring(0, maxChars);
            t = t.Replace("\\", "\\\\").Replace("\"", "\\\"");
            return $"A{x},{y},0,{fonte},1,1,N,\"{t}\"\n";
        }

        private static System.Collections.Generic.List<string> QuebrarTexto(string texto, int largura, int maxLinhas)
        {
            var linhas = new System.Collections.Generic.List<string>();
            string resto = (texto ?? "").Replace("\r", " ").Replace("\n", " ").Trim();

            while (resto.Length > 0 && linhas.Count < maxLinhas)
            {
                if (resto.Length <= largura)
                {
                    linhas.Add(resto);
                    break;
                }
                int corte = resto.LastIndexOf(' ', largura);
                if (corte <= 0)
                    corte = largura;
                linhas.Add(resto.Substring(0, corte).Trim());
                resto = resto.Substring(corte).Trim();
            }
            return linhas;
        }

        //[2026-10-21 - RONALDO FAJAN] Etiqueta simplificada em EPL2, mesmas dimensoes da MontarEPL
        //(100 x 60 mm). Fonte 4 (14x24 pontos): coluna esquerda Pedido/Cliente/Referencia, direita
        //Ordem/Ordem Pai/Sat/Quant.; narrativa do PA embaixo, na largura toda, ate 7 linhas.
        private byte[] MontarEPLSimplificada(string ordem, string qtde)
        {
            var sb = new System.Text.StringBuilder();
            sb.Append("\n");
            sb.Append("N\n");
            sb.Append("I8,1,001\n");
            sb.Append("q800\n");
            sb.Append("Q480,24\n");
            sb.Append("X12,12,2,788,468\n");
            sb.Append("LO502,12,2,194\n");
            sb.Append("LO12,206,776,2\n");

            sb.Append(TextoEPL(24, 28, "Pedido: " + pedido, 34, 4));
            sb.Append(TextoEPL(24, 74, "Cliente: " + cliente, 34, 4));
            //[2026-11-30 - RONALDO FAJAN] Referencia da ordem e do acabado (pai).
            sb.Append(TextoEPL(24, 120, "Ref. Ordem: " + referencia, 34, 4));
            sb.Append(TextoEPL(24, 166, "Ref. Acabado: " + referenciaAcabado, 34, 4));

            sb.Append(TextoEPL(514, 28, "Ordem: " + ordem, 19, 4));
            sb.Append(TextoEPL(514, 74, "Ordem Pai: " + ordemPai, 19, 4));
            sb.Append(TextoEPL(514, 120, "Sat: " + satelite, 19, 4));
            sb.Append(TextoEPL(514, 166, "Quant.: " + qtde, 19, 4));

            var linhas = QuebrarTextoComLinhas("Narrativa: " + narrativa, 53, 7);
            for (int i = 0; i < linhas.Count; i++)
                sb.Append(TextoEPL(24, 220 + i * 34, linhas[i], 53, 4));

            sb.Append("P1\n");

            return System.Text.Encoding.GetEncoding(850).GetBytes(sb.ToString());
        }

        //[2026-10-21 - RONALDO FAJAN] Mesmo layout da MontarEPLSimplificada, nas dimensoes da ZPL
        //completa (^PW800 ^LL600). Fonte 0 com largura 14 para caber o mesmo numero de caracteres.
        private string MontarZPLSimplificada(string ordem, string qtde)
        {
            var linhas = QuebrarTextoComLinhas("Narrativa: " + narrativa, 53, 8);

            var sb = new System.Text.StringBuilder();
            sb.Append("^XA\n^CI28\n^PW800\n^LL600\n^CF0,28,14\n");
            sb.Append("^FO20,20^GB760,520,2^FS\n");
            sb.Append("^FO505,20^GB2,192,2^FS\n");
            sb.Append("^FO20,210^GB760,2,2^FS\n");

            sb.Append(TextoZPL(30, 35, "Pedido: " + pedido, 34));
            sb.Append(TextoZPL(30, 80, "Cliente: " + cliente, 34));
            //[2026-11-30 - RONALDO FAJAN] Referencia da ordem e do acabado (pai).
            sb.Append(TextoZPL(30, 125, "Ref. Ordem: " + referencia, 34));
            sb.Append(TextoZPL(30, 170, "Ref. Acabado: " + referenciaAcabado, 34));

            sb.Append(TextoZPL(520, 35, "Ordem: " + ordem, 18));
            sb.Append(TextoZPL(520, 80, "Ordem Pai: " + ordemPai, 18));
            sb.Append(TextoZPL(520, 125, "Sat: " + satelite, 18));
            sb.Append(TextoZPL(520, 170, "Quant.: " + qtde, 18));

            for (int i = 0; i < linhas.Count; i++)
                sb.Append(TextoZPL(30, 225 + i * 36, linhas[i], 53));

            sb.Append("^XZ\n");
            return sb.ToString();
        }

        private static string TextoZPL(int x, int y, string texto, int maxChars)
        {
            //^ e ~ sao comandos ZPL: no dado viram espaco
            string t = (texto ?? "").Replace("\r", " ").Replace("\n", " ").Replace("^", " ").Replace("~", " ").Trim();
            if (t.Length > maxChars)
                t = t.Substring(0, maxChars);
            return $"^FO{x},{y}^FD{t}^FS\n";
        }

        //Quebra respeitando as linhas do texto original (narrativa de conjunto vem uma linha por componente).
        private static System.Collections.Generic.List<string> QuebrarTextoComLinhas(string texto, int largura, int maxLinhas)
        {
            var linhas = new System.Collections.Generic.List<string>();
            foreach (string paragrafo in (texto ?? "").Replace("\r", "").Split('\n'))
            {
                if (linhas.Count >= maxLinhas)
                    break;
                if (paragrafo.Trim().Length == 0)
                    continue;
                linhas.AddRange(QuebrarTexto(paragrafo, largura, maxLinhas - linhas.Count));
            }
            return linhas;
        }

        private void LimparCampos()
        {
            txtProduto.Clear();
            txtQtde.Clear();
            referencia = "";
            referenciaAcabado = "";
            descricao = "";
            cliente = "";
            pedido = "";
            cor = "";
            idProd = "";
            ordemPai = "";
            satelite = "";
            narrativa = "";
            txtPreview.Clear();
        }
    }
}
