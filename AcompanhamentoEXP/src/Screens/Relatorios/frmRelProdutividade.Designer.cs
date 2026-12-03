namespace AcompanhamentoEXP.src.Screens.Relatorios
{
    partial class frmRelProdutividade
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
            this.groupBox2 = new System.Windows.Forms.GroupBox();
            this.txtProduto = new System.Windows.Forms.TextBox();
            this.label9 = new System.Windows.Forms.Label();
            this.txtOrdem = new System.Windows.Forms.TextBox();
            this.label10 = new System.Windows.Forms.Label();
            this.dtFim = new System.Windows.Forms.DateTimePicker();
            this.label26 = new System.Windows.Forms.Label();
            this.dtIni = new System.Windows.Forms.DateTimePicker();
            this.label25 = new System.Windows.Forms.Label();
            this.label1 = new System.Windows.Forms.Label();
            this.txtTurno = new System.Windows.Forms.TextBox();
            this.label2 = new System.Windows.Forms.Label();
            this.label3 = new System.Windows.Forms.Label();
            this.label4 = new System.Windows.Forms.Label();
            this.txtAlternativo = new System.Windows.Forms.TextBox();
            this.label5 = new System.Windows.Forms.Label();
            this.label6 = new System.Windows.Forms.Label();
            this.label7 = new System.Windows.Forms.Label();
            this.cbDetalhes = new System.Windows.Forms.CheckBox();
            this.txtCT = new System.Windows.Forms.TextBox();
            this.txtSetor = new System.Windows.Forms.TextBox();
            this.cmbAtividade = new System.Windows.Forms.ComboBox();
            this.cmbAgrupamento = new System.Windows.Forms.ComboBox();
            this.cmbAgrupamentoS = new System.Windows.Forms.ComboBox();
            this.cbOperador = new System.Windows.Forms.CheckBox();
            this.cbObservacoes = new System.Windows.Forms.CheckBox();
            this.btnSetor = new System.Windows.Forms.Button();
            this.btnProduto = new System.Windows.Forms.Button();
            this.label8 = new System.Windows.Forms.Label();
            this.label11 = new System.Windows.Forms.Label();
            this.label12 = new System.Windows.Forms.Label();
            this.label13 = new System.Windows.Forms.Label();
            this.label14 = new System.Windows.Forms.Label();
            this.btnVisualizar = new System.Windows.Forms.Button();
            this.label15 = new System.Windows.Forms.Label();
            this.groupBox2.SuspendLayout();
            this.SuspendLayout();
            // 
            // groupBox2
            // 
            this.groupBox2.Controls.Add(this.label15);
            this.groupBox2.Controls.Add(this.btnVisualizar);
            this.groupBox2.Controls.Add(this.label14);
            this.groupBox2.Controls.Add(this.label13);
            this.groupBox2.Controls.Add(this.label12);
            this.groupBox2.Controls.Add(this.label11);
            this.groupBox2.Controls.Add(this.label8);
            this.groupBox2.Controls.Add(this.btnProduto);
            this.groupBox2.Controls.Add(this.btnSetor);
            this.groupBox2.Controls.Add(this.cbObservacoes);
            this.groupBox2.Controls.Add(this.cbOperador);
            this.groupBox2.Controls.Add(this.cmbAgrupamentoS);
            this.groupBox2.Controls.Add(this.cmbAgrupamento);
            this.groupBox2.Controls.Add(this.cmbAtividade);
            this.groupBox2.Controls.Add(this.txtSetor);
            this.groupBox2.Controls.Add(this.txtCT);
            this.groupBox2.Controls.Add(this.cbDetalhes);
            this.groupBox2.Controls.Add(this.label7);
            this.groupBox2.Controls.Add(this.label6);
            this.groupBox2.Controls.Add(this.label5);
            this.groupBox2.Controls.Add(this.txtAlternativo);
            this.groupBox2.Controls.Add(this.label4);
            this.groupBox2.Controls.Add(this.label3);
            this.groupBox2.Controls.Add(this.label2);
            this.groupBox2.Controls.Add(this.txtTurno);
            this.groupBox2.Controls.Add(this.label1);
            this.groupBox2.Controls.Add(this.dtFim);
            this.groupBox2.Controls.Add(this.label26);
            this.groupBox2.Controls.Add(this.dtIni);
            this.groupBox2.Controls.Add(this.label25);
            this.groupBox2.Controls.Add(this.txtProduto);
            this.groupBox2.Controls.Add(this.label9);
            this.groupBox2.Controls.Add(this.txtOrdem);
            this.groupBox2.Controls.Add(this.label10);
            this.groupBox2.Dock = System.Windows.Forms.DockStyle.Fill;
            this.groupBox2.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.groupBox2.Location = new System.Drawing.Point(0, 0);
            this.groupBox2.Name = "groupBox2";
            this.groupBox2.Size = new System.Drawing.Size(617, 450);
            this.groupBox2.TabIndex = 6;
            this.groupBox2.TabStop = false;
            this.groupBox2.Text = "Filtros";
            // 
            // txtProduto
            // 
            this.txtProduto.CharacterCasing = System.Windows.Forms.CharacterCasing.Upper;
            this.txtProduto.Location = new System.Drawing.Point(219, 221);
            this.txtProduto.Name = "txtProduto";
            this.txtProduto.Size = new System.Drawing.Size(158, 26);
            this.txtProduto.TabIndex = 7;
            this.txtProduto.Text = "0";
            this.txtProduto.Leave += new System.EventHandler(this.txtProduto_Leave);
            // 
            // label9
            // 
            this.label9.AutoSize = true;
            this.label9.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label9.Location = new System.Drawing.Point(22, 224);
            this.label9.Name = "label9";
            this.label9.Size = new System.Drawing.Size(95, 20);
            this.label9.TabIndex = 7;
            this.label9.Text = "Item (Mega)";
            // 
            // txtOrdem
            // 
            this.txtOrdem.Location = new System.Drawing.Point(219, 157);
            this.txtOrdem.Name = "txtOrdem";
            this.txtOrdem.Size = new System.Drawing.Size(133, 26);
            this.txtOrdem.TabIndex = 5;
            this.txtOrdem.Text = "0";
            // 
            // label10
            // 
            this.label10.AutoSize = true;
            this.label10.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label10.Location = new System.Drawing.Point(22, 160);
            this.label10.Name = "label10";
            this.label10.Size = new System.Drawing.Size(57, 20);
            this.label10.TabIndex = 5;
            this.label10.Text = "Ordem";
            // 
            // dtFim
            // 
            this.dtFim.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.dtFim.Format = System.Windows.Forms.DateTimePickerFormat.Short;
            this.dtFim.Location = new System.Drawing.Point(396, 29);
            this.dtFim.Name = "dtFim";
            this.dtFim.Size = new System.Drawing.Size(133, 26);
            this.dtFim.TabIndex = 1;
            // 
            // label26
            // 
            this.label26.AutoSize = true;
            this.label26.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label26.Location = new System.Drawing.Point(356, 34);
            this.label26.Name = "label26";
            this.label26.Size = new System.Drawing.Size(34, 20);
            this.label26.TabIndex = 27;
            this.label26.Text = "Até";
            // 
            // dtIni
            // 
            this.dtIni.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F);
            this.dtIni.Format = System.Windows.Forms.DateTimePickerFormat.Short;
            this.dtIni.Location = new System.Drawing.Point(219, 29);
            this.dtIni.Name = "dtIni";
            this.dtIni.Size = new System.Drawing.Size(133, 26);
            this.dtIni.TabIndex = 0;
            // 
            // label25
            // 
            this.label25.AutoSize = true;
            this.label25.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label25.Location = new System.Drawing.Point(22, 34);
            this.label25.Name = "label25";
            this.label25.Size = new System.Drawing.Size(63, 20);
            this.label25.TabIndex = 26;
            this.label25.Text = "Período";
            // 
            // label1
            // 
            this.label1.AutoSize = true;
            this.label1.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label1.Location = new System.Drawing.Point(22, 64);
            this.label1.Name = "label1";
            this.label1.Size = new System.Drawing.Size(50, 20);
            this.label1.TabIndex = 28;
            this.label1.Text = "Turno";
            // 
            // txtTurno
            // 
            this.txtTurno.Location = new System.Drawing.Point(219, 61);
            this.txtTurno.Name = "txtTurno";
            this.txtTurno.Size = new System.Drawing.Size(133, 26);
            this.txtTurno.TabIndex = 2;
            this.txtTurno.Text = "0";
            // 
            // label2
            // 
            this.label2.AutoSize = true;
            this.label2.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label2.Location = new System.Drawing.Point(22, 96);
            this.label2.Name = "label2";
            this.label2.Size = new System.Drawing.Size(48, 20);
            this.label2.TabIndex = 30;
            this.label2.Text = "Setor";
            // 
            // label3
            // 
            this.label3.AutoSize = true;
            this.label3.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label3.Location = new System.Drawing.Point(22, 128);
            this.label3.Name = "label3";
            this.label3.Size = new System.Drawing.Size(145, 20);
            this.label3.TabIndex = 31;
            this.label3.Text = "Centro de Trabalho";
            // 
            // label4
            // 
            this.label4.AutoSize = true;
            this.label4.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label4.Location = new System.Drawing.Point(22, 192);
            this.label4.Name = "label4";
            this.label4.Size = new System.Drawing.Size(130, 20);
            this.label4.TabIndex = 32;
            this.label4.Text = "Item (Alternativo)";
            // 
            // txtAlternativo
            // 
            this.txtAlternativo.CharacterCasing = System.Windows.Forms.CharacterCasing.Upper;
            this.txtAlternativo.Location = new System.Drawing.Point(219, 189);
            this.txtAlternativo.Name = "txtAlternativo";
            this.txtAlternativo.Size = new System.Drawing.Size(191, 26);
            this.txtAlternativo.TabIndex = 6;
            this.txtAlternativo.Text = "0";
            // 
            // label5
            // 
            this.label5.AutoSize = true;
            this.label5.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label5.Location = new System.Drawing.Point(22, 256);
            this.label5.Name = "label5";
            this.label5.Size = new System.Drawing.Size(108, 20);
            this.label5.TabIndex = 34;
            this.label5.Text = "Tipo Atividade";
            // 
            // label6
            // 
            this.label6.AutoSize = true;
            this.label6.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label6.Location = new System.Drawing.Point(22, 290);
            this.label6.Name = "label6";
            this.label6.Size = new System.Drawing.Size(169, 20);
            this.label6.TabIndex = 35;
            this.label6.Text = "Agrupamento Principal";
            // 
            // label7
            // 
            this.label7.AutoSize = true;
            this.label7.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label7.Location = new System.Drawing.Point(22, 324);
            this.label7.Name = "label7";
            this.label7.Size = new System.Drawing.Size(191, 20);
            this.label7.TabIndex = 36;
            this.label7.Text = "Agrupamento Secundário";
            // 
            // cbDetalhes
            // 
            this.cbDetalhes.AutoSize = true;
            this.cbDetalhes.Checked = true;
            this.cbDetalhes.CheckState = System.Windows.Forms.CheckState.Checked;
            this.cbDetalhes.Location = new System.Drawing.Point(26, 355);
            this.cbDetalhes.Name = "cbDetalhes";
            this.cbDetalhes.Size = new System.Drawing.Size(131, 24);
            this.cbDetalhes.TabIndex = 11;
            this.cbDetalhes.Text = "Exibir detalhes";
            this.cbDetalhes.UseVisualStyleBackColor = true;
            // 
            // txtCT
            // 
            this.txtCT.Location = new System.Drawing.Point(219, 125);
            this.txtCT.Name = "txtCT";
            this.txtCT.Size = new System.Drawing.Size(133, 26);
            this.txtCT.TabIndex = 4;
            this.txtCT.Text = "0";
            // 
            // txtSetor
            // 
            this.txtSetor.Location = new System.Drawing.Point(219, 93);
            this.txtSetor.Name = "txtSetor";
            this.txtSetor.Size = new System.Drawing.Size(100, 26);
            this.txtSetor.TabIndex = 3;
            this.txtSetor.Text = "0";
            this.txtSetor.DragLeave += new System.EventHandler(this.txtSetor_DragLeave);
            this.txtSetor.Leave += new System.EventHandler(this.txtSetor_Leave);
            // 
            // cmbAtividade
            // 
            this.cmbAtividade.FormattingEnabled = true;
            this.cmbAtividade.ItemHeight = 20;
            this.cmbAtividade.Items.AddRange(new object[] {
            "Todas",
            "Produtiva",
            "Improdutiva"});
            this.cmbAtividade.Location = new System.Drawing.Point(219, 253);
            this.cmbAtividade.Name = "cmbAtividade";
            this.cmbAtividade.Size = new System.Drawing.Size(191, 28);
            this.cmbAtividade.TabIndex = 8;
            this.cmbAtividade.Text = "Produtiva";
            // 
            // cmbAgrupamento
            // 
            this.cmbAgrupamento.FormattingEnabled = true;
            this.cmbAgrupamento.Items.AddRange(new object[] {
            "Centro de Trabalho",
            "Máquina",
            "Setor",
            "Nenhum"});
            this.cmbAgrupamento.Location = new System.Drawing.Point(219, 287);
            this.cmbAgrupamento.Name = "cmbAgrupamento";
            this.cmbAgrupamento.Size = new System.Drawing.Size(191, 28);
            this.cmbAgrupamento.TabIndex = 9;
            this.cmbAgrupamento.Text = "Centro de Trabalho";
            // 
            // cmbAgrupamentoS
            // 
            this.cmbAgrupamentoS.FormattingEnabled = true;
            this.cmbAgrupamentoS.Items.AddRange(new object[] {
            "Ordem Operação",
            "Ordem",
            "Produto",
            "Detalhamento",
            "Máquina",
            "Centro de Trabalho",
            "Operador",
            "Nenhum"});
            this.cmbAgrupamentoS.Location = new System.Drawing.Point(219, 321);
            this.cmbAgrupamentoS.Name = "cmbAgrupamentoS";
            this.cmbAgrupamentoS.Size = new System.Drawing.Size(191, 28);
            this.cmbAgrupamentoS.TabIndex = 10;
            this.cmbAgrupamentoS.Text = "Nenhum";
            // 
            // cbOperador
            // 
            this.cbOperador.AutoSize = true;
            this.cbOperador.Location = new System.Drawing.Point(183, 355);
            this.cbOperador.Name = "cbOperador";
            this.cbOperador.Size = new System.Drawing.Size(223, 24);
            this.cbOperador.TabIndex = 12;
            this.cbOperador.Text = "Exibir operador responsável";
            this.cbOperador.UseVisualStyleBackColor = true;
            // 
            // cbObservacoes
            // 
            this.cbObservacoes.AutoSize = true;
            this.cbObservacoes.Location = new System.Drawing.Point(422, 355);
            this.cbObservacoes.Name = "cbObservacoes";
            this.cbObservacoes.Size = new System.Drawing.Size(160, 24);
            this.cbObservacoes.TabIndex = 13;
            this.cbObservacoes.Text = "Exibir observações";
            this.cbObservacoes.UseVisualStyleBackColor = true;
            // 
            // btnSetor
            // 
            this.btnSetor.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnSetor.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnSetor.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnSetor.Location = new System.Drawing.Point(318, 93);
            this.btnSetor.Name = "btnSetor";
            this.btnSetor.Size = new System.Drawing.Size(34, 26);
            this.btnSetor.TabIndex = 15;
            this.btnSetor.Text = "...";
            this.btnSetor.UseVisualStyleBackColor = true;
            this.btnSetor.Click += new System.EventHandler(this.btnSetor_Click);
            // 
            // btnProduto
            // 
            this.btnProduto.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnProduto.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnProduto.Location = new System.Drawing.Point(376, 221);
            this.btnProduto.Name = "btnProduto";
            this.btnProduto.Size = new System.Drawing.Size(34, 26);
            this.btnProduto.TabIndex = 16;
            this.btnProduto.Text = "...";
            this.btnProduto.UseVisualStyleBackColor = true;
            this.btnProduto.Click += new System.EventHandler(this.btnProduto_Click);
            // 
            // label8
            // 
            this.label8.AutoSize = true;
            this.label8.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label8.Location = new System.Drawing.Point(463, 96);
            this.label8.Name = "label8";
            this.label8.Size = new System.Drawing.Size(142, 20);
            this.label8.TabIndex = 47;
            this.label8.Text = "<< 0 para todos >>";
            // 
            // label11
            // 
            this.label11.AutoSize = true;
            this.label11.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label11.Location = new System.Drawing.Point(463, 128);
            this.label11.Name = "label11";
            this.label11.Size = new System.Drawing.Size(142, 20);
            this.label11.TabIndex = 48;
            this.label11.Text = "<< 0 para todos >>";
            // 
            // label12
            // 
            this.label12.AutoSize = true;
            this.label12.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label12.Location = new System.Drawing.Point(463, 160);
            this.label12.Name = "label12";
            this.label12.Size = new System.Drawing.Size(142, 20);
            this.label12.TabIndex = 49;
            this.label12.Text = "<< 0 para todos >>";
            // 
            // label13
            // 
            this.label13.AutoSize = true;
            this.label13.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label13.Location = new System.Drawing.Point(463, 192);
            this.label13.Name = "label13";
            this.label13.Size = new System.Drawing.Size(142, 20);
            this.label13.TabIndex = 50;
            this.label13.Text = "<< 0 para todos >>";
            // 
            // label14
            // 
            this.label14.AutoSize = true;
            this.label14.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label14.Location = new System.Drawing.Point(463, 224);
            this.label14.Name = "label14";
            this.label14.Size = new System.Drawing.Size(142, 20);
            this.label14.TabIndex = 51;
            this.label14.Text = "<< 0 para todos >>";
            // 
            // btnVisualizar
            // 
            this.btnVisualizar.FlatAppearance.BorderColor = System.Drawing.Color.Gray;
            this.btnVisualizar.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnVisualizar.Font = new System.Drawing.Font("Microsoft Sans Serif", 11.25F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnVisualizar.Location = new System.Drawing.Point(495, 409);
            this.btnVisualizar.Name = "btnVisualizar";
            this.btnVisualizar.Size = new System.Drawing.Size(110, 29);
            this.btnVisualizar.TabIndex = 14;
            this.btnVisualizar.Text = "Visualizar";
            this.btnVisualizar.UseVisualStyleBackColor = true;
            this.btnVisualizar.Click += new System.EventHandler(this.btnVisualizar_Click);
            // 
            // label15
            // 
            this.label15.AutoSize = true;
            this.label15.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label15.Location = new System.Drawing.Point(463, 64);
            this.label15.Name = "label15";
            this.label15.Size = new System.Drawing.Size(142, 20);
            this.label15.TabIndex = 52;
            this.label15.Text = "<< 0 para todos >>";
            // 
            // frmRelProdutividade
            // 
            this.AutoScaleDimensions = new System.Drawing.SizeF(6F, 13F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.BackColor = System.Drawing.Color.White;
            this.ClientSize = new System.Drawing.Size(617, 450);
            this.Controls.Add(this.groupBox2);
            this.Name = "frmRelProdutividade";
            this.StartPosition = System.Windows.Forms.FormStartPosition.CenterScreen;
            this.Text = "Parâmetros";
            this.groupBox2.ResumeLayout(false);
            this.groupBox2.PerformLayout();
            this.ResumeLayout(false);

        }

        #endregion

        private System.Windows.Forms.GroupBox groupBox2;
        private System.Windows.Forms.TextBox txtProduto;
        private System.Windows.Forms.Label label9;
        private System.Windows.Forms.TextBox txtOrdem;
        private System.Windows.Forms.Label label10;
        private System.Windows.Forms.CheckBox cbObservacoes;
        private System.Windows.Forms.CheckBox cbOperador;
        private System.Windows.Forms.ComboBox cmbAgrupamentoS;
        private System.Windows.Forms.ComboBox cmbAgrupamento;
        private System.Windows.Forms.ComboBox cmbAtividade;
        private System.Windows.Forms.TextBox txtSetor;
        private System.Windows.Forms.TextBox txtCT;
        private System.Windows.Forms.CheckBox cbDetalhes;
        private System.Windows.Forms.Label label7;
        private System.Windows.Forms.Label label6;
        private System.Windows.Forms.Label label5;
        private System.Windows.Forms.TextBox txtAlternativo;
        private System.Windows.Forms.Label label4;
        private System.Windows.Forms.Label label3;
        private System.Windows.Forms.Label label2;
        private System.Windows.Forms.TextBox txtTurno;
        private System.Windows.Forms.Label label1;
        private System.Windows.Forms.DateTimePicker dtFim;
        private System.Windows.Forms.Label label26;
        private System.Windows.Forms.DateTimePicker dtIni;
        private System.Windows.Forms.Label label25;
        private System.Windows.Forms.Label label14;
        private System.Windows.Forms.Label label13;
        private System.Windows.Forms.Label label12;
        private System.Windows.Forms.Label label11;
        private System.Windows.Forms.Label label8;
        private System.Windows.Forms.Button btnProduto;
        private System.Windows.Forms.Button btnSetor;
        private System.Windows.Forms.Button btnVisualizar;
        private System.Windows.Forms.Label label15;
    }
}