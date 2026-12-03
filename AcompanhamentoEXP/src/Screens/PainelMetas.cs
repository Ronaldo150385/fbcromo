using System;
using System.Collections.Generic;
using System.Data;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Globalization;
using System.Runtime.InteropServices;
using System.Threading.Tasks;
using System.Windows.Forms;
using Apontamento.src.Model;

namespace Apontamento
{
    /// <summary>
    /// [2026-12-02 - RONALDO FAJAN] v1.2.0 - Metas de Produção (substitui a aba Estatísticas).
    /// Relógios de meta diária em CICLOS por setor (Injeção, Montagem, Metalização, Desgalho), análise crua
    /// (decisão do usuário): ciclos realizados no dia (data do apontamento) contra a meta do dia, sem horário e
    /// indiferente de programado/atrasado. Injeção = apontamento nas injetoras (op. 102) em ciclos, com a participação
    /// de cada injetora. Meta cadastrada no Mega: Manufatura > Customizações > Fila da Montagem > Metas de produção
    /// (MEGA.CCS_TB_META_PRODUCAO). Dados: MEGA.CCS_PCK_META_PRODUCAO. Usado na aba e no modo TV (tela cheia).
    /// Atualiza sozinho a cada 60 s enquanto está visível, em segundo plano (não trava a janela).
    /// </summary>
    public class PainelMetas : UserControl
    {
        internal static readonly Color COR_FUNDO = Color.FromArgb(16, 22, 32);
        internal static readonly Color COR_CARTAO = Color.FromArgb(27, 36, 50);
        internal static readonly Color COR_BORDA = Color.FromArgb(48, 62, 82);
        internal static readonly Color COR_TEXTO = Color.FromArgb(236, 240, 245);
        internal static readonly Color COR_TEXTO2 = Color.FromArgb(150, 165, 185);
        internal static readonly Color COR_OK = Color.FromArgb(46, 204, 113);
        internal static readonly Color COR_ALERTA = Color.FromArgb(241, 175, 50);
        internal static readonly Color COR_RUIM = Color.FromArgb(231, 76, 60);
        internal static readonly Color COR_ANDAMENTO = Color.FromArgb(66, 165, 245);
        internal static readonly CultureInfo BR = new CultureInfo("pt-BR");

        private readonly bool vMODO_TV;
        private readonly Timer tmrAtualiza = new Timer();
        private readonly Label lblTitulo = new Label();
        private readonly Label lblAtualizado = new Label();
        private readonly DateTimePicker dtpDia = new DateTimePicker();
        private readonly Button btnAtualizar = new Button();
        private readonly Button btnTV = new Button();
        private Button btnAjuda;   //[2026-12-02] "?" como usar esta tela
        private readonly TableLayoutPanel tlRelogios = new TableLayoutPanel();
        private readonly TableLayoutPanel tlBaixo = new TableLayoutPanel();
        private readonly Panel pnTopo = new Panel();
        private readonly Label lblRodape = new Label();
        private readonly InjetorasView vInjetoras = new InjetorasView();
        private readonly CalendarioView vCalendario = new CalendarioView();
        private readonly Dictionary<string, GaugeMeta> vRELOGIOS = new Dictionary<string, GaugeMeta>();
        private bool vCARREGANDO;
        private bool vCARREGADA;
        private bool vSEGUE_HOJE = true;   //a tela mostrava "hoje" na ultima carga

        //[2026-12-02 - RONALDO FAJAN] PROD = Montagem, Metalizacao e Desgalho (aba Metas de Producao);
        //INJ = Injecao FB e Injecao MB (tela "Metas da Injecao", pelo menu) - pedido do usuario
        private readonly string vGRUPO;
        //[2026-12-02] Metas da Injecao: um relogio por injetora (MAQ -> relogio), em grade embaixo
        private readonly TableLayoutPanel tlInjetoras = new TableLayoutPanel();
        private readonly Dictionary<string, GaugeMeta> vRELOGIOS_INJ = new Dictionary<string, GaugeMeta>();
        private readonly List<string> vSETORES_GRUPO;

