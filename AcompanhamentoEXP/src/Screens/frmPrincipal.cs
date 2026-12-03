using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.IO;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;
using AcompanhamentoEXP.src.Model;
using AcompanhamentoEXP.src.Screens;
using AcompanhamentoEXP.src.Screens.Relatorios;
using Apontamento.src.Model;
using Apontamento.src.Screens;
using Apontamento.src.Screens.Relatorios;
using static Apontamento.src.Model.Controller;



namespace Apontamento
{
    public partial class frmPrincipal : Form
    {

        private ComboBox cmbImpressoras = new ComboBox();


        private int vLINHA_ANTERIOR = -1;

        //[2026-09-03 - RONALDO FAJAN] Chave (ordem|operacao) ja carregada nos paineis de detalhe
        private string vCHAVE_DETALHE = null;
        bool ExibeOrdensFila = false;

        //[2026-09-16 - RONALDO FAJAN] Cache das ultimas fotos baixadas.
        //A foto e a chamada mais pesada da tela (BLOB, media de 59 KB e ate 2,46 MB no
        //cadastro). Antes toda troca de ordem baixava de novo, inclusive ao voltar para
        //uma ordem que ja tinha sido vista. Guarda tambem a ausencia de foto (array vazio),
        //para nao repetir a chamada de ordem que simplesmente nao tem imagem.
        private readonly Dictionary<string, byte[]> vCACHE_FOTOS = new Dictionary<string, byte[]>();
        private readonly Queue<string> vCACHE_FOTOS_ORDEM = new Queue<string>();
        private const int LIMITE_CACHE_FOTOS = 30;

        public frmPrincipal()
        {
            //[2026-12-01 - RONALDO FAJAN] v1.1.0 - grades centralizadas (padrao do app)
            Load += (sGrade, eGrade) => Apontamento.src.Model.GradeCentralizada.Aplica(this);
            InitializeComponent();

            this.Load += new System.EventHandler(this.frmPrincipal_Load);

            if (!tabControl2.Controls.Contains(tabRessuprimento)) tabControl1.Controls.Add(tabRessuprimento);

            //[2026-10-06 - RONALDO FAJAN] Estatisticas > Acompanhamento Producao (frmPrincipal.PainelProducao.cs)
            //[2026-12-02 - RONALDO FAJAN] v1.2.0 - a aba Estatisticas (Desempenho, Paradas, Acompanhamento Producao)
            //saiu do processo (pedido do usuario); no lugar dela, Metas de Producao (frmPrincipal.Metas.cs)
            //CriaAbaAcompProducao();
            //[2026-12-01 - RONALDO FAJAN] v1.1.0 - Estatisticas por Setor (frmPrincipal.EstatSetor.cs)
            CriaAbaEstatSetor();
            CriaAbaMetas();
            var menuTerceiros = new ToolStripMenuItem("Terceiros / Fechamento");
            menuTerceiros.Click += (sender, args) => { using (var tela = new frmTerceiros()) tela.ShowDialog(this); };
            menuPrincipal.Items.Add(menuTerceiros);
            //[2026-12-02 - RONALDO FAJAN] ajuda "?" da aba aberta (frmPrincipal.Ajuda.cs)
            CriaAjuda();



        }

        private void tmrPrincipal_Tick(object sender, EventArgs e)
        {

            //GetAcompanhamento();
        }

