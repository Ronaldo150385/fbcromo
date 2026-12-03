namespace AcompanhamentoEXP.src.Screens
{
    partial class frmApontaOrdem
    {
        /// <summary>
        /// Required designer variable.
        /// </summary>
        private System.ComponentModel.IContainer components = null;

        /// <summary>
        /// Clean up any resources being used.
        /// </summary>
        /// <param name="disposing">true if managed resources should be disposed; otherwise, false.</param>
        protected override void Dispose(bool disposing)
        {
            if (disposing && (components != null))
            {
                components.Dispose();
            }
            base.Dispose(disposing);
        }

        #region Windows Form Designer generated code

        /// <summary>
        /// Required method for Designer support - do not modify
        /// the contents of this method with the code editor.
        /// </summary>
        private void InitializeComponent()
        {
            this.components = new System.ComponentModel.Container();
            System.ComponentModel.ComponentResourceManager resources = new System.ComponentModel.ComponentResourceManager(typeof(frmApontaOrdem));
            this.lblOrdem = new System.Windows.Forms.Label();
            this.txtQtde = new System.Windows.Forms.TextBox();
            this.lblOperacao = new System.Windows.Forms.Label();
            this.lblQtdeOrdem = new System.Windows.Forms.Label();
            this.lblQtdeApontada = new System.Windows.Forms.Label();
            this.lblSaldoDisponivel = new System.Windows.Forms.Label();
            this.lblQtde = new System.Windows.Forms.Label();
            this.btnConfirmar = new System.Windows.Forms.Button();
            this.tabControl1 = new System.Windows.Forms.TabControl();
            this.tabOrdem = new System.Windows.Forms.TabPage();
            this.chBoxImprimeEtiqueta = new System.Windows.Forms.CheckBox();
            this.lblQtdeConv = new System.Windows.Forms.Label();
            this.txtCiclos = new System.Windows.Forms.TextBox();
            this.lblCiclos = new System.Windows.Forms.Label();
            this.cmbMaquina = new System.Windows.Forms.ComboBox();
            this.lblMaquina = new System.Windows.Forms.Label();
            this.txtSenha = new System.Windows.Forms.TextBox();
            this.label3 = new System.Windows.Forms.Label();
            this.label2 = new System.Windows.Forms.Label();
            this.cmbOperadores = new System.Windows.Forms.ComboBox();
            this.tabSubProduto = new System.Windows.Forms.TabPage();
            this.gApontamentos = new System.Windows.Forms.DataGridView();
            this.MenuSubProduto = new System.Windows.Forms.ContextMenuStrip(this.components);
            this.excluirToolStripMenuItem = new System.Windows.Forms.ToolStripMenuItem();
            this.panel2 = new System.Windows.Forms.Panel();
            this.button2 = new System.Windows.Forms.Button();
            this.panel1 = new System.Windows.Forms.Panel();
            this.cbRefugo = new System.Windows.Forms.CheckBox();
            this.btnInserirSub = new System.Windows.Forms.Button();
            this.lblProduto = new System.Windows.Forms.TextBox();
            this.txtQtdeSub = new System.Windows.Forms.TextBox();
            this.txtProduto = new System.Windows.Forms.TextBox();
            this.label1 = new System.Windows.Forms.Label();
            this.label40 = new System.Windows.Forms.Label();
            this.btnProduto = new System.Windows.Forms.Button();
            this.lblOcorrencia = new System.Windows.Forms.TextBox();
            this.txtOcorrencia = new System.Windows.Forms.TextBox();
            this.label4 = new System.Windows.Forms.Label();
            this.btnOcorrencia = new System.Windows.Forms.Button();
            this.lblTransacao = new System.Windows.Forms.Label();
            this.panel3 = new System.Windows.Forms.Panel();
            this.tabBanca = new System.Windows.Forms.TabPage();
            this.lblBancaTitulo = new System.Windows.Forms.Label();
            this.txtBanca = new System.Windows.Forms.TextBox();
            this.btnBanca = new System.Windows.Forms.Button();
            this.txtBancaNome = new System.Windows.Forms.TextBox();
            this.lblBancaInfo = new System.Windows.Forms.Label();
            this.tabControl1.SuspendLayout();
            this.tabOrdem.SuspendLayout();
            this.tabSubProduto.SuspendLayout();
            this.tabBanca.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.gApontamentos)).BeginInit();
            this.MenuSubProduto.SuspendLayout();
            this.panel2.SuspendLayout();
            this.panel1.SuspendLayout();
            this.panel3.SuspendLayout();
            this.SuspendLayout();
            // 
            // lblOrdem
            // 
            this.lblOrdem.AutoSize = true;
            this.lblOrdem.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblOrdem.Location = new System.Drawing.Point(15, 14);
            this.lblOrdem.Name = "lblOrdem";
            this.lblOrdem.Size = new System.Drawing.Size(74, 24);
            this.lblOrdem.TabIndex = 0;
            this.lblOrdem.Text = "Ordem:";
            // 
            // txtQtde
            // 
            this.txtQtde.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtQtde.Location = new System.Drawing.Point(330, 250);
            this.txtQtde.Name = "txtQtde";
            this.txtQtde.Size = new System.Drawing.Size(88, 29);
            this.txtQtde.TabIndex = 1;
            this.txtQtde.TextChanged += new System.EventHandler(this.txtQtde_TextChanged);
            this.txtQtde.KeyUp += new System.Windows.Forms.KeyEventHandler(this.txtQtde_KeyUp);
            // 
            // lblOperacao
            // 
            this.lblOperacao.AutoSize = true;
            this.lblOperacao.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblOperacao.Location = new System.Drawing.Point(15, 53);
            this.lblOperacao.Name = "lblOperacao";
            this.lblOperacao.Size = new System.Drawing.Size(99, 24);
            this.lblOperacao.TabIndex = 2;
            this.lblOperacao.Text = "Operação:";
            // 
            // lblQtdeOrdem
            // 
            this.lblQtdeOrdem.AutoSize = true;
            this.lblQtdeOrdem.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblQtdeOrdem.Location = new System.Drawing.Point(15, 96);
            this.lblQtdeOrdem.Name = "lblQtdeOrdem";
            this.lblQtdeOrdem.Size = new System.Drawing.Size(199, 24);
            this.lblQtdeOrdem.TabIndex = 3;
            this.lblQtdeOrdem.Text = "Quantidade da ordem:";
            // 
            // lblQtdeApontada
            // 
            this.lblQtdeApontada.AutoSize = true;
            this.lblQtdeApontada.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblQtdeApontada.Location = new System.Drawing.Point(15, 136);
            this.lblQtdeApontada.Name = "lblQtdeApontada";
            this.lblQtdeApontada.Size = new System.Drawing.Size(277, 24);
            this.lblQtdeApontada.TabIndex = 4;
            this.lblQtdeApontada.Text = "Quantidade que ja foi apontada:";
            //
            // lblSaldoDisponivel
            //
            this.lblSaldoDisponivel.AutoSize = true;
            this.lblSaldoDisponivel.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblSaldoDisponivel.ForeColor = System.Drawing.Color.DarkGreen;
            this.lblSaldoDisponivel.Location = new System.Drawing.Point(400, 136);
            this.lblSaldoDisponivel.Name = "lblSaldoDisponivel";
            this.lblSaldoDisponivel.Size = new System.Drawing.Size(230, 24);
            this.lblSaldoDisponivel.TabIndex = 30;
            this.lblSaldoDisponivel.Text = "Ainda pode apontar:";
            this.lblSaldoDisponivel.Visible = false;
            // 
            // lblQtde
            // 
            this.lblQtde.AutoSize = true;
            this.lblQtde.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblQtde.Location = new System.Drawing.Point(15, 179);
            this.lblQtde.Name = "lblQtde";
            this.lblQtde.Size = new System.Drawing.Size(280, 24);
            this.lblQtde.TabIndex = 5;
            this.lblQtde.Text = "Quantidade que deseja apontar:";
            // 
            // btnConfirmar
            // 
            this.btnConfirmar.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnConfirmar.Font = new System.Drawing.Font("Microsoft Sans Serif", 14F);
            this.btnConfirmar.Location = new System.Drawing.Point(42, 42);
            this.btnConfirmar.Name = "btnConfirmar";
            this.btnConfirmar.Size = new System.Drawing.Size(711, 49);
            this.btnConfirmar.TabIndex = 4;
            this.btnConfirmar.Text = "CONFIRMAR";
            this.btnConfirmar.UseVisualStyleBackColor = true;
            this.btnConfirmar.Click += new System.EventHandler(this.btnConfirmar_Click);
            // 
            // tabControl1
            // 
            this.tabControl1.Controls.Add(this.tabOrdem);
            this.tabControl1.Controls.Add(this.tabSubProduto);
            this.tabControl1.Controls.Add(this.tabBanca);
            this.tabControl1.Dock = System.Windows.Forms.DockStyle.Fill;
            this.tabControl1.Location = new System.Drawing.Point(0, 0);
            this.tabControl1.Name = "tabControl1";
            this.tabControl1.SelectedIndex = 0;
            this.tabControl1.Size = new System.Drawing.Size(767, 371);
            this.tabControl1.TabIndex = 7;
            // 
            // tabOrdem
            // 
            this.tabOrdem.Controls.Add(this.lblTransacao);
            this.tabOrdem.Controls.Add(this.chBoxImprimeEtiqueta);
            this.tabOrdem.Controls.Add(this.lblQtdeConv);
            this.tabOrdem.Controls.Add(this.txtCiclos);
            this.tabOrdem.Controls.Add(this.lblCiclos);
            this.tabOrdem.Controls.Add(this.cmbMaquina);
            this.tabOrdem.Controls.Add(this.lblMaquina);
            this.tabOrdem.Controls.Add(this.label2);
            this.tabOrdem.Controls.Add(this.cmbOperadores);
            this.tabOrdem.Controls.Add(this.lblOrdem);
            this.tabOrdem.Controls.Add(this.txtQtde);
            this.tabOrdem.Controls.Add(this.lblQtde);
            this.tabOrdem.Controls.Add(this.lblOperacao);
            this.tabOrdem.Controls.Add(this.lblQtdeApontada);
            this.tabOrdem.Controls.Add(this.lblSaldoDisponivel);
            this.tabOrdem.Controls.Add(this.lblQtdeOrdem);
            this.tabOrdem.Location = new System.Drawing.Point(4, 22);
            this.tabOrdem.Name = "tabOrdem";
            this.tabOrdem.Padding = new System.Windows.Forms.Padding(3, 3, 3, 3);
            this.tabOrdem.Size = new System.Drawing.Size(759, 345);
            this.tabOrdem.TabIndex = 0;
            this.tabOrdem.Text = "Apontar Ordem";
            this.tabOrdem.UseVisualStyleBackColor = true;
            // 
            // chBoxImprimeEtiqueta
            // 
            this.chBoxImprimeEtiqueta.AutoSize = true;
            this.chBoxImprimeEtiqueta.Location = new System.Drawing.Point(454, 218);
            this.chBoxImprimeEtiqueta.Margin = new System.Windows.Forms.Padding(2, 2, 2, 2);
            this.chBoxImprimeEtiqueta.Name = "chBoxImprimeEtiqueta";
            this.chBoxImprimeEtiqueta.Size = new System.Drawing.Size(104, 17);
            this.chBoxImprimeEtiqueta.TabIndex = 24;
            this.chBoxImprimeEtiqueta.Text = "Imprime Etiqueta";
            this.chBoxImprimeEtiqueta.UseVisualStyleBackColor = true;
            this.chBoxImprimeEtiqueta.CheckedChanged += new System.EventHandler(this.chBoxImprimeEtiqueta_CheckedChanged);
            // 
            // lblQtdeConv
            // 
            this.lblQtdeConv.AutoSize = true;
            this.lblQtdeConv.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblQtdeConv.Location = new System.Drawing.Point(139, 250);
            this.lblQtdeConv.Name = "lblQtdeConv";
            this.lblQtdeConv.Size = new System.Drawing.Size(146, 24);
            this.lblQtdeConv.TabIndex = 23;
            this.lblQtdeConv.Text = "Qtde Convertida";
            // 
            // txtCiclos
            // 
            this.txtCiclos.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtCiclos.Location = new System.Drawing.Point(330, 214);
            this.txtCiclos.Name = "txtCiclos";
            this.txtCiclos.Size = new System.Drawing.Size(88, 29);
            this.txtCiclos.TabIndex = 0;
            this.txtCiclos.KeyUp += new System.Windows.Forms.KeyEventHandler(this.txtCiclos_KeyUp);
            // 
            // lblCiclos
            // 
            this.lblCiclos.AutoSize = true;
            this.lblCiclos.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblCiclos.Location = new System.Drawing.Point(223, 218);
            this.lblCiclos.Name = "lblCiclos";
            this.lblCiclos.Size = new System.Drawing.Size(61, 24);
            this.lblCiclos.TabIndex = 21;
            this.lblCiclos.Text = "Ciclos";
            // 
            // cmbMaquina
            // 
            this.cmbMaquina.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.cmbMaquina.FormattingEnabled = true;
            this.cmbMaquina.Location = new System.Drawing.Point(104, 299);
            this.cmbMaquina.Name = "cmbMaquina";
            this.cmbMaquina.Size = new System.Drawing.Size(625, 32);
            this.cmbMaquina.TabIndex = 2;
            this.cmbMaquina.SelectedIndexChanged += new System.EventHandler(this.cmbMaquina_SelectedIndexChanged);
            this.cmbMaquina.KeyUp += new System.Windows.Forms.KeyEventHandler(this.cmbMaquina_KeyUp);
            // 
            // lblMaquina
            // 
            this.lblMaquina.AutoSize = true;
            this.lblMaquina.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblMaquina.Location = new System.Drawing.Point(15, 306);
            this.lblMaquina.Name = "lblMaquina";
            this.lblMaquina.Size = new System.Drawing.Size(88, 24);
            this.lblMaquina.TabIndex = 20;
            this.lblMaquina.Text = "Máquina:";
            this.lblMaquina.Click += new System.EventHandler(this.lblMaquina_Click);
            // 
            // txtSenha
            // 
            this.txtSenha.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtSenha.Location = new System.Drawing.Point(110, 7);
            this.txtSenha.Name = "txtSenha";
            this.txtSenha.PasswordChar = '*';
            this.txtSenha.Size = new System.Drawing.Size(643, 29);
            this.txtSenha.TabIndex = 3;
            this.txtSenha.KeyDown += new System.Windows.Forms.KeyEventHandler(this.txtSenha_KeyDown);
            // 
            // label3
            // 
            this.label3.AutoSize = true;
            this.label3.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label3.Location = new System.Drawing.Point(38, 7);
            this.label3.Name = "label3";
            this.label3.Size = new System.Drawing.Size(70, 24);
            this.label3.TabIndex = 15;
            this.label3.Text = "Senha:";
            // 
            // label2
            // 
            this.label2.AutoSize = true;
            this.label2.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label2.Location = new System.Drawing.Point(450, 53);
            this.label2.Name = "label2";
            this.label2.Size = new System.Drawing.Size(96, 24);
            this.label2.TabIndex = 11;
            this.label2.Text = "Operador:";
            this.label2.Visible = false;
            // 
            // cmbOperadores
            // 
            this.cmbOperadores.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.cmbOperadores.FormattingEnabled = true;
            this.cmbOperadores.Location = new System.Drawing.Point(454, 96);
            this.cmbOperadores.Name = "cmbOperadores";
            this.cmbOperadores.Size = new System.Drawing.Size(120, 32);
            this.cmbOperadores.TabIndex = 2;
            this.cmbOperadores.Visible = false;
            // 
            // tabSubProduto
            // 
            this.tabSubProduto.Controls.Add(this.gApontamentos);
            this.tabSubProduto.Controls.Add(this.panel2);
            this.tabSubProduto.Controls.Add(this.panel1);
            this.tabSubProduto.Location = new System.Drawing.Point(4, 22);
            this.tabSubProduto.Name = "tabSubProduto";
            this.tabSubProduto.Padding = new System.Windows.Forms.Padding(3, 3, 3, 3);
            this.tabSubProduto.Size = new System.Drawing.Size(759, 345);
            this.tabSubProduto.TabIndex = 1;
            this.tabSubProduto.Text = "Refugo";
            this.tabSubProduto.UseVisualStyleBackColor = true;
            // 
            // gApontamentos
            // 
            this.gApontamentos.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            this.gApontamentos.ContextMenuStrip = this.MenuSubProduto;
            this.gApontamentos.Dock = System.Windows.Forms.DockStyle.Fill;
            this.gApontamentos.Location = new System.Drawing.Point(3, 94);
            this.gApontamentos.Name = "gApontamentos";
            this.gApontamentos.Size = new System.Drawing.Size(753, 209);
            this.gApontamentos.TabIndex = 20;
            // 
            // MenuSubProduto
            // 
            this.MenuSubProduto.ImageScalingSize = new System.Drawing.Size(20, 20);
            this.MenuSubProduto.Items.AddRange(new System.Windows.Forms.ToolStripItem[] {
            this.excluirToolStripMenuItem});
            this.MenuSubProduto.Name = "MenuSubProduto";
            this.MenuSubProduto.Size = new System.Drawing.Size(110, 26);
            // 
            // excluirToolStripMenuItem
            // 
            this.excluirToolStripMenuItem.Name = "excluirToolStripMenuItem";
            this.excluirToolStripMenuItem.Size = new System.Drawing.Size(109, 22);
            this.excluirToolStripMenuItem.Text = "Excluir";
            this.excluirToolStripMenuItem.Click += new System.EventHandler(this.excluirToolStripMenuItem_Click);
            // 
            // panel2
            // 
            this.panel2.Controls.Add(this.button2);
            this.panel2.Dock = System.Windows.Forms.DockStyle.Bottom;
            this.panel2.Location = new System.Drawing.Point(3, 303);
            this.panel2.Name = "panel2";
            this.panel2.Size = new System.Drawing.Size(753, 39);
            this.panel2.TabIndex = 21;
            // 
            // button2
            // 
            this.button2.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.button2.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.button2.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.button2.Location = new System.Drawing.Point(629, 3);
            this.button2.Name = "button2";
            this.button2.Size = new System.Drawing.Size(119, 33);
            this.button2.TabIndex = 20;
            this.button2.Text = "Finalizar";
            this.button2.UseVisualStyleBackColor = true;
            this.button2.Visible = false;
            // 
            // panel1
            // 
            this.panel1.Controls.Add(this.lblOcorrencia);
            this.panel1.Controls.Add(this.txtOcorrencia);
            this.panel1.Controls.Add(this.label4);
            this.panel1.Controls.Add(this.btnOcorrencia);
            this.panel1.Controls.Add(this.cbRefugo);
            this.panel1.Controls.Add(this.btnInserirSub);
            this.panel1.Controls.Add(this.lblProduto);
            this.panel1.Controls.Add(this.txtQtdeSub);
            this.panel1.Controls.Add(this.txtProduto);
            this.panel1.Controls.Add(this.label1);
            this.panel1.Controls.Add(this.label40);
            this.panel1.Controls.Add(this.btnProduto);
            this.panel1.Dock = System.Windows.Forms.DockStyle.Top;
            this.panel1.Location = new System.Drawing.Point(3, 3);
            this.panel1.Name = "panel1";
            this.panel1.Size = new System.Drawing.Size(753, 91);
            this.panel1.TabIndex = 19;
            // 
            // cbRefugo
            // 
            this.cbRefugo.AutoSize = true;
            this.cbRefugo.Checked = true;
            this.cbRefugo.CheckState = System.Windows.Forms.CheckState.Checked;
            this.cbRefugo.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.cbRefugo.Location = new System.Drawing.Point(416, 50);
            this.cbRefugo.Name = "cbRefugo";
            this.cbRefugo.Size = new System.Drawing.Size(81, 24);
            this.cbRefugo.TabIndex = 18;
            this.cbRefugo.Text = "Refugo";
            this.cbRefugo.UseVisualStyleBackColor = true;
            this.cbRefugo.Visible = false;
            // 
            // btnInserirSub
            // 
            this.btnInserirSub.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnInserirSub.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.btnInserirSub.Location = new System.Drawing.Point(249, 49);
            this.btnInserirSub.Name = "btnInserirSub";
            this.btnInserirSub.Size = new System.Drawing.Size(119, 28);
            this.btnInserirSub.TabIndex = 3;
            this.btnInserirSub.Text = "Inserir";
            this.btnInserirSub.UseVisualStyleBackColor = true;
            this.btnInserirSub.Click += new System.EventHandler(this.btnInserirSub_Click);
            // 
            // lblProduto
            // 
            this.lblProduto.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblProduto.Enabled = false;
            this.lblProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblProduto.Location = new System.Drawing.Point(193, -10);
            this.lblProduto.Name = "lblProduto";
            this.lblProduto.Size = new System.Drawing.Size(555, 26);
            this.lblProduto.TabIndex = 16;
            this.lblProduto.Visible = false;
            // 
            // txtQtdeSub
            // 
            this.txtQtdeSub.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtQtdeSub.Location = new System.Drawing.Point(114, 50);
            this.txtQtdeSub.Name = "txtQtdeSub";
            this.txtQtdeSub.Size = new System.Drawing.Size(129, 26);
            this.txtQtdeSub.TabIndex = 2;
            this.txtQtdeSub.KeyPress += new System.Windows.Forms.KeyPressEventHandler(this.txtQtdeSub_KeyPress);
            // 
            // txtProduto
            // 
            this.txtProduto.Enabled = false;
            this.txtProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtProduto.Location = new System.Drawing.Point(88, -10);
            this.txtProduto.Name = "txtProduto";
            this.txtProduto.Size = new System.Drawing.Size(67, 26);
            this.txtProduto.TabIndex = 0;
            this.txtProduto.Visible = false;
            this.txtProduto.Leave += new System.EventHandler(this.txtProduto_Leave);
            // 
            // label1
            // 
            this.label1.AutoSize = true;
            this.label1.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label1.Location = new System.Drawing.Point(15, 53);
            this.label1.Name = "label1";
            this.label1.Size = new System.Drawing.Size(92, 20);
            this.label1.TabIndex = 17;
            this.label1.Text = "Quantidade";
            // 
            // label40
            // 
            this.label40.AutoSize = true;
            this.label40.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label40.Location = new System.Drawing.Point(16, -7);
            this.label40.Name = "label40";
            this.label40.Size = new System.Drawing.Size(65, 20);
            this.label40.TabIndex = 15;
            this.label40.Text = "Produto";
            this.label40.Visible = false;
            // 
            // btnProduto
            // 
            this.btnProduto.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnProduto.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnProduto.Location = new System.Drawing.Point(154, -10);
            this.btnProduto.Name = "btnProduto";
            this.btnProduto.Size = new System.Drawing.Size(33, 26);
            this.btnProduto.TabIndex = 4;
            this.btnProduto.Text = "...";
            this.btnProduto.UseVisualStyleBackColor = true;
            this.btnProduto.Visible = false;
            this.btnProduto.Click += new System.EventHandler(this.btnProduto_Click);
            // 
            // lblOcorrencia
            // 
            this.lblOcorrencia.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) 
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblOcorrencia.Enabled = false;
            this.lblOcorrencia.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblOcorrencia.Location = new System.Drawing.Point(217, 18);
            this.lblOcorrencia.Name = "lblOcorrencia";
            this.lblOcorrencia.Size = new System.Drawing.Size(531, 26);
            this.lblOcorrencia.TabIndex = 22;
            // 
            // txtOcorrencia
            // 
            this.txtOcorrencia.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtOcorrencia.Location = new System.Drawing.Point(115, 18);
            this.txtOcorrencia.Name = "txtOcorrencia";
            this.txtOcorrencia.Size = new System.Drawing.Size(67, 26);
            this.txtOcorrencia.TabIndex = 19;
            this.txtOcorrencia.Leave += new System.EventHandler(this.txtOcorrencia_Leave);
            // 
            // label4
            // 
            this.label4.AutoSize = true;
            this.label4.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label4.Location = new System.Drawing.Point(16, 21);
            this.label4.Name = "label4";
            this.label4.Size = new System.Drawing.Size(86, 20);
            this.label4.TabIndex = 21;
            this.label4.Text = "Ocorrência";
            // 
            // btnOcorrencia
            // 
            this.btnOcorrencia.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnOcorrencia.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnOcorrencia.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnOcorrencia.Location = new System.Drawing.Point(181, 18);
            this.btnOcorrencia.Name = "btnOcorrencia";
            this.btnOcorrencia.Size = new System.Drawing.Size(33, 26);
            this.btnOcorrencia.TabIndex = 20;
            this.btnOcorrencia.Text = "...";
            this.btnOcorrencia.UseVisualStyleBackColor = true;
            this.btnOcorrencia.Click += new System.EventHandler(this.btnOcorrencia_Click);
            //
            // tabBanca
            //
            this.tabBanca.Controls.Add(this.lblBancaInfo);
            this.tabBanca.Controls.Add(this.txtBancaNome);
            this.tabBanca.Controls.Add(this.btnBanca);
            this.tabBanca.Controls.Add(this.txtBanca);
            this.tabBanca.Controls.Add(this.lblBancaTitulo);
            this.tabBanca.Location = new System.Drawing.Point(4, 22);
            this.tabBanca.Name = "tabBanca";
            this.tabBanca.Padding = new System.Windows.Forms.Padding(3, 3, 3, 3);
            this.tabBanca.Size = new System.Drawing.Size(759, 345);
            this.tabBanca.TabIndex = 2;
            this.tabBanca.Text = "Enviado a Banca";
            this.tabBanca.UseVisualStyleBackColor = true;
            //
            // lblBancaTitulo
            //
            this.lblBancaTitulo.AutoSize = true;
            this.lblBancaTitulo.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblBancaTitulo.Location = new System.Drawing.Point(15, 24);
            this.lblBancaTitulo.Name = "lblBancaTitulo";
            this.lblBancaTitulo.Size = new System.Drawing.Size(158, 24);
            this.lblBancaTitulo.TabIndex = 0;
            this.lblBancaTitulo.Text = "Enviado a Banca:";
            //
            // txtBanca
            //
            this.txtBanca.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtBanca.Location = new System.Drawing.Point(19, 58);
            this.txtBanca.Name = "txtBanca";
            this.txtBanca.Size = new System.Drawing.Size(88, 29);
            this.txtBanca.TabIndex = 1;
            this.txtBanca.Leave += new System.EventHandler(this.txtBanca_Leave);
            //
            // btnBanca
            //
            this.btnBanca.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnBanca.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnBanca.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnBanca.Location = new System.Drawing.Point(106, 58);
            this.btnBanca.Name = "btnBanca";
            this.btnBanca.Size = new System.Drawing.Size(40, 29);
            this.btnBanca.TabIndex = 2;
            this.btnBanca.Text = "...";
            this.btnBanca.UseVisualStyleBackColor = true;
            this.btnBanca.Click += new System.EventHandler(this.btnBanca_Click);
            //
            // txtBancaNome
            //
            this.txtBancaNome.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left)
            | System.Windows.Forms.AnchorStyles.Right)));
            this.txtBancaNome.Enabled = false;
            this.txtBancaNome.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtBancaNome.Location = new System.Drawing.Point(152, 58);
            this.txtBancaNome.Name = "txtBancaNome";
            this.txtBancaNome.Size = new System.Drawing.Size(596, 29);
            this.txtBancaNome.TabIndex = 3;
            //
            // lblBancaInfo
            //
            this.lblBancaInfo.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom)
            | System.Windows.Forms.AnchorStyles.Left)
            | System.Windows.Forms.AnchorStyles.Right)));
            this.lblBancaInfo.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblBancaInfo.Location = new System.Drawing.Point(15, 104);
            this.lblBancaInfo.Name = "lblBancaInfo";
            this.lblBancaInfo.Size = new System.Drawing.Size(733, 230);
            this.lblBancaInfo.TabIndex = 4;
            this.lblBancaInfo.Text = "";
            //
            // lblTransacao
            // 
            this.lblTransacao.AutoSize = true;
            this.lblTransacao.Font = new System.Drawing.Font("Microsoft Sans Serif", 8.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblTransacao.Location = new System.Drawing.Point(390, 14);
            this.lblTransacao.Name = "lblTransacao";
            this.lblTransacao.Size = new System.Drawing.Size(64, 13);
            this.lblTransacao.TabIndex = 25;
            this.lblTransacao.Text = "Transação: ";
            // 
            // panel3
            // 
            this.panel3.Controls.Add(this.txtSenha);
            this.panel3.Controls.Add(this.label3);
            this.panel3.Controls.Add(this.btnConfirmar);
            this.panel3.Dock = System.Windows.Forms.DockStyle.Bottom;
            this.panel3.Location = new System.Drawing.Point(0, 371);
            this.panel3.Name = "panel3";
            this.panel3.Size = new System.Drawing.Size(767, 98);
            this.panel3.TabIndex = 8;
            // 
            // frmApontaOrdem
            // 
            this.AutoScaleDimensions = new System.Drawing.SizeF(6F, 13F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.BackColor = System.Drawing.Color.White;
            this.ClientSize = new System.Drawing.Size(767, 469);
            this.Controls.Add(this.tabControl1);
            this.Controls.Add(this.panel3);
            this.Icon = ((System.Drawing.Icon)(resources.GetObject("$this.Icon")));
            this.Name = "frmApontaOrdem";
            this.StartPosition = System.Windows.Forms.FormStartPosition.CenterScreen;
            this.Text = "Apontar Ordem";
            this.Shown += new System.EventHandler(this.frmApontaOrdem_Shown);
            this.KeyDown += new System.Windows.Forms.KeyEventHandler(this.frmApontaOrdem_KeyDown);
            this.tabControl1.ResumeLayout(false);
            this.tabOrdem.ResumeLayout(false);
            this.tabOrdem.PerformLayout();
            this.tabSubProduto.ResumeLayout(false);
            this.tabBanca.ResumeLayout(false);
            this.tabBanca.PerformLayout();
            ((System.ComponentModel.ISupportInitialize)(this.gApontamentos)).EndInit();
            this.MenuSubProduto.ResumeLayout(false);
            this.panel2.ResumeLayout(false);
            this.panel1.ResumeLayout(false);
            this.panel1.PerformLayout();
            this.panel3.ResumeLayout(false);
            this.panel3.PerformLayout();
            this.ResumeLayout(false);

        }

        #endregion

        private System.Windows.Forms.Label lblOrdem;
        private System.Windows.Forms.TextBox txtQtde;
        private System.Windows.Forms.Label lblOperacao;
        private System.Windows.Forms.Label lblQtdeOrdem;
        private System.Windows.Forms.Label lblQtdeApontada;
        private System.Windows.Forms.Label lblSaldoDisponivel;
        private System.Windows.Forms.Label lblQtde;
        private System.Windows.Forms.Button btnConfirmar;
        private System.Windows.Forms.TabControl tabControl1;
        private System.Windows.Forms.TabPage tabOrdem;
        private System.Windows.Forms.TabPage tabSubProduto;
        private System.Windows.Forms.DataGridView gApontamentos;
        private System.Windows.Forms.Panel panel1;
        private System.Windows.Forms.Button btnInserirSub;
        private System.Windows.Forms.TextBox lblProduto;
        private System.Windows.Forms.TextBox txtQtdeSub;
        private System.Windows.Forms.TextBox txtProduto;
        private System.Windows.Forms.Label label1;
        private System.Windows.Forms.Label label40;
        private System.Windows.Forms.Button btnProduto;
        private System.Windows.Forms.Panel panel2;
        private System.Windows.Forms.Button button2;
        private System.Windows.Forms.ContextMenuStrip MenuSubProduto;
        private System.Windows.Forms.ToolStripMenuItem excluirToolStripMenuItem;
        private System.Windows.Forms.CheckBox cbRefugo;
        private System.Windows.Forms.Label label2;
        private System.Windows.Forms.ComboBox cmbOperadores;
        private System.Windows.Forms.TextBox txtSenha;
        private System.Windows.Forms.Label label3;
        private System.Windows.Forms.ComboBox cmbMaquina;
        private System.Windows.Forms.Label lblMaquina;
        private System.Windows.Forms.Label lblQtdeConv;
        private System.Windows.Forms.TextBox txtCiclos;
        private System.Windows.Forms.Label lblCiclos;
        private System.Windows.Forms.CheckBox chBoxImprimeEtiqueta;
        private System.Windows.Forms.TextBox lblOcorrencia;
        private System.Windows.Forms.TextBox txtOcorrencia;
        private System.Windows.Forms.Label label4;
        private System.Windows.Forms.Button btnOcorrencia;
        private System.Windows.Forms.Label lblTransacao;
        private System.Windows.Forms.Panel panel3;
        private System.Windows.Forms.TabPage tabBanca;
        private System.Windows.Forms.Label lblBancaTitulo;
        private System.Windows.Forms.TextBox txtBanca;
        private System.Windows.Forms.Button btnBanca;
        private System.Windows.Forms.TextBox txtBancaNome;
        private System.Windows.Forms.Label lblBancaInfo;
    }
}