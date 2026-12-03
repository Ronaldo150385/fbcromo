using System;
using System.Collections.Generic;
using System.Data;
using System.Drawing;
using System.Globalization;
using System.Threading.Tasks;
using System.Windows.Forms;
using Apontamento.src.Model;

namespace Apontamento
{
    /// <summary>
    /// [2026-10-06 - RONALDO FAJAN] Estatisticas > Acompanhamento Producao.
    /// Painel com os numeros do quadro de producao (CCS_PCK_PAINEL_PRODUCAO.P_GET_PAINEL_PRODUCAO).
    /// A aba e montada em codigo, aqui, para nao mexer no Designer do frmPrincipal.
    ///   Topo: firmes NAO programadas pelo PCP (sem Data Prevista PCP), independe do periodo.
    ///   Periodo (Data Prevista PCP, so ordens firmes): Injetadas/Ciclos disponiveis e Dias de Injecao/Metalizacao.
    ///   Dia da Data Inicial (ordens abertas com Data Prevista PCP desse dia): Programado, Realizado, Refugo e
    ///   Ordens de injecao. [2026-10-07] antes era sempre hoje; agora a data inicial e o dia de referencia
    ///   (para tras = historico, para frente = programado).
    /// </summary>
    public partial class frmPrincipal
    {
        private TabPage tpAcompProducao;
        private DateTimePicker dtpPainelIni;
        private DateTimePicker dtpPainelFim;
        private Label lblPainelObs;
        private Label lblPainelAtualizado;
        //[2026-12-02 - RONALDO FAJAN] carga em segundo plano: botao desligado e trava contra carga dupla
        private Button btnPainelAtualizar;
        private bool vPAINEL_CARREGANDO;

        //campo do cursor -> label do valor
        private readonly Dictionary<string, Label> vPAINEL_VALORES = new Dictionary<string, Label>();

        //rodape do cartao -> (campo do cursor, texto com {0})
        private readonly Dictionary<Label, KeyValuePair<string, string>> vPAINEL_SUB = new Dictionary<Label, KeyValuePair<string, string>>();

        private static readonly CultureInfo PT_BR = new CultureInfo("pt-BR");

        //[2026-10-07 - RONALDO FAJAN] cartao "Ciclos" = campo de satelites / SATELITES_POR_CICLO.
        //A chave do cartao e CICLO_DIV + nome do campo de satelites (nao existe no cursor).
        private const string  CICLO_DIV           = "CICLO_DIV:";
        private const decimal SATELITES_POR_CICLO = 6;

        private static readonly Color COR_PERIODO    = Color.FromArgb(225, 238, 250);
        private static readonly Color COR_PROGRAMADO = Color.FromArgb(242, 242, 242);
        private static readonly Color COR_REALIZADO  = Color.FromArgb(248, 248, 248);
        private static readonly Color COR_ORDENS     = Color.FromArgb(255, 248, 225);
        private static readonly Color COR_NAOPROG    = Color.FromArgb(253, 228, 214);
        private static readonly Color COR_ATRASO     = Color.FromArgb(250, 222, 222);
        private static readonly Color COR_ABAIXO     = Color.FromArgb(200, 30, 30);
        private static readonly Color COR_DENTRO     = Color.FromArgb(20, 130, 50);