        private void GetSetores()
        {
            try
            {
                DataTable dt = new DataTable();
                Controller ct = new Controller();
                dt = ct.GetSetoresCentros("N");

                cmbSetores.ValueMember = "CEL_IN_CODIGO";
                cmbSetores.DisplayMember = "CEL_ST_NOME";
                cmbSetores.DataSource = dt;
                cmbSetores.SelectedIndex = 0;

             
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Setores", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }

        private void GetSetoresApt()
        {
            try
            {
                DataTable dt = new DataTable();
                Controller ct = new Controller();
                dt = ct.GetSetoresCentros("S");


                cmbAptSetor.ValueMember = "CEL_IN_CODIGO";
                cmbAptSetor.DisplayMember = "CEL_ST_NOME";
                cmbAptSetor.DataSource = dt;
                cmbAptSetor.SelectedIndex = 0;
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Setores", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }

        private void GetCentros()
        {
            try
            {
                DataTable dt = new DataTable();
                Controller ct = new Controller();

                dt = ct.GetCentros("N", cmbSetores.SelectedValue.ToString());

                cmbCentros.ValueMember = "MAQ_IN_CODIGO";
                cmbCentros.DisplayMember = "MAQ_ST_NOME";
                cmbCentros.DataSource = dt;
                if (dt.Rows.Count > 0)
                {
                    cmbCentros.SelectedIndex = 0;
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Centros de Trabalho", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }

        private void GetCentrosApt()
        {
            try
            {
                DataTable dt = new DataTable();
                Controller ct = new Controller();

                dt = ct.GetCentros("S", cmbAptSetor.SelectedValue.ToString());

                cmbAptCentroTrabalho.ValueMember = "MAQ_IN_CODIGO";
                cmbAptCentroTrabalho.DisplayMember = "MAQ_ST_NOME";
                cmbAptCentroTrabalho.DataSource = dt;
                if (dt.Rows.Count > 0)
                {
                    cmbAptCentroTrabalho.SelectedIndex = 0;
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Centros de Trabalho", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }

        private void GetOperacoes()
        {
            try
            {

                DataTable dt = new DataTable();
                Controller ct = new Controller();
                dt = ct.GetOperacoes(cmbCentros.SelectedValue.ToString());

                cmbOperacoes.ValueMember = "OPR_IN_CODIGO";
                cmbOperacoes.DisplayMember = "OPR_ST_OPERACAO";
                cmbOperacoes.DataSource = dt;
                if (dt != null && dt.Rows.Count > 0)
                {
                    cmbOperacoes.SelectedIndex = 0;
                }
                else
                {
                    cmbOperacoes.SelectedIndex = -1;
                    cmbOperacoes.Text = "";
                }

            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Operações", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }


        private void GetOrdensApontadas()
        {
            try
            {
                Cursor.Current = Cursors.WaitCursor;
                DataTable dt = new DataTable();
                Controller ct = new Controller();
                dt = ct.GetOrdensApontadas(dtAptIni.Text, dtAptFim.Text, txtAptOrdem.Text, txtAptPedido.Text, txtAptProduto.Text, txtAptOperador.Text, cmbAptSetor.SelectedValue.ToString(), cmbAptCentroTrabalho.SelectedValue.ToString() );

                gOrdensApontadas.DataSource = dt;
                gOrdensApontadas.AutoGenerateColumns = true;
                gOrdensApontadas.AutoResizeColumns();
                // gFila.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
                Cursor.Current = Cursors.Default;

                gOrdensApontadas.AllowUserToOrderColumns = true;
                gOrdensApontadas.AllowUserToOrderColumns = true;
                gOrdensApontadas.AllowUserToResizeColumns = true;

                // gOrdensEncerradas.Columns["CPS_IN_CODIGO"].Visible = false;

               // gOrdensApontadas.Columns["Descrição"].Width = 200;
               // gOrdensApontadas.Columns["Alternativo"].Width = 130;

                //[2026-09-08 - RONALDO FAJAN] O resumo anda junto com a grid: mesma consulta,
                //mesmos filtros, um so clique em Filtrar.
                AtualizaResumoApontadas();
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Ordens Apontadas", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }



        #region [2026-09-08 - RONALDO FAJAN] Aba Ordens Apontadas > Resumo do periodo

        private Panel pnlAptResumo;
        private Label lblResPlanejado;
        private Label lblResProduzido;
        private Label lblResProdDia;
        private Label lblResProdAtraso;
        private Label lblResAtraso;
        private Label lblResIndice;

        /// <summary>
        /// [2026-09-08 - RONALDO FAJAN] Painel do canto direito da faixa de filtros da aba
        /// Ordens Apontadas - o espaco a direita do botao Filtrar estava vazio. Montado em
        /// codigo de proposito, para nao mexer no Designer da tela. Ancorado nos dois lados
        /// para ocupar sempre o vao entre o botao Filtrar e a borda da tela, em qualquer
        /// largura de janela.
        /// </summary>
        private void MontaPainelResumoApontadas()
        {
            if (pnlAptResumo != null)
            {
                return;
            }

            int esquerda = btnAptFiltrar.Right + 14;
            int largura = panel13.Width - esquerda - 14;

            pnlAptResumo = new Panel();
            pnlAptResumo.Name = "pnlAptResumo";
            pnlAptResumo.BorderStyle = BorderStyle.FixedSingle;
            pnlAptResumo.BackColor = Color.White;
            pnlAptResumo.Location = new Point(esquerda, btnAptFiltrar.Top);
            pnlAptResumo.Size = new Size(largura, btnAptFiltrar.Height);
            pnlAptResumo.MinimumSize = new Size(300, 0);
            pnlAptResumo.Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right;

            TableLayoutPanel tl = new TableLayoutPanel();
            tl.Dock = DockStyle.Fill;
            tl.ColumnCount = 2;
            tl.RowCount = 7;
            tl.Padding = new Padding(10, 2, 10, 2);
            tl.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 45F));
            tl.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 55F));
            for (int i = 0; i < 7; i++)
            {
                tl.RowStyles.Add(new RowStyle(SizeType.Percent, 100F / 7F));
            }

            Label titulo = RotuloResumo("Resumo do período", true, false);
            titulo.ForeColor = Color.FromArgb(31, 56, 100);
            tl.Controls.Add(titulo, 0, 0);
            tl.SetColumnSpan(titulo, 2);

            tl.Controls.Add(RotuloResumo("Ciclos planejados", false, false), 0, 1);
            lblResPlanejado = ValorResumo();
            tl.Controls.Add(lblResPlanejado, 1, 1);

            tl.Controls.Add(RotuloResumo("Ciclos produzidos", false, false), 0, 2);
            lblResProduzido = ValorResumo();
            tl.Controls.Add(lblResProduzido, 1, 2);

            tl.Controls.Add(RotuloResumo("do plano do dia", false, true), 0, 3);
            lblResProdDia = ValorResumo();
            tl.Controls.Add(lblResProdDia, 1, 3);

            Label rotProdAtraso = RotuloResumo("do atraso", false, true);
            rotProdAtraso.ForeColor = Color.FromArgb(0, 110, 60);
            tl.Controls.Add(rotProdAtraso, 0, 4);
            lblResProdAtraso = ValorResumo();
            lblResProdAtraso.ForeColor = Color.FromArgb(0, 110, 60);
            tl.Controls.Add(lblResProdAtraso, 1, 4);

            Label rotAtraso = RotuloResumo("Ciclos atrasados", false, false);
            rotAtraso.ForeColor = Color.FromArgb(120, 40, 40);
            tl.Controls.Add(rotAtraso, 0, 5);
            lblResAtraso = ValorResumo();
            tl.Controls.Add(lblResAtraso, 1, 5);

            Label rotIndice = RotuloResumo("Índice de atraso", false, false);
            rotIndice.ForeColor = Color.FromArgb(120, 40, 40);
            tl.Controls.Add(rotIndice, 0, 6);
            lblResIndice = ValorResumo();
            tl.Controls.Add(lblResIndice, 1, 6);

            pnlAptResumo.Controls.Add(tl);
            panel13.Controls.Add(pnlAptResumo);
            pnlAptResumo.BringToFront();

            //Explica o recorte de cada numero: sem isso as duas quebras do produzido,
            //que nao somam o total, parecem erro de conta.
            ToolTip dica = new ToolTip();
            dica.AutoPopDelay = 30000;
            dica.SetToolTip(pnlAptResumo,
                "Planejados: ciclos das ordens ABERTAS no período filtrado." + Environment.NewLine +
                "Produzidos: tudo que foi apontado no período." + Environment.NewLine +
                "  do plano do dia: apontado em ordem aberta dentro do período (% do planejado)." + Environment.NewLine +
                "  do atraso: apontado em ordem aberta há mais de um dia. O percentual e a" + Environment.NewLine +
                "  base sao o atraso do INICIO do periodo (o que restou + o que foi produzido)." + Environment.NewLine +
                "  A soma das duas quebras não fecha o total: ordem aberta exatamente ontem" + Environment.NewLine +
                "  não entra em nenhuma das duas." + Environment.NewLine +
                "Atraso: ciclos ainda não apontados de ordens abertas há mais de um dia" + Environment.NewLine +
                "(não usa o período; os demais filtros valem).");
        }

        private Label RotuloResumo(string texto, bool titulo, bool recuado)
        {
            Label l = new Label();
            l.Text = recuado ? "    " + texto : texto;
            l.AutoSize = false;
            l.Dock = DockStyle.Fill;
            l.TextAlign = ContentAlignment.MiddleLeft;
            l.Margin = new Padding(0);
            l.Font = new Font("Microsoft Sans Serif",
                              titulo ? 10F : (recuado ? 9F : 9.75F),
                              titulo ? FontStyle.Bold : (recuado ? FontStyle.Italic : FontStyle.Regular));
            return l;
        }

        private Label ValorResumo()
        {
            Label l = new Label();
            l.Text = "-";
            l.AutoSize = false;
            l.Dock = DockStyle.Fill;
            l.TextAlign = ContentAlignment.MiddleRight;
            l.Margin = new Padding(0);
            l.Font = new Font("Microsoft Sans Serif", 9.75F, FontStyle.Bold);
            return l;
        }

        /// <summary>
        /// [2026-09-08 - RONALDO FAJAN] Le CCS_PCK_APONTAMENTO.P_GET_RESUMO_APONTADAS com os
        /// mesmos filtros da grid. As colunas sao lidas por posicao porque o nome vem do
        /// banco com espaco e "%", que o DataSet do web service reescreve.
        /// </summary>
        private void AtualizaResumoApontadas()
        {
            try
            {
                MontaPainelResumoApontadas();

                Controller ct = new Controller();
                DataTable dt = ct.GetResumoApontadas(dtAptIni.Text, dtAptFim.Text, txtAptOrdem.Text,
                                                     txtAptPedido.Text, txtAptProduto.Text, txtAptOperador.Text,
                                                     cmbAptSetor.SelectedValue == null ? "" : cmbAptSetor.SelectedValue.ToString(),
                                                     cmbAptCentroTrabalho.SelectedValue == null ? "" : cmbAptCentroTrabalho.SelectedValue.ToString());

                if (dt == null || dt.Rows.Count == 0)
                {
                    LimpaResumoApontadas();
                    return;
                }

                DataRow r = dt.Rows[0];
                //ordem das colunas da procedure: planejados, ordens abertas, produzidos,
                //qtde produzida, aderencia %, atrasados, ordens atrasadas, em aberto,
                //indice %, produzido do dia, produzido do atraso.
                decimal planejado = NumeroResumo(r, 0);
                decimal ordensAb = NumeroResumo(r, 1);
                decimal produzido = NumeroResumo(r, 2);
                decimal qtde = NumeroResumo(r, 3);
                decimal atraso = NumeroResumo(r, 5);
                decimal ordensAtr = NumeroResumo(r, 6);
                decimal aberto = NumeroResumo(r, 7);
                decimal prodDia = NumeroResumo(r, 9);
                decimal prodAtraso = NumeroResumo(r, 10);

                lblResPlanejado.Text = string.Format("{0:N0}  ({1:N0} ordens)", planejado, ordensAb);
                lblResProduzido.Text = string.Format("{0:N0}  ({1:N0} pç)", produzido, qtde);

                lblResProdDia.Text = planejado > 0
                                   ? string.Format("{0:N0}  ({1:N1}% do plano)", prodDia, prodDia * 100M / planejado)
                                   : string.Format("{0:N0}", prodDia);

                //[2026-09-08 - RONALDO FAJAN] A base e o atraso do INICIO do periodo, nao o
                //saldo que sobrou: a ordem atrasada que foi produzida hoje sai do saldo, entao
                //dividir pelo que restou dava percentual acima de 100% (233% na INJETORA 102).
                decimal atrasoInicial = atraso + prodAtraso;
                lblResProdAtraso.Text = atrasoInicial > 0
                                      ? string.Format("{0:N0}  ({1:N1}% de {2:N0})", prodAtraso, prodAtraso * 100M / atrasoInicial, atrasoInicial)
                                      : string.Format("{0:N0}", prodAtraso);

                lblResAtraso.Text = string.Format("{0:N0}  ({1:N0} ordens)", atraso, ordensAtr);

                if (aberto > 0)
                {
                    decimal indice = atraso * 100M / aberto;
                    lblResIndice.Text = string.Format("{0:N1}%  de {1:N0}", indice, aberto);
                    //faixa apenas visual, para o operador achar o numero rapido - ajustavel.
                    lblResIndice.ForeColor = indice > 30M ? Color.FromArgb(170, 30, 30)
                                           : indice > 10M ? Color.FromArgb(180, 110, 0)
                                                          : Color.FromArgb(0, 110, 60);
                }
                else
                {
                    lblResIndice.Text = "-";
                    lblResIndice.ForeColor = SystemColors.ControlText;
                }
            }
            catch (Exception ex)
            {
                //o resumo nao pode derrubar a grid: mostra o erro no proprio painel.
                if (lblResPlanejado != null)
                {
                    LimpaResumoApontadas();
                    lblResPlanejado.Text = "erro";
                }
                MessageBox.Show(ex.Message, "Resumo do período", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            }
        }

        private void LimpaResumoApontadas()
        {
            if (lblResPlanejado == null)
            {
                return;
            }
            lblResPlanejado.Text = "-";
            lblResProduzido.Text = "-";
            lblResProdDia.Text = "-";
            lblResProdAtraso.Text = "-";
            lblResAtraso.Text = "-";
            lblResIndice.Text = "-";
            lblResIndice.ForeColor = SystemColors.ControlText;
        }

        private decimal NumeroResumo(DataRow r, int coluna)
        {
            if (coluna >= r.Table.Columns.Count || r[coluna] == null || r[coluna] == DBNull.Value)
            {
                return 0M;
            }

            decimal valor;
            if (decimal.TryParse(Convert.ToString(r[coluna]), out valor))
            {
                return valor;
            }
            return 0M;
        }

        #endregion

        private void GetOrdensFila()
        {
            try
            {
                Cursor.Current = Cursors.WaitCursor;
                string operacao = cmbOperacoes.SelectedValue == null ? "0" : cmbOperacoes.SelectedValue.ToString();
                DataTable dt = new DataTable();
                Controller ct = new Controller();
                dt = ct.GetOrdensFila(cmbCentros.SelectedValue.ToString(), operacao, txtOrdemFila.Text, txtProdutoFila.Text, txtCorFila.Text);

                gFila.DataSource = dt;
                gFila.AutoGenerateColumns = true;
                gFila.AutoResizeColumns();
                // gFila.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
                Cursor.Current = Cursors.Default;

                gFila.AllowUserToOrderColumns = true;
                gFila.AllowUserToOrderColumns = true;
                gFila.AllowUserToResizeColumns = true;

                gFila.Columns["CPS_IN_CODIGO"].Visible = false;
                gFila.Columns["LIS_IN_REVISAO"].Visible = false;

                gFila.Columns["Descrição"].Width = 200;
                gFila.Columns["Alternativo"].Width = 130;

                GetBatente();
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Ordens na Fila.", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }

        private void GetConsultaSaldo()
        {
            try
            {
                Cursor.Current = Cursors.WaitCursor;
                string produto = txtEProduto.Text;
                string almoxarifado = txtEAlmoxarifado.Text;
                string localizacao = txtELocalizacao.Text;
                DataTable dt = new DataTable();
                Controller ct = new Controller();
                dt = ct.GetConsultaEstoque(almoxarifado, localizacao, produto);

                gSaldoEstoque.DataSource = dt;
                gSaldoEstoque.AutoGenerateColumns = true;
                gSaldoEstoque.AutoResizeColumns();
                gSaldoEstoque.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
                Cursor.Current = Cursors.Default;

                gSaldoEstoque.AllowUserToOrderColumns = true;
                gSaldoEstoque.AllowUserToOrderColumns = true;
                gSaldoEstoque.AllowUserToResizeColumns = true;

                gSaldoEstoque.Columns["ALM_IN_CODIGO"].Visible = false;
                gSaldoEstoque.Columns["LOC_IN_CODIGO"].Visible = false;

            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Consulta Saldo de Estoque", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }

        private void GetRessuprimento()
        {
            try
            {
                Cursor.Current = Cursors.WaitCursor;
                string produto = txtRProduto.Text;
                DataTable dt = new DataTable();
                Controller ct = new Controller();
                dt = ct.GetRessuprimento(produto, cbDemanda.Checked ? "S" : "N");

                gRessuprimento.DataSource = dt;
                gRessuprimento.AutoGenerateColumns = true;
                gRessuprimento.AutoResizeColumns();
                //  gRessuprimento.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
                Cursor.Current = Cursors.Default;

                gRessuprimento.AllowUserToOrderColumns = true;
                gRessuprimento.AllowUserToOrderColumns = true;
                gRessuprimento.AllowUserToResizeColumns = true;

                gRessuprimento.Columns["ALM_IN_CODIGO"].Visible = false;
                gRessuprimento.Columns["LOC_IN_CODIGO"].Visible = false;

                gRessuprimento.Columns["Produto"].Width = 150;
                gRessuprimento.Columns["Alternativo"].Width = 90;

                gRessuprimento.AllowUserToOrderColumns = true;
                gRessuprimento.AllowUserToOrderColumns = true;
                gRessuprimento.AllowUserToResizeColumns = true;
                gRessuprimento.AllowUserToResizeRows = true;



            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Consulta de Ressuprimento", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }

        private void GetRessuprimento2()
        {
            try
            {
                Cursor.Current = Cursors.WaitCursor;
                DataTable dt = new DataTable();
                Controller ct = new Controller();
                dt = ct.GetRessuprimento("", "N");

                gRessuprimentos2.DataSource = dt;
                gRessuprimentos2.AutoGenerateColumns = true;
                gRessuprimentos2.AutoResizeColumns();
                //  gRessuprimento.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
                Cursor.Current = Cursors.Default;

                gRessuprimentos2.AllowUserToOrderColumns = true;
                gRessuprimentos2.AllowUserToOrderColumns = true;
                gRessuprimentos2.AllowUserToResizeColumns = true;

                gRessuprimentos2.Columns["ALM_IN_CODIGO"].Visible = false;
                gRessuprimentos2.Columns["LOC_IN_CODIGO"].Visible = false;


                gRessuprimentos2.Columns["Produto"].Width = 150;
                gRessuprimentos2.Columns["Alternativo"].Width = 90;

                gRessuprimentos2.AllowUserToOrderColumns = true;
                gRessuprimentos2.AllowUserToOrderColumns = true;
                gRessuprimentos2.AllowUserToResizeColumns = true;
                gRessuprimentos2.AllowUserToResizeRows = true;



            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Consulta de Ressuprimento", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }

        private void GetConsultaKardex()
        {
            try
            {
                Cursor.Current = Cursors.WaitCursor;
                string dtIni = dtKIni.Text;
                string dtFim = dtKFim.Text;
                string documento = txtKDocumento.Text;
                string produto = txtKProduto.Text;
                string almoxarifado = txtKAlmoxarifado.Text;
                string localizacao = txtKLocalizacao.Text;
                DataTable dt = new DataTable();
                Controller ct = new Controller();
                dt = ct.GetConsultaKardex(dtIni, dtFim, documento, almoxarifado, localizacao, produto);

                gKardex.DataSource = dt;
                gKardex.AutoGenerateColumns = true;
                gKardex.AutoResizeColumns();
                gKardex.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
                Cursor.Current = Cursors.Default;

                gKardex.AllowUserToOrderColumns = true;
                gKardex.AllowUserToOrderColumns = true;
                gKardex.AllowUserToResizeColumns = true;

                gKardex.Columns["SALDO_INICIAL"].Visible = false;
                gKardex.Columns["KAR_IN_CODIGO"].Visible = false;
                /* gKardex.Columns["KAR_IN_CODIGO"].Visible = false;*/

            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Consulta Kardex", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }

        private void GetOrdensAbertas()
        {
            try
            {
                // 1. BLINDAGEM: Desliga o evento para evitar disparos falsos e lentidão
                this.gAbertas.SelectionChanged -= new System.EventHandler(this.gAbertas_SelectionChanged);

                string ordemSelecionada = "";
                if (gAbertas.CurrentRow != null)
                {
                    ordemSelecionada = gAbertas.CurrentRow.Cells["Ordem"].Value.ToString();
                }

                Cursor.Current = Cursors.WaitCursor;
                //  gAbertas.ReadOnlyChanged = null;
                string operacao = cmbOperacoes.SelectedValue == null ? "0" : cmbOperacoes.SelectedValue.ToString();
                DataTable dt = new DataTable();
                Controller ct = new Controller();
                dt = ct.GetOrdensAbertas(cmbCentros.SelectedValue.ToString(), operacao, txtOrdem.Text, txtProduto.Text, txtCor.Text,
                                         !chkOcultarCumpridas.Checked);

                gAbertas.DataSource = dt;
                gAbertas.AutoGenerateColumns = true;
                gAbertas.AutoResizeColumns();
                //  gAbertas.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;


                Cursor.Current = Cursors.Default;



                // gAbertas.Columns["NOT_IN_NUMERO"].HeaderText = "Nota Fiscal";
                // gAbertas.Columns["NOT_IN_NUMERO"].Width = 100;
                gAbertas.Columns["ORG_IN_CODIGO"].Visible = false;
                gAbertas.Columns["ORD_IN_CODIGO"].Visible = false;
                gAbertas.Columns["FIL_IN_CODIGO"].Visible = false;
                gAbertas.Columns["ORD_SEQ_IN_CODIGO"].Visible = false;
                gAbertas.Columns["PLF_IN_SQOPERACAO"].Visible = false;
                gAbertas.Columns["OPD_IN_CODIGO"].Visible = false;
                gAbertas.Columns["OPR_BO_APT_INIFIM"].Visible = false;
                gAbertas.Columns["POD_RE_QTDE_CICLO"].Visible = false;
                gAbertas.Columns["PRO_ST_NARRATIVA"].Visible = false;
                gAbertas.Columns["COR"].Visible = false;
                gAbertas.Columns["CUMPRIDA"].Visible = false;
                gAbertas.Columns["Situação"].Width = 90;
                gAbertas.Columns["Descrição"].Width = 200;
                gAbertas.Columns["Alternativo"].Width = 130;
                gAbertas.Columns["Cliente"].Width = 180;
                gAbertas.Columns["Cor Produto"].Width = 120;


                gAbertas.AllowUserToOrderColumns = true;
                gAbertas.AllowUserToOrderColumns = true;
                gAbertas.AllowUserToResizeColumns = true;
                gAbertas.AllowUserToResizeRows = true;

                gAbertas.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.DisableResizing;
                gAbertas.ColumnHeadersHeight = 30; // ou o valor que você quiser
                //  gAbertas.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;

                apontarInicioFilToolStripMenuItem.Enabled = false;
                encerrarAOrdemToolStripMenuItem.Enabled = false;
                apontarQuantidadeToolStripMenuItem.Enabled = false;
                if (dt.Rows.Count > 0)
                {
                    encerrarAOrdemToolStripMenuItem.Enabled = true;
                    apontarQuantidadeToolStripMenuItem.Enabled = true;
                    if (dt.Rows[0]["OPR_BO_APT_INIFIM"].ToString().Equals("S"))
                    {
                        apontarInicioFilToolStripMenuItem.Enabled = true;
                    }
                }

                bool encontrou = false;
                if (ordemSelecionada != null)
                {
                    foreach (DataGridViewRow row in gAbertas.Rows)
                    {
                        if (row.Cells["Ordem"].Value != null &&
                            row.Cells["Ordem"].Value.Equals(ordemSelecionada))
                        {
                            row.Selected = true;
                            gAbertas.CurrentCell = row.Cells[0]; // Foca na primeira célula da linha
                            encontrou = true;
                            break;
                        }
                    }
                }
                if (!encontrou && gAbertas.Rows.Count > 0)
                {
                    gAbertas.Rows[0].Selected = true;
                    gAbertas.CurrentCell = gAbertas.Rows[0].Cells[0];
                }

                GetOrdenAlocadas();

                //[2026-09-03 - RONALDO FAJAN] O evento e desligado no inicio deste metodo e
                //nunca era religado: depois do primeiro refresh, clicar noutra linha deixava
                //de atualizar os paineis de baixo. Religa aqui sem duplicar a assinatura.
                this.gAbertas.SelectionChanged -= new System.EventHandler(this.gAbertas_SelectionChanged);
                this.gAbertas.SelectionChanged += new System.EventHandler(this.gAbertas_SelectionChanged);

                AtualizaDetalhesOrdem(true);


            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Ordens na Fila..", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }

        private void GetOrdenAlocadas()
        {
            try
            {
                Cursor.Current = Cursors.WaitCursor;
                //  gAbertas.ReadOnlyChanged = null;
                string operacao = cmbOperacoes.SelectedValue == null ? "0" : cmbOperacoes.SelectedValue.ToString();
                DataTable dt = new DataTable();
                Controller ct = new Controller();
                dt = ct.GetOrdensAlocadas(cmbCentros.SelectedValue.ToString(), operacao);

                gAlocadas.DataSource = dt;
                gAlocadas.AutoGenerateColumns = true;
                gAlocadas.AutoResizeColumns();
                //  gAbertas.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
                Cursor.Current = Cursors.Default;



                // gAbertas.Columns["NOT_IN_NUMERO"].HeaderText = "Nota Fiscal";
                // gAbertas.Columns["NOT_IN_NUMERO"].Width = 100;
                gAlocadas.Columns["ORG_IN_CODIGO"].Visible = false;
                gAlocadas.Columns["ORD_IN_CODIGO"].Visible = false;
                gAlocadas.Columns["FIL_IN_CODIGO"].Visible = false;
                gAlocadas.Columns["ORD_SEQ_IN_CODIGO"].Visible = false;
                gAlocadas.Columns["PLF_IN_SQOPERACAO"].Visible = false;
                gAlocadas.Columns["OPD_IN_CODIGO"].Visible = false;
                gAlocadas.Columns["COR"].Visible = false;

                //[2026-09-03 - RONALDO FAJAN] Colunas do ciclo em curso
                gAlocadas.Columns["Sit. Ordem"].Visible = false;
                gAlocadas.Columns["Situação"].Width = 130;
                gAlocadas.Columns["Início Ciclo"].Width = 120;
                gAlocadas.Columns["Operador Ciclo"].Width = 120;
                gAlocadas.Columns["Horas em Curso"].Width = 100;

                //pintura da coluna Situação (assinatura unica, sem duplicar o evento)
                this.gAlocadas.CellFormatting -= new DataGridViewCellFormattingEventHandler(this.gAlocadas_CellFormatting);
                this.gAlocadas.CellFormatting += new DataGridViewCellFormattingEventHandler(this.gAlocadas_CellFormatting);

                gAlocadas.Columns["Descrição"].Width = 200;
                gAlocadas.Columns["Alternativo"].Width = 130;


                gAlocadas.AllowUserToOrderColumns = true;
                gAlocadas.AllowUserToOrderColumns = true;
                gAlocadas.AllowUserToResizeColumns = true;
                gAlocadas.AllowUserToResizeRows = true;
                gAlocadas.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.DisableResizing;
                gAlocadas.ColumnHeadersHeight = 30; // ou o valor que você quiser





            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Ordens na Fila..", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }

        private void GetBatente()
        {
            try
            {
                if (gFila.Rows.Count > 0)
                {
                    try
                    {
                        Cursor.Current = Cursors.WaitCursor;
                        string ordem = gFila["Ordem", gFila.CurrentRow.Index].Value.ToString();
                        Controller ct = new Controller();
                        DataTable dt = ct.GetBatente(ordem);

                        gBatentes.HorizontalScrollingOffset = 0; // Reset the scroll position
                        gBatentes.ScrollBars = ScrollBars.None; // Disable scrolling temporarily
                                                                // Make your changes to the DataGridView


                        gBatentes.DataSource = null;
                        gBatentes.DataSource = dt;
                        gBatentes.AutoGenerateColumns = true;
                        gBatentes.AutoResizeColumns();
                        gBatentes.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
                        Cursor.Current = Cursors.Default;

                        gBatentes.AllowUserToOrderColumns = true;
                        gBatentes.AllowUserToOrderColumns = true;
                        gBatentes.AllowUserToResizeColumns = true;

                        gBatentes.ScrollBars = ScrollBars.Both; // Re-enable scrolling
                    }
                    catch (Exception ex)
                    {
                        //  MessageBox.Show("Erro ao capturar batente: " + ex.Message, "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    }

                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Erro ao capturar batente: " + ex.Message, "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        /// <summary>
        /// [2026-09-03 - RONALDO FAJAN] Recarrega os paineis inferiores (Operacoes,
        /// Ciclos Produtivos/Improdutivos e foto) para a ordem da linha selecionada.
        /// So refaz as consultas quando a ordem/operacao muda - antes o SelectionChanged
        /// disparava tres chamadas ao servico a cada troca de celula.
        /// </summary>
        private void AtualizaDetalhesOrdem(bool forcar = false)
        {
            if (gAbertas.Rows.Count == 0 || gAbertas.CurrentRow == null)
            {
                vCHAVE_DETALHE = null;
                return;
            }

            string chave = gAbertas["Ordem", gAbertas.CurrentRow.Index].Value + "|" +
                           gAbertas["PLF_IN_SQOPERACAO", gAbertas.CurrentRow.Index].Value;

            if (!forcar && chave.Equals(vCHAVE_DETALHE))
            {
                return;
            }
            vCHAVE_DETALHE = chave;

            GetOperacoesOrdem();
            GetCiclosOrdem();
            GetFotoProdutoOrdAb();
        }

        private void GetOperacoesOrdem()
        {
            txtNarrativa.Text = "";
            
            string ordem = "0";
            if (gAbertas.Rows.Count > 0)
            {
                txtNarrativa.Text = gAbertas["PRO_ST_NARRATIVA", gAbertas.CurrentRow.Index].Value.ToString();
                ordem = gAbertas["Ordem", gAbertas.CurrentRow.Index].Value.ToString();
            }
            try
            {
                Cursor.Current = Cursors.WaitCursor;
                Controller ct = new Controller();
                DataTable dt = ct.GetOperacoesOrdem(ordem);

                gOperacoes.DataSource = dt;
                gOperacoes.AutoGenerateColumns = true;
                gOperacoes.AutoResizeColumns();
                gOperacoes.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
                Cursor.Current = Cursors.Default;

                gOperacoes.AllowUserToOrderColumns = true;
                gOperacoes.AllowUserToOrderColumns = true;
                gOperacoes.AllowUserToResizeColumns = true;

                gOperacoes.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.DisableResizing;
                gOperacoes.ColumnHeadersHeight = 30; // ou o valor que você quiser
            }
            catch (Exception ex)
            {
                MessageBox.Show("Erro ao capturar operações das ordens: " + ex.Message, "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }

        private void GetCiclosOrdem()
        {
            string ordem = "0";
            string org = "0";
            string seq_oper = "0";
            string fil = "0";
            string seq = "0";
            if (gAbertas.Rows.Count > 0)
            {
                ordem = gAbertas["Ordem", gAbertas.CurrentRow.Index].Value.ToString();
                seq_oper = gAbertas["PLF_IN_SQOPERACAO", gAbertas.CurrentRow.Index].Value.ToString();
                org = gAbertas["ORG_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString();
                fil = gAbertas["FIL_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString();
                seq = gAbertas["ORD_SEQ_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString();
            }
            try
            {
                Cursor.Current = Cursors.WaitCursor;
                Controller ct = new Controller();
                DataTable dt = ct.GetCiclosOrdem(org, seq, fil, ordem, seq_oper, cmbCentros.SelectedValue.ToString());

                gCiclosProdutivos.DataSource = dt;
                gCiclosProdutivos.AutoGenerateColumns = true;
                gCiclosProdutivos.AutoResizeColumns();
                gCiclosProdutivos.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
                gCiclosProdutivos.Columns["APO_IN_SEQUENCIA"].Visible = false;
                Cursor.Current = Cursors.Default;

                gCiclosProdutivos.AllowUserToOrderColumns = true;
                gCiclosProdutivos.AllowUserToOrderColumns = true;
                gCiclosProdutivos.AllowUserToResizeColumns = true;
            }
            catch (Exception ex)
            {
                MessageBox.Show("Erro ao capturar ciclos produtivos: " + ex.Message, "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }


        private void frmPrincipal_Load(object sender, EventArgs e)
        {
            // Ocultar os subitens do menu Imprimir
            eanToolStripMenuItem.Visible = false;
            estoqueToolStripMenuItem.Visible = false;
            seloToolStripMenuItem.Visible = false;

            // Carregar impressoras
            cmbImpressoras.Width = 250;
            cmbImpressoras.Location = new Point(10, 10); // ajuste conforme layout
            cmbImpressoras.DropDownStyle = ComboBoxStyle.DropDownList;
            cmbImpressoras.DataSource = Controller.ConfigHelper.GetImpressorasDisponiveis();

            this.Controls.Add(cmbImpressoras);

            this.gAbertas.CellMouseDown += new DataGridViewCellMouseEventHandler(this.gAbertas_CellMouseDown);


        }


        private void frmPrincipal_Shown(object sender, EventArgs e)
        {
            //GetAcompanhamento();





            // Obtém o valor do arquivo site.txt
            ExibeOrdensFila = false;// ConfigHelper.GetSiteValue("ORDENS_FILA") == "S" ? true : false;

            tabControl1.TabPages.Remove(tpEstoque);
            tabControl1.TabPages.Remove(tpProduto);

            pnOrdensFila.Visible = ExibeOrdensFila;

            tcItensRessup.TabPages.Remove(tpItensRessupReceb);
            tcItensRessup.TabPages.Remove(tpItensRessupEnvia);
            tcItensRessup.TabPages.Add(tpItensRessupEnvia);

            //[2026-12-01 - RONALDO FAJAN] versao no titulo (AssemblyInfo; ver CHANGELOG.md)
            Version vVERSAO = System.Reflection.Assembly.GetExecutingAssembly().GetName().Version;
            this.Text = $"Principal | *****Usuário: {Usuario.Nome}***** | v{vVERSAO.Major}.{vVERSAO.Minor}.{vVERSAO.Build}";

            pnOrdensFila.Width = (int)(this.Width / 2) - 10;
            pnCiclosProdutivos.Width = (int)(this.Width / 2) - 10;
            pnItensFaltantes.Visible = false;

            //[2026-09-03 - RONALDO FAJAN] Padronizacao visual de todas as grids da tela
            PadronizaGrids(this);

            GetSetores();
            GetSetoresApt();
            GetCentros();
            this.KeyPreview = true;
            // GetRessuprimento();


        }

        #region [2026-09-03 - RONALDO FAJAN] Estatisticas > Paradas

        private void tcEstatisticas_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (tcEstatisticas.SelectedTab == tpParadas)
            {
                CarregaParadas();
            }
            else if (tcEstatisticas.SelectedTab == tpDesempenho)
            {
                CarregaEstatisticas();
            }
            else if (tcEstatisticas.SelectedTab == tpAcompProducao)
            {
                CarregaPainelProducao();
            }
        }

        private void btnAtualizarParadas_Click(object sender, EventArgs e)
        {
            CarregaParadas();
        }

        /// <summary>
        /// [2026-09-03 - RONALDO FAJAN] Paradas dos ultimos 30 dias, por setor / motivo /
        /// operador, com os graficos de tempo por motivo (empilhado por setor) e por centro
        /// de trabalho.
        ///
        /// Escopo: a parada NAO tem vinculo com ordem - ela e apontada contra o centro de
        /// trabalho e sai com ORD_IN_CODIGO = 0. Por isso o recorte "ordens abertas" e
        /// aplicado no centro: so entram paradas dos centros que hoje tem ordem aberta com
        /// trabalho a fazer, ou seja, os centros que aparecem no aplicativo.
        /// </summary>
        //[2026-12-02 - RONALDO FAJAN] v1.1.0 - cargas das estatisticas em segundo plano (async): a janela continua
        //respondendo enquanto a API responde; botao Atualizar desligado e trava contra carga dupla
        private bool vPARADAS_CARREGANDO;
        private bool vESTAT_CARREGANDO;

        private async void CarregaParadas()
        {
            if (vPARADAS_CARREGANDO)
            {
                return;
            }
            vPARADAS_CARREGANDO = true;
            string vTITULO = lblParadasTitulo.Text;
            try
            {
                btnAtualizarParadas.Enabled = false;
                lblParadasTitulo.Text = "Paradas dos ultimos 30 dias  -  carregando...";

                Controller ct = new Controller();
                //as duas consultas em paralelo, fora da thread da tela
                Task<DataTable> tSetor = Task.Run(() => ct.GetParadasSetor());
                Task<DataTable> tCT    = Task.Run(() => ct.GetParadasCT());
                await Task.WhenAll(tSetor, tCT);
                if (IsDisposed)
                {
                    return;
                }

                //---------------------------------------------------------------- grid
                DataTable dt = tSetor.Result;
                LimpaSetorRepetido(dt);

                gParadas.DataSource = dt;
                gParadas.AutoGenerateColumns = true;

                if (gParadas.Columns.Contains("TIPO_LINHA"))
                {
                    gParadas.Columns["TIPO_LINHA"].Visible = false;
                }
                if (gParadas.Columns.Contains("CEL_IN_CODIGO"))
                {
                    gParadas.Columns["CEL_IN_CODIGO"].Visible = false;
                }
                if (gParadas.Columns.Contains("Minutos"))
                {
                    gParadas.Columns["Minutos"].Visible = false;
                }

                AplicaPadraoGrid(gParadas);

                gParadas.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;

                foreach (DataGridViewColumn col in gParadas.Columns)
                {
                    if (!col.Visible)
                    {
                        continue;
                    }

                    if (col.Name.Equals("Setor") || col.Name.Equals("Motivo") || col.Name.Equals("Operador"))
                    {
                        col.FillWeight = 24;
                        col.DefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleLeft;
                    }
                    else
                    {
                        col.FillWeight = 12;
                        col.DefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleCenter;
                        col.HeaderCell.Style.Alignment = DataGridViewContentAlignment.MiddleCenter;
                    }

                    col.SortMode = DataGridViewColumnSortMode.NotSortable;
                }

                this.gParadas.CellFormatting -= new DataGridViewCellFormattingEventHandler(this.gParadas_CellFormatting);
                this.gParadas.CellFormatting += new DataGridViewCellFormattingEventHandler(this.gParadas_CellFormatting);

                //------------------------------------------------------------- graficos
                DataTable dtCT = tCT.Result;
                MontaGraficoParadasMotivo(dtCT);
                MontaGraficoParadasCT(dtCT);

                lblParadasTitulo.Text = "Paradas dos ultimos 30 dias  -  " +
                                        DateTime.Now.ToString("dd/MM/yyyy HH:mm");
            }
            catch (Exception ex)
            {
                if (IsDisposed)
                {
                    return;
                }
                lblParadasTitulo.Text = vTITULO;
                Exception vEX = ex is AggregateException && ex.InnerException != null ? ex.InnerException : ex;
                MessageBox.Show("Erro ao carregar as paradas: " + vEX.Message,
                                "CCSTecno", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
            finally
            {
                vPARADAS_CARREGANDO = false;
                if (!btnAtualizarParadas.IsDisposed)
                {
                    btnAtualizarParadas.Enabled = true;
                }
            }
        }

        /// <summary>Mesmo destaque da grid de desempenho: subtotal de setor e total geral.</summary>
        private void gParadas_CellFormatting(object sender, DataGridViewCellFormattingEventArgs e)
        {
            try
            {
                string tipo = gParadas["TIPO_LINHA", e.RowIndex].Value.ToString();

                if (tipo.Equals("T"))
                {
                    e.CellStyle.BackColor = Color.FromArgb(225, 230, 236);
                    e.CellStyle.ForeColor = Color.FromArgb(30, 45, 60);
                    e.CellStyle.SelectionBackColor = Color.FromArgb(190, 200, 212);
                    e.CellStyle.SelectionForeColor = Color.Black;
                    e.CellStyle.Font = new Font(gParadas.Font, FontStyle.Bold);
                }
                else if (tipo.Equals("G"))
                {
                    e.CellStyle.BackColor = Color.FromArgb(52, 73, 94);
                    e.CellStyle.ForeColor = Color.White;
                    e.CellStyle.SelectionBackColor = Color.FromArgb(52, 73, 94);
                    e.CellStyle.SelectionForeColor = Color.White;
                    e.CellStyle.Font = new Font(gParadas.Font, FontStyle.Bold);
                }
            }
            catch (Exception)
            {

            }
        }

        /// <summary>
        /// Tempo total por MOTIVO, empilhado por SETOR - responde "o que mais para a fabrica".
        /// </summary>
        private void MontaGraficoParadasMotivo(DataTable dtCT)
        {
            chParadasMotivo.Series.Clear();
            chParadasMotivo.ChartAreas.Clear();
            chParadasMotivo.Legends.Clear();
            chParadasMotivo.Titles.Clear();
            chParadasMotivo.BackColor = Color.White;

            System.Windows.Forms.DataVisualization.Charting.ChartArea area =
                new System.Windows.Forms.DataVisualization.Charting.ChartArea("area");
            area.AxisX.Interval = 1;
            area.AxisX.LabelStyle.Angle = -30;
            area.AxisX.MajorGrid.Enabled = false;
            area.AxisY.Title = "Horas paradas";
            area.AxisY.MajorGrid.LineColor = Color.FromArgb(232, 236, 240);
            chParadasMotivo.ChartAreas.Add(area);

            System.Windows.Forms.DataVisualization.Charting.Legend lg =
                new System.Windows.Forms.DataVisualization.Charting.Legend("lg");
            lg.Docking = System.Windows.Forms.DataVisualization.Charting.Docking.Top;
            chParadasMotivo.Legends.Add(lg);

            chParadasMotivo.Titles.Add("Tempo de parada por motivo (empilhado por setor)");

            //motivos ordenados pelo tempo total, limitados aos 12 maiores
            List<string> motivos = TopChaves(dtCT, "Motivo", 12);
            List<string> setores = ChavesDistintas(dtCT, "Setor");

            Color[] paleta = new Color[] { Color.FromArgb(52,73,94),  Color.FromArgb(178,34,34),
                                           Color.FromArgb(230,145,56), Color.FromArgb(70,130,180),
                                           Color.FromArgb(46,139,87),  Color.FromArgb(128,100,162),
                                           Color.FromArgb(150,150,150) };
            int iCor = 0;

            foreach (string setor in setores)
            {
                System.Windows.Forms.DataVisualization.Charting.Series s =
                    new System.Windows.Forms.DataVisualization.Charting.Series(setor);
                s.ChartType = System.Windows.Forms.DataVisualization.Charting.SeriesChartType.StackedColumn;
                s.ChartArea = area.Name;
                s.Legend = lg.Name;
                s.Color = paleta[iCor % paleta.Length];
                iCor++;

                foreach (string motivo in motivos)
                {
                    double horas = SomaMinutos(dtCT, "Setor", setor, "Motivo", motivo) / 60.0;
                    s.Points.AddXY(motivo, Math.Round(horas, 1));
                }

                chParadasMotivo.Series.Add(s);
            }
        }

        /// <summary>
        /// Tempo total por CENTRO DE TRABALHO - responde "onde a fabrica mais para".
        /// </summary>
        private void MontaGraficoParadasCT(DataTable dtCT)
        {
            chParadasCT.Series.Clear();
            chParadasCT.ChartAreas.Clear();
            chParadasCT.Legends.Clear();
            chParadasCT.Titles.Clear();
            chParadasCT.BackColor = Color.White;

            System.Windows.Forms.DataVisualization.Charting.ChartArea area =
                new System.Windows.Forms.DataVisualization.Charting.ChartArea("area");
            area.AxisX.Interval = 1;
            area.AxisX.MajorGrid.Enabled = false;
            area.AxisY.Title = "Horas paradas";
            area.AxisY.MajorGrid.LineColor = Color.FromArgb(232, 236, 240);
            chParadasCT.ChartAreas.Add(area);

            chParadasCT.Titles.Add("Tempo de parada por centro de trabalho");

            System.Windows.Forms.DataVisualization.Charting.Series s =
                new System.Windows.Forms.DataVisualization.Charting.Series("Horas");
            s.ChartType = System.Windows.Forms.DataVisualization.Charting.SeriesChartType.Bar;
            s.ChartArea = area.Name;
            s.Color = Color.FromArgb(70, 130, 180);
            s.IsValueShownAsLabel = true;

            //os 15 centros com mais tempo parado, do menor para o maior (barra horizontal)
            List<string> centros = TopChaves(dtCT, "Centro de Trabalho", 15);
            centros.Reverse();

            foreach (string centro in centros)
            {
                double horas = SomaMinutos(dtCT, "Centro de Trabalho", centro, null, null) / 60.0;
                s.Points.AddXY(centro, Math.Round(horas, 1));
            }

            chParadasCT.Series.Add(s);
        }

        /// <summary>Chaves distintas de uma coluna, na ordem em que aparecem.</summary>
        private List<string> ChavesDistintas(DataTable dt, string coluna)
        {
            List<string> lista = new List<string>();

            foreach (DataRow r in dt.Rows)
            {
                string v = r[coluna].ToString();
                if (!lista.Contains(v))
                {
                    lista.Add(v);
                }
            }

            return lista;
        }

        /// <summary>As N chaves com maior tempo total de parada.</summary>
        private List<string> TopChaves(DataTable dt, string coluna, int quantas)
        {
            Dictionary<string, double> soma = new Dictionary<string, double>();

            foreach (DataRow r in dt.Rows)
            {
                string v = r[coluna].ToString();
                double m = Convert.ToDouble(r["Minutos"]);

                if (soma.ContainsKey(v))
                {
                    soma[v] = soma[v] + m;
                }
                else
                {
                    soma.Add(v, m);
                }
            }

            List<string> chaves = new List<string>(soma.Keys);

            chaves.Sort(delegate(string a, string b) { return soma[b].CompareTo(soma[a]); });

            if (chaves.Count > quantas)
            {
                chaves = chaves.GetRange(0, quantas);
            }

            return chaves;
        }

        /// <summary>Soma os minutos filtrando por uma ou duas colunas.</summary>
        private double SomaMinutos(DataTable dt, string col1, string val1, string col2, string val2)
        {
            double total = 0;

            foreach (DataRow r in dt.Rows)
            {
                if (!r[col1].ToString().Equals(val1))
                {
                    continue;
                }

                if (col2 != null && !r[col2].ToString().Equals(val2))
                {
                    continue;
                }

                total = total + Convert.ToDouble(r["Minutos"]);
            }

            return total;
        }

        #endregion

        #region [2026-09-03 - RONALDO FAJAN] Aba Estatisticas

        private void tabControl1_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (tabControl1.SelectedTab == tpEstatisticas)
            {
                //[2026-09-03 - RONALDO FAJAN] Recarrega a opcao do menu que estiver aberta
                tcEstatisticas_SelectedIndexChanged(sender, e);
            }
        }

        private void btnAtualizarEstat_Click(object sender, EventArgs e)
        {
            CarregaEstatisticas();
        }

        /// <summary>
        /// [2026-09-03 - RONALDO FAJAN] Carrega a carga por centro de trabalho
        /// (CCS_PCK_APONTAMENTO.P_GET_ESTATISTICA_CT) na grid e no grafico.
        /// </summary>
        private async void CarregaEstatisticas()
        {
            if (vESTAT_CARREGANDO)
            {
                return;
            }
            vESTAT_CARREGANDO = true;
            string vTITULO = lblEstatTitulo.Text;
            try
            {
                btnAtualizarEstat.Enabled = false;
                lblEstatTitulo.Text = "Carga por Centro de Trabalho  -  carregando...";

                Controller ct = new Controller();
                DataTable dt = await Task.Run(() => ct.GetEstatisticaCT());
                if (IsDisposed)
                {
                    return;
                }

                //[2026-09-03 - RONALDO FAJAN] Agrupamento por setor: a consulta ja devolve
                //o subtotal de cada setor e o total geral (TIPO_LINHA T e G). Aqui o nome do
                //setor e apagado nas linhas repetidas, para a leitura ficar em blocos.
                LimpaSetorRepetido(dt);

                gEstatisticas.DataSource = dt;
                gEstatisticas.AutoGenerateColumns = true;

                if (gEstatisticas.Columns.Contains("TIPO_LINHA"))
                {
                    gEstatisticas.Columns["TIPO_LINHA"].Visible = false;
                }
                if (gEstatisticas.Columns.Contains("CEL_IN_CODIGO"))
                {
                    gEstatisticas.Columns["CEL_IN_CODIGO"].Visible = false;
                }
                if (gEstatisticas.Columns.Contains("MAQ_IN_CODIGO"))
                {
                    gEstatisticas.Columns["MAQ_IN_CODIGO"].Visible = false;
                }
                //[2026-09-03 - RONALDO FAJAN] A grid ficava encolhida a esquerda, com um vazio
                //enorme a direita. Em modo Fill as colunas dividem toda a largura disponivel,
                //com peso maior para os dois campos de texto.
                gEstatisticas.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;

                foreach (DataGridViewColumn col in gEstatisticas.Columns)
                {
                    if (!col.Visible)
                    {
                        continue;
                    }

                    if (col.Name.Equals("Setor") || col.Name.Equals("Centro de Trabalho"))
                    {
                        col.FillWeight = 22;
                        col.DefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleLeft;
                    }
                    else
                    {
                        //numeros centralizados, cabecalho junto
                        col.FillWeight = 11;
                        col.DefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleCenter;
                        col.HeaderCell.Style.Alignment = DataGridViewContentAlignment.MiddleCenter;
                    }
                }

                AplicaPadraoGrid(gEstatisticas);

                //com subtotais no meio, deixar o usuario ordenar embaralharia os grupos
                foreach (DataGridViewColumn col in gEstatisticas.Columns)
                {
                    col.SortMode = DataGridViewColumnSortMode.NotSortable;
                }

                this.gEstatisticas.CellFormatting -= new DataGridViewCellFormattingEventHandler(this.gEstatisticas_CellFormatting);
                this.gEstatisticas.CellFormatting += new DataGridViewCellFormattingEventHandler(this.gEstatisticas_CellFormatting);

                MontaRelogios(dt);

                lblEstatTitulo.Text = "Carga por Centro de Trabalho  -  " +
                                      DateTime.Now.ToString("dd/MM/yyyy HH:mm");
            }
            catch (Exception ex)
            {
                if (IsDisposed)
                {
                    return;
                }
                lblEstatTitulo.Text = vTITULO;
                MessageBox.Show("Erro ao carregar as estatisticas: " + ex.Message,
                                "CCSTecno", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
            finally
            {
                vESTAT_CARREGANDO = false;
                if (!btnAtualizarEstat.IsDisposed)
                {
                    btnAtualizarEstat.Enabled = true;
                }
            }
        }

        /// <summary>
        /// [2026-09-03 - RONALDO FAJAN] Identifica o que cada mostrador representa, para a
        /// moldura e o tamanho mudarem conforme o nivel: geral, setor ou centro de trabalho.
        /// </summary>
        private enum TipoRelogio
        {
            Geral,
            Setor,
            Ct
        }

        /// <summary>
        /// [2026-09-03 - RONALDO FAJAN] Painel de mostradores do INDICE DE ATRASO: das ordens
        /// abertas (100%), quantas estao atrasadas. Organizado em tres niveis:
        ///   1. TOTAL GERAL  - moldura escura e grossa, sozinho na primeira linha;
        ///   2. cada SETOR   - faixa com o nome do setor e, logo apos, o mostrador do setor
        ///                     com moldura azul-aco;
        ///   3. os CENTROS   - mostradores menores, moldura fina, agrupados sob o seu setor.
        /// Setores e centros vem ordenados do pior para o melhor indice.
        /// </summary>
        private void MontaRelogios(DataTable dt)
        {
            flpRelogios.SuspendLayout();

            foreach (Control c in flpRelogios.Controls)
            {
                c.Dispose();
            }
            flpRelogios.Controls.Clear();

            //---------------------------------------------------------------- total geral
            DataRow[] geral = dt.Select("TIPO_LINHA = 'G'");

            if (geral.Length > 0)
            {
                Control tGeral = CriaRelogio("TOTAL GERAL",
                                             Convert.ToInt32(geral[0]["Atrasadas"]),
                                             Convert.ToInt32(geral[0]["Abertas"]),
                                             TipoRelogio.Geral);
                flpRelogios.Controls.Add(tGeral);
                flpRelogios.SetFlowBreak(tGeral, true);
            }

            //------------------------------------------------------------------- por setor
            DataRow[] setores = dt.Select("TIPO_LINHA = 'T'");
            Array.Sort(setores, new Comparison<DataRow>(ComparaIndiceAtraso));

            foreach (DataRow setor in setores)
            {
                string nomeSetor = setor["Setor"].ToString();
                int    atrSetor  = Convert.ToInt32(setor["Atrasadas"]);
                int    abrSetor  = Convert.ToInt32(setor["Abertas"]);

                Control faixa = CriaFaixaSetor(nomeSetor, atrSetor, abrSetor);
                flpRelogios.Controls.Add(faixa);
                flpRelogios.SetFlowBreak(faixa, true);

                Control tSetor = CriaRelogio("SETOR - " + nomeSetor, atrSetor, abrSetor, TipoRelogio.Setor);
                flpRelogios.Controls.Add(tSetor);

                DataRow[] centros = dt.Select("TIPO_LINHA = 'D' AND CEL_IN_CODIGO = " +
                                              setor["CEL_IN_CODIGO"].ToString() + " AND Abertas > 0");
                Array.Sort(centros, new Comparison<DataRow>(ComparaIndiceAtraso));

                Control ultimo = tSetor;

                foreach (DataRow ct in centros)
                {
                    ultimo = CriaRelogio(ct["Centro de Trabalho"].ToString(),
                                         Convert.ToInt32(ct["Atrasadas"]),
                                         Convert.ToInt32(ct["Abertas"]),
                                         TipoRelogio.Ct);
                    flpRelogios.Controls.Add(ultimo);
                }

                //fecha a linha para o proximo setor comecar do inicio
                flpRelogios.SetFlowBreak(ultimo, true);
            }

            AjustaLarguraFaixas();
            flpRelogios.ResumeLayout();
        }

        /// <summary>Ordena do maior para o menor indice de atraso.</summary>
        private int ComparaIndiceAtraso(DataRow a, DataRow b)
        {
            double pa = Convert.ToDouble(a["Abertas"]) > 0
                      ? Convert.ToDouble(a["Atrasadas"]) / Convert.ToDouble(a["Abertas"]) : 0;
            double pb = Convert.ToDouble(b["Abertas"]) > 0
                      ? Convert.ToDouble(b["Atrasadas"]) / Convert.ToDouble(b["Abertas"]) : 0;

            return pb.CompareTo(pa);
        }

        /// <summary>
        /// Faixa que abre o bloco de um setor, com o nome e o indice do setor.
        /// </summary>
        private Control CriaFaixaSetor(string nomeSetor, int atrasadas, int abertas)
        {
            double perc = abertas > 0 ? (atrasadas * 100.0) / abertas : 0;

            Panel faixa = new Panel();
            faixa.Height = 34;
            faixa.Width = LarguraFaixa();
            faixa.Margin = new Padding(6, 12, 6, 2);
            faixa.BackColor = Color.FromArgb(52, 73, 94);
            faixa.Tag = "FAIXA";

            Label lb = new Label();
            lb.AutoSize = false;
            lb.Dock = DockStyle.Fill;
            lb.TextAlign = ContentAlignment.MiddleLeft;
            lb.Padding = new Padding(10, 0, 0, 0);
            lb.ForeColor = Color.White;
            lb.Font = new Font("Microsoft Sans Serif", 11F, FontStyle.Bold);
            lb.Text = nomeSetor + "     |     " + Math.Round(perc, 0) + "% de atraso     |     " +
                      atrasadas + " atrasadas de " + abertas + " abertas";
            faixa.Controls.Add(lb);

            return faixa;
        }

        private int LarguraFaixa()
        {
            int l = flpRelogios.ClientSize.Width - 30;
            return l > 400 ? l : 1100;
        }

        /// <summary>Mantem as faixas de setor ocupando a largura toda quando a tela muda de tamanho.</summary>
        private void AjustaLarguraFaixas()
        {
            foreach (Control c in flpRelogios.Controls)
            {
                if (c.Tag != null && c.Tag.ToString().Equals("FAIXA"))
                {
                    c.Width = LarguraFaixa();
                }
            }
        }

        private void flpRelogios_Resize(object sender, EventArgs e)
        {
            AjustaLarguraFaixas();
        }

        /// <summary>
        /// Rosca com a fatia de atraso destacada e o percentual no centro.
        /// Verde ate 20%, laranja ate 50%, vermelho acima disso. A moldura identifica o
        /// nivel: escura e grossa no total geral, azul-aco no setor, fina no centro.
        /// </summary>
        private System.Windows.Forms.DataVisualization.Charting.Chart CriaRelogio(
            string titulo, int atrasadas, int abertas, TipoRelogio tipo)
        {
            double perc = abertas > 0 ? (atrasadas * 100.0) / abertas : 0;

            Color cor = Color.FromArgb(46, 139, 87);
            if (perc >= 50)
            {
                cor = Color.FromArgb(178, 34, 34);
            }
            else if (perc >= 20)
            {
                cor = Color.FromArgb(230, 145, 56);
            }

            System.Windows.Forms.DataVisualization.Charting.Chart ch =
                new System.Windows.Forms.DataVisualization.Charting.Chart();

            //tamanho e moldura por nivel
            if (tipo == TipoRelogio.Geral)
            {
                ch.Width = 235; ch.Height = 255;
                ch.BackColor = Color.FromArgb(246, 248, 250);
                ch.BorderlineColor = Color.FromArgb(52, 73, 94);
                ch.BorderlineWidth = 3;
            }
            else if (tipo == TipoRelogio.Setor)
            {
                ch.Width = 210; ch.Height = 230;
                ch.BackColor = Color.White;
                ch.BorderlineColor = Color.FromArgb(91, 120, 150);
                ch.BorderlineWidth = 2;
            }
            else
            {
                ch.Width = 190; ch.Height = 210;
                ch.BackColor = Color.White;
                ch.BorderlineColor = Color.FromArgb(222, 226, 230);
                ch.BorderlineWidth = 1;
            }

            ch.Margin = new Padding(6);
            ch.BorderlineDashStyle = System.Windows.Forms.DataVisualization.Charting.ChartDashStyle.Solid;

            System.Windows.Forms.DataVisualization.Charting.ChartArea area =
                new System.Windows.Forms.DataVisualization.Charting.ChartArea("area");
            area.BackColor = Color.Transparent;
            area.Position.Auto = false;
            //centro do anel: X = 2 + 96/2 = 50 ; Y = 3 + 68/2 = 37
            area.Position.X = 2; area.Position.Y = 3;
            area.Position.Width = 96; area.Position.Height = 68;
            area.InnerPlotPosition.Auto = false;
            area.InnerPlotPosition.X = 0; area.InnerPlotPosition.Y = 0;
            area.InnerPlotPosition.Width = 100; area.InnerPlotPosition.Height = 100;
            ch.ChartAreas.Add(area);

            System.Windows.Forms.DataVisualization.Charting.Series s =
                new System.Windows.Forms.DataVisualization.Charting.Series("s");
            s.ChartType = System.Windows.Forms.DataVisualization.Charting.SeriesChartType.Doughnut;
            s.ChartArea = area.Name;
            s["DoughnutRadius"] = "26";
            s["PieStartAngle"]  = "270";
            //sem os rotulos "Atrasadas"/"Em dia" em volta: eles cruzavam o percentual
            s["PieLabelStyle"]  = "Disabled";
            s.BorderColor = Color.White;
            s.BorderWidth = 2;

            s.Points.AddXY("Atrasadas", atrasadas);
            s.Points[0].Color = cor;
            s.Points.AddXY("Em dia", abertas - atrasadas);
            s.Points[1].Color = Color.FromArgb(216, 222, 228);
            s.IsValueShownAsLabel = false;
            s.Points[0].Label = "";
            s.Points[1].Label = "";
            s.Points[0].LegendText = "Atrasadas";
            s.Points[1].LegendText = "Em dia";
            ch.Series.Add(s);

            //percentual no miolo: X/Y posicionam o CANTO da caixa, entao centro na mao
            System.Windows.Forms.DataVisualization.Charting.TextAnnotation pc =
                new System.Windows.Forms.DataVisualization.Charting.TextAnnotation();
            pc.Text = Math.Round(perc, 0).ToString() + "%";
            pc.Font = new Font("Microsoft Sans Serif",
                               tipo == TipoRelogio.Geral ? 19F : (tipo == TipoRelogio.Setor ? 17F : 15F),
                               FontStyle.Bold);
            pc.ForeColor = cor;
            pc.Width  = 60;
            pc.Height = 18;
            pc.X = 50 - (pc.Width  / 2);
            pc.Y = 37 - (pc.Height / 2);
            pc.Alignment = ContentAlignment.MiddleCenter;
            pc.IsSizeAlwaysRelative = true;
            ch.Annotations.Add(pc);

            //rodape: contagem na base e o nome logo acima dela
            System.Windows.Forms.DataVisualization.Charting.Title tQt =
                new System.Windows.Forms.DataVisualization.Charting.Title(
                    atrasadas + " atrasadas de " + abertas + " abertas");
            tQt.Font = new Font("Microsoft Sans Serif", 8F);
            tQt.ForeColor = Color.FromArgb(110, 120, 130);
            tQt.Docking = System.Windows.Forms.DataVisualization.Charting.Docking.Bottom;
            tQt.Alignment = ContentAlignment.MiddleCenter;
            tQt.DockingOffset = 2;
            ch.Titles.Add(tQt);

            System.Windows.Forms.DataVisualization.Charting.Title tCT =
                new System.Windows.Forms.DataVisualization.Charting.Title(titulo);
            tCT.Font = new Font("Microsoft Sans Serif",
                                tipo == TipoRelogio.Ct ? 9F : 10F, FontStyle.Bold);
            tCT.ForeColor = tipo == TipoRelogio.Ct
                          ? Color.FromArgb(52, 73, 94)
                          : Color.FromArgb(31, 51, 71);
            tCT.Docking = System.Windows.Forms.DataVisualization.Charting.Docking.Bottom;
            tCT.Alignment = ContentAlignment.MiddleCenter;
            tCT.IsDockedInsideChartArea = false;
            ch.Titles.Add(tCT);

            return ch;
        }

        /// <summary>
        /// [2026-09-03 - RONALDO FAJAN] Deixa o nome do setor apenas na primeira linha de
        /// cada grupo - o subtotal do setor fecha o bloco logo abaixo.
        /// </summary>
        private void LimpaSetorRepetido(DataTable dt)
        {
            string anterior = null;

            foreach (DataRow r in dt.Rows)
            {
                string tipo  = r["TIPO_LINHA"].ToString();
                string setor = r["Setor"].ToString();

                if (tipo.Equals("D"))
                {
                    if (setor.Equals(anterior))
                    {
                        r["Setor"] = "";
                    }
                    else
                    {
                        anterior = setor;
                    }
                }
                else
                {
                    anterior = null;
                }
            }
        }

        /// <summary>
        /// [2026-09-03 - RONALDO FAJAN] Destaca as linhas de fechamento: subtotal do setor
        /// em cinza e total geral em escuro, ambos em negrito.
        /// </summary>
        private void gEstatisticas_CellFormatting(object sender, DataGridViewCellFormattingEventArgs e)
        {
            try
            {
                string tipo = gEstatisticas["TIPO_LINHA", e.RowIndex].Value.ToString();

                if (tipo.Equals("T"))
                {
                    e.CellStyle.BackColor = Color.FromArgb(225, 230, 236);
                    e.CellStyle.ForeColor = Color.FromArgb(30, 45, 60);
                    e.CellStyle.SelectionBackColor = Color.FromArgb(190, 200, 212);
                    e.CellStyle.SelectionForeColor = Color.Black;
                    e.CellStyle.Font = new Font(gEstatisticas.Font, FontStyle.Bold);
                }
                else if (tipo.Equals("G"))
                {
                    e.CellStyle.BackColor = Color.FromArgb(52, 73, 94);
                    e.CellStyle.ForeColor = Color.White;
                    e.CellStyle.SelectionBackColor = Color.FromArgb(52, 73, 94);
                    e.CellStyle.SelectionForeColor = Color.White;
                    e.CellStyle.Font = new Font(gEstatisticas.Font, FontStyle.Bold);
                }
            }
            catch (Exception)
            {

            }
        }


        #endregion

        #region [2026-09-03 - RONALDO FAJAN] Padronizacao visual das grids

        /// <summary>
        /// Percorre a arvore de controles e aplica o mesmo padrao visual em todas as
        /// DataGridView da tela (cabecalho, zebra, selecao, alturas e bordas).
        /// </summary>
        private void PadronizaGrids(Control raiz)
        {
            foreach (Control c in raiz.Controls)
            {
                DataGridView g = c as DataGridView;

                if (g != null)
                {
                    AplicaPadraoGrid(g);
                }

                if (c.HasChildren)
                {
                    PadronizaGrids(c);
                }
            }
        }

        private void AplicaPadraoGrid(DataGridView g)
        {
            try
            {
                //moldura e fundo
                g.BorderStyle          = BorderStyle.None;
                g.BackgroundColor      = Color.White;
                g.GridColor            = Color.FromArgb(222, 226, 230);
                g.CellBorderStyle      = DataGridViewCellBorderStyle.SingleHorizontal;
                g.RowHeadersBorderStyle    = DataGridViewHeaderBorderStyle.None;
                g.ColumnHeadersBorderStyle = DataGridViewHeaderBorderStyle.None;

                //cabecalho escuro, sem o tema do Windows por cima
                g.EnableHeadersVisualStyles = false;
                g.ColumnHeadersDefaultCellStyle.BackColor          = Color.FromArgb(52, 73, 94);
                g.ColumnHeadersDefaultCellStyle.ForeColor          = Color.White;
                g.ColumnHeadersDefaultCellStyle.SelectionBackColor = Color.FromArgb(52, 73, 94);
                g.ColumnHeadersDefaultCellStyle.SelectionForeColor = Color.White;
                g.ColumnHeadersDefaultCellStyle.Font      = new Font(g.Font, FontStyle.Bold);
                g.ColumnHeadersDefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleLeft;
                g.ColumnHeadersDefaultCellStyle.Padding   = new Padding(6, 0, 6, 0);
                g.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.DisableResizing;
                g.ColumnHeadersHeight = 30;

                //linhas: altura uniforme, zebra e respiro nas celulas
                g.RowTemplate.Height = 26;
                g.RowHeadersWidth    = 26;
                g.DefaultCellStyle.Padding = new Padding(6, 0, 6, 0);
                g.AlternatingRowsDefaultCellStyle.BackColor = Color.FromArgb(245, 247, 249);

                //selecao consistente em todas as grids
                g.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
                g.MultiSelect   = false;
                g.DefaultCellStyle.SelectionBackColor = Color.FromArgb(184, 207, 229);
                g.DefaultCellStyle.SelectionForeColor = Color.Black;

                //grids da tela sao de consulta: o apontamento e feito pelas telas auxiliares.
                //Sem isso as grids mostravam a linha vazia de inclusao (o '*' no rodape).
                g.AllowUserToAddRows    = false;
                g.AllowUserToDeleteRows = false;
                g.ReadOnly              = true;

                g.AllowUserToResizeRows   = false;
                g.AllowUserToResizeColumns = true;
                g.AllowUserToOrderColumns  = true;
            }
            catch (Exception)
            {

            }
        }

        #endregion

        private void gPrincipal_CellFormatting(object sender, DataGridViewCellFormattingEventArgs e)
        {
            try
            {

                if (gFila["Falta", e.RowIndex].Value.ToString().Equals("Sim"))
                {
                    gFila.Rows[e.RowIndex].DefaultCellStyle.BackColor = Color.Tomato;
                }
                else
                {
                    gFila.Rows[e.RowIndex].DefaultCellStyle.BackColor = Color.White;
                }
            }
            catch (Exception)
            {

            }
        }

        private void cmbCentros_SelectedIndexChanged(object sender, EventArgs e)
        {
            GetOperacoes();
            if (cmbOperacoes.Items.Count <= 0)
            {
                GetOrdensFila();
                GetOrdensAbertas();
            }
        }

        //[2026-09-03 - RONALDO FAJAN] O item "Imprimir" e apenas o pai do submenu
        //(Ordem / Ean / Estoque / Selo). O Click dele abria a tela de etiqueta, entao
        //clicar no proprio "Imprimir" - que em WinForms dispara o Click alem de abrir o
        //submenu - levava para a etiqueta. O evento foi removido do Designer e o corpo
        //passou para o item "Imprimir Etiqueta", que era quem deveria abrir a tela.


        private void abrirOrdemToolStripMenuItem_Click(object sender, EventArgs e)
        {
            if (gFila.Rows.Count > 0)
            {
                if (MessageBox.Show("Deseja realmente abrir essa ordem?", "Confirme", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
                {
                    string ordem = gFila["Ordem", gFila.CurrentRow.Index].Value.ToString();
                    string produto = gFila["Id Prod", gFila.CurrentRow.Index].Value.ToString();
                    string cps = gFila["CPS_IN_CODIGO", gFila.CurrentRow.Index].Value.ToString();
                    string lis = gFila["LIS_IN_REVISAO", gFila.CurrentRow.Index].Value.ToString();

                    Controller ct = new Controller();
                    DataTable dt = ct.AbreOrdem(ordem, produto, cps, lis);
                    if (dt != null && dt.Rows.Count > 0 && dt.Columns.Contains("RETORNO"))
                    {
                        if (!dt.Rows[0]["RETORNO"].ToString().Equals("OK"))
                        {
                            MessageBox.Show(dt.Rows[0]["RETORNO"].ToString(), "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                        }
                        else
                        {
                            MessageBox.Show("Abertura de ordem realizada!", "Informação", MessageBoxButtons.OK, MessageBoxIcon.Information);
                        }
                    }
                    else
                    {
                        MessageBox.Show("Não foi possível abrir a ordem", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    }
                    GetOrdensFila();
                    GetOrdensAbertas();
                }
            }
        }

        private void btnAtualizar_Click(object sender, EventArgs e)
        {
            AtualizaGrids();
        }

        private void AtualizaGrids()
        {
            GetOrdensFila();
            GetOrdensAbertas();
        }

        private void gFila_CellClick(object sender, DataGridViewCellEventArgs e)
        {
            //GetBatente();
        }

        private void mnOrdensFila_Opening(object sender, CancelEventArgs e)
        {

        }

        private void txtBatente_TextChanged(object sender, EventArgs e)
        {

        }

        private void cmbOperacoes_SelectedIndexChanged(object sender, EventArgs e)
        {
            GetOrdensFila();
            GetOrdensAbertas();
        }

        /// <summary>
        /// [2026-09-03 - RONALDO FAJAN] Liga/desliga a exibicao das operacoes ja cumpridas.
        /// Marcado (padrao) = a tela mostra so o que tem trabalho; desmarcado = mostra
        /// tambem as cumpridas, em cinza, para o operador poder encerra-las (F3).
        /// </summary>
        private void chkOcultarCumpridas_CheckedChanged(object sender, EventArgs e)
        {
            GetOrdensAbertas();
        }

        private void gAbertas_CellClick(object sender, DataGridViewCellEventArgs e)
        {
            //[2026-09-03 - RONALDO FAJAN] Clicar na linha sempre recarrega os paineis de baixo,
            //mesmo que a linha ja estivesse selecionada (o SelectionChanged nao dispara nesse caso).
            AtualizaDetalhesOrdem(true);
        }

        private void gOperacoes_CellFormatting(object sender, DataGridViewCellFormattingEventArgs e)
        {
            try
            {

                if (gOperacoes["Sit", e.RowIndex].Value.ToString().Equals("EN"))
                {
                    gOperacoes.Rows[e.RowIndex].DefaultCellStyle.BackColor = Color.LawnGreen;
                }
                else
                {
                    gOperacoes.Rows[e.RowIndex].DefaultCellStyle.BackColor = Color.White;
                }
            }
            catch (Exception)
            {

            }
        }

        private void encerrarOperaçãoToolStripMenuItem_Click(object sender, EventArgs e)
        {

        }

        private void apontarQuantidadeToolStripMenuItem_Click(object sender, EventArgs e)
        {
            ApontarQuantidade();
        }



        private void ApontarQuantidade()
        {
            try
            {
                if (gAbertas != null && gAbertas.Rows.Count >= 0)
                {
                    frmApontaOrdem frm = new frmApontaOrdem();
                    frm.ordem = gAbertas["Ordem", gAbertas.CurrentRow.Index].Value.ToString();
                    frm.operacao = cmbOperacoes.SelectedValue.ToString();
                    frm.qtdeOrdem = gAbertas["Qtde", gAbertas.CurrentRow.Index].Value.ToString();
                    frm.qtdeApontada = gAbertas["Qtde Apontada", gAbertas.CurrentRow.Index].Value.ToString();
                    frm.operador = gAbertas["OPD_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString();
                    frm.org = gAbertas["ORG_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString();
                    frm.fil = gAbertas["FIL_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString();
                    frm.seq = gAbertas["ORD_SEQ_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString();
                    frm.seq_operacao = gAbertas["PLF_IN_SQOPERACAO", gAbertas.CurrentRow.Index].Value.ToString();
                    frm.ciclos = gAbertas["POD_RE_QTDE_CICLO", gAbertas.CurrentRow.Index].Value.ToString();
                    frm.centro = cmbCentros.SelectedValue.ToString();
                    frm.aponta_inifim = gAbertas["OPR_BO_APT_INIFIM", gAbertas.CurrentRow.Index].Value.ToString().Equals("S") ? true : false;
                    frm.ShowDialog();
                    GetOrdensAbertas();
                }
            }
            catch (Exception ex) { }
        }

        private void mnOrdensAb_Opening(object sender, CancelEventArgs e)
        {

        }

        private void encerrarAOrdemToolStripMenuItem_Click(object sender, EventArgs e)
        {
            EncerrarOperacao();
        }

        private void EncerrarOperacao()
        {
            try
            {
                if (MessageBox.Show($"Deseja realmente encerrar a ordem de numero {gAbertas["Ordem", gAbertas.CurrentRow.Index].Value.ToString()}?", "Confirme", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
                {

                    frmEscolheOperador frm = new frmEscolheOperador();
                    frm.operadorIn = gAbertas["OPD_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString();
                    frm.ShowDialog();
                    string operador = frm.operador;
                    string senha = frm.senha;

                    if (string.IsNullOrEmpty(operador) || Convert.ToInt32(operador) <= 0)
                    {
                        MessageBox.Show("Informe o operador", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                        return;
                    }

                    if (string.IsNullOrEmpty(senha))
                    {
                        MessageBox.Show("Informe a Senha", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                        return;
                    }



                    Controller con = new Controller();
                    DataTable dt = con.EncerraOrdem(
                         gAbertas["ORG_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString(),
                         gAbertas["FIL_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString(),
                         gAbertas["Ordem", gAbertas.CurrentRow.Index].Value.ToString(),
                         gAbertas["ORD_SEQ_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString(),
                         gAbertas["PLF_IN_SQOPERACAO", gAbertas.CurrentRow.Index].Value.ToString(),
                         operador, senha
                        );

                    if (!string.IsNullOrEmpty(dt.Rows[0][0].ToString()) && !dt.Rows[0][0].ToString().Equals("OK"))
                    {
                        MessageBox.Show("Falha ao encerrar operação: " + dt.Rows[0][0].ToString(), "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    }
                    else
                    {
                        MessageBox.Show("Encerramento realizado com sucesso!", "Informação", MessageBoxButtons.OK, MessageBoxIcon.Information);
                    }
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Falha ao realizar encerramento da ordem: {ex.Message}", "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void gAbertas_SelectionChanged(object sender, EventArgs e)
        {
            apontarInicioFilToolStripMenuItem.Enabled = false;

            //[2026-09-03 - RONALDO FAJAN] Guarda de nulo: a grid pode ficar vazia apos um filtro
            if (gAbertas.Rows.Count == 0 || gAbertas.CurrentRow == null)
            {
                return;
            }

            if (gAbertas["OPR_BO_APT_INIFIM", gAbertas.CurrentRow.Index].Value.ToString().Equals("S"))
            {
                apontarInicioFilToolStripMenuItem.Enabled = true;
            }

            AtualizaDetalhesOrdem();
        }

        /// <summary>
        /// [2026-09-16 - RONALDO FAJAN] Troca a imagem do PictureBox liberando a anterior.
        /// A imagem antiga nunca recebia Dispose, entao o app ia acumulando handle grafico
        /// ao longo do turno num terminal que fica o dia inteiro aberto.
        /// </summary>
        private void DefineFoto(Image pNOVA)
        {
            Image vANTERIOR = pimgFotoProdOrdAb.Image;

            pimgFotoProdOrdAb.Image = pNOVA;

            if (vANTERIOR != null && !ReferenceEquals(vANTERIOR, pNOVA))
            {
                vANTERIOR.Dispose();
            }
        }

        /// <summary>
        /// [2026-09-16 - RONALDO FAJAN] Monta a imagem a partir dos bytes devolvendo uma
        /// copia independente do stream. Image.FromStream exige que o stream continue vivo
        /// enquanto a imagem existir - o codigo anterior fechava o MemoryStream num using
        /// logo apos criar a imagem, que e a origem classica do "Generic error in GDI+".
        /// </summary>
        private Image ImagemDeBytes(byte[] pBYTES)
        {
            using (MemoryStream ms = new MemoryStream(pBYTES))
            using (Image vORIGEM = Image.FromStream(ms))
            {
                return new Bitmap(vORIGEM);
            }
        }

        private Image FotoPadrao()
        {
            try
            {
                string vCAMINHO = Application.StartupPath + "\\sem_foto.jpg";

                //ReadAllBytes em vez de Image.FromFile: o FromFile mantem o arquivo
                //travado enquanto a imagem viver.
                if (File.Exists(vCAMINHO))
                {
                    return ImagemDeBytes(File.ReadAllBytes(vCAMINHO));
                }
            }
            catch (Exception) { }

            return null;
        }

        private byte[] FotoDoCache(string pCHAVE)
        {
            byte[] vBYTES;

            return vCACHE_FOTOS.TryGetValue(pCHAVE, out vBYTES) ? vBYTES : null;
        }

        private void GuardaFotoNoCache(string pCHAVE, byte[] pBYTES)
        {
            if (vCACHE_FOTOS.ContainsKey(pCHAVE))
            {
                return;
            }

            vCACHE_FOTOS[pCHAVE] = pBYTES;
            vCACHE_FOTOS_ORDEM.Enqueue(pCHAVE);

            while (vCACHE_FOTOS_ORDEM.Count > LIMITE_CACHE_FOTOS)
            {
                vCACHE_FOTOS.Remove(vCACHE_FOTOS_ORDEM.Dequeue());
            }
        }

        public void GetFotoProdutoOrdAb()
        {
            if (gAbertas.Rows.Count <= 0 || gAbertas.CurrentRow == null)
            {
                DefineFoto(FotoPadrao());
                return;
            }

            try
            {
                string ordem = gAbertas["Ordem", gAbertas.CurrentRow.Index].Value.ToString();
                string seq_oper = gAbertas["PLF_IN_SQOPERACAO", gAbertas.CurrentRow.Index].Value.ToString();
                string org = gAbertas["ORG_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString();
                string fil = gAbertas["FIL_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString();
                string seq = gAbertas["ORD_SEQ_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString();

                //[2026-09-16 - RONALDO FAJAN] So vai na API se a foto ainda nao estiver em cache.
                string vCHAVE = org + "|" + fil + "|" + ordem + "|" + seq + "|" + seq_oper;
                byte[] vBYTES = FotoDoCache(vCHAVE);

                if (vBYTES == null)
                {
                    Cursor.Current = Cursors.WaitCursor;

                    Controller con = new Controller();
                    DataTable dt = con.GetFotoProdOrdem(org, ordem, seq_oper, fil, seq);

                    Cursor.Current = Cursors.Default;

                    if (dt != null && dt.Rows.Count > 0 && dt.Columns.Contains("FOTO")
                        && dt.Rows[0]["FOTO"] is byte[])
                    {
                        vBYTES = (byte[])dt.Rows[0]["FOTO"];
                    }

                    //Guarda tambem a ausencia de foto (array vazio), senao a ordem sem
                    //imagem seria consultada de novo a cada passagem.
                    GuardaFotoNoCache(vCHAVE, vBYTES ?? new byte[0]);
                }

                DefineFoto(vBYTES != null && vBYTES.Length > 0 ? ImagemDeBytes(vBYTES) : FotoPadrao());
            }
            catch (Exception)
            {
                DefineFoto(FotoPadrao());
            }

            Cursor.Current = Cursors.Default;
        }


        private void gFila_SelectionChanged(object sender, EventArgs e)
        {
            GetBatente();
        }

        private void txtOrdem_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                GetOrdensAbertas();
            }
        }

        private void txtProduto_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                GetOrdensAbertas();
            }
        }

        private void txtProduto_KeyPress(object sender, KeyPressEventArgs e)
        {



        }

        private void txtOrdem_KeyPress(object sender, KeyPressEventArgs e)
        {
            if (!char.IsControl(e.KeyChar) && !char.IsDigit(e.KeyChar) &&
             (e.KeyChar != '.'))
            {
                e.Handled = true;
            }

            // only allow one decimal point
            if ((e.KeyChar == '.') && ((sender as TextBox).Text.IndexOf('.') > -1))
            {
                e.Handled = true;
            }
        }

        private void txtOrdemFila_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                GetOrdensFila();
            }
        }

        private void txtOrdemFila_KeyPress(object sender, KeyPressEventArgs e)
        {
            if (!char.IsControl(e.KeyChar) && !char.IsDigit(e.KeyChar) &&
             (e.KeyChar != '.'))
            {
                e.Handled = true;
            }

            // only allow one decimal point
            if ((e.KeyChar == '.') && ((sender as TextBox).Text.IndexOf('.') > -1))
            {
                e.Handled = true;
            }
        }

        private void txtProdutoFila_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                GetOrdensFila();
            }
        }

        private void menuStrip1_ItemClicked(object sender, ToolStripItemClickedEventArgs e)
        {

        }

        private void ordemToolStripMenuItem_Click(object sender, EventArgs e)
        {

        }

        private void criarOrdemToolStripMenuItem_Click(object sender, EventArgs e)
        {
            frmNovaOrdem frm = new frmNovaOrdem();
            frm.ShowDialog();
            GetOrdensFila();
        }

        private void excluirOrdemToolStripMenuItem_Click(object sender, EventArgs e)
        {
            if (gFila.Rows.Count > 0)
            {
                string ordem = gFila["Ordem", gFila.CurrentRow.Index].Value.ToString();

                if (MessageBox.Show($"Deseja realmente excluir a ordem de número {ordem}?", "Confirme", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
                {
                    Controller con = new Controller();
                    DataTable dt = new DataTable();
                    dt = con.ExcluirOrdem(ordem);

                    if (dt.Rows[0]["RETORNO"].ToString().Equals("OK"))
                    {
                        MessageBox.Show("Ordem excluída com sucesso!", "Confirme", MessageBoxButtons.OK, MessageBoxIcon.Information);
                    }
                    else
                    {
                        MessageBox.Show(dt.Rows[0]["RETORNO"].ToString(), "Confirme", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    }
                }

                GetOrdensFila();
            }


        }

        private void txtEProduto_Leave(object sender, EventArgs e)
        {
            if (!txtEProduto.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getProduto(txtEProduto.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblEProduto.Text = dt.Rows[0]["Produto"].ToString();
                }
                else
                {
                    MessageBox.Show($"Produto da código [{txtEProduto.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    lblEProduto.Text = "";
                    txtEProduto.Text = "";
                }
            }
            else
            {
                lblEProduto.Text = "";
                txtEProduto.Text = "";
            }
        }

        private void btnEProduto_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_PRODUTO";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtEProduto.Text = result[0].ToString();
                lblEProduto.Text = result[1].ToString();
            }
        }

        private void txtEAlmoxarifado_Leave(object sender, EventArgs e)
        {
            if (!txtEAlmoxarifado.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getAlmoxarifado(txtEAlmoxarifado.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblEAlmoxarifado.Text = dt.Rows[0]["DESCRIÇÃO"].ToString();
                }
                else
                {
                    MessageBox.Show($"Almoxarifado de código [{txtEAlmoxarifado.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    lblEAlmoxarifado.Text = "";
                    txtEAlmoxarifado.Text = "";
                }
            }
            else
            {
                lblEAlmoxarifado.Text = "";
                txtEAlmoxarifado.Text = "";
            }
        }

        private void txtELocalizacao_Leave(object sender, EventArgs e)
        {
            if (!txtELocalizacao.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getLocalizacao(txtEAlmoxarifado.Text, txtELocalizacao.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblELocalizacao.Text = dt.Rows[0]["DESCRIÇÃO"].ToString();
                }
                else
                {
                    MessageBox.Show($"Localização de código [{txtELocalizacao.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    txtELocalizacao.Text = "";
                    lblELocalizacao.Text = "";
                }
            }
            else
            {
                txtELocalizacao.Text = "";
                lblELocalizacao.Text = "";
            }
        }

        private void btnEAlmoxarifado_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_ALMOXARIFADO";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtEAlmoxarifado.Text = result[0].ToString();
                lblEAlmoxarifado.Text = result[1].ToString();
            }
        }

        private void btnELocalizacao_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_LOCALIZACAO2";
            frm.p1 = txtEAlmoxarifado.Text;
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtELocalizacao.Text = result[0].ToString();
                lblELocalizacao.Text = result[1].ToString();
            }
        }

        private void btnEFiltrar_Click(object sender, EventArgs e)
        {
            GetConsultaSaldo();
        }

        private void txtTProduto_Leave(object sender, EventArgs e)
        {
            if (!txtTProduto.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getProduto(txtTProduto.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblTProduto.Text = dt.Rows[0]["Produto"].ToString();
                }
                else
                {
                    MessageBox.Show($"Produto da código [{txtTProduto.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    lblTProduto.Text = "";
                    txtTProduto.Text = "";
                }
            }
            else
            {
                lblTProduto.Text = "";
                txtTProduto.Text = "";
            }
        }

        private void txtTAlmoxarifadoOri_Leave(object sender, EventArgs e)
        {
            if (!txtTAlmoxarifadoOri.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getAlmoxarifado(txtTAlmoxarifadoOri.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblTAlmoxarifadoOri.Text = dt.Rows[0]["DESCRIÇÃO"].ToString();
                }
                else
                {
                    MessageBox.Show($"Almoxarifado de código [{txtTAlmoxarifadoOri.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    txtTAlmoxarifadoOri.Text = "";
                    lblTAlmoxarifadoOri.Text = "";
                }
            }
            else
            {
                txtTAlmoxarifadoOri.Text = "";
                lblTAlmoxarifadoOri.Text = "";
            }
        }

        private void txtTAlmoxarifadoDest_Leave(object sender, EventArgs e)
        {
            if (!txtTAlmoxarifadoDest.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getAlmoxarifado(txtTAlmoxarifadoDest.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblTAlmoxarifadoDest.Text = dt.Rows[0]["DESCRIÇÃO"].ToString();
                }
                else
                {
                    MessageBox.Show($"Almoxarifado de código [{txtTAlmoxarifadoDest.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    txtTAlmoxarifadoDest.Text = "";
                    lblTAlmoxarifadoDest.Text = "";
                }
            }
            else
            {
                txtTAlmoxarifadoDest.Text = "";
                lblTAlmoxarifadoDest.Text = "";
            }
        }

        private void txtTLocalizacaoOri_Leave(object sender, EventArgs e)
        {
            if (!txtTLocalizacaoOri.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getLocalizacao(txtTAlmoxarifadoOri.Text, txtTLocalizacaoOri.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblTLocalizacaoOri.Text = dt.Rows[0]["DESCRIÇÃO"].ToString();
                }
                else
                {
                    MessageBox.Show($"Localização de código [{txtTLocalizacaoOri.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    txtTLocalizacaoOri.Text = "";
                    lblTLocalizacaoOri.Text = "";
                }
            }
            else
            {
                txtTLocalizacaoOri.Text = "";
                lblTLocalizacaoOri.Text = "";
            }
        }

        private void txtTLocalizacaoDest_Leave(object sender, EventArgs e)
        {
            if (!txtTLocalizacaoDest.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getLocalizacao(txtTAlmoxarifadoDest.Text, txtTLocalizacaoDest.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblTLocalizacaoDest.Text = dt.Rows[0]["DESCRIÇÃO"].ToString();
                }
                else
                {
                    MessageBox.Show($"Localização de código [{txtTLocalizacaoDest.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    txtTLocalizacaoDest.Text = "";
                    lblTLocalizacaoDest.Text = "";
                }
            }
            else
            {
                txtTLocalizacaoDest.Text = "";
                lblTLocalizacaoDest.Text = "";
            }
        }

        private void btnTProduto_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_PRODUTO";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtTProduto.Text = result[0].ToString();
                lblTProduto.Text = result[1].ToString();
            }
        }

        private void btnTAlmoxarifadoOri_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_ALMOXARIFADO";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtTAlmoxarifadoOri.Text = result[0].ToString();
                lblTAlmoxarifadoOri.Text = result[1].ToString();
            }
        }

        private void btnTAlmoxarifadoDest_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_ALMOXARIFADO";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtTAlmoxarifadoDest.Text = result[0].ToString();
                lblTAlmoxarifadoDest.Text = result[1].ToString();
            }
        }

        private void btnTLocalizacaoOri_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_LOCALIZACAO2";
            frm.p1 = txtTAlmoxarifadoOri.Text;
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtTLocalizacaoOri.Text = result[0].ToString();
                lblTLocalizacaoOri.Text = result[1].ToString();
            }
        }

        private void btnTLocalizacaoDest_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_LOCALIZACAO2";
            frm.p1 = txtTAlmoxarifadoDest.Text;
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtTLocalizacaoDest.Text = result[0].ToString();
                lblTLocalizacaoDest.Text = result[1].ToString();
            }
        }

        private void gSaldoEstoque_SelectionChanged(object sender, EventArgs e)
        {
            txtTObservacao.Text = "";

            try
            {
                txtTProduto.Text = gSaldoEstoque["ID Prod", gSaldoEstoque.CurrentRow.Index].Value.ToString();
                lblTProduto.Text = gSaldoEstoque["Produto", gSaldoEstoque.CurrentRow.Index].Value.ToString();

                txtTAlmoxarifadoOri.Text = gSaldoEstoque["ALM_IN_CODIGO", gSaldoEstoque.CurrentRow.Index].Value.ToString();
                lblTAlmoxarifadoOri.Text = gSaldoEstoque["Almoxarifado", gSaldoEstoque.CurrentRow.Index].Value.ToString();

                txtTLocalizacaoOri.Text = gSaldoEstoque["LOC_IN_CODIGO", gSaldoEstoque.CurrentRow.Index].Value.ToString();
                lblTLocalizacaoOri.Text = gSaldoEstoque["Localização", gSaldoEstoque.CurrentRow.Index].Value.ToString();

                txtTQtde.Text = "0";
            }
            catch (Exception)
            {
                txtTProduto.Text = "";
                lblTProduto.Text = "";

                txtTAlmoxarifadoOri.Text = "";
                lblTAlmoxarifadoOri.Text = "";

                txtTLocalizacaoOri.Text = "";
                lblTLocalizacaoOri.Text = "";


                txtTQtde.Text = "0";
            }
        }

        private void btnConfirmaTransf_Click(object sender, EventArgs e)
        {
            if (MessageBox.Show("Confirma tranferência?", "Confirme", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();

                string amxOri = txtTAlmoxarifadoOri.Text;
                string locOri = txtTLocalizacaoOri.Text;


                string amxDest = txtTAlmoxarifadoDest.Text;
                string locDest = txtTLocalizacaoDest.Text;

                string produto = txtTProduto.Text;
                string qtde = txtTQtde.Text;
                string obs = txtTObservacao.Text;



                dt = con.MovimentaEstoque(amxOri, locOri, amxDest, locDest, produto, qtde, obs);

                if (dt != null && dt.Rows.Count > 0 && dt.Columns.Contains("RETORNO"))
                {
                    if (!dt.Rows[0]["RETORNO"].ToString().Equals("OK"))
                    {
                        MessageBox.Show(dt.Rows[0]["RETORNO"].ToString(), "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    }
                    else
                    {
                        MessageBox.Show("Transferência realizada com sucesso!", "Informação", MessageBoxButtons.OK, MessageBoxIcon.Information);
                    }
                }
                else
                {
                    MessageBox.Show("Não foi possível realizar a transferência", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                }
            }
        }

        private void txtKAlmoxarifado_Leave(object sender, EventArgs e)
        {
            if (!txtKAlmoxarifado.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getAlmoxarifado(txtKAlmoxarifado.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblKAlmoxarifado.Text = dt.Rows[0]["DESCRIÇÃO"].ToString();
                }
                else
                {
                    MessageBox.Show($"Almoxarifado de código [{txtKAlmoxarifado.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    lblKAlmoxarifado.Text = "";
                    txtKAlmoxarifado.Text = "";
                }
            }
            else
            {
                lblKAlmoxarifado.Text = "";
                txtKAlmoxarifado.Text = "";
            }
        }

        private void btnKAlmoxarifado_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_ALMOXARIFADO";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtKAlmoxarifado.Text = result[0].ToString();
                lblKAlmoxarifado.Text = result[1].ToString();
            }
        }

        private void txtKLocalizacao_Leave(object sender, EventArgs e)
        {
            if (!txtKLocalizacao.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getLocalizacao(txtKAlmoxarifado.Text, txtKLocalizacao.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblKLocalizacao.Text = dt.Rows[0]["DESCRIÇÃO"].ToString();
                }
                else
                {
                    MessageBox.Show($"Localização de código [{txtKLocalizacao.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    txtKLocalizacao.Text = "";
                    lblKLocalizacao.Text = "";
                }
            }
            else
            {
                txtKLocalizacao.Text = "";
                lblKLocalizacao.Text = "";
            }
        }

        private void btnKLocalizacao_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_LOCALIZACAO2";
            frm.p1 = txtKAlmoxarifado.Text;
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtKLocalizacao.Text = result[0].ToString();
                lblKLocalizacao.Text = result[1].ToString();
            }
        }

        private void txtKProduto_Leave(object sender, EventArgs e)
        {
            if (!txtKProduto.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getProduto(txtKProduto.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblKProduto.Text = dt.Rows[0]["Produto"].ToString();
                }
                else
                {
                    MessageBox.Show($"Produto da código [{txtKProduto.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    lblKProduto.Text = "";
                    txtKProduto.Text = "";
                }
            }
            else
            {
                lblKProduto.Text = "";
                txtKProduto.Text = "";
            }
        }

        private void btnKProduto_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_PRODUTO";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtKProduto.Text = result[0].ToString();
                lblKProduto.Text = result[1].ToString();
            }
        }

        private void txtKFiltrar_Click(object sender, EventArgs e)
        {
            GetConsultaKardex();
        }

        /// <summary>
        /// [2026-09-03 - RONALDO FAJAN] Pinta a coluna "Situação" das Ordens Alocadas:
        ///   ORDEM ENCERRADA -> vermelho/branco: o ciclo ficou aberto numa ordem ja
        ///                      encerrada ou cancelada, o operador nao consegue apontar
        ///                      o fim e a linha precisa de saneamento;
        ///   CICLO LONGO     -> laranja: ciclo aberto ha mais de 12 horas;
        ///   EM CURSO        -> azul claro: producao corrente.
        /// </summary>
        private void gAlocadas_CellFormatting(object sender, DataGridViewCellFormattingEventArgs e)
        {
            try
            {
                if (!gAlocadas.Columns[e.ColumnIndex].Name.Equals("Situação"))
                {
                    return;
                }

                string situacao = e.Value == null ? "" : e.Value.ToString();

                if (situacao.Equals("ORDEM ENCERRADA"))
                {
                    e.CellStyle.BackColor = Color.Firebrick;
                    e.CellStyle.ForeColor = Color.White;
                    e.CellStyle.SelectionBackColor = Color.Firebrick;
                    e.CellStyle.SelectionForeColor = Color.White;
                }
                else if (situacao.Equals("CICLO LONGO"))
                {
                    e.CellStyle.BackColor = Color.Orange;
                    e.CellStyle.ForeColor = Color.Black;
                    e.CellStyle.SelectionBackColor = Color.Orange;
                    e.CellStyle.SelectionForeColor = Color.Black;
                }
                else
                {
                    e.CellStyle.BackColor = Color.LightSkyBlue;
                    e.CellStyle.ForeColor = Color.Black;
                    e.CellStyle.SelectionBackColor = Color.LightSkyBlue;
                    e.CellStyle.SelectionForeColor = Color.Black;
                }

                e.CellStyle.Alignment = DataGridViewContentAlignment.MiddleCenter;
                e.CellStyle.Font = new Font(gAlocadas.Font, FontStyle.Bold);
            }
            catch (Exception)
            {

            }
        }

        private void gAbertas_CellFormatting(object sender, DataGridViewCellFormattingEventArgs e)
        {
            try
            {

                //[2026-09-03 - RONALDO FAJAN] Operacao ja cumprida (so aparece com o
                //"Ocultar cumpridas" desmarcado): cinza, para nao se confundir com
                //o que ainda tem trabalho.
                if (gAbertas["CUMPRIDA", e.RowIndex].Value.ToString().Equals("S"))
                {
                    gAbertas.Rows[e.RowIndex].DefaultCellStyle.BackColor = Color.FromArgb(224, 224, 224);
                    gAbertas.Rows[e.RowIndex].DefaultCellStyle.ForeColor = Color.FromArgb(90, 90, 90);
                    gAbertas.Rows[e.RowIndex].DefaultCellStyle.SelectionBackColor = Color.FromArgb(150, 150, 150);
                    gAbertas.Rows[e.RowIndex].DefaultCellStyle.SelectionForeColor = Color.White;
                }
                else if (gAbertas["COR", e.RowIndex].Value.ToString().Equals("V"))
                {
                    gAbertas.Rows[e.RowIndex].DefaultCellStyle.ForeColor = Color.Black;
                    gAbertas.Rows[e.RowIndex].DefaultCellStyle.BackColor = Color.LawnGreen;

                    //[2026-09-03 - RONALDO FAJAN] Mantem o verde tambem na linha selecionada:
                    //com FullRowSelect a cor de selecao cobria o verde e o operador perdia
                    //a informacao de que aquela ordem tem saldo para apontar.
                    gAbertas.Rows[e.RowIndex].DefaultCellStyle.SelectionBackColor = Color.FromArgb(60, 160, 60);
                    gAbertas.Rows[e.RowIndex].DefaultCellStyle.SelectionForeColor = Color.White;
                }
                else
                {
                    gAbertas.Rows[e.RowIndex].DefaultCellStyle.ForeColor = Color.Black;
                    gAbertas.Rows[e.RowIndex].DefaultCellStyle.BackColor = Color.White;
                    gAbertas.Rows[e.RowIndex].DefaultCellStyle.SelectionBackColor = Color.FromArgb(184, 207, 229);
                    gAbertas.Rows[e.RowIndex].DefaultCellStyle.SelectionForeColor = Color.Black;
                }
            }
            catch (Exception)
            {

            }

            //[2026-09-03 - RONALDO FAJAN] Coluna "Situação" (1a da grid): ATRASADA quando a
            //ordem esta ha mais de 1 dia em aberto - vermelho com fonte branca; senao azul claro.
            //O estilo de celula prevalece sobre o estilo da linha aplicado acima.
            try
            {
                if (gAbertas.Columns[e.ColumnIndex].Name.Equals("Situação"))
                {
                    if (e.Value != null && e.Value.ToString().Equals("ATRASADA"))
                    {
                        e.CellStyle.BackColor = Color.Firebrick;
                        e.CellStyle.ForeColor = Color.White;
                        e.CellStyle.SelectionBackColor = Color.Firebrick;
                        e.CellStyle.SelectionForeColor = Color.White;
                    }
                    else
                    {
                        e.CellStyle.BackColor = Color.LightSkyBlue;
                        e.CellStyle.ForeColor = Color.Black;
                        e.CellStyle.SelectionBackColor = Color.LightSkyBlue;
                        e.CellStyle.SelectionForeColor = Color.Black;
                    }
                    e.CellStyle.Alignment = DataGridViewContentAlignment.MiddleCenter;
                    e.CellStyle.Font = new Font(gAbertas.Font, FontStyle.Bold);
                }
            }
            catch (Exception)
            {

            }
        }

        private void txtEnProduto_Leave(object sender, EventArgs e)
        {
            if (!txtAptProduto.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getProduto(txtAptProduto.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblAptProduto.Text = dt.Rows[0]["Produto"].ToString();
                }
                else
                {
                    MessageBox.Show($"Produto da código [{txtAptProduto.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    lblAptProduto.Text = "";
                    txtAptProduto.Text = "";
                }
            }
            else
            {
                lblAptProduto.Text = "";
                txtAptProduto.Text = "";
            }
        }

        private void btnEnProduto_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_PRODUTO";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtAptProduto.Text = result[0].ToString();
                lblAptProduto.Text = result[1].ToString();
            }
        }

        private void btnEnFiltrar_Click(object sender, EventArgs e)
        {
            GetOrdensApontadas();
        }

        private void txtMAlmoxarifado_Leave(object sender, EventArgs e)
        {
            if (!txtMAlmoxarifado.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getAlmoxarifado(txtMAlmoxarifado.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblMAlmoxarifado.Text = dt.Rows[0]["DESCRIÇÃO"].ToString();
                }
                else
                {
                    MessageBox.Show($"Almoxarifado de código [{txtMAlmoxarifado.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    lblMAlmoxarifado.Text = "";
                    txtMAlmoxarifado.Text = "";
                }
            }
            else
            {
                lblMAlmoxarifado.Text = "";
                txtMAlmoxarifado.Text = "";
            }
        }

        private void txtMLocalizacao_Leave(object sender, EventArgs e)
        {
            if (!txtMLocalizacao.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getLocalizacao(txtMAlmoxarifado.Text, txtMLocalizacao.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblMLocalizacao.Text = dt.Rows[0]["DESCRIÇÃO"].ToString();
                }
                else
                {
                    MessageBox.Show($"Localização de código [{txtMLocalizacao.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    txtMLocalizacao.Text = "";
                    lblMLocalizacao.Text = "";
                }
            }
            else
            {
                txtMLocalizacao.Text = "";
                lblMLocalizacao.Text = "";
            }
        }

        private void txtMProduto_Leave(object sender, EventArgs e)
        {
            if (!txtMProduto.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getProduto(txtMProduto.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblMProduto.Text = dt.Rows[0]["Produto"].ToString();
                }
                else
                {
                    MessageBox.Show($"Produto da código [{txtMProduto.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    lblMProduto.Text = "";
                    txtMProduto.Text = "";
                }
            }
            else
            {
                lblMProduto.Text = "";
                txtMProduto.Text = "";
            }
        }

        private void btnMAlmoxarifado_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_ALMOXARIFADO";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtMAlmoxarifado.Text = result[0].ToString();
                lblMAlmoxarifado.Text = result[1].ToString();
            }
        }

        private void btnMLocalizacao_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_LOCALIZACAO2";
            frm.p1 = txtMAlmoxarifado.Text;
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtMLocalizacao.Text = result[0].ToString();
                lblMLocalizacao.Text = result[1].ToString();
            }
        }

        private void btnMProduto_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_PRODUTO";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtMProduto.Text = result[0].ToString();
                lblMProduto.Text = result[1].ToString();
            }
        }

        private void txtMLocalizacao_Enter(object sender, EventArgs e)
        {
            txtMLocalizacao.SelectAll();
        }

        private void txtKLocalizacao_Enter(object sender, EventArgs e)
        {
            txtKLocalizacao.SelectAll();
        }

        private void txtELocalizacao_Enter(object sender, EventArgs e)
        {
            txtELocalizacao.SelectAll();
        }

        private void txtTLocalizacaoOri_Enter(object sender, EventArgs e)
        {
            txtTLocalizacaoOri.SelectAll();
        }

        private void txtTLocalizacaoDest_Enter(object sender, EventArgs e)
        {
            txtTLocalizacaoDest.SelectAll();
        }

        private void btnMFiltrar_Click(object sender, EventArgs e)
        {
            GetMovimentos();
        }

        public void GetMovimentos()
        {
            try
            {
                Cursor.Current = Cursors.WaitCursor;
                string dtIni = dtMIni.Text;
                string dtFim = dtMFim.Text;
                string produto = txtMProduto.Text;
                string almoxarifado = txtMAlmoxarifado.Text;
                string localizacao = txtMLocalizacao.Text;
                string movimento = "";
                if (cmbMMovimentacao.Text.Equals("TODOS") || string.IsNullOrEmpty(cmbMMovimentacao.Text))
                    movimento = "T";
                else if (cmbMMovimentacao.Text.Equals("ENTRADA"))
                    movimento = "ED";
                else
                    movimento = "SD";

                DataTable dt = new DataTable();
                Controller ct = new Controller();
                dt = ct.GetConsultaMovimentos(dtIni, dtFim, almoxarifado, localizacao, produto, movimento);

                gMovimentos.DataSource = dt;
                gMovimentos.AutoGenerateColumns = true;
                gMovimentos.AutoResizeColumns();
                gMovimentos.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
                Cursor.Current = Cursors.Default;

                gMovimentos.AllowUserToOrderColumns = true;
                gMovimentos.AllowUserToOrderColumns = true;
                gMovimentos.AllowUserToResizeColumns = true;

                // gKardex.Columns["SALDO_INICIAL"].Visible = false;
                //  gKardex.Columns["KAR_IN_CODIGO"].Visible = false;
                /* gKardex.Columns["KAR_IN_CODIGO"].Visible = false;*/

            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Consulta Movimentos", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void produtividadeToolStripMenuItem_Click(object sender, EventArgs e)
        {
            frmRelProdutividade frm = new frmRelProdutividade();
            frm.ShowDialog();
        }

        private void txtProdutoLM_Leave(object sender, EventArgs e)
        {
            if (!txtProdutoLM.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getProduto(txtProdutoLM.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblProdutoLM.Text = dt.Rows[0]["Produto"].ToString();

                    getComposicao("0");

                }
                else
                {
                    MessageBox.Show($"Produto da código [{txtProdutoLM.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    lblProdutoLM.Text = "";
                    txtProdutoLM.Text = "";
                }
            }
            else
            {
                lblComposicaoLM.Text = "";
            }
        }

        private void getComposicao(string composicao)
        {
            if (!composicao.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getComposicao(txtProdutoLM.Text, composicao);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblComposicaoLM.Text = dt.Rows[0]["Descrição"].ToString();
                    txtComposicaoLM.Text = composicao;
                }
                else
                {
                    MessageBox.Show($"Composição de código [{composicao}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    lblComposicaoLM.Text = "";
                    txtComposicaoLM.Text = "";
                }
            }
            else
            {
                lblComposicaoLM.Text = "";
            }
        }

        private void btnProdutoLM_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_PRODUTO";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtProdutoLM.Text = result[0].ToString();
                lblProdutoLM.Text = result[1].ToString();
            }
        }

        private void txtComposicaoLM_Leave(object sender, EventArgs e)
        {
            if (!txtProdutoLM.Text.Equals(""))
            {
                getComposicao(txtComposicaoLM.Text);
            }
            else
            {
                txtComposicaoLM.Text = "";
                lblComposicaoLM.Text = "";
            }
        }

        private void btnComposicaoLM_Click(object sender, EventArgs e)
        {
            if (!txtProdutoLM.Text.Equals(""))
            {
                frmBusca frm = new frmBusca();
                frm.procedure = "P_GET_COMPOSICAO_ORDEM2";
                frm.p1 = txtProdutoLM.Text;
                frm.ShowDialog();
                var result = frm.result;
                if (result.Count > 0)
                {
                    txtComposicaoLM.Text = result[0].ToString();
                    lblComposicaoLM.Text = result[1].ToString();
                }
            }
        }

        private void GetPlanoSum()
        {
            try
            {
                if (!txtProdutoLM.Text.Equals(""))
                {
                    Cursor.Current = Cursors.WaitCursor;
                    DataTable dt = new DataTable();
                    Controller ct = new Controller();
                    dt = ct.GetPlanoSum(txtProdutoLM.Text);

                    gPlanoSum.DataSource = dt;
                    gPlanoSum.AutoGenerateColumns = true;
                    gPlanoSum.AutoResizeColumns();
                    gPlanoSum.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
                    Cursor.Current = Cursors.Default;

                    gPlanoSum.AllowUserToOrderColumns = true;
                    gPlanoSum.AllowUserToOrderColumns = true;
                    gPlanoSum.AllowUserToResizeColumns = true;

                    //  gSaldoEstoque.Columns["ALM_IN_CODIGO"].Visible = false;
                    //  gSaldoEstoque.Columns["LOC_IN_CODIGO"].Visible = false;
                }

            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Consulta de Lista de Materiais", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }

        private void GetConsultaLM()
        {
            try
            {
                if (!txtProdutoLM.Text.Equals(""))
                {
                    Cursor.Current = Cursors.WaitCursor;
                    DataTable dt = new DataTable();
                    Controller ct = new Controller();
                    dt = ct.GetListaMateriais(txtProdutoLM.Text, txtComposicaoLM.Text);

                    gListaMateriais.DataSource = dt;
                    gListaMateriais.AutoGenerateColumns = true;
                    gListaMateriais.AutoResizeColumns();
                    gListaMateriais.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
                    Cursor.Current = Cursors.Default;

                    gSaldoEstoque.AllowUserToOrderColumns = true;
                    gSaldoEstoque.AllowUserToOrderColumns = true;
                    gSaldoEstoque.AllowUserToResizeColumns = true;

                    //  gSaldoEstoque.Columns["ALM_IN_CODIGO"].Visible = false;
                    //  gSaldoEstoque.Columns["LOC_IN_CODIGO"].Visible = false;
                }

            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Consulta de Lista de Materiais", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }

        private void GetConsultaProcesso()
        {
            try
            {
                if (!txtProdutoLM.Text.Equals(""))
                {
                    Cursor.Current = Cursors.WaitCursor;
                    DataTable dt = new DataTable();
                    Controller ct = new Controller();
                    dt = ct.GetProcesso(txtProdutoLM.Text);

                    gProcesso.DataSource = dt;
                    gProcesso.AutoGenerateColumns = true;
                    gProcesso.AutoResizeColumns();
                    gProcesso.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
                    Cursor.Current = Cursors.Default;

                    gProcesso.AllowUserToOrderColumns = true;
                    gProcesso.AllowUserToOrderColumns = true;
                    gProcesso.AllowUserToResizeColumns = true;

                    //  gSaldoEstoque.Columns["ALM_IN_CODIGO"].Visible = false;
                    //  gSaldoEstoque.Columns["LOC_IN_CODIGO"].Visible = false;
                }

            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Consulta Processo", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }


        private void btnFiltrarLM_Click(object sender, EventArgs e)
        {
            GetPlanoSum();
            GetConsultaLM();
            GetConsultaProcesso();
        }

        private void imprimirToolStripMenuItem1_Click(object sender, EventArgs e)
        {
            if (gOrdensApontadas.Rows.Count > 0)
            {
                string ordem = gOrdensApontadas["Ordem", gOrdensApontadas.CurrentRow.Index].Value.ToString();
                frmRelatorio frm = new frmRelatorio();
                frm.report = "Ordem_Producao_CCS.rpt";
                List<object> valores = new List<object>();
                valores.Add(ordem);
                frm.valores = valores;
                frm.Show();
            }
        }

        private void txtRTProduto_Leave(object sender, EventArgs e)
        {
            if (!txtRTProduto.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getProduto(txtRTProduto.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblRTProduto.Text = dt.Rows[0]["Produto"].ToString();
                }
                else
                {
                    MessageBox.Show($"Produto da código [{txtRTProduto.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    lblRTProduto.Text = "";
                    txtRTProduto.Text = "";
                }
            }
            else
            {
                lblRTProduto.Text = "";
                txtRTProduto.Text = "";
            }
        }

        private void btnRTProduto_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_PRODUTO";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtRTProduto.Text = result[0].ToString();
                lblRTProduto.Text = result[1].ToString();
            }
        }

        private void txtRProduto_Leave(object sender, EventArgs e)
        {
            if (!txtRProduto.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getProduto(txtRProduto.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblRProduto.Text = dt.Rows[0]["Produto"].ToString();
                }
                else
                {
                    MessageBox.Show($"Produto da código [{txtRProduto.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    lblRProduto.Text = "";
                    txtRProduto.Text = "";
                }
            }
            else
            {
                lblRProduto.Text = "";
                txtRProduto.Text = "";
            }
        }

        private void btnRProduto_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_PRODUTO";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtRProduto.Text = result[0].ToString();
                lblRProduto.Text = result[1].ToString();
            }
        }

        private void txtRTAlmoxarifadoOri_Leave(object sender, EventArgs e)
        {
            if (!txtRTAlmoxarifadoOri.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getAlmoxarifado(txtRTAlmoxarifadoOri.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblRTAlmoxarifadoOri.Text = dt.Rows[0]["DESCRIÇÃO"].ToString();
                }
                else
                {
                    MessageBox.Show($"Almoxarifado de código [{txtRTAlmoxarifadoOri.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    txtRTAlmoxarifadoOri.Text = "";
                    lblRTAlmoxarifadoOri.Text = "";
                }
            }
            else
            {
                txtRTAlmoxarifadoOri.Text = "";
                lblRTAlmoxarifadoOri.Text = "";
            }
        }

        private void txtRTLocalizacaoOri_Leave(object sender, EventArgs e)
        {
            if (!txtRTLocalizacaoOri.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getLocalizacao(txtRTAlmoxarifadoOri.Text, txtRTLocalizacaoOri.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblRTLocalizacaoOri.Text = dt.Rows[0]["DESCRIÇÃO"].ToString();
                }
                else
                {
                    MessageBox.Show($"Localização de código [{txtRTLocalizacaoOri.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    txtRTLocalizacaoOri.Text = "";
                    lblRTLocalizacaoOri.Text = "";
                }
            }
            else
            {
                txtRTLocalizacaoOri.Text = "";
                lblRTLocalizacaoOri.Text = "";
            }
        }

        private void txtRTAlmoxarifadoDest_Leave(object sender, EventArgs e)
        {
            if (!txtRTAlmoxarifadoDest.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getAlmoxarifado(txtRTAlmoxarifadoDest.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblRTAlmoxarifadoDest.Text = dt.Rows[0]["DESCRIÇÃO"].ToString();
                }
                else
                {
                    MessageBox.Show($"Almoxarifado de código [{txtRTAlmoxarifadoDest.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    txtRTAlmoxarifadoDest.Text = "";
                    lblRTAlmoxarifadoDest.Text = "";
                }
            }
            else
            {
                txtRTAlmoxarifadoDest.Text = "";
                lblRTAlmoxarifadoDest.Text = "";
            }
        }

        private void txtRTLocalizacaoDest_Leave(object sender, EventArgs e)
        {
            if (!txtRTLocalizacaoDest.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getLocalizacao(txtRTAlmoxarifadoDest.Text, txtRTLocalizacaoDest.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblRTLocalizacaoDest.Text = dt.Rows[0]["DESCRIÇÃO"].ToString();
                }
                else
                {
                    MessageBox.Show($"Localização de código [{txtRTLocalizacaoDest.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    txtRTLocalizacaoDest.Text = "";
                    lblRTLocalizacaoDest.Text = "";
                }
            }
            else
            {
                txtRTLocalizacaoDest.Text = "";
                lblRTLocalizacaoDest.Text = "";
            }
        }

        private void btnRTAlmoxarifadoOri_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_ALMOXARIFADO";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtRTAlmoxarifadoOri.Text = result[0].ToString();
                lblRTAlmoxarifadoOri.Text = result[1].ToString();
            }
        }

        private void btnRTLocalizacaoOri_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_LOCALIZACAO2";
            frm.p1 = txtRTAlmoxarifadoOri.Text;
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtRTLocalizacaoOri.Text = result[0].ToString();
                lblRTLocalizacaoOri.Text = result[1].ToString();
            }
        }

        private void btnRTAlmoxarifadoDest_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_ALMOXARIFADO";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtRTAlmoxarifadoDest.Text = result[0].ToString();
                lblRTAlmoxarifadoDest.Text = result[1].ToString();
            }
        }

        private void btnRTLocalizacaoDest_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_LOCALIZACAO2";
            frm.p1 = txtRTAlmoxarifadoDest.Text;
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtRTLocalizacaoDest.Text = result[0].ToString();
                lblRTLocalizacaoDest.Text = result[1].ToString();
            }
        }

        private void btnRFiltrar_Click(object sender, EventArgs e)
        {
            GetRessuprimento();
        }

        private void gRessuprimento_SelectionChanged(object sender, EventArgs e)
        {
            txtRTObservacao.Text = "";

            try
            {
                txtRTProduto.Text = gRessuprimento["ID Prod", gRessuprimento.CurrentRow.Index].Value.ToString();
                lblRTProduto.Text = gRessuprimento["Produto", gRessuprimento.CurrentRow.Index].Value.ToString();

                txtRTAlmoxarifadoDest.Text = gRessuprimento["ALM_IN_CODIGO", gRessuprimento.CurrentRow.Index].Value.ToString();
                lblRTAlmoxarifadoDest.Text = gRessuprimento["Almoxarifado", gRessuprimento.CurrentRow.Index].Value.ToString();

                txtRTLocalizacaoDest.Text = gRessuprimento["LOC_IN_CODIGO", gRessuprimento.CurrentRow.Index].Value.ToString();
                lblRTLocalizacaoDest.Text = gRessuprimento["Localização", gRessuprimento.CurrentRow.Index].Value.ToString();

                txtRTQtde.Text = gRessuprimento["Ressupr.", gRessuprimento.CurrentRow.Index].Value.ToString();
            }
            catch (Exception)
            {
                txtRTProduto.Text = "";
                lblRTProduto.Text = "";

                txtRTAlmoxarifadoDest.Text = "";
                lblRTAlmoxarifadoDest.Text = "";

                txtRTLocalizacaoDest.Text = "";
                lblRTLocalizacaoDest.Text = "";


                txtRTQtde.Text = "0";
            }
        }

        private void button1_Click(object sender, EventArgs e)
        {
            if (MessageBox.Show("Confirma essa movimentação?", "Confirme", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();

                string amxOri = txtRTAlmoxarifadoOri.Text;
                string locOri = txtRTLocalizacaoOri.Text;


                string amxDest = txtRTAlmoxarifadoDest.Text;
                string locDest = txtRTLocalizacaoDest.Text;

                string produto = txtRTProduto.Text;
                string qtde = txtRTQtde.Text;
                string obs = txtRTObservacao.Text;



                dt = con.MovimentaEstoque(amxOri, locOri, amxDest, locDest, produto, qtde, obs);

                if (dt != null && dt.Rows.Count > 0 && dt.Columns.Contains("RETORNO"))
                {
                    if (!dt.Rows[0]["RETORNO"].ToString().Equals("OK"))
                    {
                        MessageBox.Show(dt.Rows[0]["RETORNO"].ToString(), "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    }
                    else
                    {
                        MessageBox.Show("Movimentação realizada com sucesso!", "Informação", MessageBoxButtons.OK, MessageBoxIcon.Information);
                    }
                }
                else
                {
                    MessageBox.Show("Não foi possível realizar a movimentação", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                }
            }
        }

        private void rbEnviar_CheckedChanged(object sender, EventArgs e)
        {
            tcItensRessup.TabPages.Remove(tpItensRessupReceb);
            tcItensRessup.TabPages.Remove(tpItensRessupEnvia);
            tcItensRessup.TabPages.Add(tpItensRessupEnvia);
            GetTransferenciasCapa();
            GetTransferenciasItens();
        }

        private void rbReceber_CheckedChanged(object sender, EventArgs e)
        {
            tcItensRessup.TabPages.Remove(tpItensRessupEnvia);
            tcItensRessup.TabPages.Remove(tpItensRessupReceb);
            tcItensRessup.TabPages.Add(tpItensRessupReceb);
            GetTransferenciasCapa();
            GetTransferenciasItens();
        }

        private void btnNovoTransfRessup_Click(object sender, EventArgs e)
        {
            frmNovaTransf frm = new frmNovaTransf();
            frm.ShowDialog();
            GetTransferenciasCapa();
            GetTransferenciasItens();
        }

        private void GetTransferenciasCapa()
        {
            try
            {
                Cursor.Current = Cursors.WaitCursor;
                DataTable dt = new DataTable();
                Controller ct = new Controller();
                dt = ct.GetTransferenciasCapa(txtDocumento.Text, rbEnviar.Checked ? "ENV" : "REC", cbEncerradasTransfRessup.Checked ? "S" : "N");

                gCapaTransfRessup.DataSource = dt;
                gCapaTransfRessup.AutoGenerateColumns = true;
                gCapaTransfRessup.AutoResizeColumns();
                // gFila.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
                Cursor.Current = Cursors.Default;

                gCapaTransfRessup.AllowUserToOrderColumns = true;
                gCapaTransfRessup.AllowUserToOrderColumns = true;
                gCapaTransfRessup.AllowUserToResizeColumns = true;

                // gCapaTransfRessup.Columns["ALM_IN_CODIGO"].Visible = false;
                // gCapaTransfRessup.Columns["LOC_IN_CODIGO"].Visible = false;

                /* txtAmxDestTransfRessup.Text = dt.Rows[0]["ALM_IN_CODIGO"].ToString();
                 lblAmxDestTransfRessup.Text = dt.Rows[0]["ALM_ST_DESCRICAO"].ToString();
                 txtLocDestTransfRessup.Text = dt.Rows[0]["LOC_IN_CODIGO"].ToString();
                 lblLocDestTransfRessup.Text = dt.Rows[0]["LOC_ST_DESCRICAO"].ToString();*/

                // gOrdensEncerradas.Columns["CPS_IN_CODIGO"].Visible = false;

                //  gCapaTransfRessup.Columns["Descrição"].Width = 200;
                //  gCapaTransfRessup.Columns["Alternativo"].Width = 130;

                gCapaTransfRessup.Columns["Descrição"].Width = 150;

            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Capa das transferências", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }

        private void GetTransferenciasItens()
        {
            try
            {
                if (gCapaTransfRessup.Rows.Count > 0)
                {
                    Controller ct = new Controller();
                    string capa = "0";
                    try
                    {

                        capa = gCapaTransfRessup["Código", gCapaTransfRessup.CurrentRow.Index].Value.ToString();
                    }
                    catch (Exception)
                    {
                        capa = "0";
                    }
                    if (rbEnviar.Checked)
                    {


                        Cursor.Current = Cursors.WaitCursor;
                        DataTable dt = new DataTable();

                        dt = ct.GetTransferenciasItens(capa, rbEnviar.Checked ? "ENV" : "REC");

                        gItensEnvioTransfRessup.DataSource = dt;
                        gItensEnvioTransfRessup.AutoGenerateColumns = true;
                        gItensEnvioTransfRessup.AutoResizeColumns();
                        // gFila.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
                        Cursor.Current = Cursors.Default;

                        gItensEnvioTransfRessup.AllowUserToOrderColumns = true;
                        gItensEnvioTransfRessup.AllowUserToOrderColumns = true;
                        gItensEnvioTransfRessup.AllowUserToResizeColumns = true;
                    }
                    else
                    {

                        gItensRecebTransfRessup.DataSource = null;
                        gItensRecebTransfRessup.Rows.Clear();

                        DataTable dt = ct.GetTransferenciasItens(capa, rbEnviar.Checked ? "ENV" : "REC");

                        // ADCIONANDO CHECKBOX DE SELEÇÃO 
                        if (!gItensRecebTransfRessup.Columns.Contains("Chk"))
                        {
                            DataGridViewCheckBoxColumn dgvCmb = new DataGridViewCheckBoxColumn();
                            dgvCmb.ValueType = typeof(bool);
                            dgvCmb.Name = "Chk";
                            dgvCmb.HeaderText = "";
                            gItensRecebTransfRessup.Columns.Add(dgvCmb);
                        }

                        gItensRecebTransfRessup.DataSource = dt;
                        gItensRecebTransfRessup.AutoGenerateColumns = true;
                        gItensRecebTransfRessup.AutoResizeColumns();
                        gItensRecebTransfRessup.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
                        // gListObras.Columns[0].CellType


                        Cursor.Current = Cursors.Default;

                        gItensRecebTransfRessup.AllowUserToOrderColumns = true;
                        gItensRecebTransfRessup.AllowUserToResizeColumns = true;
                        gItensRecebTransfRessup.AllowUserToAddRows = false;


                    }



                    //  gCapaTransfRessup.Columns["Descrição"].Width = 200;
                    //  gCapaTransfRessup.Columns["Alternativo"].Width = 130;

                }

            }
            catch (Exception ex)
            {
                //MessageBox.Show(ex.Message, "Capa das transferências", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }


        private void btnFiltrarTransfRessup_Click(object sender, EventArgs e)
        {
            GetRessuprimento2();
            GetTransferenciasCapa();
            GetTransferenciasItens();
        }

        private void txtProdutoTransfRessup_Leave(object sender, EventArgs e)
        {
            if (!txtProdutoTransfRessup.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getProduto(txtProdutoTransfRessup.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblProdutoTransfRessup.Text = dt.Rows[0]["Produto"].ToString();
                }
                else
                {
                    MessageBox.Show($"Produto da código [{txtProdutoTransfRessup.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    lblProdutoTransfRessup.Text = "";
                    txtProdutoTransfRessup.Text = "";
                }
            }
            else
            {
                lblProdutoTransfRessup.Text = "";
                txtProdutoTransfRessup.Text = "";
            }
        }

        private void btnProdutoTransfRessup_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_PRODUTO";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtProdutoTransfRessup.Text = result[0].ToString();
                lblProdutoTransfRessup.Text = result[1].ToString();
            }
        }

        private void txtAmxOriTransfRessup_Leave(object sender, EventArgs e)
        {
            if (!txtAmxOriTransfRessup.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getAlmoxarifado(txtAmxOriTransfRessup.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblAmxOriTransfRessup.Text = dt.Rows[0]["DESCRIÇÃO"].ToString();
                }
                else
                {
                    MessageBox.Show($"Almoxarifado de código [{txtAmxOriTransfRessup.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    txtAmxOriTransfRessup.Text = "";
                    lblAmxOriTransfRessup.Text = "";
                }
            }
            else
            {
                txtAmxOriTransfRessup.Text = "";
                lblAmxOriTransfRessup.Text = "";
            }
        }

        private void btnAmxOriTransfRessup_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_ALMOXARIFADO";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtAmxOriTransfRessup.Text = result[0].ToString();
                lblAmxOriTransfRessup.Text = result[1].ToString();
            }
        }

        private void txtAmxDestTransfRessup_Leave(object sender, EventArgs e)
        {
            if (!txtAmxDestTransfRessup.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getAlmoxarifado(txtAmxDestTransfRessup.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblAmxDestTransfRessup.Text = dt.Rows[0]["DESCRIÇÃO"].ToString();
                }
                else
                {
                    MessageBox.Show($"Almoxarifado de código [{txtAmxDestTransfRessup.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    txtAmxDestTransfRessup.Text = "";
                    lblAmxDestTransfRessup.Text = "";
                }
            }
            else
            {
                txtAmxDestTransfRessup.Text = "";
                lblAmxDestTransfRessup.Text = "";
            }
        }

        private void btnAmxDestTransfRessup_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_ALMOXARIFADO";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtAmxDestTransfRessup.Text = result[0].ToString();
                lblAmxDestTransfRessup.Text = result[1].ToString();
            }
        }

        private void txtLocOriTransfRessup_Leave(object sender, EventArgs e)
        {
            if (!txtLocOriTransfRessup.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getLocalizacao(txtAmxOriTransfRessup.Text, txtLocOriTransfRessup.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblLocOriTransfRessup.Text = dt.Rows[0]["DESCRIÇÃO"].ToString();
                }
                else
                {
                    MessageBox.Show($"Localização de código [{txtLocOriTransfRessup.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    txtLocOriTransfRessup.Text = "";
                    lblLocOriTransfRessup.Text = "";
                }
            }
            else
            {
                txtLocOriTransfRessup.Text = "";
                lblLocOriTransfRessup.Text = "";
            }
        }

        private void btnLocOriTransfRessup_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_LOCALIZACAO2";
            frm.p1 = txtAmxOriTransfRessup.Text;
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtLocOriTransfRessup.Text = result[0].ToString();
                lblLocOriTransfRessup.Text = result[1].ToString();
            }
        }

        private void txtLocDestTransfRessup_Leave(object sender, EventArgs e)
        {
            if (!txtLocDestTransfRessup.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getLocalizacao(txtAmxDestTransfRessup.Text, txtLocDestTransfRessup.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblLocDestTransfRessup.Text = dt.Rows[0]["DESCRIÇÃO"].ToString();
                }
                else
                {
                    MessageBox.Show($"Localização de código [{txtLocDestTransfRessup.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    txtLocDestTransfRessup.Text = "";
                    lblLocDestTransfRessup.Text = "";
                }
            }
            else
            {
                txtLocDestTransfRessup.Text = "";
                lblLocDestTransfRessup.Text = "";
            }
        }

        private void btnLocDestTransfRessup_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_LOCALIZACAO2";
            frm.p1 = txtAmxDestTransfRessup.Text;
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtLocDestTransfRessup.Text = result[0].ToString();
                lblLocDestTransfRessup.Text = result[1].ToString();
            }
        }

        private void btnCOnfirmaTransfRessup_Click(object sender, EventArgs e)
        {
            Controller con = new Controller();

            if (gCapaTransfRessup.Rows.Count > 0)
            {

                string capa = gCapaTransfRessup["Código", gCapaTransfRessup.CurrentRow.Index].Value.ToString();

                if (string.IsNullOrEmpty(txtProdutoTransfRessup.Text))
                {
                    MessageBox.Show("Informe o produto", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    txtProdutoTransfRessup.Focus();
                    return;
                }

                /*
                 * AMX E ORIGEM E DESTINO FOI PRA CAPA DA SOLICITAÇÃO
                 * if (string.IsNullOrEmpty(txtAmxDestTransfRessup.Text))
                {
                    MessageBox.Show("Informe o almoxarifado de destino", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    txtAmxDestTransfRessup.Focus();
                    return;
                }

                if (string.IsNullOrEmpty(txtAmxOriTransfRessup.Text))
                {
                    MessageBox.Show("Informe o almoxarifado de origem", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    txtAmxOriTransfRessup.Focus();
                    return;
                }

                if (string.IsNullOrEmpty(txtLocOriTransfRessup.Text))
                {
                    MessageBox.Show("Informe a localização de origem", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    txtLocOriTransfRessup.Focus();
                    return;
                }

                if (string.IsNullOrEmpty(txtLocDestTransfRessup.Text))
                {
                    MessageBox.Show("Informe a localização de destino", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    txtLocDestTransfRessup.Focus();
                    return;
                }*/

                if (string.IsNullOrEmpty(txtQtdeTransfRessup.Text))
                {
                    MessageBox.Show("Informe a quantidade", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    txtQtdeTransfRessup.Focus();
                    return;
                }



                DataTable dt = con.CrudTransfItem("0", capa, "I",
                                                  txtProdutoTransfRessup.Text, txtAmxOriTransfRessup.Text,
                                                  txtLocOriTransfRessup.Text,
                                                  txtAmxDestTransfRessup.Text,
                                                  txtLocDestTransfRessup.Text,
                                                  txtQtdeTransfRessup.Text,
                                                  txtObsTransfRessup.Text);

                if (dt != null && dt.Rows.Count > 0 && dt.Columns.Contains("RETORNO") && !dt.Rows[0]["RETORNO"].ToString().Equals("OK"))
                {
                    MessageBox.Show(dt.Rows[0]["MSG"].ToString(), "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                }

            }
            GetTransferenciasItens();
        }

        private void gCapaTransfRessup_SelectionChanged(object sender, EventArgs e)
        {
            GetTransferenciasItens();
        }

        private void excluirToolStripMenuItem_Click(object sender, EventArgs e)
        {
            if (gItensEnvioTransfRessup.Rows.Count > 0)
            {
                if (MessageBox.Show("Deseja realmente excluir?", "Confirme", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
                {
                    string id = gItensEnvioTransfRessup["Id", gItensEnvioTransfRessup.CurrentRow.Index].Value.ToString();

                    Controller con = new Controller();

                    DataTable dt = con.CrudTransfItem(id, "0", "D",
                                                  "0",
                                                  "0",
                                                  "0",
                                                  "0",
                                                  "0",
                                                  "0",
                                                  "0"
                                                );

                    if (dt != null && dt.Rows.Count > 0 && dt.Columns.Contains("RETORNO") && !dt.Rows[0]["RETORNO"].ToString().Equals("OK"))
                    {
                        MessageBox.Show(dt.Rows[0]["MSG"].ToString(), "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    }
                    GetTransferenciasItens();
                }
            }
        }

        private void btnEncerraTransfRessup_Click(object sender, EventArgs e)
        {
            if (gCapaTransfRessup.Rows.Count > 0)
            {
                if (MessageBox.Show("Deseja realmente ENVIAR essa transferência?", "Confirme", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
                {
                    string id = gCapaTransfRessup["Código", gCapaTransfRessup.CurrentRow.Index].Value.ToString();

                    Controller con = new Controller();
                    DataTable dt = con.CrudTransf(id, "", "ENV", "", "", "", "", "");

                    if (dt != null && dt.Rows.Count > 0 && dt.Columns.Contains("RETORNO"))
                    {
                        if (dt.Rows[0]["RETORNO"].ToString().Equals("OK"))
                        {
                            MessageBox.Show("Transferência realizada com sucesso!", "Informação", MessageBoxButtons.OK, MessageBoxIcon.Information);
                        }
                        else
                        {
                            MessageBox.Show(dt.Rows[0]["MSG"].ToString(), "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
                        }
                    }
                    else
                    {
                        MessageBox.Show("Falha ao realizar a transferência", "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    }
                }

                GetTransferenciasCapa();
                GetTransferenciasItens();
            }
        }

        private void tpRessuprimentoTransf_Enter(object sender, EventArgs e)
        {
            GetTransferenciasCapa();
            GetTransferenciasItens();
            GetRessuprimento2();
        }

        private void gItensRecebTransfRessup_CellLeave(object sender, DataGridViewCellEventArgs e)
        {
            this.Validate();
        }

        private void btnRecebeTransfRessup_Click(object sender, EventArgs e)
        {
            if (MessageBox.Show("Confirma o RECEBIMENTO dos itens selecionados?", "Confirme", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
            {

                // gListObras.CurrentCell.valida
                if (gItensRecebTransfRessup.RowCount > 0)
                {
                    int itens = 0;
                    string capa = gCapaTransfRessup["Código", gCapaTransfRessup.CurrentRow.Index].Value.ToString();
                    Controller con = new Controller();
                    DataTable dt = new DataTable();
                    gItensRecebTransfRessup.EndEdit();// força edição das linhas selecionadas
                    foreach (DataGridViewRow row in gItensRecebTransfRessup.Rows)
                    {
                        itens++;
                        bool isSelected = Convert.ToBoolean(row.Cells[0].Value);
                        if (isSelected == true)
                        {
                            dt = con.recebeTransferenciaitem(capa, row.Cells["Id"].Value.ToString());

                            if (dt != null && dt.Rows.Count > 0 && dt.Columns.Contains("RETORNO"))
                            {
                                if (!dt.Rows[0]["RETORNO"].ToString().Equals("OK"))
                                {
                                    MessageBox.Show(dt.Rows[0]["MSG"].ToString(), "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                                }
                            }
                            else
                            {
                                MessageBox.Show("Não foi possível realizar o RECEBIMENTO", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                            }

                        }
                    }

                    if (itens == 0)
                    {
                        MessageBox.Show("Selecione os itens que deseja receber", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    }
                    else
                    {
                        MessageBox.Show("RECEBIMENTO realizado com sucesso!", "Informação", MessageBoxButtons.OK, MessageBoxIcon.Information);
                    }

                    GetTransferenciasCapa();
                    GetTransferenciasItens();
                }
            }
        }

        private void comQuantidadesToolStripMenuItem_Click(object sender, EventArgs e)
        {
            if (gCapaTransfRessup.SelectedRows.Count > 0)
            {
                List<string> valoresSelecionados = new List<string>();
                string valor = "";
                // Itera sobre as linhas selecionadas
                foreach (DataGridViewRow linhaSelecionada in gCapaTransfRessup.SelectedRows)
                {
                    // Obtém o valor da célula da coluna desejada (substitua "NomeDaColuna" pelo nome da sua coluna)
                    valor += linhaSelecionada.Cells["Código"].Value.ToString() + ",";

                }

                valor = valor.Substring(0, valor.Length - 1); // retira ultima vitgula
                //string codigo = gCapaTransfRessup["Código", gCapaTransfRessup.CurrentRow.Index].Value.ToString();
                frmRelatorio frm = new frmRelatorio();
                frm.report = "ficha_transf_multi.rpt";
                List<object> valores = new List<object>();
                valores.Add(valor);
                valores.Add("S");
                frm.valores = valores;
                frm.Show();
            }
        }

        private void semQuantidadesToolStripMenuItem_Click(object sender, EventArgs e)
        {
            if (gCapaTransfRessup.SelectedRows.Count > 0)
            {
                List<string> valoresSelecionados = new List<string>();
                string valor = "";
                // Itera sobre as linhas selecionadas
                foreach (DataGridViewRow linhaSelecionada in gCapaTransfRessup.SelectedRows)
                {
                    // Obtém o valor da célula da coluna desejada (substitua "NomeDaColuna" pelo nome da sua coluna)
                    valor += linhaSelecionada.Cells["Código"].Value.ToString() + ",";

                }

                valor = valor.Substring(0, valor.Length - 1); // retira ultima vitgula
                //string codigo = gCapaTransfRessup["Código", gCapaTransfRessup.CurrentRow.Index].Value.ToString();
                frmRelatorio frm = new frmRelatorio();
                frm.report = "ficha_transf_multi.rpt";
                List<object> valores = new List<object>();
                valores.Add(valor);
                valores.Add("N");
                frm.valores = valores;
                frm.Show();
            }

            /*string codigo = gCapaTransfRessup["Código", gCapaTransfRessup.CurrentRow.Index].Value.ToString();
            frmRelatorio frm = new frmRelatorio();
            frm.report = "ficha_transf_multi.rpt";
            List<object> valores = new List<object>();
            valores.Add(codigo);
            valores.Add("N");
            frm.valores = valores;
            frm.Show();*/
        }

        private void gRessuprimentos2_SelectionChanged(object sender, EventArgs e)
        {
            if (rbEnviar.Checked)
            {
                try
                {
                    txtProdutoTransfRessup.Text = gRessuprimentos2["ID Prod", gRessuprimentos2.CurrentRow.Index].Value.ToString();
                    lblProdutoTransfRessup.Text = gRessuprimentos2["Produto", gRessuprimentos2.CurrentRow.Index].Value.ToString();

                    txtAmxDestTransfRessup.Text = gRessuprimentos2["ALM_IN_CODIGO", gRessuprimentos2.CurrentRow.Index].Value.ToString();
                    lblAmxDestTransfRessup.Text = gRessuprimentos2["Almoxarifado", gRessuprimentos2.CurrentRow.Index].Value.ToString();

                    txtLocDestTransfRessup.Text = gRessuprimentos2["LOC_IN_CODIGO", gRessuprimentos2.CurrentRow.Index].Value.ToString();
                    lblLocDestTransfRessup.Text = gRessuprimentos2["Localização", gRessuprimentos2.CurrentRow.Index].Value.ToString();

                    txtQtdeTransfRessup.Text = gRessuprimentos2["Ressupr.", gRessuprimentos2.CurrentRow.Index].Value.ToString();
                }
                catch (Exception)
                {
                    txtProdutoTransfRessup.Text = "";
                    lblProdutoTransfRessup.Text = "";

                    txtAmxDestTransfRessup.Text = "";
                    lblAmxDestTransfRessup.Text = "";

                    txtLocDestTransfRessup.Text = "";
                    lblLocDestTransfRessup.Text = "";


                    txtQtdeTransfRessup.Text = "0";
                }
            }
        }

        private void imprimirFichaDeInventárioToolStripMenuItem_Click(object sender, EventArgs e)
        {
            string amx = txtEAlmoxarifado.Text;
            string loc = txtELocalizacao.Text;
            frmRelatorio frm = new frmRelatorio();
            frm.report = "ficha_inventario.rpt";
            List<object> valores = new List<object>();
            valores.Add(amx);
            valores.Add(loc);
            frm.valores = valores;
            frm.Show();
        }

        private void gSaldoEstoque_CellContentClick(object sender, DataGridViewCellEventArgs e)
        {

        }

        private void textBox1_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                GetOrdensFila();
            }
        }

        private void txtCor_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                GetOrdensAbertas();
            }
        }

        private void excluirToolStripMenuItem1_Click(object sender, EventArgs e)
        {
            if (MessageBox.Show("Confirma o EXCLUSÃO dessa requisição?", "Confirme", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
            {
                try
                {
                    string capa = gCapaTransfRessup["Código", gCapaTransfRessup.CurrentRow.Index].Value.ToString();

                    Controller con = new Controller();
                    DataTable dt = con.CrudTransf(capa, "", "D", "", "", "", "", "");

                    if (dt != null && dt.Rows.Count > 0 && dt.Columns.Contains("RETORNO") && dt.Rows[0]["RETORNO"].ToString().Equals("OK"))
                    {
                        MessageBox.Show("EXCLUSÃO realizada com sucesso!", "Informação", MessageBoxButtons.OK, MessageBoxIcon.Information);
                    }
                    else
                    {
                        MessageBox.Show(dt.Rows[0]["MSG"].ToString(), "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    }

                    GetTransferenciasCapa();
                }
                catch (Exception ex)
                {
                    MessageBox.Show("Falha ao realizar EXCLUSÃO: " + ex.Message, "Erro", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                }
            }
        }

        private void produtividadeToolStripMenuItem1_Click(object sender, EventArgs e)
        {
            frmListagem frm = new frmListagem();
            frm.vTipo = "PROD";
            frm.Show();
        }

        private void paradasToolStripMenuItem_Click(object sender, EventArgs e)
        {
            frmListagem frm = new frmListagem();
            frm.vTipo = "PARADAS";
            frm.Show();
        }

        private void menuCapaTransfRessup_Opening(object sender, CancelEventArgs e)
        {

        }

        private void ordemToolStripMenuItem_Click_1(object sender, EventArgs e)
        {
            if (gAbertas.Rows.Count > 0)
            {
                string ordem = gAbertas["Ordem", gAbertas.CurrentRow.Index].Value.ToString();
                frmRelatorio frm = new frmRelatorio();
                frm.report = "Ordem_Producao_CCS.rpt";
                List<object> valores = new List<object>();
                valores.Add(ordem);
                frm.valores = valores;
                frm.Show();
            }
        }

        private void eanToolStripMenuItem_Click(object sender, EventArgs e)
        {
            string ordem = gAbertas["Ordem", gAbertas.CurrentRow.Index].Value.ToString();
            frmRelatorio frm = new frmRelatorio();
            frm.report = "ETQ_EAN.rpt";
            List<object> valores = new List<object>();
            valores.Add(ordem);
            frm.valores = valores;
            frm.Show();
        }

        private void estoqueToolStripMenuItem_Click(object sender, EventArgs e)
        {
            string ordem = gAbertas["Ordem", gAbertas.CurrentRow.Index].Value.ToString();
            frmRelatorio frm = new frmRelatorio();
            frm.report = "ETQ_ESTOQUE.rpt";
            List<object> valores = new List<object>();
            valores.Add(ordem);
            frm.valores = valores;
            frm.Show();
        }

        private void seloToolStripMenuItem_Click(object sender, EventArgs e)
        {
            string ordem = gAbertas["Ordem", gAbertas.CurrentRow.Index].Value.ToString();
            frmRelatorio frm = new frmRelatorio();
            frm.report = "ETQ_SELO.rpt";
            List<object> valores = new List<object>();
            valores.Add(ordem);
            frm.valores = valores;
            frm.Show();
        }

        private void gAbertas_CellContentClick(object sender, DataGridViewCellEventArgs e)
        {

        }

        private void apontarInicioFilToolStripMenuItem_Click(object sender, EventArgs e)
        {
            ApontarInicioFim();
        }

        private void ApontarInicioFim()
        {
            try
            {
                if (gAbertas != null && gAbertas.Rows.Count >= 0)
                {
                    frmApontaOrdemTempo frm = new frmApontaOrdemTempo();
                    frm.ordem = gAbertas["Ordem", gAbertas.CurrentRow.Index].Value.ToString();
                    frm.operacao = cmbOperacoes.SelectedValue.ToString();
                    frm.centro = cmbCentros.SelectedValue.ToString();
                    //frm.inicio = gAbertas["Início Prod", gAbertas.CurrentRow.Index].Value.ToString();
                    //frm.fim = gAbertas["Fim Prod", gAbertas.CurrentRow.Index].Value.ToString();
                    //frm.operador = gAbertas["OPD_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString();
                    frm.org = gAbertas["ORG_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString();
                    frm.fil = gAbertas["FIL_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString();
                    frm.seq = gAbertas["ORD_SEQ_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString();
                    frm.seq_operacao = gAbertas["PLF_IN_SQOPERACAO", gAbertas.CurrentRow.Index].Value.ToString();
                    frm.ShowDialog();

                    this.BeginInvoke(new Action(() => {
                        AtualizaGrids();
                    }));
                }

            }
            catch (Exception ex) { }
        }


        private void cmbSetores_SelectedIndexChanged(object sender, EventArgs e)
        {
            GetCentros();
        }

        private void btnTelaCheia_Click(object sender, EventArgs e)
        {
            try
            {
                frmFotoTelaCheia frm = new frmFotoTelaCheia();
                frm.pImg = pimgFotoProdOrdAb.Image;
                frm.ShowDialog();
            }
            catch (Exception ex)
            {

            }
        }

        private void btnNovaParada_Click(object sender, EventArgs e)
        {
            ApontarParada();
        }

        private void ApontarParada()
        {
            string filial = "";
            if (gAbertas.Rows.Count > 0)
            {
                filial = gAbertas["FIL_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString();
            }
            frmApontarParada frm = new frmApontarParada();
            frm.centroId = cmbCentros.SelectedValue.ToString();
            frm.centroNome = cmbCentros.Text;
            frm.filial = filial;
            frm.ShowDialog();
            GetCiclosOrdem();
        }

        // [2026-11-17 - RONALDO FAJAN] Desfazer apontamento [F9]: abre com a ordem selecionada
        // (ou vazia, para digitar - ordem encerrada nao aparece nas abertas).
        private void AbrirDesfazerApontamento()
        {
            string ordem = "", org = "", fil = "", seq = "";
            try
            {
                if (gAbertas.Rows.Count > 0 && gAbertas.CurrentRow != null)
                {
                    ordem = gAbertas["Ordem", gAbertas.CurrentRow.Index].Value.ToString();
                    org   = gAbertas["ORG_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString();
                    fil   = gAbertas["FIL_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString();
                    seq   = gAbertas["ORD_SEQ_IN_CODIGO", gAbertas.CurrentRow.Index].Value.ToString();
                }
            }
            catch (Exception) { }

            using (frmDesfazerApontamento frm = new frmDesfazerApontamento(ordem, org, fil, seq))
            {
                frm.ShowDialog(this);
                if (frm.houveAlteracao)
                {
                    AtualizaGrids();
                }
            }
        }

        private void btnDesfazerApt_Click(object sender, EventArgs e)
        {
            AbrirDesfazerApontamento();
        }

        private void frmPrincipal_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.F1 && apontarInicioFilToolStripMenuItem.Enabled)
            {
                ApontarInicioFim();
            }else if(e.KeyCode == Keys.F2)
            {
                ApontarQuantidade();
            }else if(e.KeyCode == Keys.F3)
            {
                EncerrarOperacao();
            }
            else if (e.KeyCode == Keys.F5)
            {
                AtualizaGrids();
            }
            else if (e.KeyCode == Keys.F6)
            {
                AbrirFormEtiqueta();
            }
            else if (e.KeyCode == Keys.F7)
            {
                ApontarParada();
            }
            else if (e.KeyCode == Keys.F8)
            {
                frmApontaOrdemBarras frm = new frmApontaOrdemBarras();
                frm.ShowDialog();
            }
            else if (e.KeyCode == Keys.F9)
            {
                AbrirDesfazerApontamento();
            }

        }

        private void cmbAptSetor_SelectedIndexChanged(object sender, EventArgs e)
        {
            GetCentrosApt();
        }

        private void txtAptOperador_Leave(object sender, EventArgs e)
        {
            if (!txtAptOperador.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getOperador(txtAptOperador.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblAptOperador.Text = dt.Rows[0]["Descrição"].ToString();
                }
                else
                {
                    MessageBox.Show($"Operador de código [{txtAptOperador.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    lblAptOperador.Text = "";
                    txtAptOperador.Text = "";
                }
            }
            else
            {
                lblAptOperador.Text = "";
                txtAptOperador.Text = "";
            }
        }

        private void btnAptOperador_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_OPERADOR";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtAptOperador.Text = result[0].ToString();
                lblAptOperador.Text = result[2].ToString();
            }
        }

        private void imprimirEtiquetaToolStripMenuItem_Click(object sender, EventArgs e)
        {
            AbrirFormEtiqueta();
        }

        /// <summary>
        /// [2026-09-03 - RONALDO FAJAN] Abre a tela de etiqueta ja preenchida com a ordem
        /// selecionada. Antes esta rotina abria o formulario em branco ("", "", "1") e
        /// quem levava os dados da linha era o Click do menu "Imprimir" - trocado.
        /// </summary>
        private void AbrirFormEtiqueta()
        {
            if (gAbertas.SelectedRows.Count == 0)
            {
                MessageBox.Show("Selecione uma ordem.", "CCSTecno", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }

            DataGridViewRow row = gAbertas.SelectedRows[0];

            string ordem   = row.Cells["Ordem"].Value?.ToString() ?? "";
            string produto = row.Cells["Descrição"].Value?.ToString() ?? "";
            string qtde    = row.Cells["Qtde"].Value?.ToString() ?? "1";

            frmEtiqueta frm = new frmEtiqueta(ordem, produto, qtde);
            frm.ShowDialog();
        }

        //[2026-10-21 - RONALDO FAJAN] Etiqueta simplificada: mesma tela, layout reduzido.
        private void imprimirEtiquetaSimplificadaToolStripMenuItem_Click(object sender, EventArgs e)
        {
            if (gAbertas.SelectedRows.Count == 0)
            {
                MessageBox.Show("Selecione uma ordem.", "CCSTecno", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }

            string ordem = gAbertas.SelectedRows[0].Cells["Ordem"].Value?.ToString() ?? "";

            frmEtiqueta frm = new frmEtiqueta(ordem, "", "", true);
            frm.ShowDialog();
        }

        //[2026-11-05 - RONALDO FAJAN] Ordem de Producao com quantidade digitada: mesmo rpt da
        //opcao Imprimir > Ordem, so o "QTD." do cabecalho muda (frmOrdemQtde).
        private void imprimirOrdemQtdeToolStripMenuItem_Click(object sender, EventArgs e)
        {
            if (gAbertas.SelectedRows.Count == 0)
            {
                MessageBox.Show("Selecione uma ordem.", "CCSTecno", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }

            DataGridViewRow row = gAbertas.SelectedRows[0];

            string ordem   = row.Cells["Ordem"].Value?.ToString() ?? "";
            string produto = row.Cells["Descrição"].Value?.ToString() ?? "";
            string qtde    = row.Cells["Qtde"].Value?.ToString() ?? "";

            frmOrdemQtde frm = new frmOrdemQtde(ordem, produto, qtde);
            frm.ShowDialog();
        }


        private void gAbertas_CellMouseDown(object sender, DataGridViewCellMouseEventArgs e)
        {
            if (e.Button == MouseButtons.Right && e.RowIndex >= 0 && e.ColumnIndex >= 0)
            {
                gAbertas.ClearSelection(); // limpa seleção anterior
                gAbertas.Rows[e.RowIndex].Selected = true; // seleciona a linha clicada
                gAbertas.CurrentCell = gAbertas.Rows[e.RowIndex].Cells[e.ColumnIndex]; // foca na célula
            }
        }



        private void label63_Click(object sender, EventArgs e)
        {

        }

        private void apontarPorCodigoDeBarrasToolStripMenuItem_Click(object sender, EventArgs e)
        {
            frmApontaOrdemBarras frm = new frmApontaOrdemBarras();  
            frm.ShowDialog();
        }



    }
}
