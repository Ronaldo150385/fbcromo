using System;
using System.Windows.Forms;

namespace Apontamento
{
    partial class frmEtiqueta
    {
        private System.ComponentModel.IContainer components = null;
        private ComboBox cmbOrdem;
        private TextBox txtProduto;
        private TextBox txtQtde;
        private ComboBox cmbImpressora;
        private Button btnImprimir;
        private Label lblProduto;
        private Label lblOrdem;
        private Label lblQtde;
        private Label lblImpressora;
        private RadioButton rbDireto;
        private RadioButton rbPDF;
        private TextBox txtPreview;

        protected override void Dispose(bool disposing)
        {
            if (disposing && (components != null))
                components.Dispose();
            base.Dispose(disposing);
        }

        private void InitializeComponent()
        {
            this.cmbOrdem = new System.Windows.Forms.ComboBox();
            this.txtProduto = new System.Windows.Forms.TextBox();
            this.txtQtde = new System.Windows.Forms.TextBox();
            this.cmbImpressora = new System.Windows.Forms.ComboBox();
            this.btnImprimir = new System.Windows.Forms.Button();
            this.lblProduto = new System.Windows.Forms.Label();
            this.lblOrdem = new System.Windows.Forms.Label();
            this.lblQtde = new System.Windows.Forms.Label();
            this.lblImpressora = new System.Windows.Forms.Label();
            this.rbDireto = new System.Windows.Forms.RadioButton();
            this.rbPDF = new System.Windows.Forms.RadioButton();
            this.txtPreview = new System.Windows.Forms.TextBox();
            this.SuspendLayout();
            // 
            // cmbOrdem
            // 
            this.cmbOrdem.AutoCompleteMode = System.Windows.Forms.AutoCompleteMode.SuggestAppend;
            this.cmbOrdem.AutoCompleteSource = System.Windows.Forms.AutoCompleteSource.ListItems;
            this.cmbOrdem.Location = new System.Drawing.Point(100, 20);
            this.cmbOrdem.Name = "cmbOrdem";
            this.cmbOrdem.Size = new System.Drawing.Size(150, 24);
            this.cmbOrdem.TabIndex = 0;
            this.cmbOrdem.SelectedIndexChanged += new System.EventHandler(this.cmbOrdem_SelectedIndexChanged);
            // 
            // txtProduto
            // 
            this.txtProduto.Location = new System.Drawing.Point(100, 50);
            this.txtProduto.Name = "txtProduto";
            this.txtProduto.ReadOnly = true;
            this.txtProduto.Size = new System.Drawing.Size(300, 22);
            this.txtProduto.TabIndex = 1;
            // 
            // txtQtde
            // 
            this.txtQtde.Location = new System.Drawing.Point(100, 80);
            this.txtQtde.Name = "txtQtde";
            this.txtQtde.Size = new System.Drawing.Size(100, 22);
            this.txtQtde.TabIndex = 2;
            // 
            // cmbImpressora
            // 
            this.cmbImpressora.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
            this.cmbImpressora.Location = new System.Drawing.Point(100, 110);
            this.cmbImpressora.Name = "cmbImpressora";
            this.cmbImpressora.Size = new System.Drawing.Size(300, 24);
            this.cmbImpressora.TabIndex = 3;
            // 
            // btnImprimir
            // 
            this.btnImprimir.Location = new System.Drawing.Point(100, 390);
            this.btnImprimir.Name = "btnImprimir";
            this.btnImprimir.Size = new System.Drawing.Size(150, 30);
            this.btnImprimir.TabIndex = 4;
            this.btnImprimir.Text = "Imprimir Etiqueta";
            this.btnImprimir.UseVisualStyleBackColor = true;
            this.btnImprimir.Click += new System.EventHandler(this.btnImprimir_Click);
            // 
            // lblProduto
            // 
            this.lblProduto.AutoSize = true;
            this.lblProduto.Location = new System.Drawing.Point(20, 53);
            this.lblProduto.Name = "lblProduto";
            this.lblProduto.Size = new System.Drawing.Size(62, 17);
            this.lblProduto.TabIndex = 6;
            this.lblProduto.Text = "Produto:";
            // 
            // lblOrdem
            // 
            this.lblOrdem.AutoSize = true;
            this.lblOrdem.Location = new System.Drawing.Point(20, 23);
            this.lblOrdem.Name = "lblOrdem";
            this.lblOrdem.Size = new System.Drawing.Size(55, 17);
            this.lblOrdem.TabIndex = 5;
            this.lblOrdem.Text = "Ordem:";
            // 
            // lblQtde
            // 
            this.lblQtde.AutoSize = true;
            this.lblQtde.Location = new System.Drawing.Point(20, 83);
            this.lblQtde.Name = "lblQtde";
            this.lblQtde.Size = new System.Drawing.Size(86, 17);
            this.lblQtde.TabIndex = 7;
            this.lblQtde.Text = "Quantidade:";
            // 
            // lblImpressora
            // 
            this.lblImpressora.AutoSize = true;
            this.lblImpressora.Location = new System.Drawing.Point(20, 113);
            this.lblImpressora.Name = "lblImpressora";
            this.lblImpressora.Size = new System.Drawing.Size(82, 17);
            this.lblImpressora.TabIndex = 8;
            this.lblImpressora.Text = "Impressora:";
            // 
            // rbDireto
            // 
            this.rbDireto.Checked = true;
            this.rbDireto.Location = new System.Drawing.Point(100, 150);
            this.rbDireto.Name = "rbDireto";
            this.rbDireto.Size = new System.Drawing.Size(104, 24);
            this.rbDireto.TabIndex = 9;
            this.rbDireto.TabStop = true;
            this.rbDireto.Text = "Impressora";
            // 
            // rbPDF
            // 
            this.rbPDF.Location = new System.Drawing.Point(210, 150);
            this.rbPDF.Name = "rbPDF";
            this.rbPDF.Size = new System.Drawing.Size(104, 24);
            this.rbPDF.TabIndex = 10;
            this.rbPDF.Text = "PDF";
            this.rbPDF.Visible = false;
            // 
            // txtPreview
            // 
            this.txtPreview.Location = new System.Drawing.Point(20, 190);
            this.txtPreview.Multiline = true;
            this.txtPreview.Name = "txtPreview";
            this.txtPreview.ReadOnly = true;
            this.txtPreview.Size = new System.Drawing.Size(500, 180);
            this.txtPreview.TabIndex = 11;
            // 
            // frmEtiqueta
            // 
            this.ClientSize = new System.Drawing.Size(550, 450);
            this.Controls.Add(this.cmbOrdem);
            this.Controls.Add(this.txtProduto);
            this.Controls.Add(this.txtQtde);
            this.Controls.Add(this.cmbImpressora);
            this.Controls.Add(this.btnImprimir);
            this.Controls.Add(this.lblOrdem);
            this.Controls.Add(this.lblProduto);
            this.Controls.Add(this.lblQtde);
            this.Controls.Add(this.lblImpressora);
            this.Controls.Add(this.rbDireto);
            this.Controls.Add(this.rbPDF);
            this.Controls.Add(this.txtPreview);
            this.Name = "frmEtiqueta";
            this.Text = "Impressão de Etiqueta";
            this.ResumeLayout(false);
            this.PerformLayout();

        }
    }
}
