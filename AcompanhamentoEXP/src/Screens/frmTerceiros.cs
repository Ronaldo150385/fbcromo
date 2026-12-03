using System;
using System.Data;
using System.Drawing;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Text;
using System.Windows.Forms;
using Apontamento.src.Model;
using AcompanhamentoEXP.src.Model;

namespace Apontamento
{
    public class frmTerceiros : Form
    {
        readonly Controller con = new Controller();
        readonly ComboBox local = new ComboBox { Width = 180, DropDownStyle = ComboBoxStyle.DropDownList };
        readonly DateTimePicker ini = new DateTimePicker { Width = 100, Format = DateTimePickerFormat.Short, Value = new DateTime(DateTime.Today.Year, DateTime.Today.Month, 1) };
        readonly DateTimePicker fim = new DateTimePicker { Width = 100, Format = DateTimePickerFormat.Short };
        readonly NumericUpDown banca = new NumericUpDown { Width = 85, Maximum = 999999999 };
        readonly NumericUpDown ordem = new NumericUpDown { Width = 85, Maximum = 999999999 };
        readonly TabControl tabs = new TabControl { Dock = DockStyle.Fill };
        readonly DataGridView acompanhamento = Grid(), retornos = Grid(), fechamentos = Grid(), detalhe = Grid();
        readonly Label total = new Label { Dock = DockStyle.Bottom, Height = 35, Padding = new Padding(8), Font = new Font("Segoe UI", 10, FontStyle.Bold) };
        readonly Label info = new Label { Dock = DockStyle.Top, Height = 35, Padding = new Padding(8) };
        DataTable movimentos;
        static readonly CultureInfo BR = CultureInfo.GetCultureInfo("pt-BR");
        readonly string ordemInicial;

