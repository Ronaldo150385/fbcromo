using System.Windows.Forms;
using Apontamento.src.Model;

namespace Apontamento
{
    /// <summary>
    /// [2026-12-02 - RONALDO FAJAN] v1.2.0 - ajuda "?" em todas as telas (pedido do usuário). Na janela principal o "?"
    /// fica no canto direito do menu e abre a ajuda da aba que está na frente (na Estatísticas por Setor, a do setor
    /// selecionado, que é a mesma do "?" de cada setor). Textos em src/Model/AjudaTextos.cs.
    /// </summary>
    public partial class frmPrincipal
    {
        private void CriaAjuda()
        {
            ToolStripMenuItem vAJUDA = new ToolStripMenuItem("Ajuda desta tela", Ajuda.Icone(18));
            vAJUDA.Alignment = ToolStripItemAlignment.Right;
            vAJUDA.ForeColor = Ajuda.COR;
            vAJUDA.Font = new System.Drawing.Font(menuPrincipal.Font, System.Drawing.FontStyle.Bold);
            vAJUDA.ToolTipText = "Como usar a aba que está aberta";
            vAJUDA.Click += (s, e) => AbreAjudaAbaAtual();
            menuPrincipal.Items.Add(vAJUDA);
        }

        private void AbreAjudaAbaAtual()
        {
            TabPage vABA = tabControl1.SelectedTab;
            if (vABA != null && vABA == tpEstatSetor && tcSetor != null)
            {
                foreach (SetorPainel p in vPAINEIS)
                {
                    if (p.Aba == tcSetor.SelectedTab)
                    {
                        AbreAjudaSetor(p);
                        return;
                    }
                }
            }
            if (vABA == tpApontamento)
            {
                Ajuda.Abre(this, "APONTAMENTO");
            }
            else if (vABA == tabPage1)
            {
                Ajuda.Abre(this, "ORDENS_APONTADAS");
            }
            else
            {
                Ajuda.Abre(this, "PRINCIPAL");
            }
        }
    }
}
