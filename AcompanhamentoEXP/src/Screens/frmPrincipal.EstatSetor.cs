using System;
using System.Collections.Generic;
using System.Data;
using System.Drawing;
using System.Globalization;
using System.Threading.Tasks;
using System.Windows.Forms;
using System.Windows.Forms.DataVisualization.Charting;
using Apontamento.src.Model;

namespace Apontamento
{
    /// <summary>
    /// [2026-12-01 - RONALDO FAJAN] v1.1.0 - aba "Estatísticas por Setor" (ao lado de Estatísticas).
    /// Sub-abas Injeção | Montagem | Metalização | Expedição. v1.1.0: Injeção e Montagem (mesma tela, SetorPainel):
    /// programado x realizado por período da Data Prevista PCP, percentuais, saldos e previsão de
    /// conclusão pela média dos últimos 30 dias (MEGA.CCS_PCK_ESTAT_SETOR). Montada em código, como o
    /// painel Acompanhamento Produção, para não mexer no Designer do frmPrincipal.
    /// </summary>
    public partial class frmPrincipal
    {
        private TabPage tpEstatSetor;
        private TabControl tcSetor;
        //[2026-12-01 - RONALDO FAJAN] uma instancia por setor (Injecao, Montagem...): mesma tela, parametros diferentes
        private readonly List<SetorPainel> vPAINEIS = new List<SetorPainel>();

        private class SetorPainel
        {
            public string Codigo;      //sufixo das procedures: P_GET_<Codigo>_RESUMO...
            public string Nome;        //"Injeção"
            public string Unid;        //"injetadas" / "ciclos"
            public string UnidCap;     //"Injetadas" / "Ciclos"
            public string UnidAb;      //"inj." / "cic."
            public string Maq;         //"Injetora" / "C.T."
            public string MaqPlural;   //"injetoras" / "C.T.s"
            public string Repr;        //CT representativo
            public string Dias;        //dias de trabalho tipicos (ajuda)
            public string RotuloPcp = "Data PCP";   //Metalizacao: "Liberação" (dia em que a montagem terminou)
            public bool PorEtapa;                    //Metalizacao: grade/grafico "Por etapa" no lugar de "Por máquina"
            public bool Expedicao;                   //Expedicao: pesagem final x faturamento (cartoes/grades proprios)
            public readonly Dictionary<string, Panel> Barras = new Dictionary<string, Panel>();   //cartao com barra (% faturado)
            public TabPage Aba;
            public DateTimePicker DtIni;
            public DateTimePicker DtFim;
            public Label LblAtualizado;
            public Chart Grafico;
            public DataGridView GDias;
            public DataGridView GMaq;
            public DataGridView GOrdens;
            public TabControl TcGrades;
            public bool Carregada;
            public bool Carregando;      //[2026-12-02] carga em segundo plano em andamento (trava contra carga dupla)
            public Button BtnAtualizar;
            public DataTable DiasDT;
            public DataTable Dias7DT;    //grafico por dia: os 7 dias com movimento ate a data final
            public DataTable MaqDT;
            public decimal RotuloMin;
            //campo do cursor -> label do valor / rodape do cartao
            public readonly Dictionary<string, Label> Valores = new Dictionary<string, Label>();
            public readonly Dictionary<Label, Func<DataRow, string>> Subs = new Dictionary<Label, Func<DataRow, string>>();
        }

        //[2026-12-01 - RONALDO FAJAN] paleta do grafico (programado azul; realizado em verdes/vermelho)
        private static readonly Color COR_G_PROG      = Color.FromArgb(30, 136, 229);
        //[2026-12-02 - RONALDO FAJAN] carga do dia: programado do dia (azul claro) + programado atrasado (azul forte)
        private static readonly Color COR_G_PROG_DIA  = Color.FromArgb(100, 181, 246);
        private static readonly Color COR_G_PROG_ATR  = Color.FromArgb(13, 71, 161);
        private static readonly Color COR_G_CAPAC     = Color.FromArgb(120, 120, 120);
        private static readonly Color COR_G_DIA       = Color.FromArgb(46, 125, 50);
        private static readonly Color COR_G_ANDAMENTO = Color.FromArgb(129, 199, 132);
        private static readonly Color COR_REAL_ATRASO = Color.FromArgb(229, 57, 53);
        private static readonly Color COR_REAL_OUTRAS = Color.FromArgb(176, 190, 197);


        private static readonly Color COR_SETOR_PROG  = Color.FromArgb(225, 238, 250);
        private static readonly Color COR_SETOR_REAL  = Color.FromArgb(232, 245, 233);
        private static readonly Color COR_SETOR_SALDO = Color.FromArgb(255, 248, 225);
        private static readonly Color COR_SETOR_PREV  = Color.FromArgb(243, 236, 250);
        private static readonly Color COR_STATUS_OK   = Color.FromArgb(20, 130, 50);
        private static readonly Color COR_STATUS_RUIM = Color.FromArgb(200, 30, 30);
        private static readonly Color COR_STATUS_ALER = Color.FromArgb(190, 110, 0);

        //------------------------------------------------------------------------------------------ montagem da aba

        //[2026-12-02 - RONALDO FAJAN] Injecao FB / Injecao MB (e a antiga INJ) usam as regras e textos da injecao
        private static bool EhInj(SetorPainel p)
        {
            return p.Codigo == "INJ" || p.Codigo == "IFB" || p.Codigo == "IMB";
        }

        private void CriaAbaEstatSetor()
        {
            tpEstatSetor = new TabPage("Estatísticas por Setor");
            tpEstatSetor.Name = "tpEstatSetor";
            tpEstatSetor.Padding = new Padding(4);
            tpEstatSetor.UseVisualStyleBackColor = true;

            tcSetor = new TabControl();
            tcSetor.Dock = DockStyle.Fill;

            //[2026-12-01 - RONALDO FAJAN] Injecao e Montagem com a mesma tela (pedido do usuario)
            //[2026-12-02 - RONALDO FAJAN] Injecao em dois grupos (pedido do usuario): FB e MB (injetoras 201 e 202, outra
            //tutela; cadastro MEGA.CCS_TB_INJ_GRUPO). O representativo 10101 fica com a FB.
            vPAINEIS.Add(new SetorPainel { Codigo = "IFB", Nome = "Injeção FB", Unid = "injetadas", UnidCap = "Injetadas", UnidAb = "inj.",
                                           Maq = "Injetora", MaqPlural = "injetoras", Repr = "10101", Dias = "segunda a sábado" });
            vPAINEIS.Add(new SetorPainel { Codigo = "IMB", Nome = "Injeção MB", Unid = "injetadas", UnidCap = "Injetadas", UnidAb = "inj.",
                                           Maq = "Injetora", MaqPlural = "injetoras", Repr = "-", Dias = "segunda a sábado" });
            vPAINEIS.Add(new SetorPainel { Codigo = "MON", Nome = "Montagem", Unid = "ciclos", UnidCap = "Ciclos", UnidAb = "cic.",
                                           Maq = "C.T.", MaqPlural = "C.T.s", Repr = "10201", Dias = "segunda a sexta (e os sábados trabalhados)" });
            foreach (SetorPainel p in vPAINEIS)
            {
                p.Aba = new TabPage(p.Nome);
                p.Aba.UseVisualStyleBackColor = true;
                MontaAbaSetor(p);
                tcSetor.TabPages.Add(p.Aba);
            }

            //[2026-12-01 - RONALDO FAJAN] Metalizacao (decisoes do usuario): programado = liberacao pela montagem;
            //realizado = 1a pesagem (op. 204, CT 20202; 02/12) em ciclos pelo fator da op. 107; grade "Por etapa" com a cadeia em pecas
            vPAINEIS.Add(new SetorPainel { Codigo = "MET", Nome = "Metalização", Unid = "ciclos", UnidCap = "Ciclos", UnidAb = "cic.",
                                                 Maq = "C.T.", MaqPlural = "C.T.s", Repr = "-", Dias = "segunda a sábado",
                                                 RotuloPcp = "Liberação", PorEtapa = true });
            foreach (SetorPainel p in vPAINEIS)
            {
                if (p.Aba != null) continue;
                p.Aba = new TabPage(p.Nome);
                p.Aba.UseVisualStyleBackColor = true;
                MontaAbaSetor(p);
                tcSetor.TabPages.Add(p.Aba);
            }

            //[2026-12-01 - RONALDO FAJAN] Expedicao v2 (pedido do usuario): SEM VALORES; indicador "o que foi PESADO na
            //expedicao (op. 205, CT 20202 - item acabado) foi FATURADO?", por item acabado (FIFO por item do pedido)
            SetorPainel pExp = new SetorPainel { Codigo = "EXP", Nome = "Expedição", Unid = "peças", UnidCap = "Peças", UnidAb = "pç",
                                                 Maq = "C.T.", MaqPlural = "C.T.s", Repr = "-", Dias = "segunda a sábado",
                                                 RotuloPcp = "Pesagem", Expedicao = true };
            vPAINEIS.Add(pExp);
            pExp.Aba = new TabPage(pExp.Nome);
            pExp.Aba.UseVisualStyleBackColor = true;
            MontaAbaSetor(pExp);
            tcSetor.TabPages.Add(pExp.Aba);

            tpEstatSetor.Controls.Add(tcSetor);

            //logo depois de "Estatísticas". TabPages.Insert antes do handle do TabControl existir e
            //ignorado em silencio pelo WinForms (a aba nao aparecia): forca a criacao do handle antes.
            IntPtr vHANDLE = tabControl1.Handle;
            int vPOS = tabControl1.TabPages.IndexOf(tpEstatisticas);
            tabControl1.TabPages.Insert(vPOS < 0 ? tabControl1.TabPages.Count : vPOS + 1, tpEstatSetor);

            //carrega na primeira vez que a aba do setor aparece; depois so pelo Atualizar
            tabControl1.SelectedIndexChanged += (s, e) => CarregaSetorSeVisivel();
            tcSetor.SelectedIndexChanged += (s, e) => CarregaSetorSeVisivel();
        }

        private void CarregaSetorSeVisivel()
        {
            if (tabControl1.SelectedTab != tpEstatSetor)
            {
                return;
            }
            foreach (SetorPainel p in vPAINEIS)
            {
                if (!p.Carregada && tcSetor.SelectedTab == p.Aba)
                {
                    CarregaSetor(p);
                }
            }
        }