        public frmTerceiros(string ficha = null)
        {
            //[2026-12-01 - RONALDO FAJAN] v1.1.0 - grades centralizadas (padrao do app)
            Load += (sGrade, eGrade) => Apontamento.src.Model.GradeCentralizada.Aplica(this);
            ordemInicial = ficha;
            Text = "Acompanhamento de Terceiros";
            Size = new Size(1320, 760); MinimumSize = new Size(1000, 620); StartPosition = FormStartPosition.CenterParent;
            Font = new Font("Segoe UI", 9); BackColor = Color.White;
            var filtros = new FlowLayoutPanel { Dock = DockStyle.Top, Height = 78, Padding = new Padding(6), AutoScroll = true };
            filtros.Controls.Add(local);
            AddLabel(filtros, "De"); filtros.Controls.Add(ini); AddLabel(filtros, "até"); filtros.Controls.Add(fim);
            AddLabel(filtros, "Banca (0=todas)"); filtros.Controls.Add(banca);
            var buscar = new Button { Text = "Buscar banca", AutoSize = true };
            buscar.Click += (s, e) => { try { var f = new AcompanhamentoEXP.src.Screens.frmBusca(); f.procedure = "P_GET_BANCAS"; f.pacote = "CCS_PCK_APT_BANCA"; f.ShowDialog(this); if (f.result != null && f.result.Count > 0) banca.Value = Convert.ToDecimal(f.result[0]); } catch (Exception ex) { Erro(ex); } };
            // O codigo da banca pode ser digitado; pesquisa usa o mesmo cadastro do apontamento.
            filtros.Controls.Add(buscar);
            AddLabel(filtros, "Ficha (0=todas)"); filtros.Controls.Add(ordem);
            Botao(filtros, "Consultar", Carregar);
            Botao(filtros, "Gravar fechamento", FecharPeriodo);
            Botao(filtros, "Exportar CSV", Exportar);
            //[2026-12-02 - RONALDO FAJAN] ajuda "?" (pedido do usuario: em todas as telas) - ultimo item dos filtros
            var ajuda = global::Apontamento.src.Model.Ajuda.Botao("Como usar esta tela", (s, e) => global::Apontamento.src.Model.Ajuda.Abre(this, "TERCEIROS"));
            ajuda.Margin = new Padding(12, 0, 0, 0);
            filtros.Controls.Add(ajuda);
            var p1 = new TabPage("Remessas e saldo"); p1.Controls.Add(acompanhamento);
            var p2 = new TabPage("Retornos / apuração do período"); p2.Controls.Add(retornos);
            var p3 = new TabPage("Fechamentos gravados"); p3.Controls.Add(fechamentos);
            tabs.TabPages.AddRange(new[] { p1, p2, p3 });
            var split = new SplitContainer { Dock = DockStyle.Fill, Orientation = Orientation.Horizontal, Height = 560, SplitterDistance = 360 };
            split.Panel1.Controls.Add(tabs); split.Panel2.Controls.Add(detalhe);
            Controls.Add(split); Controls.Add(total); Controls.Add(info); Controls.Add(filtros);
            acompanhamento.SelectionChanged += (s, e) => Historico();
            fechamentos.SelectionChanged += (s, e) => DetalheFechamento();
            tabs.SelectedIndexChanged += (s, e) => Carregar();
            Shown += (s, e) => { try { local.DataSource = con.LocaisTerceiros(); local.DisplayMember = "LOCAL"; decimal n; if (decimal.TryParse(ordemInicial, out n)) { ordem.Value = n; ini.Value = new DateTime(2020, 1, 1); } Carregar(); } catch (Exception ex) { Erro(ex); } };
        }
        static DataGridView Grid()
        {
            return new DataGridView { Dock = DockStyle.Fill, ReadOnly = true, AllowUserToAddRows = false,
                AllowUserToDeleteRows = false, AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.DisplayedCells,
                SelectionMode = DataGridViewSelectionMode.FullRowSelect, MultiSelect = false, RowHeadersVisible = false,
                BackgroundColor = Color.White, BorderStyle = BorderStyle.None,
                AlternatingRowsDefaultCellStyle = new DataGridViewCellStyle { BackColor = Color.FromArgb(237, 244, 250) },
                DefaultCellStyle = new DataGridViewCellStyle { FormatProvider = BR } };
        }
        static void AddLabel(Control p, string text) { p.Controls.Add(new Label { Text = text, AutoSize = true, Margin = new Padding(6, 7, 2, 0) }); }
        void Botao(Control p, string text, Action action) { var b = new Button { Text = text, AutoSize = true }; b.Click += (s, e) => action(); p.Controls.Add(b); }
        object Org { get { return ((DataRowView)local.SelectedItem)["ORG_IN_CODIGO"]; } }
        object Fil { get { return ((DataRowView)local.SelectedItem)["FIL_IN_CODIGO"]; } }
        DataTable Consultar(string modo)
        {
            return con.Terceiros("P_GET_MOVIMENTOS", new[] { "pORG", "pFILIAL", "pINI", "pFIM", "pBANCA", "pORDEM", "pMODO" },
                Org, Fil, ini.Value.ToString("dd/MM/yyyy"), fim.Value.ToString("dd/MM/yyyy"), banca.Value, ordem.Value, modo);
        }
        void Carregar()
        {
            if (local.SelectedItem == null) return;
            try
            {
                if (fim.Value.Date < ini.Value.Date) throw new Exception("A data final deve ser igual ou posterior à inicial.");
                UseWaitCursor = true;
                detalhe.DataSource = null;
                if (tabs.SelectedIndex == 0)
                {
                    info.Text = "Período pela data de envio. Saldo completo, incluindo retornos posteriores. Selecione a linha para consultar os movimentos.";
                    movimentos = Consultar("S");
                    acompanhamento.DataSource = Consolidar(movimentos); Formatar(acompanhamento);
                    total.Text = acompanhamento.Rows.Count + " posições de remessa";
                    Historico();
                }
                else if (tabs.SelectedIndex == 1)
                {
                    info.Text = "Período pela data do retorno. Preço preservado da remessa. Fechamentos usam todos os retornos pendentes da banca, sem filtro de ficha.";
                    var dt = Consultar("R"); retornos.DataSource = dt; Formatar(retornos);
                    var pend = dt.AsEnumerable().Where(r => r.IsNull("FECHAMENTO")).ToArray();
                    total.Text = string.Format(BR, "Pendentes: {0} retornos | {1:N0} peças | Total: {2:C2}", pend.Length, pend.Sum(r => Num(r, "QUANTIDADE")), pend.Sum(r => Num(r, "TOTAL")));
                    if (pend.Any(r => r.IsNull("PRECO"))) total.Text += " | ATENÇÃO: há retornos sem preço; fechamento bloqueado.";
                }
                else
                {
                    info.Text = "Fechamentos gravados da organização/filial. Selecione para consultar os retornos incluídos; filtros de período/banca/ficha acima aplicam-se às outras abas.";
                    fechamentos.DataSource = con.Terceiros("P_GET_FECHAMENTOS", new[] { "pORG", "pFILIAL" }, Org, Fil);
                    Formatar(fechamentos); total.Text = fechamentos.Rows.Count + " fechamentos gravados"; DetalheFechamento();
                }
            }
            catch (Exception ex) { Erro(ex); }
            finally { UseWaitCursor = false; }
        }
        internal static decimal Num(DataRow r, string col) { return r.IsNull(col) ? 0 : Convert.ToDecimal(r[col], CultureInfo.InvariantCulture); }
        internal static DataTable Consolidar(DataTable dt)
        {
            var result = new DataTable();
            foreach (string c in new[] { "FICHA", "OPERACAO", "BANCA", "PEDIDO", "CLIENTE", "REFERENCIA_PECAS", "PRODUTO", "REFERENCIA", "COR", "SERVICO", "SITUACAO", "ACABAMENTO" }) result.Columns.Add(c);
            foreach (string c in new[] { "ENVIADO", "RETORNADO", "SALDO", "PRECO", "VALOR_RETORNADO", "PRECO_SERVICO", "PRECO_ACAB" }) result.Columns.Add(c, typeof(decimal));
            result.Columns.Add("PRIMEIRO_ENVIO", typeof(DateTime)); result.Columns.Add("ULTIMO_RETORNO", typeof(DateTime));
            result.Columns.Add("DATA_PEDIDO", typeof(DateTime));
            foreach (var group in dt.AsEnumerable().GroupBy(r => r["FICHA"] + "|" + r["OPERACAO"] + "|" + r["COD_BANCA"] + "|" + r["SERVICO"] + "|" + r["PRECO"]))
            {
                var env = group.Where(r => Convert.ToString(r["TIPO"]) == "S").ToArray();
                var ret = group.Where(r => Convert.ToString(r["TIPO"]) == "R").ToArray();
                var row = result.NewRow(); var first = group.First();
                foreach (DataColumn c in result.Columns) if (dt.Columns.Contains(c.ColumnName)) row[c.ColumnName] = first[c.ColumnName];
                decimal enviado = env.Sum(r => Num(r, "QUANTIDADE")), retornado = ret.Sum(r => Num(r, "QUANTIDADE"));
                row["ENVIADO"] = enviado; row["RETORNADO"] = retornado; row["SALDO"] = enviado - retornado;
                row["VALOR_RETORNADO"] = ret.Sum(r => Num(r, "TOTAL"));
                row["SITUACAO"] = retornado > enviado ? "RETORNO EXCEDENTE" : retornado == enviado ? "CONCLUÍDA" : retornado > 0 ? "PARCIAL" : "PENDENTE";
                if (env.Length > 0) row["PRIMEIRO_ENVIO"] = env.Min(r => Convert.ToDateTime(r["DATA_MOVIMENTO"]));
                if (ret.Length > 0) row["ULTIMO_RETORNO"] = ret.Max(r => Convert.ToDateTime(r["DATA_MOVIMENTO"]));
                result.Rows.Add(row);
            }
            return result;
        }
        void Historico()
        {
            if (tabs.SelectedIndex != 0 || movimentos == null || acompanhamento.CurrentRow == null) return;
            var row = (DataRowView)acompanhamento.CurrentRow.DataBoundItem;
            var copy = movimentos.Clone();
            foreach (var r in movimentos.AsEnumerable().Where(r => Convert.ToString(r["FICHA"]) == Convert.ToString(row["FICHA"]) && Convert.ToString(r["OPERACAO"]) == Convert.ToString(row["OPERACAO"]))) copy.ImportRow(r);
            detalhe.DataSource = copy; Formatar(detalhe);
        }
        void DetalheFechamento()
        {
            if (tabs.SelectedIndex != 2 || fechamentos.CurrentRow == null) return;
            try { detalhe.DataSource = con.Terceiros("P_GET_FECHAMENTO", new[] { "pCODIGO", "pORG", "pFILIAL" }, fechamentos.CurrentRow.Cells["FECHAMENTO"].Value, Org, Fil); Formatar(detalhe); }
            catch (Exception ex) { Erro(ex); }
        }
        void FecharPeriodo()
        {
            try
            {
                if (local.SelectedItem == null || banca.Value == 0) throw new Exception("Informe uma banca para fechar o período.");
                if (ordem.Value != 0) throw new Exception("Zere o filtro Ficha para conferir todos os retornos da banca antes de fechar.");
                if (fim.Value.Date < ini.Value.Date) throw new Exception("Período inválido.");
                tabs.SelectedIndex = 1; Carregar();
                var preview = Consultar("R").AsEnumerable().Where(r => r.IsNull("FECHAMENTO")).ToArray();
                if (preview.Length == 0) throw new Exception("Não há retornos pendentes de fechamento nesse período.");
                if (preview.Any(r => r.IsNull("PRECO") || Num(r, "PRECO") <= 0)) throw new Exception("Há retornos sem preço de remessa. Confira os movimentos antes de fechar.");
                string msg = string.Format(BR, "Gravar fechamento da banca {0}, de {1:dd/MM/yyyy} até {2:dd/MM/yyyy}?\n{3} retornos, {4:N0} peças, total {5:C2}.\nOs retornos incluídos não poderão ser fechados novamente.", banca.Value, ini.Value, fim.Value, preview.Length, preview.Sum(r => Num(r, "QUANTIDADE")), preview.Sum(r => Num(r, "TOTAL")));
                if (MessageBox.Show(this, msg, "Fechamento de terceiros", MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes) return;
                var res = con.Terceiros("P_FECHAR", new[] { "pORG", "pFILIAL", "pINI", "pFIM", "pBANCA", "pUSUARIO", "pLIMITE", "pCONTAGEM", "pTOTAL" }, Org, Fil, ini.Value.ToString("dd/MM/yyyy"), fim.Value.ToString("dd/MM/yyyy"), banca.Value, Usuario.Id, preview.Max(r => Num(r, "MOVIMENTO")), preview.Length, preview.Sum(r => Num(r, "TOTAL")));
                if (res == null || res.Rows.Count != 1 || Convert.ToString(res.Rows[0][0]) != "OK") throw new Exception(res != null && res.Rows.Count > 0 ? Convert.ToString(res.Rows[0][1]) : "Sem confirmação do fechamento. Consulte o histórico antes de tentar novamente.");
                MessageBox.Show(this, "Fechamento " + res.Rows[0][1] + " gravado."); tabs.SelectedIndex = 2; Carregar();
            }
            catch (Exception ex) { Erro(ex); }
        }
        static void Formatar(DataGridView grid)
        {
            foreach (DataGridViewColumn c in grid.Columns)
            {
                c.HeaderText = c.Name.Replace('_', ' ');
                if (c.ValueType == typeof(DateTime)) c.DefaultCellStyle.Format = "dd/MM/yyyy HH:mm";
                if (c.Name == "PRECO" || c.Name == "PRECO_SERVICO" || c.Name == "PRECO_ACAB") c.DefaultCellStyle.Format = "N6";
                //[2026-11-30 - RONALDO FAJAN] PRECO = servico + acabamento (Resina/Strass).
                if (c.Name == "PRECO") c.HeaderText = "Preço/peça (serv.+acab.)";
                if (c.Name == "PRECO_SERVICO") c.HeaderText = "Preço serviço";
                if (c.Name == "PRECO_ACAB") c.HeaderText = "Preço acabamento";
                if (c.Name == "ACABAMENTO") c.HeaderText = "Acab. Resina/Strass";
                if (c.Name == "ORIGEM_ACAB") c.HeaderText = "Origem acabamento";
                if (c.Name == "TOTAL" || c.Name == "VALOR_RETORNADO") c.DefaultCellStyle.Format = "N2";
                if (c.Name == "ORGANIZACAO" || c.Name == "FILIAL") c.Visible = false;
                if (c.Name == "PRIMEIRO_ENVIO") c.HeaderText = "Data envio";
                if (c.Name == "ULTIMO_RETORNO") c.HeaderText = "Último retorno";
                if (c.Name == "VALOR_RETORNADO") c.HeaderText = "Valor retornado";
                if (c.Name == "FICHA") c.HeaderText = "Ficha / Ordem";
                if (c.Name == "REFERENCIA_PECAS") { c.HeaderText = "Referência das peças"; c.AutoSizeMode = DataGridViewAutoSizeColumnMode.None; c.Width = 230; }
            }
            if (grid.Columns.Contains("ENVIADO"))
            {
                int index = 0;
                foreach (string name in new[] { "PRIMEIRO_ENVIO", "BANCA", "PEDIDO", "DATA_PEDIDO", "CLIENTE", "REFERENCIA_PECAS", "PRODUTO", "ENVIADO", "COR", "SERVICO", "PRECO_SERVICO", "ACABAMENTO", "PRECO_ACAB", "ULTIMO_RETORNO", "PRECO", "VALOR_RETORNADO", "RETORNADO", "SALDO", "FICHA", "OPERACAO", "SITUACAO", "REFERENCIA" })
                    if (grid.Columns.Contains(name)) grid.Columns[name].DisplayIndex = index++;
            }
            if (grid.Columns.Contains("SALDO")) foreach (DataGridViewRow r in grid.Rows)
                if (Convert.ToDecimal(r.Cells["SALDO"].Value) < 0) r.DefaultCellStyle.ForeColor = Color.Firebrick;
        }
        void Exportar()
        {
            try
            {
                var grid = detalhe.Focused ? detalhe : tabs.SelectedIndex == 0 ? acompanhamento : tabs.SelectedIndex == 1 ? retornos : fechamentos;
                using (var dlg = new SaveFileDialog { Filter = "CSV (*.csv)|*.csv", FileName = "Terceiros_" + DateTime.Now.ToString("yyyyMMdd_HHmm") + ".csv" })
                {
                    if (dlg.ShowDialog(this) != DialogResult.OK) return;
                    var cols = grid.Columns.Cast<DataGridViewColumn>().Where(c => c.Visible).ToArray();
                    Func<object, string> quote = v => { string s = Convert.ToString(v, BR); if (s.Length > 0 && "=+-@".Contains(s[0])) s = "'" + s; return "\"" + s.Replace("\"", "\"\"") + "\""; };
                    var lines = new StringBuilder(); lines.AppendLine(string.Join(";", cols.Select(c => quote(c.HeaderText))));
                    foreach (DataGridViewRow r in grid.Rows) lines.AppendLine(string.Join(";", cols.Select(c => quote(r.Cells[c.Index].Value))));
                    File.WriteAllText(dlg.FileName, lines.ToString(), new UTF8Encoding(true));
                }
            }
            catch (Exception ex) { Erro(ex); }
        }
        void Erro(Exception ex) { MessageBox.Show(this, ex.Message, "Terceiros", MessageBoxButtons.OK, MessageBoxIcon.Warning); }
    }
}
