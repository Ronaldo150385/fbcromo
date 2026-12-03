using System;
using System.Collections.Generic;
using System.Globalization;
using System.Windows.Forms;

namespace AcompanhamentoEXP.src.Screens
{
    /// <summary>
    /// [2026-11-05 - RONALDO FAJAN] Ordem de Producao com quantidade digitada.
    /// Abre o mesmo Ordem_Producao_CCS.rpt da opcao Imprimir > Ordem; so o "QTD." do
    /// cabecalho sai com a quantidade informada aqui. Materiais e roteiro continuam com
    /// os valores da ordem inteira (decisao do usuario). Nada e gravado no banco.
    /// </summary>
    public partial class frmOrdemQtde : Form
    {
        private string ordem;

        public frmOrdemQtde(string ordem, string produto, string qtdeOrdem)
        {
            InitializeComponent();
            //[2026-12-02 - RONALDO FAJAN] ajuda "?" (pedido do usuario: em todas as telas)
            global::Apontamento.src.Model.Ajuda.Instala(this, "ORDEM_QTDE");

            this.ordem = ordem;
            lblOrdem.Text = "Ordem: " + ordem;
            lblProduto.Text = produto;
            lblQtdeOrdem.Text = "Quantidade da ordem: " + qtdeOrdem;
            txtQtde.Text = qtdeOrdem;
        }

        private void frmOrdemQtde_Shown(object sender, EventArgs e)
        {
            txtQtde.Focus();
            txtQtde.SelectAll();
        }

        private void txtQtde_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                e.SuppressKeyPress = true;
                Visualizar();
            }
        }

        private void btnVisualizar_Click(object sender, EventArgs e)
        {
            Visualizar();
        }

        private void Visualizar()
        {
            decimal qtde;
            if (!decimal.TryParse(txtQtde.Text.Trim(), NumberStyles.Number, new CultureInfo("pt-BR"), out qtde) || qtde <= 0)
            {
                MessageBox.Show("Informe uma quantidade maior que zero.", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                txtQtde.Focus();
                txtQtde.SelectAll();
                return;
            }

            frmRelatorio frm = new frmRelatorio();
            frm.report = "Ordem_Producao_CCS.rpt";
            List<object> valores = new List<object>();
            valores.Add(ordem);
            frm.valores = valores;
            frm.qtdeImpressa = qtde;
            frm.Text = "Ordem de Produção " + ordem + " - quantidade " + qtde.ToString("#,##0.###", new CultureInfo("pt-BR"));
            frm.Show();

            this.Close();
        }
    }
}
