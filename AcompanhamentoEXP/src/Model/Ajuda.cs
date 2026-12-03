using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Windows.Forms;

namespace Apontamento.src.Model
{
    /// <summary>
    /// [2026-12-02 - RONALDO FAJAN] v1.2.0 - ajuda "?" em todas as telas do app (pedido do usuário).
    /// Mesmo visual do "?" da Estatísticas por Setor: botão redondo azul que abre a janela "como usar esta tela".
    /// Os textos ficam em AjudaTextos.cs, por chave de tela.
    /// </summary>
    public sealed class EscritorAjuda
    {
        private readonly RichTextBox rtb;
        private static readonly Font fTit = new Font("Segoe UI", 12F, FontStyle.Bold);
        private static readonly Font fSub = new Font("Segoe UI", 10F, FontStyle.Bold);
        private static readonly Font fTxt = new Font("Segoe UI", 10F);
        private static readonly Color cTit = Color.FromArgb(30, 100, 180);

        public EscritorAjuda(RichTextBox r) { rtb = r; }

        /// <summary>Título de seção (com linha em branco antes, menos no primeiro).</summary>
        public void T(string t)
        {
            if (rtb.TextLength > 0) { rtb.SelectionFont = fTxt; rtb.AppendText("\n"); }
            rtb.SelectionFont = fTit; rtb.SelectionColor = cTit; rtb.AppendText(t + "\n");
        }

        /// <summary>Item com marcador: nome em negrito + explicação.</summary>
        public void I(string nome, string txt)
        {
            rtb.SelectionBullet = true; rtb.SelectionIndent = 8; rtb.BulletIndent = 12;
            rtb.SelectionFont = fSub; rtb.SelectionColor = Color.FromArgb(40, 40, 40); rtb.AppendText(nome + ": ");
            rtb.SelectionFont = fTxt; rtb.SelectionColor = Color.FromArgb(60, 60, 60); rtb.AppendText(txt + "\n");
            rtb.SelectionBullet = false; rtb.SelectionIndent = 0;
        }

        /// <summary>Item com marcador, só texto.</summary>
        public void B(string txt)
        {
            rtb.SelectionBullet = true; rtb.SelectionIndent = 8; rtb.BulletIndent = 12;
            rtb.SelectionFont = fTxt; rtb.SelectionColor = Color.FromArgb(60, 60, 60); rtb.AppendText(txt + "\n");
            rtb.SelectionBullet = false; rtb.SelectionIndent = 0;
        }

        /// <summary>Parágrafo.</summary>
        public void P(string txt)
        {
            rtb.SelectionFont = fTxt; rtb.SelectionColor = Color.FromArgb(60, 60, 60); rtb.AppendText(txt + "\n");
        }
    }

    public static class Ajuda
    {
        public static readonly Color COR = Color.FromArgb(30, 136, 229);

        /// <summary>Botão redondo "?" (31x31).</summary>
        public static Button Botao(string dica, EventHandler click)
        {
            Button b = new Button();
            b.Text = "?";
            b.Font = new Font("Segoe UI", 12F, FontStyle.Bold);
            b.ForeColor = Color.White;
            b.BackColor = COR;
            b.FlatStyle = FlatStyle.Flat;
            b.FlatAppearance.BorderSize = 0;
            b.Size = new Size(31, 31);
            b.Cursor = Cursors.Hand;
            b.TabStop = false;
            GraphicsPath vCIRC = new GraphicsPath();
            vCIRC.AddEllipse(0, 0, 31, 31);
            b.Region = new Region(vCIRC);
            new ToolTip().SetToolTip(b, dica ?? "Como usar esta tela");
            if (click != null) b.Click += click;
            return b;
        }

        /// <summary>Ícone do "?" para menus (ToolStrip).</summary>
        public static Bitmap Icone(int tam)
        {
            Bitmap bmp = new Bitmap(tam, tam);
            using (Graphics g = Graphics.FromImage(bmp))
            using (SolidBrush br = new SolidBrush(COR))
            using (Font f = new Font("Segoe UI", tam * 0.5f, FontStyle.Bold, GraphicsUnit.Pixel))
            using (StringFormat sf = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center })
            {
                g.SmoothingMode = SmoothingMode.AntiAlias;
                g.TextRenderingHint = System.Drawing.Text.TextRenderingHint.AntiAliasGridFit;
                g.FillEllipse(br, 0, 0, tam - 1, tam - 1);
                g.DrawString("?", f, Brushes.White, new RectangleF(0, 0, tam, tam), sf);
            }
            return bmp;
        }

        /// <summary>Abre a ajuda de uma tela pela chave (AjudaTextos).</summary>
        public static void Abre(IWin32Window dono, string chave)
        {
            AjudaTextos.Texto t = AjudaTextos.Busca(chave);
            if (t == null)
            {
                MessageBox.Show(dono, "Ajuda ainda não disponível para esta tela.", "Ajuda", MessageBoxButtons.OK, MessageBoxIcon.Information);
                return;
            }
            Abre(dono, t.Titulo, t.Monta);
        }

        /// <summary>Janela "como usar esta tela" (texto formatado, só leitura).</summary>
        public static void Abre(IWin32Window dono, string titulo, Action<EscritorAjuda> monta)
        {
            using (Form frm = new Form())
            {
                frm.Text = titulo + ": como usar esta tela";
                frm.StartPosition = dono == null ? FormStartPosition.CenterScreen : FormStartPosition.CenterParent;
                frm.Size = new Size(820, 680);
                frm.MinimizeBox = false;
                frm.MaximizeBox = false;
                frm.ShowIcon = false;
                frm.ShowInTaskbar = false;
                frm.BackColor = Color.White;
                frm.KeyPreview = true;
                frm.KeyDown += (s, e) => { if (e.KeyCode == Keys.Escape) frm.Close(); };
                //a tela da TV fica por cima de tudo; a ajuda precisa ficar por cima dela
                Form vDONO = dono as Form;
                if (vDONO != null && vDONO.TopMost) frm.TopMost = true;

                RichTextBox rtb = new RichTextBox();
                rtb.Dock = DockStyle.Fill;
                rtb.ReadOnly = true;
                rtb.BorderStyle = BorderStyle.None;
                rtb.BackColor = Color.White;
                rtb.Font = new Font("Segoe UI", 10F);
                rtb.DetectUrls = false;
                monta(new EscritorAjuda(rtb));
                rtb.SelectionStart = 0;

                Panel pn = new Panel { Dock = DockStyle.Fill, Padding = new Padding(16, 12, 8, 8), BackColor = Color.White };
                pn.Controls.Add(rtb);
                Button ok = new Button { Text = "Fechar", Dock = DockStyle.Bottom, Height = 34 };
                ok.Click += (s, e) => frm.Close();
                frm.Controls.Add(pn);
                frm.Controls.Add(ok);
                frm.CancelButton = ok;
                frm.ShowDialog(dono);
            }
        }

        /// <summary>
        /// Coloca o "?" no canto superior direito de uma janela (ou num ponto dado), ancorado em cima/direita.
        /// </summary>
        public static Button Instala(Form f, string chave, Point? pos = null)
        {
            Button b = Botao("Como usar esta tela", (s, e) => Abre(f, chave));
            b.Anchor = AnchorStyles.Top | AnchorStyles.Right;
            b.Location = pos ?? new Point(f.ClientSize.Width - b.Width - 6, 4);
            f.Controls.Add(b);
            b.BringToFront();
            return b;
        }
    }
}
