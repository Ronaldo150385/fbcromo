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
    public partial class frmApontaOrdemTempo : Form
    {
        public string ordem, centro, operacao, inicio, fim, operador, org, fil, seq, seq_operacao;


        private void frmApontaOrdemTempo_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Escape)
            {
                this.Close();
            }
        }

        private void label4_Click(object sender, EventArgs e)
        {

        }

        private void cmbMaquina_KeyUp(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                txtSenha.Focus();
            }
        }

        private void cmbTipo_KeyUp(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                if (cmbMaquina.Visible)
                {
                    cmbMaquina.Focus();
                }
                else
                {
                    txtSenha.Focus();
                }
            }
        }

        private void txtSenha_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                Apontar();
            }
        }

        private void btnConfirmar_Click(object sender, EventArgs e)
        {
            Apontar();
        }

        private void Apontar()
        {

            try
            {
                if (cmbTipo.Text != "INÍCIO" && cmbTipo.Text != "FIM")
                {
                    MessageBox.Show("Tipo de apontamento inválido", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    return;
                }


                /*if (cmbOperadores.SelectedIndex <= -1)
                {
                    MessageBox.Show("Informe o operador", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    return;
                }*/


                if (string.IsNullOrEmpty(txtSenha.Text))
                {
                    MessageBox.Show("Informe a senha", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    return;
                }


                Controller con = new Controller();
                DataTable dt = con.ApontaOrdemTempo(org, fil, ordem, seq, seq_operacao,
                    cmbTipo.Text == "INÍCIO" ? "INI" : "FIM", centro,
                    !cmbMaquina.Visible ? "N" : cmbMaquina.SelectedValue.ToString(),
                    operacao,
                    cmbOperadores.SelectedValue.ToString(),
                   // "0",
                    txtSenha.Text
                   );

                if (dt.Rows[0]["RETORNO"].ToString() == "ERRO")
                {
                    MessageBox.Show(dt.Rows[0]["MSG"].ToString(), "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                }
                else
                {
                    //MessageBox.Show(dt.Rows[0]["MSG"].ToString(), "Informação 2", MessageBoxButtons.OK, MessageBoxIcon.Information);
                    this.DialogResult = DialogResult.OK;
                    this.Close();
                    
                }

            }
            catch (Exception ex)
            {
                MessageBox.Show("Error: " + ex.Message, "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);

            }

        }

        public frmApontaOrdemTempo()
        {
            InitializeComponent();
            //[2026-12-02 - RONALDO FAJAN] ajuda "?" (pedido do usuario: em todas as telas)
            global::Apontamento.src.Model.Ajuda.Instala(this, "APONTA_TEMPO");
        }

        private void getUsuarios()
        {
            Controller con = new Controller();
            DataTable dt = con.GetUsuarios();

            cmbOperadores.ValueMember = "GRU_IN_CODIGO";
            cmbOperadores.DisplayMember = "GRU_ST_NOME";
            cmbOperadores.DataSource = dt;
            cmbOperadores.SelectedIndex = 0;

        }

        private void getMaquinas()
        {
            lblMaquina.Visible = false;
            cmbMaquina.Visible = false;
            cmbMaquina.Items.Clear();
            Controller con = new Controller();
            DataTable dt = con.GetMaquinasCentro(centro);

            if (dt.Rows.Count > 1)// SEMPRE VEM O SELECIONE, POR ISSO MAIOR QUE 1
            {
                lblMaquina.Visible = true;
                cmbMaquina.Visible = true;
                cmbMaquina.ValueMember = "CMAQ_IN_CODIGO";
                cmbMaquina.DisplayMember = "CMAQ_ST_DESCRICAO";
                cmbMaquina.DataSource = dt;
                cmbMaquina.SelectedIndex = 0;
            }


        }

        private void frmApontaOrdemTempo_Shown(object sender, EventArgs e)
        {
            this.KeyPreview = true;
            getMaquinas();
            cmbTipo.SelectedValue = 0;
            getUsuarios();
            txtSenha.Text = "";
            lblOrdem.Text = "Ordem: " + ordem;
            lblOperacao.Text = "Operação: " + operacao;
            lblInicio.Text = "Início: " + inicio;
            lblFim.Text = "Fim: " + fim;
            if (!string.IsNullOrEmpty(operador))
            {
                cmbOperadores.SelectedValue = operador;
            }

        }


    }
}