        private void CriaAbaAcompProducao()
        {
            tpAcompProducao = new TabPage("Acompanhamento Produção");
            tpAcompProducao.Name = "tpAcompProducao";
            tpAcompProducao.Padding = new Padding(4);
            tpAcompProducao.UseVisualStyleBackColor = true;

            //---------------------------------------------------------------- topo (filtros)
            Panel pnTopo = new Panel();
            pnTopo.Dock = DockStyle.Top;
            pnTopo.Height = 44;

            Label lblTitulo = new Label();
            lblTitulo.AutoSize = true;
            lblTitulo.Font = new Font("Microsoft Sans Serif", 12F, FontStyle.Bold);
            lblTitulo.Location = new Point(8, 10);
            lblTitulo.Text = "Acompanhamento Produção";

            Label lblDe = new Label();
            lblDe.AutoSize = true;
            lblDe.Location = new Point(300, 14);
            lblDe.Text = "Data Prevista PCP de";

            dtpPainelIni = new DateTimePicker();
            dtpPainelIni.Format = DateTimePickerFormat.Short;
            dtpPainelIni.Location = new Point(440, 10);
            dtpPainelIni.Width = 120;
            dtpPainelIni.Value = DateTime.Today;

            Label lblAte = new Label();
            lblAte.AutoSize = true;
            lblAte.Location = new Point(570, 14);
            lblAte.Text = "até";

            dtpPainelFim = new DateTimePicker();
            dtpPainelFim.Format = DateTimePickerFormat.Short;
            dtpPainelFim.Location = new Point(600, 10);
            dtpPainelFim.Width = 120;
            dtpPainelFim.Value = DateTime.Today.AddDays(6);

            Button btnAtualizar = new Button();
            btnAtualizar.Location = new Point(735, 6);
            btnAtualizar.Size = new Size(135, 31);
            btnAtualizar.Text = "Atualizar";
            btnAtualizar.UseVisualStyleBackColor = true;
            btnAtualizar.Click += (s, e) => CarregaPainelProducao();
            btnPainelAtualizar = btnAtualizar;

            lblPainelAtualizado = new Label();
            lblPainelAtualizado.AutoSize = true;
            lblPainelAtualizado.ForeColor = Color.DimGray;
            lblPainelAtualizado.Location = new Point(885, 14);

            pnTopo.Controls.Add(lblTitulo);
            pnTopo.Controls.Add(lblDe);
            pnTopo.Controls.Add(dtpPainelIni);
            pnTopo.Controls.Add(lblAte);
            pnTopo.Controls.Add(dtpPainelFim);
            pnTopo.Controls.Add(btnAtualizar);
            pnTopo.Controls.Add(lblPainelAtualizado);

            //---------------------------------------------------------------- observacao
            lblPainelObs = new Label();
            lblPainelObs.Dock = DockStyle.Fill;   //[2026-10-07] dentro do rodape, ao lado do tempo de producao
            lblPainelObs.Padding = new Padding(8, 4, 8, 4);
            lblPainelObs.Font = new Font("Microsoft Sans Serif", 8.25F, FontStyle.Italic);
            lblPainelObs.ForeColor = Color.DimGray;

            //---------------------------------------------------------------- quadro
            TableLayoutPanel tlp = new TableLayoutPanel();
            tlp.Dock = DockStyle.Fill;
            tlp.BackColor = Color.White;
            tlp.Padding = new Padding(6);
            tlp.ColumnCount = 3;
            tlp.RowCount = 7;
            for (int c = 0; c < 3; c++)
            {
                tlp.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 33.33F));
            }
            //linha 0 (nao programadas) e mais alta: tem titulo, numero e rodape
            tlp.RowStyles.Add(new RowStyle(SizeType.Percent, 19F));
            for (int r = 1; r < 7; r++)
            {
                tlp.RowStyles.Add(new RowStyle(SizeType.Percent, 13.5F));
            }

            //[2026-10-06 - RONALDO FAJAN] linha 0: firmes paradas, ainda NAO programadas pelo PCP
            //(sem Data Prevista PCP - nunca enviadas a um CT). Independe do periodo.
            tlp.Controls.Add(CriaCard("Injetadas Não Programadas pelo PCP", "INJ_NAO_PROG",     COR_NAOPROG,
                                      "ORD_NAO_PROG_INJ", "{0} ordens firmes sem Data PCP"),                       0, 0);
            //[2026-10-07 - RONALDO FAJAN] "Ciclo" da montagem passou a se chamar SATELITE; o novo CICLO
            //(ao lado) = satelites / 6 - calculado aqui na tela (campo com prefixo CICLO_DIV)
            tlp.Controls.Add(SateliteCiclo("Satélites Não Programados", "Ciclos Não Programados", "CIC_NAO_PROG", COR_NAOPROG,
                                           "ORD_NAO_PROG_MON", "{0} ordens firmes sem Data PCP"),           1, 0);
            tlp.Controls.Add(CriaCard("Ordens Não Programadas pelo PCP",    "ORD_NAO_PROG",     COR_NAOPROG,
                                      null, "firmes sem Data Prevista PCP"),                                         2, 0);