        public PainelMetas(bool modoTV, string grupo = "PROD")
        {
            vMODO_TV = modoTV;
            vGRUPO = grupo == "INJ" ? "INJ" : "PROD";
            vSETORES_GRUPO = vGRUPO == "INJ" ? new List<string> { "IFB", "IMB" } : new List<string> { "MON", "MET", "DES" };
            DoubleBuffered = true;
            BackColor = COR_FUNDO;
            ForeColor = COR_TEXTO;
            Dock = DockStyle.Fill;
            Padding = new Padding(10);

            //--- topo: titulo, dia, atualizar, tela cheia
            pnTopo.Dock = DockStyle.Top;
            pnTopo.Height = 52;
            pnTopo.BackColor = COR_FUNDO;

            lblTitulo.Text = vGRUPO == "INJ" ? "METAS DA INJEÇÃO" : "METAS DE PRODUÇÃO";
            lblTitulo.ForeColor = COR_TEXTO;
            lblTitulo.AutoSize = true;
            lblTitulo.Location = new Point(4, 6);

            dtpDia.Format = DateTimePickerFormat.Short;
            dtpDia.Width = 120;
            dtpDia.Value = DateTime.Today;
            dtpDia.ValueChanged += (s, e) => Carrega();

            btnAtualizar.Text = "Atualizar";
            btnAtualizar.Width = 110;
            btnAtualizar.Height = 30;
            btnAtualizar.FlatStyle = FlatStyle.Flat;
            btnAtualizar.ForeColor = COR_TEXTO;
            btnAtualizar.BackColor = COR_CARTAO;
            btnAtualizar.Click += (s, e) => Carrega();

            btnTV.Text = vMODO_TV ? "Sair da tela cheia (Esc)" : "Tela cheia (TV)";
            btnTV.Width = vMODO_TV ? 190 : 140;
            btnTV.Height = 30;
            btnTV.FlatStyle = FlatStyle.Flat;
            btnTV.ForeColor = COR_TEXTO;
            btnTV.BackColor = COR_CARTAO;
            btnTV.Click += (s, e) =>
            {
                if (vMODO_TV)
                {
                    FindForm()?.Close();
                }
                else
                {
                    AbreTV();
                }
            };

            lblAtualizado.AutoSize = true;
            lblAtualizado.ForeColor = COR_TEXTO2;

            pnTopo.Controls.Add(lblTitulo);
            pnTopo.Controls.Add(dtpDia);
            pnTopo.Controls.Add(btnAtualizar);
            pnTopo.Controls.Add(btnTV);
            pnTopo.Controls.Add(lblAtualizado);
            //[2026-12-02 - RONALDO FAJAN] ajuda "?" (pedido do usuario: em todas as telas)
            btnAjuda = Apontamento.src.Model.Ajuda.Botao("Como ler esta tela",
                (s, e) => Apontamento.src.Model.Ajuda.Abre(FindForm(), vGRUPO == "INJ" ? "METAS_INJ" : "METAS_MMD"));
            pnTopo.Controls.Add(btnAjuda);
            pnTopo.Resize += (s, e) => PosicionaTopo();
            dtpDia.Visible = !vMODO_TV;
            btnAtualizar.Visible = !vMODO_TV;

            //--- relogios: uma coluna por setor (criadas na primeira carga, na ordem do cadastro)
            tlRelogios.Dock = DockStyle.Top;
            tlRelogios.BackColor = COR_FUNDO;
            tlRelogios.RowCount = 1;
            tlRelogios.ColumnCount = 1;
            tlRelogios.Padding = new Padding(0, 4, 0, 4);

            //--- baixo: injetoras (45%) | calendario do mes (55%)
            tlBaixo.Dock = DockStyle.Fill;
            tlBaixo.BackColor = COR_FUNDO;
            tlBaixo.ColumnCount = vGRUPO == "INJ" ? 2 : 1;
            tlBaixo.RowCount = 1;
            if (vGRUPO == "INJ")
            {
                tlBaixo.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 45));
                tlBaixo.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 55));
            }
            else
            {
                tlBaixo.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
            }
            tlBaixo.RowStyles.Add(new RowStyle(SizeType.Percent, 100));
            vInjetoras.Dock = DockStyle.Fill;
            vInjetoras.Margin = new Padding(4);
            vCalendario.Dock = DockStyle.Fill;
            vCalendario.Margin = new Padding(4);
            //clique no dia do calendario abre aquele dia nos relogios (na aba; na TV fica sempre hoje)
            vCalendario.DiaClicado += d =>
            {
                if (!vMODO_TV)
                {
                    dtpDia.Value = d;
                }
            };
            if (vGRUPO == "INJ")
            {
                tlInjetoras.Dock = DockStyle.Fill;
                tlInjetoras.BackColor = COR_FUNDO;
                tlInjetoras.Margin = new Padding(0);
                tlBaixo.Controls.Add(tlInjetoras, 0, 0);
                tlBaixo.SetColumnSpan(tlInjetoras, 2);
            }
            else
            {
                tlBaixo.Controls.Add(vCalendario, 0, 0);
            }

            lblRodape.Dock = DockStyle.Bottom;
            lblRodape.Height = 22;
            lblRodape.ForeColor = COR_TEXTO2;
            lblRodape.TextAlign = ContentAlignment.MiddleLeft;
            lblRodape.AutoEllipsis = true;
            lblRodape.Text = vGRUPO == "INJ"
                ? "Injetadas = ciclos apontados na injetora (op. 102) no dia, contra a meta da injetora no dia (programação do PCP até a capacidade; o excedente vai para o dia seguinte). " +
                  "Injeção MB = injetoras 201 e 202; FB = as demais. Meta no Mega: Fila da Montagem › Metas da Injeção (por injetora)."
                : "Satélites realizados no dia (data do apontamento) contra a meta do dia: Montagem (op. 103), Metalização (op. 107; também em ciclos = satélites ÷ 6, para cima) e Desgalho (op. 105). " +
                  "Meta diária no Mega: Manufatura › Customizações › Fila da Montagem › Metas - calendário diário. A Injeção fica no menu Metas da Injeção.";

            Controls.Add(tlBaixo);
            Controls.Add(lblRodape);
            Controls.Add(tlRelogios);
            Controls.Add(pnTopo);

            Resize += (s, e) => AjustaTamanhos();

            tmrAtualiza.Interval = 60000;
            tmrAtualiza.Tick += (s, e) =>
            {
                //virou o dia (TV ligada a noite toda, ou a aba estava em "hoje"): passa para o dia novo
                if ((vMODO_TV || vSEGUE_HOJE) && dtpDia.Value.Date != DateTime.Today)
                {
                    dtpDia.Value = DateTime.Today;   //ValueChanged recarrega
                    return;
                }
                //so o dia de hoje muda; dia passado nao precisa recarregar
                if (Visible && dtpDia.Value.Date == DateTime.Today)
                {
                    Carrega();
                }
            };
            tmrAtualiza.Start();

            VisibleChanged += (s, e) =>
            {
                if (Visible && !vCARREGADA)
                {
                    Carrega();
                }
            };

            AjustaTamanhos();
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                tmrAtualiza.Stop();
                tmrAtualiza.Dispose();
            }
            base.Dispose(disposing);
        }

        private void AbreTV()
        {
            frmMetasTV tv = new frmMetasTV(vGRUPO);
            tv.Show(FindForm());
        }

        private void PosicionaTopo()
        {
            int x = lblTitulo.Right + 24;
            int y = (pnTopo.Height - btnAtualizar.Height) / 2;
            if (dtpDia.Visible)
            {
                dtpDia.Location = new Point(x, y + 4);
                x = dtpDia.Right + 10;
            }
            if (btnAtualizar.Visible)
            {
                btnAtualizar.Location = new Point(x, y);
                x = btnAtualizar.Right + 10;
            }
            btnTV.Location = new Point(pnTopo.Width - btnTV.Width - 4, y);
            if (btnAjuda != null) btnAjuda.Location = new Point(btnTV.Left - btnAjuda.Width - 10, (pnTopo.Height - btnAjuda.Height) / 2);
            lblAtualizado.Location = new Point(x + 6, (pnTopo.Height - lblAtualizado.Height) / 2);
        }

        private void AjustaTamanhos()
        {
            //tudo proporcional a altura: a mesma tela serve no monitor e na TV
            int h = Math.Max(ClientSize.Height, 400);
            float fTitulo = Math.Max(14f, h * 0.028f);
            lblTitulo.Font = new Font("Segoe UI", fTitulo, FontStyle.Bold);
            lblAtualizado.Font = new Font("Segoe UI", Math.Max(9f, h * 0.014f));
            lblRodape.Font = new Font("Segoe UI", Math.Max(8f, h * 0.0105f));
            lblRodape.Height = lblRodape.Font.Height + 6;
            pnTopo.Height = (int)(fTitulo * 2.4f);
            tlRelogios.Height = (int)(h * (vGRUPO == "INJ" ? 0.36f : 0.46f));   //[2026-12-02] injecao: gerais menores
            PosicionaTopo();
        }

        /// <summary>Carga em segundo plano: as 3 consultas em paralelo; a janela continua respondendo.</summary>
        public async void Carrega()
        {
            if (vCARREGANDO)
            {
                return;
            }
            vCARREGANDO = true;
            string vDIA = dtpDia.Value.ToString("dd/MM/yyyy");
            try
            {
                btnAtualizar.Enabled = false;
                lblAtualizado.ForeColor = COR_TEXTO2;
                lblAtualizado.Text = "Carregando...";
                Controller ct = new Controller();
                Task<DataTable> tMetas = Task.Run(() => ct.GetMetas("P_GET_METAS", vDIA));
                Task<DataTable> tInj = vGRUPO == "INJ" ? Task.Run(() => ct.GetMetas("P_GET_INJETORAS", vDIA)) : Task.FromResult<DataTable>(null);
                Task<DataTable> tCal = Task.Run(() => ct.GetMetas("P_GET_CALENDARIO", vDIA));
                await Task.WhenAll(tMetas, tInj, tCal);
                if (IsDisposed)
                {
                    return;
                }
                DateTime vDATA = DateTime.ParseExact(vDIA, "dd/MM/yyyy", CultureInfo.InvariantCulture);
                bool vENCERRADO = vDATA < DateTime.Today;
                bool vFUTURO = vDATA > DateTime.Today;
                vSEGUE_HOJE = vDATA == DateTime.Today;
                DataTable vMETAS = Filtra(tMetas.Result);
                MontaRelogios(vMETAS, vENCERRADO);
                if (vGRUPO == "INJ")
                {
                    MontaInjetoras(tInj.Result, vENCERRADO);
                }
                vCalendario.Define(tCal.Result, vMETAS, vDATA);
                vCARREGADA = true;
                //observacao do dia (lancada no calendario do Mega)
                string vOBS = "";
                if (vMETAS.Rows.Count > 0 && vMETAS.Columns.Contains("OBS_DIA"))
                {
                    vOBS = Convert.ToString(vMETAS.Rows[0]["OBS_DIA"]).Trim();
                }
                lblAtualizado.Text = (vENCERRADO ? "Dia " + vDIA + " (encerrado)" : vFUTURO ? "Dia " + vDIA + " (programado)" : "Hoje, " + vDIA) +
                                     (vOBS.Length > 0 ? "  ·  " + vOBS : "") +
                                     "  ·  atualizado às " + DateTime.Now.ToString("HH:mm:ss") +
                                     (vENCERRADO || vFUTURO ? "" : "  ·  atualiza sozinho a cada minuto");
            }
            catch (Exception ex)
            {
                if (!IsDisposed)
                {
                    Exception vERRO = ex is AggregateException && ex.InnerException != null ? ex.InnerException : ex;
                    lblAtualizado.ForeColor = COR_RUIM;
                    lblAtualizado.Text = "Erro ao atualizar (" + DateTime.Now.ToString("HH:mm:ss") + "): " + vERRO.Message;
                }
            }
            finally
            {
                vCARREGANDO = false;
                if (!IsDisposed)
                {
                    btnAtualizar.Enabled = true;
                    PosicionaTopo();
                }
            }
        }

        //[2026-12-02] so os setores do grupo da tela (PROD: MON/MET/DES; INJ: IFB/IMB), na ordem do grupo
        /// <summary>
        /// [2026-12-02 - RONALDO FAJAN] Um relogio por injetora (pedido do usuario): meta do dia da injetora (programacao do
        /// PCP ate a capacidade) x injetadas apontadas. Primeiro as da Injecao FB, depois as da MB; grade de 1 a 3 linhas.
        /// </summary>
        private void MontaInjetoras(DataTable dt, bool encerrado)
        {
            List<DataRow> vLIN = new List<DataRow>();
            if (dt != null)
            {
                foreach (string gr in new[] { "IFB", "IMB" })
                {
                    //posicao fixa na TV: pela ordem da injetora (01, 02, ... 101, 102), nao pela participacao
                    List<DataRow> vGR = new List<DataRow>();
                    foreach (DataRow r in dt.Rows)
                    {
                        if (Convert.ToString(r["SETOR"]) == gr) vGR.Add(r);
                    }
                    vGR.Sort((a, b) => NumNome(a).CompareTo(NumNome(b)));
                    vLIN.AddRange(vGR);
                }
            }
            bool vMUDOU = vLIN.Count != vRELOGIOS_INJ.Count;
            foreach (DataRow r in vLIN)
            {
                if (!vRELOGIOS_INJ.ContainsKey(Convert.ToString(r["MAQ"]))) vMUDOU = true;
            }
            if (vMUDOU)
            {
                tlInjetoras.SuspendLayout();
                tlInjetoras.Controls.Clear();
                foreach (GaugeMeta g in vRELOGIOS_INJ.Values) g.Dispose();
                vRELOGIOS_INJ.Clear();
                int n = Math.Max(vLIN.Count, 1);
                int linhas = n <= 8 ? 1 : n <= 16 ? 2 : 3;
                int colunas = (n + linhas - 1) / linhas;
                tlInjetoras.ColumnStyles.Clear();
                tlInjetoras.RowStyles.Clear();
                tlInjetoras.ColumnCount = colunas;
                tlInjetoras.RowCount = linhas;
                for (int c = 0; c < colunas; c++) tlInjetoras.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100f / colunas));
                for (int l = 0; l < linhas; l++) tlInjetoras.RowStyles.Add(new RowStyle(SizeType.Percent, 100f / linhas));
                for (int i = 0; i < vLIN.Count; i++)
                {
                    GaugeMeta g = new GaugeMeta { Dock = DockStyle.Fill, Margin = new Padding(3), Unidade = "Injetadas" };
                    vRELOGIOS_INJ[Convert.ToString(vLIN[i]["MAQ"])] = g;
                    tlInjetoras.Controls.Add(g, i % colunas, i / colunas);
                }
                tlInjetoras.ResumeLayout();
            }
            foreach (DataRow r in vLIN)
            {
                GaugeMeta g = vRELOGIOS_INJ[Convert.ToString(r["MAQ"])];
                decimal real = Num(r["CICLOS"]) ?? 0;
                decimal? meta = r.Table.Columns.Contains("META") ? Num(r["META"]) : null;
                g.Titulo = Convert.ToString(r["NOME"]).ToUpper(BR).Replace("INJETORA", "INJ.") + (Convert.ToString(r["SETOR"]) == "IMB" ? "  ·  MB" : "  ·  FB");
                g.Meta = meta > 0 ? meta : null;
                g.Realizado = real;
                g.Perc = g.Meta.HasValue ? Math.Round(real / g.Meta.Value * 100, 1) : (decimal?)null;
                g.Falta = g.Meta.HasValue ? Math.Max(g.Meta.Value - real, 0) : (decimal?)null;
                g.Excedente = g.Meta.HasValue ? Math.Max(real - g.Meta.Value, 0) : (decimal?)null;
                g.Ultimo = "";
                g.Encerrado = encerrado;
                g.Invalidate();
            }
        }

        private static long NumNome(DataRow r)
        {
            string s = System.Text.RegularExpressions.Regex.Match(Convert.ToString(r["NOME"]), @"\d+").Value;
            long n;
            return long.TryParse(s, out n) ? n : long.MaxValue;
        }

        private DataTable Filtra(DataTable dt)
        {
            DataTable r = dt.Clone();
            foreach (string s in vSETORES_GRUPO)
            {
                foreach (DataRow l in dt.Rows)
                {
                    if (Convert.ToString(l["SETOR"]) == s)
                    {
                        r.ImportRow(l);
                    }
                }
            }
            return r;
        }

        private static decimal? MetaDe(DataTable dt, string setor)
        {
            foreach (DataRow r in dt.Rows)
            {
                if (Convert.ToString(r["SETOR"]) == setor)
                {
                    return Num(r["META"]);
                }
            }
            return null;
        }

        internal static decimal? Num(object o)
        {
            if (o == null || o == DBNull.Value)
            {
                return null;
            }
            decimal v;
            if (o is decimal)
            {
                return (decimal)o;
            }
            string s = Convert.ToString(o, CultureInfo.InvariantCulture);
            if (decimal.TryParse(s, NumberStyles.Any, CultureInfo.InvariantCulture, out v))
            {
                return v;
            }
            if (decimal.TryParse(Convert.ToString(o), NumberStyles.Any, BR, out v))
            {
                return v;
            }
            return null;
        }

        internal static string Fmt(decimal? v, int casas = 0)
        {
            return v.HasValue ? v.Value.ToString(casas == 0 ? "N0" : "N" + casas, BR) : "-";
        }

        private void MontaRelogios(DataTable dt, bool encerrado)
        {
            List<string> vSETORES = new List<string>();
            foreach (DataRow r in dt.Rows)
            {
                vSETORES.Add(Convert.ToString(r["SETOR"]));
            }
            //recria as colunas so quando a lista de setores ativos muda
            bool vMUDOU = vSETORES.Count != vRELOGIOS.Count;
            foreach (string s in vSETORES)
            {
                if (!vRELOGIOS.ContainsKey(s))
                {
                    vMUDOU = true;
                }
            }
            if (vMUDOU)
            {
                tlRelogios.SuspendLayout();
                tlRelogios.Controls.Clear();
                foreach (GaugeMeta g in vRELOGIOS.Values)
                {
                    g.Dispose();
                }
                vRELOGIOS.Clear();
                tlRelogios.ColumnStyles.Clear();
                bool vINJ = vGRUPO == "INJ";
                tlRelogios.ColumnCount = Math.Max(1, vSETORES.Count) + (vINJ ? 1 : 0);
                for (int i = 0; i < vSETORES.Count; i++)
                {
                    tlRelogios.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, (vINJ ? 50f : 100f) / vSETORES.Count));
                    GaugeMeta g = new GaugeMeta { Dock = DockStyle.Fill, Margin = new Padding(4), Unidade = vINJ ? "Injetadas" : "Satélites" };   //[2026-12-02] Meta MMD em satelites (usuario)
                    vRELOGIOS[vSETORES[i]] = g;
                    tlRelogios.Controls.Add(g, i, 0);
                }
                if (vINJ)
                {
                    tlRelogios.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 50f));
                    tlRelogios.Controls.Add(vCalendario, vSETORES.Count, 0);
                }
                tlRelogios.ResumeLayout();
            }
            foreach (DataRow r in dt.Rows)
            {
                GaugeMeta g = vRELOGIOS[Convert.ToString(r["SETOR"])];
                g.Titulo = Convert.ToString(r["NOME"]).ToUpper(BR);
                g.Meta = Num(r["META"]);
                g.Realizado = Num(r["REALIZADO"]) ?? 0;
                g.Perc = Num(r["PERC"]);
                g.Falta = Num(r["FALTA"]);
                g.Excedente = Num(r["EXCEDENTE"]);
                g.Ultimo = Convert.ToString(r["ULTIMO_APONTAMENTO"]);
                g.Encerrado = encerrado;
                //[2026-12-02 - RONALDO FAJAN] Metalizacao: contador tambem em CICLO (conceito antigo: satelites / 6, para cima)
                g.DivisorCiclo = Convert.ToString(r["SETOR"]) == "MET" ? 6 : 0;
                g.Invalidate();
            }
        }

        //------------------------------------------------------------------ desenho comum

        internal static GraphicsPath Arredondado(RectangleF r, float raio)
        {
            GraphicsPath p = new GraphicsPath();
            float d = Math.Min(raio * 2, Math.Min(r.Width, r.Height));
            if (d <= 1)
            {
                p.AddRectangle(r);
                return p;
            }
            p.AddArc(r.X, r.Y, d, d, 180, 90);
            p.AddArc(r.Right - d, r.Y, d, d, 270, 90);
            p.AddArc(r.Right - d, r.Bottom - d, d, d, 0, 90);
            p.AddArc(r.X, r.Bottom - d, d, d, 90, 90);
            p.CloseFigure();
            return p;
        }

        internal static void Cartao(Graphics g, Rectangle r)
        {
            g.SmoothingMode = SmoothingMode.AntiAlias;
            using (GraphicsPath p = Arredondado(new RectangleF(r.X + 0.5f, r.Y + 0.5f, r.Width - 1, r.Height - 1), 10))
            using (SolidBrush b = new SolidBrush(COR_CARTAO))
            using (Pen pen = new Pen(COR_BORDA))
            {
                g.FillPath(b, p);
                g.DrawPath(pen, p);
            }
        }

        internal static void Texto(Graphics g, string t, Font f, Color c, RectangleF r, StringAlignment h, StringAlignment v = StringAlignment.Center)
        {
            using (SolidBrush b = new SolidBrush(c))
            using (StringFormat sf = new StringFormat { Alignment = h, LineAlignment = v, Trimming = StringTrimming.EllipsisCharacter, FormatFlags = StringFormatFlags.NoWrap })
            {
                g.DrawString(t, f, b, r, sf);
            }
        }

        /// <summary>Cor do % da meta: dia em andamento = azul ate bater; dia encerrado = verde/amarelo/vermelho.</summary>
        internal static Color CorPerc(decimal? perc, bool encerrado)
        {
            if (!perc.HasValue)
            {
                return COR_TEXTO2;
            }
            if (perc.Value >= 100)
            {
                return COR_OK;
            }
            if (!encerrado)
            {
                return COR_ANDAMENTO;
            }
            return perc.Value >= 80 ? COR_ALERTA : COR_RUIM;
        }
    }

    /// <summary>[2026-12-02 - RONALDO FAJAN] Relógio (velocímetro) de um setor: 0 a 120% da meta, marca da meta em 100%.</summary>
    internal class GaugeMeta : Control
    {
        public string Titulo = "";
        public decimal? Meta;
        public decimal Realizado;
        public decimal? Perc;
        public decimal? Falta;
        public decimal? Excedente;
        public string Ultimo = "";
        public string Unidade = "ciclos";   //[2026-12-02] Metas da Injecao: "Injetadas" (pedido do usuario)
        public bool Encerrado;
        //[2026-12-02 - RONALDO FAJAN] > 0 = mostra ao lado o contador em ciclos (satelites / divisor, arredondado para cima).
        //Metalizacao: 6 satelites = 1 ciclo (pedido do usuario). O % continua satelites / meta.
        public int DivisorCiclo;

        private const float ESCALA = 120f;

        public GaugeMeta()
        {
            SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw | ControlStyles.UserPaint, true);
            BackColor = PainelMetas.COR_FUNDO;
        }

        private static float Ang(float perc)
        {
            //0% = 180 graus (esquerda), 120% = 360 (direita), por cima
            return 180f + Math.Max(0f, Math.Min(perc, ESCALA)) / ESCALA * 180f;
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.Clear(BackColor);
            Rectangle rc = ClientRectangle;
            if (rc.Width < 60 || rc.Height < 60)
            {
                return;
            }
            PainelMetas.Cartao(g, rc);
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.TextRenderingHint = System.Drawing.Text.TextRenderingHint.AntiAliasGridFit;

            float H = rc.Height, W = rc.Width;
            using (Font fTit = new Font("Segoe UI", Math.Max(10f, H * 0.062f), FontStyle.Bold))
            {
                PainelMetas.Texto(g, Titulo, fTit, PainelMetas.COR_TEXTO, new RectangleF(0, H * 0.02f, W, H * 0.11f), StringAlignment.Center);
            }

            //semicirculo: centro em 60% da altura; escala e rotulos por dentro do arco (nao encostam no titulo)
            float r = Math.Min(W * 0.40f, H * 0.36f);
            float cx = W / 2f, cy = H * 0.56f;
            float esp = r * 0.17f;
            RectangleF arco = new RectangleF(cx - r, cy - r, 2 * r, 2 * r);
            float perc = Perc.HasValue ? (float)Perc.Value : 0f;
            Color cor = PainelMetas.CorPerc(Perc, Encerrado);

            //faixas de referencia (fundo)
            DesenhaArco(g, arco, 0, 80, Color.FromArgb(60, PainelMetas.COR_RUIM), esp);
            DesenhaArco(g, arco, 80, 100, Color.FromArgb(60, PainelMetas.COR_ALERTA), esp);
            DesenhaArco(g, arco, 100, ESCALA, Color.FromArgb(60, PainelMetas.COR_OK), esp);
            //realizado
            if (Meta.HasValue && perc > 0)
            {
                DesenhaArco(g, arco, 0, Math.Min(perc, ESCALA), cor, esp * 0.62f);
            }

            //marcas a cada 10% e rotulos
            using (Pen pTick = new Pen(PainelMetas.COR_TEXTO2, Math.Max(1f, r * 0.012f)))
            using (Pen pMeta = new Pen(Color.White, Math.Max(2f, r * 0.03f)))
            using (Font fEsc = new Font("Segoe UI", Math.Max(7f, r * 0.075f)))
            {
                for (int p = 0; p <= 120; p += 10)
                {
                    double a = Ang(p) * Math.PI / 180.0;
                    float r1 = r - esp * 0.6f, r2 = r - esp * (p % 50 == 0 || p == 120 ? 1.15f : 0.9f);
                    Pen pen = p == 100 ? pMeta : pTick;
                    g.DrawLine(pen, cx + (float)Math.Cos(a) * r1, cy + (float)Math.Sin(a) * r1, cx + (float)Math.Cos(a) * r2, cy + (float)Math.Sin(a) * r2);
                    if (p == 0 || p == 50 || p == 100 || p == 120)
                    {
                        float rr = r - esp * 2.0f;
                        string t = p == 100 ? "META" : p + "%";
                        SizeF s = g.MeasureString(t, fEsc);
                        float tx = cx + (float)Math.Cos(a) * rr - s.Width / 2, ty = cy + (float)Math.Sin(a) * rr - s.Height / 2;
                        PainelMetas.Texto(g, t, fEsc, p == 100 ? Color.White : PainelMetas.COR_TEXTO2, new RectangleF(tx, ty, s.Width, s.Height), StringAlignment.Center);
                    }
                }
            }

            //ponteiro
            if (Meta.HasValue)
            {
                double a = Ang(perc) * Math.PI / 180.0;
                float rp = r * 0.70f;
                using (Pen pp = new Pen(Color.White, Math.Max(2f, r * 0.035f)) { StartCap = LineCap.Round, EndCap = LineCap.Triangle })
                {
                    g.DrawLine(pp, cx, cy, cx + (float)Math.Cos(a) * rp, cy + (float)Math.Sin(a) * rp);
                }
                float hub = r * 0.09f;
                using (SolidBrush b = new SolidBrush(Color.White))
                {
                    g.FillEllipse(b, cx - hub, cy - hub, 2 * hub, 2 * hub);
                }
            }

            //numeros abaixo do centro
            float y = cy + H * 0.04f;
            string vPERC = Meta.HasValue ? PainelMetas.Fmt(Perc, 1) + "%" : "sem meta";
            using (Font fPerc = new Font("Segoe UI", Math.Max(14f, H * 0.10f), FontStyle.Bold))
            {
                PainelMetas.Texto(g, vPERC, fPerc, cor, new RectangleF(0, y, W, H * 0.14f), StringAlignment.Center);
            }
            y += H * 0.14f;
            string vVALOR = PainelMetas.Fmt(Realizado) + (Meta.HasValue ? " de " + PainelMetas.Fmt(Meta) : "") + " " + Unidade;
            if (DivisorCiclo > 0)
            {
                //[2026-12-02] usuario: a frase traz satelites / ciclos (ciclo = satelites / divisor, arredondado para cima)
                vVALOR += " / " + PainelMetas.Fmt(Math.Ceiling(Realizado / DivisorCiclo)) +
                          (Meta.HasValue ? " de " + PainelMetas.Fmt(Math.Ceiling(Meta.Value / DivisorCiclo)) : "") + " Ciclos";
            }
            //fonte ajustada a largura do cartao (a frase da Metalizacao e mais comprida)
            float vTAM = Math.Max(9f, H * 0.052f);
            while (vTAM > 7f)
            {
                using (Font fTeste = new Font("Segoe UI", vTAM, FontStyle.Bold))
                {
                    if (g.MeasureString(vVALOR, fTeste).Width <= W * 0.94f) break;
                }
                vTAM -= 0.5f;
            }
            using (Font fVal = new Font("Segoe UI", vTAM, FontStyle.Bold))
            {
                PainelMetas.Texto(g, vVALOR, fVal, PainelMetas.COR_TEXTO, new RectangleF(0, y, W, H * 0.075f), StringAlignment.Center);
            }
            y += H * 0.075f;
            string vSITUACAO;
            Color vCOR_SIT;
            if (!Meta.HasValue)
            {
                vSITUACAO = "sem meta para o dia";
                vCOR_SIT = PainelMetas.COR_TEXTO2;
            }
            else if (Perc.HasValue && Perc.Value >= 100)
            {
                vSITUACAO = "META BATIDA  +" + PainelMetas.Fmt(Excedente);
                vCOR_SIT = PainelMetas.COR_OK;
            }
            else
            {
                vSITUACAO = (Encerrado ? "Faltaram " : "Faltam ") + PainelMetas.Fmt(Falta) + " " + Unidade;
                if (DivisorCiclo > 0 && Falta.HasValue)
                {
                    //[2026-12-02] usuario: ciclos tambem no "Faltam". Diferenca dos ciclos mostrados na linha de cima
                    //(meta - realizado, cada um arredondado para cima), para a conta fechar na tela; minimo 1 se falta algum satelite
                    decimal vFALTA_CIC = Math.Max(Math.Ceiling(Meta.Value / DivisorCiclo) - Math.Ceiling(Realizado / DivisorCiclo), Falta.Value > 0 ? 1 : 0);
                    vSITUACAO += " / " + PainelMetas.Fmt(vFALTA_CIC) + " Ciclos";
                }
                vCOR_SIT = Encerrado ? PainelMetas.CorPerc(Perc, true) : PainelMetas.COR_TEXTO2;
            }
            float vTAM_SIT = Math.Max(8.5f, H * 0.048f);
            while (vTAM_SIT > 7f)
            {
                using (Font fTeste = new Font("Segoe UI", vTAM_SIT, FontStyle.Bold))
                {
                    if (g.MeasureString(vSITUACAO, fTeste).Width <= W * 0.94f) break;
                }
                vTAM_SIT -= 0.5f;
            }
            using (Font fSit = new Font("Segoe UI", vTAM_SIT, FontStyle.Bold))
            {
                PainelMetas.Texto(g, vSITUACAO, fSit, vCOR_SIT, new RectangleF(0, y, W, H * 0.07f), StringAlignment.Center);
            }
            if (!string.IsNullOrEmpty(Ultimo))
            {
                using (Font fUlt = new Font("Segoe UI", Math.Max(7.5f, H * 0.034f)))
                {
                    PainelMetas.Texto(g, "último apontamento " + Ultimo, fUlt, PainelMetas.COR_TEXTO2,
                                      new RectangleF(0, H - H * 0.075f, W, H * 0.06f), StringAlignment.Center);
                }
            }
        }

        private static void DesenhaArco(Graphics g, RectangleF arco, float de, float ate, Color cor, float largura)
        {
            if (ate <= de)
            {
                return;
            }
            using (Pen p = new Pen(cor, largura) { StartCap = LineCap.Flat, EndCap = LineCap.Flat })
            {
                g.DrawArc(p, arco, Ang(de), Ang(ate) - Ang(de));
            }
        }
    }

    /// <summary>
    /// [2026-12-02 - RONALDO FAJAN] Injeção por injetora, em dois grupos (Injeção FB e Injeção MB): ciclos apontados no dia,
    /// participação no grupo e % da meta do grupo. Cada grupo tem uma linha de total.
    /// </summary>
    internal class InjetorasView : Control
    {
        private DataTable vDT;
        private static readonly string[] GRUPOS = { "IFB", "IMB" };

        public InjetorasView()
        {
            SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw | ControlStyles.UserPaint, true);
            BackColor = PainelMetas.COR_FUNDO;
        }

        public void Define(DataTable dt)
        {
            vDT = dt;
            Invalidate();
        }

        //[2026-12-02] meta do dia da injetora (programacao do PCP; CCS_TB_META_INJ_DIA)
        private static decimal? MetaDe(DataRow r)
        {
            return r.Table.Columns.Contains("META") ? PainelMetas.Num(r["META"]) : null;
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.Clear(BackColor);
            Rectangle rc = ClientRectangle;
            if (rc.Width < 80 || rc.Height < 60)
            {
                return;
            }
            PainelMetas.Cartao(g, rc);
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.TextRenderingHint = System.Drawing.Text.TextRenderingHint.AntiAliasGridFit;
            float W = rc.Width, H = rc.Height, pad = Math.Max(8f, H * 0.03f);
            float hTit = Math.Max(22f, H * 0.085f);
            using (Font fTit = new Font("Segoe UI", Math.Max(10f, hTit * 0.48f), FontStyle.Bold))
            {
                PainelMetas.Texto(g, "POR INJETORA  ·  apontado x meta do dia (programação do PCP)", fTit, PainelMetas.COR_TEXTO,
                                  new RectangleF(pad, pad * 0.5f, W - 2 * pad, hTit), StringAlignment.Near);
            }
            if (vDT == null || vDT.Rows.Count == 0)
            {
                using (Font f = new Font("Segoe UI", 11f))
                {
                    PainelMetas.Texto(g, "Sem apontamento de injeção no dia.", f, PainelMetas.COR_TEXTO2, new RectangleF(pad, hTit + pad, W - 2 * pad, 40), StringAlignment.Near);
                }
                return;
            }
            //linhas: cabecalho do grupo + injetoras do grupo
            List<KeyValuePair<string, DataRow>> vLIN = new List<KeyValuePair<string, DataRow>>();
            decimal vMAX = 0;
            foreach (string gr in GRUPOS)
            {
                bool tem = false;
                foreach (DataRow r in vDT.Rows)
                {
                    if (Convert.ToString(r["SETOR"]) != gr) continue;
                    if (!tem) { vLIN.Add(new KeyValuePair<string, DataRow>(gr, null)); tem = true; }
                    vLIN.Add(new KeyValuePair<string, DataRow>(gr, r));
                    vMAX = Math.Max(vMAX, Math.Max(PainelMetas.Num(r["CICLOS"]) ?? 0, MetaDe(r) ?? 0));
                }
            }
            int n = vLIN.Count;
            float top = hTit + pad, alt = H - top - pad;
            float hLin = Math.Min(alt / Math.Max(n, 1), H * 0.12f);
            float fs = Math.Max(7.5f, Math.Min(hLin * 0.42f, 22f));
            float xNome = pad, wNome = W * 0.17f, xBar = xNome + wNome + 6, wBar = W * 0.40f, xTxt = xBar + wBar + 10, wTxt = W - xTxt - pad;
            using (Font f = new Font("Segoe UI", fs))
            using (Font fb = new Font("Segoe UI", fs, FontStyle.Bold))
            using (SolidBrush bTrilho = new SolidBrush(Color.FromArgb(40, 52, 70)))
            using (SolidBrush bBarra = new SolidBrush(PainelMetas.COR_ANDAMENTO))
            using (SolidBrush bCab = new SolidBrush(Color.FromArgb(36, 47, 64)))
            {
                for (int i = 0; i < n; i++)
                {
                    float y = top + i * hLin;
                    string gr = vLIN[i].Key;
                    DataRow r = vLIN[i].Value;
                    if (r == null)
                    {
                        //total do grupo
                        decimal tot = 0, totMeta = 0;
                        foreach (DataRow x in vDT.Rows)
                        {
                            if (Convert.ToString(x["SETOR"]) != gr) continue;
                            tot += PainelMetas.Num(x["CICLOS"]) ?? 0;
                            totMeta += MetaDe(x) ?? 0;
                        }
                        g.FillRectangle(bCab, new RectangleF(pad * 0.5f, y + 1, W - pad, hLin - 2));
                        PainelMetas.Texto(g, gr == "IMB" ? "INJEÇÃO MB" : "INJEÇÃO FB", fb, PainelMetas.COR_TEXTO, new RectangleF(xNome, y, wNome + wBar, hLin), StringAlignment.Near);
                        PainelMetas.Texto(g, PainelMetas.Fmt(tot) + " de " + PainelMetas.Fmt(totMeta) + " cic"
                                             + (totMeta > 0 ? "  ·  " + PainelMetas.Fmt(Math.Round(tot / totMeta * 100, 1), 1) + "%" : ""), fb, PainelMetas.COR_TEXTO,
                                          new RectangleF(xTxt, y, wTxt, hLin), StringAlignment.Near);
                        continue;
                    }
                    decimal cic = PainelMetas.Num(r["CICLOS"]) ?? 0;
                    decimal? meta = MetaDe(r);
                    bool zero = cic <= 0 && !meta.HasValue;
                    Color cTxt = zero ? Color.FromArgb(95, 110, 130) : PainelMetas.COR_TEXTO;
                    string nome = Convert.ToString(r["NOME"]).Replace("INJETORA", "INJ.");
                    PainelMetas.Texto(g, nome, fb, cTxt, new RectangleF(xNome, y, wNome, hLin), StringAlignment.Near);
                    float hb = hLin * 0.52f, yb = y + (hLin - hb) / 2;
                    using (GraphicsPath p = PainelMetas.Arredondado(new RectangleF(xBar, yb, wBar, hb), hb / 2))
                    {
                        g.FillPath(bTrilho, p);
                    }
                    if (vMAX > 0 && cic > 0)
                    {
                        float wb = Math.Max(hb, (float)(cic / vMAX) * wBar);
                        using (GraphicsPath p = PainelMetas.Arredondado(new RectangleF(xBar, yb, wb, hb), hb / 2))
                        using (SolidBrush bOk = new SolidBrush(PainelMetas.COR_OK))
                        {
                            g.FillPath(meta.HasValue && cic >= meta.Value ? bOk : bBarra, p);
                        }
                    }
                    if (vMAX > 0 && meta.HasValue && meta.Value > 0)
                    {
                        //marca da meta do dia da injetora
                        float xm = xBar + (float)(meta.Value / vMAX) * wBar;
                        using (Pen pm = new Pen(Color.White, 2f))
                        {
                            g.DrawLine(pm, xm, yb - hb * 0.35f, xm, yb + hb * 1.35f);
                        }
                    }
                    string t = zero ? "sem apontamento e sem meta"
                                    : PainelMetas.Fmt(cic) + (meta.HasValue ? " de " + PainelMetas.Fmt(meta) + " cic  ·  " + PainelMetas.Fmt(PainelMetas.Num(r["META_PERC"]), 1) + "%"
                                                                             : " cic  ·  sem meta");
                    PainelMetas.Texto(g, t, f, cTxt, new RectangleF(xTxt, y, wTxt, hLin), StringAlignment.Near);
                }
            }
        }
    }

    /// <summary>
    /// [2026-12-02 - RONALDO FAJAN] Calendário do mês (pedido do usuário: meta diária, dias de carga maior/menor).
    /// Cada dia mostra o % da meta de cada setor (2×2: Injeção | Montagem / Metalização | Desgalho): dia encerrado
    /// verde/amarelo/vermelho, hoje azul até bater, dia futuro mostra a meta lançada. Clique no dia = abre o dia.
    /// </summary>
    internal class CalendarioView : Control
    {
        private readonly Dictionary<string, Dictionary<string, DataRow>> vDIAS = new Dictionary<string, Dictionary<string, DataRow>>();
        private readonly Dictionary<string, string> vOBS = new Dictionary<string, string>();
        private readonly List<KeyValuePair<string, string>> vSETORES = new List<KeyValuePair<string, string>>();
        private readonly List<KeyValuePair<RectangleF, DateTime>> vCELULAS = new List<KeyValuePair<RectangleF, DateTime>>();
        private DateTime vSEL = DateTime.Today;
        private bool vTEM_DADOS;

        public event Action<DateTime> DiaClicado;

        private static readonly string[] SEMANA = { "SEG", "TER", "QUA", "QUI", "SEX", "SÁB", "DOM" };
        private static readonly Dictionary<string, string> ABREV = new Dictionary<string, string> { { "INJ", "Inj" }, { "MON", "Mon" }, { "MET", "Met" }, { "DES", "Des" }, { "IFB", "FB" }, { "IMB", "MB" } };

        public CalendarioView()
        {
            SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw | ControlStyles.UserPaint, true);
            BackColor = PainelMetas.COR_FUNDO;
            MouseClick += (s, e) =>
            {
                foreach (KeyValuePair<RectangleF, DateTime> c in vCELULAS)
                {
                    if (c.Key.Contains(e.Location))
                    {
                        DiaClicado?.Invoke(c.Value);
                        return;
                    }
                }
            };
        }

        public void Define(DataTable cal, DataTable metas, DateTime sel)
        {
            vSEL = sel.Date;
            vDIAS.Clear();
            vOBS.Clear();
            vSETORES.Clear();
            foreach (DataRow r in cal.Rows)
            {
                string d = Convert.ToString(r["DIA"]);
                if (!vDIAS.ContainsKey(d))
                {
                    vDIAS[d] = new Dictionary<string, DataRow>();
                }
                vDIAS[d][Convert.ToString(r["SETOR"])] = r;
                string obs = Convert.ToString(r["OBS"]);
                if (!string.IsNullOrWhiteSpace(obs))
                {
                    vOBS[d] = obs;
                }
            }
            foreach (DataRow r in metas.Rows)
            {
                vSETORES.Add(new KeyValuePair<string, string>(Convert.ToString(r["SETOR"]), Convert.ToString(r["NOME"])));
            }
            vTEM_DADOS = true;
            Invalidate();
        }

        //[2026-12-02] legenda na ordem dos quadrinhos (2 por linha)
        private string Legenda()
        {
            List<string> l = new List<string>();
            for (int i = 0; i < vSETORES.Count; i++)
            {
                string ab;
                string s = ABREV.TryGetValue(vSETORES[i].Key, out ab) ? ab : vSETORES[i].Key;
                l.Add(s + (i % 2 == 0 && i + 1 < vSETORES.Count ? " | " : i + 1 < vSETORES.Count ? "  /  " : ""));
            }
            return string.Concat(l);
        }

        private static string Curto(decimal v)
        {
            if (v >= 10000)
            {
                return (v / 1000m).ToString("0", PainelMetas.BR) + " mil";
            }
            if (v >= 1000)
            {
                return (v / 1000m).ToString("0.#", PainelMetas.BR) + " mil";
            }
            return v.ToString("N0", PainelMetas.BR);
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.Clear(BackColor);
            vCELULAS.Clear();
            Rectangle rc = ClientRectangle;
            if (rc.Width < 120 || rc.Height < 100)
            {
                return;
            }
            PainelMetas.Cartao(g, rc);
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.TextRenderingHint = System.Drawing.Text.TextRenderingHint.AntiAliasGridFit;
            float W = rc.Width, H = rc.Height, pad = Math.Max(8f, H * 0.025f);
            float hTit = Math.Max(22f, H * 0.075f);
            string vMES = PainelMetas.BR.DateTimeFormat.GetMonthName(vSEL.Month) + " de " + vSEL.Year;
            using (Font fTit = new Font("Segoe UI", Math.Max(10f, hTit * 0.5f), FontStyle.Bold))
            using (Font fLeg = new Font("Segoe UI", Math.Max(7.5f, hTit * 0.34f)))
            {
                PainelMetas.Texto(g, "CALENDÁRIO DE METAS  ·  " + vMES, fTit, PainelMetas.COR_TEXTO, new RectangleF(pad, pad * 0.4f, W * 0.6f, hTit), StringAlignment.Near);
                PainelMetas.Texto(g, "% da meta no dia:  " + Legenda(), fLeg, PainelMetas.COR_TEXTO2, new RectangleF(W * 0.5f, pad * 0.4f, W * 0.5f - pad, hTit), StringAlignment.Far);
            }
            if (!vTEM_DADOS)
            {
                return;
            }

            DateTime d1 = new DateTime(vSEL.Year, vSEL.Month, 1);
            int nDias = DateTime.DaysInMonth(vSEL.Year, vSEL.Month);
            int ofs = ((int)d1.DayOfWeek + 6) % 7;   //segunda = 0
            int semanas = (ofs + nDias + 6) / 7;
            float top = pad * 0.4f + hTit;
            float hCab = Math.Max(16f, H * 0.055f);
            float wCel = (W - 2 * pad) / 7f;
            float hCel = (H - top - hCab - pad) / semanas;
            using (Font fCab = new Font("Segoe UI", Math.Max(7.5f, hCab * 0.5f), FontStyle.Bold))
            {
                for (int c = 0; c < 7; c++)
                {
                    PainelMetas.Texto(g, SEMANA[c], fCab, c >= 5 ? Color.FromArgb(110, 125, 145) : PainelMetas.COR_TEXTO2,
                                      new RectangleF(pad + c * wCel, top, wCel, hCab), StringAlignment.Center);
                }
            }
            top += hCab;

            float fsDia = Math.Max(7.5f, Math.Min(hCel * 0.17f, wCel * 0.12f));
            float fsQ = Math.Max(6.5f, Math.Min(hCel * 0.15f, wCel * 0.085f));
            using (Font fDia = new Font("Segoe UI", fsDia, FontStyle.Bold))
            using (Font fQ = new Font("Segoe UI", fsQ, FontStyle.Bold))
            using (Font fQn = new Font("Segoe UI", fsQ))
            {
                //sigla do setor em todas as celulas ou em nenhuma (cabe "Met 100%" no quadrinho?)
                bool usaSigla = g.MeasureString("Met 100%", fQ).Width <= (wCel - 10) / 2f - 4;
                for (int i = 0; i < nDias; i++)
                {
                    DateTime dia = d1.AddDays(i);
                    int pos = ofs + i;
                    RectangleF cel = new RectangleF(pad + (pos % 7) * wCel + 2, top + (pos / 7) * hCel + 2, wCel - 4, hCel - 4);
                    vCELULAS.Add(new KeyValuePair<RectangleF, DateTime>(cel, dia));
                    string chave = dia.ToString("dd/MM/yyyy");
                    Dictionary<string, DataRow> setores;
                    vDIAS.TryGetValue(chave, out setores);
                    bool temMeta = false;
                    if (setores != null)
                    {
                        foreach (DataRow r in setores.Values)
                        {
                            if (PainelMetas.Num(r["META"]).HasValue)
                            {
                                temMeta = true;
                            }
                        }
                    }
                    bool hoje = dia == DateTime.Today;
                    bool futuro = dia > DateTime.Today;
                    using (GraphicsPath p = PainelMetas.Arredondado(cel, 6))
                    using (SolidBrush b = new SolidBrush(temMeta ? Color.FromArgb(36, 47, 64) : Color.FromArgb(22, 30, 42)))
                    {
                        g.FillPath(b, p);
                        if (hoje || dia == vSEL)
                        {
                            using (Pen pen = new Pen(hoje ? PainelMetas.COR_ANDAMENTO : Color.White, 2f))
                            {
                                g.DrawPath(pen, p);
                            }
                        }
                    }
                    //numero do dia (+ marca de observacao)
                    float hNum = Math.Max(fsDia * 1.6f, cel.Height * 0.24f);
                    PainelMetas.Texto(g, dia.Day.ToString(), fDia, temMeta ? PainelMetas.COR_TEXTO : Color.FromArgb(95, 110, 130),
                                      new RectangleF(cel.X + 4, cel.Y + 1, cel.Width - 8, hNum), StringAlignment.Near);
                    if (vOBS.ContainsKey(chave))
                    {
                        float r0 = Math.Max(3f, fsDia * 0.35f);
                        using (SolidBrush bo = new SolidBrush(PainelMetas.COR_ALERTA))
                        {
                            g.FillEllipse(bo, cel.Right - 6 - 2 * r0, cel.Y + hNum / 2 - r0, 2 * r0, 2 * r0);
                        }
                    }
                    if (setores == null || vSETORES.Count == 0)
                    {
                        continue;
                    }
                    //setores em 2 colunas
                    int nS = vSETORES.Count, cols = 2, linhas = (nS + 1) / 2;
                    float qx = cel.X + 3, qy = cel.Y + hNum, qw = (cel.Width - 6) / cols, qh = (cel.Bottom - 3 - qy) / linhas;
                    for (int k = 0; k < nS; k++)
                    {
                        DataRow r;
                        if (!setores.TryGetValue(vSETORES[k].Key, out r))
                        {
                            continue;
                        }
                        decimal? meta = PainelMetas.Num(r["META"]);
                        decimal? real = PainelMetas.Num(r["REALIZADO"]);
                        decimal? perc = PainelMetas.Num(r["PERC"]);
                        RectangleF q = new RectangleF(qx + (k % cols) * qw + 1, qy + (k / cols) * qh + 1, qw - 2, qh - 2);
                        string t;
                        Color cor;
                        int alfa;
                        if (futuro)
                        {
                            if (!meta.HasValue)
                            {
                                continue;
                            }
                            t = Curto(meta.Value);
                            cor = PainelMetas.COR_TEXTO2;
                            alfa = 22;
                        }
                        else if (!meta.HasValue)
                        {
                            if (!real.HasValue || real.Value <= 0)
                            {
                                continue;
                            }
                            t = "s/ meta";
                            cor = Color.FromArgb(110, 125, 145);
                            alfa = 14;
                        }
                        else
                        {
                            cor = PainelMetas.CorPerc(perc, !hoje);
                            t = PainelMetas.Fmt(perc, 0) + "%";
                            alfa = 60;
                        }
                        using (GraphicsPath p = PainelMetas.Arredondado(q, 4))
                        using (SolidBrush b = new SolidBrush(Color.FromArgb(alfa, cor)))
                        {
                            g.FillPath(b, p);
                        }
                        string ab;
                        if (usaSigla && ABREV.TryGetValue(vSETORES[k].Key, out ab))
                        {
                            t = ab + " " + t;
                        }
                        PainelMetas.Texto(g, t, futuro ? fQn : fQ, cor, q, StringAlignment.Center);
                    }
                }
            }
        }
    }

    /// <summary>[2026-12-02 - RONALDO FAJAN] Metas de Produção em tela cheia, para a TV da fábrica (Esc fecha).</summary>
    internal class frmMetasTV : Form
    {
        [DllImport("kernel32.dll")]
        private static extern uint SetThreadExecutionState(uint esFlags);
        private const uint ES_CONTINUOUS = 0x80000000;
        private const uint ES_DISPLAY_REQUIRED = 0x00000002;
        private const uint ES_SYSTEM_REQUIRED = 0x00000001;

        public frmMetasTV(string grupo = "PROD")
        {
            Text = grupo == "INJ" ? "Metas da Injeção" : "Metas de Produção";
            FormBorderStyle = FormBorderStyle.None;
            StartPosition = FormStartPosition.Manual;
            BackColor = PainelMetas.COR_FUNDO;
            KeyPreview = true;
            ShowInTaskbar = true;
            //abre na tela onde o app esta (TV estendida ou o proprio monitor)
            Screen tela = Screen.FromPoint(Cursor.Position);
            Bounds = tela.Bounds;
            WindowState = FormWindowState.Maximized;
            Controls.Add(new PainelMetas(true, grupo));
            KeyDown += (s, e) =>
            {
                if (e.KeyCode == Keys.Escape)
                {
                    Close();
                }
            };
            //TV ligada o dia todo: nao deixa a tela apagar nem o PC dormir enquanto esta aberta
            Shown += (s, e) => SetThreadExecutionState(ES_CONTINUOUS | ES_DISPLAY_REQUIRED | ES_SYSTEM_REQUIRED);
            FormClosed += (s, e) => SetThreadExecutionState(ES_CONTINUOUS);
        }
    }

    /// <summary>[2026-12-02 - RONALDO FAJAN] Janela das metas, aberta pelo Menu do app: PROD = Metas de Produção
    /// (Montagem, Metalização, Desgalho); INJ = Metas da Injeção (FB e MB).</summary>
    internal class frmMetasJanela : Form
    {
        public frmMetasJanela(string grupo)
        {
            Text = grupo == "INJ" ? "Metas da Injeção (FB e MB)" : "Metas de Produção (Montagem, Metalização e Desgalho)";
            StartPosition = FormStartPosition.CenterScreen;
            Size = new Size(1300, 760);
            WindowState = FormWindowState.Maximized;
            BackColor = PainelMetas.COR_FUNDO;
            Controls.Add(new PainelMetas(false, grupo));
        }
    }
}