        private void MontaAbaSetor(SetorPainel p)
        {
            TabPage tp = p.Aba;
            //---------------------------------------------------------------- topo (filtros)
            Panel pnTopo = new Panel();
            pnTopo.Dock = DockStyle.Top;
            pnTopo.Height = 44;

            Label lblTitulo = new Label();
            lblTitulo.AutoSize = true;
            lblTitulo.Font = new Font("Microsoft Sans Serif", 12F, FontStyle.Bold);
            lblTitulo.Location = new Point(8, 10);
            lblTitulo.Text = p.Expedicao ? "Expedição - Pesado x Faturado" : p.Nome + " - Programado x Realizado";

            Label lblDe = new Label();
            lblDe.AutoSize = true;
            lblDe.Location = new Point(320, 14);
            lblDe.Text = "Data Prevista PCP de";

            p.DtIni = new DateTimePicker();
            p.DtIni.Format = DateTimePickerFormat.Short;
            p.DtIni.Location = new Point(460, 10);
            p.DtIni.Width = 120;
            p.DtIni.Value = DateTime.Today;

            Label lblAte = new Label();
            lblAte.AutoSize = true;
            lblAte.Location = new Point(590, 14);
            lblAte.Text = "até";

            p.DtFim = new DateTimePicker();
            p.DtFim.Format = DateTimePickerFormat.Short;
            p.DtFim.Location = new Point(620, 10);
            p.DtFim.Width = 120;
            p.DtFim.Value = DateTime.Today;

            Button btnAtualizar = new Button();
            btnAtualizar.Location = new Point(755, 6);
            btnAtualizar.Size = new Size(135, 31);
            btnAtualizar.Text = "Atualizar";
            btnAtualizar.UseVisualStyleBackColor = true;
            btnAtualizar.Click += (s, e) => CarregaSetor(p);
            p.BtnAtualizar = btnAtualizar;

            p.LblAtualizado = new Label();
            p.LblAtualizado.AutoSize = true;
            p.LblAtualizado.ForeColor = Color.DimGray;
            p.LblAtualizado.Location = new Point(905, 14);

            pnTopo.Controls.Add(lblTitulo);
            pnTopo.Controls.Add(lblDe);
            pnTopo.Controls.Add(p.DtIni);
            pnTopo.Controls.Add(lblAte);
            pnTopo.Controls.Add(p.DtFim);
            pnTopo.Controls.Add(btnAtualizar);
            pnTopo.Controls.Add(p.LblAtualizado);

            //[2026-12-01 - RONALDO FAJAN] ajuda da tela (antes era um rodape de texto)
            Button btnAjuda = new Button();
            btnAjuda.Text = "?";
            btnAjuda.Font = new Font("Segoe UI", 12F, FontStyle.Bold);
            btnAjuda.ForeColor = Color.White;
            btnAjuda.BackColor = Color.FromArgb(30, 136, 229);
            btnAjuda.FlatStyle = FlatStyle.Flat;
            btnAjuda.FlatAppearance.BorderSize = 0;
            btnAjuda.Size = new Size(31, 31);
            btnAjuda.Location = new Point(1080, 6);
            btnAjuda.Cursor = Cursors.Hand;
            System.Drawing.Drawing2D.GraphicsPath vCIRC = new System.Drawing.Drawing2D.GraphicsPath();
            vCIRC.AddEllipse(0, 0, 31, 31);
            btnAjuda.Region = new Region(vCIRC);
            new ToolTip().SetToolTip(btnAjuda, "Como ler esta tela");
            btnAjuda.Click += (s, e) => AbreAjudaSetor(p);
            pnTopo.Controls.Add(btnAjuda);

            //[2026-12-01 - RONALDO FAJAN] titulo maior (Metalizacao) empurra os filtros para a direita; o filtro da
            //Metalizacao e pela liberacao da montagem
            if (p.RotuloPcp != "Data PCP")
            {
                lblDe.Text = p.RotuloPcp + " de";
            }
            int vDESLOC = Math.Max(0, lblTitulo.PreferredWidth + 8 + 18 - lblDe.Left);
            if (vDESLOC > 0)
            {
                foreach (Control c in pnTopo.Controls)
                {
                    if (c != lblTitulo)
                    {
                        c.Left += vDESLOC;
                    }
                }
            }

            //---------------------------------------------------------------- cartoes
            TableLayoutPanel tlp = new TableLayoutPanel();
            tlp.Dock = DockStyle.Top;
            tlp.Height = 118;
            tlp.BackColor = Color.White;
            tlp.Padding = new Padding(4);
            tlp.ColumnCount = 9;
            tlp.RowCount = 1;
            for (int c = 0; c < 9; c++)
            {
                tlp.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100F / 9));
            }
            tlp.RowStyles.Add(new RowStyle(SizeType.Percent, 100F));

            if (p.Expedicao)
            {
                MontaCartoesExpedicao(p, tlp);
            }
            else
            {
            tlp.Controls.Add(CardSetor(p, "Programado", "PROG_CIC", COR_SETOR_PROG,
                r => "novas " + Num(r, "PROG_NOVO_CIC") + " + cont. " + Num(r, "PROG_CONT_CIC")
                     + "\n+ atrasado na entrada " + Num(r, "PROG_ATR_INI_CIC")), 0, 0);
            //[2026-12-01 - RONALDO FAJAN] apontado = do programado + nao programado (escolha do usuario):
            //  do programado = Data PCP no dia + continuacao de ordem de varios dias dentro do prazo pelo ritmo
            //                  da injetora (fim planejado);
            //  nao programado = atrasado (depois do fim planejado) + adiantado + sem Data PCP.
            //[2026-12-03 - RONALDO FAJAN] usuario: "Atingimento" virou "Eficiencia" e "Atrasados" virou "Apontado Atrasado"
            //[2026-12-01 - RONALDO FAJAN] ordem pedida: Programado > Realizado > Atrasados > Total apontado >
            //Atingimento > Media 30 dias > Projecao de hoje > Ciclos sem programacao > Total de ciclos (carteira).
            //Concluido, Saldo e Previsao sairam dos cartoes (continuam nas grades).
            tlp.Controls.Add(CardSetor(p, "Realizado", "REAL_DOPROG_CIC", COR_SETOR_REAL,
                r => "do dia " + Num(r, "REAL_DIA_CIC") + " + continuação no prazo " + Num(r, "REAL_AND_CIC")), 1, 0);
            tlp.Controls.Add(CardSetor(p, "Apontado Atrasado", "REAL_ATR_CIC", COR_SETOR_SALDO,
                r => Num(r, "REAL_ATR_ORDENS") + " ordens fora do prazo" + (Dec(r, "REAL_OUT_CIC") > 0 ? " | sem PCP " + Num(r, "REAL_OUT_CIC") : "")), 2, 0);
            tlp.Controls.Add(CardSetor(p, "Total apontado", "REAL_CIC", COR_SETOR_PROG,
                r => "realizado + apontado atrasado | " + Num(r, "REAL_PECAS") + " pç"), 3, 0);
            tlp.Controls.Add(CardSetor(p, "Eficiência", "ATING_PCT", COR_SETOR_REAL,
                r => "realizado ÷ programado\nda carga total: " + Pct(r, "ATING_CARGA_PCT")), 4, 0);
            tlp.Controls.Add(CardSetor(p, "Média 30 dias", "MEDIA_30D_CIC", COR_SETOR_SALDO,
                r => p.Unid + " por dia trabalhado"), 5, 0);
            tlp.Controls.Add(CardSetor(p, "Projeção de hoje", "PROJ_HOJE_CIC", COR_SETOR_PREV,
                r => "até agora " + Num(r, "REAL_HOJE_CIC") + " (" + Pct(r, "FRAC_HOJE_PCT") + " do dia)"), 6, 0);
            //[2026-12-01 - RONALDO FAJAN] pedido do usuario: carteira programada + representativo num cartao so;
            //no espaco livre, os dias de carteira (carteira geral / media 30 dias) com o gargalo por injetora
            tlp.Controls.Add(CardSetor(p, "Carteira de ciclos", "CARTEIRA_GERAL_CIC", COR_SETOR_SALDO,
                r => (p.Codigo == "MET" ? "liberada " : "programada ") + Num(r, "CARTEIRA_PROG_CIC")
                     + (p.Codigo == "MET" ? "\nem montagem " : "\nrepresentativo ") + Num(r, "REPR_CIC")), 7, 0);
            tlp.Controls.Add(CardSetor(p, "Dias de carteira", "DIAS_CARTEIRA", COR_SETOR_PREV,
                r => "setor até " + Dta(r, "DT_FIM_CARTEIRA") + "\n"
                     + (EhInj(p) ? "gargalo " + Txt(r, "GARG_MAQ_NOME").Replace("INJETORA ", "") + ": " : "fila do C.T.: ")
                     + Dia1(r, "GARG_DIAS") + " d - " + Dta(r, "DT_FIM_GARG")), 8, 0);
            }

            //---------------------------------------------------------------- grafico + grades
            //[2026-12-01 - RONALDO FAJAN] visual: antialias, grade leve, sem bordas, legenda na ordem das series,
            //largura maxima de barra (1 dia nao vira um bloco), dica com o valor ao passar o mouse
            p.Grafico = new Chart();
            p.Grafico.Dock = DockStyle.Fill;
            p.Grafico.BackColor = Color.White;
            p.Grafico.AntiAliasing = AntiAliasingStyles.All;
            p.Grafico.TextAntiAliasingQuality = TextAntiAliasingQuality.High;
            ChartArea area = new ChartArea("dias");
            area.BackColor = Color.White;
            area.AxisX.MajorGrid.Enabled = false;
            area.AxisX.MajorTickMark.Enabled = false;
            area.AxisX.Interval = 1;
            area.AxisX.IsMarginVisible = true;
            area.AxisX.LineColor = Color.FromArgb(190, 190, 190);
            area.AxisX.LabelStyle.Font = new Font("Segoe UI", 8.5F);
            area.AxisX.LabelStyle.ForeColor = Color.FromArgb(70, 70, 70);
            area.AxisY.LineColor = Color.Transparent;
            area.AxisY.MajorTickMark.Enabled = false;
            area.AxisY.MajorGrid.LineColor = Color.FromArgb(232, 232, 232);
            area.AxisY.MajorGrid.LineDashStyle = ChartDashStyle.Dash;
            area.AxisY.LabelStyle.Format = "N0";
            area.AxisY.LabelStyle.Font = new Font("Segoe UI", 8F);
            area.AxisY.LabelStyle.ForeColor = Color.FromArgb(110, 110, 110);
            area.AxisY.IsStartedFromZero = true;
            area.AxisY.IsLabelAutoFit = false;          //sem rotulos escalonados (duas colunas de numeros)
            area.AxisY.LabelStyle.IsStaggered = false;
            area.AxisX.LabelStyle.IsStaggered = false;
            p.Grafico.ChartAreas.Add(area);
            Legend leg = new Legend("leg");
            leg.Docking = Docking.Top;
            leg.IsDockedInsideChartArea = false;
            leg.Alignment = StringAlignment.Center;
            leg.LegendItemOrder = LegendItemOrder.ReversedSeriesOrder;   //o Chart lista ao contrario: assim fica Programado, Realizado, Atrasado
            leg.Font = new Font("Segoe UI", 8.5F);
            leg.ForeColor = Color.FromArgb(60, 60, 60);
            leg.BackColor = Color.Transparent;
            p.Grafico.Legends.Add(leg);
            p.Grafico.Titles.Add(new Title("Programado x Realizado por dia (" + p.Unid + ")", Docking.Top,
                                           new Font("Segoe UI", 10F, FontStyle.Bold), Color.FromArgb(50, 50, 50)));
            //[2026-12-01 - RONALDO FAJAN] programado ao lado do realizado empilhado (do dia + atrasadas + outras)
            //[2026-12-01 - RONALDO FAJAN] 3 colunas lado a lado (pedido do usuario)
            //[2026-12-02 - RONALDO FAJAN] coluna do programado = carga do dia, empilhada: atrasado na entrada (azul forte)
            //+ programado do dia (azul claro); realizado do programado e realizado atrasado ao lado; linha de capacidade
            AddSerie(p, "ProgAtrasado",            SeriesChartType.StackedColumn, COR_G_PROG_ATR,  "");
            AddSerie(p, "Programado",              SeriesChartType.StackedColumn, COR_G_PROG_DIA,  "");
            AddSerie(p, "Realizado do programado", SeriesChartType.StackedColumn, COR_G_DIA,       "");
            AddSerie(p, "Atrasado",                SeriesChartType.StackedColumn, COR_REAL_ATRASO, "");
            p.Grafico.Series["ProgAtrasado"]["StackedGroupName"]            = "prog";
            p.Grafico.Series["Programado"]["StackedGroupName"]              = "prog";
            p.Grafico.Series["Realizado do programado"]["StackedGroupName"] = "real";
            p.Grafico.Series["Atrasado"]["StackedGroupName"]                = "atr";
            AddSerie(p, "Capacidade",              SeriesChartType.Line,          COR_G_CAPAC,     null);
            p.Grafico.Series["Capacidade"].BorderWidth = 2;
            p.Grafico.Series["Capacidade"].BorderDashStyle = ChartDashStyle.Dash;
            p.Grafico.Series["Capacidade"].EmptyPointStyle.Color = Color.Transparent;   //dia sem expediente: linha em branco

