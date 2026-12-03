namespace AcompanhamentoEXP.src.Screens
{
    partial class frmOrdemQtde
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
            this.lblOrdem = new System.Windows.Forms.Label();
            this.lblProduto = new System.Windows.Forms.Label();
            this.lblQtdeOrdem = new System.Windows.Forms.Label();
            this.lblQtde = new System.Windows.Forms.Label();
            this.txtQtde = new System.Windows.Forms.TextBox();
            this.btnVisualizar = new System.Windows.Forms.Button();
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
            // lblProduto
            //
            this.lblProduto.AutoEllipsis = true;
            this.lblProduto.Font = new System.Drawing.Font("Microsoft Sans Serif", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblProduto.Location = new System.Drawing.Point(16, 48);
            this.lblProduto.Name = "lblProduto";
            this.lblProduto.Size = new System.Drawing.Size(530, 22);
            this.lblProduto.TabIndex = 1;
            //
            // lblQtdeOrdem
            //
            this.lblQtdeOrdem.AutoSize = true;
            this.lblQtdeOrdem.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblQtdeOrdem.Location = new System.Drawing.Point(15, 82);
            this.lblQtdeOrdem.Name = "lblQtdeOrdem";
            this.lblQtdeOrdem.Size = new System.Drawing.Size(199, 24);
            this.lblQtdeOrdem.TabIndex = 2;
            this.lblQtdeOrdem.Text = "Quantidade da ordem:";
            //
            // lblQtde
            //
            this.lblQtde.AutoSize = true;
            this.lblQtde.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.lblQtde.Location = new System.Drawing.Point(15, 125);
            this.lblQtde.Name = "lblQtde";
            this.lblQtde.Size = new System.Drawing.Size(231, 24);
            this.lblQtde.TabIndex = 3;
            this.lblQtde.Text = "Quantidade para imprimir:";
            //
            // txtQtde
            //
            this.txtQtde.Font = new System.Drawing.Font("Microsoft Sans Serif", 14.25F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtQtde.Location = new System.Drawing.Point(258, 122);
            this.txtQtde.Name = "txtQtde";
            this.txtQtde.Size = new System.Drawing.Size(120, 29);
            this.txtQtde.TabIndex = 0;
            this.txtQtde.KeyDown += new System.Windows.Forms.KeyEventHandler(this.txtQtde_KeyDown);
            //
            // btnVisualizar
            //
            this.btnVisualizar.FlatStyle = System.Windows.Forms.FlatStyle.Flat;
            this.btnVisualizar.Font = new System.Drawing.Font("Microsoft Sans Serif", 14F);
            this.btnVisualizar.Location = new System.Drawing.Point(19, 172);
            this.btnVisualizar.Name = "btnVisualizar";
            this.btnVisualizar.Size = new System.Drawing.Size(527, 49);
            this.btnVisualizar.TabIndex = 1;
            this.btnVisualizar.Text = "VISUALIZAR ORDEM DE PRODUÇÃO";
            this.btnVisualizar.UseVisualStyleBackColor = true;
            this.btnVisualizar.Click += new System.EventHandler(this.btnVisualizar_Click);
            //
            // frmOrdemQtde
            //
            this.AutoScaleDimensions = new System.Drawing.SizeF(6F, 13F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.BackColor = System.Drawing.Color.White;
            this.ClientSize = new System.Drawing.Size(564, 238);
            this.Controls.Add(this.btnVisualizar);
            this.Controls.Add(this.txtQtde);
            this.Controls.Add(this.lblQtde);
            this.Controls.Add(this.lblQtdeOrdem);
            this.Controls.Add(this.lblProduto);
            this.Controls.Add(this.lblOrdem);
            this.FormBorderStyle = System.Windows.Forms.FormBorderStyle.FixedDialog;
            this.MaximizeBox = false;
            this.MinimizeBox = false;
            this.Name = "frmOrdemQtde";
            this.StartPosition = System.Windows.Forms.FormStartPosition.CenterScreen;
            this.Text = "Ordem de Produção - Quantidade";
            this.Shown += new System.EventHandler(this.frmOrdemQtde_Shown);
            this.ResumeLayout(false);
            this.PerformLayout();

        }

        #endregion

        private System.Windows.Forms.Label lblOrdem;
        private System.Windows.Forms.Label lblProduto;
        private System.Windows.Forms.Label lblQtdeOrdem;
        private System.Windows.Forms.Label lblQtde;
        private System.Windows.Forms.TextBox txtQtde;
        private System.Windows.Forms.Button btnVisualizar;
    }
}
