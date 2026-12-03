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
    public partial class frmListagem : Form
    {
        public string vTipo;

        public frmListagem()
        {
            //[2026-12-01 - RONALDO FAJAN] v1.1.0 - grades centralizadas (padrao do app)
            Load += (sGrade, eGrade) => Apontamento.src.Model.GradeCentralizada.Aplica(this);
            InitializeComponent();
        }

        private void btnFiltrar_Click(object sender, EventArgs e)
        {
            if (vTipo.Equals("PROD"))
            {
                GetProdutividade();
            }
            else
            {
                GetParadas();
            }
        }

        private void GetParadas()
        {
            try
            {
                Cursor.Current = Cursors.WaitCursor;
                DataTable dt = new DataTable();
                Controller ct = new Controller();
                dt = ct.GetParadas(dtIni.Text, dtFim.Text, txtCentro.Text, txtCelula.Text);

                gListagem.DataSource = dt;
                gListagem.AutoGenerateColumns = true;
                gListagem.AutoResizeColumns();
                //  gRessuprimento.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
                Cursor.Current = Cursors.Default;

                gListagem.AllowUserToOrderColumns = true;
                gListagem.AllowUserToOrderColumns = true;
                gListagem.AllowUserToResizeColumns = true;

                /*gListagem.Columns["ALM_IN_CODIGO"].Visible = false;
                gListagem.Columns["LOC_IN_CODIGO"].Visible = false;

                gListagem.Columns["Produto"].Width = 150;
                gListagem.Columns["Alternativo"].Width = 90;*/

                gListagem.AllowUserToOrderColumns = true;
                gListagem.AllowUserToOrderColumns = true;
                gListagem.AllowUserToResizeColumns = true;
                gListagem.AllowUserToResizeRows = true;



            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Listagem", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }


        private void GetProdutividade()
        {
            try
            {
                Cursor.Current = Cursors.WaitCursor;
                DataTable dt = new DataTable();
                Controller ct = new Controller();
                dt = ct.GetProdutividade(dtIni.Text, dtFim.Text, txtCentro.Text, txtCelula.Text, txtOrdem.Text);

                gListagem.DataSource = dt;
                gListagem.AutoGenerateColumns = true;
                gListagem.AutoResizeColumns();
                //  gRessuprimento.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
                Cursor.Current = Cursors.Default;

                gListagem.AllowUserToOrderColumns = true;
                gListagem.AllowUserToOrderColumns = true;
                gListagem.AllowUserToResizeColumns = true;

                /*gListagem.Columns["ALM_IN_CODIGO"].Visible = false;
                gListagem.Columns["LOC_IN_CODIGO"].Visible = false;

                gListagem.Columns["Produto"].Width = 150;
                gListagem.Columns["Alternativo"].Width = 90;*/

                gListagem.AllowUserToOrderColumns = true;
                gListagem.AllowUserToOrderColumns = true;
                gListagem.AllowUserToResizeColumns = true;
                gListagem.AllowUserToResizeRows = true;



            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Listagem", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }


    }
}
