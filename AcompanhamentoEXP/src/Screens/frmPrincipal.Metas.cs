using System;
using System.Windows.Forms;

namespace Apontamento
{
    /// <summary>
    /// [2026-12-02 - RONALDO FAJAN] v1.2.0 - Metas de Produção no lugar da aba "Estatísticas" (Desempenho, Paradas e
    /// Acompanhamento Produção saem do processo, pedido do usuário: o acompanhamento por setor ficou na aba
    /// Estatísticas por Setor). Conteúdo em PainelMetas.cs; botão "Tela cheia (TV)".
    /// [2026-12-02 - RONALDO FAJAN] pedido do usuário: as duas telas de metas sob o mesmo guarda-chuva, no "Menu"
    /// (Metas de Produção = Montagem/Metalização/Desgalho; Metas da Injeção = FB e MB), cada uma em janela própria.
    /// O "Relatórios" saiu do Menu (fica só com as metas).
    /// </summary>
    public partial class frmPrincipal
    {
        private void CriaAbaMetas()
        {
            //a aba Estatisticas sai do app (nada dela e carregado)
            IntPtr vHANDLE = tabControl1.Handle;
            tabControl1.TabPages.Remove(tpEstatisticas);

            //Menu: so as metas (Relatorios e Listagem ficam ocultos)
            relatóriosToolStripMenuItem.Visible = false;
            listagemToolStripMenuItem.Visible = false;
            ToolStripMenuItem vMENU_PROD = new ToolStripMenuItem("Meta MMD");   //[2026-12-02] usuario: Montagem, Metalizacao e Desgalho
            vMENU_PROD.Click += (s, e) => new frmMetasJanela("PROD").Show(this);
            ToolStripMenuItem vMENU_INJ = new ToolStripMenuItem("Metas da Injeção");
            vMENU_INJ.Click += (s, e) => new frmMetasJanela("INJ").Show(this);
            menuToolStripMenuItem.DropDownItems.Add(vMENU_PROD);
            menuToolStripMenuItem.DropDownItems.Add(vMENU_INJ);
        }
    }
}
