using System;
using System.Drawing;
using System.Media;
using System.Windows.Forms;

namespace AcompanhamentoEXP.src.Screens
{
    //[2026-11-17 - RONALDO FAJAN] Aviso de quantidade boa + refugo acima do permitido na operacao.
    //Desde 09/11 o refugo vinha sendo digitado tambem como quantidade boa (ex.: ordem 108651).
    //A ordem fechava com o recebido cheio, o estoque entrava a mais e a reposicao nao era gerada.
    //Por decisao do cliente o apontamento NAO e bloqueado: o operador confirma ou volta para corrigir.
    //Os numeros vem de CCS_P_APT_AVISO_QTDE_REFUGO. O botao padrao (Enter/Esc) e sempre "NAO",
    //porque o apontamento costuma ser disparado com Enter no campo de senha.
    public class frmAvisoRefugo : Form
    {
        private static readonly Color corAmarelo  = Color.FromArgb(255, 193, 7);
        private static readonly Color corVermelho = Color.FromArgb(198, 40, 40);
        private static readonly Color corVerde    = Color.FromArgb(46, 125, 50);
        private static readonly Color corTexto    = Color.FromArgb(33, 33, 33);

        public frmAvisoRefugo(string ordem, string operacao, decimal qtdeBoa, decimal qtdeRefugo, decimal qtdePermitida)
        {
            //[2026-12-02 - RONALDO FAJAN] ajuda "?" (pedido do usuario: em todas as telas)
            Load += (sAjuda, eAjuda) => global::Apontamento.src.Model.Ajuda.Instala(this, "AVISO_REFUGO");
            decimal total   = qtdeBoa + qtdeRefugo;
            decimal excesso = total - qtdePermitida;

            Text            = "ATENÇÃO - Confirme o apontamento";
            FormBorderStyle = FormBorderStyle.FixedDialog;
            StartPosition   = FormStartPosition.CenterParent;
            ControlBox      = false;
            MinimizeBox     = false;
            MaximizeBox     = false;
            ShowInTaskbar   = false;
            TopMost         = true;
            BackColor       = Color.White;
            ClientSize      = new Size(700, 520);
            Font            = new Font("Segoe UI", 11F);

            //Faixa amarela com o simbolo de cuidado
            Panel faixa = new Panel { Dock = DockStyle.Top, Height = 110, BackColor = corAmarelo };
            Label simbolo = new Label
            {
                Text      = "⚠",
                Font      = new Font("Segoe UI Symbol", 54F, FontStyle.Bold),
                ForeColor = corTexto,
                AutoSize  = false,
                Size      = new Size(110, 110),
                Location  = new Point(10, 0),
                TextAlign = ContentAlignment.MiddleCenter
            };
            Label titulo = new Label
            {
                Text      = "ATENÇÃO!\nQUANTIDADE + REFUGO ACIMA DO PERMITIDO",
                Font      = new Font("Segoe UI", 17F, FontStyle.Bold),
                ForeColor = corTexto,
                AutoSize  = false,
                Size      = new Size(570, 110),
                Location  = new Point(120, 0),
                TextAlign = ContentAlignment.MiddleLeft
            };
            faixa.Controls.Add(simbolo);
            faixa.Controls.Add(titulo);

            Label lblOrdem = new Label
            {
                Text      = "Ordem " + ordem + "   •   Operação " + operacao,
                Font      = new Font("Segoe UI", 11F, FontStyle.Bold),
                ForeColor = Color.DimGray,
                AutoSize  = false,
                Size      = new Size(660, 26),
                Location  = new Point(20, 122)
            };

            //Os numeros, um por linha, com o permitido e o excesso em vermelho
            TableLayoutPanel tabela = new TableLayoutPanel
            {
                Location    = new Point(20, 152),
                Size        = new Size(660, 160),
                ColumnCount = 2,
                RowCount    = 5
            };
            tabela.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 62F));
            tabela.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 38F));
            AdicionaLinha(tabela, "Quantidade boa digitada:", Formata(qtdeBoa), corTexto);
            AdicionaLinha(tabela, "Refugo lançado:", Formata(qtdeRefugo), corTexto);
            AdicionaLinha(tabela, "Total (boa + refugo):", Formata(total), corTexto);
            AdicionaLinha(tabela, "Permitido nesta operação:", Formata(qtdePermitida), corVermelho);
            AdicionaLinha(tabela, "Excesso:", Formata(excesso), corVermelho);

            Label explicacao = new Label
            {
                Text      = "O refugo NÃO deve ser digitado também no campo Quantidade. "
                          + "Se as peças refugadas já estão na quantidade boa, volte e corrija.",
                Font      = new Font("Segoe UI", 11F),
                ForeColor = corTexto,
                AutoSize  = false,
                Size      = new Size(660, 50),
                Location  = new Point(20, 318)
            };

            Label pergunta = new Label
            {
                Text      = "Deseja realmente finalizar o apontamento?",
                Font      = new Font("Segoe UI", 15F, FontStyle.Bold),
                ForeColor = corVermelho,
                AutoSize  = false,
                Size      = new Size(660, 34),
                Location  = new Point(20, 372),
                TextAlign = ContentAlignment.MiddleCenter
            };

            Button btnNao = new Button
            {
                Text         = "NÃO, VOLTAR E CORRIGIR",
                Font         = new Font("Segoe UI", 12F, FontStyle.Bold),
                BackColor    = corVerde,
                ForeColor    = Color.White,
                FlatStyle    = FlatStyle.Flat,
                Size         = new Size(320, 64),
                Location     = new Point(20, 430),
                DialogResult = DialogResult.No
            };
            btnNao.FlatAppearance.BorderSize = 0;

            Button btnSim = new Button
            {
                Text         = "SIM, FINALIZAR MESMO ASSIM",
                Font         = new Font("Segoe UI", 12F, FontStyle.Bold),
                BackColor    = corVermelho,
                ForeColor    = Color.White,
                FlatStyle    = FlatStyle.Flat,
                Size         = new Size(320, 64),
                Location     = new Point(360, 430),
                DialogResult = DialogResult.Yes
            };
            btnSim.FlatAppearance.BorderSize = 0;

            Controls.Add(faixa);
            Controls.Add(lblOrdem);
            Controls.Add(tabela);
            Controls.Add(explicacao);
            Controls.Add(pergunta);
            Controls.Add(btnNao);
            Controls.Add(btnSim);

            AcceptButton = btnNao;
            CancelButton = btnNao;
            ActiveControl = btnNao;

            Shown += (s, e) => { SystemSounds.Exclamation.Play(); btnNao.Focus(); };
        }

        private static void AdicionaLinha(TableLayoutPanel tabela, string rotulo, string valor, Color cor)
        {
            tabela.RowStyles.Add(new RowStyle(SizeType.Absolute, 32F));
            tabela.Controls.Add(new Label
            {
                Text      = rotulo,
                Font      = new Font("Segoe UI", 13F),
                ForeColor = cor,
                Dock      = DockStyle.Fill,
                TextAlign = ContentAlignment.MiddleLeft
            });
            tabela.Controls.Add(new Label
            {
                Text      = valor,
                Font      = new Font("Segoe UI", 14F, FontStyle.Bold),
                ForeColor = cor,
                Dock      = DockStyle.Fill,
                TextAlign = ContentAlignment.MiddleRight
            });
        }

        private static string Formata(decimal valor)
        {
            return valor.ToString("#,##0.###", new System.Globalization.CultureInfo("pt-BR"));
        }
    }
}
