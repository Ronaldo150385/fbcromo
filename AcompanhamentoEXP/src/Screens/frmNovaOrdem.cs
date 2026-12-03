using Apontamento.src.Model;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace AcompanhamentoEXP.src.Screens
{
    public partial class frmNovaOrdem : Form
    {
        string vProduto = "";
        public frmNovaOrdem()
        {
            InitializeComponent();
            //[2026-12-02 - RONALDO FAJAN] ajuda "?" (pedido do usuario: em todas as telas)
            global::Apontamento.src.Model.Ajuda.Instala(this, "NOVA_ORDEM", new System.Drawing.Point(ClientSize.Width - 37, 92));
        }

        private void btnTransp_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_PRODUTO";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                vProduto = result[1].ToString();
                txtProduto.Text = result[0].ToString();
                lblProduto.Text = result[2].ToString();
            }
        }

        private void lblTransp_TextChanged(object sender, EventArgs e)
        {

        }

        private void txtProduto_Leave(object sender, EventArgs e)
        {
            if (!txtProduto.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getProduto(txtProduto.Text, "S");
                if (dt != null && dt.Rows.Count > 0)
                {
                    vProduto = txtProduto.Text;
                    lblProduto.Text = dt.Rows[0]["Produto"].ToString();
                    txtProduto.Text = dt.Rows[0]["Id"].ToString();
                    

                    getComposicao("0");

                }
                else
                {
                    MessageBox.Show($"Produto da código [{txtProduto.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    lblProduto.Text = "";
                    txtProduto.Text = "";
                    vProduto = "";
                }
            }
            else
            {
                lblComposicao.Text = "";
            }
        }

        private void HandleConfirmar()
        {
            if (string.IsNullOrEmpty(txtProduto.Text) || string.IsNullOrEmpty(txtQtde.Text) || string.IsNullOrEmpty(txtComposicao.Text))
            {
                MessageBox.Show("Informe o produto/composição/quantidade", "Confirme", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            }
            else
            {
                if (MessageBox.Show("Deseja realmente criar uma nova ordem?", "Confirme", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
                {
                    Controller con = new Controller();
                    DataTable dt = new DataTable();
                    dt = con.CriaOrdem(txtProduto.Text, txtComposicao.Text, txtQtde.Text);
                    if (dt.Rows[0]["RETORNO"].ToString().Equals("OK"))
                    {
                        MessageBox.Show($"Ordem criada com sucesso!{Environment.NewLine}A ordem criada é a de número " + dt.Rows[0]["ORDEM"].ToString(), "Confirme", MessageBoxButtons.OK, MessageBoxIcon.Information);
                    }
                    else
                    {
                        MessageBox.Show(dt.Rows[0]["RETORNO"].ToString(), "Confirme", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    }
                }
            }
        }

        private void btnConfirmar_Click(object sender, EventArgs e)
        {
            HandleConfirmar();
        }

        private void txtQtde_KeyPress(object sender, KeyPressEventArgs e)
        {
            if (!char.IsControl(e.KeyChar) && !char.IsDigit(e.KeyChar) /*&& (e.KeyChar != '.')*/)
            {
                e.Handled = true;
            }else if(e.KeyChar == 13)
            {
                HandleConfirmar();
            }
        }

        private void getComposicao(string composicao)
        {
            if (!composicao.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getComposicao(txtProduto.Text, composicao);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblComposicao.Text = dt.Rows[0]["Descrição"].ToString();
                    txtComposicao.Text = composicao;
                }
                else
                {
                    MessageBox.Show($"Composição de código [{composicao}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    lblComposicao.Text = "";
                    txtComposicao.Text = "";
                }
            }
            else
            {
                lblComposicao.Text = "";
            }
        }

        private void txtComposicao_Leave(object sender, EventArgs e)
        {
            if (!txtProduto.Text.Equals(""))
            {
                getComposicao(txtComposicao.Text);
            }
            else
            {
                txtComposicao.Text = "";
                lblComposicao.Text = "";
            }
        }

        private void btnComposicao_Click(object sender, EventArgs e)
        {
            if (!txtProduto.Text.Equals(""))
            {
                frmBusca frm = new frmBusca();
                frm.procedure = "P_GET_COMPOSICAO_ORDEM2";
                frm.p1 = txtProduto.Text;
                frm.ShowDialog();
                var result = frm.result;
                if (result.Count > 0)
                {
                    txtComposicao.Text = result[0].ToString();
                    lblComposicao.Text = result[1].ToString();
                }
            }
        }

        private void txtProduto_Enter(object sender, EventArgs e)
        {
            txtProduto.Text = vProduto;
        }
    }
}
