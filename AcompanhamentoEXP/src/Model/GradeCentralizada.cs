using System.Collections.Generic;
using System.Windows.Forms;

namespace Apontamento.src.Model
{
    /// <summary>
    /// [2026-12-01 - RONALDO FAJAN] v1.1.0 - padrao visual pedido pelo usuario: TODAS as grades do app com
    /// celulas e titulos centralizados. Aplica nas grades da tela e nas que forem criadas depois (ControlAdded).
    /// O alinhamento e forcado na pintura (CellFormatting / CellPainting), que roda depois do que cada tela
    /// configura - assim nao precisa mexer nas colunas montadas em cada lugar.
    /// </summary>
    public static class GradeCentralizada
    {
        private static readonly HashSet<Control> vLIGADOS = new HashSet<Control>();

        public static void Aplica(Control raiz)
        {
            if (raiz == null || vLIGADOS.Contains(raiz))
            {
                return;
            }
            vLIGADOS.Add(raiz);
            raiz.Disposed += (s, e) => vLIGADOS.Remove(raiz);

            DataGridView g = raiz as DataGridView;
            if (g != null)
            {
                Liga(g);
                return;
            }

            foreach (Control c in raiz.Controls)
            {
                Aplica(c);
            }
            raiz.ControlAdded += (s, e) => Aplica(e.Control);
        }

        private static void Liga(DataGridView g)
        {
            g.DefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleCenter;
            g.ColumnHeadersDefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleCenter;
            g.CellFormatting += (s, e) => e.CellStyle.Alignment = DataGridViewContentAlignment.MiddleCenter;
            g.CellPainting += (s, e) =>
            {
                if (e.RowIndex == -1)
                {
                    e.CellStyle.Alignment = DataGridViewContentAlignment.MiddleCenter;
                }
            };
        }
    }
}
