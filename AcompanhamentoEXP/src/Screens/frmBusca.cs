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
    public partial class frmBusca : Form
    {
        public string procedure;
        public string p1;
        public string pacote = "CCS_PCK_APONTAMENTO";
        public List<string> result = new List<string>();
        DataTable dt = new DataTable();

        public frmBusca()
        {
            //[2026-12-01 - RONALDO FAJAN] v1.1.0 - grades centralizadas (padrao do app)
            Load += (sGrade, eGrade) => Apontamento.src.Model.GradeCentralizada.Aplica(this);
            InitializeComponent();
            //[2026-12-02 - RONALDO FAJAN] ajuda "?" (pedido do usuario: em todas as telas) - no rodape, ao lado do Selecionar (o Filtrar ocupa o canto de cima)
            var vAJUDA = global::Apontamento.src.Model.Ajuda.Instala(this, "BUSCA", new System.Drawing.Point(ClientSize.Width - 185, ClientSize.Height - 40));
            vAJUDA.Anchor = AnchorStyles.Bottom | AnchorStyles.Right;
        }

        private void frmBusca_Shown(object sender, EventArgs e)
        {
            filtrar();
        }

        private void filtrar()
        {
            result.Clear();
            Controller con = new Controller();
            dt = con.getPesquisa(procedure, txtFiltro.Text, p1, pacote);

            Grid.DataSource = null;
            // Grid.SetDoubleBuffered();
            Grid.DataSource = dt;
            Grid.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
            Grid.DefaultCellStyle.WrapMode = DataGridViewTriState.True;
        }

        private void btnSelecionar_Click(object sender, EventArgs e)
        {
            SelecionaItem();
        }

        private void SelecionaItem()
        {
            // popula lista com todas as colunas da linha selecionada para capturar quando fechar esse form
            result.Clear();
            for (int i = 0; i < Grid.ColumnCount; i++)
            {
                result.Add(Grid.CurrentRow.Cells[i].Value.ToString());
            }
            this.Close();
        }

        private void Grid_CellDoubleClick(object sender, DataGridViewCellEventArgs e)
        {
            SelecionaItem();
        }

        private void txtFiltro_KeyPress(object sender, KeyPressEventArgs e)
        {
            if(e.KeyChar == 13)
            {
                filtrar();
            }
        }

        private void btnFiltrar_Click(object sender, EventArgs e)
        {
            filtrar();
        }
    }
}