            p.GDias     = CriaGradeSetor();
            p.GMaq = CriaGradeSetor();
            p.GOrdens   = CriaGradeSetor();

            TabControl tcGrades = new TabControl();
            tcGrades.Dock = DockStyle.Fill;
            p.TcGrades = tcGrades;
            p.GOrdens.Tag = "ORDENS";
            if (p.Expedicao)
            {
                //[2026-12-01 - RONALDO FAJAN] Por item: barra do % faturado (do pesado) em cada linha; parado em vermelho
                p.GMaq.Tag = "PEDIDOS";
                p.GMaq.CellPainting += GradeBarra_CellPainting;
            }
            //[2026-12-01 - RONALDO FAJAN] o grafico acompanha a aba: por dia ou por maquina (por ordem mantem o ultimo)
            tcGrades.SelectedIndexChanged += (s, e) => AtualizaGraficoSetor(p);
            foreach (KeyValuePair<string, DataGridView> par in new[]
                     {
                         new KeyValuePair<string, DataGridView>("Por dia", p.GDias),
                         new KeyValuePair<string, DataGridView>(p.Expedicao ? "Por item" : p.PorEtapa ? "Por etapa" : "Por máquina", p.GMaq),
                         new KeyValuePair<string, DataGridView>("Por ordem", p.GOrdens)
                     })
            {
                TabPage tpg = new TabPage(par.Key);
                tpg.UseVisualStyleBackColor = true;
                tpg.Controls.Add(par.Value);
                tcGrades.TabPages.Add(tpg);
            }

            SplitContainer spl = new SplitContainer();
            spl.Dock = DockStyle.Fill;
            spl.Orientation = Orientation.Horizontal;
            spl.Panel1.Controls.Add(p.Grafico);
            spl.Panel2.Controls.Add(tcGrades);
            spl.HandleCreated += (s, e) =>
            {
                try { spl.SplitterDistance = Math.Max(220, spl.Height * 50 / 100); } catch { }
            };

