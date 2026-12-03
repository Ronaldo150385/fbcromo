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

namespace Apontamento.src.Screens.Relatorios
{
    public partial class frmApontarParada : Form
    {
        public string centroId, centroNome, filial;

        private void frmApontarParada_Shown(object sender, EventArgs e)
        {
            txtCentro.Text = "Centro de Trabalho: " + centroNome;
            getMaquinas();

            if (cmbMaquina.Visible)
            {
                cmbMaquina.Focus();
            }
            else
            {
                cmbMotivo.Focus();
            }

            this.KeyPreview = true;
        }

        private void GetMotivosValCiclo()
        {
            cmbMotivo.Items.Clear();
            Controller con = new Controller();
            DataTable dt = con.GetParadasValCiclo(centroId, !cmbMaquina.Visible ? "N" : cmbMaquina.SelectedValue.ToString());

            if (dt.Rows.Count > 1)// SEMPRE VEM O SELECIONE, POR ISSO MAIOR QUE 1
            {
                cmbMotivo.ValueMember = "ATI_IN_CODIGO";
                cmbMotivo.DisplayMember = "ATI_ST_NOME";
                cmbMotivo.DataSource = dt;
                cmbMotivo.SelectedIndex = 0;
                if (dt.Rows[0]["PARADA_ABERTA"].ToString().Equals("S"))
                {
                    cmbMotivo.SelectedValue = dt.Rows[0]["ATI_IN_CODIGO_AB"].ToString();
                    cmbMotivo.Enabled = false;
                    txtSenha.Focus();
                }
            }
          

        }

        private void getMaquinas()
        {
            lblMaquina.Visible = false;
            cmbMaquina.Visible = false;
            Controller con = new Controller();
            DataTable dt = con.GetMaquinasCentro(centroId);

            if (dt.Rows.Count > 1)// SEMPRE VEM O SELECIONE, POR ISSO MAIOR QUE 1
            {
                lblMaquina.Visible = true;
                cmbMaquina.Visible = true;
                cmbMaquina.ValueMember = "CMAQ_IN_CODIGO";
                cmbMaquina.DisplayMember = "CMAQ_ST_DESCRICAO";
                cmbMaquina.DataSource = dt;
                cmbMaquina.SelectedIndex = 0;
            }
            else
            {
                GetMotivosValCiclo();
            }
        }

        private void cmbMaquina_SelectedIndexChanged(object sender, EventArgs e)
        {
            GetMotivosValCiclo();
        }

        private void btnConfirmar_Click(object sender, EventArgs e)
        {
            Apontar();
        }

        private void txtSenha_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                Apontar();
            }
        }

        private void cmbMaquina_KeyUp(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                cmbMotivo.Focus();
            }
        }

        private void cmbMotivo_KeyUp(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                txtSenha.Focus();
            }
        }

        private void frmApontarParada_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Escape)
            {
                this.Close();
            }
        }

        private void Apontar()
        {
           // if (MessageBox.Show("Deseja realmente apontar?", "Confirme", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
           // {


                if (string.IsNullOrEmpty(txtSenha.Text))
                {
                    MessageBox.Show("Informe a senha", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    return;
                }

                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.ApontarParada(filial, centroId, !cmbMaquina.Visible ? "N" : cmbMaquina.SelectedValue.ToString(), cmbMotivo.SelectedValue.ToString(), txtSenha.Text);

                if (!string.IsNullOrEmpty(dt.Rows[0][0].ToString()) && !dt.Rows[0][0].ToString().Equals("OK"))
                {
                    MessageBox.Show( dt.Rows[0]["MSG"].ToString(), "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
                else
                {
                    MessageBox.Show(dt.Rows[0]["MSG"].ToString(), "Informação", MessageBoxButtons.OK, MessageBoxIcon.Information);
                    this.Close();
                }
           // }
        }

        public frmApontarParada()
        {
            InitializeComponent();
        }
    }
}