            //coluna 0: disponivel + programado (hoje) + refugo
            tlp.Controls.Add(CriaCard("Injetadas Disponíveis (período)",    "INJ_DISPONIVEIS",  COR_PERIODO),    0, 1);
            tlp.Controls.Add(CriaCard("Injetadas Programadas (dia)",       "INJ_PROG",         COR_PROGRAMADO), 0, 2);
            tlp.Controls.Add(SateliteCiclo("Satélites Prog. Montagem",    "Ciclos Prog. Montagem",    "CIC_PROG_MONT", COR_PROGRAMADO), 0, 3);
            tlp.Controls.Add(SateliteCiclo("Satélites Prog. Metalização", "Ciclos Prog. Metalização", "CIC_PROG_MET",  COR_PROGRAMADO), 0, 4);
            //[2026-10-07 - RONALDO FAJAN] pecas: injecao | metalizacao
            tlp.Controls.Add(CelulaDupla(CriaCard("Peças Prog. Injeção",     "PECAS_PROG",     COR_PROGRAMADO),
                                         CriaCard("Peças Prog. Metalização", "PECAS_PROG_MET", COR_PROGRAMADO)), 0, 5);
            tlp.Controls.Add(CriaCard("Refugo (dia)",                      "REFUGO",           COR_PROGRAMADO), 0, 6);

            //coluna 1: disponivel + realizado (hoje)
            tlp.Controls.Add(SateliteCiclo("Satélites Disponíveis",       "Ciclos Disponíveis",       "CIC_DISPONIVEIS", COR_PERIODO),   1, 1);
            tlp.Controls.Add(CriaCard("Injetadas Realizadas (dia)",        "INJ_REAL",         COR_REALIZADO),  1, 2);
            tlp.Controls.Add(SateliteCiclo("Satélites Real. Montagem",    "Ciclos Real. Montagem",    "CIC_REAL_MONT", COR_REALIZADO),   1, 3);
            tlp.Controls.Add(SateliteCiclo("Satélites Real. Metalização", "Ciclos Real. Metalização", "CIC_REAL_MET",  COR_REALIZADO),   1, 4);
            tlp.Controls.Add(CelulaDupla(CriaCard("Peças Real. Injeção",     "PECAS_REAL",     COR_REALIZADO),
                                         CriaCard("Peças Real. Metalização", "PECAS_REAL_MET", COR_REALIZADO)),  1, 5);

            //[2026-10-07 - RONALDO FAJAN] em atraso: programacoes anteriores ao dia que nao foram feitas
            //(ordens abertas, no apontamento, com saldo) - dois cartoes lado a lado na mesma celula
            tlp.Controls.Add(CelulaDupla(CriaCard("Injetadas em Atraso", "INJ_ATRASO",              COR_ATRASO),
                                         CriaCard("Satélites em Atraso", "CIC_ATRASO",              COR_ATRASO),
                                         CriaCard("Ciclos em Atraso",    CICLO_DIV + "CIC_ATRASO",  COR_ATRASO)), 1, 6);

            //coluna 2: dias (periodo) + ordens do dia (injecao | metalizacao)
            tlp.Controls.Add(CriaCard("Dias de Injeção (período)",          "DIAS_INJECAO",     COR_PERIODO),    2, 1);
            tlp.Controls.Add(CriaCard("Dias de Metalização (período)",      "DIAS_METALIZACAO", COR_PERIODO),    2, 2);