            tp.Controls.Add(spl);
            tp.Controls.Add(tlp);
            tp.Controls.Add(pnTopo);
        }

        /// <summary>
        /// [2026-12-01 - RONALDO FAJAN] Ajuda da Injecao: secoes com titulo em negrito, numa janela modal.
        /// </summary>
        private void AbreAjudaSetor(SetorPainel p)
        {
            using (Form frm = new Form())
            {
                frm.Text = p.Nome + " - Programado x Realizado: como ler esta tela";
                frm.StartPosition = FormStartPosition.CenterParent;
                frm.Size = new Size(820, 680);
                frm.MinimizeBox = false;
                frm.MaximizeBox = false;
                frm.ShowIcon = false;
                frm.ShowInTaskbar = false;
                frm.BackColor = Color.White;

                RichTextBox rtb = new RichTextBox();
                rtb.Dock = DockStyle.Fill;
                rtb.ReadOnly = true;
                rtb.BorderStyle = BorderStyle.None;
                rtb.BackColor = Color.White;
                rtb.Font = new Font("Segoe UI", 10F);
                rtb.DetectUrls = false;

                Font fTit = new Font("Segoe UI", 12F, FontStyle.Bold);
                Font fSub = new Font("Segoe UI", 10F, FontStyle.Bold);
                Font fTxt = new Font("Segoe UI", 10F);
                Color cTit = Color.FromArgb(30, 100, 180);

                Action<string> T = t => { rtb.SelectionFont = fTit; rtb.SelectionColor = cTit; rtb.AppendText(t + "\n"); };
                Action<string, string> I = (nome, txt) =>
                {
                    rtb.SelectionBullet = true; rtb.SelectionIndent = 8; rtb.BulletIndent = 12;
                    rtb.SelectionFont = fSub; rtb.SelectionColor = Color.FromArgb(40, 40, 40); rtb.AppendText(nome + ": ");
                    rtb.SelectionFont = fTxt; rtb.SelectionColor = Color.FromArgb(60, 60, 60); rtb.AppendText(txt + "\n");
                    rtb.SelectionBullet = false; rtb.SelectionIndent = 0;
                };
                Action L = () => { rtb.SelectionFont = fTxt; rtb.AppendText("\n"); };

                if (p.Expedicao)
                {
                    //[2026-12-01 - RONALDO FAJAN] Expedicao v2: pesado x faturado por item acabado, sem valores
                    T("O indicador");
                    I("Pergunta", "o que foi PESADO na expedição (virou produto acabado) já foi FATURADO ao cliente? Medido por item acabado do pedido, em peças.");
                    I("Pesado", "apontamentos da PESAGEM - EXPEDIÇÃO (C.T. 20202, operação 205) da ordem do item acabado. No conjunto conta só a pesagem do conjunto, não a dos semis (enfeite, pedra...).");
                    I("Faturado", "notas da filial 900 (séries 0 e RV, não canceladas) ligadas ao item do pedido.");
                    I("Fila do item", "o faturado do item quita as pesagens mais antigas primeiro. Assim cada pesagem sabe quanto dela já foi faturado, quanto ainda aguarda e quanto passou da quantidade do pedido (sobra que fica em estoque).");
                    I("Período", "o filtro 'Pesagem de / até' escolhe as pesagens analisadas; o faturamento conta até hoje.");
                    L();
                    T("Cartões");
                    I("Pesado", "peças pesadas no período (itens acabados e ordens).");
                    I("Faturado do pesado", "quanto dessas pesagens já foi faturado.");
                    I("% Faturado", "faturado ÷ (faturado + aguardando), com a barra: verde a partir de 90%, laranja de 50% a 90%, vermelho abaixo de 50%. Sobra do pedido e pesagem sem pedido ficam fora da conta.");
                    I("Aguardando faturar", "pesado no período e ainda não faturado.");
                    I("Sem pedido", "pesado de ordem sem pedido (reposição/estoque); no rodapé, a sobra acima da quantidade do pedido.");
                    I("Faturado no período", "peças das notas emitidas no período (fluxo do faturamento, qualquer data de pesagem).");
                    I("Média 30 dias", "peças pesadas por dia trabalhado nos últimos 30 dias.");
                    I("Pronto a faturar", "tudo o que está pesado e não faturado hoje (pesagens dos últimos 90 dias). Independe do período.");
                    I("Parado +3 dias", "parte do pronto a faturar pesada há mais de 3 dias.");
                    L();
                    T("Gráfico e grades");
                    I("Gráfico", "por dia da pesagem: azul = pesado, verde = já faturado, vermelho = aguardando faturar.");
                    I("Por dia", "o mesmo por dia, com sem pedido, sobra, o faturado no dia e as entregas programadas.");
                    I("Por item", "cada item acabado do pedido pesado no período e, depois, os itens com pesagem anterior ainda aguardando. A barra mostra o % faturado do que foi pesado. Vermelho = parado há mais de 3 dias.");
                    I("Por ordem", "o mesmo por ordem de produção.");
                    I("Atualização", "a tela lê uma FOTO pronta do banco (\"Foto das HH:mm\" no topo), refeita a cada 10 minutos das 5h às 22h para o dia de hoje. Outro período é calculado na primeira consulta e guardado por 1 hora.");
                }
                else
                {
                //[2026-12-01 - RONALDO FAJAN] textos por setor (Injecao / Montagem)
                bool vINJ = EhInj(p);
                string vMQ = vINJ ? "injetora" : "C.T.";
                T("Unidade");
                bool vMET = p.Codigo == "MET";
                I(p.UnidCap, vINJ ? "ciclos da injetora = quantidade ÷ peças por ciclo. As peças aparecem nos rodapés dos cartões e nas grades."
                           : vMET ? "ciclos = peças da 1ª pesagem ÷ peças por ciclo da METALIZAÇÃO (operação 107, cargas de satélite). A grade Por etapa usa peças, porque no verniz e no desgalho o ciclo não vale."
                                  : "ciclos da montagem = quantidade ÷ peças por ciclo da operação 103 (peças por satélite). As peças aparecem nos rodapés dos cartões e nas grades.");
                if (vMET)
                {
                    I("Apontamentos", "cartões, gráfico por dia e grade Por ordem: a 1ª PESAGEM (op. 204, C.T. 20202) das ordens metalizadas, o produto que passou pela metalização e pelo desgalho. A pesagem da expedição (op. 205) não conta como realizado; a ordem que foi pesada direto na 205 só sai do saldo.");
                    I("Liberação", "a metalização não tem Data PCP: o 'programado' de cada dia é o que a MONTAGEM liberou naquele dia (dia do último apontamento da montagem, com a montagem terminada). Mede a metalização em si, sem herdar o atraso da montagem.");
                }
                else if (!vINJ)
                {
                    I("Apontamentos", "só os dos CTs MONTAGEM (1020101) e MONTAGEM REPRESENTATIVO (10201).");
                    I("Data PCP", "a data em que o PCP programou a ordem para a montagem. A reprogramação automática da fila (sobra empurrada para o dia seguinte) não muda essa data aqui: a sobra conta como atrasada, igual ao KPI da fila.");
                }
                L();
                T("Filtro");
                I("Data Prevista PCP de / até", "período analisado nos cartões e nas grades.");
                I("Gráfico e grade por dia", "os últimos 7 dias com movimento (programado ou apontado) até a data final do filtro.");
                //[2026-12-03 - RONALDO FAJAN] foto pronta
                I("Atualização", "a tela lê uma FOTO pronta do banco (\"Foto das HH:mm\" no topo), refeita a cada 10 minutos das 5h às 22h para o dia de hoje. Outro período é calculado na primeira consulta e guardado por 1 hora. Assim a tela abre rápido e não pesa no apontamento.");
                L();
                T("Cartões");
                I("Programado", "cota de produção pelo ritmo " + (vINJ ? "de cada injetora" : "do C.T.") + ". Novas = cota do 1º dia das ordens com Data PCP no dia; Continuação = cota do dia das ordens de vários dias que começaram antes e ainda estão no prazo.");
                I("Carga do dia", "coluna azul do gráfico, empilhada: azul claro = programado do dia (novas + continuação); azul forte = programado ATRASADO que entra no dia. O atrasado é o saldo, no início do dia, das ordens com o fim planejado vencido, mas só entra o que cabe na FOLGA de capacidade depois do programado do dia (programação conforme o parâmetro"
                    + (EhInj(p) ? ", injetora por injetora, pela média de 30 dias de cada uma). " : ", pela capacidade do C.T.). ")
                    + "O atrasado total da fila aparece na grade Por dia. "
                    + (p.Codigo == "MON" ? "Nos dias com plano da fila automática, a carga é a própria ALOCAÇÃO da fila naquele dia (sobras = atrasado; programadas/novas = do dia), mais as liberações manuais (ex.: senha do supervisor) com Data PCP no dia e fora do plano. " : "")
                    + "Nos cartões, o atrasado conta só na entrada do 1º dia do período (somar todos os dias repetiria a mesma ordem). Eficiência da carga = total apontado ÷ (atrasado + programado). A linha tracejada é a capacidade "
                    + (EhInj(p) ? "(média de 30 dias da injeção)." : "do C.T. (parâmetro da fila, em dias úteis)."));
                I("Realizado", "apontado nas ordens programadas: do próprio dia + continuação dentro do prazo.");
                I("Apontado Atrasado", "apontado em ordens que já passaram do fim planejado (e, se houver, em ordens sem Data PCP ou adiantadas).");
                I("Total apontado", "Realizado + Apontado Atrasado. Bate com a aba Ordens Apontadas.");
                I("Eficiência", "Realizado ÷ Programado (antes chamado Atingimento). Verde a partir de 100%.");
                I("Média 30 dias", p.Unid + " por dia trabalhado nos últimos 30 dias (cada dia da semana com seu peso; domingos e feriados não contam; dia com menos de 30% da média — apontamento falho — fica fora da média e dos pesos).");
                I("Projeção de hoje", "o que já foi apontado hoje + o que um dia típico ainda produz a partir desta hora.");
                if (vMET) I("Carteira de ciclos", "o que ainda falta chegar à 1ª pesagem: liberada (montagem terminada, ainda não pesada) + em montagem (montagem já programada no C.T. 1020101 e ainda não terminada). Independe do período.");
                else I("Carteira de ciclos", vINJ
                    ? "tudo o que ainda falta injetar: programada (saldo das ordens já nas injetoras, com Data PCP de qualquer data, descontado o apontado e o refugo) + representativo (saldo das ordens paradas no CT 10101, ainda sem injetora). Independe do período."
                    : "tudo o que ainda falta montar: programada (saldo das ordens já no C.T. MONTAGEM, descontado o apontado e o refugo) + representativo (saldo das ordens paradas no CT 10201, aguardando a fila/PCP). Independe do período.");
                if (vMET) I("Dias de carteira", "carteira de ciclos ÷ média 30 dias da metalização = dias de trabalho para metalizar tudo o que já está liberado ou em montagem.");
                else I("Dias de carteira", vINJ
                    ? "carteira de ciclos ÷ média 30 dias = dias de trabalho para zerar a injeção se a carga pudesse ser dividida entre as injetoras; a data conta segunda a sábado e feriados. Gargalo = injetora com mais dias de fila (saldo nela ÷ média dela): como o molde prende a ordem à máquina, esse é o prazo real para esvaziar a carteira programada."
                    : "carteira de ciclos ÷ média 30 dias = dias de trabalho para zerar a montagem, pelo calendário real do setor (" + p.Dias + ", sem feriados). Como a montagem tem um C.T. só, o rodapé mostra só a fila já programada nele (sem o representativo).");
                I("Saldo, conclusão e previsão", "ficam nas grades Por máquina e Por ordem (fila, previsão de término e situação de cada ordem).");
                L();
                T("Conceitos");
                if (vINJ)
                {
                    //[2026-12-02 - RONALDO FAJAN] molde familia e ritmo pela capacidade (decisoes do usuario)
                    I("Molde família", "ordens de produtos diferentes injetadas juntas (ex.: direito/esquerdo) contam os ciclos da máquina uma vez só: os ciclos e o saldo delas são divididos pelo número de ordens do grupo (reconhecido quando o par é apontado junto pelo menos 2 vezes).");
                    I("Ritmo da cota", "média de 30 dias da injetora; com menos de 5 dias trabalhados, usa a capacidade cadastrada (padrão 1.200 ciclos/dia).");
                }
                I("Fim planejado", "Data PCP + " + p.Unid + " necessários ÷ média diária " + (vINJ ? "da própria injetora" : "do C.T.") + ", contando só dias de trabalho. Até ele a ordem está no prazo; depois, está atrasada.");
                I("Fila " + (vINJ ? "da injetora" : "do C.T."), "ordens pendentes na sequência Data PCP → Prior. Seq. → ordem (as atrasadas vêm primeiro); o saldo acumulado ÷ média " + (vINJ ? "da injetora" : "do C.T.") + " dá a previsão de término.");
                L();
                T("Gráfico");
                I("Por dia / Por máquina", "azul = programado, verde = realizado do programado, vermelho = atrasado. Passe o mouse na coluna para ver o valor.");
                if (vMET) I("Por etapa", "azul = apontado no período, verde = média de 30 dias por dia, vermelho = peças aguardando a etapa (todas em peças).");
                I("Por ordem", "mantém o gráfico por dia.");
                L();
                T("Grades");
                I("Por dia", "programado (novas + continuação), realizado do programado, não programado e total por dia, com a situação do dia.");
                if (vMET) I("Por etapa", "cada C.T. da cadeia depois da montagem (verniz base → metalização → verniz top → desmontagem → desgalho → pintura): apontado no período, média de 30 dias e o que está AGUARDANDO a etapa = já feito na etapa anterior da ordem e ainda não feito nesta (ordens abertas). 'Acumulando' = mais de 2 dias de fila. A desmontagem é opcional e quase não é apontada: fica sem fila.");
                else I("Por máquina", "o mesmo por " + vMQ + ", mais fila, média de 30 dias e previsão de fim.");
                I("Por ordem", "linha vermelha = ordem atrasada (fim planejado vencido). Situação: no prazo, em andamento, vai atrasar, atrasada ou concluída. 'Atende entrega?' compara a previsão de término com a data de entrega.");

                }
                rtb.SelectionStart = 0;

                Panel pnBotao = new Panel();
                pnBotao.Dock = DockStyle.Bottom;
                pnBotao.Height = 48;
                Button btnFechar = new Button();
                btnFechar.Text = "Fechar";
                btnFechar.Size = new Size(110, 32);
                btnFechar.Anchor = AnchorStyles.Right | AnchorStyles.Bottom;
                btnFechar.Location = new Point(pnBotao.Width - 125, 8);
                btnFechar.DialogResult = DialogResult.OK;
                pnBotao.Controls.Add(btnFechar);
                pnBotao.Resize += (s2, e2) => btnFechar.Left = pnBotao.Width - 125;

                Panel pnTexto = new Panel();
                pnTexto.Dock = DockStyle.Fill;
                pnTexto.Padding = new Padding(18, 14, 18, 6);
                pnTexto.Controls.Add(rtb);

                frm.Controls.Add(pnTexto);
                frm.Controls.Add(pnBotao);
                frm.AcceptButton = btnFechar;
                frm.CancelButton = btnFechar;
                frm.ShowDialog(this);
            }
        }

        private void AddSerie(SetorPainel p, string nome, SeriesChartType tipo, Color cor, string grupo)
        {
            Series s = new Series(nome);
            s.ChartType = tipo;
            if (grupo != null)
            {
                //[2026-12-02 - RONALDO FAJAN] colunas mais largas e numeros dentro da coluna, legiveis (pedido do usuario):
                //sem limite de pixels; rotulo centralizado no pedaco (sem o "smart label", que jogava o numero para fora
                //com seta e sobrepunha); branco nas cores escuras, azul-marinho no azul claro
                s["PointWidth"] = "0.92";
                s.BorderWidth = 0;
                s.LabelForeColor = cor == COR_G_PROG_DIA ? Color.FromArgb(10, 40, 90) : Color.White;
                s.SmartLabelStyle.Enabled = false;
                s.ToolTip = nome + ": #VALY{N0} (#VALX)";
            }
            else
            {
                s.ToolTip = nome + ": #VALY{N0} (#VALX)";
            }
            s.Color = cor;
            s.ChartArea = "dias";
            s.Legend = "leg";
            s.IsValueShownAsLabel = false;   //rotulo ponto a ponto (so valores > 0)
            s.LabelFormat = "N0";
            s.Font = new Font("Segoe UI", 9F, FontStyle.Bold);
            p.Grafico.Series.Add(s);
        }

        /// <summary>
        /// [2026-12-01 - RONALDO FAJAN] Cartoes da Expedicao v2 (sem valores): Pesado > Faturado do pesado > % Faturado
        /// (barra) > Aguardando faturamento > Sem pedido > Faturado no periodo > Media 30 dias > Pronto a faturar > Parado.
        /// </summary>
        private void MontaCartoesExpedicao(SetorPainel p, TableLayoutPanel tlp)
        {
            tlp.Controls.Add(CardSetor(p, "Pesado", "PES_PECAS", COR_SETOR_PROG,
                r => Num(r, "PES_ITENS") + " itens acabados\n" + Num(r, "PES_ORDENS") + " ordens"), 0, 0);
            tlp.Controls.Add(CardSetor(p, "Faturado do pesado", "FATPES_PECAS", COR_SETOR_REAL,
                r => "do que foi pesado\nno período"), 1, 0);
            tlp.Controls.Add(CardSetor(p, "% Faturado", "FAT_PCT", COR_SETOR_REAL,
                r => "faturado ÷ (faturado +\naguardando)"), 2, 0);
            tlp.Controls.Add(CardSetor(p, "Aguardando faturar", "AGU_PECAS", COR_SETOR_SALDO,
                r => "pesado no período\n" + Num(r, "AGU_ITENS") + " itens"), 3, 0);
            tlp.Controls.Add(CardSetor(p, "Sem pedido", "PES_SEM", COR_SETOR_PREV,
                r => "pesado para estoque\nsobra do pedido " + Num(r, "EXC_PECAS")), 4, 0);
            tlp.Controls.Add(CardSetor(p, "Faturado no período", "FAT_PECAS", COR_SETOR_PROG,
                r => Num(r, "FAT_NOTAS") + " notas\n" + Num(r, "FAT_ITENS") + " itens"), 5, 0);
            tlp.Controls.Add(CardSetor(p, "Média 30 dias", "MEDIA_30D_PECAS", COR_SETOR_SALDO,
                r => "peças pesadas por\ndia trabalhado"), 6, 0);
            tlp.Controls.Add(CardSetor(p, "Pronto a faturar", "PRONTO_PECAS", COR_SETOR_PREV,
                r => "pesado e não faturado (hoje)\n" + Num(r, "PRONTO_ITENS") + " itens"), 7, 0);
            tlp.Controls.Add(CardSetor(p, "Parado +3 dias", "PARADO_PECAS", COR_SETOR_PREV,
                r => "pesado há mais de 3 dias\n" + Num(r, "PARADO_ITENS") + " itens"), 8, 0);
        }

        /// <summary>[2026-12-01 - RONALDO FAJAN] Grades da Expedicao: Por dia / Por pedido / Por ordem.</summary>
        private void MostraGradesExpedicao(SetorPainel p, DataTable dtDias, DataTable dtItem, DataTable dtOrd)
        {
            p.DiasDT = dtDias;
            p.MaqDT  = dtItem;
            MostraGrade(p.GDias, dtDias, new[]
            {
                "DIA|Dia|d", "DIA_SEMANA|Sem.|", "PES_PECAS|Pesado (pç)|N0", "PES_ITENS|Itens pesados|N0",
                "FATPES_PECAS|Faturado do pesado|N0", "AGU_PECAS|Aguardando faturar|N0", "FAT_PCT|% faturado|N1",
                "PES_SEM|Sem pedido|N0", "EXC_PECAS|Sobra do pedido|N0",
                "FAT_PECAS|Faturado no dia (pç)|N0", "FAT_NOTAS|Notas no dia|N0", "PROG_PECAS|Entregas programadas (pç)|N0",
                "STATUS|Situação|"
            });
            MostraGrade(p.GMaq, dtItem, new[]
            {
                "ORIGEM|Origem|", "PED|Pedido|", "ITP|Item|", "CLIENTE|Cliente|", "ALTERNATIVO|Alternativo|", "DESCRICAO|Descrição|",
                "QTD_PEDIDO|Qtde pedido|N0", "PES_PERIODO|Pesado no período|N0", "PES_TOTAL|Pesado total|N0",
                "FAT_PCT|% faturado|N1", "FATPES_PECAS|Faturado do pesado|N0", "AGU_PECAS|Aguardando faturar|N0",
                "EXC_PECAS|Sobra do pedido|N0", "FAT_TOTAL|Faturado do item|N0", "ORDENS|Ordens|N0",
                "DT_ULT_PESAGEM|Última pesagem|d", "DT_ULT_FAT|Último faturamento|d", "DT_PEND|Pesado aguardando desde|d",
                "DIAS_AGUARD|Dias aguardando|N0", "STATUS|Situação|"
            });
            if (p.GMaq.Columns.Contains("FAT_PCT"))
            {
                p.GMaq.Columns["FAT_PCT"].MinimumWidth = 140;
            }
            MostraGrade(p.GOrdens, dtOrd, new[]
            {
                "ORIGEM|Origem|", "PED|Pedido|", "ITP|Item|", "ORD|Ordem|", "SIT|Sit.|", "ALTERNATIVO|Alternativo|", "DESCRICAO|Descrição|",
                "PES_PERIODO|Pesado no período|N0", "PES_TOTAL|Pesado total|N0", "FATPES_PECAS|Faturado do pesado|N0",
                "AGU_PECAS|Aguardando faturar|N0", "EXC_PECAS|Sobra do pedido|N0", "FAT_PCT|% faturado|N1",
                "DT_ULT_PESAGEM|Última pesagem|d", "DT_PEND|Aguardando desde|d", "DIAS_AGUARD|Dias aguardando|N0", "STATUS|Situação|"
            });
        }

        /// <summary>[2026-12-01 - RONALDO FAJAN] Barra de % (marcador do faturado): fundo cinza, preenchimento pela faixa.</summary>
        private static void DesenhaBarra(Graphics g, Rectangle r, decimal pct, bool texto)
        {
            if (r.Width <= 4 || r.Height <= 2)
            {
                return;
            }
            g.SmoothingMode = System.Drawing.Drawing2D.SmoothingMode.AntiAlias;
            decimal vP = Math.Max(0, Math.Min(100, pct));
            Color vCOR = pct >= 90 ? Color.FromArgb(67, 160, 71) : pct >= 50 ? Color.FromArgb(251, 140, 0) : Color.FromArgb(229, 57, 53);
            using (Brush bf = new SolidBrush(Color.FromArgb(225, 225, 225)))
            {
                g.FillRectangle(bf, r);
            }
            int w = (int)Math.Round(r.Width * vP / 100m);
            if (w > 0)
            {
                using (Brush bc = new SolidBrush(vCOR))
                {
                    g.FillRectangle(bc, new Rectangle(r.X, r.Y, w, r.Height));
                }
            }
            if (texto)
            {
                using (Font f = new Font("Segoe UI", 8.25F, FontStyle.Bold))
                {
                    TextRenderer.DrawText(g, pct.ToString("N1", PT_BR) + "%", f, r, Color.Black,
                                          TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter);
                }
            }
        }

        private static void GradeBarra_CellPainting(object sender, DataGridViewCellPaintingEventArgs e)
        {
            DataGridView g = (DataGridView)sender;
            if (e.RowIndex < 0 || e.ColumnIndex < 0 || g.Columns[e.ColumnIndex].DataPropertyName != "FAT_PCT")
            {
                return;
            }
            e.PaintBackground(e.CellBounds, true);
            decimal? v = e.Value == null || e.Value == DBNull.Value ? (decimal?)null : ParseDec(e.Value);
            if (v.HasValue)
            {
                Rectangle r = new Rectangle(e.CellBounds.X + 6, e.CellBounds.Y + 4, e.CellBounds.Width - 12, e.CellBounds.Height - 8);
                DesenhaBarra(e.Graphics, r, v.Value, true);
            }
            e.Handled = true;
        }

        private Panel CardSetor(SetorPainel p, string titulo, string campo, Color fundo, Func<DataRow, string> rodape)
        {
            Panel card = new Panel();
            card.Dock = DockStyle.Fill;
            card.Margin = new Padding(3);
            card.BackColor = fundo;
            card.BorderStyle = BorderStyle.FixedSingle;

            Label lblValor = new Label();
            lblValor.Dock = DockStyle.Fill;
            lblValor.TextAlign = ContentAlignment.MiddleCenter;
            lblValor.Font = new Font("Microsoft Sans Serif", campo == "STATUS" ? 12F : 18F, FontStyle.Bold);
            lblValor.Text = "-";

            Label lblTit = new Label();
            lblTit.Dock = DockStyle.Top;
            lblTit.Height = 20;
            lblTit.AutoEllipsis = true;
            lblTit.TextAlign = ContentAlignment.MiddleCenter;
            lblTit.Font = new Font("Microsoft Sans Serif", 9F, FontStyle.Bold);
            lblTit.ForeColor = Color.FromArgb(60, 60, 60);
            lblTit.Text = titulo;

            Label lblSub = new Label();
            lblSub.Dock = DockStyle.Bottom;
            lblSub.Height = 30;
            lblSub.TextAlign = ContentAlignment.MiddleCenter;
            lblSub.Font = new Font("Microsoft Sans Serif", 8F);
            lblSub.ForeColor = Color.FromArgb(90, 90, 90);
            lblSub.Text = "";

            card.Controls.Add(lblValor);
            if (campo == "FAT_PCT")
            {
                //[2026-12-01 - RONALDO FAJAN] marcador do % faturado (pedido do usuario)
                Panel bar = new Panel();
                bar.Dock = DockStyle.Bottom;
                bar.Height = 12;
                bar.Padding = new Padding(10, 0, 10, 2);
                bar.Tag = 0m;
                bar.Paint += (s, e) => DesenhaBarra(e.Graphics, new Rectangle(10, 1, bar.Width - 20, 9), bar.Tag is decimal ? (decimal)bar.Tag : 0m, false);
                card.Controls.Add(bar);
                p.Barras[campo] = bar;
            }
            card.Controls.Add(lblSub);
            card.Controls.Add(lblTit);

            p.Valores[campo] = lblValor;
            p.Subs[lblSub] = rodape;
            return card;
        }

        private static DataGridView CriaGradeSetor()
        {
            DataGridView g = new DataGridView();
            g.Dock = DockStyle.Fill;
            g.ReadOnly = true;
            g.AllowUserToAddRows = false;
            g.AllowUserToDeleteRows = false;
            g.AllowUserToResizeRows = false;
            g.RowHeadersVisible = false;
            g.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
            //[2026-12-01] AllCells: com DisplayedCells a grade de aba escondida media so as linhas visiveis
            //(nenhuma) e cortava o nome da injetora / descricao
            g.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
            g.BackgroundColor = Color.White;
            g.BorderStyle = BorderStyle.None;
            g.EnableHeadersVisualStyles = false;
            g.ColumnHeadersDefaultCellStyle.Font = new Font("Microsoft Sans Serif", 8.25F, FontStyle.Bold);
            g.ColumnHeadersDefaultCellStyle.BackColor = Color.FromArgb(235, 235, 235);
            g.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            g.ColumnHeadersDefaultCellStyle.WrapMode = DataGridViewTriState.True;
            g.AlternatingRowsDefaultCellStyle.BackColor = Color.FromArgb(248, 248, 248);
            g.CellFormatting += GradeSetor_CellFormatting;
            return g;
        }

        //------------------------------------------------------------------------------------------ carga

        /// <summary>
        /// [2026-12-02 - RONALDO FAJAN] v1.1.0 - carga em segundo plano (async/await): as 4 consultas rodam fora da
        /// thread da tela; a janela continua respondendo (o terminal pode apontar) e mostra "Carregando...".
        /// Antes o Task.WaitAll congelava o app ate a ultima resposta (1 a 3 s; ate 30 s se a API estivesse lenta).
        /// </summary>
        private async void CarregaSetor(SetorPainel p)
        {
            if (p.Carregando)
            {
                return;
            }
            DateTime vINI = p.DtIni.Value.Date;
            DateTime vFIM = p.DtFim.Value.Date;

            if (vFIM < vINI)
            {
                MessageBox.Show("A data final não pode ser menor que a data inicial.", "Estatísticas por Setor",
                                MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }
            if ((vFIM - vINI).TotalDays > 92)
            {
                MessageBox.Show("O período máximo é de 93 dias.", "Estatísticas por Setor",
                                MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }

            string vDE  = vINI.ToString("dd/MM/yyyy");
            string vATE = vFIM.ToString("dd/MM/yyyy");

            p.Carregando = true;
            string vATUALIZADO = p.LblAtualizado.Text;
            try
            {
                p.Carregada = true;
                if (p.BtnAtualizar != null)
                {
                    p.BtnAtualizar.Enabled = false;
                }
                p.LblAtualizado.Text = "Carregando...";

                //as quatro consultas em paralelo (cada uma ~2 s no banco)
                Controller ct = new Controller();
                Task<DataTable> tRes = Task.Run(() => ct.GetEstatSetor("P_GET_" + p.Codigo + "_RESUMO",   vDE, vATE));
                //[2026-12-01] Por dia = historico dos ULTIMOS 7 DIAS COM MOVIMENTO (programado ou apontado) ate a data
                //final - domingo/feriado/dia parado nao aparece - ou o periodo inteiro, se maior. Busca 21 dias para
                //sempre achar 7 dias com movimento; o grafico usa os mesmos 7.
                DateTime vINI_DIAS = vINI < vFIM.AddDays(-20) ? vINI : vFIM.AddDays(-20);
                string vDE_DIAS = vINI_DIAS.ToString("dd/MM/yyyy");
                Task<DataTable> tDia = Task.Run(() => ct.GetEstatSetor("P_GET_" + p.Codigo + "_DIAS",     vDE_DIAS, vATE));
                Task<DataTable> tMaq = Task.Run(() => ct.GetEstatSetor("P_GET_" + p.Codigo + (p.Expedicao ? "_ITENS" : p.PorEtapa ? "_ETAPAS" : "_MAQUINAS"), vDE, vATE));
                Task<DataTable> tOrd = Task.Run(() => ct.GetEstatSetor("P_GET_" + p.Codigo + "_ORDENS",   vDE, vATE));
                await Task.WhenAll(tRes, tDia, tMaq, tOrd);
                if (IsDisposed)
                {
                    return;
                }

                DataTable dtRes = Tipada(tRes.Result);

                DataTable dtTodos = Tipada(tDia.Result);
                DataTable dtDias  = dtTodos == null ? null : dtTodos.Clone();
                p.Dias7DT        = dtTodos == null ? null : dtTodos.Clone();
                if (dtTodos != null)
                {
                    List<DataRow> vATIVOS = new List<DataRow>();
                    foreach (DataRow rd in dtTodos.Rows)
                    {
                        if (Dec(rd, "PROG_CIC") > 0 || Dec(rd, "REAL_CIC") > 0
                            || Dec(rd, "PROG_PECAS") > 0 || Dec(rd, "PES_PECAS") > 0 || Dec(rd, "FAT_PECAS") > 0)
                        {
                            vATIVOS.Add(rd);
                        }
                    }
                    int vPRIM7 = Math.Max(0, vATIVOS.Count - 7);
                    for (int i = 0; i < vATIVOS.Count; i++)
                    {
                        DateTime vDIA = rdDia(vATIVOS[i]);
                        if (i >= vPRIM7 || vDIA >= vINI)
                        {
                            dtDias.ImportRow(vATIVOS[i]);
                        }
                        if (i >= vPRIM7)
                        {
                            p.Dias7DT.ImportRow(vATIVOS[i]);
                        }
                    }
                }
                //[2026-12-02 - RONALDO FAJAN] carga do periodo = atrasado na entrada do 1o dia + programado dos dias (somar o
                //atrasado de todos os dias contaria a mesma ordem varias vezes); atingimento da carga = total apontado / carga
                if (dtRes != null && dtRes.Rows.Count > 0 && dtTodos != null && dtTodos.Columns.Contains("PROG_ATR_CIC"))
                {
                    decimal vATR_INI = 0, vPROG = 0, vREAL = 0;
                    bool vPRIMEIRO = true;
                    foreach (DataRow rd in dtTodos.Rows)
                    {
                        DateTime vD = rdDia(rd);
                        if (vD < vINI || vD > vFIM) continue;
                        if (vPRIMEIRO) { vATR_INI = Dec(rd, "PROG_ATR_CIC"); vPRIMEIRO = false; }
                        vPROG += Dec(rd, "PROG_CIC");
                        vREAL += Dec(rd, "REAL_CIC");
                    }
                    if (!dtRes.Columns.Contains("PROG_ATR_INI_CIC")) dtRes.Columns.Add("PROG_ATR_INI_CIC", typeof(decimal));
                    if (!dtRes.Columns.Contains("ATING_CARGA_PCT")) dtRes.Columns.Add("ATING_CARGA_PCT", typeof(decimal));
                    dtRes.Rows[0]["PROG_ATR_INI_CIC"] = Math.Round(vATR_INI, 1);
                    if (vATR_INI + vPROG > 0) dtRes.Rows[0]["ATING_CARGA_PCT"] = Math.Round(vREAL / (vATR_INI + vPROG) * 100, 1);
                }
                PreencheCartoesSetor(p, dtRes);

                DataTable dtMaq  = Tipada(tMaq.Result);
                p.DiasDT = dtDias;
                p.MaqDT  = dtMaq;

                if (p.Expedicao)
                {
                    MostraGradesExpedicao(p, dtDias, dtMaq, Tipada(tOrd.Result));
                    AtualizaGraficoSetor(p);
                    p.LblAtualizado.Text = TextoAtualizado(dtRes);
                    return;
                }

                MostraGrade(p.GDias, dtDias, new[]
                {
                    "DIA|Dia|d", "DIA_SEMANA|Sem.|", "PROG_CIC|Programado (cota)|N0", "PROG_NOVO_CIC|novas|N0", "PROG_CONT_CIC|continuação|N0", "PROG_OPS|Op. novas|N0",
                    "PROG_ATR_CIC|Atrasado que entra no dia|N0", "PROG_ATR_TOT_CIC|Atrasado total (fila)|N0", "PROG_ATR_ORDENS|ordens atrasadas|N0",
                    "PROG_TOTAL_CIC|Carga do dia (atrasado + programado)|N0", "ATING_CARGA_PCT|Eficiência da carga %|N1",
                    "REAL_DOPROG_CIC|Realizado do programado|N0", "ATING_PCT|Eficiência do programado %|N1",
                    "REAL_DIA_CIC|do próprio dia|N0", "REAL_AND_CIC|continuação no prazo|N0",
                    "REAL_NPROG_CIC|Não programado|N0", "REAL_ATR_CIC|atrasado|N0", "REAL_ATR_ORDENS|ordens atrasadas|N0",
                    "REAL_OUT_CIC|sem PCP / adiant.|N0", "REAL_CIC|Total apontado|N0", "ATR_PCT|% do apontado atrasado|N1",
                    "PROG_INI_CIC|Necessário das novas|N0", "FEITO_CIC|Feito das novas|N0",
                    "CONCL_PCT|Concluído %|N1", "REAL_PROG_CIC|Feito no próprio dia|N0", "ADER_PCT|Aderência %|N1",
                    "SALDO_CIC|Saldo (" + p.UnidAb + ")|N0", "CAP_CIC|Capacidade média|N0", "CAP_LINHA_CIC|Capacidade (linha do gráfico)|N0", "FILA_DIA|Plano da fila|", "PROJ_CIC|Projeção|N0",
                    "OPS_ATRASAM|Op. que atrasam|N0", "PREV_TERMINO|Previsão término|d", "STATUS|Situação|",
                    "PROG_PECAS|Programado (pç)|N0", "REAL_PECAS|Realizado (pç)|N0"
                });

                if (p.PorEtapa)
                {
                    //[2026-12-01 - RONALDO FAJAN] Metalizacao: cadeia depois da montagem, em pecas
                    MostraGrade(p.GMaq, dtMaq, new[]
                    {
                        "ETAPA|Etapa|N0", "MAQ|C.T.|", "NOME|Nome do C.T.|", "REAL_PECAS|Apontado no período (pç)|N0", "REAL_ORDENS|Ordens apontadas|N0",
                        "MEDIA_30D_PECAS|Média 30d (pç/dia)|N0", "DIAS_30D|Dias trab. 30d|N0",
                        "WIP_PECAS|Aguardando a etapa (pç)|N0", "WIP_ORDENS|Ordens aguardando|N0", "DIAS_FILA|Dias de fila|N1", "STATUS|Situação|"
                    });
                }
                else MostraGrade(p.GMaq, dtMaq, new[]
                {
                    "MAQ|C.T.|", "NOME|" + (EhInj(p) ? "Injetora" : "Nome do C.T.") + "|", "PROG_CIC|Programado (cota)|N0", "PROG_OPS|Op. novas|N0", "PROG_INI_CIC|Necessário das novas|N0",
                    "REAL_DOPROG_CIC|Realizado do programado|N0", "ATING_PCT|Eficiência do programado %|N1",
                    "REAL_NPROG_CIC|Não programado|N0", "REAL_ATR_CIC|atrasado|N0", "REAL_OUT_CIC|sem PCP / adiant.|N0",
                    "REAL_CIC|Total apontado|N0", "SALDO_CIC|Saldo do período|N0",
                    "ATRASO_CIC|Atraso anterior|N0", "FILA_OPS|Op. na fila|N0", "FILA_CIC|Fila total (" + p.UnidAb + ")|N0",
                    "MEDIA_30D_CIC|Média 30d (" + p.UnidAb + "/dia)|N0", "DIAS_30D|Dias trab. 30d|N0", "DIAS_FILA|Dias de fila|N1",
                    "PREV_FIM_PERIODO|Prev. fim do período|d", "PREV_FIM_FILA|Prev. fim da fila|d",
                    "OPS_ATRASAM|Op. que atrasam|N0", "STATUS|Situação|", "REAL_PECAS|Realizado (pç)|N0"
                });

                MostraGrade(p.GOrdens, Tipada(tOrd.Result), new[]
                {
                    "ORIGEM|Origem|", "DT_PCP|" + p.RotuloPcp + "|d", "FIM_PLAN|Fim planejado|d", "MAQ|C.T.|", "MAQ_NOME|" + (EhInj(p) ? "Injetora" : "Nome do C.T.") + "|", "ORD|Ordem|",
                    "SIT|Sit.|", "ALTERNATIVO|Alternativo|", "DESCRICAO|Descrição|", "PECAS_NEC|Peças nec.|N0",
                    "PECAS_FEITAS|Peças feitas|N0", "PECAS_SALDO|Peças saldo|N0", "PECAS_CICLO|Pç/ciclo|N0",
                    "CIC_NEC|" + p.UnidCap + " nec.|N0", "CIC_FEITO|" + p.UnidCap + " feitas|N0", "CIC_PERIODO|Feitas no período|N0",
                    "CIC_SALDO|Saldo (" + p.UnidAb + ")|N0", "PCT_CONCL|Concluído %|N1", "POS_FILA|Pos. fila|N0",
                    "CIC_FILA_ANTES|Fila antes (" + p.UnidAb + ")|N0", "MEDIA_MAQ|Média " + (EhInj(p) ? "injetora" : "C.T.") + "/dia|N0",
                    "PREV_TERMINO|Previsão término|d", "DIAS_DESVIO|Dias x fim planejado|N0", "STATUS|Situação|",
                    "DT_ENTREGA|Entrega|d", "STATUS_ENTREGA|Atende entrega?|"
                });

                AtualizaGraficoSetor(p);
                p.LblAtualizado.Text = TextoAtualizado(dtRes);
            }
            catch (Exception ex)
            {
                if (IsDisposed)
                {
                    return;
                }
                p.LblAtualizado.Text = vATUALIZADO;
                Exception vEX = ex is AggregateException && ex.InnerException != null ? ex.InnerException : ex;
                MessageBox.Show("Não foi possível carregar as Estatísticas da " + p.Nome + ".\n\n" + vEX.Message,
                                "Estatísticas por Setor", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
            finally
            {
                p.Carregando = false;
                if (p.BtnAtualizar != null && !p.BtnAtualizar.IsDisposed)
                {
                    p.BtnAtualizar.Enabled = true;
                }
            }
        }

        private void PreencheCartoesSetor(SetorPainel p, DataTable dt)
        {
            if (dt == null || dt.Rows.Count == 0)
            {
                foreach (Label lbl in p.Valores.Values) { lbl.Text = "-"; lbl.ForeColor = Color.Black; }
                foreach (Label lbl in p.Subs.Keys) { lbl.Text = ""; }
                return;
            }

            DataRow r = dt.Rows[0];
            foreach (KeyValuePair<string, Label> par in p.Valores)
            {
                string vCAMPO = par.Key;
                if (vCAMPO == "STATUS")
                {
                    par.Value.Text = TextoStatus(Txt(r, vCAMPO));
                }
                else if (vCAMPO.EndsWith("_PCT"))
                {
                    par.Value.Text = Pct(r, vCAMPO);
                }
                else if (vCAMPO.StartsWith("DIAS_"))
                {
                    par.Value.Text = Dia1(r, vCAMPO) + " dias";
                }
                else
                {
                    par.Value.Text = Num(r, vCAMPO);
                }
                par.Value.ForeColor = Color.Black;
            }
            foreach (KeyValuePair<Label, Func<DataRow, string>> sub in p.Subs)
            {
                sub.Key.Text = sub.Value(r);
            }
            foreach (KeyValuePair<string, Panel> bar in p.Barras)
            {
                bar.Value.Tag = Dec(r, bar.Key);
                bar.Value.Invalidate();
            }
            if (p.Expedicao)
            {
                decimal vFP = Dec(r, "FAT_PCT");
                Pinta(p, "FAT_PCT", vFP >= 90 ? COR_STATUS_OK : vFP >= 50 ? COR_STATUS_ALER : COR_STATUS_RUIM);
                Pinta(p, "AGU_PECAS", Dec(r, "AGU_PECAS") > 0 ? COR_STATUS_ALER : COR_STATUS_OK);
                Pinta(p, "PARADO_PECAS", Dec(r, "PARADO_PECAS") > 0 ? COR_STATUS_RUIM : COR_STATUS_OK);
                return;
            }

            bool vABAIXO = Dec(r, "REAL_DOPROG_CIC") < Dec(r, "PROG_CIC");
            Pinta(p, "REAL_DOPROG_CIC", vABAIXO ? COR_STATUS_RUIM : COR_STATUS_OK);
            Pinta(p, "REAL_ATR_CIC", Dec(r, "REAL_ATR_CIC") > 0 ? COR_REAL_ATRASO : COR_STATUS_OK);
            Pinta(p, "CARTEIRA_GERAL_CIC", Color.Black);
            Pinta(p, "DIAS_CARTEIRA", Color.Black);
            Pinta(p, "REAL_CIC", Color.Black);
            Pinta(p, "ATING_PCT", vABAIXO ? COR_STATUS_RUIM : COR_STATUS_OK);
            Pinta(p, "CONCL_PCT", Dec(r, "CONCL_PCT") >= 100 ? COR_STATUS_OK : COR_STATUS_ALER);
            Pinta(p, "SALDO_CIC", Dec(r, "SALDO_CIC") + Dec(r, "ATRASO_CIC") > 0 ? COR_STATUS_RUIM : COR_STATUS_OK);
            Pinta(p, "MEDIA_30D_CIC", Color.Black);
            Pinta(p, "STATUS", CorStatus(Txt(r, "STATUS")));
        }

        private void Pinta(SetorPainel p, string campo, Color cor)
        {
            Label lbl;
            if (p.Valores.TryGetValue(campo, out lbl))
            {
                lbl.ForeColor = cor;
            }
        }

        /// <summary>
        /// [2026-12-01 - RONALDO FAJAN] Grafico conforme a aba das grades: Por dia (eixo = dias, com a
        /// capacidade media) ou Por maquina (eixo = injetoras). Por ordem mantem o grafico por dia.
        /// </summary>
        private void AtualizaGraficoSetor(SetorPainel p)
        {
            bool vMAQ = !p.Expedicao && p.TcGrades != null && p.TcGrades.SelectedIndex == 1;
            DataTable dt = vMAQ ? p.MaqDT : p.Dias7DT;

            foreach (Series s in p.Grafico.Series)
            {
                s.Points.Clear();
            }
            string vATE = p.DtFim != null ? p.DtFim.Value.ToString("dd/MM") : "";
            p.Grafico.Titles[0].Text = vMAQ ? (p.PorEtapa ? "Cadeia da metalização por etapa (período do filtro, peças)"
                                                          : "Programado x Realizado por " + (EhInj(p) ? "injetora" : "C.T.") + " (período do filtro, " + p.Unid + ")")
                                            : "Programado x Realizado - últimos 7 dias até " + vATE + " (" + p.Unid + ")";
            //[2026-12-01] Por etapa: as 3 series mudam de sentido (apontado / media diaria / aguardando)
            bool vETAPA = vMAQ && p.PorEtapa;
            string[] vLEG = vETAPA ? new[] { "Apontado no período", "Média 30 dias por dia", "Aguardando a etapa" }
                          : p.Expedicao ? new[] { "Pesado", "Faturado do pesado", "Aguardando faturar" }
                                   : new[] { "Programado", "Realizado do programado", "Atrasado" };
            if (p.Expedicao)
            {
                p.Grafico.Titles[0].Text = "Pesado x Faturado (por dia da pesagem) - últimos 7 dias até " + vATE + " (peças)";
            }
            //[2026-12-02] series por nome (programado atrasado e capacidade so no grafico por dia)
            string[] vSERIES = { "Programado", "Realizado do programado", "Atrasado" };
            bool vCARGA = !vMAQ && !p.Expedicao;
            if (vCARGA)
            {
                vLEG = new[] { "Programado do dia", "Realizado do programado", "Realizado atrasado" };
            }
            for (int i = 0; i < 3; i++)
            {
                p.Grafico.Series[vSERIES[i]].LegendText = vLEG[i];
                p.Grafico.Series[vSERIES[i]].ToolTip = vLEG[i] + ": #VALY{N0} (#VALX)";
            }
            p.Grafico.Series["ProgAtrasado"].LegendText = "Programado atrasado";
            p.Grafico.Series["ProgAtrasado"].ToolTip = "Programado atrasado (entrou no dia): #VALY{N0} (#VALX)";
            p.Grafico.Series["ProgAtrasado"].IsVisibleInLegend = vCARGA;
            p.Grafico.Series["Capacidade"].LegendText = EhInj(p) ? "Capacidade (média 30 dias)" : "Capacidade do C.T.";
            p.Grafico.Series["Capacidade"].ToolTip = "Capacidade: #VALY{N0} (#VALX)";
            p.Grafico.Series["Capacidade"].IsVisibleInLegend = vCARGA;
            p.Grafico.ChartAreas[0].AxisX.LabelStyle.Angle = 0;
            p.Grafico.ChartAreas[0].AxisX.IsLabelAutoFit = true;
            p.Grafico.ChartAreas[0].AxisX.LabelAutoFitStyle = LabelAutoFitStyles.DecreaseFont | LabelAutoFitStyles.LabelsAngleStep30;
            if (dt == null)
            {
                return;
            }

            p.RotuloMin = 0;   //rotulo em toda coluna > 0
            //[2026-12-02] grafico da carga: sem rotulo nos pedacos com menos de 4% da maior coluna (numeros sobrepostos)
            if (vCARGA)
            {
                decimal vMAXV = 0;
                foreach (DataRow rm in dt.Rows)
                {
                    vMAXV = Math.Max(vMAXV, Math.Max(Dec(rm, "PROG_ATR_CIC") + Dec(rm, "PROG_CIC"),
                                                     Math.Max(Dec(rm, "REAL_DOPROG_CIC"), Dec(rm, "REAL_ATR_CIC"))));
                }
                //[2026-12-02] numero dentro da coluna (sem smart label): pedaco menor que 10% da maior coluna nao cabe o numero
                //(o branco vazava para o fundo branco); o valor continua no tooltip
                p.RotuloMin = vMAXV * 0.10m;
            }
            foreach (DataRow r in dt.Rows)
            {
                string vX;
                if (vMAQ)
                {
                    vX = Txt(r, "NOME").Replace("INJETORA ", "INJ. ");
                }
                else
                {
                    vX = r["DIA"] is DateTime ? ((DateTime)r["DIA"]).ToString("dd/MM") + " " + Txt(r, "DIA_SEMANA") : Txt(r, "DIA");
                }
                //[2026-12-02] a pilha do programado precisa de um ponto em todas as series da pilha
                AddPonto(p, "ProgAtrasado", vX, vCARGA ? Dec(r, "PROG_ATR_CIC") : 0, vCARGA);
                if (vCARGA)
                {
                    AddPonto(p, "Capacidade", vX, Dec(r, "CAP_LINHA_CIC"), false);
                    Series vCAP = p.Grafico.Series["Capacidade"];
                    vCAP.Points[vCAP.Points.Count - 1].IsEmpty = Dec(r, "CAP_LINHA_CIC") <= 0;
                }
                if (p.Expedicao)
                {
                    AddPonto(p, "Programado",              vX, Dec(r, "PES_PECAS"),    true);
                    AddPonto(p, "Realizado do programado", vX, Dec(r, "FATPES_PECAS"), true);
                    AddPonto(p, "Atrasado",                vX, Dec(r, "AGU_PECAS"),    true);
                    continue;
                }
                if (vETAPA)
                {
                    AddPonto(p, "Programado",              vX, Dec(r, "REAL_PECAS"),      true);
                    AddPonto(p, "Realizado do programado", vX, Dec(r, "MEDIA_30D_PECAS"), true);
                    AddPonto(p, "Atrasado",                vX, Dec(r, "WIP_PECAS"),       true);
                    continue;
                }
                AddPonto(p, "Programado",              vX, Dec(r, "PROG_CIC"),        true);
                AddPonto(p, "Realizado do programado", vX, Dec(r, "REAL_DOPROG_CIC"), true);
                AddPonto(p, "Atrasado",                vX, Dec(r, "REAL_ATR_CIC"),    true);
            }
        }

        //[2026-12-03 - RONALDO FAJAN] foto pronta do banco (CCS_TB_ESTAT_FOTO): mostra a hora da foto (coluna FOTO_DT)
        private static string TextoAtualizado(DataTable dtRes)
        {
            if (dtRes != null && dtRes.Rows.Count > 0 && dtRes.Columns.Contains("FOTO_DT"))
            {
                //a coluna pode chegar como data ou como texto (depende da conversao da API)
                object vV = dtRes.Rows[0]["FOTO_DT"];
                DateTime vD;
                if (vV is DateTime)
                {
                    return "Foto das " + ((DateTime)vV).ToString("HH:mm");   //o job refaz a cada 10 min
                }
                DateTime? vP = vV == null || vV == DBNull.Value ? (DateTime?)null : ParseData(vV);
                string vS = vV == null || vV == DBNull.Value ? "" : Convert.ToString(vV);
                if (vP.HasValue && vP.Value.TimeOfDay.TotalSeconds > 0)
                {
                    return "Foto das " + vP.Value.ToString("HH:mm");
                }
                if (DateTime.TryParse(vS, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, out vD) ||
                    DateTime.TryParse(vS, new System.Globalization.CultureInfo("pt-BR"), System.Globalization.DateTimeStyles.None, out vD))
                {
                    return "Foto das " + vD.ToString("HH:mm");
                }
            }
            return "Atualizado às " + DateTime.Now.ToString("HH:mm:ss");
        }

        private void AddPonto(SetorPainel p, string serie, string x, decimal valor, bool rotulo)
        {
            int i = p.Grafico.Series[serie].Points.AddXY(x, (double)valor);
            p.Grafico.Series[serie].Points[i].IsValueShownAsLabel = rotulo && valor >= 1 && valor >= p.RotuloMin;
            p.Grafico.Series[serie].Points[i].LabelFormat = "N0";
        }

        //------------------------------------------------------------------------------------------ grades

        /// <summary>
        /// Liga a tabela na grade com titulo e formato por coluna ("CAMPO|Titulo|formato";
        /// formato N0/N1 = numero, d = data). Coluna fora da lista fica escondida.
        /// </summary>
        private static void MostraGrade(DataGridView g, DataTable dt, string[] colunas)
        {
            //[2026-12-02 - RONALDO FAJAN] desempenho: com AutoSizeColumnsMode = AllCells ligado, CADA mudanca de coluna
            //(titulo, posicao, formato, largura minima, visivel) remedia TODAS as colunas em TODAS as linhas; a grade
            //"Por ordem" da Injecao levava 14 s montando na thread da tela (app congelado). Agora o ajuste fica
            //desligado durante a montagem e roda UMA vez no fim.
            DataGridViewAutoSizeColumnsMode vMODO = g.AutoSizeColumnsMode;
            DataGridViewColumnHeadersHeightSizeMode vMODO_TIT = g.ColumnHeadersHeightSizeMode;
            g.SuspendLayout();
            try
            {
                g.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.None;
                g.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.DisableResizing;
                MontaColunas(g, dt, colunas);
            }
            finally
            {
                g.AutoSizeColumnsMode = vMODO;            //um unico ajuste de largura
                g.ColumnHeadersHeightSizeMode = vMODO_TIT;
                g.ResumeLayout();
            }
        }

        private static void MontaColunas(DataGridView g, DataTable dt, string[] colunas)
        {
            g.DataSource = null;
            g.Columns.Clear();
            if (dt == null)
            {
                return;
            }
            g.AutoGenerateColumns = true;
            g.DataSource = dt;

            Dictionary<string, string[]> vDEF = new Dictionary<string, string[]>();
            for (int i = 0; i < colunas.Length; i++)
            {
                string[] p = colunas[i].Split('|');
                vDEF[p[0]] = new[] { p[1], p[2], i.ToString() };
            }

            foreach (DataGridViewColumn c in g.Columns)
            {
                string[] d;
                if (!vDEF.TryGetValue(c.DataPropertyName, out d))
                {
                    c.Visible = false;
                    continue;
                }
                c.HeaderText = d[0];
                if (d[1].Length == 0)
                {
                    c.MinimumWidth = c.DataPropertyName == "DESCRICAO" ? 160 : 70;   //texto: nunca cortado
                }
                c.DisplayIndex = Math.Min(int.Parse(d[2]), g.Columns.Count - 1);
                if (d[1] == "d")
                {
                    c.DefaultCellStyle.Format = "dd/MM/yyyy";
                }
                else if (d[1].Length > 0)
                {
                    c.DefaultCellStyle.Format = d[1];
                    c.DefaultCellStyle.FormatProvider = PT_BR;
                }
                //[2026-12-01 - RONALDO FAJAN] tudo centralizado (pedido do usuario): celulas e titulo
                c.DefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleCenter;
                c.HeaderCell.Style.Alignment = DataGridViewContentAlignment.MiddleCenter;
                c.SortMode = DataGridViewColumnSortMode.Automatic;
            }
        }

        private static Font vFONTE_NEGRITO;

        private static void GradeSetor_CellFormatting(object sender, DataGridViewCellFormattingEventArgs e)
        {
            DataGridView g = (DataGridView)sender;
            if (e.RowIndex < 0 || e.ColumnIndex < 0)
            {
                return;
            }
            string vCOL = g.Columns[e.ColumnIndex].DataPropertyName;

            //[2026-12-01 - RONALDO FAJAN] Por ordem: ordem atrasada (Data PCP anterior a hoje, com saldo) = linha vermelha
            if ("ORDENS".Equals(g.Tag) && g.Columns.Contains("STATUS"))
            {
                DataRowView vLINHA = g.Rows[e.RowIndex].DataBoundItem as DataRowView;
                if (vLINHA != null && (Convert.ToString(vLINHA["STATUS"]) == "ATRASADA" || Convert.ToString(vLINHA["STATUS"]).StartsWith("PARADO")))
                {
                    e.CellStyle.ForeColor = COR_STATUS_RUIM;
                    e.CellStyle.BackColor = Color.FromArgb(253, 232, 232);
                    e.CellStyle.SelectionForeColor = Color.White;
                    e.CellStyle.SelectionBackColor = Color.FromArgb(190, 40, 40);
                }
            }
            if ("PEDIDOS".Equals(g.Tag) && g.Columns.Contains("STATUS"))
            {
                DataRowView vLINHA = g.Rows[e.RowIndex].DataBoundItem as DataRowView;
                if (vLINHA != null && Convert.ToString(vLINHA["STATUS"]).StartsWith("PARADO"))
                {
                    e.CellStyle.ForeColor = COR_STATUS_RUIM;
                    e.CellStyle.BackColor = Color.FromArgb(253, 232, 232);
                    e.CellStyle.SelectionForeColor = Color.White;
                    e.CellStyle.SelectionBackColor = Color.FromArgb(190, 40, 40);
                }
            }

            if (vCOL == "STATUS" || vCOL == "STATUS_ENTREGA")
            {
                string vTXT = Convert.ToString(e.Value);
                e.CellStyle.ForeColor = CorStatus(vTXT);
                //[2026-12-02] fonte em negrito reaproveitada (antes: uma Font nova por celula formatada - lento e
                //vazava objeto GDI, e o ajuste de largura formata todas as celulas)
                if (vFONTE_NEGRITO == null || vFONTE_NEGRITO.Size != g.Font.Size || vFONTE_NEGRITO.Name != g.Font.Name)
                {
                    vFONTE_NEGRITO = new Font(g.Font, FontStyle.Bold);
                }
                e.CellStyle.Font = vFONTE_NEGRITO;
                e.Value = TextoStatus(vTXT);
                e.FormattingApplied = true;
            }
        }

        /// <summary>Texto da situacao com acentos (o banco devolve sem acento).</summary>
        private static string TextoStatus(string s)
        {
            if (string.IsNullOrEmpty(s)) return "";
            return s.Replace("NAO ", "NÃO ").Replace("PROGRAMACAO", "PROGRAMAÇÃO").Replace("CONCLUIDO", "CONCLUÍDO")
                    .Replace("CONCLUIDA", "CONCLUÍDA").Replace("PERIODO", "PERÍODO").Replace("MEDIA", "MÉDIA")
                    .Replace("MAQUINA", "MÁQUINA").Replace("PRODUCAO", "PRODUÇÃO");
        }

        private static Color CorStatus(string s)
        {
            s = (s ?? "").ToUpperInvariant();
            if (s.StartsWith("NAO") || s.StartsWith("ABAIXO") || s.StartsWith("ATRASADA") || s.StartsWith("VAI ATRASAR")
                || s.StartsWith("RISCO") || s.StartsWith("ACIMA") || s.StartsWith("VENCIDO") || s.StartsWith("PARADO"))
            {
                return COR_STATUS_RUIM;
            }
            if (s.StartsWith("SEM") || s.StartsWith("EM PRODU") || s.StartsWith("EXCEDENTE"))
            {
                return Color.DimGray;
            }
            if (s.StartsWith("PESADA COM ATRASO") || s.StartsWith("FATURADO PARCIAL") || s.StartsWith("PESAGEM PARCIAL")
                || s.StartsWith("AGUARDANDO"))
            {
                return COR_STATUS_ALER;
            }
            if (s.Length > 0)
            {
                return COR_STATUS_OK;
            }
            return Color.Black;
        }

        /// <summary>
        /// O web service pode devolver tudo como texto: converte as colunas numericas para decimal e as
        /// de data para DateTime (ordenacao e formato corretos na grade).
        /// </summary>
        private static DataTable Tipada(DataTable src)
        {
            if (src == null)
            {
                return null;
            }

            DataTable dst = new DataTable();
            Type[] vTIPO = new Type[src.Columns.Count];

            for (int i = 0; i < src.Columns.Count; i++)
            {
                string vNOME = src.Columns[i].ColumnName;
                bool vDATA = vNOME == "DIA" || vNOME.StartsWith("DT_") || vNOME.StartsWith("PREV_") || vNOME.StartsWith("FIM_");
                bool vTEXTO = vNOME == "MAQ" || vNOME == "ORD" || vNOME == "PED";   //codigos: sem separador de milhar
                Type t = typeof(string);

                if (!vTEXTO)
                {
                    bool vTODOS = true, vALGUM = false;
                    foreach (DataRow r in src.Rows)
                    {
                        object v = r[i];
                        if (v == null || v == DBNull.Value || Convert.ToString(v).Trim().Length == 0) continue;
                        vALGUM = true;
                        if (vDATA ? !ParseData(v).HasValue : !ParseDec(v).HasValue) { vTODOS = false; break; }
                    }
                    if (vTODOS && (vALGUM || src.Rows.Count == 0))
                    {
                        t = vDATA ? typeof(DateTime) : typeof(decimal);
                    }
                }
                vTIPO[i] = t;
                dst.Columns.Add(vNOME, t);
            }

            foreach (DataRow r in src.Rows)
            {
                DataRow n = dst.NewRow();
                for (int i = 0; i < src.Columns.Count; i++)
                {
                    object v = r[i];
                    if (v == null || v == DBNull.Value || Convert.ToString(v).Trim().Length == 0)
                    {
                        n[i] = DBNull.Value;
                    }
                    else if (vTIPO[i] == typeof(DateTime))
                    {
                        n[i] = ParseData(v).Value;
                    }
                    else if (vTIPO[i] == typeof(decimal))
                    {
                        n[i] = ParseDec(v).Value;
                    }
                    else
                    {
                        n[i] = Convert.ToString(v);
                    }
                }
                dst.Rows.Add(n);
            }
            return dst;
        }

        private static decimal? ParseDec(object v)
        {
            if (v is decimal) return (decimal)v;
            if (v is double || v is float || v is int || v is long || v is short) return Convert.ToDecimal(v);
            string s = Convert.ToString(v).Trim();
            decimal d;
            //"1234,5" (pt-BR) x "1234.5" (invariante): decide pelo separador presente
            bool vVIRG = s.Contains(","), vPONTO = s.Contains(".");
            if (vVIRG && !vPONTO)
            {
                return decimal.TryParse(s, NumberStyles.Number, PT_BR, out d) ? d : (decimal?)null;
            }
            if (vPONTO && !vVIRG)
            {
                return decimal.TryParse(s, NumberStyles.Number, CultureInfo.InvariantCulture, out d) ? d : (decimal?)null;
            }
            if (decimal.TryParse(s, NumberStyles.Number, PT_BR, out d)) return d;
            return decimal.TryParse(s, NumberStyles.Number, CultureInfo.InvariantCulture, out d) ? d : (decimal?)null;
        }

        private static DateTime? ParseData(object v)
        {
            if (v is DateTime) return (DateTime)v;
            DateTime d;
            string s = Convert.ToString(v).Trim();
            if (DateTime.TryParse(s, PT_BR, DateTimeStyles.None, out d)) return d;
            if (DateTime.TryParse(s, CultureInfo.InvariantCulture, DateTimeStyles.None, out d)) return d;
            return null;
        }

        //------------------------------------------------------------------------------------------ valores

        private static decimal Dec(DataRow r, string campo)
        {
            if (!r.Table.Columns.Contains(campo) || r[campo] == DBNull.Value) return 0;
            decimal? d = ParseDec(r[campo]);
            return d ?? 0;
        }

        private static string Txt(DataRow r, string campo)
        {
            if (!r.Table.Columns.Contains(campo) || r[campo] == DBNull.Value) return "";
            return Convert.ToString(r[campo]);
        }

        private static string Num(DataRow r, string campo)
        {
            if (!r.Table.Columns.Contains(campo) || r[campo] == DBNull.Value) return "-";
            return Math.Round(Dec(r, campo), 0, MidpointRounding.AwayFromZero).ToString("N0", PT_BR);
        }

        private static string Dia1(DataRow r, string campo)
        {
            if (!r.Table.Columns.Contains(campo) || r[campo] == DBNull.Value) return "-";
            return Dec(r, campo).ToString("N1", PT_BR);
        }

        private static string Dta(DataRow r, string campo)
        {
            if (!r.Table.Columns.Contains(campo) || r[campo] == DBNull.Value) return "-";
            DateTime? d = r[campo] is DateTime ? (DateTime?)r[campo] : ParseData(r[campo]);
            return d.HasValue ? d.Value.ToString("dd/MM", PT_BR) : "-";
        }

        private static string Pct(DataRow r, string campo)
        {
            if (!r.Table.Columns.Contains(campo) || r[campo] == DBNull.Value) return "-";
            return Dec(r, campo).ToString("N1", PT_BR) + "%";
        }

        private static DateTime rdDia(DataRow r)
        {
            DateTime? d = r.Table.Columns.Contains("DIA") && r["DIA"] != DBNull.Value ? ParseData(r["DIA"]) : null;
            return d ?? DateTime.MinValue;
        }

        /// <summary>Saldo + atraso em dias de producao media (30 dias).</summary>
        private static string DiasFila(DataRow r)
        {
            decimal vMEDIA = Dec(r, "MEDIA_30D_CIC");
            if (vMEDIA <= 0) return "-";
            return ((Dec(r, "SALDO_CIC") + Dec(r, "ATRASO_CIC")) / vMEDIA).ToString("N1", PT_BR);
        }

        private static string Data(DataRow r, string campo)
        {
            if (!r.Table.Columns.Contains(campo) || r[campo] == DBNull.Value) return "-";
            DateTime? d = ParseData(r[campo]);
            return d.HasValue ? d.Value.ToString("dd/MM") : Txt(r, campo);
        }
    }
}
