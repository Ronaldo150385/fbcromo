using AcompanhamentoEXP.src.Model;
using Apontamento;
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
using static Apontamento.src.Model.Controller;

namespace AcompanhamentoEXP.src.Screens
{
    public partial class frmLogin : Form
    {
        public frmLogin()
        {
            InitializeComponent();
        }

        private void txtUsuario_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                txtSenha.Focus();
            }
        }

        private void txtSenha_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                logar();
            }
        }

        private void btnLogin_Click(object sender, EventArgs e)
        {
            logar();
        }


        private void logar()
        {
            try
            {
                Controller con = new Controller();
                string Result = con.RetornaUsuario(txtUsuario.Text.ToUpper(), txtSenha.Text.ToUpper());
                if (Result != String.Empty)
                {
                    MessageBox.Show(Result, "CCSTecno", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
                else
                {
                    this.Hide();
                    frmPrincipal frm = new frmPrincipal();
                    frm.Closed += (s, args) => this.Close();
                    frm.Show();
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Falha ao logar! " + ex.Message, "CCSTecno", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void frmLogin_Shown(object sender, EventArgs e)
        {
            // Obtém o valor do arquivo site.txt
            bool obrigaLogin = false; // ConfigHelper.GetSiteValue("LOGIN") == "S" ? true : false;
            if (!obrigaLogin)
            {
                Usuario.Id = 1;
                Usuario.Nome = "SISTEMA";

                this.Hide();
                frmPrincipal frm = new frmPrincipal();
                frm.Closed += (s, args) => this.Close();
                frm.Show();
            }

        }
    }
}