            //[2026-10-07 - RONALDO FAJAN] ordens: injecao | metalizacao (ordem inteira: montagem + metalizacao)
            tlp.Controls.Add(CelulaDupla(CriaCard("Injeção - Programadas",     "ORD_PROG",       COR_ORDENS),
                                         CriaCard("Metalização - Programadas", "ORD_PROG_MET",   COR_ORDENS)), 2, 3);
            //[2026-10-28 - RONALDO FAJAN] nomes pelo que o campo conta: das programadas do dia, as que
            //seguem abertas (Em Aberto) e as ja encerradas (Concluidas, em qualquer data)
            tlp.Controls.Add(CelulaDupla(CriaCard("Injeção - Em Aberto",       "ORD_ATIVAS",     COR_ORDENS),
                                         CriaCard("Metalização - Em Aberto",   "ORD_ATIVAS_MET", COR_ORDENS)), 2, 4);
            tlp.Controls.Add(CelulaDupla(CriaCard("Injeção - Concluídas",      "ORD_DIA",        COR_ORDENS),
                                         CriaCard("Metalização - Concluídas",  "ORD_DIA_MET",    COR_ORDENS)), 2, 5);
            //[2026-10-28 - RONALDO FAJAN] o que falta nas ordens em aberto do dia (= programado - ja feito):
            //injecao em injetadas (antes saia como "Satelites Total" com / 6 indevido) | metalizacao em
            //satelites e ciclos. Tres cartoes sem rodape, como o "Em Atraso" - com rodape o numero nao cabia.
            tlp.Controls.Add(CelulaDupla(CriaCard("Injetadas a Fazer", "CICLOS_TOTAL",                COR_ORDENS),
                                         CriaCard("Satélites a Fazer", "CIC_A_FAZER_MET",             COR_ORDENS),
                                         CriaCard("Ciclos a Fazer",    CICLO_DIV + "CIC_A_FAZER_MET", COR_ORDENS)), 2, 6);

            //o numero acompanha a altura do cartao (a tela do chao de fabrica varia de resolucao).
            //Ajuste adiado (BeginInvoke): trocar a fonte durante o proprio layout desmonta o Dock.
            tlp.SizeChanged += (s, e) =>
            {
                if (tlp.IsHandleCreated)
                {
                    tlp.BeginInvoke((MethodInvoker)AjustaFontesPainel);
                }
            };
            tlp.HandleCreated += (s, e) => tlp.BeginInvoke((MethodInvoker)AjustaFontesPainel);

            //[2026-10-07 - RONALDO FAJAN] rodape: tempo de producao (dias de carteira da regra de prazo,
            //janela de 10 dias) a esquerda + observacao ao lado
            Panel pnRodape = new Panel();
            pnRodape.Dock = DockStyle.Bottom;
            pnRodape.Height = 116;

            TableLayoutPanel tlpTempo = CelulaDupla(CriaCard("Dias de prod. Injeção",     "TEMPO_PROD_INJ", COR_PERIODO),
                                                    CriaCard("Dias de prod. Metalização", "TEMPO_PROD_MET", COR_PERIODO));
            tlpTempo.Dock = DockStyle.Left;
            tlpTempo.Width = 400;

            pnRodape.Controls.Add(lblPainelObs);
            pnRodape.Controls.Add(tlpTempo);

            tpAcompProducao.Controls.Add(tlp);
            tpAcompProducao.Controls.Add(pnRodape);
            tpAcompProducao.Controls.Add(pnTopo);

            tcEstatisticas.TabPages.Add(tpAcompProducao);

