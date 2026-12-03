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

namespace Apontamento.src.Screens
{
    public partial class frmEscolheOperador : Form
    {
        public string operador, senha, operadorIn;
        public frmEscolheOperador()
        {
            InitializeComponent();
            //[2026-12-02 - RONALDO FAJAN] ajuda "?" (pedido do usuario: em todas as telas)
            global::Apontamento.src.Model.Ajuda.Instala(this, "ESCOLHE_OPERADOR");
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

        private void frmEscolheOperador_Shown(object sender, EventArgs e)
        {
            txtSenha.Text = "";
            getUsuarios();

            if (!string.IsNullOrEmpty(operadorIn))
            {
                cmbOperadores.SelectedValue = operadorIn;
            }
        }

        private void btnConfirmar_Click(object sender, EventArgs e)
        {
            operador = cmbOperadores.SelectedValue.ToString();
            senha = txtSenha.Text;

            this.Close();
        }
    }
}
