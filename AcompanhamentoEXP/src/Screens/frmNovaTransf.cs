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
    public partial class frmNovaTransf : Form
    {
        public string id = "";
        public frmNovaTransf()
        {
            InitializeComponent();
        }

        private void btnConfirmar_Click(object sender, EventArgs e)
        {
            Controller con = new Controller();

            if (string.IsNullOrEmpty(txtDescricao.Text))
            {
                MessageBox.Show("Informe uma descrição", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }

            if (string.IsNullOrEmpty(txtAmxOriTransfRessup.Text) || string.IsNullOrEmpty(txtLocOriTransfRessup.Text))
            {
                MessageBox.Show("Informe o almoxarifado/localização de origem", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }

            if (string.IsNullOrEmpty(txtAmxDestTransfRessup.Text) || string.IsNullOrEmpty(txtLocDestTransfRessup.Text))
            {
                MessageBox.Show("Informe o almoxarifado/localização de destino", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }

            DataTable dt = con.CrudTransf("0", txtDescricao.Text, "I", txtAmxOriTransfRessup.Text, txtLocOriTransfRessup.Text, txtAmxDestTransfRessup.Text, txtLocDestTransfRessup.Text, cbUsoConsumo.Checked ? "S" : "N");

            if (dt != null && dt.Rows.Count > 0 && dt.Columns.Contains("RETORNO") && dt.Rows[0]["RETORNO"].ToString().Equals("OK")) {
               // MessageBox.Show("Operação realizada com sucesso! Id da transferência: " + dt.Rows[0]["CODIGO"].ToString(), "Informação", MessageBoxButtons.OK, MessageBoxIcon.Information);
                this.Close();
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

        private void frmNovaTransf_Shown(object sender, EventArgs e)
        {
            cbUsoConsumo.Checked = false;
        }
    }
}
