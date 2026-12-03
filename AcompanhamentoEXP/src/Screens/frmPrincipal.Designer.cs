namespace Apontamento
{
    partial class frmPrincipal
    {
        /// <summary>
        /// Variável de designer necessária.
        /// </summary>
        private System.ComponentModel.IContainer components = null;

        /// <summary>
        /// Limpar os recursos que estão sendo usados.
        /// </summary>
        /// <param name="disposing">true se for necessário descartar os recursos gerenciados; caso contrário, false.</param>
        protected override void Dispose(bool disposing)
        {
            if (disposing && (components != null))
            {
                components.Dispose();
            }
            base.Dispose(disposing);
        }

        private System.Windows.Forms.ToolStripMenuItem imprimirEtiquetaToolStripMenuItem;
        private System.Windows.Forms.ToolStripMenuItem imprimirEtiquetaSimplificadaToolStripMenuItem;
        private System.Windows.Forms.ToolStripMenuItem imprimirOrdemQtdeToolStripMenuItem;
        private System.Windows.Forms.ToolStripMenuItem apontarPorCodigoDeBarrasToolStripMenuItem;



        #region Código gerado pelo Windows Form Designer

        /// <summary>
        /// Método necessário para suporte ao Designer - não modifique 
        /// o conteúdo deste método com o editor de código.
        /// </summary>
        private void InitializeComponent()
        {
            this.components = new System.ComponentModel.Container();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle1 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle2 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle3 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle4 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle5 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle6 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle7 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle8 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle9 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle10 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle11 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle12 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle13 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle14 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle15 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle16 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle17 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle18 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle19 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle20 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle21 = new System.Windows.Forms.DataGridViewCellStyle();
            System.Windows.Forms.DataGridViewCellStyle dataGridViewCellStyle22 = new System.Windows.Forms.DataGridViewCellStyle();
            System.ComponentModel.ComponentResourceManager resources = new System.ComponentModel.ComponentResourceManager(typeof(frmPrincipal));
            this.tmrPrincipal = new System.Windows.Forms.Timer(this.components);
            this.gFila = new System.Windows.Forms.DataGridView();
            this.mnOrdensFila = new System.Windows.Forms.ContextMenuStrip(this.components);
            this.abrirOrdemToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.criarOrdemToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.excluirOrdemToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.panel1 = new System.Windows.Forms.Panel();
            this.cmbSetores = new System.Windows.Forms.ComboBox();
            this.label62 = new System.Windows.Forms.Label();
            this.cmbOperacoes = new System.Windows.Forms.ComboBox();
            this.label6 = new System.Windows.Forms.Label();
            this.btnAtualizar = new System.Windows.Forms.Button();
            this.label1 = new System.Windows.Forms.Label();
            this.cmbCentros = new System.Windows.Forms.ComboBox();
            this.panel2 = new System.Windows.Forms.Panel();
            this.pnOperacoes = new System.Windows.Forms.Panel();
            this.gOperacoes = new System.Windows.Forms.DataGridView();
            this.panel10 = new System.Windows.Forms.Panel();
            this.label2 = new System.Windows.Forms.Label();
            this.splitter11 = new System.Windows.Forms.Splitter();
            this.pnCiclosProdutivos = new System.Windows.Forms.Panel();
            this.btnNovaParada = new System.Windows.Forms.Button();
            this.btnDesfazerApt = new System.Windows.Forms.Button();
            this.gCiclosProdutivos = new System.Windows.Forms.DataGridView();
            this.panel24 = new System.Windows.Forms.Panel();
            this.label54 = new System.Windows.Forms.Label();
            this.splitter3 = new System.Windows.Forms.Splitter();
            this.pnItensFaltantes = new System.Windows.Forms.Panel();
            this.gBatentes = new System.Windows.Forms.DataGridView();
            this.panel7 = new System.Windows.Forms.Panel();
            this.label5 = new System.Windows.Forms.Label();
            this.pnOrdensFila = new System.Windows.Forms.Panel();
            this.panel6 = new System.Windows.Forms.Panel();
            this.groupBox2 = new System.Windows.Forms.GroupBox();
            this.txtCorFila = new System.Windows.Forms.TextBox();
            this.label60 = new System.Windows.Forms.Label();
            this.txtProdutoFila = new System.Windows.Forms.TextBox();
            this.label9 = new System.Windows.Forms.Label();
            this.txtOrdemFila = new System.Windows.Forms.TextBox();
            this.label10 = new System.Windows.Forms.Label();
            this.label4 = new System.Windows.Forms.Label();
            this.panel4 = new System.Windows.Forms.Panel();
            this.gAbertas = new System.Windows.Forms.DataGridView();
            this.mnOrdensAb = new System.Windows.Forms.ContextMenuStrip(this.components);
            this.imprimirEtiquetaToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.imprimirEtiquetaSimplificadaToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.imprimirOrdemQtdeToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.imprimirToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.ordemToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.eanToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.estoqueToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.seloToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.apontarInicioFilToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.apontarQuantidadeToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.toolStripMenuItem1 = new System.Windows.Forms.ToolStripSeparator();
            this.encerrarAOrdemToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.apontarPorCodigoDeBarrasToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.splitter13 = new System.Windows.Forms.Splitter();
            this.groupBox20 = new System.Windows.Forms.GroupBox();
            this.txtNarrativa = new System.Windows.Forms.TextBox();
            this.splitter12 = new System.Windows.Forms.Splitter();
            this.groupBox19 = new System.Windows.Forms.GroupBox();
            this.btnTelaCheia = new System.Windows.Forms.Button();
            this.pimgFotoProdOrdAb = new System.Windows.Forms.PictureBox();
            this.panel5 = new System.Windows.Forms.Panel();
            this.label63 = new System.Windows.Forms.Label();
            this.chkOcultarCumpridas = new System.Windows.Forms.CheckBox();
            this.groupBox1 = new System.Windows.Forms.GroupBox();
            this.txtCor = new System.Windows.Forms.TextBox();
            this.label61 = new System.Windows.Forms.Label();
            this.txtProduto = new System.Windows.Forms.TextBox();
            this.label8 = new System.Windows.Forms.Label();
            this.txtOrdem = new System.Windows.Forms.TextBox();
            this.label7 = new System.Windows.Forms.Label();
            this.label3 = new System.Windows.Forms.Label();
            this.tabControl1 = new System.Windows.Forms.TabControl();
            this.tpApontamento = new System.Windows.Forms.TabPage();
            this.tpEstatisticas = new System.Windows.Forms.TabPage();
            this.gEstatisticas = new System.Windows.Forms.DataGridView();
            this.flpRelogios = new System.Windows.Forms.FlowLayoutPanel();
            this.tcEstatisticas = new System.Windows.Forms.TabControl();
            this.tpDesempenho = new System.Windows.Forms.TabPage();
            this.tpParadas = new System.Windows.Forms.TabPage();
            this.pnParadasTopo = new System.Windows.Forms.Panel();
            this.lblParadasTitulo = new System.Windows.Forms.Label();
            this.btnAtualizarParadas = new System.Windows.Forms.Button();
            this.gParadas = new System.Windows.Forms.DataGridView();
            this.splParadas = new System.Windows.Forms.Splitter();
            this.pnParadasGraficos = new System.Windows.Forms.Panel();
            this.chParadasMotivo = new System.Windows.Forms.DataVisualization.Charting.Chart();
            this.splParadasGraf = new System.Windows.Forms.Splitter();
            this.chParadasCT = new System.Windows.Forms.DataVisualization.Charting.Chart();
            this.pnEstatTopo = new System.Windows.Forms.Panel();
            this.btnAtualizarEstat = new System.Windows.Forms.Button();
            this.lblEstatTitulo = new System.Windows.Forms.Label();
            this.splEstatisticas = new System.Windows.Forms.Splitter();
            this.splitter2 = new System.Windows.Forms.Splitter();
            this.pnOrdensAlocadas = new System.Windows.Forms.Panel();
            this.gAlocadas = new System.Windows.Forms.DataGridView();
            this.panel8 = new System.Windows.Forms.Panel();
            this.label66 = new System.Windows.Forms.Label();
            this.splitter1 = new System.Windows.Forms.Splitter();
            this.tabPage1 = new System.Windows.Forms.TabPage();
            this.gOrdensApontadas = new System.Windows.Forms.DataGridView();
            this.mnOrdensENC = new System.Windows.Forms.ContextMenuStrip(this.components);
            this.imprimirToolStripMenuItem1 = new System.Windows.Forms.ToolStripMenuItem();
            this.panel13 = new System.Windows.Forms.Panel();
            this.txtAptPedido = new System.Windows.Forms.TextBox();
            this.label68 = new System.Windows.Forms.Label();
            this.lblAptOperador = new System.Windows.Forms.TextBox();
            this.btnAptOperador = new System.Windows.Forms.Button();
            this.label67 = new System.Windows.Forms.Label();
            this.txtAptOperador = new System.Windows.Forms.TextBox();
            this.cmbAptSetor = new System.Windows.Forms.ComboBox();
            this.label64 = new System.Windows.Forms.Label();
            this.label65 = new System.Windows.Forms.Label();
            this.cmbAptCentroTrabalho = new System.Windows.Forms.ComboBox();
            this.txtAptOrdem = new System.Windows.Forms.TextBox();
            this.label31 = new System.Windows.Forms.Label();
            this.lblAptProduto = new System.Windows.Forms.TextBox();
            this.btnAptProduto = new System.Windows.Forms.Button();
            this.label30 = new System.Windows.Forms.Label();
            this.txtAptProduto = new System.Windows.Forms.TextBox();
            this.btnAptFiltrar = new System.Windows.Forms.Button();
            this.dtAptFim = new System.Windows.Forms.DateTimePicker();
            this.label28 = new System.Windows.Forms.Label();
            this.dtAptIni = new System.Windows.Forms.DateTimePicker();
            this.label29 = new System.Windows.Forms.Label();
            this.tpEstoque = new System.Windows.Forms.TabPage();
            this.tabControl2 = new System.Windows.Forms.TabControl();
            this.tpSaldo = new System.Windows.Forms.TabPage();
            this.gSaldoEstoque = new System.Windows.Forms.DataGridView();
            this.menuEstoque = new System.Windows.Forms.ContextMenuStrip(this.components);
            this.imprimirFichaDeInventárioToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.splitter4 = new System.Windows.Forms.Splitter();
            this.groupBox4 = new System.Windows.Forms.GroupBox();
            this.txtTQtde = new System.Windows.Forms.TextBox();
            this.label21 = new System.Windows.Forms.Label();
            this.label20 = new System.Windows.Forms.Label();
            this.txtTObservacao = new System.Windows.Forms.TextBox();
            this.btnConfirmaTransf = new System.Windows.Forms.Button();
            this.label19 = new System.Windows.Forms.Label();
            this.groupBox5 = new System.Windows.Forms.GroupBox();
            this.lblTLocalizacaoDest = new System.Windows.Forms.TextBox();
            this.label17 = new System.Windows.Forms.Label();
            this.btnTLocalizacaoDest = new System.Windows.Forms.Button();
            this.txtTLocalizacaoDest = new System.Windows.Forms.TextBox();
            this.lblTAlmoxarifadoDest = new System.Windows.Forms.TextBox();
            this.label18 = new System.Windows.Forms.Label();
            this.btnTAlmoxarifadoDest = new System.Windows.Forms.Button();
            this.txtTAlmoxarifadoDest = new System.Windows.Forms.TextBox();
            this.lblTProduto = new System.Windows.Forms.TextBox();
            this.btnTProduto = new System.Windows.Forms.Button();
            this.label14 = new System.Windows.Forms.Label();
            this.txtTProduto = new System.Windows.Forms.TextBox();
            this.groupBox3 = new System.Windows.Forms.GroupBox();
            this.lblTLocalizacaoOri = new System.Windows.Forms.TextBox();
            this.label16 = new System.Windows.Forms.Label();
            this.btnTLocalizacaoOri = new System.Windows.Forms.Button();
            this.txtTLocalizacaoOri = new System.Windows.Forms.TextBox();
            this.lblTAlmoxarifadoOri = new System.Windows.Forms.TextBox();
            this.label15 = new System.Windows.Forms.Label();
            this.btnTAlmoxarifadoOri = new System.Windows.Forms.Button();
            this.txtTAlmoxarifadoOri = new System.Windows.Forms.TextBox();
            this.panel11 = new System.Windows.Forms.Panel();
            this.btnEFiltrar = new System.Windows.Forms.Button();
            this.lblELocalizacao = new System.Windows.Forms.TextBox();
            this.btnELocalizacao = new System.Windows.Forms.Button();
            this.label13 = new System.Windows.Forms.Label();
            this.txtELocalizacao = new System.Windows.Forms.TextBox();
            this.lblEAlmoxarifado = new System.Windows.Forms.TextBox();
            this.btnEAlmoxarifado = new System.Windows.Forms.Button();
            this.label12 = new System.Windows.Forms.Label();
            this.txtEAlmoxarifado = new System.Windows.Forms.TextBox();
            this.lblEProduto = new System.Windows.Forms.TextBox();
            this.btnEProduto = new System.Windows.Forms.Button();
            this.label11 = new System.Windows.Forms.Label();
            this.txtEProduto = new System.Windows.Forms.TextBox();
            this.tpKardex = new System.Windows.Forms.TabPage();
            this.gKardex = new System.Windows.Forms.DataGridView();
            this.panel12 = new System.Windows.Forms.Panel();
            this.txtKDocumento = new System.Windows.Forms.TextBox();
            this.label27 = new System.Windows.Forms.Label();
            this.dtKFim = new System.Windows.Forms.DateTimePicker();
            this.label26 = new System.Windows.Forms.Label();
            this.dtKIni = new System.Windows.Forms.DateTimePicker();
            this.label25 = new System.Windows.Forms.Label();
            this.txtKFiltrar = new System.Windows.Forms.Button();
            this.lblKLocalizacao = new System.Windows.Forms.TextBox();
            this.btnKLocalizacao = new System.Windows.Forms.Button();
            this.label22 = new System.Windows.Forms.Label();
            this.txtKLocalizacao = new System.Windows.Forms.TextBox();
            this.lblKAlmoxarifado = new System.Windows.Forms.TextBox();
            this.btnKAlmoxarifado = new System.Windows.Forms.Button();
            this.label23 = new System.Windows.Forms.Label();
            this.txtKAlmoxarifado = new System.Windows.Forms.TextBox();
            this.lblKProduto = new System.Windows.Forms.TextBox();
            this.btnKProduto = new System.Windows.Forms.Button();
            this.label24 = new System.Windows.Forms.Label();
            this.txtKProduto = new System.Windows.Forms.TextBox();
            this.tpMovimentoEstoque = new System.Windows.Forms.TabPage();
            this.gMovimentos = new System.Windows.Forms.DataGridView();
            this.panel14 = new System.Windows.Forms.Panel();
            this.cmbMMovimentacao = new System.Windows.Forms.ComboBox();
            this.label32 = new System.Windows.Forms.Label();
            this.dtMFim = new System.Windows.Forms.DateTimePicker();
            this.label33 = new System.Windows.Forms.Label();
            this.dtMIni = new System.Windows.Forms.DateTimePicker();
            this.label34 = new System.Windows.Forms.Label();
            this.btnMFiltrar = new System.Windows.Forms.Button();
            this.lblMLocalizacao = new System.Windows.Forms.TextBox();
            this.btnMLocalizacao = new System.Windows.Forms.Button();
            this.label35 = new System.Windows.Forms.Label();
            this.txtMLocalizacao = new System.Windows.Forms.TextBox();
            this.lblMAlmoxarifado = new System.Windows.Forms.TextBox();
            this.btnMAlmoxarifado = new System.Windows.Forms.Button();
            this.label36 = new System.Windows.Forms.Label();
            this.txtMAlmoxarifado = new System.Windows.Forms.TextBox();
            this.lblMProduto = new System.Windows.Forms.TextBox();
            this.btnMProduto = new System.Windows.Forms.Button();
            this.label37 = new System.Windows.Forms.Label();
            this.txtMProduto = new System.Windows.Forms.TextBox();
            this.tabRessuprimento = new System.Windows.Forms.TabPage();
            this.tabRessuprimentoDet = new System.Windows.Forms.TabControl();
            this.tpRessuprimentoDet = new System.Windows.Forms.TabPage();
            this.gRessuprimento = new System.Windows.Forms.DataGridView();
            this.splitter7 = new System.Windows.Forms.Splitter();
            this.panel17 = new System.Windows.Forms.Panel();
            this.cbDemanda = new System.Windows.Forms.CheckBox();
            this.btnRFiltrar = new System.Windows.Forms.Button();
            this.textBox13 = new System.Windows.Forms.TextBox();
            this.button8 = new System.Windows.Forms.Button();
            this.label48 = new System.Windows.Forms.Label();
            this.textBox14 = new System.Windows.Forms.TextBox();
            this.textBox15 = new System.Windows.Forms.TextBox();
            this.button9 = new System.Windows.Forms.Button();
            this.label49 = new System.Windows.Forms.Label();
            this.textBox16 = new System.Windows.Forms.TextBox();
            this.lblRProduto = new System.Windows.Forms.TextBox();
            this.btnRProduto = new System.Windows.Forms.Button();
            this.label50 = new System.Windows.Forms.Label();
            this.txtRProduto = new System.Windows.Forms.TextBox();
            this.groupBox7 = new System.Windows.Forms.GroupBox();
            this.txtRTQtde = new System.Windows.Forms.TextBox();
            this.label39 = new System.Windows.Forms.Label();
            this.label41 = new System.Windows.Forms.Label();
            this.txtRTObservacao = new System.Windows.Forms.TextBox();
            this.button1 = new System.Windows.Forms.Button();
            this.label42 = new System.Windows.Forms.Label();
            this.groupBox10 = new System.Windows.Forms.GroupBox();
            this.lblRTLocalizacaoDest = new System.Windows.Forms.TextBox();
            this.label43 = new System.Windows.Forms.Label();
            this.btnRTLocalizacaoDest = new System.Windows.Forms.Button();
            this.txtRTLocalizacaoDest = new System.Windows.Forms.TextBox();
            this.lblRTAlmoxarifadoDest = new System.Windows.Forms.TextBox();
            this.label44 = new System.Windows.Forms.Label();
            this.btnRTAlmoxarifadoDest = new System.Windows.Forms.Button();
            this.txtRTAlmoxarifadoDest = new System.Windows.Forms.TextBox();
            this.lblRTProduto = new System.Windows.Forms.TextBox();
            this.btnRTProduto = new System.Windows.Forms.Button();
            this.label45 = new System.Windows.Forms.Label();
            this.txtRTProduto = new System.Windows.Forms.TextBox();
            this.groupBox9 = new System.Windows.Forms.GroupBox();
            this.lblRTLocalizacaoOri = new System.Windows.Forms.TextBox();
            this.label46 = new System.Windows.Forms.Label();
            this.btnRTLocalizacaoOri = new System.Windows.Forms.Button();
            this.txtRTLocalizacaoOri = new System.Windows.Forms.TextBox();
            this.lblRTAlmoxarifadoOri = new System.Windows.Forms.TextBox();
            this.label47 = new System.Windows.Forms.Label();
            this.btnRTAlmoxarifadoOri = new System.Windows.Forms.Button();
            this.txtRTAlmoxarifadoOri = new System.Windows.Forms.TextBox();
            this.tpRessuprimentoTransf = new System.Windows.Forms.TabPage();
            this.panel22 = new System.Windows.Forms.Panel();
            this.tcItensRessup = new System.Windows.Forms.TabControl();
            this.tpItensRessupEnvia = new System.Windows.Forms.TabPage();
            this.groupBox12 = new System.Windows.Forms.GroupBox();
            this.gItensEnvioTransfRessup = new System.Windows.Forms.DataGridView();
            this.mnItemEnvioTransfRessup = new System.Windows.Forms.ContextMenuStrip(this.components);
            this.excluirToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.panel20 = new System.Windows.Forms.Panel();
            this.btnEncerraTransfRessup = new System.Windows.Forms.Button();
            this.splitter8 = new System.Windows.Forms.Splitter();
            this.panel19 = new System.Windows.Forms.Panel();
            this.groupBox14 = new System.Windows.Forms.GroupBox();
            this.lblLocOriTransfRessup = new System.Windows.Forms.TextBox();
            this.label58 = new System.Windows.Forms.Label();
            this.btnLocOriTransfRessup = new System.Windows.Forms.Button();
            this.txtLocOriTransfRessup = new System.Windows.Forms.TextBox();
            this.lblAmxOriTransfRessup = new System.Windows.Forms.TextBox();
            this.label59 = new System.Windows.Forms.Label();
            this.btnAmxOriTransfRessup = new System.Windows.Forms.Button();
            this.txtAmxOriTransfRessup = new System.Windows.Forms.TextBox();
            this.txtQtdeTransfRessup = new System.Windows.Forms.TextBox();
            this.txtProdutoTransfRessup = new System.Windows.Forms.TextBox();
            this.label52 = new System.Windows.Forms.Label();
            this.label57 = new System.Windows.Forms.Label();
            this.label53 = new System.Windows.Forms.Label();
            this.btnProdutoTransfRessup = new System.Windows.Forms.Button();
            this.txtObsTransfRessup = new System.Windows.Forms.TextBox();
            this.lblProdutoTransfRessup = new System.Windows.Forms.TextBox();
            this.btnCOnfirmaTransfRessup = new System.Windows.Forms.Button();
            this.groupBox13 = new System.Windows.Forms.GroupBox();
            this.lblLocDestTransfRessup = new System.Windows.Forms.TextBox();
            this.label55 = new System.Windows.Forms.Label();
            this.btnLocDestTransfRessup = new System.Windows.Forms.Button();
            this.txtLocDestTransfRessup = new System.Windows.Forms.TextBox();
            this.lblAmxDestTransfRessup = new System.Windows.Forms.TextBox();
            this.label56 = new System.Windows.Forms.Label();
            this.btnAmxDestTransfRessup = new System.Windows.Forms.Button();
            this.txtAmxDestTransfRessup = new System.Windows.Forms.TextBox();
            this.tpItensRessupReceb = new System.Windows.Forms.TabPage();
            this.groupBox15 = new System.Windows.Forms.GroupBox();
            this.gItensRecebTransfRessup = new System.Windows.Forms.DataGridView();
            this.panel21 = new System.Windows.Forms.Panel();
            this.btnRecebeTransfRessup = new System.Windows.Forms.Button();
            this.splitter9 = new System.Windows.Forms.Splitter();
            this.groupBox8 = new System.Windows.Forms.GroupBox();
            this.gCapaTransfRessup = new System.Windows.Forms.DataGridView();
            this.menuCapaTransfRessup = new System.Windows.Forms.ContextMenuStrip(this.components);
            this.imprimirToolStripMenuItem2 = new System.Windows.Forms.ToolStripMenuItem();
            this.comQuantidadesToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.semQuantidadesToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.excluirToolStripMenuItem1 = new System.Windows.Forms.ToolStripMenuItem();
            this.panel18 = new System.Windows.Forms.Panel();
            this.cbEncerradasTransfRessup = new System.Windows.Forms.CheckBox();
            this.btnNovoTransfRessup = new System.Windows.Forms.Button();
            this.groupBox11 = new System.Windows.Forms.GroupBox();
            this.rbEnviar = new System.Windows.Forms.RadioButton();
            this.rbReceber = new System.Windows.Forms.RadioButton();
            this.btnFiltrarTransfRessup = new System.Windows.Forms.Button();
            this.txtDocumento = new System.Windows.Forms.TextBox();
            this.label51 = new System.Windows.Forms.Label();
            this.splitter6 = new System.Windows.Forms.Splitter();
            this.groupBox16 = new System.Windows.Forms.GroupBox();
            this.gRessuprimentos2 = new System.Windows.Forms.DataGridView();
            this.tpProduto = new System.Windows.Forms.TabPage();
            this.tabProduto = new System.Windows.Forms.TabControl();
            this.tpListaMat = new System.Windows.Forms.TabPage();
            this.groupBox6 = new System.Windows.Forms.GroupBox();
            this.gProcesso = new System.Windows.Forms.DataGridView();
            this.splitter10 = new System.Windows.Forms.Splitter();
            this.groupBox17 = new System.Windows.Forms.GroupBox();
            this.gListaMateriais = new System.Windows.Forms.DataGridView();
            this.splitter5 = new System.Windows.Forms.Splitter();
            this.groupBox18 = new System.Windows.Forms.GroupBox();
            this.gPlanoSum = new System.Windows.Forms.DataGridView();
            this.panel16 = new System.Windows.Forms.Panel();
            this.lblComposicaoLM = new System.Windows.Forms.TextBox();
            this.btnComposicaoLM = new System.Windows.Forms.Button();
            this.txtComposicaoLM = new System.Windows.Forms.TextBox();
            this.label38 = new System.Windows.Forms.Label();
            this.btnFiltrarLM = new System.Windows.Forms.Button();
            this.lblProdutoLM = new System.Windows.Forms.TextBox();
            this.btnProdutoLM = new System.Windows.Forms.Button();
            this.label40 = new System.Windows.Forms.Label();
            this.txtProdutoLM = new System.Windows.Forms.TextBox();
            this.menuPrincipal = new System.Windows.Forms.MenuStrip();
            this.menuToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.relatóriosToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.produtividadeToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.listagemToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.produtividadeToolStripMenuItem1 = new System.Windows.Forms.ToolStripMenuItem();
            this.paradasToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.panel15 = new System.Windows.Forms.Panel();
            ((System.ComponentModel.ISupportInitialize)(this.gFila)).BeginInit();
            this.mnOrdensFila.SuspendLayout();
            this.panel1.SuspendLayout();
            this.panel2.SuspendLayout();
            this.pnOperacoes.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.gOperacoes)).BeginInit();
            this.panel10.SuspendLayout();
            this.pnCiclosProdutivos.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.gCiclosProdutivos)).BeginInit();
            this.panel24.SuspendLayout();
            this.pnItensFaltantes.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.gBatentes)).BeginInit();
            this.panel7.SuspendLayout();
            this.pnOrdensFila.SuspendLayout();
            this.panel6.SuspendLayout();
            this.groupBox2.SuspendLayout();
            this.panel4.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.gAbertas)).BeginInit();
            this.mnOrdensAb.SuspendLayout();
            this.groupBox20.SuspendLayout();
            this.groupBox19.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.pimgFotoProdOrdAb)).BeginInit();
            this.panel5.SuspendLayout();
            this.groupBox1.SuspendLayout();
            this.tabControl1.SuspendLayout();
            this.tpApontamento.SuspendLayout();
            this.pnOrdensAlocadas.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.gAlocadas)).BeginInit();
            this.panel8.SuspendLayout();
            this.tabPage1.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.gOrdensApontadas)).BeginInit();
            this.mnOrdensENC.SuspendLayout();
            this.panel13.SuspendLayout();
            this.tpEstoque.SuspendLayout();
            this.tabControl2.SuspendLayout();
            this.tpSaldo.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.gSaldoEstoque)).BeginInit();
            this.menuEstoque.SuspendLayout();
            this.groupBox4.SuspendLayout();
            this.groupBox5.SuspendLayout();
            this.groupBox3.SuspendLayout();
            this.panel11.SuspendLayout();
            this.tpKardex.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.gKardex)).BeginInit();
            this.panel12.SuspendLayout();
            this.tpMovimentoEstoque.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.gMovimentos)).BeginInit();
            this.panel14.SuspendLayout();
            this.tabRessuprimento.SuspendLayout();
            this.tabRessuprimentoDet.SuspendLayout();
            this.tpRessuprimentoDet.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.gRessuprimento)).BeginInit();
            this.panel17.SuspendLayout();
            this.groupBox7.SuspendLayout();
            this.groupBox10.SuspendLayout();
            this.groupBox9.SuspendLayout();
            this.tpRessuprimentoTransf.SuspendLayout();
            this.panel22.SuspendLayout();
            this.tcItensRessup.SuspendLayout();
            this.tpItensRessupEnvia.SuspendLayout();
            this.groupBox12.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.gItensEnvioTransfRessup)).BeginInit();
            this.mnItemEnvioTransfRessup.SuspendLayout();
            this.panel20.SuspendLayout();
            this.panel19.SuspendLayout();
            this.groupBox14.SuspendLayout();
            this.groupBox13.SuspendLayout();
            this.tpItensRessupReceb.SuspendLayout();
            this.groupBox15.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.gItensRecebTransfRessup)).BeginInit();
            this.panel21.SuspendLayout();
            this.groupBox8.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.gCapaTransfRessup)).BeginInit();
            this.menuCapaTransfRessup.SuspendLayout();
            this.panel18.SuspendLayout();
            this.groupBox11.SuspendLayout();
            this.groupBox16.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.gRessuprimentos2)).BeginInit();
            this.tpProduto.SuspendLayout();
            this.tabProduto.SuspendLayout();
            this.tpListaMat.SuspendLayout();
            this.groupBox6.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.gProcesso)).BeginInit();
            this.groupBox17.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.gListaMateriais)).BeginInit();
            this.groupBox18.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.gPlanoSum)).BeginInit();
            this.panel16.SuspendLayout();
            this.menuPrincipal.SuspendLayout();
            this.panel15.SuspendLayout();
            this.SuspendLayout();
            // 
            // tmrPrincipal
            // 
            this.tmrPrincipal.Enabled = true;
            this.tmrPrincipal.Interval = 600000;
            this.tmrPrincipal.Tick += new System.EventHandler(this.tmrPrincipal_Tick);
            // 
            // gFila
            // 
            this.gFila.AllowUserToAddRows = false;
            dataGridViewCellStyle1.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle1.BackColor = System.Drawing.SystemColors.Control;
            dataGridViewCellStyle1.Font = new System.Drawing.Font("Microsoft Sans Serif", 15.75F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle1.ForeColor = System.Drawing.SystemColors.WindowText;
            dataGridViewCellStyle1.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle1.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle1.WrapMode = System.Windows.Forms.DataGridViewTriState.True;
            this.gFila.ColumnHeadersDefaultCellStyle = dataGridViewCellStyle1;
            this.gFila.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            this.gFila.ContextMenuStrip = this.mnOrdensFila;
            dataGridViewCellStyle2.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle2.BackColor = System.Drawing.SystemColors.Window;
            dataGridViewCellStyle2.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle2.ForeColor = System.Drawing.SystemColors.ControlText;
            dataGridViewCellStyle2.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle2.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle2.WrapMode = System.Windows.Forms.DataGridViewTriState.False;
            this.gFila.DefaultCellStyle = dataGridViewCellStyle2;
            this.gFila.Dock = System.Windows.Forms.DockStyle.Fill;
            this.gFila.Location = new System.Drawing.Point(0, 105);
            this.gFila.Margin = new System.Windows.Forms.Padding(4);
            this.gFila.MultiSelect = false;
            this.gFila.Name = "gFila";
            this.gFila.ReadOnly = true;
            this.gFila.SelectionMode = System.Windows.Forms.DataGridViewSelectionMode.FullRowSelect;
            this.gFila.Size = new System.Drawing.Size(299, 50);
            this.gFila.TabIndex = 0;
            this.gFila.CellClick += new System.Windows.Forms.DataGridViewCellEventHandler(this.gFila_CellClick);
            this.gFila.CellFormatting += new System.Windows.Forms.DataGridViewCellFormattingEventHandler(this.gPrincipal_CellFormatting);
            this.gFila.SelectionChanged += new System.EventHandler(this.gFila_SelectionChanged);
            // 
            // mnOrdensFila
            // 
            this.mnOrdensFila.ImageScalingSize = new System.Drawing.Size(20, 20);
            this.mnOrdensFila.Items.AddRange(new System.Windows.Forms.ToolStripItem[] {
            this.abrirOrdemToolStripMenuItem,
            this.criarOrdemToolStripMenuItem,
            this.excluirOrdemToolStripMenuItem});
            this.mnOrdensFila.Name = "mnOrdensAb";
            this.mnOrdensFila.Size = new System.Drawing.Size(172, 76);
            this.mnOrdensFila.Opening += new System.ComponentModel.CancelEventHandler(this.mnOrdensFila_Opening);
            // 
            // abrirOrdemToolStripMenuItem
            // 
            this.abrirOrdemToolStripMenuItem.Name = "abrirOrdemToolStripMenuItem";
            this.abrirOrdemToolStripMenuItem.Size = new System.Drawing.Size(171, 24);
            this.abrirOrdemToolStripMenuItem.Text = "Abrir Ordem";
            this.abrirOrdemToolStripMenuItem.Click += new System.EventHandler(this.abrirOrdemToolStripMenuItem_Click);
            // 
            // criarOrdemToolStripMenuItem
            // 
            this.criarOrdemToolStripMenuItem.Name = "criarOrdemToolStripMenuItem";
            this.criarOrdemToolStripMenuItem.Size = new System.Drawing.Size(171, 24);
            this.criarOrdemToolStripMenuItem.Text = "Criar Ordem";
            this.criarOrdemToolStripMenuItem.Click += new System.EventHandler(this.criarOrdemToolStripMenuItem_Click);
            // 
            // excluirOrdemToolStripMenuItem
            // 
            this.excluirOrdemToolStripMenuItem.Name = "excluirOrdemToolStripMenuItem";
            this.excluirOrdemToolStripMenuItem.Size = new System.Drawing.Size(171, 24);
            this.excluirOrdemToolStripMenuItem.Text = "Excluir Ordem";
            this.excluirOrdemToolStripMenuItem.Click += new System.EventHandler(this.excluirOrdemToolStripMenuItem_Click);
            // 
            // panel1
            // 
            this.panel1.Controls.Add(this.cmbSetores);
            this.panel1.Controls.Add(this.label62);
            this.panel1.Controls.Add(this.cmbOperacoes);
            this.panel1.Controls.Add(this.label6);
            this.panel1.Controls.Add(this.btnAtualizar);
            this.panel1.Controls.Add(this.label1);
            this.panel1.Controls.Add(this.cmbCentros);
            this.panel1.Dock = System.Windows.Forms.DockStyle.Top;
            this.panel1.Location = new System.Drawing.Point(4, 4);
            this.panel1.Margin = new System.Windows.Forms.Padding(4);
            this.panel1.Name = "panel1";
            this.panel1.Size = new System.Drawing.Size(1541, 44);
            this.panel1.TabIndex = 1;
            // 
            // cmbSetores
            // 
            this.cmbSetores.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.cmbSetores.FormattingEnabled = true;
            this.cmbSetores.Location = new System.Drawing.Point(88, 5);
            this.cmbSetores.Margin = new System.Windows.Forms.Padding(4);
            this.cmbSetores.Name = "cmbSetores";
            this.cmbSetores.Size = new System.Drawing.Size(292, 33);
            this.cmbSetores.TabIndex = 0;
            this.cmbSetores.SelectedIndexChanged += new System.EventHandler(this.cmbSetores_SelectedIndexChanged);
            // 
            // label62
            // 
            this.label62.AutoSize = true;
            this.label62.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label62.Location = new System.Drawing.Point(16, 9);
            this.label62.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label62.Name = "label62";
            this.label62.Size = new System.Drawing.Size(59, 25);
            this.label62.TabIndex = 5;
            this.label62.Text = "Setor";
            // 
            // cmbOperacoes
            // 
            this.cmbOperacoes.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.cmbOperacoes.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.cmbOperacoes.FormattingEnabled = true;
            this.cmbOperacoes.Location = new System.Drawing.Point(1066, 5);
            this.cmbOperacoes.Margin = new System.Windows.Forms.Padding(4);
            this.cmbOperacoes.Name = "cmbOperacoes";
            this.cmbOperacoes.Size = new System.Drawing.Size(321, 33);
            this.cmbOperacoes.TabIndex = 2;
            this.cmbOperacoes.SelectedIndexChanged += new System.EventHandler(this.cmbOperacoes_SelectedIndexChanged);
            // 
            // label6
            // 
            this.label6.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.label6.AutoSize = true;
            this.label6.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label6.Location = new System.Drawing.Point(953, 9);
            this.label6.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label6.Name = "label6";
            this.label6.Size = new System.Drawing.Size(99, 25);
            this.label6.TabIndex = 3;
            this.label6.Text = "Operação";
            // 
            // btnAtualizar
            // 
            this.btnAtualizar.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.btnAtualizar.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnAtualizar.Font = new System.Drawing.Font("Microsoft Sans Serif", 9F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnAtualizar.Location = new System.Drawing.Point(1397, 7);
            this.btnAtualizar.Margin = new System.Windows.Forms.Padding(4);
            this.btnAtualizar.Name = "btnAtualizar";
            this.btnAtualizar.Size = new System.Drawing.Size(135, 31);
            this.btnAtualizar.TabIndex = 3;
            this.btnAtualizar.Text = "Atualizar [F5]";
            this.btnAtualizar.UseVisualStyleBackColor = true;
            this.btnAtualizar.Click += new System.EventHandler(this.btnAtualizar_Click);
            // 
            // label1
            // 
            this.label1.AutoSize = true;
            this.label1.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label1.Location = new System.Drawing.Point(389, 9);
            this.label1.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label1.Name = "label1";
            this.label1.Size = new System.Drawing.Size(181, 25);
            this.label1.TabIndex = 1;
            this.label1.Text = "Centro de Trabalho";
            // 
            // cmbCentros
            // 
            this.cmbCentros.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.cmbCentros.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.cmbCentros.FormattingEnabled = true;
            this.cmbCentros.Location = new System.Drawing.Point(591, 5);
            this.cmbCentros.Margin = new System.Windows.Forms.Padding(4);
            this.cmbCentros.Name = "cmbCentros";
            this.cmbCentros.Size = new System.Drawing.Size(353, 33);
            this.cmbCentros.TabIndex = 1;
            this.cmbCentros.SelectedIndexChanged += new System.EventHandler(this.cmbCentros_SelectedIndexChanged);
            // 
            // panel2
            // 
            this.panel2.Controls.Add(this.pnOperacoes);
            this.panel2.Controls.Add(this.splitter11);
            this.panel2.Controls.Add(this.pnCiclosProdutivos);
            this.panel2.Controls.Add(this.splitter3);
            this.panel2.Controls.Add(this.pnItensFaltantes);
            this.panel2.Dock = System.Windows.Forms.DockStyle.Bottom;
            this.panel2.Location = new System.Drawing.Point(4, 501);
            this.panel2.Margin = new System.Windows.Forms.Padding(4);
            this.panel2.Name = "panel2";
            this.panel2.Size = new System.Drawing.Size(1541, 252);
            this.panel2.TabIndex = 2;
            // 
            // pnOperacoes
            // 
            this.pnOperacoes.Controls.Add(this.gOperacoes);
            this.pnOperacoes.Controls.Add(this.panel10);
            this.pnOperacoes.Dock = System.Windows.Forms.DockStyle.Fill;
            this.pnOperacoes.Location = new System.Drawing.Point(850, 0);
            this.pnOperacoes.Margin = new System.Windows.Forms.Padding(4);
            this.pnOperacoes.Name = "pnOperacoes";
            this.pnOperacoes.Size = new System.Drawing.Size(691, 252);
            this.pnOperacoes.TabIndex = 8;
            // 
            // gOperacoes
            // 
            dataGridViewCellStyle3.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle3.BackColor = System.Drawing.SystemColors.Control;
            dataGridViewCellStyle3.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle3.ForeColor = System.Drawing.SystemColors.WindowText;
            dataGridViewCellStyle3.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle3.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle3.WrapMode = System.Windows.Forms.DataGridViewTriState.True;
            this.gOperacoes.ColumnHeadersDefaultCellStyle = dataGridViewCellStyle3;
            this.gOperacoes.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            dataGridViewCellStyle4.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle4.BackColor = System.Drawing.SystemColors.Window;
            dataGridViewCellStyle4.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle4.ForeColor = System.Drawing.SystemColors.ControlText;
            dataGridViewCellStyle4.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle4.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle4.WrapMode = System.Windows.Forms.DataGridViewTriState.False;
            this.gOperacoes.DefaultCellStyle = dataGridViewCellStyle4;
            this.gOperacoes.Dock = System.Windows.Forms.DockStyle.Fill;
            this.gOperacoes.Location = new System.Drawing.Point(0, 26);
            this.gOperacoes.Margin = new System.Windows.Forms.Padding(4);
            this.gOperacoes.MultiSelect = false;
            this.gOperacoes.Name = "gOperacoes";
            this.gOperacoes.ReadOnly = true;
            this.gOperacoes.SelectionMode = System.Windows.Forms.DataGridViewSelectionMode.CellSelect;
            this.gOperacoes.Size = new System.Drawing.Size(691, 226);
            this.gOperacoes.TabIndex = 0;
            this.gOperacoes.CellFormatting += new System.Windows.Forms.DataGridViewCellFormattingEventHandler(this.gOperacoes_CellFormatting);
            // 
            // panel10
            // 
            this.panel10.Controls.Add(this.label2);
            this.panel10.Dock = System.Windows.Forms.DockStyle.Top;
            this.panel10.Location = new System.Drawing.Point(0, 0);
            this.panel10.Margin = new System.Windows.Forms.Padding(4);
            this.panel10.Name = "panel10";
            this.panel10.Size = new System.Drawing.Size(691, 28);
            this.panel10.TabIndex = 9;
            // 
            // label2
            // 
            this.label2.AutoSize = true;
            this.label2.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label2.Location = new System.Drawing.Point(8, 2);
            this.label2.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label2.Name = "label2";
            this.label2.Size = new System.Drawing.Size(118, 25);
            this.label2.TabIndex = 5;
            this.label2.Text = "Operações";
            // 
            // splitter11
            // 
            this.splitter11.BorderStyle = System.Windows.Forms.BorderStyle.FixedSingle;
            this.splitter11.Location = new System.Drawing.Point(843, 0);
            this.splitter11.Margin = new System.Windows.Forms.Padding(4);
            this.splitter11.Name = "splitter11";
            this.splitter11.Size = new System.Drawing.Size(7, 252);
            this.splitter11.TabIndex = 10;
            this.splitter11.TabStop = false;
            // 
            // pnCiclosProdutivos
            // 
            this.pnCiclosProdutivos.Controls.Add(this.btnNovaParada);
            this.pnCiclosProdutivos.Controls.Add(this.btnDesfazerApt);
            this.pnCiclosProdutivos.Controls.Add(this.gCiclosProdutivos);
            this.pnCiclosProdutivos.Controls.Add(this.panel24);
            this.pnCiclosProdutivos.Dock = System.Windows.Forms.DockStyle.Left;
            this.pnCiclosProdutivos.Location = new System.Drawing.Point(240, 0);
            this.pnCiclosProdutivos.Margin = new System.Windows.Forms.Padding(4);
            this.pnCiclosProdutivos.Name = "pnCiclosProdutivos";
            this.pnCiclosProdutivos.Size = new System.Drawing.Size(603, 252);
            this.pnCiclosProdutivos.TabIndex = 9;
            // 
            // btnNovaParada
            // 
            this.btnNovaParada.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.btnNovaParada.BackColor = System.Drawing.Color.FromArgb(((int)(((byte)(255)))), ((int)(((byte)(192)))), ((int)(((byte)(192)))));
            this.btnNovaParada.FlatStyle = System.Windows.Forms.FlatStyle.Popup;
            this.btnNovaParada.Font = new System.Drawing.Font("Microsoft Sans Serif", 9F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnNovaParada.Location = new System.Drawing.Point(403, 1);
            this.btnNovaParada.Margin = new System.Windows.Forms.Padding(4);
            this.btnNovaParada.Name = "btnNovaParada";
            this.btnNovaParada.Size = new System.Drawing.Size(199, 28);
            this.btnNovaParada.TabIndex = 24;
            this.btnNovaParada.Text = "Informar Parada [F7]";
            this.btnNovaParada.UseVisualStyleBackColor = false;
            this.btnNovaParada.Click += new System.EventHandler(this.btnNovaParada_Click);
            //
            // btnDesfazerApt
            //
            this.btnDesfazerApt.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.btnDesfazerApt.BackColor = System.Drawing.Color.FromArgb(((int)(((byte)(255)))), ((int)(((byte)(224)))), ((int)(((byte)(178)))));
            this.btnDesfazerApt.FlatStyle = System.Windows.Forms.FlatStyle.Popup;
            this.btnDesfazerApt.Font = new System.Drawing.Font("Microsoft Sans Serif", 9F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnDesfazerApt.Location = new System.Drawing.Point(275, 1);
            this.btnDesfazerApt.Margin = new System.Windows.Forms.Padding(4);
            this.btnDesfazerApt.Name = "btnDesfazerApt";
            this.btnDesfazerApt.Size = new System.Drawing.Size(124, 28);
            this.btnDesfazerApt.TabIndex = 25;
            this.btnDesfazerApt.Text = "Desfazer [F9]";
            this.btnDesfazerApt.UseVisualStyleBackColor = false;
            this.btnDesfazerApt.Click += new System.EventHandler(this.btnDesfazerApt_Click);
            // 
            // gCiclosProdutivos
            // 
            dataGridViewCellStyle5.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle5.BackColor = System.Drawing.SystemColors.Control;
            dataGridViewCellStyle5.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle5.ForeColor = System.Drawing.SystemColors.WindowText;
            dataGridViewCellStyle5.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle5.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle5.WrapMode = System.Windows.Forms.DataGridViewTriState.True;
            this.gCiclosProdutivos.ColumnHeadersDefaultCellStyle = dataGridViewCellStyle5;
            this.gCiclosProdutivos.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            dataGridViewCellStyle6.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle6.BackColor = System.Drawing.SystemColors.Window;
            dataGridViewCellStyle6.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle6.ForeColor = System.Drawing.SystemColors.ControlText;
            dataGridViewCellStyle6.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle6.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle6.WrapMode = System.Windows.Forms.DataGridViewTriState.False;
            this.gCiclosProdutivos.DefaultCellStyle = dataGridViewCellStyle6;
            this.gCiclosProdutivos.Dock = System.Windows.Forms.DockStyle.Fill;
            this.gCiclosProdutivos.Location = new System.Drawing.Point(0, 26);
            this.gCiclosProdutivos.Margin = new System.Windows.Forms.Padding(4);
            this.gCiclosProdutivos.MultiSelect = false;
            this.gCiclosProdutivos.Name = "gCiclosProdutivos";
            this.gCiclosProdutivos.ReadOnly = true;
            this.gCiclosProdutivos.SelectionMode = System.Windows.Forms.DataGridViewSelectionMode.CellSelect;
            this.gCiclosProdutivos.Size = new System.Drawing.Size(603, 226);
            this.gCiclosProdutivos.TabIndex = 0;
            // 
            // panel24
            // 
            this.panel24.Controls.Add(this.label54);
            this.panel24.Dock = System.Windows.Forms.DockStyle.Top;
            this.panel24.Location = new System.Drawing.Point(0, 0);
            this.panel24.Margin = new System.Windows.Forms.Padding(4);
            this.panel24.Name = "panel24";
            this.panel24.Size = new System.Drawing.Size(603, 28);
            this.panel24.TabIndex = 9;
            // 
            // label54
            // 
            this.label54.AutoSize = true;
            this.label54.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label54.Location = new System.Drawing.Point(8, 2);
            this.label54.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label54.Name = "label54";
            this.label54.Size = new System.Drawing.Size(310, 25);
            this.label54.TabIndex = 5;
            this.label54.Text = "Ciclos Produtivos/Improdutivos";
            // 
            // splitter3
            // 
            this.splitter3.BorderStyle = System.Windows.Forms.BorderStyle.FixedSingle;
            this.splitter3.Location = new System.Drawing.Point(233, 0);
            this.splitter3.Margin = new System.Windows.Forms.Padding(4);
            this.splitter3.Name = "splitter3";
            this.splitter3.Size = new System.Drawing.Size(7, 252);
            this.splitter3.TabIndex = 7;
            this.splitter3.TabStop = false;
            // 
            // pnItensFaltantes
            // 
            this.pnItensFaltantes.Controls.Add(this.gBatentes);
            this.pnItensFaltantes.Controls.Add(this.panel7);
            this.pnItensFaltantes.Dock = System.Windows.Forms.DockStyle.Left;
            this.pnItensFaltantes.Location = new System.Drawing.Point(0, 0);
            this.pnItensFaltantes.Margin = new System.Windows.Forms.Padding(4);
            this.pnItensFaltantes.Name = "pnItensFaltantes";
            this.pnItensFaltantes.Size = new System.Drawing.Size(233, 252);
            this.pnItensFaltantes.TabIndex = 6;
            // 
            // gBatentes
            // 
            dataGridViewCellStyle7.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle7.BackColor = System.Drawing.SystemColors.Control;
            dataGridViewCellStyle7.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle7.ForeColor = System.Drawing.SystemColors.WindowText;
            dataGridViewCellStyle7.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle7.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle7.WrapMode = System.Windows.Forms.DataGridViewTriState.True;
            this.gBatentes.ColumnHeadersDefaultCellStyle = dataGridViewCellStyle7;
            this.gBatentes.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            dataGridViewCellStyle8.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle8.BackColor = System.Drawing.SystemColors.Window;
            dataGridViewCellStyle8.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle8.ForeColor = System.Drawing.SystemColors.ControlText;
            dataGridViewCellStyle8.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle8.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle8.WrapMode = System.Windows.Forms.DataGridViewTriState.False;
            this.gBatentes.DefaultCellStyle = dataGridViewCellStyle8;
            this.gBatentes.Dock = System.Windows.Forms.DockStyle.Fill;
            this.gBatentes.Location = new System.Drawing.Point(0, 26);
            this.gBatentes.Margin = new System.Windows.Forms.Padding(4);
            this.gBatentes.MultiSelect = false;
            this.gBatentes.Name = "gBatentes";
            this.gBatentes.ReadOnly = true;
            this.gBatentes.SelectionMode = System.Windows.Forms.DataGridViewSelectionMode.FullRowSelect;
            this.gBatentes.Size = new System.Drawing.Size(233, 226);
            this.gBatentes.TabIndex = 3;
            // 
            // panel7
            // 
            this.panel7.Controls.Add(this.label5);
            this.panel7.Dock = System.Windows.Forms.DockStyle.Top;
            this.panel7.Location = new System.Drawing.Point(0, 0);
            this.panel7.Margin = new System.Windows.Forms.Padding(4);
            this.panel7.Name = "panel7";
            this.panel7.Size = new System.Drawing.Size(233, 28);
            this.panel7.TabIndex = 2;
            // 
            // label5
            // 
            this.label5.AutoSize = true;
            this.label5.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label5.Location = new System.Drawing.Point(-1, 0);
            this.label5.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label5.Name = "label5";
            this.label5.Size = new System.Drawing.Size(154, 25);
            this.label5.TabIndex = 5;
            this.label5.Text = "Itens Faltantes";
            // 
            // pnOrdensFila
            // 
            this.pnOrdensFila.Controls.Add(this.gFila);
            this.pnOrdensFila.Controls.Add(this.panel6);
            this.pnOrdensFila.Location = new System.Drawing.Point(25, 199);
            this.pnOrdensFila.Margin = new System.Windows.Forms.Padding(4);
            this.pnOrdensFila.Name = "pnOrdensFila";
            this.pnOrdensFila.Size = new System.Drawing.Size(299, 155);
            this.pnOrdensFila.TabIndex = 3;
            this.pnOrdensFila.Visible = false;
            // 
            // panel6
            // 
            this.panel6.BorderStyle = System.Windows.Forms.BorderStyle.FixedSingle;
            this.panel6.Controls.Add(this.groupBox2);
            this.panel6.Controls.Add(this.label4);
            this.panel6.Dock = System.Windows.Forms.DockStyle.Top;
            this.panel6.Location = new System.Drawing.Point(0, 0);
            this.panel6.Margin = new System.Windows.Forms.Padding(4);
            this.panel6.Name = "panel6";
            this.panel6.Size = new System.Drawing.Size(299, 105);
            this.panel6.TabIndex = 1;
            // 
            // groupBox2
            // 
            this.groupBox2.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.groupBox2.Controls.Add(this.txtCorFila);
            this.groupBox2.Controls.Add(this.label60);
            this.groupBox2.Controls.Add(this.txtProdutoFila);
            this.groupBox2.Controls.Add(this.label9);
            this.groupBox2.Controls.Add(this.txtOrdemFila);
            this.groupBox2.Controls.Add(this.label10);
            this.groupBox2.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.groupBox2.Location = new System.Drawing.Point(7, 28);
            this.groupBox2.Margin = new System.Windows.Forms.Padding(4);
            this.groupBox2.Name = "groupBox2";
            this.groupBox2.Padding = new System.Windows.Forms.Padding(4);
            this.groupBox2.Size = new System.Drawing.Size(286, 70);
            this.groupBox2.TabIndex = 5;
            this.groupBox2.TabStop = false;
            this.groupBox2.Text = "Filtrar";
            // 
            // txtCorFila
            // 
            this.txtCorFila.Location = new System.Drawing.Point(292, 26);
            this.txtCorFila.Margin = new System.Windows.Forms.Padding(4);
            this.txtCorFila.Name = "txtCorFila";
            this.txtCorFila.Size = new System.Drawing.Size(87, 30);
            this.txtCorFila.TabIndex = 10;
            this.txtCorFila.KeyDown += new System.Windows.Forms.KeyEventHandler(this.textBox1_KeyDown);
            // 
            // label60
            // 
            this.label60.AutoSize = true;
            this.label60.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label60.Location = new System.Drawing.Point(233, 30);
            this.label60.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label60.Name = "label60";
            this.label60.Size = new System.Drawing.Size(50, 25);
            this.label60.TabIndex = 9;
            this.label60.Text = "Cor:";
            // 
            // txtProdutoFila
            // 
            this.txtProdutoFila.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.txtProdutoFila.CharacterCasing = System.Windows.Forms.CharacterCasing.Upper;
            this.txtProdutoFila.Location = new System.Drawing.Point(488, 26);
            this.txtProdutoFila.Margin = new System.Windows.Forms.Padding(4);
            this.txtProdutoFila.Name = "txtProdutoFila";
            this.txtProdutoFila.Size = new System.Drawing.Size(1, 30);
            this.txtProdutoFila.TabIndex = 8;
            this.txtProdutoFila.KeyDown += new System.Windows.Forms.KeyEventHandler(this.txtProdutoFila_KeyDown);
            // 
            // label9
            // 
            this.label9.AutoSize = true;
            this.label9.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label9.Location = new System.Drawing.Point(388, 30);
            this.label9.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label9.Name = "label9";
            this.label9.Size = new System.Drawing.Size(86, 25);
            this.label9.TabIndex = 7;
            this.label9.Text = "Produto:";
            // 
            // txtOrdemFila
            // 
            this.txtOrdemFila.Location = new System.Drawing.Point(92, 26);
            this.txtOrdemFila.Margin = new System.Windows.Forms.Padding(4);
            this.txtOrdemFila.Name = "txtOrdemFila";
            this.txtOrdemFila.Size = new System.Drawing.Size(132, 30);
            this.txtOrdemFila.TabIndex = 6;
            this.txtOrdemFila.KeyDown += new System.Windows.Forms.KeyEventHandler(this.txtOrdemFila_KeyDown);
            this.txtOrdemFila.KeyPress += new System.Windows.Forms.KeyPressEventHandler(this.txtOrdemFila_KeyPress);
            // 
            // label10
            // 
            this.label10.AutoSize = true;
            this.label10.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label10.Location = new System.Drawing.Point(8, 30);
            this.label10.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label10.Name = "label10";
            this.label10.Size = new System.Drawing.Size(78, 25);
            this.label10.TabIndex = 5;
            this.label10.Text = "Ordem:";
            // 
            // label4
            // 
            this.label4.AutoSize = true;
            this.label4.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label4.Location = new System.Drawing.Point(7, 4);
            this.label4.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label4.Name = "label4";
            this.label4.Size = new System.Drawing.Size(154, 25);
            this.label4.TabIndex = 4;
            this.label4.Text = "Ordens na Fila";
            // 
            // panel4
            // 
            this.panel4.Controls.Add(this.gAbertas);
            this.panel4.Controls.Add(this.splitter13);
            this.panel4.Controls.Add(this.groupBox20);
            this.panel4.Controls.Add(this.splitter12);
            this.panel4.Controls.Add(this.groupBox19);
            this.panel4.Controls.Add(this.panel5);
            this.panel4.Dock = System.Windows.Forms.DockStyle.Fill;
            this.panel4.Location = new System.Drawing.Point(4, 199);
            this.panel4.Margin = new System.Windows.Forms.Padding(4);
            this.panel4.Name = "panel4";
            this.panel4.Size = new System.Drawing.Size(1541, 295);
            this.panel4.TabIndex = 4;
            // 
            // gAbertas
            // 
            this.gAbertas.AllowUserToAddRows = false;
            dataGridViewCellStyle9.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle9.BackColor = System.Drawing.SystemColors.Control;
            dataGridViewCellStyle9.Font = new System.Drawing.Font("Microsoft Sans Serif", 15.75F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle9.ForeColor = System.Drawing.SystemColors.WindowText;
            dataGridViewCellStyle9.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle9.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle9.WrapMode = System.Windows.Forms.DataGridViewTriState.True;
            this.gAbertas.ColumnHeadersDefaultCellStyle = dataGridViewCellStyle9;
            this.gAbertas.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            this.gAbertas.ContextMenuStrip = this.mnOrdensAb;
            dataGridViewCellStyle10.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle10.BackColor = System.Drawing.SystemColors.Window;
            dataGridViewCellStyle10.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle10.ForeColor = System.Drawing.SystemColors.ControlText;
            dataGridViewCellStyle10.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle10.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle10.WrapMode = System.Windows.Forms.DataGridViewTriState.False;
            this.gAbertas.DefaultCellStyle = dataGridViewCellStyle10;
            this.gAbertas.Dock = System.Windows.Forms.DockStyle.Fill;
            this.gAbertas.Location = new System.Drawing.Point(0, 80);
            this.gAbertas.Margin = new System.Windows.Forms.Padding(4);
            this.gAbertas.MultiSelect = false;
            this.gAbertas.Name = "gAbertas";
            this.gAbertas.ReadOnly = true;
            this.gAbertas.SelectionMode = System.Windows.Forms.DataGridViewSelectionMode.CellSelect;
            this.gAbertas.Size = new System.Drawing.Size(1266, 124);
            this.gAbertas.TabIndex = 1;
            this.gAbertas.CellClick += new System.Windows.Forms.DataGridViewCellEventHandler(this.gAbertas_CellClick);
            this.gAbertas.CellContentClick += new System.Windows.Forms.DataGridViewCellEventHandler(this.gAbertas_CellContentClick);
            this.gAbertas.CellFormatting += new System.Windows.Forms.DataGridViewCellFormattingEventHandler(this.gAbertas_CellFormatting);
            this.gAbertas.SelectionChanged += new System.EventHandler(this.gAbertas_SelectionChanged);
            // 
            // mnOrdensAb
            // 
            this.mnOrdensAb.ImageScalingSize = new System.Drawing.Size(20, 20);
            this.mnOrdensAb.Items.AddRange(new System.Windows.Forms.ToolStripItem[] {
            this.imprimirEtiquetaToolStripMenuItem,
            this.imprimirEtiquetaSimplificadaToolStripMenuItem,
            this.imprimirOrdemQtdeToolStripMenuItem,
            this.imprimirToolStripMenuItem,
            this.apontarInicioFilToolStripMenuItem,
            this.apontarQuantidadeToolStripMenuItem,
            this.toolStripMenuItem1,
            this.encerrarAOrdemToolStripMenuItem,
            this.apontarPorCodigoDeBarrasToolStripMenuItem});
            this.mnOrdensAb.Name = "mnOrdensAb";
            this.mnOrdensAb.Size = new System.Drawing.Size(308, 178);
            this.mnOrdensAb.Opening += new System.ComponentModel.CancelEventHandler(this.mnOrdensAb_Opening);
            // 
            // imprimirEtiquetaToolStripMenuItem
            // 
            this.imprimirEtiquetaToolStripMenuItem.Name = "imprimirEtiquetaToolStripMenuItem";
            this.imprimirEtiquetaToolStripMenuItem.Size = new System.Drawing.Size(307, 24);
            this.imprimirEtiquetaToolStripMenuItem.Text = "Imprimir Etiqueta";
            this.imprimirEtiquetaToolStripMenuItem.Click += new System.EventHandler(this.imprimirEtiquetaToolStripMenuItem_Click);
            //
            // imprimirEtiquetaSimplificadaToolStripMenuItem
            //
            this.imprimirEtiquetaSimplificadaToolStripMenuItem.Name = "imprimirEtiquetaSimplificadaToolStripMenuItem";
            this.imprimirEtiquetaSimplificadaToolStripMenuItem.Size = new System.Drawing.Size(307, 24);
            this.imprimirEtiquetaSimplificadaToolStripMenuItem.Text = "Imprimir Etiqueta Simplificada";
            this.imprimirEtiquetaSimplificadaToolStripMenuItem.Click += new System.EventHandler(this.imprimirEtiquetaSimplificadaToolStripMenuItem_Click);
            //
            // imprimirOrdemQtdeToolStripMenuItem
            //
            this.imprimirOrdemQtdeToolStripMenuItem.Name = "imprimirOrdemQtdeToolStripMenuItem";
            this.imprimirOrdemQtdeToolStripMenuItem.Size = new System.Drawing.Size(307, 24);
            this.imprimirOrdemQtdeToolStripMenuItem.Text = "Imprimir Ordem com Quantidade";
            this.imprimirOrdemQtdeToolStripMenuItem.Click += new System.EventHandler(this.imprimirOrdemQtdeToolStripMenuItem_Click);
            // 
            // imprimirToolStripMenuItem
            // 
            this.imprimirToolStripMenuItem.DropDownItems.AddRange(new System.Windows.Forms.ToolStripItem[] {
            this.ordemToolStripMenuItem,
            this.eanToolStripMenuItem,
            this.estoqueToolStripMenuItem,
            this.seloToolStripMenuItem});
            this.imprimirToolStripMenuItem.Name = "imprimirToolStripMenuItem";
            this.imprimirToolStripMenuItem.Size = new System.Drawing.Size(307, 24);
            this.imprimirToolStripMenuItem.Text = "Imprimir";
            // 
            // ordemToolStripMenuItem
            // 
            this.ordemToolStripMenuItem.Name = "ordemToolStripMenuItem";
            this.ordemToolStripMenuItem.Size = new System.Drawing.Size(137, 26);
            this.ordemToolStripMenuItem.Text = "Ordem";
            this.ordemToolStripMenuItem.Click += new System.EventHandler(this.ordemToolStripMenuItem_Click_1);
            // 
            // eanToolStripMenuItem
            // 
            this.eanToolStripMenuItem.Name = "eanToolStripMenuItem";
            this.eanToolStripMenuItem.Size = new System.Drawing.Size(137, 26);
            this.eanToolStripMenuItem.Text = "Ean";
            this.eanToolStripMenuItem.Click += new System.EventHandler(this.eanToolStripMenuItem_Click);
            // 
            // estoqueToolStripMenuItem
            // 
            this.estoqueToolStripMenuItem.Name = "estoqueToolStripMenuItem";
            this.estoqueToolStripMenuItem.Size = new System.Drawing.Size(137, 26);
            this.estoqueToolStripMenuItem.Text = "Estoque";
            this.estoqueToolStripMenuItem.Click += new System.EventHandler(this.estoqueToolStripMenuItem_Click);
            // 
            // seloToolStripMenuItem
            // 
            this.seloToolStripMenuItem.Name = "seloToolStripMenuItem";
            this.seloToolStripMenuItem.Size = new System.Drawing.Size(137, 26);
            this.seloToolStripMenuItem.Text = "Selo";
            this.seloToolStripMenuItem.Click += new System.EventHandler(this.seloToolStripMenuItem_Click);
            // 
            // apontarInicioFilToolStripMenuItem
            // 
            this.apontarInicioFilToolStripMenuItem.Name = "apontarInicioFilToolStripMenuItem";
            this.apontarInicioFilToolStripMenuItem.Size = new System.Drawing.Size(307, 24);
            this.apontarInicioFilToolStripMenuItem.Text = "Apontar Início/Fim";
            this.apontarInicioFilToolStripMenuItem.Click += new System.EventHandler(this.apontarInicioFilToolStripMenuItem_Click);
            // 
            // apontarQuantidadeToolStripMenuItem
            // 
            this.apontarQuantidadeToolStripMenuItem.Name = "apontarQuantidadeToolStripMenuItem";
            this.apontarQuantidadeToolStripMenuItem.Size = new System.Drawing.Size(307, 24);
            this.apontarQuantidadeToolStripMenuItem.Text = "Apontar Quantidade";
            this.apontarQuantidadeToolStripMenuItem.Click += new System.EventHandler(this.apontarQuantidadeToolStripMenuItem_Click);
            // 
            // toolStripMenuItem1
            // 
            this.toolStripMenuItem1.Name = "toolStripMenuItem1";
            this.toolStripMenuItem1.Size = new System.Drawing.Size(304, 6);
            // 
            // encerrarAOrdemToolStripMenuItem
            // 
            this.encerrarAOrdemToolStripMenuItem.Name = "encerrarAOrdemToolStripMenuItem";
            this.encerrarAOrdemToolStripMenuItem.Size = new System.Drawing.Size(307, 24);
            this.encerrarAOrdemToolStripMenuItem.Text = "Encerrar Operação";
            this.encerrarAOrdemToolStripMenuItem.Click += new System.EventHandler(this.encerrarAOrdemToolStripMenuItem_Click);
            // 
            // apontarPorCodigoDeBarrasToolStripMenuItem
            // 
            this.apontarPorCodigoDeBarrasToolStripMenuItem.Name = "apontarPorCodigoDeBarrasToolStripMenuItem";
            this.apontarPorCodigoDeBarrasToolStripMenuItem.Size = new System.Drawing.Size(307, 24);
            this.apontarPorCodigoDeBarrasToolStripMenuItem.Text = "Apontar por Código de Barras [F8]";
            this.apontarPorCodigoDeBarrasToolStripMenuItem.Click += new System.EventHandler(this.apontarPorCodigoDeBarrasToolStripMenuItem_Click);
            // 
            // splitter13
            // 
            this.splitter13.BorderStyle = System.Windows.Forms.BorderStyle.FixedSingle;
            this.splitter13.Dock = System.Windows.Forms.DockStyle.Bottom;
            this.splitter13.Location = new System.Drawing.Point(0, 204);
            this.splitter13.Margin = new System.Windows.Forms.Padding(4);
            this.splitter13.Name = "splitter13";
            this.splitter13.Size = new System.Drawing.Size(1266, 7);
            this.splitter13.TabIndex = 9;
            this.splitter13.TabStop = false;
            // 
            // groupBox20
            // 
            this.groupBox20.Controls.Add(this.txtNarrativa);
            this.groupBox20.Dock = System.Windows.Forms.DockStyle.Bottom;
            this.groupBox20.Font = new System.Drawing.Font("Microsoft Sans Serif", 9.75F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.groupBox20.Location = new System.Drawing.Point(0, 211);
            this.groupBox20.Margin = new System.Windows.Forms.Padding(4);
            this.groupBox20.Name = "groupBox20";
            this.groupBox20.Padding = new System.Windows.Forms.Padding(4);
            this.groupBox20.Size = new System.Drawing.Size(1266, 84);
            this.groupBox20.TabIndex = 5;
            this.groupBox20.TabStop = false;
            this.groupBox20.Text = "Narrativa";
            // 
            // txtNarrativa
            // 
            this.txtNarrativa.Dock = System.Windows.Forms.DockStyle.Fill;
            this.txtNarrativa.Location = new System.Drawing.Point(4, 23);
            this.txtNarrativa.Margin = new System.Windows.Forms.Padding(4);
            this.txtNarrativa.Multiline = true;
            this.txtNarrativa.Name = "txtNarrativa";
            this.txtNarrativa.Size = new System.Drawing.Size(1258, 57);
            this.txtNarrativa.TabIndex = 0;
            // 
            // splitter12
            // 
            this.splitter12.Dock = System.Windows.Forms.DockStyle.Right;
            this.splitter12.Location = new System.Drawing.Point(1266, 80);
            this.splitter12.Margin = new System.Windows.Forms.Padding(4);
            this.splitter12.Name = "splitter12";
            this.splitter12.Size = new System.Drawing.Size(8, 215);
            this.splitter12.TabIndex = 4;
            this.splitter12.TabStop = false;
            // 
            // groupBox19
            // 
            this.groupBox19.Controls.Add(this.btnTelaCheia);
            this.groupBox19.Controls.Add(this.pimgFotoProdOrdAb);
            this.groupBox19.Dock = System.Windows.Forms.DockStyle.Right;
            this.groupBox19.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.groupBox19.Location = new System.Drawing.Point(1274, 80);
            this.groupBox19.Margin = new System.Windows.Forms.Padding(4);
            this.groupBox19.Name = "groupBox19";
            this.groupBox19.Padding = new System.Windows.Forms.Padding(4);
            this.groupBox19.Size = new System.Drawing.Size(267, 215);
            this.groupBox19.TabIndex = 3;
            this.groupBox19.TabStop = false;
            this.groupBox19.Text = "Foto";
            // 
            // btnTelaCheia
            // 
            this.btnTelaCheia.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.btnTelaCheia.BackColor = System.Drawing.SystemColors.ButtonHighlight;
            this.btnTelaCheia.FlatStyle = System.Windows.Forms.FlatStyle.Popup;
            this.btnTelaCheia.Font = new System.Drawing.Font("Microsoft Sans Serif", 8.25F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnTelaCheia.Location = new System.Drawing.Point(155, 2);
            this.btnTelaCheia.Margin = new System.Windows.Forms.Padding(4);
            this.btnTelaCheia.Name = "btnTelaCheia";
            this.btnTelaCheia.Size = new System.Drawing.Size(112, 23);
            this.btnTelaCheia.TabIndex = 23;
            this.btnTelaCheia.Text = "Tela Cheia";
            this.btnTelaCheia.UseVisualStyleBackColor = false;
            this.btnTelaCheia.Click += new System.EventHandler(this.btnTelaCheia_Click);
            // 
            // pimgFotoProdOrdAb
            // 
            this.pimgFotoProdOrdAb.Dock = System.Windows.Forms.DockStyle.Fill;
            this.pimgFotoProdOrdAb.Location = new System.Drawing.Point(4, 27);
            this.pimgFotoProdOrdAb.Margin = new System.Windows.Forms.Padding(4);
            this.pimgFotoProdOrdAb.Name = "pimgFotoProdOrdAb";
            this.pimgFotoProdOrdAb.Size = new System.Drawing.Size(259, 184);
            this.pimgFotoProdOrdAb.SizeMode = System.Windows.Forms.PictureBoxSizeMode.Zoom;
            this.pimgFotoProdOrdAb.TabIndex = 0;
            this.pimgFotoProdOrdAb.TabStop = false;
            // 
            // panel5
            // 
            this.panel5.BorderStyle = System.Windows.Forms.BorderStyle.FixedSingle;
            this.panel5.Controls.Add(this.chkOcultarCumpridas);
            this.panel5.Controls.Add(this.label63);
            // 
            // chkOcultarCumpridas
            // 
            this.chkOcultarCumpridas.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.chkOcultarCumpridas.AutoSize = true;
            this.chkOcultarCumpridas.Checked = true;
            this.chkOcultarCumpridas.CheckState = System.Windows.Forms.CheckState.Checked;
            this.chkOcultarCumpridas.Location = new System.Drawing.Point(1283, 26);
            this.chkOcultarCumpridas.Name = "chkOcultarCumpridas";
            this.chkOcultarCumpridas.Size = new System.Drawing.Size(242, 25);
            this.chkOcultarCumpridas.TabIndex = 90;
            this.chkOcultarCumpridas.Text = "Ocultar operações cumpridas";
            this.chkOcultarCumpridas.UseVisualStyleBackColor = true;
            this.chkOcultarCumpridas.CheckedChanged += new System.EventHandler(this.chkOcultarCumpridas_CheckedChanged);
            this.panel5.Controls.Add(this.groupBox1);
            this.panel5.Controls.Add(this.label3);
            this.panel5.Dock = System.Windows.Forms.DockStyle.Top;
            this.panel5.Location = new System.Drawing.Point(0, 0);
            this.panel5.Margin = new System.Windows.Forms.Padding(4);
            this.panel5.Name = "panel5";
            this.panel5.Size = new System.Drawing.Size(1541, 96);
            this.panel5.TabIndex = 2;
            // 
            // label63
            // 
            this.label63.AutoSize = true;
            this.label63.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label63.Location = new System.Drawing.Point(8, 70);
            this.label63.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label63.Name = "label63";
            this.label63.Size = new System.Drawing.Size(1500, 22);
            this.label63.TabIndex = 5;
            this.label63.Text = "ATALHOS: |[F1]APONTAR CICLO| |[F2]APONTAR QTDE| |[F3]ENCERRAR OPERAÇÃO| |[F6]IMPR" +
    "IMIR ETIQUETA| |[F8]APONTAR CÓDIGO DE BARRAS|";
            this.label63.Click += new System.EventHandler(this.label63_Click);
            // 
            // groupBox1
            // 
            this.groupBox1.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.groupBox1.Controls.Add(this.txtCor);
            this.groupBox1.Controls.Add(this.label61);
            this.groupBox1.Controls.Add(this.txtProduto);
            this.groupBox1.Controls.Add(this.label8);
            this.groupBox1.Controls.Add(this.txtOrdem);
            this.groupBox1.Controls.Add(this.label7);
            this.groupBox1.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.groupBox1.Location = new System.Drawing.Point(195, 6);
            this.groupBox1.Margin = new System.Windows.Forms.Padding(4);
            this.groupBox1.Name = "groupBox1";
            this.groupBox1.Padding = new System.Windows.Forms.Padding(4);
            this.groupBox1.Size = new System.Drawing.Size(1070, 60);
            this.groupBox1.TabIndex = 4;
            this.groupBox1.TabStop = false;
            this.groupBox1.Text = "Filtrar";
            // 
            // txtCor
            // 
            this.txtCor.Location = new System.Drawing.Point(339, 22);
            this.txtCor.Margin = new System.Windows.Forms.Padding(4);
            this.txtCor.Name = "txtCor";
            this.txtCor.Size = new System.Drawing.Size(129, 30);
            this.txtCor.TabIndex = 10;
            this.txtCor.KeyDown += new System.Windows.Forms.KeyEventHandler(this.txtCor_KeyDown);
            // 
            // label61
            // 
            this.label61.AutoSize = true;
            this.label61.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label61.Location = new System.Drawing.Point(256, 26);
            this.label61.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label61.Name = "label61";
            this.label61.Size = new System.Drawing.Size(79, 25);
            this.label61.TabIndex = 9;
            this.label61.Text = "Pedido:";
            // 
            // txtProduto
            // 
            this.txtProduto.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.txtProduto.CharacterCasing = System.Windows.Forms.CharacterCasing.Upper;
            this.txtProduto.Location = new System.Drawing.Point(575, 22);
            this.txtProduto.Margin = new System.Windows.Forms.Padding(4);
            this.txtProduto.Name = "txtProduto";
            this.txtProduto.Size = new System.Drawing.Size(488, 30);
            this.txtProduto.TabIndex = 8;
            this.txtProduto.KeyDown += new System.Windows.Forms.KeyEventHandler(this.txtProduto_KeyDown);
            this.txtProduto.KeyPress += new System.Windows.Forms.KeyPressEventHandler(this.txtProduto_KeyPress);
            // 
            // label8
            // 
            this.label8.AutoSize = true;
            this.label8.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label8.Location = new System.Drawing.Point(475, 26);
            this.label8.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label8.Name = "label8";
            this.label8.Size = new System.Drawing.Size(86, 25);
            this.label8.TabIndex = 7;
            this.label8.Text = "Produto:";
            // 
            // txtOrdem
            // 
            this.txtOrdem.Location = new System.Drawing.Point(92, 22);
            this.txtOrdem.Margin = new System.Windows.Forms.Padding(4);
            this.txtOrdem.Name = "txtOrdem";
            this.txtOrdem.Size = new System.Drawing.Size(155, 30);
            this.txtOrdem.TabIndex = 6;
            this.txtOrdem.KeyDown += new System.Windows.Forms.KeyEventHandler(this.txtOrdem_KeyDown);
            this.txtOrdem.KeyPress += new System.Windows.Forms.KeyPressEventHandler(this.txtOrdem_KeyPress);
            // 
            // label7
            // 
            this.label7.AutoSize = true;
            this.label7.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label7.Location = new System.Drawing.Point(8, 26);
            this.label7.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label7.Name = "label7";
            this.label7.Size = new System.Drawing.Size(78, 25);
            this.label7.TabIndex = 5;
            this.label7.Text = "Ordem:";
            // 
            // label3
            // 
            this.label3.AutoSize = true;
            this.label3.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label3.Location = new System.Drawing.Point(8, 22);
            this.label3.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label3.Name = "label3";
            this.label3.Size = new System.Drawing.Size(164, 25);
            this.label3.TabIndex = 3;
            this.label3.Text = "Ordens Abertas";
            // 
            // tabControl1
            // 
            this.tabControl1.Controls.Add(this.tpApontamento);
            this.tabControl1.Controls.Add(this.tabPage1);
            this.tabControl1.Controls.Add(this.tpEstoque);
            this.tabControl1.Controls.Add(this.tpProduto);
            this.tabControl1.Controls.Add(this.tpEstatisticas);
            this.tabControl1.SelectedIndexChanged += new System.EventHandler(this.tabControl1_SelectedIndexChanged);
            // 
            // tpEstatisticas  [2026-09-03 - RONALDO FAJAN]
            // 
            this.tpEstatisticas.Controls.Add(this.tcEstatisticas);
            //
            // tcEstatisticas  [2026-09-03 - RONALDO FAJAN] menu interno da aba
            //
            this.tcEstatisticas.Controls.Add(this.tpDesempenho);
            this.tcEstatisticas.Controls.Add(this.tpParadas);
            this.tcEstatisticas.Dock = System.Windows.Forms.DockStyle.Fill;
            this.tcEstatisticas.Location = new System.Drawing.Point(4, 4);
            this.tcEstatisticas.Name = "tcEstatisticas";
            this.tcEstatisticas.SelectedIndex = 0;
            this.tcEstatisticas.Size = new System.Drawing.Size(1541, 749);
            this.tcEstatisticas.TabIndex = 0;
            this.tcEstatisticas.SelectedIndexChanged += new System.EventHandler(this.tcEstatisticas_SelectedIndexChanged);
            //
            // tpDesempenho
            //
            this.tpDesempenho.Controls.Add(this.flpRelogios);
            this.tpDesempenho.Controls.Add(this.splEstatisticas);
            this.tpDesempenho.Controls.Add(this.gEstatisticas);
            this.tpDesempenho.Controls.Add(this.pnEstatTopo);
            this.tpDesempenho.Location = new System.Drawing.Point(4, 25);
            this.tpDesempenho.Name = "tpDesempenho";
            this.tpDesempenho.Padding = new System.Windows.Forms.Padding(4);
            this.tpDesempenho.Size = new System.Drawing.Size(1533, 720);
            this.tpDesempenho.TabIndex = 0;
            this.tpDesempenho.Text = "Desempenho";
            this.tpDesempenho.UseVisualStyleBackColor = true;
            //
            // tpParadas
            //
            this.tpParadas.Controls.Add(this.pnParadasGraficos);
            this.tpParadas.Controls.Add(this.splParadas);
            this.tpParadas.Controls.Add(this.gParadas);
            this.tpParadas.Controls.Add(this.pnParadasTopo);
            this.tpParadas.Location = new System.Drawing.Point(4, 25);
            this.tpParadas.Name = "tpParadas";
            this.tpParadas.Padding = new System.Windows.Forms.Padding(4);
            this.tpParadas.Size = new System.Drawing.Size(1533, 720);
            this.tpParadas.TabIndex = 1;
            this.tpParadas.Text = "Paradas";
            this.tpParadas.UseVisualStyleBackColor = true;
            //
            // pnParadasTopo
            //
            this.pnParadasTopo.Controls.Add(this.btnAtualizarParadas);
            this.pnParadasTopo.Controls.Add(this.lblParadasTitulo);
            this.pnParadasTopo.Dock = System.Windows.Forms.DockStyle.Top;
            this.pnParadasTopo.Location = new System.Drawing.Point(4, 4);
            this.pnParadasTopo.Name = "pnParadasTopo";
            this.pnParadasTopo.Size = new System.Drawing.Size(1525, 40);
            this.pnParadasTopo.TabIndex = 0;
            //
            // lblParadasTitulo
            //
            this.lblParadasTitulo.AutoSize = true;
            this.lblParadasTitulo.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Bold);
            this.lblParadasTitulo.Location = new System.Drawing.Point(8, 8);
            this.lblParadasTitulo.Name = "lblParadasTitulo";
            this.lblParadasTitulo.Size = new System.Drawing.Size(600, 25);
            this.lblParadasTitulo.TabIndex = 0;
            this.lblParadasTitulo.Text = "Paradas por Setor";
            //
            // btnAtualizarParadas
            //
            this.btnAtualizarParadas.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.btnAtualizarParadas.Location = new System.Drawing.Point(1374, 4);
            this.btnAtualizarParadas.Name = "btnAtualizarParadas";
            this.btnAtualizarParadas.Size = new System.Drawing.Size(135, 31);
            this.btnAtualizarParadas.TabIndex = 1;
            this.btnAtualizarParadas.Text = "Atualizar [F5]";
            this.btnAtualizarParadas.UseVisualStyleBackColor = true;
            this.btnAtualizarParadas.Click += new System.EventHandler(this.btnAtualizarParadas_Click);
            //
            // gParadas
            //
            this.gParadas.AllowUserToAddRows = false;
            this.gParadas.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.DisableResizing;
            this.gParadas.Dock = System.Windows.Forms.DockStyle.Top;
            this.gParadas.Location = new System.Drawing.Point(4, 44);
            this.gParadas.Name = "gParadas";
            this.gParadas.RowHeadersWidth = 26;
            this.gParadas.Size = new System.Drawing.Size(1525, 300);
            this.gParadas.TabIndex = 1;
            //
            // splParadas
            //
            this.splParadas.Dock = System.Windows.Forms.DockStyle.Top;
            this.splParadas.Location = new System.Drawing.Point(4, 344);
            this.splParadas.Name = "splParadas";
            this.splParadas.Size = new System.Drawing.Size(1525, 7);
            this.splParadas.TabIndex = 2;
            this.splParadas.TabStop = false;
            //
            // pnParadasGraficos
            //
            this.pnParadasGraficos.Controls.Add(this.chParadasCT);
            this.pnParadasGraficos.Controls.Add(this.splParadasGraf);
            this.pnParadasGraficos.Controls.Add(this.chParadasMotivo);
            this.pnParadasGraficos.Dock = System.Windows.Forms.DockStyle.Fill;
            this.pnParadasGraficos.Location = new System.Drawing.Point(4, 351);
            this.pnParadasGraficos.Name = "pnParadasGraficos";
            this.pnParadasGraficos.Size = new System.Drawing.Size(1525, 365);
            this.pnParadasGraficos.TabIndex = 3;
            //
            // chParadasMotivo
            //
            this.chParadasMotivo.Dock = System.Windows.Forms.DockStyle.Left;
            this.chParadasMotivo.Location = new System.Drawing.Point(0, 0);
            this.chParadasMotivo.Name = "chParadasMotivo";
            this.chParadasMotivo.Size = new System.Drawing.Size(760, 365);
            this.chParadasMotivo.TabIndex = 0;
            //
            // splParadasGraf
            //
            this.splParadasGraf.Location = new System.Drawing.Point(760, 0);
            this.splParadasGraf.Name = "splParadasGraf";
            this.splParadasGraf.Size = new System.Drawing.Size(7, 365);
            this.splParadasGraf.TabIndex = 1;
            this.splParadasGraf.TabStop = false;
            //
            // chParadasCT
            //
            this.chParadasCT.Dock = System.Windows.Forms.DockStyle.Fill;
            this.chParadasCT.Location = new System.Drawing.Point(767, 0);
            this.chParadasCT.Name = "chParadasCT";
            this.chParadasCT.Size = new System.Drawing.Size(758, 365);
            this.chParadasCT.TabIndex = 2;
            this.tpEstatisticas.Location = new System.Drawing.Point(4, 25);
            this.tpEstatisticas.Name = "tpEstatisticas";
            this.tpEstatisticas.Padding = new System.Windows.Forms.Padding(4);
            this.tpEstatisticas.Size = new System.Drawing.Size(1549, 757);
            this.tpEstatisticas.TabIndex = 4;
            this.tpEstatisticas.Text = "Estatísticas";
            this.tpEstatisticas.UseVisualStyleBackColor = true;
            // 
            // pnEstatTopo
            // 
            this.pnEstatTopo.Controls.Add(this.btnAtualizarEstat);
            this.pnEstatTopo.Controls.Add(this.lblEstatTitulo);
            this.pnEstatTopo.Dock = System.Windows.Forms.DockStyle.Top;
            this.pnEstatTopo.Location = new System.Drawing.Point(4, 4);
            this.pnEstatTopo.Name = "pnEstatTopo";
            this.pnEstatTopo.Size = new System.Drawing.Size(1541, 40);
            this.pnEstatTopo.TabIndex = 0;
            // 
            // lblEstatTitulo
            // 
            this.lblEstatTitulo.AutoSize = true;
            this.lblEstatTitulo.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Bold);
            this.lblEstatTitulo.Location = new System.Drawing.Point(8, 8);
            this.lblEstatTitulo.Name = "lblEstatTitulo";
            this.lblEstatTitulo.Size = new System.Drawing.Size(420, 25);
            this.lblEstatTitulo.TabIndex = 0;
            this.lblEstatTitulo.Text = "Carga por Centro de Trabalho";
            // 
            // btnAtualizarEstat
            // 
            this.btnAtualizarEstat.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.btnAtualizarEstat.Location = new System.Drawing.Point(1390, 4);
            this.btnAtualizarEstat.Name = "btnAtualizarEstat";
            this.btnAtualizarEstat.Size = new System.Drawing.Size(135, 31);
            this.btnAtualizarEstat.TabIndex = 1;
            this.btnAtualizarEstat.Text = "Atualizar [F5]";
            this.btnAtualizarEstat.UseVisualStyleBackColor = true;
            this.btnAtualizarEstat.Click += new System.EventHandler(this.btnAtualizarEstat_Click);
            // 
            // gEstatisticas
            // 
            this.gEstatisticas.AllowUserToAddRows = false;
            this.gEstatisticas.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.DisableResizing;
            this.gEstatisticas.Dock = System.Windows.Forms.DockStyle.Top;
            this.gEstatisticas.Location = new System.Drawing.Point(4, 44);
            this.gEstatisticas.Name = "gEstatisticas";
            this.gEstatisticas.RowHeadersWidth = 26;
            this.gEstatisticas.Size = new System.Drawing.Size(1541, 330);
            this.gEstatisticas.TabIndex = 1;
            // 
            // splEstatisticas
            // 
            this.splEstatisticas.Dock = System.Windows.Forms.DockStyle.Top;
            this.splEstatisticas.Location = new System.Drawing.Point(4, 374);
            this.splEstatisticas.Name = "splEstatisticas";
            this.splEstatisticas.Size = new System.Drawing.Size(1541, 7);
            this.splEstatisticas.TabIndex = 2;
            this.splEstatisticas.TabStop = false;
            // 
            // flpRelogios  [2026-09-03 - RONALDO FAJAN] painel dos mostradores por CT
            // 
            this.flpRelogios.AutoScroll = true;
            this.flpRelogios.BackColor = System.Drawing.Color.White;
            this.flpRelogios.Dock = System.Windows.Forms.DockStyle.Fill;
            this.flpRelogios.Location = new System.Drawing.Point(4, 381);
            this.flpRelogios.Name = "flpRelogios";
            this.flpRelogios.Padding = new System.Windows.Forms.Padding(8);
            this.flpRelogios.Size = new System.Drawing.Size(1541, 372);
            this.flpRelogios.TabIndex = 3;
            this.flpRelogios.Resize += new System.EventHandler(this.flpRelogios_Resize);
            this.tabControl1.Dock = System.Windows.Forms.DockStyle.Fill;
            this.tabControl1.Location = new System.Drawing.Point(0, 0);
            this.tabControl1.Margin = new System.Windows.Forms.Padding(4);
            this.tabControl1.Name = "tabControl1";
            this.tabControl1.SelectedIndex = 0;
            this.tabControl1.Size = new System.Drawing.Size(1557, 786);
            this.tabControl1.TabIndex = 9;
            // 
            // tpApontamento
            // 
            this.tpApontamento.Controls.Add(this.panel4);
            this.tpApontamento.Controls.Add(this.splitter2);
            this.tpApontamento.Controls.Add(this.pnOrdensAlocadas);
            this.tpApontamento.Controls.Add(this.pnOrdensFila);
            this.tpApontamento.Controls.Add(this.splitter1);
            this.tpApontamento.Controls.Add(this.panel1);
            this.tpApontamento.Controls.Add(this.panel2);
            this.tpApontamento.Location = new System.Drawing.Point(4, 25);
            this.tpApontamento.Margin = new System.Windows.Forms.Padding(4);
            this.tpApontamento.Name = "tpApontamento";
            this.tpApontamento.Padding = new System.Windows.Forms.Padding(4);
            this.tpApontamento.Size = new System.Drawing.Size(1549, 757);
            this.tpApontamento.TabIndex = 0;
            this.tpApontamento.Text = "Apontamento";
            this.tpApontamento.UseVisualStyleBackColor = true;
            // 
            // splitter2
            // 
            this.splitter2.BorderStyle = System.Windows.Forms.BorderStyle.FixedSingle;
            this.splitter2.Dock = System.Windows.Forms.DockStyle.Top;
            this.splitter2.Location = new System.Drawing.Point(4, 192);
            this.splitter2.Margin = new System.Windows.Forms.Padding(4);
            this.splitter2.Name = "splitter2";
            this.splitter2.Size = new System.Drawing.Size(1541, 7);
            this.splitter2.TabIndex = 9;
            this.splitter2.TabStop = false;
            // 
            // pnOrdensAlocadas
            // 
            this.pnOrdensAlocadas.Controls.Add(this.gAlocadas);
            this.pnOrdensAlocadas.Controls.Add(this.panel8);
            this.pnOrdensAlocadas.Dock = System.Windows.Forms.DockStyle.Top;
            this.pnOrdensAlocadas.Location = new System.Drawing.Point(4, 48);
            this.pnOrdensAlocadas.Margin = new System.Windows.Forms.Padding(4);
            this.pnOrdensAlocadas.Name = "pnOrdensAlocadas";
            this.pnOrdensAlocadas.Size = new System.Drawing.Size(1541, 144);
            this.pnOrdensAlocadas.TabIndex = 4;
            // 
            // gAlocadas
            // 
            this.gAlocadas.AllowUserToAddRows = false;
            dataGridViewCellStyle11.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle11.BackColor = System.Drawing.SystemColors.Control;
            dataGridViewCellStyle11.Font = new System.Drawing.Font("Microsoft Sans Serif", 15.75F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle11.ForeColor = System.Drawing.SystemColors.WindowText;
            dataGridViewCellStyle11.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle11.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle11.WrapMode = System.Windows.Forms.DataGridViewTriState.True;
            this.gAlocadas.ColumnHeadersDefaultCellStyle = dataGridViewCellStyle11;
            this.gAlocadas.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            dataGridViewCellStyle12.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle12.BackColor = System.Drawing.SystemColors.Window;
            dataGridViewCellStyle12.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle12.ForeColor = System.Drawing.SystemColors.ControlText;
            dataGridViewCellStyle12.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle12.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle12.WrapMode = System.Windows.Forms.DataGridViewTriState.False;
            this.gAlocadas.DefaultCellStyle = dataGridViewCellStyle12;
            this.gAlocadas.Dock = System.Windows.Forms.DockStyle.Fill;
            this.gAlocadas.Location = new System.Drawing.Point(0, 28);
            this.gAlocadas.Margin = new System.Windows.Forms.Padding(4);
            this.gAlocadas.MultiSelect = false;
            this.gAlocadas.Name = "gAlocadas";
            this.gAlocadas.ReadOnly = true;
            this.gAlocadas.SelectionMode = System.Windows.Forms.DataGridViewSelectionMode.FullRowSelect;
            this.gAlocadas.Size = new System.Drawing.Size(1541, 116);
            this.gAlocadas.TabIndex = 0;
            // 
            // panel8
            // 
            this.panel8.BorderStyle = System.Windows.Forms.BorderStyle.FixedSingle;
            this.panel8.Controls.Add(this.label66);
            this.panel8.Dock = System.Windows.Forms.DockStyle.Top;
            this.panel8.Location = new System.Drawing.Point(0, 0);
            this.panel8.Margin = new System.Windows.Forms.Padding(4);
            this.panel8.Name = "panel8";
            this.panel8.Size = new System.Drawing.Size(1541, 28);
            this.panel8.TabIndex = 1;
            // 
            // label66
            // 
            this.label66.AutoSize = true;
            this.label66.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label66.Location = new System.Drawing.Point(7, 4);
            this.label66.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label66.Name = "label66";
            this.label66.Size = new System.Drawing.Size(179, 25);
            this.label66.TabIndex = 4;
            this.label66.Text = "Ordens Alocadas";
            // 
            // splitter1
            // 
            this.splitter1.BorderStyle = System.Windows.Forms.BorderStyle.FixedSingle;
            this.splitter1.Dock = System.Windows.Forms.DockStyle.Bottom;
            this.splitter1.Location = new System.Drawing.Point(4, 494);
            this.splitter1.Margin = new System.Windows.Forms.Padding(4);
            this.splitter1.Name = "splitter1";
            this.splitter1.Size = new System.Drawing.Size(1541, 7);
            this.splitter1.TabIndex = 8;
            this.splitter1.TabStop = false;
            // 
            // tabPage1
            // 
            this.tabPage1.Controls.Add(this.gOrdensApontadas);
            this.tabPage1.Controls.Add(this.panel13);
            this.tabPage1.Location = new System.Drawing.Point(4, 25);
            this.tabPage1.Margin = new System.Windows.Forms.Padding(4);
            this.tabPage1.Name = "tabPage1";
            this.tabPage1.Padding = new System.Windows.Forms.Padding(4);
            this.tabPage1.Size = new System.Drawing.Size(1549, 757);
            this.tabPage1.TabIndex = 2;
            this.tabPage1.Text = "Ordens Apontadas";
            this.tabPage1.UseVisualStyleBackColor = true;
            // 
            // gOrdensApontadas
            // 
            this.gOrdensApontadas.AllowUserToAddRows = false;
            dataGridViewCellStyle13.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle13.BackColor = System.Drawing.SystemColors.Control;
            dataGridViewCellStyle13.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle13.ForeColor = System.Drawing.SystemColors.WindowText;
            dataGridViewCellStyle13.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle13.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle13.WrapMode = System.Windows.Forms.DataGridViewTriState.True;
            this.gOrdensApontadas.ColumnHeadersDefaultCellStyle = dataGridViewCellStyle13;
            this.gOrdensApontadas.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            this.gOrdensApontadas.ContextMenuStrip = this.mnOrdensENC;
            dataGridViewCellStyle14.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle14.BackColor = System.Drawing.SystemColors.Window;
            dataGridViewCellStyle14.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle14.ForeColor = System.Drawing.SystemColors.ControlText;
            dataGridViewCellStyle14.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle14.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle14.WrapMode = System.Windows.Forms.DataGridViewTriState.False;
            this.gOrdensApontadas.DefaultCellStyle = dataGridViewCellStyle14;
            this.gOrdensApontadas.Dock = System.Windows.Forms.DockStyle.Fill;
            this.gOrdensApontadas.Location = new System.Drawing.Point(4, 178);
            this.gOrdensApontadas.Margin = new System.Windows.Forms.Padding(4);
            this.gOrdensApontadas.MultiSelect = false;
            this.gOrdensApontadas.Name = "gOrdensApontadas";
            this.gOrdensApontadas.ReadOnly = true;
            this.gOrdensApontadas.SelectionMode = System.Windows.Forms.DataGridViewSelectionMode.FullRowSelect;
            this.gOrdensApontadas.Size = new System.Drawing.Size(1541, 575);
            this.gOrdensApontadas.TabIndex = 4;
            // 
            // mnOrdensENC
            // 
            this.mnOrdensENC.ImageScalingSize = new System.Drawing.Size(20, 20);
            this.mnOrdensENC.Items.AddRange(new System.Windows.Forms.ToolStripItem[] {
            this.imprimirToolStripMenuItem1});
            this.mnOrdensENC.Name = "mnOrdensENC";
            this.mnOrdensENC.Size = new System.Drawing.Size(136, 28);
            // 
            // imprimirToolStripMenuItem1
            // 
            this.imprimirToolStripMenuItem1.Name = "imprimirToolStripMenuItem1";
            this.imprimirToolStripMenuItem1.Size = new System.Drawing.Size(135, 24);
            this.imprimirToolStripMenuItem1.Text = "Imprimir";
            this.imprimirToolStripMenuItem1.Click += new System.EventHandler(this.imprimirToolStripMenuItem1_Click);
            // 
            // panel13
            // 
            this.panel13.Controls.Add(this.txtAptPedido);
            this.panel13.Controls.Add(this.label68);
            this.panel13.Controls.Add(this.lblAptOperador);
            this.panel13.Controls.Add(this.btnAptOperador);
            this.panel13.Controls.Add(this.label67);
            this.panel13.Controls.Add(this.txtAptOperador);
            this.panel13.Controls.Add(this.cmbAptSetor);
            this.panel13.Controls.Add(this.label64);
            this.panel13.Controls.Add(this.label65);
            this.panel13.Controls.Add(this.cmbAptCentroTrabalho);
            this.panel13.Controls.Add(this.txtAptOrdem);
            this.panel13.Controls.Add(this.label31);
            this.panel13.Controls.Add(this.lblAptProduto);
            this.panel13.Controls.Add(this.btnAptProduto);
            this.panel13.Controls.Add(this.label30);
            this.panel13.Controls.Add(this.txtAptProduto);
            this.panel13.Controls.Add(this.btnAptFiltrar);
            this.panel13.Controls.Add(this.dtAptFim);
            this.panel13.Controls.Add(this.label28);
            this.panel13.Controls.Add(this.dtAptIni);
            this.panel13.Controls.Add(this.label29);
            this.panel13.Dock = System.Windows.Forms.DockStyle.Top;
            this.panel13.Location = new System.Drawing.Point(4, 4);
            this.panel13.Margin = new System.Windows.Forms.Padding(4);
            this.panel13.Name = "panel13";
            this.panel13.Size = new System.Drawing.Size(1541, 174);
            this.panel13.TabIndex = 0;
            // 
            // txtAptPedido
            // 
            this.txtAptPedido.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtAptPedido.Location = new System.Drawing.Point(883, 12);
            this.txtAptPedido.Margin = new System.Windows.Forms.Padding(4);
            this.txtAptPedido.Name = "txtAptPedido";
            this.txtAptPedido.Size = new System.Drawing.Size(152, 30);
            this.txtAptPedido.TabIndex = 42;
            // 
            // label68
            // 
            this.label68.AutoSize = true;
            this.label68.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label68.Location = new System.Drawing.Point(799, 16);
            this.label68.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label68.Name = "label68";
            this.label68.Size = new System.Drawing.Size(73, 25);
            this.label68.TabIndex = 43;
            this.label68.Text = "Pedido";
            // 
            // lblAptOperador
            // 
            this.lblAptOperador.Enabled = false;
            this.lblAptOperador.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblAptOperador.Location = new System.Drawing.Point(283, 91);
            this.lblAptOperador.Margin = new System.Windows.Forms.Padding(4);
            this.lblAptOperador.Name = "lblAptOperador";
            this.lblAptOperador.Size = new System.Drawing.Size(752, 30);
            this.lblAptOperador.TabIndex = 39;
            // 
            // btnAptOperador
            // 
            this.btnAptOperador.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnAptOperador.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnAptOperador.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnAptOperador.Location = new System.Drawing.Point(229, 91);
            this.btnAptOperador.Margin = new System.Windows.Forms.Padding(4);
            this.btnAptOperador.Name = "btnAptOperador";
            this.btnAptOperador.Size = new System.Drawing.Size(45, 32);
            this.btnAptOperador.TabIndex = 40;
            this.btnAptOperador.Text = "...";
            this.btnAptOperador.UseVisualStyleBackColor = true;
            this.btnAptOperador.Click += new System.EventHandler(this.btnAptOperador_Click);
            // 
            // label67
            // 
            this.label67.AutoSize = true;
            this.label67.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label67.Location = new System.Drawing.Point(25, 95);
            this.label67.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label67.Name = "label67";
            this.label67.Size = new System.Drawing.Size(95, 25);
            this.label67.TabIndex = 41;
            this.label67.Text = "Operador";
            // 
            // txtAptOperador
            // 
            this.txtAptOperador.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtAptOperador.Location = new System.Drawing.Point(141, 91);
            this.txtAptOperador.Margin = new System.Windows.Forms.Padding(4);
            this.txtAptOperador.Name = "txtAptOperador";
            this.txtAptOperador.Size = new System.Drawing.Size(88, 30);
            this.txtAptOperador.TabIndex = 38;
            this.txtAptOperador.Leave += new System.EventHandler(this.txtAptOperador_Leave);
            // 
            // cmbAptSetor
            // 
            this.cmbAptSetor.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.cmbAptSetor.FormattingEnabled = true;
            this.cmbAptSetor.Location = new System.Drawing.Point(141, 130);
            this.cmbAptSetor.Margin = new System.Windows.Forms.Padding(4);
            this.cmbAptSetor.Name = "cmbAptSetor";
            this.cmbAptSetor.Size = new System.Drawing.Size(292, 33);
            this.cmbAptSetor.TabIndex = 34;
            this.cmbAptSetor.SelectedIndexChanged += new System.EventHandler(this.cmbAptSetor_SelectedIndexChanged);
            // 
            // label64
            // 
            this.label64.AutoSize = true;
            this.label64.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label64.Location = new System.Drawing.Point(63, 134);
            this.label64.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label64.Name = "label64";
            this.label64.Size = new System.Drawing.Size(59, 25);
            this.label64.TabIndex = 37;
            this.label64.Text = "Setor";
            // 
            // label65
            // 
            this.label65.AutoSize = true;
            this.label65.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label65.Location = new System.Drawing.Point(443, 134);
            this.label65.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label65.Name = "label65";
            this.label65.Size = new System.Drawing.Size(181, 25);
            this.label65.TabIndex = 35;
            this.label65.Text = "Centro de Trabalho";
            // 
            // cmbAptCentroTrabalho
            // 
            this.cmbAptCentroTrabalho.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.cmbAptCentroTrabalho.FormattingEnabled = true;
            this.cmbAptCentroTrabalho.Location = new System.Drawing.Point(644, 130);
            this.cmbAptCentroTrabalho.Margin = new System.Windows.Forms.Padding(4);
            this.cmbAptCentroTrabalho.Name = "cmbAptCentroTrabalho";
            this.cmbAptCentroTrabalho.Size = new System.Drawing.Size(391, 33);
            this.cmbAptCentroTrabalho.TabIndex = 36;
            // 
            // txtAptOrdem
            // 
            this.txtAptOrdem.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtAptOrdem.Location = new System.Drawing.Point(644, 11);
            this.txtAptOrdem.Margin = new System.Windows.Forms.Padding(4);
            this.txtAptOrdem.Name = "txtAptOrdem";
            this.txtAptOrdem.Size = new System.Drawing.Size(140, 30);
            this.txtAptOrdem.TabIndex = 2;
            // 
            // label31
            // 
            this.label31.AutoSize = true;
            this.label31.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label31.Location = new System.Drawing.Point(560, 15);
            this.label31.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label31.Name = "label31";
            this.label31.Size = new System.Drawing.Size(72, 25);
            this.label31.TabIndex = 33;
            this.label31.Text = "Ordem";
            // 
            // lblAptProduto
            // 
            this.lblAptProduto.Enabled = false;
            this.lblAptProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblAptProduto.Location = new System.Drawing.Point(283, 52);
            this.lblAptProduto.Margin = new System.Windows.Forms.Padding(4);
            this.lblAptProduto.Name = "lblAptProduto";
            this.lblAptProduto.Size = new System.Drawing.Size(752, 30);
            this.lblAptProduto.TabIndex = 4;
            // 
            // btnAptProduto
            // 
            this.btnAptProduto.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnAptProduto.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnAptProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnAptProduto.Location = new System.Drawing.Point(229, 52);
            this.btnAptProduto.Margin = new System.Windows.Forms.Padding(4);
            this.btnAptProduto.Name = "btnAptProduto";
            this.btnAptProduto.Size = new System.Drawing.Size(45, 32);
            this.btnAptProduto.TabIndex = 6;
            this.btnAptProduto.Text = "...";
            this.btnAptProduto.UseVisualStyleBackColor = true;
            this.btnAptProduto.Click += new System.EventHandler(this.btnEnProduto_Click);
            // 
            // label30
            // 
            this.label30.AutoSize = true;
            this.label30.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label30.Location = new System.Drawing.Point(40, 55);
            this.label30.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label30.Name = "label30";
            this.label30.Size = new System.Drawing.Size(80, 25);
            this.label30.TabIndex = 31;
            this.label30.Text = "Produto";
            // 
            // txtAptProduto
            // 
            this.txtAptProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtAptProduto.Location = new System.Drawing.Point(141, 52);
            this.txtAptProduto.Margin = new System.Windows.Forms.Padding(4);
            this.txtAptProduto.Name = "txtAptProduto";
            this.txtAptProduto.Size = new System.Drawing.Size(88, 30);
            this.txtAptProduto.TabIndex = 3;
            this.txtAptProduto.Leave += new System.EventHandler(this.txtEnProduto_Leave);
            // 
            // btnAptFiltrar
            // 
            this.btnAptFiltrar.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnAptFiltrar.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnAptFiltrar.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnAptFiltrar.Location = new System.Drawing.Point(1044, 12);
            this.btnAptFiltrar.Margin = new System.Windows.Forms.Padding(4);
            this.btnAptFiltrar.Name = "btnAptFiltrar";
            this.btnAptFiltrar.Size = new System.Drawing.Size(147, 153);
            this.btnAptFiltrar.TabIndex = 5;
            this.btnAptFiltrar.Text = "Filtrar";
            this.btnAptFiltrar.UseVisualStyleBackColor = true;
            this.btnAptFiltrar.Click += new System.EventHandler(this.btnEnFiltrar_Click);
            // 
            // dtAptFim
            // 
            this.dtAptFim.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.dtAptFim.Format = System.Windows.Forms.DateTimePickerFormat.Short;
            this.dtAptFim.Location = new System.Drawing.Point(375, 12);
            this.dtAptFim.Margin = new System.Windows.Forms.Padding(4);
            this.dtAptFim.Name = "dtAptFim";
            this.dtAptFim.Size = new System.Drawing.Size(164, 30);
            this.dtAptFim.TabIndex = 1;
            // 
            // label28
            // 
            this.label28.AutoSize = true;
            this.label28.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label28.Location = new System.Drawing.Point(316, 18);
            this.label28.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label28.Name = "label28";
            this.label28.Size = new System.Drawing.Size(42, 25);
            this.label28.TabIndex = 27;
            this.label28.Text = "Até";
            // 
            // dtAptIni
            // 
            this.dtAptIni.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.dtAptIni.Format = System.Windows.Forms.DateTimePickerFormat.Short;
            this.dtAptIni.Location = new System.Drawing.Point(139, 12);
            this.dtAptIni.Margin = new System.Windows.Forms.Padding(4);
            this.dtAptIni.Name = "dtAptIni";
            this.dtAptIni.Size = new System.Drawing.Size(164, 30);
            this.dtAptIni.TabIndex = 0;
            // 
            // label29
            // 
            this.label29.AutoSize = true;
            this.label29.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label29.Location = new System.Drawing.Point(43, 15);
            this.label29.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label29.Name = "label29";
            this.label29.Size = new System.Drawing.Size(79, 25);
            this.label29.TabIndex = 26;
            this.label29.Text = "Período";
            // 
            // tpEstoque
            // 
            this.tpEstoque.Controls.Add(this.tabControl2);
            this.tpEstoque.Location = new System.Drawing.Point(4, 25);
            this.tpEstoque.Margin = new System.Windows.Forms.Padding(4);
            this.tpEstoque.Name = "tpEstoque";
            this.tpEstoque.Padding = new System.Windows.Forms.Padding(4);
            this.tpEstoque.Size = new System.Drawing.Size(1549, 757);
            this.tpEstoque.TabIndex = 1;
            this.tpEstoque.Text = "Estoque";
            this.tpEstoque.UseVisualStyleBackColor = true;
            // 
            // tabControl2
            // 
            this.tabControl2.Controls.Add(this.tpSaldo);
            this.tabControl2.Controls.Add(this.tpKardex);
            this.tabControl2.Controls.Add(this.tpMovimentoEstoque);
            this.tabControl2.Controls.Add(this.tabRessuprimento);
            this.tabControl2.Dock = System.Windows.Forms.DockStyle.Fill;
            this.tabControl2.Location = new System.Drawing.Point(4, 4);
            this.tabControl2.Margin = new System.Windows.Forms.Padding(4);
            this.tabControl2.Name = "tabControl2";
            this.tabControl2.SelectedIndex = 0;
            this.tabControl2.Size = new System.Drawing.Size(1541, 749);
            this.tabControl2.TabIndex = 1;
            // 
            // tpSaldo
            // 
            this.tpSaldo.Controls.Add(this.gSaldoEstoque);
            this.tpSaldo.Controls.Add(this.splitter4);
            this.tpSaldo.Controls.Add(this.groupBox4);
            this.tpSaldo.Controls.Add(this.panel11);
            this.tpSaldo.Location = new System.Drawing.Point(4, 25);
            this.tpSaldo.Margin = new System.Windows.Forms.Padding(4);
            this.tpSaldo.Name = "tpSaldo";
            this.tpSaldo.Padding = new System.Windows.Forms.Padding(4);
            this.tpSaldo.Size = new System.Drawing.Size(1533, 720);
            this.tpSaldo.TabIndex = 0;
            this.tpSaldo.Text = "Consulta de Estoque";
            this.tpSaldo.UseVisualStyleBackColor = true;
            // 
            // gSaldoEstoque
            // 
            this.gSaldoEstoque.AllowUserToAddRows = false;
            dataGridViewCellStyle15.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle15.BackColor = System.Drawing.SystemColors.Control;
            dataGridViewCellStyle15.Font = new System.Drawing.Font("Microsoft Sans Serif", 15.75F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle15.ForeColor = System.Drawing.SystemColors.WindowText;
            dataGridViewCellStyle15.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle15.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle15.WrapMode = System.Windows.Forms.DataGridViewTriState.True;
            this.gSaldoEstoque.ColumnHeadersDefaultCellStyle = dataGridViewCellStyle15;
            this.gSaldoEstoque.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            this.gSaldoEstoque.ContextMenuStrip = this.menuEstoque;
            dataGridViewCellStyle16.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle16.BackColor = System.Drawing.SystemColors.Window;
            dataGridViewCellStyle16.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle16.ForeColor = System.Drawing.SystemColors.ControlText;
            dataGridViewCellStyle16.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle16.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle16.WrapMode = System.Windows.Forms.DataGridViewTriState.False;
            this.gSaldoEstoque.DefaultCellStyle = dataGridViewCellStyle16;
            this.gSaldoEstoque.Dock = System.Windows.Forms.DockStyle.Fill;
            this.gSaldoEstoque.Location = new System.Drawing.Point(4, 91);
            this.gSaldoEstoque.Margin = new System.Windows.Forms.Padding(4);
            this.gSaldoEstoque.MultiSelect = false;
            this.gSaldoEstoque.Name = "gSaldoEstoque";
            this.gSaldoEstoque.ReadOnly = true;
            this.gSaldoEstoque.SelectionMode = System.Windows.Forms.DataGridViewSelectionMode.FullRowSelect;
            this.gSaldoEstoque.Size = new System.Drawing.Size(1525, 448);
            this.gSaldoEstoque.TabIndex = 2;
            this.gSaldoEstoque.CellContentClick += new System.Windows.Forms.DataGridViewCellEventHandler(this.gSaldoEstoque_CellContentClick);
            this.gSaldoEstoque.SelectionChanged += new System.EventHandler(this.gSaldoEstoque_SelectionChanged);
            // 
            // menuEstoque
            // 
            this.menuEstoque.ImageScalingSize = new System.Drawing.Size(20, 20);
            this.menuEstoque.Items.AddRange(new System.Windows.Forms.ToolStripItem[] {
            this.imprimirFichaDeInventárioToolStripMenuItem});
            this.menuEstoque.Name = "contextMenuStrip1";
            this.menuEstoque.Size = new System.Drawing.Size(265, 28);
            // 
            // imprimirFichaDeInventárioToolStripMenuItem
            // 
            this.imprimirFichaDeInventárioToolStripMenuItem.Name = "imprimirFichaDeInventárioToolStripMenuItem";
            this.imprimirFichaDeInventárioToolStripMenuItem.Size = new System.Drawing.Size(264, 24);
            this.imprimirFichaDeInventárioToolStripMenuItem.Text = "Imprimir Ficha de Inventário";
            this.imprimirFichaDeInventárioToolStripMenuItem.Click += new System.EventHandler(this.imprimirFichaDeInventárioToolStripMenuItem_Click);
            // 
            // splitter4
            // 
            this.splitter4.BorderStyle = System.Windows.Forms.BorderStyle.FixedSingle;
            this.splitter4.Dock = System.Windows.Forms.DockStyle.Bottom;
            this.splitter4.Location = new System.Drawing.Point(4, 539);
            this.splitter4.Margin = new System.Windows.Forms.Padding(4);
            this.splitter4.Name = "splitter4";
            this.splitter4.Size = new System.Drawing.Size(1525, 7);
            this.splitter4.TabIndex = 9;
            this.splitter4.TabStop = false;
            // 
            // groupBox4
            // 
            this.groupBox4.Controls.Add(this.txtTQtde);
            this.groupBox4.Controls.Add(this.label21);
            this.groupBox4.Controls.Add(this.label20);
            this.groupBox4.Controls.Add(this.txtTObservacao);
            this.groupBox4.Controls.Add(this.btnConfirmaTransf);
            this.groupBox4.Controls.Add(this.label19);
            this.groupBox4.Controls.Add(this.groupBox5);
            this.groupBox4.Controls.Add(this.lblTProduto);
            this.groupBox4.Controls.Add(this.btnTProduto);
            this.groupBox4.Controls.Add(this.label14);
            this.groupBox4.Controls.Add(this.txtTProduto);
            this.groupBox4.Controls.Add(this.groupBox3);
            this.groupBox4.Dock = System.Windows.Forms.DockStyle.Bottom;
            this.groupBox4.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.groupBox4.Location = new System.Drawing.Point(4, 546);
            this.groupBox4.Margin = new System.Windows.Forms.Padding(4);
            this.groupBox4.Name = "groupBox4";
            this.groupBox4.Padding = new System.Windows.Forms.Padding(4);
            this.groupBox4.Size = new System.Drawing.Size(1525, 170);
            this.groupBox4.TabIndex = 3;
            this.groupBox4.TabStop = false;
            this.groupBox4.Text = "Transferência";
            // 
            // txtTQtde
            // 
            this.txtTQtde.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtTQtde.Location = new System.Drawing.Point(884, 31);
            this.txtTQtde.Margin = new System.Windows.Forms.Padding(4);
            this.txtTQtde.Name = "txtTQtde";
            this.txtTQtde.Size = new System.Drawing.Size(88, 30);
            this.txtTQtde.TabIndex = 1;
            // 
            // label21
            // 
            this.label21.AutoSize = true;
            this.label21.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label21.Location = new System.Drawing.Point(755, 34);
            this.label21.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label21.Name = "label21";
            this.label21.Size = new System.Drawing.Size(114, 25);
            this.label21.TabIndex = 28;
            this.label21.Text = "Quantidade";
            // 
            // label20
            // 
            this.label20.AutoSize = true;
            this.label20.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label20.Location = new System.Drawing.Point(981, 32);
            this.label20.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label20.Name = "label20";
            this.label20.Size = new System.Drawing.Size(119, 25);
            this.label20.TabIndex = 27;
            this.label20.Text = "Observação";
            // 
            // txtTObservacao
            // 
            this.txtTObservacao.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.txtTObservacao.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtTObservacao.Location = new System.Drawing.Point(981, 60);
            this.txtTObservacao.Margin = new System.Windows.Forms.Padding(4);
            this.txtTObservacao.Multiline = true;
            this.txtTObservacao.Name = "txtTObservacao";
            this.txtTObservacao.ScrollBars = System.Windows.Forms.ScrollBars.Both;
            this.txtTObservacao.Size = new System.Drawing.Size(358, 105);
            this.txtTObservacao.TabIndex = 6;
            // 
            // btnConfirmaTransf
            // 
            this.btnConfirmaTransf.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.btnConfirmaTransf.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnConfirmaTransf.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnConfirmaTransf.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnConfirmaTransf.Location = new System.Drawing.Point(1349, 60);
            this.btnConfirmaTransf.Margin = new System.Windows.Forms.Padding(4);
            this.btnConfirmaTransf.Name = "btnConfirmaTransf";
            this.btnConfirmaTransf.Size = new System.Drawing.Size(176, 106);
            this.btnConfirmaTransf.TabIndex = 7;
            this.btnConfirmaTransf.Text = "Confirmar Transferência";
            this.btnConfirmaTransf.UseVisualStyleBackColor = true;
            this.btnConfirmaTransf.Click += new System.EventHandler(this.btnConfirmaTransf_Click);
            // 
            // label19
            // 
            this.label19.AutoSize = true;
            this.label19.Font = new System.Drawing.Font("Microsoft Sans Serif", 22F);
            this.label19.Location = new System.Drawing.Point(476, 96);
            this.label19.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label19.Name = "label19";
            this.label19.Size = new System.Drawing.Size(40, 42);
            this.label19.TabIndex = 24;
            this.label19.Text = ">";
            // 
            // groupBox5
            // 
            this.groupBox5.Controls.Add(this.lblTLocalizacaoDest);
            this.groupBox5.Controls.Add(this.label17);
            this.groupBox5.Controls.Add(this.btnTLocalizacaoDest);
            this.groupBox5.Controls.Add(this.txtTLocalizacaoDest);
            this.groupBox5.Controls.Add(this.lblTAlmoxarifadoDest);
            this.groupBox5.Controls.Add(this.label18);
            this.groupBox5.Controls.Add(this.btnTAlmoxarifadoDest);
            this.groupBox5.Controls.Add(this.txtTAlmoxarifadoDest);
            this.groupBox5.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.groupBox5.Location = new System.Drawing.Point(523, 60);
            this.groupBox5.Margin = new System.Windows.Forms.Padding(4);
            this.groupBox5.Name = "groupBox5";
            this.groupBox5.Padding = new System.Windows.Forms.Padding(4);
            this.groupBox5.Size = new System.Drawing.Size(451, 107);
            this.groupBox5.TabIndex = 4;
            this.groupBox5.TabStop = false;
            this.groupBox5.Text = "Destino";
            // 
            // lblTLocalizacaoDest
            // 
            this.lblTLocalizacaoDest.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblTLocalizacaoDest.Enabled = false;
            this.lblTLocalizacaoDest.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblTLocalizacaoDest.Location = new System.Drawing.Point(187, 63);
            this.lblTLocalizacaoDest.Margin = new System.Windows.Forms.Padding(4);
            this.lblTLocalizacaoDest.Name = "lblTLocalizacaoDest";
            this.lblTLocalizacaoDest.Size = new System.Drawing.Size(255, 30);
            this.lblTLocalizacaoDest.TabIndex = 23;
            // 
            // label17
            // 
            this.label17.AutoSize = true;
            this.label17.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label17.Location = new System.Drawing.Point(8, 66);
            this.label17.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label17.Name = "label17";
            this.label17.Size = new System.Drawing.Size(44, 25);
            this.label17.TabIndex = 21;
            this.label17.Text = "Loc";
            // 
            // btnTLocalizacaoDest
            // 
            this.btnTLocalizacaoDest.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnTLocalizacaoDest.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnTLocalizacaoDest.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnTLocalizacaoDest.Location = new System.Drawing.Point(132, 63);
            this.btnTLocalizacaoDest.Margin = new System.Windows.Forms.Padding(4);
            this.btnTLocalizacaoDest.Name = "btnTLocalizacaoDest";
            this.btnTLocalizacaoDest.Size = new System.Drawing.Size(45, 32);
            this.btnTLocalizacaoDest.TabIndex = 12;
            this.btnTLocalizacaoDest.Text = "...";
            this.btnTLocalizacaoDest.UseVisualStyleBackColor = true;
            this.btnTLocalizacaoDest.Click += new System.EventHandler(this.btnTLocalizacaoDest_Click);
            // 
            // txtTLocalizacaoDest
            // 
            this.txtTLocalizacaoDest.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtTLocalizacaoDest.Location = new System.Drawing.Point(69, 63);
            this.txtTLocalizacaoDest.Margin = new System.Windows.Forms.Padding(4);
            this.txtTLocalizacaoDest.Name = "txtTLocalizacaoDest";
            this.txtTLocalizacaoDest.Size = new System.Drawing.Size(63, 30);
            this.txtTLocalizacaoDest.TabIndex = 5;
            this.txtTLocalizacaoDest.Enter += new System.EventHandler(this.txtTLocalizacaoDest_Enter);
            this.txtTLocalizacaoDest.Leave += new System.EventHandler(this.txtTLocalizacaoDest_Leave);
            // 
            // lblTAlmoxarifadoDest
            // 
            this.lblTAlmoxarifadoDest.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblTAlmoxarifadoDest.Enabled = false;
            this.lblTAlmoxarifadoDest.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblTAlmoxarifadoDest.Location = new System.Drawing.Point(187, 23);
            this.lblTAlmoxarifadoDest.Margin = new System.Windows.Forms.Padding(4);
            this.lblTAlmoxarifadoDest.Name = "lblTAlmoxarifadoDest";
            this.lblTAlmoxarifadoDest.Size = new System.Drawing.Size(255, 30);
            this.lblTAlmoxarifadoDest.TabIndex = 19;
            // 
            // label18
            // 
            this.label18.AutoSize = true;
            this.label18.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label18.Location = new System.Drawing.Point(8, 27);
            this.label18.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label18.Name = "label18";
            this.label18.Size = new System.Drawing.Size(52, 25);
            this.label18.TabIndex = 15;
            this.label18.Text = "Amx";
            // 
            // btnTAlmoxarifadoDest
            // 
            this.btnTAlmoxarifadoDest.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnTAlmoxarifadoDest.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnTAlmoxarifadoDest.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnTAlmoxarifadoDest.Location = new System.Drawing.Point(132, 23);
            this.btnTAlmoxarifadoDest.Margin = new System.Windows.Forms.Padding(4);
            this.btnTAlmoxarifadoDest.Name = "btnTAlmoxarifadoDest";
            this.btnTAlmoxarifadoDest.Size = new System.Drawing.Size(45, 32);
            this.btnTAlmoxarifadoDest.TabIndex = 11;
            this.btnTAlmoxarifadoDest.Text = "...";
            this.btnTAlmoxarifadoDest.UseVisualStyleBackColor = true;
            this.btnTAlmoxarifadoDest.Click += new System.EventHandler(this.btnTAlmoxarifadoDest_Click);
            // 
            // txtTAlmoxarifadoDest
            // 
            this.txtTAlmoxarifadoDest.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtTAlmoxarifadoDest.Location = new System.Drawing.Point(69, 23);
            this.txtTAlmoxarifadoDest.Margin = new System.Windows.Forms.Padding(4);
            this.txtTAlmoxarifadoDest.Name = "txtTAlmoxarifadoDest";
            this.txtTAlmoxarifadoDest.Size = new System.Drawing.Size(63, 30);
            this.txtTAlmoxarifadoDest.TabIndex = 4;
            this.txtTAlmoxarifadoDest.Leave += new System.EventHandler(this.txtTAlmoxarifadoDest_Leave);
            // 
            // lblTProduto
            // 
            this.lblTProduto.Enabled = false;
            this.lblTProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblTProduto.Location = new System.Drawing.Point(237, 28);
            this.lblTProduto.Margin = new System.Windows.Forms.Padding(4);
            this.lblTProduto.Name = "lblTProduto";
            this.lblTProduto.Size = new System.Drawing.Size(508, 30);
            this.lblTProduto.TabIndex = 21;
            // 
            // btnTProduto
            // 
            this.btnTProduto.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnTProduto.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnTProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnTProduto.Location = new System.Drawing.Point(184, 28);
            this.btnTProduto.Margin = new System.Windows.Forms.Padding(4);
            this.btnTProduto.Name = "btnTProduto";
            this.btnTProduto.Size = new System.Drawing.Size(45, 32);
            this.btnTProduto.TabIndex = 8;
            this.btnTProduto.Text = "...";
            this.btnTProduto.UseVisualStyleBackColor = true;
            this.btnTProduto.Click += new System.EventHandler(this.btnTProduto_Click);
            // 
            // label14
            // 
            this.label14.AutoSize = true;
            this.label14.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label14.Location = new System.Drawing.Point(9, 32);
            this.label14.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label14.Name = "label14";
            this.label14.Size = new System.Drawing.Size(80, 25);
            this.label14.TabIndex = 19;
            this.label14.Text = "Produto";
            // 
            // txtTProduto
            // 
            this.txtTProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtTProduto.Location = new System.Drawing.Point(96, 28);
            this.txtTProduto.Margin = new System.Windows.Forms.Padding(4);
            this.txtTProduto.Name = "txtTProduto";
            this.txtTProduto.Size = new System.Drawing.Size(88, 30);
            this.txtTProduto.TabIndex = 0;
            this.txtTProduto.Leave += new System.EventHandler(this.txtTProduto_Leave);
            // 
            // groupBox3
            // 
            this.groupBox3.Controls.Add(this.lblTLocalizacaoOri);
            this.groupBox3.Controls.Add(this.label16);
            this.groupBox3.Controls.Add(this.btnTLocalizacaoOri);
            this.groupBox3.Controls.Add(this.txtTLocalizacaoOri);
            this.groupBox3.Controls.Add(this.lblTAlmoxarifadoOri);
            this.groupBox3.Controls.Add(this.label15);
            this.groupBox3.Controls.Add(this.btnTAlmoxarifadoOri);
            this.groupBox3.Controls.Add(this.txtTAlmoxarifadoOri);
            this.groupBox3.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.groupBox3.Location = new System.Drawing.Point(15, 60);
            this.groupBox3.Margin = new System.Windows.Forms.Padding(4);
            this.groupBox3.Name = "groupBox3";
            this.groupBox3.Padding = new System.Windows.Forms.Padding(4);
            this.groupBox3.Size = new System.Drawing.Size(451, 107);
            this.groupBox3.TabIndex = 3;
            this.groupBox3.TabStop = false;
            this.groupBox3.Text = "Origem";
            // 
            // lblTLocalizacaoOri
            // 
            this.lblTLocalizacaoOri.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblTLocalizacaoOri.Enabled = false;
            this.lblTLocalizacaoOri.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblTLocalizacaoOri.Location = new System.Drawing.Point(187, 63);
            this.lblTLocalizacaoOri.Margin = new System.Windows.Forms.Padding(4);
            this.lblTLocalizacaoOri.Name = "lblTLocalizacaoOri";
            this.lblTLocalizacaoOri.Size = new System.Drawing.Size(255, 30);
            this.lblTLocalizacaoOri.TabIndex = 23;
            // 
            // label16
            // 
            this.label16.AutoSize = true;
            this.label16.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label16.Location = new System.Drawing.Point(8, 66);
            this.label16.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label16.Name = "label16";
            this.label16.Size = new System.Drawing.Size(44, 25);
            this.label16.TabIndex = 21;
            this.label16.Text = "Loc";
            // 
            // btnTLocalizacaoOri
            // 
            this.btnTLocalizacaoOri.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnTLocalizacaoOri.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnTLocalizacaoOri.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnTLocalizacaoOri.Location = new System.Drawing.Point(132, 63);
            this.btnTLocalizacaoOri.Margin = new System.Windows.Forms.Padding(4);
            this.btnTLocalizacaoOri.Name = "btnTLocalizacaoOri";
            this.btnTLocalizacaoOri.Size = new System.Drawing.Size(45, 32);
            this.btnTLocalizacaoOri.TabIndex = 10;
            this.btnTLocalizacaoOri.Text = "...";
            this.btnTLocalizacaoOri.UseVisualStyleBackColor = true;
            this.btnTLocalizacaoOri.Click += new System.EventHandler(this.btnTLocalizacaoOri_Click);
            // 
            // txtTLocalizacaoOri
            // 
            this.txtTLocalizacaoOri.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtTLocalizacaoOri.Location = new System.Drawing.Point(69, 63);
            this.txtTLocalizacaoOri.Margin = new System.Windows.Forms.Padding(4);
            this.txtTLocalizacaoOri.Name = "txtTLocalizacaoOri";
            this.txtTLocalizacaoOri.Size = new System.Drawing.Size(63, 30);
            this.txtTLocalizacaoOri.TabIndex = 3;
            this.txtTLocalizacaoOri.Enter += new System.EventHandler(this.txtTLocalizacaoOri_Enter);
            this.txtTLocalizacaoOri.Leave += new System.EventHandler(this.txtTLocalizacaoOri_Leave);
            // 
            // lblTAlmoxarifadoOri
            // 
            this.lblTAlmoxarifadoOri.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblTAlmoxarifadoOri.Enabled = false;
            this.lblTAlmoxarifadoOri.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblTAlmoxarifadoOri.Location = new System.Drawing.Point(187, 23);
            this.lblTAlmoxarifadoOri.Margin = new System.Windows.Forms.Padding(4);
            this.lblTAlmoxarifadoOri.Name = "lblTAlmoxarifadoOri";
            this.lblTAlmoxarifadoOri.Size = new System.Drawing.Size(255, 30);
            this.lblTAlmoxarifadoOri.TabIndex = 19;
            // 
            // label15
            // 
            this.label15.AutoSize = true;
            this.label15.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label15.Location = new System.Drawing.Point(8, 27);
            this.label15.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label15.Name = "label15";
            this.label15.Size = new System.Drawing.Size(52, 25);
            this.label15.TabIndex = 15;
            this.label15.Text = "Amx";
            // 
            // btnTAlmoxarifadoOri
            // 
            this.btnTAlmoxarifadoOri.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnTAlmoxarifadoOri.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnTAlmoxarifadoOri.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnTAlmoxarifadoOri.Location = new System.Drawing.Point(132, 23);
            this.btnTAlmoxarifadoOri.Margin = new System.Windows.Forms.Padding(4);
            this.btnTAlmoxarifadoOri.Name = "btnTAlmoxarifadoOri";
            this.btnTAlmoxarifadoOri.Size = new System.Drawing.Size(45, 32);
            this.btnTAlmoxarifadoOri.TabIndex = 9;
            this.btnTAlmoxarifadoOri.Text = "...";
            this.btnTAlmoxarifadoOri.UseVisualStyleBackColor = true;
            this.btnTAlmoxarifadoOri.Click += new System.EventHandler(this.btnTAlmoxarifadoOri_Click);
            // 
            // txtTAlmoxarifadoOri
            // 
            this.txtTAlmoxarifadoOri.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtTAlmoxarifadoOri.Location = new System.Drawing.Point(69, 23);
            this.txtTAlmoxarifadoOri.Margin = new System.Windows.Forms.Padding(4);
            this.txtTAlmoxarifadoOri.Name = "txtTAlmoxarifadoOri";
            this.txtTAlmoxarifadoOri.Size = new System.Drawing.Size(63, 30);
            this.txtTAlmoxarifadoOri.TabIndex = 2;
            this.txtTAlmoxarifadoOri.Leave += new System.EventHandler(this.txtTAlmoxarifadoOri_Leave);
            // 
            // panel11
            // 
            this.panel11.Controls.Add(this.btnEFiltrar);
            this.panel11.Controls.Add(this.lblELocalizacao);
            this.panel11.Controls.Add(this.btnELocalizacao);
            this.panel11.Controls.Add(this.label13);
            this.panel11.Controls.Add(this.txtELocalizacao);
            this.panel11.Controls.Add(this.lblEAlmoxarifado);
            this.panel11.Controls.Add(this.btnEAlmoxarifado);
            this.panel11.Controls.Add(this.label12);
            this.panel11.Controls.Add(this.txtEAlmoxarifado);
            this.panel11.Controls.Add(this.lblEProduto);
            this.panel11.Controls.Add(this.btnEProduto);
            this.panel11.Controls.Add(this.label11);
            this.panel11.Controls.Add(this.txtEProduto);
            this.panel11.Dock = System.Windows.Forms.DockStyle.Top;
            this.panel11.Location = new System.Drawing.Point(4, 4);
            this.panel11.Margin = new System.Windows.Forms.Padding(4);
            this.panel11.Name = "panel11";
            this.panel11.Size = new System.Drawing.Size(1525, 87);
            this.panel11.TabIndex = 0;
            // 
            // btnEFiltrar
            // 
            this.btnEFiltrar.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.btnEFiltrar.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnEFiltrar.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnEFiltrar.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnEFiltrar.Location = new System.Drawing.Point(977, 44);
            this.btnEFiltrar.Margin = new System.Windows.Forms.Padding(4);
            this.btnEFiltrar.Name = "btnEFiltrar";
            this.btnEFiltrar.Size = new System.Drawing.Size(147, 32);
            this.btnEFiltrar.TabIndex = 3;
            this.btnEFiltrar.Text = "Filtrar";
            this.btnEFiltrar.UseVisualStyleBackColor = true;
            this.btnEFiltrar.Click += new System.EventHandler(this.btnEFiltrar_Click);
            // 
            // lblELocalizacao
            // 
            this.lblELocalizacao.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblELocalizacao.Enabled = false;
            this.lblELocalizacao.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblELocalizacao.Location = new System.Drawing.Point(808, 5);
            this.lblELocalizacao.Margin = new System.Windows.Forms.Padding(4);
            this.lblELocalizacao.Name = "lblELocalizacao";
            this.lblELocalizacao.Size = new System.Drawing.Size(314, 30);
            this.lblELocalizacao.TabIndex = 20;
            // 
            // btnELocalizacao
            // 
            this.btnELocalizacao.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnELocalizacao.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnELocalizacao.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnELocalizacao.Location = new System.Drawing.Point(755, 5);
            this.btnELocalizacao.Margin = new System.Windows.Forms.Padding(4);
            this.btnELocalizacao.Name = "btnELocalizacao";
            this.btnELocalizacao.Size = new System.Drawing.Size(45, 32);
            this.btnELocalizacao.TabIndex = 5;
            this.btnELocalizacao.Text = "...";
            this.btnELocalizacao.UseVisualStyleBackColor = true;
            this.btnELocalizacao.Click += new System.EventHandler(this.btnELocalizacao_Click);
            // 
            // label13
            // 
            this.label13.AutoSize = true;
            this.label13.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label13.Location = new System.Drawing.Point(527, 9);
            this.label13.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label13.Name = "label13";
            this.label13.Size = new System.Drawing.Size(116, 25);
            this.label13.TabIndex = 18;
            this.label13.Text = "Localização";
            // 
            // txtELocalizacao
            // 
            this.txtELocalizacao.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtELocalizacao.Location = new System.Drawing.Point(667, 5);
            this.txtELocalizacao.Margin = new System.Windows.Forms.Padding(4);
            this.txtELocalizacao.Name = "txtELocalizacao";
            this.txtELocalizacao.Size = new System.Drawing.Size(88, 30);
            this.txtELocalizacao.TabIndex = 1;
            this.txtELocalizacao.Enter += new System.EventHandler(this.txtELocalizacao_Enter);
            this.txtELocalizacao.Leave += new System.EventHandler(this.txtELocalizacao_Leave);
            // 
            // lblEAlmoxarifado
            // 
            this.lblEAlmoxarifado.Enabled = false;
            this.lblEAlmoxarifado.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblEAlmoxarifado.Location = new System.Drawing.Point(295, 5);
            this.lblEAlmoxarifado.Margin = new System.Windows.Forms.Padding(4);
            this.lblEAlmoxarifado.Name = "lblEAlmoxarifado";
            this.lblEAlmoxarifado.Size = new System.Drawing.Size(223, 30);
            this.lblEAlmoxarifado.TabIndex = 1;
            // 
            // btnEAlmoxarifado
            // 
            this.btnEAlmoxarifado.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnEAlmoxarifado.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnEAlmoxarifado.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnEAlmoxarifado.Location = new System.Drawing.Point(241, 5);
            this.btnEAlmoxarifado.Margin = new System.Windows.Forms.Padding(4);
            this.btnEAlmoxarifado.Name = "btnEAlmoxarifado";
            this.btnEAlmoxarifado.Size = new System.Drawing.Size(45, 32);
            this.btnEAlmoxarifado.TabIndex = 4;
            this.btnEAlmoxarifado.Text = "...";
            this.btnEAlmoxarifado.UseVisualStyleBackColor = true;
            this.btnEAlmoxarifado.Click += new System.EventHandler(this.btnEAlmoxarifado_Click);
            // 
            // label12
            // 
            this.label12.AutoSize = true;
            this.label12.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label12.Location = new System.Drawing.Point(13, 9);
            this.label12.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label12.Name = "label12";
            this.label12.Size = new System.Drawing.Size(126, 25);
            this.label12.TabIndex = 14;
            this.label12.Text = "Almoxarifado";
            // 
            // txtEAlmoxarifado
            // 
            this.txtEAlmoxarifado.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtEAlmoxarifado.Location = new System.Drawing.Point(153, 5);
            this.txtEAlmoxarifado.Margin = new System.Windows.Forms.Padding(4);
            this.txtEAlmoxarifado.Name = "txtEAlmoxarifado";
            this.txtEAlmoxarifado.Size = new System.Drawing.Size(88, 30);
            this.txtEAlmoxarifado.TabIndex = 0;
            this.txtEAlmoxarifado.Leave += new System.EventHandler(this.txtEAlmoxarifado_Leave);
            // 
            // lblEProduto
            // 
            this.lblEProduto.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblEProduto.Enabled = false;
            this.lblEProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblEProduto.Location = new System.Drawing.Point(295, 44);
            this.lblEProduto.Margin = new System.Windows.Forms.Padding(4);
            this.lblEProduto.Name = "lblEProduto";
            this.lblEProduto.Size = new System.Drawing.Size(673, 30);
            this.lblEProduto.TabIndex = 12;
            // 
            // btnEProduto
            // 
            this.btnEProduto.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnEProduto.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnEProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnEProduto.Location = new System.Drawing.Point(241, 44);
            this.btnEProduto.Margin = new System.Windows.Forms.Padding(4);
            this.btnEProduto.Name = "btnEProduto";
            this.btnEProduto.Size = new System.Drawing.Size(45, 32);
            this.btnEProduto.TabIndex = 6;
            this.btnEProduto.Text = "...";
            this.btnEProduto.UseVisualStyleBackColor = true;
            this.btnEProduto.Click += new System.EventHandler(this.btnEProduto_Click);
            // 
            // label11
            // 
            this.label11.AutoSize = true;
            this.label11.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label11.Location = new System.Drawing.Point(13, 48);
            this.label11.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label11.Name = "label11";
            this.label11.Size = new System.Drawing.Size(80, 25);
            this.label11.TabIndex = 10;
            this.label11.Text = "Produto";
            // 
            // txtEProduto
            // 
            this.txtEProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtEProduto.Location = new System.Drawing.Point(153, 44);
            this.txtEProduto.Margin = new System.Windows.Forms.Padding(4);
            this.txtEProduto.Name = "txtEProduto";
            this.txtEProduto.Size = new System.Drawing.Size(88, 30);
            this.txtEProduto.TabIndex = 2;
            this.txtEProduto.Leave += new System.EventHandler(this.txtEProduto_Leave);
            // 
            // tpKardex
            // 
            this.tpKardex.Controls.Add(this.gKardex);
            this.tpKardex.Controls.Add(this.panel12);
            this.tpKardex.Location = new System.Drawing.Point(4, 25);
            this.tpKardex.Margin = new System.Windows.Forms.Padding(4);
            this.tpKardex.Name = "tpKardex";
            this.tpKardex.Padding = new System.Windows.Forms.Padding(4);
            this.tpKardex.Size = new System.Drawing.Size(1533, 720);
            this.tpKardex.TabIndex = 1;
            this.tpKardex.Text = "Kardex";
            this.tpKardex.UseVisualStyleBackColor = true;
            // 
            // gKardex
            // 
            this.gKardex.AllowUserToAddRows = false;
            dataGridViewCellStyle17.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle17.BackColor = System.Drawing.SystemColors.Control;
            dataGridViewCellStyle17.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle17.ForeColor = System.Drawing.SystemColors.WindowText;
            dataGridViewCellStyle17.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle17.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle17.WrapMode = System.Windows.Forms.DataGridViewTriState.True;
            this.gKardex.ColumnHeadersDefaultCellStyle = dataGridViewCellStyle17;
            this.gKardex.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            dataGridViewCellStyle18.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle18.BackColor = System.Drawing.SystemColors.Window;
            dataGridViewCellStyle18.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle18.ForeColor = System.Drawing.SystemColors.ControlText;
            dataGridViewCellStyle18.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle18.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle18.WrapMode = System.Windows.Forms.DataGridViewTriState.False;
            this.gKardex.DefaultCellStyle = dataGridViewCellStyle18;
            this.gKardex.Dock = System.Windows.Forms.DockStyle.Fill;
            this.gKardex.Location = new System.Drawing.Point(4, 143);
            this.gKardex.Margin = new System.Windows.Forms.Padding(4);
            this.gKardex.MultiSelect = false;
            this.gKardex.Name = "gKardex";
            this.gKardex.ReadOnly = true;
            this.gKardex.SelectionMode = System.Windows.Forms.DataGridViewSelectionMode.FullRowSelect;
            this.gKardex.Size = new System.Drawing.Size(1525, 573);
            this.gKardex.TabIndex = 3;
            // 
            // panel12
            // 
            this.panel12.Controls.Add(this.txtKDocumento);
            this.panel12.Controls.Add(this.label27);
            this.panel12.Controls.Add(this.dtKFim);
            this.panel12.Controls.Add(this.label26);
            this.panel12.Controls.Add(this.dtKIni);
            this.panel12.Controls.Add(this.label25);
            this.panel12.Controls.Add(this.txtKFiltrar);
            this.panel12.Controls.Add(this.lblKLocalizacao);
            this.panel12.Controls.Add(this.btnKLocalizacao);
            this.panel12.Controls.Add(this.label22);
            this.panel12.Controls.Add(this.txtKLocalizacao);
            this.panel12.Controls.Add(this.lblKAlmoxarifado);
            this.panel12.Controls.Add(this.btnKAlmoxarifado);
            this.panel12.Controls.Add(this.label23);
            this.panel12.Controls.Add(this.txtKAlmoxarifado);
            this.panel12.Controls.Add(this.lblKProduto);
            this.panel12.Controls.Add(this.btnKProduto);
            this.panel12.Controls.Add(this.label24);
            this.panel12.Controls.Add(this.txtKProduto);
            this.panel12.Dock = System.Windows.Forms.DockStyle.Top;
            this.panel12.Location = new System.Drawing.Point(4, 4);
            this.panel12.Margin = new System.Windows.Forms.Padding(4);
            this.panel12.Name = "panel12";
            this.panel12.Size = new System.Drawing.Size(1525, 139);
            this.panel12.TabIndex = 1;
            // 
            // txtKDocumento
            // 
            this.txtKDocumento.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtKDocumento.Location = new System.Drawing.Point(685, 11);
            this.txtKDocumento.Margin = new System.Windows.Forms.Padding(4);
            this.txtKDocumento.Name = "txtKDocumento";
            this.txtKDocumento.Size = new System.Drawing.Size(345, 30);
            this.txtKDocumento.TabIndex = 2;
            // 
            // label27
            // 
            this.label27.AutoSize = true;
            this.label27.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label27.Location = new System.Drawing.Point(565, 15);
            this.label27.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label27.Name = "label27";
            this.label27.Size = new System.Drawing.Size(112, 25);
            this.label27.TabIndex = 25;
            this.label27.Text = "Documento";
            // 
            // dtKFim
            // 
            this.dtKFim.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.dtKFim.Format = System.Windows.Forms.DateTimePickerFormat.Short;
            this.dtKFim.Location = new System.Drawing.Point(388, 14);
            this.dtKFim.Margin = new System.Windows.Forms.Padding(4);
            this.dtKFim.Name = "dtKFim";
            this.dtKFim.Size = new System.Drawing.Size(164, 30);
            this.dtKFim.TabIndex = 1;
            // 
            // label26
            // 
            this.label26.AutoSize = true;
            this.label26.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label26.Location = new System.Drawing.Point(329, 20);
            this.label26.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label26.Name = "label26";
            this.label26.Size = new System.Drawing.Size(42, 25);
            this.label26.TabIndex = 23;
            this.label26.Text = "Até";
            // 
            // dtKIni
            // 
            this.dtKIni.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.dtKIni.Format = System.Windows.Forms.DateTimePickerFormat.Short;
            this.dtKIni.Location = new System.Drawing.Point(152, 14);
            this.dtKIni.Margin = new System.Windows.Forms.Padding(4);
            this.dtKIni.Name = "dtKIni";
            this.dtKIni.Size = new System.Drawing.Size(164, 30);
            this.dtKIni.TabIndex = 0;
            // 
            // label25
            // 
            this.label25.AutoSize = true;
            this.label25.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label25.Location = new System.Drawing.Point(12, 17);
            this.label25.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label25.Name = "label25";
            this.label25.Size = new System.Drawing.Size(79, 25);
            this.label25.TabIndex = 21;
            this.label25.Text = "Período";
            // 
            // txtKFiltrar
            // 
            this.txtKFiltrar.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.txtKFiltrar.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.txtKFiltrar.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.txtKFiltrar.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtKFiltrar.Location = new System.Drawing.Point(976, 94);
            this.txtKFiltrar.Margin = new System.Windows.Forms.Padding(4);
            this.txtKFiltrar.Name = "txtKFiltrar";
            this.txtKFiltrar.Size = new System.Drawing.Size(147, 32);
            this.txtKFiltrar.TabIndex = 6;
            this.txtKFiltrar.Text = "Filtrar";
            this.txtKFiltrar.UseVisualStyleBackColor = true;
            this.txtKFiltrar.Click += new System.EventHandler(this.txtKFiltrar_Click);
            // 
            // lblKLocalizacao
            // 
            this.lblKLocalizacao.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblKLocalizacao.Enabled = false;
            this.lblKLocalizacao.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblKLocalizacao.Location = new System.Drawing.Point(807, 54);
            this.lblKLocalizacao.Margin = new System.Windows.Forms.Padding(4);
            this.lblKLocalizacao.Name = "lblKLocalizacao";
            this.lblKLocalizacao.Size = new System.Drawing.Size(314, 30);
            this.lblKLocalizacao.TabIndex = 20;
            // 
            // btnKLocalizacao
            // 
            this.btnKLocalizacao.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnKLocalizacao.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnKLocalizacao.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnKLocalizacao.Location = new System.Drawing.Point(753, 54);
            this.btnKLocalizacao.Margin = new System.Windows.Forms.Padding(4);
            this.btnKLocalizacao.Name = "btnKLocalizacao";
            this.btnKLocalizacao.Size = new System.Drawing.Size(45, 32);
            this.btnKLocalizacao.TabIndex = 8;
            this.btnKLocalizacao.Text = "...";
            this.btnKLocalizacao.UseVisualStyleBackColor = true;
            this.btnKLocalizacao.Click += new System.EventHandler(this.btnKLocalizacao_Click);
            // 
            // label22
            // 
            this.label22.AutoSize = true;
            this.label22.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label22.Location = new System.Drawing.Point(525, 58);
            this.label22.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label22.Name = "label22";
            this.label22.Size = new System.Drawing.Size(116, 25);
            this.label22.TabIndex = 18;
            this.label22.Text = "Localização";
            // 
            // txtKLocalizacao
            // 
            this.txtKLocalizacao.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtKLocalizacao.Location = new System.Drawing.Point(665, 54);
            this.txtKLocalizacao.Margin = new System.Windows.Forms.Padding(4);
            this.txtKLocalizacao.Name = "txtKLocalizacao";
            this.txtKLocalizacao.Size = new System.Drawing.Size(88, 30);
            this.txtKLocalizacao.TabIndex = 4;
            this.txtKLocalizacao.Enter += new System.EventHandler(this.txtKLocalizacao_Enter);
            this.txtKLocalizacao.Leave += new System.EventHandler(this.txtKLocalizacao_Leave);
            // 
            // lblKAlmoxarifado
            // 
            this.lblKAlmoxarifado.Enabled = false;
            this.lblKAlmoxarifado.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblKAlmoxarifado.Location = new System.Drawing.Point(293, 54);
            this.lblKAlmoxarifado.Margin = new System.Windows.Forms.Padding(4);
            this.lblKAlmoxarifado.Name = "lblKAlmoxarifado";
            this.lblKAlmoxarifado.Size = new System.Drawing.Size(223, 30);
            this.lblKAlmoxarifado.TabIndex = 1;
            // 
            // btnKAlmoxarifado
            // 
            this.btnKAlmoxarifado.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnKAlmoxarifado.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnKAlmoxarifado.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnKAlmoxarifado.Location = new System.Drawing.Point(240, 54);
            this.btnKAlmoxarifado.Margin = new System.Windows.Forms.Padding(4);
            this.btnKAlmoxarifado.Name = "btnKAlmoxarifado";
            this.btnKAlmoxarifado.Size = new System.Drawing.Size(45, 32);
            this.btnKAlmoxarifado.TabIndex = 7;
            this.btnKAlmoxarifado.Text = "...";
            this.btnKAlmoxarifado.UseVisualStyleBackColor = true;
            this.btnKAlmoxarifado.Click += new System.EventHandler(this.btnKAlmoxarifado_Click);
            // 
            // label23
            // 
            this.label23.AutoSize = true;
            this.label23.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label23.Location = new System.Drawing.Point(12, 58);
            this.label23.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label23.Name = "label23";
            this.label23.Size = new System.Drawing.Size(126, 25);
            this.label23.TabIndex = 14;
            this.label23.Text = "Almoxarifado";
            // 
            // txtKAlmoxarifado
            // 
            this.txtKAlmoxarifado.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtKAlmoxarifado.Location = new System.Drawing.Point(152, 54);
            this.txtKAlmoxarifado.Margin = new System.Windows.Forms.Padding(4);
            this.txtKAlmoxarifado.Name = "txtKAlmoxarifado";
            this.txtKAlmoxarifado.Size = new System.Drawing.Size(88, 30);
            this.txtKAlmoxarifado.TabIndex = 3;
            this.txtKAlmoxarifado.Leave += new System.EventHandler(this.txtKAlmoxarifado_Leave);
            // 
            // lblKProduto
            // 
            this.lblKProduto.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblKProduto.Enabled = false;
            this.lblKProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblKProduto.Location = new System.Drawing.Point(293, 94);
            this.lblKProduto.Margin = new System.Windows.Forms.Padding(4);
            this.lblKProduto.Name = "lblKProduto";
            this.lblKProduto.Size = new System.Drawing.Size(673, 30);
            this.lblKProduto.TabIndex = 12;
            // 
            // btnKProduto
            // 
            this.btnKProduto.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnKProduto.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnKProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnKProduto.Location = new System.Drawing.Point(240, 94);
            this.btnKProduto.Margin = new System.Windows.Forms.Padding(4);
            this.btnKProduto.Name = "btnKProduto";
            this.btnKProduto.Size = new System.Drawing.Size(45, 32);
            this.btnKProduto.TabIndex = 9;
            this.btnKProduto.Text = "...";
            this.btnKProduto.UseVisualStyleBackColor = true;
            this.btnKProduto.Click += new System.EventHandler(this.btnKProduto_Click);
            // 
            // label24
            // 
            this.label24.AutoSize = true;
            this.label24.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label24.Location = new System.Drawing.Point(12, 97);
            this.label24.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label24.Name = "label24";
            this.label24.Size = new System.Drawing.Size(80, 25);
            this.label24.TabIndex = 10;
            this.label24.Text = "Produto";
            // 
            // txtKProduto
            // 
            this.txtKProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtKProduto.Location = new System.Drawing.Point(152, 94);
            this.txtKProduto.Margin = new System.Windows.Forms.Padding(4);
            this.txtKProduto.Name = "txtKProduto";
            this.txtKProduto.Size = new System.Drawing.Size(88, 30);
            this.txtKProduto.TabIndex = 5;
            this.txtKProduto.Leave += new System.EventHandler(this.txtKProduto_Leave);
            // 
            // tpMovimentoEstoque
            // 
            this.tpMovimentoEstoque.Controls.Add(this.gMovimentos);
            this.tpMovimentoEstoque.Controls.Add(this.panel14);
            this.tpMovimentoEstoque.Location = new System.Drawing.Point(4, 25);
            this.tpMovimentoEstoque.Margin = new System.Windows.Forms.Padding(4);
            this.tpMovimentoEstoque.Name = "tpMovimentoEstoque";
            this.tpMovimentoEstoque.Padding = new System.Windows.Forms.Padding(4);
            this.tpMovimentoEstoque.Size = new System.Drawing.Size(1533, 720);
            this.tpMovimentoEstoque.TabIndex = 2;
            this.tpMovimentoEstoque.Text = "Movimento de Estoque";
            this.tpMovimentoEstoque.UseVisualStyleBackColor = true;
            // 
            // gMovimentos
            // 
            this.gMovimentos.AllowUserToAddRows = false;
            dataGridViewCellStyle19.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle19.BackColor = System.Drawing.SystemColors.Control;
            dataGridViewCellStyle19.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle19.ForeColor = System.Drawing.SystemColors.WindowText;
            dataGridViewCellStyle19.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle19.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle19.WrapMode = System.Windows.Forms.DataGridViewTriState.True;
            this.gMovimentos.ColumnHeadersDefaultCellStyle = dataGridViewCellStyle19;
            this.gMovimentos.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            dataGridViewCellStyle20.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle20.BackColor = System.Drawing.SystemColors.Window;
            dataGridViewCellStyle20.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle20.ForeColor = System.Drawing.SystemColors.ControlText;
            dataGridViewCellStyle20.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle20.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle20.WrapMode = System.Windows.Forms.DataGridViewTriState.False;
            this.gMovimentos.DefaultCellStyle = dataGridViewCellStyle20;
            this.gMovimentos.Dock = System.Windows.Forms.DockStyle.Fill;
            this.gMovimentos.Location = new System.Drawing.Point(4, 143);
            this.gMovimentos.Margin = new System.Windows.Forms.Padding(4);
            this.gMovimentos.MultiSelect = false;
            this.gMovimentos.Name = "gMovimentos";
            this.gMovimentos.ReadOnly = true;
            this.gMovimentos.SelectionMode = System.Windows.Forms.DataGridViewSelectionMode.FullRowSelect;
            this.gMovimentos.Size = new System.Drawing.Size(1525, 573);
            this.gMovimentos.TabIndex = 4;
            // 
            // panel14
            // 
            this.panel14.Controls.Add(this.cmbMMovimentacao);
            this.panel14.Controls.Add(this.label32);
            this.panel14.Controls.Add(this.dtMFim);
            this.panel14.Controls.Add(this.label33);
            this.panel14.Controls.Add(this.dtMIni);
            this.panel14.Controls.Add(this.label34);
            this.panel14.Controls.Add(this.btnMFiltrar);
            this.panel14.Controls.Add(this.lblMLocalizacao);
            this.panel14.Controls.Add(this.btnMLocalizacao);
            this.panel14.Controls.Add(this.label35);
            this.panel14.Controls.Add(this.txtMLocalizacao);
            this.panel14.Controls.Add(this.lblMAlmoxarifado);
            this.panel14.Controls.Add(this.btnMAlmoxarifado);
            this.panel14.Controls.Add(this.label36);
            this.panel14.Controls.Add(this.txtMAlmoxarifado);
            this.panel14.Controls.Add(this.lblMProduto);
            this.panel14.Controls.Add(this.btnMProduto);
            this.panel14.Controls.Add(this.label37);
            this.panel14.Controls.Add(this.txtMProduto);
            this.panel14.Dock = System.Windows.Forms.DockStyle.Top;
            this.panel14.Location = new System.Drawing.Point(4, 4);
            this.panel14.Margin = new System.Windows.Forms.Padding(4);
            this.panel14.Name = "panel14";
            this.panel14.Size = new System.Drawing.Size(1525, 139);
            this.panel14.TabIndex = 2;
            // 
            // cmbMMovimentacao
            // 
            this.cmbMMovimentacao.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.cmbMMovimentacao.FormattingEnabled = true;
            this.cmbMMovimentacao.Items.AddRange(new object[] {
            "TODOS",
            "ENTRADA",
            "SAÍDA"});
            this.cmbMMovimentacao.Location = new System.Drawing.Point(741, 14);
            this.cmbMMovimentacao.Margin = new System.Windows.Forms.Padding(4);
            this.cmbMMovimentacao.Name = "cmbMMovimentacao";
            this.cmbMMovimentacao.Size = new System.Drawing.Size(288, 33);
            this.cmbMMovimentacao.TabIndex = 2;
            this.cmbMMovimentacao.Text = "TODOS";
            // 
            // label32
            // 
            this.label32.AutoSize = true;
            this.label32.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label32.Location = new System.Drawing.Point(584, 17);
            this.label32.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label32.Name = "label32";
            this.label32.Size = new System.Drawing.Size(140, 25);
            this.label32.TabIndex = 24;
            this.label32.Text = "Movimentação";
            // 
            // dtMFim
            // 
            this.dtMFim.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.dtMFim.Format = System.Windows.Forms.DateTimePickerFormat.Short;
            this.dtMFim.Location = new System.Drawing.Point(388, 14);
            this.dtMFim.Margin = new System.Windows.Forms.Padding(4);
            this.dtMFim.Name = "dtMFim";
            this.dtMFim.Size = new System.Drawing.Size(164, 30);
            this.dtMFim.TabIndex = 1;
            // 
            // label33
            // 
            this.label33.AutoSize = true;
            this.label33.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label33.Location = new System.Drawing.Point(329, 20);
            this.label33.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label33.Name = "label33";
            this.label33.Size = new System.Drawing.Size(42, 25);
            this.label33.TabIndex = 23;
            this.label33.Text = "Até";
            // 
            // dtMIni
            // 
            this.dtMIni.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.dtMIni.Format = System.Windows.Forms.DateTimePickerFormat.Short;
            this.dtMIni.Location = new System.Drawing.Point(152, 14);
            this.dtMIni.Margin = new System.Windows.Forms.Padding(4);
            this.dtMIni.Name = "dtMIni";
            this.dtMIni.Size = new System.Drawing.Size(164, 30);
            this.dtMIni.TabIndex = 0;
            // 
            // label34
            // 
            this.label34.AutoSize = true;
            this.label34.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label34.Location = new System.Drawing.Point(12, 17);
            this.label34.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label34.Name = "label34";
            this.label34.Size = new System.Drawing.Size(79, 25);
            this.label34.TabIndex = 21;
            this.label34.Text = "Período";
            // 
            // btnMFiltrar
            // 
            this.btnMFiltrar.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.btnMFiltrar.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnMFiltrar.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnMFiltrar.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnMFiltrar.Location = new System.Drawing.Point(976, 94);
            this.btnMFiltrar.Margin = new System.Windows.Forms.Padding(4);
            this.btnMFiltrar.Name = "btnMFiltrar";
            this.btnMFiltrar.Size = new System.Drawing.Size(147, 32);
            this.btnMFiltrar.TabIndex = 6;
            this.btnMFiltrar.Text = "Filtrar";
            this.btnMFiltrar.UseVisualStyleBackColor = true;
            this.btnMFiltrar.Click += new System.EventHandler(this.btnMFiltrar_Click);
            // 
            // lblMLocalizacao
            // 
            this.lblMLocalizacao.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblMLocalizacao.Enabled = false;
            this.lblMLocalizacao.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblMLocalizacao.Location = new System.Drawing.Point(807, 54);
            this.lblMLocalizacao.Margin = new System.Windows.Forms.Padding(4);
            this.lblMLocalizacao.Name = "lblMLocalizacao";
            this.lblMLocalizacao.Size = new System.Drawing.Size(314, 30);
            this.lblMLocalizacao.TabIndex = 20;
            // 
            // btnMLocalizacao
            // 
            this.btnMLocalizacao.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnMLocalizacao.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnMLocalizacao.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnMLocalizacao.Location = new System.Drawing.Point(753, 54);
            this.btnMLocalizacao.Margin = new System.Windows.Forms.Padding(4);
            this.btnMLocalizacao.Name = "btnMLocalizacao";
            this.btnMLocalizacao.Size = new System.Drawing.Size(45, 32);
            this.btnMLocalizacao.TabIndex = 8;
            this.btnMLocalizacao.Text = "...";
            this.btnMLocalizacao.UseVisualStyleBackColor = true;
            this.btnMLocalizacao.Click += new System.EventHandler(this.btnMLocalizacao_Click);
            // 
            // label35
            // 
            this.label35.AutoSize = true;
            this.label35.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label35.Location = new System.Drawing.Point(525, 58);
            this.label35.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label35.Name = "label35";
            this.label35.Size = new System.Drawing.Size(116, 25);
            this.label35.TabIndex = 18;
            this.label35.Text = "Localização";
            // 
            // txtMLocalizacao
            // 
            this.txtMLocalizacao.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtMLocalizacao.Location = new System.Drawing.Point(665, 54);
            this.txtMLocalizacao.Margin = new System.Windows.Forms.Padding(4);
            this.txtMLocalizacao.Name = "txtMLocalizacao";
            this.txtMLocalizacao.Size = new System.Drawing.Size(88, 30);
            this.txtMLocalizacao.TabIndex = 4;
            this.txtMLocalizacao.Enter += new System.EventHandler(this.txtMLocalizacao_Enter);
            this.txtMLocalizacao.Leave += new System.EventHandler(this.txtMLocalizacao_Leave);
            // 
            // lblMAlmoxarifado
            // 
            this.lblMAlmoxarifado.Enabled = false;
            this.lblMAlmoxarifado.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblMAlmoxarifado.Location = new System.Drawing.Point(293, 54);
            this.lblMAlmoxarifado.Margin = new System.Windows.Forms.Padding(4);
            this.lblMAlmoxarifado.Name = "lblMAlmoxarifado";
            this.lblMAlmoxarifado.Size = new System.Drawing.Size(223, 30);
            this.lblMAlmoxarifado.TabIndex = 1;
            // 
            // btnMAlmoxarifado
            // 
            this.btnMAlmoxarifado.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnMAlmoxarifado.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnMAlmoxarifado.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnMAlmoxarifado.Location = new System.Drawing.Point(240, 54);
            this.btnMAlmoxarifado.Margin = new System.Windows.Forms.Padding(4);
            this.btnMAlmoxarifado.Name = "btnMAlmoxarifado";
            this.btnMAlmoxarifado.Size = new System.Drawing.Size(45, 32);
            this.btnMAlmoxarifado.TabIndex = 7;
            this.btnMAlmoxarifado.Text = "...";
            this.btnMAlmoxarifado.UseVisualStyleBackColor = true;
            this.btnMAlmoxarifado.Click += new System.EventHandler(this.btnMAlmoxarifado_Click);
            // 
            // label36
            // 
            this.label36.AutoSize = true;
            this.label36.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label36.Location = new System.Drawing.Point(12, 58);
            this.label36.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label36.Name = "label36";
            this.label36.Size = new System.Drawing.Size(126, 25);
            this.label36.TabIndex = 14;
            this.label36.Text = "Almoxarifado";
            // 
            // txtMAlmoxarifado
            // 
            this.txtMAlmoxarifado.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtMAlmoxarifado.Location = new System.Drawing.Point(152, 54);
            this.txtMAlmoxarifado.Margin = new System.Windows.Forms.Padding(4);
            this.txtMAlmoxarifado.Name = "txtMAlmoxarifado";
            this.txtMAlmoxarifado.Size = new System.Drawing.Size(88, 30);
            this.txtMAlmoxarifado.TabIndex = 3;
            this.txtMAlmoxarifado.Leave += new System.EventHandler(this.txtMAlmoxarifado_Leave);
            // 
            // lblMProduto
            // 
            this.lblMProduto.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblMProduto.Enabled = false;
            this.lblMProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblMProduto.Location = new System.Drawing.Point(293, 94);
            this.lblMProduto.Margin = new System.Windows.Forms.Padding(4);
            this.lblMProduto.Name = "lblMProduto";
            this.lblMProduto.Size = new System.Drawing.Size(673, 30);
            this.lblMProduto.TabIndex = 12;
            // 
            // btnMProduto
            // 
            this.btnMProduto.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnMProduto.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnMProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnMProduto.Location = new System.Drawing.Point(240, 94);
            this.btnMProduto.Margin = new System.Windows.Forms.Padding(4);
            this.btnMProduto.Name = "btnMProduto";
            this.btnMProduto.Size = new System.Drawing.Size(45, 32);
            this.btnMProduto.TabIndex = 9;
            this.btnMProduto.Text = "...";
            this.btnMProduto.UseVisualStyleBackColor = true;
            this.btnMProduto.Click += new System.EventHandler(this.btnMProduto_Click);
            // 
            // label37
            // 
            this.label37.AutoSize = true;
            this.label37.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label37.Location = new System.Drawing.Point(12, 97);
            this.label37.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label37.Name = "label37";
            this.label37.Size = new System.Drawing.Size(80, 25);
            this.label37.TabIndex = 10;
            this.label37.Text = "Produto";
            // 
            // txtMProduto
            // 
            this.txtMProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtMProduto.Location = new System.Drawing.Point(152, 94);
            this.txtMProduto.Margin = new System.Windows.Forms.Padding(4);
            this.txtMProduto.Name = "txtMProduto";
            this.txtMProduto.Size = new System.Drawing.Size(88, 30);
            this.txtMProduto.TabIndex = 5;
            this.txtMProduto.Leave += new System.EventHandler(this.txtMProduto_Leave);
            // 
            // tabRessuprimento
            // 
            this.tabRessuprimento.Controls.Add(this.tabRessuprimentoDet);
            this.tabRessuprimento.Location = new System.Drawing.Point(4, 25);
            this.tabRessuprimento.Margin = new System.Windows.Forms.Padding(4);
            this.tabRessuprimento.Name = "tabRessuprimento";
            this.tabRessuprimento.Padding = new System.Windows.Forms.Padding(4);
            this.tabRessuprimento.Size = new System.Drawing.Size(1533, 720);
            this.tabRessuprimento.TabIndex = 3;
            this.tabRessuprimento.Text = "Ressuprimento";
            this.tabRessuprimento.UseVisualStyleBackColor = true;
            // 
            // tabRessuprimentoDet
            // 
            this.tabRessuprimentoDet.Controls.Add(this.tpRessuprimentoDet);
            this.tabRessuprimentoDet.Controls.Add(this.tpRessuprimentoTransf);
            this.tabRessuprimentoDet.Dock = System.Windows.Forms.DockStyle.Fill;
            this.tabRessuprimentoDet.Location = new System.Drawing.Point(4, 4);
            this.tabRessuprimentoDet.Margin = new System.Windows.Forms.Padding(4);
            this.tabRessuprimentoDet.Name = "tabRessuprimentoDet";
            this.tabRessuprimentoDet.SelectedIndex = 0;
            this.tabRessuprimentoDet.Size = new System.Drawing.Size(1525, 712);
            this.tabRessuprimentoDet.TabIndex = 14;
            this.tabRessuprimentoDet.Visible = false;
            // 
            // tpRessuprimentoDet
            // 
            this.tpRessuprimentoDet.Controls.Add(this.gRessuprimento);
            this.tpRessuprimentoDet.Controls.Add(this.splitter7);
            this.tpRessuprimentoDet.Controls.Add(this.panel17);
            this.tpRessuprimentoDet.Controls.Add(this.groupBox7);
            this.tpRessuprimentoDet.Location = new System.Drawing.Point(4, 25);
            this.tpRessuprimentoDet.Margin = new System.Windows.Forms.Padding(4);
            this.tpRessuprimentoDet.Name = "tpRessuprimentoDet";
            this.tpRessuprimentoDet.Padding = new System.Windows.Forms.Padding(4);
            this.tpRessuprimentoDet.Size = new System.Drawing.Size(1517, 683);
            this.tpRessuprimentoDet.TabIndex = 0;
            this.tpRessuprimentoDet.Text = "Itens de Ressuprimento";
            this.tpRessuprimentoDet.UseVisualStyleBackColor = true;
            // 
            // gRessuprimento
            // 
            this.gRessuprimento.AllowUserToAddRows = false;
            dataGridViewCellStyle21.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle21.BackColor = System.Drawing.SystemColors.Control;
            dataGridViewCellStyle21.Font = new System.Drawing.Font("Microsoft Sans Serif", 15.75F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle21.ForeColor = System.Drawing.SystemColors.WindowText;
            dataGridViewCellStyle21.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle21.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle21.WrapMode = System.Windows.Forms.DataGridViewTriState.True;
            this.gRessuprimento.ColumnHeadersDefaultCellStyle = dataGridViewCellStyle21;
            this.gRessuprimento.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            dataGridViewCellStyle22.Alignment = System.Windows.Forms.DataGridViewContentAlignment.MiddleLeft;
            dataGridViewCellStyle22.BackColor = System.Drawing.SystemColors.Window;
            dataGridViewCellStyle22.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            dataGridViewCellStyle22.ForeColor = System.Drawing.SystemColors.ControlText;
            dataGridViewCellStyle22.SelectionBackColor = System.Drawing.SystemColors.Highlight;
            dataGridViewCellStyle22.SelectionForeColor = System.Drawing.SystemColors.HighlightText;
            dataGridViewCellStyle22.WrapMode = System.Windows.Forms.DataGridViewTriState.False;
            this.gRessuprimento.DefaultCellStyle = dataGridViewCellStyle22;
            this.gRessuprimento.Dock = System.Windows.Forms.DockStyle.Fill;
            this.gRessuprimento.Location = new System.Drawing.Point(4, 58);
            this.gRessuprimento.Margin = new System.Windows.Forms.Padding(4);
            this.gRessuprimento.MultiSelect = false;
            this.gRessuprimento.Name = "gRessuprimento";
            this.gRessuprimento.ReadOnly = true;
            this.gRessuprimento.SelectionMode = System.Windows.Forms.DataGridViewSelectionMode.FullRowSelect;
            this.gRessuprimento.Size = new System.Drawing.Size(1509, 444);
            this.gRessuprimento.TabIndex = 11;
            this.gRessuprimento.SelectionChanged += new System.EventHandler(this.gRessuprimento_SelectionChanged);
            // 
            // splitter7
            // 
            this.splitter7.BorderStyle = System.Windows.Forms.BorderStyle.FixedSingle;
            this.splitter7.Dock = System.Windows.Forms.DockStyle.Bottom;
            this.splitter7.Location = new System.Drawing.Point(4, 502);
            this.splitter7.Margin = new System.Windows.Forms.Padding(4);
            this.splitter7.Name = "splitter7";
            this.splitter7.Size = new System.Drawing.Size(1509, 7);
            this.splitter7.TabIndex = 14;
            this.splitter7.TabStop = false;
            // 
            // panel17
            // 
            this.panel17.Controls.Add(this.cbDemanda);
            this.panel17.Controls.Add(this.btnRFiltrar);
            this.panel17.Controls.Add(this.textBox13);
            this.panel17.Controls.Add(this.button8);
            this.panel17.Controls.Add(this.label48);
            this.panel17.Controls.Add(this.textBox14);
            this.panel17.Controls.Add(this.textBox15);
            this.panel17.Controls.Add(this.button9);
            this.panel17.Controls.Add(this.label49);
            this.panel17.Controls.Add(this.textBox16);
            this.panel17.Controls.Add(this.lblRProduto);
            this.panel17.Controls.Add(this.btnRProduto);
            this.panel17.Controls.Add(this.label50);
            this.panel17.Controls.Add(this.txtRProduto);
            this.panel17.Dock = System.Windows.Forms.DockStyle.Top;
            this.panel17.Location = new System.Drawing.Point(4, 4);
            this.panel17.Margin = new System.Windows.Forms.Padding(4);
            this.panel17.Name = "panel17";
            this.panel17.Size = new System.Drawing.Size(1509, 54);
            this.panel17.TabIndex = 10;
            // 
            // cbDemanda
            // 
            this.cbDemanda.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.cbDemanda.AutoSize = true;
            this.cbDemanda.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.cbDemanda.Location = new System.Drawing.Point(985, 12);
            this.cbDemanda.Margin = new System.Windows.Forms.Padding(4);
            this.cbDemanda.Name = "cbDemanda";
            this.cbDemanda.Size = new System.Drawing.Size(302, 29);
            this.cbDemanda.TabIndex = 21;
            this.cbDemanda.Text = "Avaliar Demanda das Ordens?";
            this.cbDemanda.UseVisualStyleBackColor = true;
            // 
            // btnRFiltrar
            // 
            this.btnRFiltrar.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.btnRFiltrar.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnRFiltrar.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnRFiltrar.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnRFiltrar.Location = new System.Drawing.Point(1295, 10);
            this.btnRFiltrar.Margin = new System.Windows.Forms.Padding(4);
            this.btnRFiltrar.Name = "btnRFiltrar";
            this.btnRFiltrar.Size = new System.Drawing.Size(147, 32);
            this.btnRFiltrar.TabIndex = 3;
            this.btnRFiltrar.Text = "Filtrar";
            this.btnRFiltrar.UseVisualStyleBackColor = true;
            this.btnRFiltrar.Click += new System.EventHandler(this.btnRFiltrar_Click);
            // 
            // textBox13
            // 
            this.textBox13.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.textBox13.Enabled = false;
            this.textBox13.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.textBox13.Location = new System.Drawing.Point(808, 44);
            this.textBox13.Margin = new System.Windows.Forms.Padding(4);
            this.textBox13.Name = "textBox13";
            this.textBox13.Size = new System.Drawing.Size(299, 30);
            this.textBox13.TabIndex = 20;
            this.textBox13.Visible = false;
            // 
            // button8
            // 
            this.button8.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.button8.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.button8.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.button8.Location = new System.Drawing.Point(755, 44);
            this.button8.Margin = new System.Windows.Forms.Padding(4);
            this.button8.Name = "button8";
            this.button8.Size = new System.Drawing.Size(45, 32);
            this.button8.TabIndex = 5;
            this.button8.Text = "...";
            this.button8.UseVisualStyleBackColor = true;
            this.button8.Visible = false;
            // 
            // label48
            // 
            this.label48.AutoSize = true;
            this.label48.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label48.Location = new System.Drawing.Point(527, 48);
            this.label48.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label48.Name = "label48";
            this.label48.Size = new System.Drawing.Size(116, 25);
            this.label48.TabIndex = 18;
            this.label48.Text = "Localização";
            this.label48.Visible = false;
            // 
            // textBox14
            // 
            this.textBox14.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.textBox14.Location = new System.Drawing.Point(667, 44);
            this.textBox14.Margin = new System.Windows.Forms.Padding(4);
            this.textBox14.Name = "textBox14";
            this.textBox14.Size = new System.Drawing.Size(88, 30);
            this.textBox14.TabIndex = 1;
            this.textBox14.Visible = false;
            // 
            // textBox15
            // 
            this.textBox15.Enabled = false;
            this.textBox15.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.textBox15.Location = new System.Drawing.Point(295, 44);
            this.textBox15.Margin = new System.Windows.Forms.Padding(4);
            this.textBox15.Name = "textBox15";
            this.textBox15.Size = new System.Drawing.Size(223, 30);
            this.textBox15.TabIndex = 1;
            this.textBox15.Visible = false;
            // 
            // button9
            // 
            this.button9.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.button9.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.button9.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.button9.Location = new System.Drawing.Point(241, 44);
            this.button9.Margin = new System.Windows.Forms.Padding(4);
            this.button9.Name = "button9";
            this.button9.Size = new System.Drawing.Size(45, 32);
            this.button9.TabIndex = 4;
            this.button9.Text = "...";
            this.button9.UseVisualStyleBackColor = true;
            this.button9.Visible = false;
            // 
            // label49
            // 
            this.label49.AutoSize = true;
            this.label49.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label49.Location = new System.Drawing.Point(13, 48);
            this.label49.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label49.Name = "label49";
            this.label49.Size = new System.Drawing.Size(126, 25);
            this.label49.TabIndex = 14;
            this.label49.Text = "Almoxarifado";
            this.label49.Visible = false;
            // 
            // textBox16
            // 
            this.textBox16.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.textBox16.Location = new System.Drawing.Point(153, 44);
            this.textBox16.Margin = new System.Windows.Forms.Padding(4);
            this.textBox16.Name = "textBox16";
            this.textBox16.Size = new System.Drawing.Size(88, 30);
            this.textBox16.TabIndex = 0;
            this.textBox16.Visible = false;
            // 
            // lblRProduto
            // 
            this.lblRProduto.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblRProduto.Enabled = false;
            this.lblRProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblRProduto.Location = new System.Drawing.Point(295, 12);
            this.lblRProduto.Margin = new System.Windows.Forms.Padding(4);
            this.lblRProduto.Name = "lblRProduto";
            this.lblRProduto.Size = new System.Drawing.Size(657, 30);
            this.lblRProduto.TabIndex = 12;
            // 
            // btnRProduto
            // 
            this.btnRProduto.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnRProduto.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnRProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnRProduto.Location = new System.Drawing.Point(241, 12);
            this.btnRProduto.Margin = new System.Windows.Forms.Padding(4);
            this.btnRProduto.Name = "btnRProduto";
            this.btnRProduto.Size = new System.Drawing.Size(45, 32);
            this.btnRProduto.TabIndex = 6;
            this.btnRProduto.Text = "...";
            this.btnRProduto.UseVisualStyleBackColor = true;
            this.btnRProduto.Click += new System.EventHandler(this.btnRProduto_Click);
            // 
            // label50
            // 
            this.label50.AutoSize = true;
            this.label50.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label50.Location = new System.Drawing.Point(13, 16);
            this.label50.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label50.Name = "label50";
            this.label50.Size = new System.Drawing.Size(80, 25);
            this.label50.TabIndex = 10;
            this.label50.Text = "Produto";
            // 
            // txtRProduto
            // 
            this.txtRProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtRProduto.Location = new System.Drawing.Point(153, 12);
            this.txtRProduto.Margin = new System.Windows.Forms.Padding(4);
            this.txtRProduto.Name = "txtRProduto";
            this.txtRProduto.Size = new System.Drawing.Size(88, 30);
            this.txtRProduto.TabIndex = 2;
            this.txtRProduto.Leave += new System.EventHandler(this.txtRProduto_Leave);
            // 
            // groupBox7
            // 
            this.groupBox7.Controls.Add(this.txtRTQtde);
            this.groupBox7.Controls.Add(this.label39);
            this.groupBox7.Controls.Add(this.label41);
            this.groupBox7.Controls.Add(this.txtRTObservacao);
            this.groupBox7.Controls.Add(this.button1);
            this.groupBox7.Controls.Add(this.label42);
            this.groupBox7.Controls.Add(this.groupBox10);
            this.groupBox7.Controls.Add(this.lblRTProduto);
            this.groupBox7.Controls.Add(this.btnRTProduto);
            this.groupBox7.Controls.Add(this.label45);
            this.groupBox7.Controls.Add(this.txtRTProduto);
            this.groupBox7.Controls.Add(this.groupBox9);
            this.groupBox7.Dock = System.Windows.Forms.DockStyle.Bottom;
            this.groupBox7.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.groupBox7.Location = new System.Drawing.Point(4, 509);
            this.groupBox7.Margin = new System.Windows.Forms.Padding(4);
            this.groupBox7.Name = "groupBox7";
            this.groupBox7.Padding = new System.Windows.Forms.Padding(4);
            this.groupBox7.Size = new System.Drawing.Size(1509, 170);
            this.groupBox7.TabIndex = 12;
            this.groupBox7.TabStop = false;
            this.groupBox7.Text = "Transferência";
            // 
            // txtRTQtde
            // 
            this.txtRTQtde.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtRTQtde.Location = new System.Drawing.Point(877, 31);
            this.txtRTQtde.Margin = new System.Windows.Forms.Padding(4);
            this.txtRTQtde.Name = "txtRTQtde";
            this.txtRTQtde.Size = new System.Drawing.Size(95, 30);
            this.txtRTQtde.TabIndex = 1;
            // 
            // label39
            // 
            this.label39.AutoSize = true;
            this.label39.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label39.Location = new System.Drawing.Point(755, 34);
            this.label39.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label39.Name = "label39";
            this.label39.Size = new System.Drawing.Size(114, 25);
            this.label39.TabIndex = 28;
            this.label39.Text = "Quantidade";
            // 
            // label41
            // 
            this.label41.AutoSize = true;
            this.label41.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label41.Location = new System.Drawing.Point(981, 32);
            this.label41.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label41.Name = "label41";
            this.label41.Size = new System.Drawing.Size(119, 25);
            this.label41.TabIndex = 27;
            this.label41.Text = "Observação";
            // 
            // txtRTObservacao
            // 
            this.txtRTObservacao.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.txtRTObservacao.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtRTObservacao.Location = new System.Drawing.Point(981, 60);
            this.txtRTObservacao.Margin = new System.Windows.Forms.Padding(4);
            this.txtRTObservacao.Multiline = true;
            this.txtRTObservacao.Name = "txtRTObservacao";
            this.txtRTObservacao.ScrollBars = System.Windows.Forms.ScrollBars.Both;
            this.txtRTObservacao.Size = new System.Drawing.Size(357, 105);
            this.txtRTObservacao.TabIndex = 6;
            // 
            // button1
            // 
            this.button1.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.button1.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.button1.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.button1.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.button1.Location = new System.Drawing.Point(1348, 60);
            this.button1.Margin = new System.Windows.Forms.Padding(4);
            this.button1.Name = "button1";
            this.button1.Size = new System.Drawing.Size(161, 106);
            this.button1.TabIndex = 7;
            this.button1.Text = "Confirmar Transferência";
            this.button1.UseVisualStyleBackColor = true;
            this.button1.Click += new System.EventHandler(this.button1_Click);
            // 
            // label42
            // 
            this.label42.AutoSize = true;
            this.label42.Font = new System.Drawing.Font("Microsoft Sans Serif", 22F);
            this.label42.Location = new System.Drawing.Point(476, 96);
            this.label42.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label42.Name = "label42";
            this.label42.Size = new System.Drawing.Size(40, 42);
            this.label42.TabIndex = 24;
            this.label42.Text = ">";
            // 
            // groupBox10
            // 
            this.groupBox10.Controls.Add(this.lblRTLocalizacaoDest);
            this.groupBox10.Controls.Add(this.label43);
            this.groupBox10.Controls.Add(this.btnRTLocalizacaoDest);
            this.groupBox10.Controls.Add(this.txtRTLocalizacaoDest);
            this.groupBox10.Controls.Add(this.lblRTAlmoxarifadoDest);
            this.groupBox10.Controls.Add(this.label44);
            this.groupBox10.Controls.Add(this.btnRTAlmoxarifadoDest);
            this.groupBox10.Controls.Add(this.txtRTAlmoxarifadoDest);
            this.groupBox10.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.groupBox10.Location = new System.Drawing.Point(523, 60);
            this.groupBox10.Margin = new System.Windows.Forms.Padding(4);
            this.groupBox10.Name = "groupBox10";
            this.groupBox10.Padding = new System.Windows.Forms.Padding(4);
            this.groupBox10.Size = new System.Drawing.Size(451, 107);
            this.groupBox10.TabIndex = 4;
            this.groupBox10.TabStop = false;
            this.groupBox10.Text = "Destino";
            // 
            // lblRTLocalizacaoDest
            // 
            this.lblRTLocalizacaoDest.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblRTLocalizacaoDest.Enabled = false;
            this.lblRTLocalizacaoDest.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblRTLocalizacaoDest.Location = new System.Drawing.Point(187, 63);
            this.lblRTLocalizacaoDest.Margin = new System.Windows.Forms.Padding(4);
            this.lblRTLocalizacaoDest.Name = "lblRTLocalizacaoDest";
            this.lblRTLocalizacaoDest.Size = new System.Drawing.Size(255, 30);
            this.lblRTLocalizacaoDest.TabIndex = 23;
            // 
            // label43
            // 
            this.label43.AutoSize = true;
            this.label43.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label43.Location = new System.Drawing.Point(8, 66);
            this.label43.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label43.Name = "label43";
            this.label43.Size = new System.Drawing.Size(44, 25);
            this.label43.TabIndex = 21;
            this.label43.Text = "Loc";
            // 
            // btnRTLocalizacaoDest
            // 
            this.btnRTLocalizacaoDest.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnRTLocalizacaoDest.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnRTLocalizacaoDest.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnRTLocalizacaoDest.Location = new System.Drawing.Point(132, 63);
            this.btnRTLocalizacaoDest.Margin = new System.Windows.Forms.Padding(4);
            this.btnRTLocalizacaoDest.Name = "btnRTLocalizacaoDest";
            this.btnRTLocalizacaoDest.Size = new System.Drawing.Size(45, 32);
            this.btnRTLocalizacaoDest.TabIndex = 12;
            this.btnRTLocalizacaoDest.Text = "...";
            this.btnRTLocalizacaoDest.UseVisualStyleBackColor = true;
            this.btnRTLocalizacaoDest.Click += new System.EventHandler(this.btnRTLocalizacaoDest_Click);
            // 
            // txtRTLocalizacaoDest
            // 
            this.txtRTLocalizacaoDest.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtRTLocalizacaoDest.Location = new System.Drawing.Point(69, 63);
            this.txtRTLocalizacaoDest.Margin = new System.Windows.Forms.Padding(4);
            this.txtRTLocalizacaoDest.Name = "txtRTLocalizacaoDest";
            this.txtRTLocalizacaoDest.Size = new System.Drawing.Size(63, 30);
            this.txtRTLocalizacaoDest.TabIndex = 5;
            this.txtRTLocalizacaoDest.Leave += new System.EventHandler(this.txtRTLocalizacaoDest_Leave);
            // 
            // lblRTAlmoxarifadoDest
            // 
            this.lblRTAlmoxarifadoDest.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblRTAlmoxarifadoDest.Enabled = false;
            this.lblRTAlmoxarifadoDest.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblRTAlmoxarifadoDest.Location = new System.Drawing.Point(187, 23);
            this.lblRTAlmoxarifadoDest.Margin = new System.Windows.Forms.Padding(4);
            this.lblRTAlmoxarifadoDest.Name = "lblRTAlmoxarifadoDest";
            this.lblRTAlmoxarifadoDest.Size = new System.Drawing.Size(255, 30);
            this.lblRTAlmoxarifadoDest.TabIndex = 19;
            // 
            // label44
            // 
            this.label44.AutoSize = true;
            this.label44.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label44.Location = new System.Drawing.Point(8, 27);
            this.label44.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label44.Name = "label44";
            this.label44.Size = new System.Drawing.Size(52, 25);
            this.label44.TabIndex = 15;
            this.label44.Text = "Amx";
            // 
            // btnRTAlmoxarifadoDest
            // 
            this.btnRTAlmoxarifadoDest.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnRTAlmoxarifadoDest.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnRTAlmoxarifadoDest.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnRTAlmoxarifadoDest.Location = new System.Drawing.Point(132, 23);
            this.btnRTAlmoxarifadoDest.Margin = new System.Windows.Forms.Padding(4);
            this.btnRTAlmoxarifadoDest.Name = "btnRTAlmoxarifadoDest";
            this.btnRTAlmoxarifadoDest.Size = new System.Drawing.Size(45, 32);
            this.btnRTAlmoxarifadoDest.TabIndex = 11;
            this.btnRTAlmoxarifadoDest.Text = "...";
            this.btnRTAlmoxarifadoDest.UseVisualStyleBackColor = true;
            this.btnRTAlmoxarifadoDest.Click += new System.EventHandler(this.btnRTAlmoxarifadoDest_Click);
            // 
            // txtRTAlmoxarifadoDest
            // 
            this.txtRTAlmoxarifadoDest.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtRTAlmoxarifadoDest.Location = new System.Drawing.Point(69, 23);
            this.txtRTAlmoxarifadoDest.Margin = new System.Windows.Forms.Padding(4);
            this.txtRTAlmoxarifadoDest.Name = "txtRTAlmoxarifadoDest";
            this.txtRTAlmoxarifadoDest.Size = new System.Drawing.Size(63, 30);
            this.txtRTAlmoxarifadoDest.TabIndex = 4;
            this.txtRTAlmoxarifadoDest.Leave += new System.EventHandler(this.txtRTAlmoxarifadoDest_Leave);
            // 
            // lblRTProduto
            // 
            this.lblRTProduto.Enabled = false;
            this.lblRTProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblRTProduto.Location = new System.Drawing.Point(237, 28);
            this.lblRTProduto.Margin = new System.Windows.Forms.Padding(4);
            this.lblRTProduto.Name = "lblRTProduto";
            this.lblRTProduto.Size = new System.Drawing.Size(508, 30);
            this.lblRTProduto.TabIndex = 21;
            // 
            // btnRTProduto
            // 
            this.btnRTProduto.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnRTProduto.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnRTProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnRTProduto.Location = new System.Drawing.Point(184, 28);
            this.btnRTProduto.Margin = new System.Windows.Forms.Padding(4);
            this.btnRTProduto.Name = "btnRTProduto";
            this.btnRTProduto.Size = new System.Drawing.Size(45, 32);
            this.btnRTProduto.TabIndex = 8;
            this.btnRTProduto.Text = "...";
            this.btnRTProduto.UseVisualStyleBackColor = true;
            this.btnRTProduto.Click += new System.EventHandler(this.btnRTProduto_Click);
            // 
            // label45
            // 
            this.label45.AutoSize = true;
            this.label45.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label45.Location = new System.Drawing.Point(9, 32);
            this.label45.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label45.Name = "label45";
            this.label45.Size = new System.Drawing.Size(80, 25);
            this.label45.TabIndex = 19;
            this.label45.Text = "Produto";
            // 
            // txtRTProduto
            // 
            this.txtRTProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtRTProduto.Location = new System.Drawing.Point(96, 28);
            this.txtRTProduto.Margin = new System.Windows.Forms.Padding(4);
            this.txtRTProduto.Name = "txtRTProduto";
            this.txtRTProduto.Size = new System.Drawing.Size(88, 30);
            this.txtRTProduto.TabIndex = 0;
            this.txtRTProduto.Leave += new System.EventHandler(this.txtRTProduto_Leave);
            // 
            // groupBox9
            // 
            this.groupBox9.Controls.Add(this.lblRTLocalizacaoOri);
            this.groupBox9.Controls.Add(this.label46);
            this.groupBox9.Controls.Add(this.btnRTLocalizacaoOri);
            this.groupBox9.Controls.Add(this.txtRTLocalizacaoOri);
            this.groupBox9.Controls.Add(this.lblRTAlmoxarifadoOri);
            this.groupBox9.Controls.Add(this.label47);
            this.groupBox9.Controls.Add(this.btnRTAlmoxarifadoOri);
            this.groupBox9.Controls.Add(this.txtRTAlmoxarifadoOri);
            this.groupBox9.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.groupBox9.Location = new System.Drawing.Point(15, 60);
            this.groupBox9.Margin = new System.Windows.Forms.Padding(4);
            this.groupBox9.Name = "groupBox9";
            this.groupBox9.Padding = new System.Windows.Forms.Padding(4);
            this.groupBox9.Size = new System.Drawing.Size(451, 107);
            this.groupBox9.TabIndex = 3;
            this.groupBox9.TabStop = false;
            this.groupBox9.Text = "Origem";
            // 
            // lblRTLocalizacaoOri
            // 
            this.lblRTLocalizacaoOri.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblRTLocalizacaoOri.Enabled = false;
            this.lblRTLocalizacaoOri.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblRTLocalizacaoOri.Location = new System.Drawing.Point(187, 63);
            this.lblRTLocalizacaoOri.Margin = new System.Windows.Forms.Padding(4);
            this.lblRTLocalizacaoOri.Name = "lblRTLocalizacaoOri";
            this.lblRTLocalizacaoOri.Size = new System.Drawing.Size(255, 30);
            this.lblRTLocalizacaoOri.TabIndex = 23;
            // 
            // label46
            // 
            this.label46.AutoSize = true;
            this.label46.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label46.Location = new System.Drawing.Point(8, 66);
            this.label46.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label46.Name = "label46";
            this.label46.Size = new System.Drawing.Size(44, 25);
            this.label46.TabIndex = 21;
            this.label46.Text = "Loc";
            // 
            // btnRTLocalizacaoOri
            // 
            this.btnRTLocalizacaoOri.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnRTLocalizacaoOri.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnRTLocalizacaoOri.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnRTLocalizacaoOri.Location = new System.Drawing.Point(132, 63);
            this.btnRTLocalizacaoOri.Margin = new System.Windows.Forms.Padding(4);
            this.btnRTLocalizacaoOri.Name = "btnRTLocalizacaoOri";
            this.btnRTLocalizacaoOri.Size = new System.Drawing.Size(45, 32);
            this.btnRTLocalizacaoOri.TabIndex = 10;
            this.btnRTLocalizacaoOri.Text = "...";
            this.btnRTLocalizacaoOri.UseVisualStyleBackColor = true;
            this.btnRTLocalizacaoOri.Click += new System.EventHandler(this.btnRTLocalizacaoOri_Click);
            // 
            // txtRTLocalizacaoOri
            // 
            this.txtRTLocalizacaoOri.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtRTLocalizacaoOri.Location = new System.Drawing.Point(69, 63);
            this.txtRTLocalizacaoOri.Margin = new System.Windows.Forms.Padding(4);
            this.txtRTLocalizacaoOri.Name = "txtRTLocalizacaoOri";
            this.txtRTLocalizacaoOri.Size = new System.Drawing.Size(63, 30);
            this.txtRTLocalizacaoOri.TabIndex = 3;
            this.txtRTLocalizacaoOri.Leave += new System.EventHandler(this.txtRTLocalizacaoOri_Leave);
            // 
            // lblRTAlmoxarifadoOri
            // 
            this.lblRTAlmoxarifadoOri.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblRTAlmoxarifadoOri.Enabled = false;
            this.lblRTAlmoxarifadoOri.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblRTAlmoxarifadoOri.Location = new System.Drawing.Point(187, 23);
            this.lblRTAlmoxarifadoOri.Margin = new System.Windows.Forms.Padding(4);
            this.lblRTAlmoxarifadoOri.Name = "lblRTAlmoxarifadoOri";
            this.lblRTAlmoxarifadoOri.Size = new System.Drawing.Size(255, 30);
            this.lblRTAlmoxarifadoOri.TabIndex = 19;
            // 
            // label47
            // 
            this.label47.AutoSize = true;
            this.label47.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label47.Location = new System.Drawing.Point(8, 27);
            this.label47.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label47.Name = "label47";
            this.label47.Size = new System.Drawing.Size(52, 25);
            this.label47.TabIndex = 15;
            this.label47.Text = "Amx";
            // 
            // btnRTAlmoxarifadoOri
            // 
            this.btnRTAlmoxarifadoOri.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnRTAlmoxarifadoOri.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnRTAlmoxarifadoOri.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnRTAlmoxarifadoOri.Location = new System.Drawing.Point(132, 23);
            this.btnRTAlmoxarifadoOri.Margin = new System.Windows.Forms.Padding(4);
            this.btnRTAlmoxarifadoOri.Name = "btnRTAlmoxarifadoOri";
            this.btnRTAlmoxarifadoOri.Size = new System.Drawing.Size(45, 32);
            this.btnRTAlmoxarifadoOri.TabIndex = 9;
            this.btnRTAlmoxarifadoOri.Text = "...";
            this.btnRTAlmoxarifadoOri.UseVisualStyleBackColor = true;
            this.btnRTAlmoxarifadoOri.Click += new System.EventHandler(this.btnRTAlmoxarifadoOri_Click);
            // 
            // txtRTAlmoxarifadoOri
            // 
            this.txtRTAlmoxarifadoOri.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtRTAlmoxarifadoOri.Location = new System.Drawing.Point(69, 23);
            this.txtRTAlmoxarifadoOri.Margin = new System.Windows.Forms.Padding(4);
            this.txtRTAlmoxarifadoOri.Name = "txtRTAlmoxarifadoOri";
            this.txtRTAlmoxarifadoOri.Size = new System.Drawing.Size(63, 30);
            this.txtRTAlmoxarifadoOri.TabIndex = 2;
            this.txtRTAlmoxarifadoOri.Leave += new System.EventHandler(this.txtRTAlmoxarifadoOri_Leave);
            // 
            // tpRessuprimentoTransf
            // 
            this.tpRessuprimentoTransf.Controls.Add(this.panel22);
            this.tpRessuprimentoTransf.Controls.Add(this.splitter6);
            this.tpRessuprimentoTransf.Controls.Add(this.groupBox16);
            this.tpRessuprimentoTransf.Location = new System.Drawing.Point(4, 25);
            this.tpRessuprimentoTransf.Margin = new System.Windows.Forms.Padding(4);
            this.tpRessuprimentoTransf.Name = "tpRessuprimentoTransf";
            this.tpRessuprimentoTransf.Padding = new System.Windows.Forms.Padding(4);
            this.tpRessuprimentoTransf.Size = new System.Drawing.Size(1517, 683);
            this.tpRessuprimentoTransf.TabIndex = 1;
            this.tpRessuprimentoTransf.Text = "Transferência";
            this.tpRessuprimentoTransf.UseVisualStyleBackColor = true;
            this.tpRessuprimentoTransf.Enter += new System.EventHandler(this.tpRessuprimentoTransf_Enter);
            // 
            // panel22
            // 
            this.panel22.Controls.Add(this.tcItensRessup);
            this.panel22.Controls.Add(this.splitter9);
            this.panel22.Controls.Add(this.groupBox8);
            this.panel22.Dock = System.Windows.Forms.DockStyle.Fill;
            this.panel22.Location = new System.Drawing.Point(328, 4);
            this.panel22.Margin = new System.Windows.Forms.Padding(4);
            this.panel22.Name = "panel22";
            this.panel22.Size = new System.Drawing.Size(1185, 675);
            this.panel22.TabIndex = 18;
            // 
            // tcItensRessup
            // 
            this.tcItensRessup.Controls.Add(this.tpItensRessupEnvia);
            this.tcItensRessup.Controls.Add(this.tpItensRessupReceb);
            this.tcItensRessup.Dock = System.Windows.Forms.DockStyle.Fill;
            this.tcItensRessup.Location = new System.Drawing.Point(0, 263);
            this.tcItensRessup.Margin = new System.Windows.Forms.Padding(4);
            this.tcItensRessup.Name = "tcItensRessup";
            this.tcItensRessup.SelectedIndex = 0;
            this.tcItensRessup.Size = new System.Drawing.Size(1185, 412);
            this.tcItensRessup.TabIndex = 17;
            // 
            // tpItensRessupEnvia
            // 
            this.tpItensRessupEnvia.Controls.Add(this.groupBox12);
            this.tpItensRessupEnvia.Location = new System.Drawing.Point(4, 25);
            this.tpItensRessupEnvia.Margin = new System.Windows.Forms.Padding(4);
            this.tpItensRessupEnvia.Name = "tpItensRessupEnvia";
            this.tpItensRessupEnvia.Padding = new System.Windows.Forms.Padding(4);
            this.tpItensRessupEnvia.Size = new System.Drawing.Size(1177, 383);
            this.tpItensRessupEnvia.TabIndex = 0;
            this.tpItensRessupEnvia.Text = "Enviar Itens";
            this.tpItensRessupEnvia.UseVisualStyleBackColor = true;
            // 
            // groupBox12
            // 
            this.groupBox12.Controls.Add(this.gItensEnvioTransfRessup);
            this.groupBox12.Controls.Add(this.panel20);
            this.groupBox12.Controls.Add(this.splitter8);
            this.groupBox12.Controls.Add(this.panel19);
            this.groupBox12.Dock = System.Windows.Forms.DockStyle.Fill;
            this.groupBox12.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.groupBox12.Location = new System.Drawing.Point(4, 4);
            this.groupBox12.Margin = new System.Windows.Forms.Padding(4);
            this.groupBox12.Name = "groupBox12";
            this.groupBox12.Padding = new System.Windows.Forms.Padding(4);
            this.groupBox12.Size = new System.Drawing.Size(1169, 375);
            this.groupBox12.TabIndex = 16;
            this.groupBox12.TabStop = false;
            this.groupBox12.Text = "Itens";
            // 
            // gItensEnvioTransfRessup
            // 
            this.gItensEnvioTransfRessup.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            this.gItensEnvioTransfRessup.ContextMenuStrip = this.mnItemEnvioTransfRessup;
            this.gItensEnvioTransfRessup.Dock = System.Windows.Forms.DockStyle.Fill;
            this.gItensEnvioTransfRessup.Location = new System.Drawing.Point(4, 183);
            this.gItensEnvioTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.gItensEnvioTransfRessup.Name = "gItensEnvioTransfRessup";
            this.gItensEnvioTransfRessup.Size = new System.Drawing.Size(1041, 188);
            this.gItensEnvioTransfRessup.TabIndex = 31;
            // 
            // mnItemEnvioTransfRessup
            // 
            this.mnItemEnvioTransfRessup.ImageScalingSize = new System.Drawing.Size(20, 20);
            this.mnItemEnvioTransfRessup.Items.AddRange(new System.Windows.Forms.ToolStripItem[] {
            this.excluirToolStripMenuItem});
            this.mnItemEnvioTransfRessup.Name = "mnItemEnvioTransfRessup";
            this.mnItemEnvioTransfRessup.Size = new System.Drawing.Size(122, 28);
            // 
            // excluirToolStripMenuItem
            // 
            this.excluirToolStripMenuItem.Name = "excluirToolStripMenuItem";
            this.excluirToolStripMenuItem.Size = new System.Drawing.Size(121, 24);
            this.excluirToolStripMenuItem.Text = "Excluir";
            this.excluirToolStripMenuItem.Click += new System.EventHandler(this.excluirToolStripMenuItem_Click);
            // 
            // panel20
            // 
            this.panel20.Controls.Add(this.btnEncerraTransfRessup);
            this.panel20.Dock = System.Windows.Forms.DockStyle.Right;
            this.panel20.Location = new System.Drawing.Point(1045, 183);
            this.panel20.Margin = new System.Windows.Forms.Padding(4);
            this.panel20.Name = "panel20";
            this.panel20.Size = new System.Drawing.Size(120, 188);
            this.panel20.TabIndex = 33;
            // 
            // btnEncerraTransfRessup
            // 
            this.btnEncerraTransfRessup.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Right)));
            this.btnEncerraTransfRessup.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnEncerraTransfRessup.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnEncerraTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnEncerraTransfRessup.Location = new System.Drawing.Point(4, 108);
            this.btnEncerraTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.btnEncerraTransfRessup.Name = "btnEncerraTransfRessup";
            this.btnEncerraTransfRessup.Size = new System.Drawing.Size(112, 76);
            this.btnEncerraTransfRessup.TabIndex = 32;
            this.btnEncerraTransfRessup.Text = "Encerrar Itens";
            this.btnEncerraTransfRessup.UseVisualStyleBackColor = true;
            this.btnEncerraTransfRessup.Click += new System.EventHandler(this.btnEncerraTransfRessup_Click);
            // 
            // splitter8
            // 
            this.splitter8.BorderStyle = System.Windows.Forms.BorderStyle.FixedSingle;
            this.splitter8.Dock = System.Windows.Forms.DockStyle.Top;
            this.splitter8.Location = new System.Drawing.Point(4, 176);
            this.splitter8.Margin = new System.Windows.Forms.Padding(4);
            this.splitter8.Name = "splitter8";
            this.splitter8.Size = new System.Drawing.Size(1161, 7);
            this.splitter8.TabIndex = 30;
            this.splitter8.TabStop = false;
            // 
            // panel19
            // 
            this.panel19.Controls.Add(this.groupBox14);
            this.panel19.Controls.Add(this.txtQtdeTransfRessup);
            this.panel19.Controls.Add(this.txtProdutoTransfRessup);
            this.panel19.Controls.Add(this.label52);
            this.panel19.Controls.Add(this.label57);
            this.panel19.Controls.Add(this.label53);
            this.panel19.Controls.Add(this.btnProdutoTransfRessup);
            this.panel19.Controls.Add(this.txtObsTransfRessup);
            this.panel19.Controls.Add(this.lblProdutoTransfRessup);
            this.panel19.Controls.Add(this.btnCOnfirmaTransfRessup);
            this.panel19.Controls.Add(this.groupBox13);
            this.panel19.Dock = System.Windows.Forms.DockStyle.Top;
            this.panel19.Location = new System.Drawing.Point(4, 27);
            this.panel19.Margin = new System.Windows.Forms.Padding(4);
            this.panel19.Name = "panel19";
            this.panel19.Size = new System.Drawing.Size(1161, 149);
            this.panel19.TabIndex = 29;
            // 
            // groupBox14
            // 
            this.groupBox14.Controls.Add(this.lblLocOriTransfRessup);
            this.groupBox14.Controls.Add(this.label58);
            this.groupBox14.Controls.Add(this.btnLocOriTransfRessup);
            this.groupBox14.Controls.Add(this.txtLocOriTransfRessup);
            this.groupBox14.Controls.Add(this.lblAmxOriTransfRessup);
            this.groupBox14.Controls.Add(this.label59);
            this.groupBox14.Controls.Add(this.btnAmxOriTransfRessup);
            this.groupBox14.Controls.Add(this.txtAmxOriTransfRessup);
            this.groupBox14.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.groupBox14.Location = new System.Drawing.Point(1000, 9);
            this.groupBox14.Margin = new System.Windows.Forms.Padding(4);
            this.groupBox14.Name = "groupBox14";
            this.groupBox14.Padding = new System.Windows.Forms.Padding(4);
            this.groupBox14.Size = new System.Drawing.Size(132, 41);
            this.groupBox14.TabIndex = 3;
            this.groupBox14.TabStop = false;
            this.groupBox14.Text = "Origem";
            this.groupBox14.Visible = false;
            // 
            // lblLocOriTransfRessup
            // 
            this.lblLocOriTransfRessup.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblLocOriTransfRessup.Enabled = false;
            this.lblLocOriTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblLocOriTransfRessup.Location = new System.Drawing.Point(187, 63);
            this.lblLocOriTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.lblLocOriTransfRessup.Name = "lblLocOriTransfRessup";
            this.lblLocOriTransfRessup.Size = new System.Drawing.Size(0, 30);
            this.lblLocOriTransfRessup.TabIndex = 23;
            // 
            // label58
            // 
            this.label58.AutoSize = true;
            this.label58.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label58.Location = new System.Drawing.Point(8, 66);
            this.label58.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label58.Name = "label58";
            this.label58.Size = new System.Drawing.Size(44, 25);
            this.label58.TabIndex = 21;
            this.label58.Text = "Loc";
            // 
            // btnLocOriTransfRessup
            // 
            this.btnLocOriTransfRessup.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnLocOriTransfRessup.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnLocOriTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnLocOriTransfRessup.Location = new System.Drawing.Point(132, 63);
            this.btnLocOriTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.btnLocOriTransfRessup.Name = "btnLocOriTransfRessup";
            this.btnLocOriTransfRessup.Size = new System.Drawing.Size(45, 32);
            this.btnLocOriTransfRessup.TabIndex = 10;
            this.btnLocOriTransfRessup.Text = "...";
            this.btnLocOriTransfRessup.UseVisualStyleBackColor = true;
            this.btnLocOriTransfRessup.Click += new System.EventHandler(this.btnLocOriTransfRessup_Click);
            // 
            // txtLocOriTransfRessup
            // 
            this.txtLocOriTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtLocOriTransfRessup.Location = new System.Drawing.Point(69, 63);
            this.txtLocOriTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.txtLocOriTransfRessup.Name = "txtLocOriTransfRessup";
            this.txtLocOriTransfRessup.Size = new System.Drawing.Size(63, 30);
            this.txtLocOriTransfRessup.TabIndex = 3;
            this.txtLocOriTransfRessup.Leave += new System.EventHandler(this.txtLocOriTransfRessup_Leave);
            // 
            // lblAmxOriTransfRessup
            // 
            this.lblAmxOriTransfRessup.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblAmxOriTransfRessup.Enabled = false;
            this.lblAmxOriTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblAmxOriTransfRessup.Location = new System.Drawing.Point(187, 23);
            this.lblAmxOriTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.lblAmxOriTransfRessup.Name = "lblAmxOriTransfRessup";
            this.lblAmxOriTransfRessup.Size = new System.Drawing.Size(0, 30);
            this.lblAmxOriTransfRessup.TabIndex = 19;
            // 
            // label59
            // 
            this.label59.AutoSize = true;
            this.label59.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label59.Location = new System.Drawing.Point(8, 27);
            this.label59.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label59.Name = "label59";
            this.label59.Size = new System.Drawing.Size(52, 25);
            this.label59.TabIndex = 15;
            this.label59.Text = "Amx";
            // 
            // btnAmxOriTransfRessup
            // 
            this.btnAmxOriTransfRessup.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnAmxOriTransfRessup.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnAmxOriTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnAmxOriTransfRessup.Location = new System.Drawing.Point(132, 23);
            this.btnAmxOriTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.btnAmxOriTransfRessup.Name = "btnAmxOriTransfRessup";
            this.btnAmxOriTransfRessup.Size = new System.Drawing.Size(45, 32);
            this.btnAmxOriTransfRessup.TabIndex = 9;
            this.btnAmxOriTransfRessup.Text = "...";
            this.btnAmxOriTransfRessup.UseVisualStyleBackColor = true;
            this.btnAmxOriTransfRessup.Click += new System.EventHandler(this.btnAmxOriTransfRessup_Click);
            // 
            // txtAmxOriTransfRessup
            // 
            this.txtAmxOriTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtAmxOriTransfRessup.Location = new System.Drawing.Point(69, 23);
            this.txtAmxOriTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.txtAmxOriTransfRessup.Name = "txtAmxOriTransfRessup";
            this.txtAmxOriTransfRessup.Size = new System.Drawing.Size(63, 30);
            this.txtAmxOriTransfRessup.TabIndex = 2;
            this.txtAmxOriTransfRessup.Leave += new System.EventHandler(this.txtAmxOriTransfRessup_Leave);
            // 
            // txtQtdeTransfRessup
            // 
            this.txtQtdeTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtQtdeTransfRessup.Location = new System.Drawing.Point(873, 9);
            this.txtQtdeTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.txtQtdeTransfRessup.Name = "txtQtdeTransfRessup";
            this.txtQtdeTransfRessup.Size = new System.Drawing.Size(148, 30);
            this.txtQtdeTransfRessup.TabIndex = 1;
            // 
            // txtProdutoTransfRessup
            // 
            this.txtProdutoTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtProdutoTransfRessup.Location = new System.Drawing.Point(92, 6);
            this.txtProdutoTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.txtProdutoTransfRessup.Name = "txtProdutoTransfRessup";
            this.txtProdutoTransfRessup.Size = new System.Drawing.Size(88, 30);
            this.txtProdutoTransfRessup.TabIndex = 0;
            this.txtProdutoTransfRessup.Leave += new System.EventHandler(this.txtProdutoTransfRessup_Leave);
            // 
            // label52
            // 
            this.label52.AutoSize = true;
            this.label52.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label52.Location = new System.Drawing.Point(751, 12);
            this.label52.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label52.Name = "label52";
            this.label52.Size = new System.Drawing.Size(114, 25);
            this.label52.TabIndex = 28;
            this.label52.Text = "Quantidade";
            // 
            // label57
            // 
            this.label57.AutoSize = true;
            this.label57.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label57.Location = new System.Drawing.Point(5, 10);
            this.label57.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label57.Name = "label57";
            this.label57.Size = new System.Drawing.Size(80, 25);
            this.label57.TabIndex = 19;
            this.label57.Text = "Produto";
            // 
            // label53
            // 
            this.label53.AutoSize = true;
            this.label53.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label53.Location = new System.Drawing.Point(12, 48);
            this.label53.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label53.Name = "label53";
            this.label53.Size = new System.Drawing.Size(119, 25);
            this.label53.TabIndex = 27;
            this.label53.Text = "Observação";
            // 
            // btnProdutoTransfRessup
            // 
            this.btnProdutoTransfRessup.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnProdutoTransfRessup.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnProdutoTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnProdutoTransfRessup.Location = new System.Drawing.Point(180, 6);
            this.btnProdutoTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.btnProdutoTransfRessup.Name = "btnProdutoTransfRessup";
            this.btnProdutoTransfRessup.Size = new System.Drawing.Size(45, 32);
            this.btnProdutoTransfRessup.TabIndex = 8;
            this.btnProdutoTransfRessup.Text = "...";
            this.btnProdutoTransfRessup.UseVisualStyleBackColor = true;
            this.btnProdutoTransfRessup.Click += new System.EventHandler(this.btnProdutoTransfRessup_Click);
            // 
            // txtObsTransfRessup
            // 
            this.txtObsTransfRessup.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.txtObsTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtObsTransfRessup.Location = new System.Drawing.Point(145, 46);
            this.txtObsTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.txtObsTransfRessup.Multiline = true;
            this.txtObsTransfRessup.Name = "txtObsTransfRessup";
            this.txtObsTransfRessup.ScrollBars = System.Windows.Forms.ScrollBars.Both;
            this.txtObsTransfRessup.Size = new System.Drawing.Size(837, 95);
            this.txtObsTransfRessup.TabIndex = 6;
            // 
            // lblProdutoTransfRessup
            // 
            this.lblProdutoTransfRessup.Enabled = false;
            this.lblProdutoTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblProdutoTransfRessup.Location = new System.Drawing.Point(233, 6);
            this.lblProdutoTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.lblProdutoTransfRessup.Name = "lblProdutoTransfRessup";
            this.lblProdutoTransfRessup.Size = new System.Drawing.Size(508, 30);
            this.lblProdutoTransfRessup.TabIndex = 21;
            // 
            // btnCOnfirmaTransfRessup
            // 
            this.btnCOnfirmaTransfRessup.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.btnCOnfirmaTransfRessup.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnCOnfirmaTransfRessup.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnCOnfirmaTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnCOnfirmaTransfRessup.Location = new System.Drawing.Point(992, 46);
            this.btnCOnfirmaTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.btnCOnfirmaTransfRessup.Name = "btnCOnfirmaTransfRessup";
            this.btnCOnfirmaTransfRessup.Size = new System.Drawing.Size(161, 96);
            this.btnCOnfirmaTransfRessup.TabIndex = 7;
            this.btnCOnfirmaTransfRessup.Text = "Confirmar Transferência";
            this.btnCOnfirmaTransfRessup.UseVisualStyleBackColor = true;
            this.btnCOnfirmaTransfRessup.Click += new System.EventHandler(this.btnCOnfirmaTransfRessup_Click);
            // 
            // groupBox13
            // 
            this.groupBox13.Controls.Add(this.lblLocDestTransfRessup);
            this.groupBox13.Controls.Add(this.label55);
            this.groupBox13.Controls.Add(this.btnLocDestTransfRessup);
            this.groupBox13.Controls.Add(this.txtLocDestTransfRessup);
            this.groupBox13.Controls.Add(this.lblAmxDestTransfRessup);
            this.groupBox13.Controls.Add(this.label56);
            this.groupBox13.Controls.Add(this.btnAmxDestTransfRessup);
            this.groupBox13.Controls.Add(this.txtAmxDestTransfRessup);
            this.groupBox13.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.groupBox13.Location = new System.Drawing.Point(999, 9);
            this.groupBox13.Margin = new System.Windows.Forms.Padding(4);
            this.groupBox13.Name = "groupBox13";
            this.groupBox13.Padding = new System.Windows.Forms.Padding(4);
            this.groupBox13.Size = new System.Drawing.Size(188, 39);
            this.groupBox13.TabIndex = 4;
            this.groupBox13.TabStop = false;
            this.groupBox13.Text = "Destino";
            this.groupBox13.Visible = false;
            // 
            // lblLocDestTransfRessup
            // 
            this.lblLocDestTransfRessup.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblLocDestTransfRessup.Enabled = false;
            this.lblLocDestTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblLocDestTransfRessup.Location = new System.Drawing.Point(187, 63);
            this.lblLocDestTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.lblLocDestTransfRessup.Name = "lblLocDestTransfRessup";
            this.lblLocDestTransfRessup.Size = new System.Drawing.Size(0, 30);
            this.lblLocDestTransfRessup.TabIndex = 23;
            // 
            // label55
            // 
            this.label55.AutoSize = true;
            this.label55.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label55.Location = new System.Drawing.Point(8, 66);
            this.label55.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label55.Name = "label55";
            this.label55.Size = new System.Drawing.Size(44, 25);
            this.label55.TabIndex = 21;
            this.label55.Text = "Loc";
            // 
            // btnLocDestTransfRessup
            // 
            this.btnLocDestTransfRessup.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnLocDestTransfRessup.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnLocDestTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnLocDestTransfRessup.Location = new System.Drawing.Point(132, 63);
            this.btnLocDestTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.btnLocDestTransfRessup.Name = "btnLocDestTransfRessup";
            this.btnLocDestTransfRessup.Size = new System.Drawing.Size(45, 32);
            this.btnLocDestTransfRessup.TabIndex = 12;
            this.btnLocDestTransfRessup.Text = "...";
            this.btnLocDestTransfRessup.UseVisualStyleBackColor = true;
            this.btnLocDestTransfRessup.Click += new System.EventHandler(this.btnLocDestTransfRessup_Click);
            // 
            // txtLocDestTransfRessup
            // 
            this.txtLocDestTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtLocDestTransfRessup.Location = new System.Drawing.Point(69, 63);
            this.txtLocDestTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.txtLocDestTransfRessup.Name = "txtLocDestTransfRessup";
            this.txtLocDestTransfRessup.Size = new System.Drawing.Size(63, 30);
            this.txtLocDestTransfRessup.TabIndex = 5;
            this.txtLocDestTransfRessup.Leave += new System.EventHandler(this.txtLocDestTransfRessup_Leave);
            // 
            // lblAmxDestTransfRessup
            // 
            this.lblAmxDestTransfRessup.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblAmxDestTransfRessup.Enabled = false;
            this.lblAmxDestTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblAmxDestTransfRessup.Location = new System.Drawing.Point(187, 23);
            this.lblAmxDestTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.lblAmxDestTransfRessup.Name = "lblAmxDestTransfRessup";
            this.lblAmxDestTransfRessup.Size = new System.Drawing.Size(0, 30);
            this.lblAmxDestTransfRessup.TabIndex = 19;
            // 
            // label56
            // 
            this.label56.AutoSize = true;
            this.label56.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label56.Location = new System.Drawing.Point(8, 27);
            this.label56.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label56.Name = "label56";
            this.label56.Size = new System.Drawing.Size(52, 25);
            this.label56.TabIndex = 15;
            this.label56.Text = "Amx";
            // 
            // btnAmxDestTransfRessup
            // 
            this.btnAmxDestTransfRessup.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnAmxDestTransfRessup.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnAmxDestTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnAmxDestTransfRessup.Location = new System.Drawing.Point(132, 23);
            this.btnAmxDestTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.btnAmxDestTransfRessup.Name = "btnAmxDestTransfRessup";
            this.btnAmxDestTransfRessup.Size = new System.Drawing.Size(45, 32);
            this.btnAmxDestTransfRessup.TabIndex = 11;
            this.btnAmxDestTransfRessup.Text = "...";
            this.btnAmxDestTransfRessup.UseVisualStyleBackColor = true;
            this.btnAmxDestTransfRessup.Click += new System.EventHandler(this.btnAmxDestTransfRessup_Click);
            // 
            // txtAmxDestTransfRessup
            // 
            this.txtAmxDestTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtAmxDestTransfRessup.Location = new System.Drawing.Point(69, 23);
            this.txtAmxDestTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.txtAmxDestTransfRessup.Name = "txtAmxDestTransfRessup";
            this.txtAmxDestTransfRessup.Size = new System.Drawing.Size(63, 30);
            this.txtAmxDestTransfRessup.TabIndex = 4;
            this.txtAmxDestTransfRessup.Leave += new System.EventHandler(this.txtAmxDestTransfRessup_Leave);
            // 
            // tpItensRessupReceb
            // 
            this.tpItensRessupReceb.Controls.Add(this.groupBox15);
            this.tpItensRessupReceb.Location = new System.Drawing.Point(4, 25);
            this.tpItensRessupReceb.Margin = new System.Windows.Forms.Padding(4);
            this.tpItensRessupReceb.Name = "tpItensRessupReceb";
            this.tpItensRessupReceb.Padding = new System.Windows.Forms.Padding(4);
            this.tpItensRessupReceb.Size = new System.Drawing.Size(1177, 381);
            this.tpItensRessupReceb.TabIndex = 1;
            this.tpItensRessupReceb.Text = "Receber Itens";
            this.tpItensRessupReceb.UseVisualStyleBackColor = true;
            // 
            // groupBox15
            // 
            this.groupBox15.Controls.Add(this.gItensRecebTransfRessup);
            this.groupBox15.Controls.Add(this.panel21);
            this.groupBox15.Dock = System.Windows.Forms.DockStyle.Fill;
            this.groupBox15.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.groupBox15.Location = new System.Drawing.Point(4, 4);
            this.groupBox15.Margin = new System.Windows.Forms.Padding(4);
            this.groupBox15.Name = "groupBox15";
            this.groupBox15.Padding = new System.Windows.Forms.Padding(4);
            this.groupBox15.Size = new System.Drawing.Size(1169, 373);
            this.groupBox15.TabIndex = 17;
            this.groupBox15.TabStop = false;
            this.groupBox15.Text = "Itens";
            // 
            // gItensRecebTransfRessup
            // 
            this.gItensRecebTransfRessup.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            this.gItensRecebTransfRessup.Dock = System.Windows.Forms.DockStyle.Fill;
            this.gItensRecebTransfRessup.Location = new System.Drawing.Point(4, 27);
            this.gItensRecebTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.gItensRecebTransfRessup.Name = "gItensRecebTransfRessup";
            this.gItensRecebTransfRessup.SelectionMode = System.Windows.Forms.DataGridViewSelectionMode.FullRowSelect;
            this.gItensRecebTransfRessup.Size = new System.Drawing.Size(1041, 342);
            this.gItensRecebTransfRessup.TabIndex = 34;
            this.gItensRecebTransfRessup.CellLeave += new System.Windows.Forms.DataGridViewCellEventHandler(this.gItensRecebTransfRessup_CellLeave);
            // 
            // panel21
            // 
            this.panel21.Controls.Add(this.btnRecebeTransfRessup);
            this.panel21.Dock = System.Windows.Forms.DockStyle.Right;
            this.panel21.Location = new System.Drawing.Point(1045, 27);
            this.panel21.Margin = new System.Windows.Forms.Padding(4);
            this.panel21.Name = "panel21";
            this.panel21.Size = new System.Drawing.Size(120, 342);
            this.panel21.TabIndex = 33;
            // 
            // btnRecebeTransfRessup
            // 
            this.btnRecebeTransfRessup.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Right)));
            this.btnRecebeTransfRessup.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnRecebeTransfRessup.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnRecebeTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnRecebeTransfRessup.Location = new System.Drawing.Point(4, 262);
            this.btnRecebeTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.btnRecebeTransfRessup.Name = "btnRecebeTransfRessup";
            this.btnRecebeTransfRessup.Size = new System.Drawing.Size(112, 76);
            this.btnRecebeTransfRessup.TabIndex = 32;
            this.btnRecebeTransfRessup.Text = "Receber";
            this.btnRecebeTransfRessup.UseVisualStyleBackColor = true;
            this.btnRecebeTransfRessup.Click += new System.EventHandler(this.btnRecebeTransfRessup_Click);
            // 
            // splitter9
            // 
            this.splitter9.BorderStyle = System.Windows.Forms.BorderStyle.FixedSingle;
            this.splitter9.Dock = System.Windows.Forms.DockStyle.Top;
            this.splitter9.Location = new System.Drawing.Point(0, 256);
            this.splitter9.Margin = new System.Windows.Forms.Padding(4);
            this.splitter9.Name = "splitter9";
            this.splitter9.Size = new System.Drawing.Size(1185, 7);
            this.splitter9.TabIndex = 16;
            this.splitter9.TabStop = false;
            // 
            // groupBox8
            // 
            this.groupBox8.Controls.Add(this.gCapaTransfRessup);
            this.groupBox8.Controls.Add(this.panel18);
            this.groupBox8.Dock = System.Windows.Forms.DockStyle.Top;
            this.groupBox8.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.groupBox8.Location = new System.Drawing.Point(0, 0);
            this.groupBox8.Margin = new System.Windows.Forms.Padding(4);
            this.groupBox8.Name = "groupBox8";
            this.groupBox8.Padding = new System.Windows.Forms.Padding(4);
            this.groupBox8.Size = new System.Drawing.Size(1185, 256);
            this.groupBox8.TabIndex = 0;
            this.groupBox8.TabStop = false;
            this.groupBox8.Text = "Capa";
            // 
            // gCapaTransfRessup
            // 
            this.gCapaTransfRessup.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            this.gCapaTransfRessup.ContextMenuStrip = this.menuCapaTransfRessup;
            this.gCapaTransfRessup.Dock = System.Windows.Forms.DockStyle.Fill;
            this.gCapaTransfRessup.Location = new System.Drawing.Point(4, 90);
            this.gCapaTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.gCapaTransfRessup.Name = "gCapaTransfRessup";
            this.gCapaTransfRessup.SelectionMode = System.Windows.Forms.DataGridViewSelectionMode.FullRowSelect;
            this.gCapaTransfRessup.Size = new System.Drawing.Size(1177, 162);
            this.gCapaTransfRessup.TabIndex = 7;
            this.gCapaTransfRessup.SelectionChanged += new System.EventHandler(this.gCapaTransfRessup_SelectionChanged);
            // 
            // menuCapaTransfRessup
            // 
            this.menuCapaTransfRessup.ImageScalingSize = new System.Drawing.Size(20, 20);
            this.menuCapaTransfRessup.Items.AddRange(new System.Windows.Forms.ToolStripItem[] {
            this.imprimirToolStripMenuItem2,
            this.excluirToolStripMenuItem1});
            this.menuCapaTransfRessup.Name = "menuCapaTransfRessup";
            this.menuCapaTransfRessup.Size = new System.Drawing.Size(136, 52);
            this.menuCapaTransfRessup.Opening += new System.ComponentModel.CancelEventHandler(this.menuCapaTransfRessup_Opening);
            // 
            // imprimirToolStripMenuItem2
            // 
            this.imprimirToolStripMenuItem2.DropDownItems.AddRange(new System.Windows.Forms.ToolStripItem[] {
            this.comQuantidadesToolStripMenuItem,
            this.semQuantidadesToolStripMenuItem});
            this.imprimirToolStripMenuItem2.Name = "imprimirToolStripMenuItem2";
            this.imprimirToolStripMenuItem2.Size = new System.Drawing.Size(135, 24);
            this.imprimirToolStripMenuItem2.Text = "Imprimir";
            // 
            // comQuantidadesToolStripMenuItem
            // 
            this.comQuantidadesToolStripMenuItem.Name = "comQuantidadesToolStripMenuItem";
            this.comQuantidadesToolStripMenuItem.Size = new System.Drawing.Size(203, 26);
            this.comQuantidadesToolStripMenuItem.Text = "Com Quantidades";
            this.comQuantidadesToolStripMenuItem.Click += new System.EventHandler(this.comQuantidadesToolStripMenuItem_Click);
            // 
            // semQuantidadesToolStripMenuItem
            // 
            this.semQuantidadesToolStripMenuItem.Name = "semQuantidadesToolStripMenuItem";
            this.semQuantidadesToolStripMenuItem.Size = new System.Drawing.Size(203, 26);
            this.semQuantidadesToolStripMenuItem.Text = "Sem Quantidades";
            this.semQuantidadesToolStripMenuItem.Click += new System.EventHandler(this.semQuantidadesToolStripMenuItem_Click);
            // 
            // excluirToolStripMenuItem1
            // 
            this.excluirToolStripMenuItem1.Name = "excluirToolStripMenuItem1";
            this.excluirToolStripMenuItem1.Size = new System.Drawing.Size(135, 24);
            this.excluirToolStripMenuItem1.Text = "Excluir";
            this.excluirToolStripMenuItem1.Click += new System.EventHandler(this.excluirToolStripMenuItem1_Click);
            // 
            // panel18
            // 
            this.panel18.Controls.Add(this.cbEncerradasTransfRessup);
            this.panel18.Controls.Add(this.btnNovoTransfRessup);
            this.panel18.Controls.Add(this.groupBox11);
            this.panel18.Controls.Add(this.btnFiltrarTransfRessup);
            this.panel18.Controls.Add(this.txtDocumento);
            this.panel18.Controls.Add(this.label51);
            this.panel18.Dock = System.Windows.Forms.DockStyle.Top;
            this.panel18.Location = new System.Drawing.Point(4, 27);
            this.panel18.Margin = new System.Windows.Forms.Padding(4);
            this.panel18.Name = "panel18";
            this.panel18.Size = new System.Drawing.Size(1177, 63);
            this.panel18.TabIndex = 6;
            // 
            // cbEncerradasTransfRessup
            // 
            this.cbEncerradasTransfRessup.AutoSize = true;
            this.cbEncerradasTransfRessup.Location = new System.Drawing.Point(556, 28);
            this.cbEncerradasTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.cbEncerradasTransfRessup.Name = "cbEncerradasTransfRessup";
            this.cbEncerradasTransfRessup.Size = new System.Drawing.Size(134, 29);
            this.cbEncerradasTransfRessup.TabIndex = 7;
            this.cbEncerradasTransfRessup.Text = "Encerradas";
            this.cbEncerradasTransfRessup.UseVisualStyleBackColor = true;
            // 
            // btnNovoTransfRessup
            // 
            this.btnNovoTransfRessup.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.btnNovoTransfRessup.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnNovoTransfRessup.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnNovoTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnNovoTransfRessup.Location = new System.Drawing.Point(1086, 28);
            this.btnNovoTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.btnNovoTransfRessup.Name = "btnNovoTransfRessup";
            this.btnNovoTransfRessup.Size = new System.Drawing.Size(89, 32);
            this.btnNovoTransfRessup.TabIndex = 6;
            this.btnNovoTransfRessup.Text = "Novo";
            this.btnNovoTransfRessup.UseVisualStyleBackColor = true;
            this.btnNovoTransfRessup.Click += new System.EventHandler(this.btnNovoTransfRessup_Click);
            // 
            // groupBox11
            // 
            this.groupBox11.Controls.Add(this.rbEnviar);
            this.groupBox11.Controls.Add(this.rbReceber);
            this.groupBox11.Location = new System.Drawing.Point(4, 10);
            this.groupBox11.Margin = new System.Windows.Forms.Padding(4);
            this.groupBox11.Name = "groupBox11";
            this.groupBox11.Padding = new System.Windows.Forms.Padding(4);
            this.groupBox11.Size = new System.Drawing.Size(324, 50);
            this.groupBox11.TabIndex = 4;
            this.groupBox11.TabStop = false;
            this.groupBox11.Text = "Tipo";
            // 
            // rbEnviar
            // 
            this.rbEnviar.AutoSize = true;
            this.rbEnviar.Checked = true;
            this.rbEnviar.Location = new System.Drawing.Point(48, 16);
            this.rbEnviar.Margin = new System.Windows.Forms.Padding(4);
            this.rbEnviar.Name = "rbEnviar";
            this.rbEnviar.Size = new System.Drawing.Size(88, 29);
            this.rbEnviar.TabIndex = 0;
            this.rbEnviar.TabStop = true;
            this.rbEnviar.Text = "Enviar";
            this.rbEnviar.UseVisualStyleBackColor = true;
            this.rbEnviar.CheckedChanged += new System.EventHandler(this.rbEnviar_CheckedChanged);
            // 
            // rbReceber
            // 
            this.rbReceber.AutoSize = true;
            this.rbReceber.Location = new System.Drawing.Point(163, 16);
            this.rbReceber.Margin = new System.Windows.Forms.Padding(4);
            this.rbReceber.Name = "rbReceber";
            this.rbReceber.Size = new System.Drawing.Size(106, 29);
            this.rbReceber.TabIndex = 1;
            this.rbReceber.Text = "Receber";
            this.rbReceber.UseVisualStyleBackColor = true;
            this.rbReceber.CheckedChanged += new System.EventHandler(this.rbReceber_CheckedChanged);
            // 
            // btnFiltrarTransfRessup
            // 
            this.btnFiltrarTransfRessup.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnFiltrarTransfRessup.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnFiltrarTransfRessup.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnFiltrarTransfRessup.Location = new System.Drawing.Point(716, 26);
            this.btnFiltrarTransfRessup.Margin = new System.Windows.Forms.Padding(4);
            this.btnFiltrarTransfRessup.Name = "btnFiltrarTransfRessup";
            this.btnFiltrarTransfRessup.Size = new System.Drawing.Size(147, 32);
            this.btnFiltrarTransfRessup.TabIndex = 5;
            this.btnFiltrarTransfRessup.Text = "Filtrar";
            this.btnFiltrarTransfRessup.UseVisualStyleBackColor = true;
            this.btnFiltrarTransfRessup.Click += new System.EventHandler(this.btnFiltrarTransfRessup_Click);
            // 
            // txtDocumento
            // 
            this.txtDocumento.Location = new System.Drawing.Point(355, 27);
            this.txtDocumento.Margin = new System.Windows.Forms.Padding(4);
            this.txtDocumento.Name = "txtDocumento";
            this.txtDocumento.Size = new System.Drawing.Size(176, 30);
            this.txtDocumento.TabIndex = 2;
            // 
            // label51
            // 
            this.label51.AutoSize = true;
            this.label51.Location = new System.Drawing.Point(349, 1);
            this.label51.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label51.Name = "label51";
            this.label51.Size = new System.Drawing.Size(112, 25);
            this.label51.TabIndex = 3;
            this.label51.Text = "Documento";
            // 
            // splitter6
            // 
            this.splitter6.BorderStyle = System.Windows.Forms.BorderStyle.FixedSingle;
            this.splitter6.Location = new System.Drawing.Point(321, 4);
            this.splitter6.Margin = new System.Windows.Forms.Padding(4);
            this.splitter6.Name = "splitter6";
            this.splitter6.Size = new System.Drawing.Size(7, 675);
            this.splitter6.TabIndex = 20;
            this.splitter6.TabStop = false;
            // 
            // groupBox16
            // 
            this.groupBox16.Controls.Add(this.gRessuprimentos2);
            this.groupBox16.Dock = System.Windows.Forms.DockStyle.Left;
            this.groupBox16.Font = new System.Drawing.Font("Microsoft Sans Serif", 10F);
            this.groupBox16.Location = new System.Drawing.Point(4, 4);
            this.groupBox16.Margin = new System.Windows.Forms.Padding(4);
            this.groupBox16.Name = "groupBox16";
            this.groupBox16.Padding = new System.Windows.Forms.Padding(4);
            this.groupBox16.Size = new System.Drawing.Size(317, 675);
            this.groupBox16.TabIndex = 19;
            this.groupBox16.TabStop = false;
            this.groupBox16.Text = "Itens de Ressuprimento";
            // 
            // gRessuprimentos2
            // 
            this.gRessuprimentos2.AllowUserToAddRows = false;
            this.gRessuprimentos2.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            this.gRessuprimentos2.Dock = System.Windows.Forms.DockStyle.Fill;
            this.gRessuprimentos2.Location = new System.Drawing.Point(4, 23);
            this.gRessuprimentos2.Margin = new System.Windows.Forms.Padding(4);
            this.gRessuprimentos2.MultiSelect = false;
            this.gRessuprimentos2.Name = "gRessuprimentos2";
            this.gRessuprimentos2.ReadOnly = true;
            this.gRessuprimentos2.SelectionMode = System.Windows.Forms.DataGridViewSelectionMode.FullRowSelect;
            this.gRessuprimentos2.Size = new System.Drawing.Size(309, 648);
            this.gRessuprimentos2.TabIndex = 12;
            this.gRessuprimentos2.SelectionChanged += new System.EventHandler(this.gRessuprimentos2_SelectionChanged);
            // 
            // tpProduto
            // 
            this.tpProduto.Controls.Add(this.tabProduto);
            this.tpProduto.Location = new System.Drawing.Point(4, 25);
            this.tpProduto.Margin = new System.Windows.Forms.Padding(4);
            this.tpProduto.Name = "tpProduto";
            this.tpProduto.Padding = new System.Windows.Forms.Padding(4);
            this.tpProduto.Size = new System.Drawing.Size(1549, 757);
            this.tpProduto.TabIndex = 3;
            this.tpProduto.Text = "Produto";
            this.tpProduto.UseVisualStyleBackColor = true;
            // 
            // tabProduto
            // 
            this.tabProduto.Controls.Add(this.tpListaMat);
            this.tabProduto.Dock = System.Windows.Forms.DockStyle.Fill;
            this.tabProduto.Location = new System.Drawing.Point(4, 4);
            this.tabProduto.Margin = new System.Windows.Forms.Padding(4);
            this.tabProduto.Name = "tabProduto";
            this.tabProduto.SelectedIndex = 0;
            this.tabProduto.Size = new System.Drawing.Size(1541, 749);
            this.tabProduto.TabIndex = 0;
            // 
            // tpListaMat
            // 
            this.tpListaMat.Controls.Add(this.groupBox6);
            this.tpListaMat.Controls.Add(this.splitter10);
            this.tpListaMat.Controls.Add(this.groupBox17);
            this.tpListaMat.Controls.Add(this.splitter5);
            this.tpListaMat.Controls.Add(this.groupBox18);
            this.tpListaMat.Controls.Add(this.panel16);
            this.tpListaMat.Location = new System.Drawing.Point(4, 25);
            this.tpListaMat.Margin = new System.Windows.Forms.Padding(4);
            this.tpListaMat.Name = "tpListaMat";
            this.tpListaMat.Padding = new System.Windows.Forms.Padding(4);
            this.tpListaMat.Size = new System.Drawing.Size(1533, 720);
            this.tpListaMat.TabIndex = 0;
            this.tpListaMat.Text = "Lista de Materiais";
            this.tpListaMat.UseVisualStyleBackColor = true;
            // 
            // groupBox6
            // 
            this.groupBox6.Controls.Add(this.gProcesso);
            this.groupBox6.Dock = System.Windows.Forms.DockStyle.Fill;
            this.groupBox6.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.groupBox6.Location = new System.Drawing.Point(4, 485);
            this.groupBox6.Margin = new System.Windows.Forms.Padding(4);
            this.groupBox6.Name = "groupBox6";
            this.groupBox6.Padding = new System.Windows.Forms.Padding(4);
            this.groupBox6.Size = new System.Drawing.Size(1525, 231);
            this.groupBox6.TabIndex = 4;
            this.groupBox6.TabStop = false;
            this.groupBox6.Text = "Processo";
            // 
            // gProcesso
            // 
            this.gProcesso.AllowUserToAddRows = false;
            this.gProcesso.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            this.gProcesso.Dock = System.Windows.Forms.DockStyle.Fill;
            this.gProcesso.Location = new System.Drawing.Point(4, 27);
            this.gProcesso.Margin = new System.Windows.Forms.Padding(4);
            this.gProcesso.MultiSelect = false;
            this.gProcesso.Name = "gProcesso";
            this.gProcesso.ReadOnly = true;
            this.gProcesso.SelectionMode = System.Windows.Forms.DataGridViewSelectionMode.FullRowSelect;
            this.gProcesso.Size = new System.Drawing.Size(1517, 200);
            this.gProcesso.TabIndex = 4;
            // 
            // splitter10
            // 
            this.splitter10.Dock = System.Windows.Forms.DockStyle.Top;
            this.splitter10.Location = new System.Drawing.Point(4, 478);
            this.splitter10.Margin = new System.Windows.Forms.Padding(4);
            this.splitter10.Name = "splitter10";
            this.splitter10.Size = new System.Drawing.Size(1525, 7);
            this.splitter10.TabIndex = 9;
            this.splitter10.TabStop = false;
            // 
            // groupBox17
            // 
            this.groupBox17.Controls.Add(this.gListaMateriais);
            this.groupBox17.Dock = System.Windows.Forms.DockStyle.Top;
            this.groupBox17.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.groupBox17.Location = new System.Drawing.Point(4, 249);
            this.groupBox17.Margin = new System.Windows.Forms.Padding(4);
            this.groupBox17.Name = "groupBox17";
            this.groupBox17.Padding = new System.Windows.Forms.Padding(4);
            this.groupBox17.Size = new System.Drawing.Size(1525, 229);
            this.groupBox17.TabIndex = 7;
            this.groupBox17.TabStop = false;
            this.groupBox17.Text = "Composição";
            // 
            // gListaMateriais
            // 
            this.gListaMateriais.AllowUserToAddRows = false;
            this.gListaMateriais.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            this.gListaMateriais.Dock = System.Windows.Forms.DockStyle.Fill;
            this.gListaMateriais.Location = new System.Drawing.Point(4, 27);
            this.gListaMateriais.Margin = new System.Windows.Forms.Padding(4);
            this.gListaMateriais.MultiSelect = false;
            this.gListaMateriais.Name = "gListaMateriais";
            this.gListaMateriais.ReadOnly = true;
            this.gListaMateriais.SelectionMode = System.Windows.Forms.DataGridViewSelectionMode.FullRowSelect;
            this.gListaMateriais.Size = new System.Drawing.Size(1517, 198);
            this.gListaMateriais.TabIndex = 3;
            // 
            // splitter5
            // 
            this.splitter5.Dock = System.Windows.Forms.DockStyle.Top;
            this.splitter5.Location = new System.Drawing.Point(4, 242);
            this.splitter5.Margin = new System.Windows.Forms.Padding(4);
            this.splitter5.Name = "splitter5";
            this.splitter5.Size = new System.Drawing.Size(1525, 7);
            this.splitter5.TabIndex = 5;
            this.splitter5.TabStop = false;
            // 
            // groupBox18
            // 
            this.groupBox18.Controls.Add(this.gPlanoSum);
            this.groupBox18.Dock = System.Windows.Forms.DockStyle.Top;
            this.groupBox18.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.groupBox18.Location = new System.Drawing.Point(4, 99);
            this.groupBox18.Margin = new System.Windows.Forms.Padding(4);
            this.groupBox18.Name = "groupBox18";
            this.groupBox18.Padding = new System.Windows.Forms.Padding(4);
            this.groupBox18.Size = new System.Drawing.Size(1525, 143);
            this.groupBox18.TabIndex = 8;
            this.groupBox18.TabStop = false;
            this.groupBox18.Text = "Plano Sumarizado";
            // 
            // gPlanoSum
            // 
            this.gPlanoSum.AllowUserToAddRows = false;
            this.gPlanoSum.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            this.gPlanoSum.Dock = System.Windows.Forms.DockStyle.Fill;
            this.gPlanoSum.Location = new System.Drawing.Point(4, 27);
            this.gPlanoSum.Margin = new System.Windows.Forms.Padding(4);
            this.gPlanoSum.MultiSelect = false;
            this.gPlanoSum.Name = "gPlanoSum";
            this.gPlanoSum.ReadOnly = true;
            this.gPlanoSum.SelectionMode = System.Windows.Forms.DataGridViewSelectionMode.FullRowSelect;
            this.gPlanoSum.Size = new System.Drawing.Size(1517, 112);
            this.gPlanoSum.TabIndex = 6;
            // 
            // panel16
            // 
            this.panel16.Controls.Add(this.lblComposicaoLM);
            this.panel16.Controls.Add(this.btnComposicaoLM);
            this.panel16.Controls.Add(this.txtComposicaoLM);
            this.panel16.Controls.Add(this.label38);
            this.panel16.Controls.Add(this.btnFiltrarLM);
            this.panel16.Controls.Add(this.lblProdutoLM);
            this.panel16.Controls.Add(this.btnProdutoLM);
            this.panel16.Controls.Add(this.label40);
            this.panel16.Controls.Add(this.txtProdutoLM);
            this.panel16.Dock = System.Windows.Forms.DockStyle.Top;
            this.panel16.Location = new System.Drawing.Point(4, 4);
            this.panel16.Margin = new System.Windows.Forms.Padding(4);
            this.panel16.Name = "panel16";
            this.panel16.Size = new System.Drawing.Size(1525, 95);
            this.panel16.TabIndex = 1;
            // 
            // lblComposicaoLM
            // 
            this.lblComposicaoLM.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblComposicaoLM.Enabled = false;
            this.lblComposicaoLM.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblComposicaoLM.Location = new System.Drawing.Point(295, 48);
            this.lblComposicaoLM.Margin = new System.Windows.Forms.Padding(4);
            this.lblComposicaoLM.Name = "lblComposicaoLM";
            this.lblComposicaoLM.Size = new System.Drawing.Size(668, 30);
            this.lblComposicaoLM.TabIndex = 19;
            // 
            // btnComposicaoLM
            // 
            this.btnComposicaoLM.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnComposicaoLM.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnComposicaoLM.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnComposicaoLM.Location = new System.Drawing.Point(241, 48);
            this.btnComposicaoLM.Margin = new System.Windows.Forms.Padding(4);
            this.btnComposicaoLM.Name = "btnComposicaoLM";
            this.btnComposicaoLM.Size = new System.Drawing.Size(45, 32);
            this.btnComposicaoLM.TabIndex = 17;
            this.btnComposicaoLM.Text = "...";
            this.btnComposicaoLM.UseVisualStyleBackColor = true;
            this.btnComposicaoLM.Click += new System.EventHandler(this.btnComposicaoLM_Click);
            // 
            // txtComposicaoLM
            // 
            this.txtComposicaoLM.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtComposicaoLM.Location = new System.Drawing.Point(153, 48);
            this.txtComposicaoLM.Margin = new System.Windows.Forms.Padding(4);
            this.txtComposicaoLM.Name = "txtComposicaoLM";
            this.txtComposicaoLM.Size = new System.Drawing.Size(88, 30);
            this.txtComposicaoLM.TabIndex = 16;
            this.txtComposicaoLM.Leave += new System.EventHandler(this.txtComposicaoLM_Leave);
            // 
            // label38
            // 
            this.label38.AutoSize = true;
            this.label38.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label38.Location = new System.Drawing.Point(13, 52);
            this.label38.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label38.Name = "label38";
            this.label38.Size = new System.Drawing.Size(122, 25);
            this.label38.TabIndex = 18;
            this.label38.Text = "Composição";
            // 
            // btnFiltrarLM
            // 
            this.btnFiltrarLM.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.btnFiltrarLM.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnFiltrarLM.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnFiltrarLM.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnFiltrarLM.Location = new System.Drawing.Point(970, 48);
            this.btnFiltrarLM.Margin = new System.Windows.Forms.Padding(4);
            this.btnFiltrarLM.Name = "btnFiltrarLM";
            this.btnFiltrarLM.Size = new System.Drawing.Size(147, 32);
            this.btnFiltrarLM.TabIndex = 3;
            this.btnFiltrarLM.Text = "Filtrar";
            this.btnFiltrarLM.UseVisualStyleBackColor = true;
            this.btnFiltrarLM.Click += new System.EventHandler(this.btnFiltrarLM_Click);
            // 
            // lblProdutoLM
            // 
            this.lblProdutoLM.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblProdutoLM.Enabled = false;
            this.lblProdutoLM.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblProdutoLM.Location = new System.Drawing.Point(295, 5);
            this.lblProdutoLM.Margin = new System.Windows.Forms.Padding(4);
            this.lblProdutoLM.Name = "lblProdutoLM";
            this.lblProdutoLM.Size = new System.Drawing.Size(821, 30);
            this.lblProdutoLM.TabIndex = 12;
            // 
            // btnProdutoLM
            // 
            this.btnProdutoLM.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnProdutoLM.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnProdutoLM.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnProdutoLM.Location = new System.Drawing.Point(241, 5);
            this.btnProdutoLM.Margin = new System.Windows.Forms.Padding(4);
            this.btnProdutoLM.Name = "btnProdutoLM";
            this.btnProdutoLM.Size = new System.Drawing.Size(45, 32);
            this.btnProdutoLM.TabIndex = 6;
            this.btnProdutoLM.Text = "...";
            this.btnProdutoLM.UseVisualStyleBackColor = true;
            this.btnProdutoLM.Click += new System.EventHandler(this.btnProdutoLM_Click);
            // 
            // label40
            // 
            this.label40.AutoSize = true;
            this.label40.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label40.Location = new System.Drawing.Point(13, 9);
            this.label40.Margin = new System.Windows.Forms.Padding(4, 0, 4, 0);
            this.label40.Name = "label40";
            this.label40.Size = new System.Drawing.Size(80, 25);
            this.label40.TabIndex = 10;
            this.label40.Text = "Produto";
            // 
            // txtProdutoLM
            // 
            this.txtProdutoLM.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtProdutoLM.Location = new System.Drawing.Point(153, 5);
            this.txtProdutoLM.Margin = new System.Windows.Forms.Padding(4);
            this.txtProdutoLM.Name = "txtProdutoLM";
            this.txtProdutoLM.Size = new System.Drawing.Size(88, 30);
            this.txtProdutoLM.TabIndex = 2;
            this.txtProdutoLM.Leave += new System.EventHandler(this.txtProdutoLM_Leave);
            // 
            // menuPrincipal
            // 
            this.menuPrincipal.ImageScalingSize = new System.Drawing.Size(20, 20);
            this.menuPrincipal.Items.AddRange(new System.Windows.Forms.ToolStripItem[] {
            this.menuToolStripMenuItem});
            this.menuPrincipal.Location = new System.Drawing.Point(0, 0);
            this.menuPrincipal.Name = "menuPrincipal";
            this.menuPrincipal.Padding = new System.Windows.Forms.Padding(8, 2, 0, 2);
            this.menuPrincipal.Size = new System.Drawing.Size(1557, 28);
            this.menuPrincipal.TabIndex = 10;
            this.menuPrincipal.Text = "menuStrip1";
            // 
            // menuToolStripMenuItem
            // 
            this.menuToolStripMenuItem.DropDownItems.AddRange(new System.Windows.Forms.ToolStripItem[] {
            this.relatóriosToolStripMenuItem,
            this.listagemToolStripMenuItem});
            this.menuToolStripMenuItem.Name = "menuToolStripMenuItem";
            this.menuToolStripMenuItem.Size = new System.Drawing.Size(58, 24);
            this.menuToolStripMenuItem.Text = "Menu";
            // 
            // relatóriosToolStripMenuItem
            // 
            this.relatóriosToolStripMenuItem.DropDownItems.AddRange(new System.Windows.Forms.ToolStripItem[] {
            this.produtividadeToolStripMenuItem});
            this.relatóriosToolStripMenuItem.Name = "relatóriosToolStripMenuItem";
            this.relatóriosToolStripMenuItem.Size = new System.Drawing.Size(151, 26);
            this.relatóriosToolStripMenuItem.Text = "Relatórios";
            // 
            // produtividadeToolStripMenuItem
            // 
            this.produtividadeToolStripMenuItem.Name = "produtividadeToolStripMenuItem";
            this.produtividadeToolStripMenuItem.Size = new System.Drawing.Size(177, 26);
            this.produtividadeToolStripMenuItem.Text = "Produtividade";
            this.produtividadeToolStripMenuItem.Click += new System.EventHandler(this.produtividadeToolStripMenuItem_Click);
            // 
            // listagemToolStripMenuItem
            // 
            this.listagemToolStripMenuItem.DropDownItems.AddRange(new System.Windows.Forms.ToolStripItem[] {
            this.produtividadeToolStripMenuItem1,
            this.paradasToolStripMenuItem});
            this.listagemToolStripMenuItem.Name = "listagemToolStripMenuItem";
            this.listagemToolStripMenuItem.Size = new System.Drawing.Size(151, 26);
            this.listagemToolStripMenuItem.Text = "Listagem";
            this.listagemToolStripMenuItem.Visible = false;
            // 
            // produtividadeToolStripMenuItem1
            // 
            this.produtividadeToolStripMenuItem1.Name = "produtividadeToolStripMenuItem1";
            this.produtividadeToolStripMenuItem1.Size = new System.Drawing.Size(177, 26);
            this.produtividadeToolStripMenuItem1.Text = "Produtividade";
            this.produtividadeToolStripMenuItem1.Click += new System.EventHandler(this.produtividadeToolStripMenuItem1_Click);
            // 
            // paradasToolStripMenuItem
            // 
            this.paradasToolStripMenuItem.Name = "paradasToolStripMenuItem";
            this.paradasToolStripMenuItem.Size = new System.Drawing.Size(177, 26);
            this.paradasToolStripMenuItem.Text = "Paradas";
            this.paradasToolStripMenuItem.Click += new System.EventHandler(this.paradasToolStripMenuItem_Click);
            // 
            // panel15
            // 
            this.panel15.Controls.Add(this.tabControl1);
            this.panel15.Dock = System.Windows.Forms.DockStyle.Fill;
            this.panel15.Location = new System.Drawing.Point(0, 28);
            this.panel15.Margin = new System.Windows.Forms.Padding(4);
            this.panel15.Name = "panel15";
            this.panel15.Size = new System.Drawing.Size(1557, 786);
            this.panel15.TabIndex = 11;
            // 
            // frmPrincipal
            // 
            this.AutoScaleDimensions = new System.Drawing.SizeF(8F, 16F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.BackColor = System.Drawing.Color.White;
            this.ClientSize = new System.Drawing.Size(1557, 814);
            this.Controls.Add(this.panel15);
            this.Controls.Add(this.menuPrincipal);
            this.Icon = ((System.Drawing.Icon)(resources.GetObject("$this.Icon")));
            this.MainMenuStrip = this.menuPrincipal;
            this.Margin = new System.Windows.Forms.Padding(4);
            this.Name = "frmPrincipal";
            this.Text = "Principal";
            this.WindowState = System.Windows.Forms.FormWindowState.Maximized;
            this.Shown += new System.EventHandler(this.frmPrincipal_Shown);
            this.KeyDown += new System.Windows.Forms.KeyEventHandler(this.frmPrincipal_KeyDown);
            ((System.ComponentModel.ISupportInitialize)(this.gFila)).EndInit();
            this.mnOrdensFila.ResumeLayout(false);
            this.panel1.ResumeLayout(false);
            this.panel1.PerformLayout();
            this.panel2.ResumeLayout(false);
            this.pnOperacoes.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.gOperacoes)).EndInit();
            this.panel10.ResumeLayout(false);
            this.panel10.PerformLayout();
            this.pnCiclosProdutivos.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.gCiclosProdutivos)).EndInit();
            this.panel24.ResumeLayout(false);
            this.panel24.PerformLayout();
            this.pnItensFaltantes.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.gBatentes)).EndInit();
            this.panel7.ResumeLayout(false);
            this.panel7.PerformLayout();
            this.pnOrdensFila.ResumeLayout(false);
            this.panel6.ResumeLayout(false);
            this.panel6.PerformLayout();
            this.groupBox2.ResumeLayout(false);
            this.groupBox2.PerformLayout();
            this.panel4.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.gAbertas)).EndInit();
            this.mnOrdensAb.ResumeLayout(false);
            this.groupBox20.ResumeLayout(false);
            this.groupBox20.PerformLayout();
            this.groupBox19.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.pimgFotoProdOrdAb)).EndInit();
            this.panel5.ResumeLayout(false);
            this.panel5.PerformLayout();
            this.groupBox1.ResumeLayout(false);
            this.groupBox1.PerformLayout();
            this.tabControl1.ResumeLayout(false);
            this.tpApontamento.ResumeLayout(false);
            this.pnOrdensAlocadas.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.gAlocadas)).EndInit();
            this.panel8.ResumeLayout(false);
            this.panel8.PerformLayout();
            this.tabPage1.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.gOrdensApontadas)).EndInit();
            this.mnOrdensENC.ResumeLayout(false);
            this.panel13.ResumeLayout(false);
            this.panel13.PerformLayout();
            this.tpEstoque.ResumeLayout(false);
            this.tabControl2.ResumeLayout(false);
            this.tpSaldo.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.gSaldoEstoque)).EndInit();
            this.menuEstoque.ResumeLayout(false);
            this.groupBox4.ResumeLayout(false);
            this.groupBox4.PerformLayout();
            this.groupBox5.ResumeLayout(false);
            this.groupBox5.PerformLayout();
            this.groupBox3.ResumeLayout(false);
            this.groupBox3.PerformLayout();
            this.panel11.ResumeLayout(false);
            this.panel11.PerformLayout();
            this.tpKardex.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.gKardex)).EndInit();
            this.panel12.ResumeLayout(false);
            this.panel12.PerformLayout();
            this.tpMovimentoEstoque.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.gMovimentos)).EndInit();
            this.panel14.ResumeLayout(false);
            this.panel14.PerformLayout();
            this.tabRessuprimento.ResumeLayout(false);
            this.tabRessuprimentoDet.ResumeLayout(false);
            this.tpRessuprimentoDet.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.gRessuprimento)).EndInit();
            this.panel17.ResumeLayout(false);
            this.panel17.PerformLayout();
            this.groupBox7.ResumeLayout(false);
            this.groupBox7.PerformLayout();
            this.groupBox10.ResumeLayout(false);
            this.groupBox10.PerformLayout();
            this.groupBox9.ResumeLayout(false);
            this.groupBox9.PerformLayout();
            this.tpRessuprimentoTransf.ResumeLayout(false);
            this.panel22.ResumeLayout(false);
            this.tcItensRessup.ResumeLayout(false);
            this.tpItensRessupEnvia.ResumeLayout(false);
            this.groupBox12.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.gItensEnvioTransfRessup)).EndInit();
            this.mnItemEnvioTransfRessup.ResumeLayout(false);
            this.panel20.ResumeLayout(false);
            this.panel19.ResumeLayout(false);
            this.panel19.PerformLayout();
            this.groupBox14.ResumeLayout(false);
            this.groupBox14.PerformLayout();
            this.groupBox13.ResumeLayout(false);
            this.groupBox13.PerformLayout();
            this.tpItensRessupReceb.ResumeLayout(false);
            this.groupBox15.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.gItensRecebTransfRessup)).EndInit();
            this.panel21.ResumeLayout(false);
            this.groupBox8.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.gCapaTransfRessup)).EndInit();
            this.menuCapaTransfRessup.ResumeLayout(false);
            this.panel18.ResumeLayout(false);
            this.panel18.PerformLayout();
            this.groupBox11.ResumeLayout(false);
            this.groupBox11.PerformLayout();
            this.groupBox16.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.gRessuprimentos2)).EndInit();
            this.tpProduto.ResumeLayout(false);
            this.tabProduto.ResumeLayout(false);
            this.tpListaMat.ResumeLayout(false);
            this.groupBox6.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.gProcesso)).EndInit();
            this.groupBox17.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.gListaMateriais)).EndInit();
            this.groupBox18.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.gPlanoSum)).EndInit();
            this.panel16.ResumeLayout(false);
            this.panel16.PerformLayout();
            this.menuPrincipal.ResumeLayout(false);
            this.menuPrincipal.PerformLayout();
            this.panel15.ResumeLayout(false);
            this.ResumeLayout(false);
            this.PerformLayout();

        }

        #endregion

        private System.Windows.Forms.Timer tmrPrincipal;
        private System.Windows.Forms.DataGridView gFila;
        private System.Windows.Forms.Panel panel1;
        private System.Windows.Forms.Panel panel2;
        private System.Windows.Forms.Panel pnOrdensFila;
        private System.Windows.Forms.Panel panel4;
        private System.Windows.Forms.DataGridView gAbertas;
        private System.Windows.Forms.Label label1;
        private System.Windows.Forms.ComboBox cmbCentros;
        private System.Windows.Forms.Panel panel5;
        private System.Windows.Forms.Panel panel6;
        private System.Windows.Forms.Label label4;
        private System.Windows.Forms.Label label3;
        private System.Windows.Forms.ContextMenuStrip mnOrdensAb;
        private System.Windows.Forms.ToolStripMenuItem imprimirToolStripMenuItem;
        private System.Windows.Forms.ContextMenuStrip mnOrdensFila;
        private System.Windows.Forms.ToolStripMenuItem abrirOrdemToolStripMenuItem;
        private System.Windows.Forms.Button btnAtualizar;
        private System.Windows.Forms.Panel panel7;
        private System.Windows.Forms.Label label5;
        private System.Windows.Forms.Panel pnItensFaltantes;
        private System.Windows.Forms.Panel pnOperacoes;
        private System.Windows.Forms.ComboBox cmbOperacoes;
        private System.Windows.Forms.Label label6;
        private System.Windows.Forms.DataGridView gOperacoes;
        private System.Windows.Forms.Panel panel10;
        private System.Windows.Forms.Label label2;
        private System.Windows.Forms.ToolStripSeparator toolStripMenuItem1;
        private System.Windows.Forms.ToolStripMenuItem encerrarAOrdemToolStripMenuItem;
        private System.Windows.Forms.ToolStripMenuItem apontarQuantidadeToolStripMenuItem;
        private System.Windows.Forms.DataGridView gBatentes;
        private System.Windows.Forms.GroupBox groupBox1;
        private System.Windows.Forms.TextBox txtProduto;
        private System.Windows.Forms.Label label8;
        private System.Windows.Forms.TextBox txtOrdem;
        private System.Windows.Forms.Label label7;
        private System.Windows.Forms.GroupBox groupBox2;
        private System.Windows.Forms.TextBox txtProdutoFila;
        private System.Windows.Forms.Label label9;
        private System.Windows.Forms.TextBox txtOrdemFila;
        private System.Windows.Forms.Label label10;
        private System.Windows.Forms.ToolStripMenuItem criarOrdemToolStripMenuItem;
        private System.Windows.Forms.ToolStripMenuItem excluirOrdemToolStripMenuItem;
        private System.Windows.Forms.Splitter splitter3;
        private System.Windows.Forms.TabControl tabControl1;
        private System.Windows.Forms.TabPage tpApontamento;
        private System.Windows.Forms.TabPage tpEstatisticas;
        private System.Windows.Forms.DataGridView gEstatisticas;
        private System.Windows.Forms.FlowLayoutPanel flpRelogios;
        private System.Windows.Forms.TabControl tcEstatisticas;
        private System.Windows.Forms.TabPage tpDesempenho;
        private System.Windows.Forms.TabPage tpParadas;
        private System.Windows.Forms.Panel pnParadasTopo;
        private System.Windows.Forms.Label lblParadasTitulo;
        private System.Windows.Forms.Button btnAtualizarParadas;
        private System.Windows.Forms.DataGridView gParadas;
        private System.Windows.Forms.Splitter splParadas;
        private System.Windows.Forms.Panel pnParadasGraficos;
        private System.Windows.Forms.DataVisualization.Charting.Chart chParadasMotivo;
        private System.Windows.Forms.Splitter splParadasGraf;
        private System.Windows.Forms.DataVisualization.Charting.Chart chParadasCT;
        private System.Windows.Forms.Panel pnEstatTopo;
        private System.Windows.Forms.Button btnAtualizarEstat;
        private System.Windows.Forms.Label lblEstatTitulo;
        private System.Windows.Forms.Splitter splEstatisticas;
        private System.Windows.Forms.Splitter splitter2;
        private System.Windows.Forms.Splitter splitter1;
        private System.Windows.Forms.TabPage tpEstoque;
        private System.Windows.Forms.Panel panel11;
        private System.Windows.Forms.TextBox lblELocalizacao;
        private System.Windows.Forms.Button btnELocalizacao;
        private System.Windows.Forms.Label label13;
        private System.Windows.Forms.TextBox txtELocalizacao;
        private System.Windows.Forms.TextBox lblEAlmoxarifado;
        private System.Windows.Forms.Button btnEAlmoxarifado;
        private System.Windows.Forms.Label label12;
        private System.Windows.Forms.TextBox txtEAlmoxarifado;
        private System.Windows.Forms.TextBox lblEProduto;
        private System.Windows.Forms.Button btnEProduto;
        private System.Windows.Forms.Label label11;
        private System.Windows.Forms.TextBox txtEProduto;
        private System.Windows.Forms.TabControl tabControl2;
        private System.Windows.Forms.TabPage tpSaldo;
        private System.Windows.Forms.Button btnEFiltrar;
        private System.Windows.Forms.TabPage tpKardex;
        private System.Windows.Forms.DataGridView gSaldoEstoque;
        private System.Windows.Forms.Splitter splitter4;
        private System.Windows.Forms.GroupBox groupBox4;
        private System.Windows.Forms.Button btnConfirmaTransf;
        private System.Windows.Forms.Label label19;
        private System.Windows.Forms.GroupBox groupBox5;
        private System.Windows.Forms.TextBox lblTLocalizacaoDest;
        private System.Windows.Forms.Label label17;
        private System.Windows.Forms.Button btnTLocalizacaoDest;
        private System.Windows.Forms.TextBox txtTLocalizacaoDest;
        private System.Windows.Forms.TextBox lblTAlmoxarifadoDest;
        private System.Windows.Forms.Label label18;
        private System.Windows.Forms.Button btnTAlmoxarifadoDest;
        private System.Windows.Forms.TextBox txtTAlmoxarifadoDest;
        private System.Windows.Forms.TextBox lblTProduto;
        private System.Windows.Forms.Button btnTProduto;
        private System.Windows.Forms.Label label14;
        private System.Windows.Forms.TextBox txtTProduto;
        private System.Windows.Forms.GroupBox groupBox3;
        private System.Windows.Forms.TextBox lblTLocalizacaoOri;
        private System.Windows.Forms.Label label16;
        private System.Windows.Forms.Button btnTLocalizacaoOri;
        private System.Windows.Forms.TextBox txtTLocalizacaoOri;
        private System.Windows.Forms.TextBox lblTAlmoxarifadoOri;
        private System.Windows.Forms.Label label15;
        private System.Windows.Forms.Button btnTAlmoxarifadoOri;
        private System.Windows.Forms.TextBox txtTAlmoxarifadoOri;
        private System.Windows.Forms.Label label20;
        private System.Windows.Forms.TextBox txtTObservacao;
        private System.Windows.Forms.TextBox txtTQtde;
        private System.Windows.Forms.Label label21;
        private System.Windows.Forms.DataGridView gKardex;
        private System.Windows.Forms.Panel panel12;
        private System.Windows.Forms.TextBox txtKDocumento;
        private System.Windows.Forms.Label label27;
        private System.Windows.Forms.DateTimePicker dtKFim;
        private System.Windows.Forms.Label label26;
        private System.Windows.Forms.DateTimePicker dtKIni;
        private System.Windows.Forms.Label label25;
        private System.Windows.Forms.Button txtKFiltrar;
        private System.Windows.Forms.TextBox lblKLocalizacao;
        private System.Windows.Forms.Button btnKLocalizacao;
        private System.Windows.Forms.Label label22;
        private System.Windows.Forms.TextBox txtKLocalizacao;
        private System.Windows.Forms.TextBox lblKAlmoxarifado;
        private System.Windows.Forms.Button btnKAlmoxarifado;
        private System.Windows.Forms.Label label23;
        private System.Windows.Forms.TextBox txtKAlmoxarifado;
        private System.Windows.Forms.TextBox lblKProduto;
        private System.Windows.Forms.Button btnKProduto;
        private System.Windows.Forms.Label label24;
        private System.Windows.Forms.TextBox txtKProduto;
        private System.Windows.Forms.TabPage tabPage1;
        private System.Windows.Forms.DataGridView gOrdensApontadas;
        private System.Windows.Forms.Panel panel13;
        private System.Windows.Forms.Button btnAptFiltrar;
        private System.Windows.Forms.DateTimePicker dtAptFim;
        private System.Windows.Forms.Label label28;
        private System.Windows.Forms.DateTimePicker dtAptIni;
        private System.Windows.Forms.Label label29;
        private System.Windows.Forms.TextBox txtAptOrdem;
        private System.Windows.Forms.Label label31;
        private System.Windows.Forms.TextBox lblAptProduto;
        private System.Windows.Forms.Button btnAptProduto;
        private System.Windows.Forms.Label label30;
        private System.Windows.Forms.TextBox txtAptProduto;
        private System.Windows.Forms.TabPage tpMovimentoEstoque;
        private System.Windows.Forms.DataGridView gMovimentos;
        private System.Windows.Forms.Panel panel14;
        private System.Windows.Forms.ComboBox cmbMMovimentacao;
        private System.Windows.Forms.Label label32;
        private System.Windows.Forms.DateTimePicker dtMFim;
        private System.Windows.Forms.Label label33;
        private System.Windows.Forms.DateTimePicker dtMIni;
        private System.Windows.Forms.Label label34;
        private System.Windows.Forms.Button btnMFiltrar;
        private System.Windows.Forms.TextBox lblMLocalizacao;
        private System.Windows.Forms.Button btnMLocalizacao;
        private System.Windows.Forms.Label label35;
        private System.Windows.Forms.TextBox txtMLocalizacao;
        private System.Windows.Forms.TextBox lblMAlmoxarifado;
        private System.Windows.Forms.Button btnMAlmoxarifado;
        private System.Windows.Forms.Label label36;
        private System.Windows.Forms.TextBox txtMAlmoxarifado;
        private System.Windows.Forms.TextBox lblMProduto;
        private System.Windows.Forms.Button btnMProduto;
        private System.Windows.Forms.Label label37;
        private System.Windows.Forms.TextBox txtMProduto;
        private System.Windows.Forms.MenuStrip menuPrincipal;
        private System.Windows.Forms.ToolStripMenuItem menuToolStripMenuItem;
        private System.Windows.Forms.ToolStripMenuItem relatóriosToolStripMenuItem;
        private System.Windows.Forms.ToolStripMenuItem produtividadeToolStripMenuItem;
        private System.Windows.Forms.Panel panel15;
        private System.Windows.Forms.TabPage tpProduto;
        private System.Windows.Forms.TabControl tabProduto;
        private System.Windows.Forms.TabPage tpListaMat;
        private System.Windows.Forms.DataGridView gListaMateriais;
        private System.Windows.Forms.Panel panel16;
        private System.Windows.Forms.Button btnFiltrarLM;
        private System.Windows.Forms.TextBox lblProdutoLM;
        private System.Windows.Forms.Button btnProdutoLM;
        private System.Windows.Forms.Label label40;
        private System.Windows.Forms.TextBox txtProdutoLM;
        private System.Windows.Forms.TextBox lblComposicaoLM;
        private System.Windows.Forms.Button btnComposicaoLM;
        private System.Windows.Forms.TextBox txtComposicaoLM;
        private System.Windows.Forms.Label label38;
        private System.Windows.Forms.GroupBox groupBox6;
        private System.Windows.Forms.DataGridView gProcesso;
        private System.Windows.Forms.Splitter splitter5;
        private System.Windows.Forms.ContextMenuStrip mnOrdensENC;
        private System.Windows.Forms.ToolStripMenuItem imprimirToolStripMenuItem1;
        private System.Windows.Forms.TabPage tabRessuprimento;
        private System.Windows.Forms.DataGridView gRessuprimento;
        private System.Windows.Forms.GroupBox groupBox7;
        private System.Windows.Forms.TextBox txtRTQtde;
        private System.Windows.Forms.Label label39;
        private System.Windows.Forms.Label label41;
        private System.Windows.Forms.TextBox txtRTObservacao;
        private System.Windows.Forms.Button button1;
        private System.Windows.Forms.Label label42;
        private System.Windows.Forms.GroupBox groupBox10;
        private System.Windows.Forms.TextBox lblRTLocalizacaoDest;
        private System.Windows.Forms.Label label43;
        private System.Windows.Forms.Button btnRTLocalizacaoDest;
        private System.Windows.Forms.TextBox txtRTLocalizacaoDest;
        private System.Windows.Forms.TextBox lblRTAlmoxarifadoDest;
        private System.Windows.Forms.Label label44;
        private System.Windows.Forms.Button btnRTAlmoxarifadoDest;
        private System.Windows.Forms.TextBox txtRTAlmoxarifadoDest;
        private System.Windows.Forms.TextBox lblRTProduto;
        private System.Windows.Forms.Button btnRTProduto;
        private System.Windows.Forms.Label label45;
        private System.Windows.Forms.TextBox txtRTProduto;
        private System.Windows.Forms.GroupBox groupBox9;
        private System.Windows.Forms.TextBox lblRTLocalizacaoOri;
        private System.Windows.Forms.Label label46;
        private System.Windows.Forms.Button btnRTLocalizacaoOri;
        private System.Windows.Forms.TextBox txtRTLocalizacaoOri;
        private System.Windows.Forms.TextBox lblRTAlmoxarifadoOri;
        private System.Windows.Forms.Label label47;
        private System.Windows.Forms.Button btnRTAlmoxarifadoOri;
        private System.Windows.Forms.TextBox txtRTAlmoxarifadoOri;
        private System.Windows.Forms.Panel panel17;
        private System.Windows.Forms.Button btnRFiltrar;
        private System.Windows.Forms.TextBox textBox13;
        private System.Windows.Forms.Button button8;
        private System.Windows.Forms.Label label48;
        private System.Windows.Forms.TextBox textBox14;
        private System.Windows.Forms.TextBox textBox15;
        private System.Windows.Forms.Button button9;
        private System.Windows.Forms.Label label49;
        private System.Windows.Forms.TextBox textBox16;
        private System.Windows.Forms.TextBox lblRProduto;
        private System.Windows.Forms.Button btnRProduto;
        private System.Windows.Forms.Label label50;
        private System.Windows.Forms.TextBox txtRProduto;
        private System.Windows.Forms.CheckBox cbDemanda;
        private System.Windows.Forms.TabControl tabRessuprimentoDet;
        private System.Windows.Forms.TabPage tpRessuprimentoDet;
        private System.Windows.Forms.Splitter splitter7;
        private System.Windows.Forms.TabPage tpRessuprimentoTransf;
        private System.Windows.Forms.GroupBox groupBox12;
        private System.Windows.Forms.DataGridView gItensEnvioTransfRessup;
        private System.Windows.Forms.Splitter splitter8;
        private System.Windows.Forms.Panel panel19;
        private System.Windows.Forms.GroupBox groupBox14;
        private System.Windows.Forms.TextBox lblLocOriTransfRessup;
        private System.Windows.Forms.Label label58;
        private System.Windows.Forms.Button btnLocOriTransfRessup;
        private System.Windows.Forms.TextBox txtLocOriTransfRessup;
        private System.Windows.Forms.TextBox lblAmxOriTransfRessup;
        private System.Windows.Forms.Label label59;
        private System.Windows.Forms.Button btnAmxOriTransfRessup;
        private System.Windows.Forms.TextBox txtAmxOriTransfRessup;
        private System.Windows.Forms.TextBox txtQtdeTransfRessup;
        private System.Windows.Forms.TextBox txtProdutoTransfRessup;
        private System.Windows.Forms.Label label52;
        private System.Windows.Forms.Label label57;
        private System.Windows.Forms.Label label53;
        private System.Windows.Forms.Button btnProdutoTransfRessup;
        private System.Windows.Forms.TextBox txtObsTransfRessup;
        private System.Windows.Forms.TextBox lblProdutoTransfRessup;
        private System.Windows.Forms.Button btnCOnfirmaTransfRessup;
        private System.Windows.Forms.GroupBox groupBox13;
        private System.Windows.Forms.TextBox lblLocDestTransfRessup;
        private System.Windows.Forms.Label label55;
        private System.Windows.Forms.Button btnLocDestTransfRessup;
        private System.Windows.Forms.TextBox txtLocDestTransfRessup;
        private System.Windows.Forms.TextBox lblAmxDestTransfRessup;
        private System.Windows.Forms.Label label56;
        private System.Windows.Forms.Button btnAmxDestTransfRessup;
        private System.Windows.Forms.TextBox txtAmxDestTransfRessup;
        private System.Windows.Forms.GroupBox groupBox8;
        private System.Windows.Forms.DataGridView gCapaTransfRessup;
        private System.Windows.Forms.Panel panel18;
        private System.Windows.Forms.GroupBox groupBox11;
        private System.Windows.Forms.RadioButton rbEnviar;
        private System.Windows.Forms.RadioButton rbReceber;
        private System.Windows.Forms.Button btnFiltrarTransfRessup;
        private System.Windows.Forms.TextBox txtDocumento;
        private System.Windows.Forms.Label label51;
        private System.Windows.Forms.Panel panel20;
        private System.Windows.Forms.Button btnEncerraTransfRessup;
        private System.Windows.Forms.TabControl tcItensRessup;
        private System.Windows.Forms.TabPage tpItensRessupEnvia;
        private System.Windows.Forms.TabPage tpItensRessupReceb;
        private System.Windows.Forms.GroupBox groupBox15;
        private System.Windows.Forms.Panel panel21;
        private System.Windows.Forms.Button btnRecebeTransfRessup;
        private System.Windows.Forms.Button btnNovoTransfRessup;
        private System.Windows.Forms.CheckBox cbEncerradasTransfRessup;
        private System.Windows.Forms.ContextMenuStrip mnItemEnvioTransfRessup;
        private System.Windows.Forms.ToolStripMenuItem excluirToolStripMenuItem;
        private System.Windows.Forms.DataGridView gItensRecebTransfRessup;
        private System.Windows.Forms.ContextMenuStrip menuCapaTransfRessup;
        private System.Windows.Forms.ToolStripMenuItem imprimirToolStripMenuItem2;
        private System.Windows.Forms.ToolStripMenuItem comQuantidadesToolStripMenuItem;
        private System.Windows.Forms.ToolStripMenuItem semQuantidadesToolStripMenuItem;
        private System.Windows.Forms.Panel panel22;
        private System.Windows.Forms.Splitter splitter9;
        private System.Windows.Forms.Splitter splitter6;
        private System.Windows.Forms.GroupBox groupBox16;
        private System.Windows.Forms.DataGridView gRessuprimentos2;
        private System.Windows.Forms.ToolStripMenuItem imprimirFichaDeInventárioToolStripMenuItem;
        private System.Windows.Forms.ContextMenuStrip menuEstoque;
        private System.Windows.Forms.TextBox txtCorFila;
        private System.Windows.Forms.Label label60;
        private System.Windows.Forms.TextBox txtCor;
        private System.Windows.Forms.Label label61;
        private System.Windows.Forms.Splitter splitter10;
        private System.Windows.Forms.GroupBox groupBox17;
        private System.Windows.Forms.GroupBox groupBox18;
        private System.Windows.Forms.DataGridView gPlanoSum;
        private System.Windows.Forms.ToolStripMenuItem excluirToolStripMenuItem1;
        private System.Windows.Forms.ToolStripMenuItem listagemToolStripMenuItem;
        private System.Windows.Forms.ToolStripMenuItem produtividadeToolStripMenuItem1;
        private System.Windows.Forms.ToolStripMenuItem paradasToolStripMenuItem;
        private System.Windows.Forms.ToolStripMenuItem ordemToolStripMenuItem;
        private System.Windows.Forms.ToolStripMenuItem eanToolStripMenuItem;
        private System.Windows.Forms.ToolStripMenuItem estoqueToolStripMenuItem;
        private System.Windows.Forms.ToolStripMenuItem seloToolStripMenuItem;
        private System.Windows.Forms.ToolStripMenuItem apontarInicioFilToolStripMenuItem;
        private System.Windows.Forms.Splitter splitter11;
        private System.Windows.Forms.Panel pnCiclosProdutivos;
        private System.Windows.Forms.DataGridView gCiclosProdutivos;
        private System.Windows.Forms.Panel panel24;
        private System.Windows.Forms.Label label54;
        private System.Windows.Forms.ComboBox cmbSetores;
        private System.Windows.Forms.Label label62;
        private System.Windows.Forms.Panel pnOrdensAlocadas;
        private System.Windows.Forms.DataGridView gAlocadas;
        private System.Windows.Forms.Panel panel8;
        private System.Windows.Forms.Label label66;
        private System.Windows.Forms.Splitter splitter12;
        private System.Windows.Forms.GroupBox groupBox19;
        private System.Windows.Forms.PictureBox pimgFotoProdOrdAb;
        private System.Windows.Forms.Button btnTelaCheia;
        private System.Windows.Forms.Button btnNovaParada;
        private System.Windows.Forms.Button btnDesfazerApt;
        private System.Windows.Forms.Label label63;
        private System.Windows.Forms.CheckBox chkOcultarCumpridas;
        private System.Windows.Forms.TextBox txtAptPedido;
        private System.Windows.Forms.Label label68;
        private System.Windows.Forms.TextBox lblAptOperador;
        private System.Windows.Forms.Button btnAptOperador;
        private System.Windows.Forms.Label label67;
        private System.Windows.Forms.TextBox txtAptOperador;
        private System.Windows.Forms.ComboBox cmbAptSetor;
        private System.Windows.Forms.Label label64;
        private System.Windows.Forms.Label label65;
        private System.Windows.Forms.ComboBox cmbAptCentroTrabalho;
        private System.Windows.Forms.Splitter splitter13;
        private System.Windows.Forms.GroupBox groupBox20;
        private System.Windows.Forms.TextBox txtNarrativa;
    }
}