            AtualizaObsPainel(dtpPainelIni.Value, dtpPainelFim.Value);
        }

        /// <summary>
        /// Cartao do quadro. Opcionalmente com uma linha de rodape: texto fixo (campoSub nulo)
        /// ou texto com o valor de outro campo do cursor no lugar de {0}.
        /// </summary>
        private Panel CriaCard(string titulo, string campo, Color fundo, string campoSub = null, string textoSub = null)
        {
            Panel card = new Panel();
            card.Dock = DockStyle.Fill;
            card.Margin = new Padding(5);
            card.BackColor = fundo;
            card.BorderStyle = BorderStyle.FixedSingle;

            Label lblValor = new Label();
            lblValor.Dock = DockStyle.Fill;
            lblValor.TextAlign = ContentAlignment.MiddleCenter;
            lblValor.Font = new Font("Microsoft Sans Serif", 22F, FontStyle.Bold);
            lblValor.Text = "-";

            Label lblTit = new Label();
            lblTit.Dock = DockStyle.Top;
            lblTit.Height = 22;
            lblTit.AutoEllipsis = true;
            lblTit.TextAlign = ContentAlignment.MiddleCenter;
            lblTit.Font = new Font("Microsoft Sans Serif", 11F, FontStyle.Bold);
            lblTit.ForeColor = Color.FromArgb(60, 60, 60);
            lblTit.Text = titulo;

            card.Controls.Add(lblValor);

            if (textoSub != null)
            {
                Label lblSub = new Label();
                lblSub.Dock = DockStyle.Bottom;
                lblSub.Height = 18;
                lblSub.TextAlign = ContentAlignment.MiddleCenter;
                lblSub.Font = new Font("Microsoft Sans Serif", 9.75F, FontStyle.Regular);
                lblSub.ForeColor = Color.FromArgb(90, 90, 90);
                lblSub.Text = campoSub == null ? textoSub : string.Format(textoSub, "-");
                card.Controls.Add(lblSub);

                if (campoSub != null)
                {
                    vPAINEL_SUB[lblSub] = new KeyValuePair<string, string>(campoSub, textoSub);
                }
            }

            card.Controls.Add(lblTit);

            vPAINEL_VALORES[campo] = lblValor;
            return card;
        }

        /// <summary>
        /// Tamanho do numero proporcional a altura livre do cartao (entre 10 e 26 pt),
        /// para nunca ficar cortado nem encoberto pelo titulo/rodape.
        /// </summary>
        /// <summary>
        /// [2026-10-07 - RONALDO FAJAN] Dois cartoes lado a lado na mesma celula do quadro.
        /// Titulo um pouco menor, para caber na meia largura.
        /// </summary>
        private static TableLayoutPanel CelulaDupla(params Panel[] cartoes)
        {
            //[2026-10-07] aceita 2 ou 3 cartoes (em atraso: injetadas | satelites | ciclos)
            TableLayoutPanel tlpDupla = new TableLayoutPanel();
            tlpDupla.Dock = DockStyle.Fill;
            tlpDupla.Margin = new Padding(0);
            tlpDupla.ColumnCount = cartoes.Length;
            tlpDupla.RowCount = 1;
            for (int i = 0; i < cartoes.Length; i++)
            {
                tlpDupla.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100F / cartoes.Length));
            }
            tlpDupla.RowStyles.Add(new RowStyle(SizeType.Percent, 100F));

            float vTAM_TITULO = cartoes.Length > 2 ? 9F : 10F;

            for (int i = 0; i < cartoes.Length; i++)
            {
                foreach (Control c in cartoes[i].Controls)
                {
                    if (c is Label && c.Dock == DockStyle.Top)
                    {
                        c.Font = new Font("Microsoft Sans Serif", vTAM_TITULO, FontStyle.Bold);
                    }
                }
                tlpDupla.Controls.Add(cartoes[i], i, 0);
            }

            return tlpDupla;
        }

        /// <summary>
        /// [2026-10-07 - RONALDO FAJAN] Satelites (campo do cursor) | Ciclos (= satelites / 6) lado a lado.
        /// </summary>
        private TableLayoutPanel SateliteCiclo(string tituloSatelite, string tituloCiclo, string campo, Color fundo,
                                               string campoSub = null, string textoSub = null)
        {
            //se o cartao de satelites tem rodape, o de ciclos tambem ganha um (mesma altura de numero)
            return CelulaDupla(CriaCard(tituloSatelite, campo, fundo, campoSub, textoSub),
                               CriaCard(tituloCiclo, CICLO_DIV + campo, fundo, null,
                                        textoSub == null ? null : "satélites ÷ " + SATELITES_POR_CICLO.ToString("N0", PT_BR)));
        }

        private void AjustaFontesPainel()
        {
            foreach (Label lbl in vPAINEL_VALORES.Values)
            {
                AjustaFonteValor(lbl);
            }
        }

        private static void AjustaFonteValor(Label lbl)
        {
            if (lbl.Height <= 0)
            {
                return;
            }

            float vTAM = Math.Max(10F, Math.Min(26F, lbl.Height * 0.55F));

            if (Math.Abs(lbl.Font.Size - vTAM) < 0.5F)
            {
                return;
            }

            Font vANTIGA = lbl.Font;
            lbl.Font = new Font(vANTIGA.FontFamily, vTAM, FontStyle.Bold);
            vANTIGA.Dispose();
        }

        private void AtualizaObsPainel(DateTime ini, DateTime fim)
        {
            lblPainelObs.Text =
                "Não Programadas pelo PCP = ordens FIRMES ainda sem Data Prevista PCP (nunca enviadas a um CT), independem do período. " +
                "Programado, Realizado, Refugo e Ordens consideram só o dia da Data Inicial (" + ini.ToString("dd/MM/yyyy") +
                "): ordens abertas com Data Prevista PCP desse dia (situação e saldo das ordens = posição atual). " +
                "Realizado em vermelho = abaixo do programado; em verde = dentro ou acima.\n" +
                "Disponíveis e Dias consideram só as ordens FIRMES com Data Prevista PCP de " + ini.ToString("dd/MM/yyyy") +
                " até " + fim.ToString("dd/MM/yyyy") + ". Em Atraso = ordens abertas (no apontamento) ou firmes com Data Prevista PCP anterior a " +
                ini.ToString("dd/MM/yyyy") + " e ainda com saldo. " +
                //[2026-10-28 - RONALDO FAJAN] programado x a fazer
                "A Fazer = saldo das ordens em aberto programadas para o dia (Programado = já feito + A Fazer).\n" +
                "Injetadas = ciclos da Injeção; Satélites = satélites da Montagem; Ciclos = Satélites ÷ 6. " +
                //[2026-10-28 - RONALDO FAJAN] arredondamento padrao da tela (FormataPainel)
                "Valores arredondados para inteiro (0,5 para cima). " +
                //[2026-10-28 - RONALDO FAJAN] realizado = mesma conta da aba Ordens Apontadas (CCS_PCK_PAINEL_PRODUCAO v12)
                "Realizado = quantidade apontada no dia ÷ peças por ciclo, igual à aba Ordens Apontadas (Injeção = setor Injeção; Montagem = operação de montagem; Metalização = CT METALIZAÇÃO). " +
                "Ordens da Metalização = ordem inteira (montagem + metalização), pela Data Prevista PCP da montagem.\n" +
                "Dias de prod. = dias de carteira (ciclos em carteira × tempo médio de ciclo dos últimos 10 dias ÷ capacidade diária); independe das datas.";
        }

        /// <summary>
        /// [2026-12-02 - RONALDO FAJAN] v1.1.0 - a consulta roda em segundo plano (async): a janela continua
        /// respondendo (o terminal pode apontar) enquanto a API responde. Antes a chamada rodava na thread da
        /// tela e congelava o app ate a resposta (ate 30 s, o prazo de leitura, se a API estivesse lenta).
        /// </summary>
        private async void CarregaPainelProducao()
        {
            if (tpAcompProducao == null || vPAINEL_CARREGANDO)
            {
                return;
            }

            DateTime vINI = dtpPainelIni.Value.Date;
            DateTime vFIM = dtpPainelFim.Value.Date;

            if (vFIM < vINI)
            {
                MessageBox.Show("A data final não pode ser menor que a data inicial.", "Acompanhamento Produção",
                                MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }

            vPAINEL_CARREGANDO = true;
            string vATUALIZADO = lblPainelAtualizado.Text;
            try
            {
                if (btnPainelAtualizar != null)
                {
                    btnPainelAtualizar.Enabled = false;
                }
                lblPainelAtualizado.Text = "Carregando...";

                Controller ct = new Controller();
                string vDE = vINI.ToString("dd/MM/yyyy"), vATE = vFIM.ToString("dd/MM/yyyy");
                DataTable dt = await Task.Run(() => ct.GetPainelProducao(vDE, vATE));
                if (IsDisposed)
                {
                    return;
                }
                lblPainelAtualizado.Text = vATUALIZADO;

                if (dt == null || dt.Rows.Count == 0)
                {
                    foreach (Label lbl in vPAINEL_VALORES.Values)
                    {
                        lbl.Text = "-";
                        lbl.ForeColor = Color.Black;
                    }
                    return;
                }

                DataRow row = dt.Rows[0];

                foreach (KeyValuePair<string, Label> par in vPAINEL_VALORES)
                {
                    par.Value.Text = ValorCartao(row, par.Key);
                    par.Value.ForeColor = Color.Black;
                }

                foreach (KeyValuePair<Label, KeyValuePair<string, string>> sub in vPAINEL_SUB)
                {
                    //[2026-10-28 - RONALDO FAJAN] ValorCartao: o rodape tambem aceita CICLO_DIV (satelites / 6)
                    sub.Key.Text = string.Format(sub.Value.Value, ValorCartao(row, sub.Value.Key));
                }

                //realizado x programado
                PintaRealizado(row, "INJ_REAL",      "INJ_PROG");
                PintaRealizado(row, "CIC_REAL_MONT", "CIC_PROG_MONT");
                PintaRealizado(row, "CIC_REAL_MET",  "CIC_PROG_MET");
                PintaRealizado(row, "PECAS_REAL",    "PECAS_PROG");
                PintaRealizado(row, "PECAS_REAL_MET", "PECAS_PROG_MET");

                //em atraso: vermelho quando ha atraso, verde quando zerado
                foreach (string vCAMPO in new[] { "INJ_ATRASO", "CIC_ATRASO", CICLO_DIV + "CIC_ATRASO" })
                {
                    Label lblAtraso;
                    if (vPAINEL_VALORES.TryGetValue(vCAMPO, out lblAtraso))
                    {
                        lblAtraso.ForeColor = ValorPainel(row, vCAMPO.Replace(CICLO_DIV, "")) > 0 ? COR_ABAIXO : COR_DENTRO;
                    }
                }

                AtualizaObsPainel(vINI, vFIM);
                lblPainelAtualizado.Text = "Atualizado às " + DateTime.Now.ToString("HH:mm:ss");
            }
            catch (Exception ex)
            {
                if (IsDisposed)
                {
                    return;
                }
                lblPainelAtualizado.Text = vATUALIZADO;
                MessageBox.Show("Não foi possível carregar o Acompanhamento Produção.\n\n" + ex.Message,
                                "Acompanhamento Produção", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
            finally
            {
                vPAINEL_CARREGANDO = false;
                if (btnPainelAtualizar != null && !btnPainelAtualizar.IsDisposed)
                {
                    btnPainelAtualizar.Enabled = true;
                }
            }
        }

        private void PintaRealizado(DataRow row, string campoReal, string campoProg)
        {
            Color vCOR = ValorPainel(row, campoReal) < ValorPainel(row, campoProg) ? COR_ABAIXO : COR_DENTRO;

            //o cartao do Ciclo (satelites / 6), quando existe, segue a mesma cor
            foreach (string vCHAVE in new[] { campoReal, CICLO_DIV + campoReal })
            {
                Label lbl;
                if (vPAINEL_VALORES.TryGetValue(vCHAVE, out lbl))
                {
                    lbl.ForeColor = vCOR;
                }
            }
        }

        /// <summary>
        /// [2026-10-07 - RONALDO FAJAN] Texto do cartao: o valor do campo ou, para os cartoes de
        /// Ciclo (chave CICLO_DIV + campo), satelites / 6.
        /// [2026-10-28 - RONALDO FAJAN] Todos os cartoes passam pelo mesmo arredondamento (FormataPainel).
        /// </summary>
        private static string ValorCartao(DataRow row, string chave)
        {
            if (chave.StartsWith(CICLO_DIV))
            {
                return FormataPainel(ValorPainel(row, chave.Substring(CICLO_DIV.Length)) / SATELITES_POR_CICLO);
            }

            return FormataPainel(ValorPainel(row, chave));
        }

        /// <summary>
        /// [2026-10-28 - RONALDO FAJAN] Arredondamento padrao da tela: inteiro, meio para cima
        /// (34,5 -> 35; 11,7 -> 12; 43,3 -> 43). Math.Round sem MidpointRounding arredonda o ,5 para o
        /// par (34,5 -> 34), por isso o modo e explicito.
        /// </summary>
        private static string FormataPainel(decimal valor)
        {
            return Math.Round(valor, 0, MidpointRounding.AwayFromZero).ToString("N0", PT_BR);
        }

        private static decimal ValorPainel(DataRow row, string campo)
        {
            if (!row.Table.Columns.Contains(campo) || row[campo] == DBNull.Value)
            {
                return 0;
            }

            object vCAMPO = row[campo];
            string vTEXTO = vCAMPO as string;

            if (vTEXTO == null)
            {
                return Convert.ToDecimal(vCAMPO);
            }

            //o web service pode devolver o numero como texto
            decimal vVALOR;
            if (decimal.TryParse(vTEXTO, NumberStyles.Any, CultureInfo.InvariantCulture, out vVALOR)
                || decimal.TryParse(vTEXTO, NumberStyles.Any, PT_BR, out vVALOR))
            {
                return vVALOR;
            }

            return 0;
        }
    }
}
