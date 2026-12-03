using System;
using System.Data;
using System.Drawing;
using System.Windows.Forms;
using Apontamento.src.Model;

namespace AcompanhamentoEXP.src.Screens
{
    //[2026-11-17 - RONALDO FAJAN] Desfazer apontamento (F9).
    //Lista os apontamentos de quantidade da ordem (CCS_P_APT_DESFAZER_LISTA). So o mais novo de
    //cada operacao pode ser desfeito, e so quando as travas deixam (CT seguinte, estoque, reposicao).
    //Quem autoriza e um operador liberado (PRO_CADOPERADORCMPESP.OPD_BO_DESFAZ_APT = 'S'), pela
    //senha de operador. A rotina CCS_P_APT_DESFAZER faz tudo ou nada e guarda copia no historico
    //(CCS_TB_APT_DESFEITO*).
    public class frmDesfazerApontamento : Form
    {
        private readonly TextBox txtOrdem = new TextBox();
        private readonly Button btnBuscar = new Button();
        private readonly DataGridView grid = new DataGridView();
        private readonly TextBox txtMotivo = new TextBox();
        private readonly TextBox txtSenha = new TextBox();
        private readonly Button btnDesfazer = new Button();
        private readonly Button btnFechar = new Button();
        private readonly Label lblInfo = new Label();

        private string org, fil, seq;
        public bool houveAlteracao;

        public frmDesfazerApontamento(string ordem, string org, string fil, string seq)
        {
            //[2026-12-02 - RONALDO FAJAN] ajuda "?" (pedido do usuario: em todas as telas)
            Load += (sAjuda, eAjuda) => global::Apontamento.src.Model.Ajuda.Instala(this, "DESFAZER");
            //[2026-12-01 - RONALDO FAJAN] v1.1.0 - grades centralizadas (padrao do app)
            Load += (sGrade, eGrade) => Apontamento.src.Model.GradeCentralizada.Aplica(this);
            this.org = string.IsNullOrEmpty(org) ? "10" : org;
            this.fil = string.IsNullOrEmpty(fil) ? "900" : fil;
            this.seq = string.IsNullOrEmpty(seq) ? "1" : seq;

            Text            = "Desfazer apontamento";
            StartPosition   = FormStartPosition.CenterParent;
            FormBorderStyle = FormBorderStyle.Sizable;
            MinimizeBox     = false;
            ShowInTaskbar   = false;
            ClientSize      = new Size(1100, 620);
            MinimumSize     = new Size(900, 500);
            Font            = new Font("Segoe UI", 10F);
            BackColor       = Color.White;
            KeyPreview      = true;

            Label lblOrdem = new Label { Text = "Ordem:", AutoSize = true, Location = new Point(14, 18), Font = new Font("Segoe UI", 11F, FontStyle.Bold) };
            txtOrdem.Location = new Point(80, 14);
            txtOrdem.Size = new Size(140, 27);
            txtOrdem.Font = new Font("Segoe UI", 11F);
            txtOrdem.Text = ordem;
            txtOrdem.KeyDown += (s, e) => { if (e.KeyCode == Keys.Enter) { e.SuppressKeyPress = true; Carregar(); } };
            btnBuscar.Text = "Buscar";
            btnBuscar.Location = new Point(230, 12);
            btnBuscar.Size = new Size(100, 32);
            btnBuscar.Click += (s, e) => Carregar();

            lblInfo.AutoSize = false;
            lblInfo.Location = new Point(345, 10);
            lblInfo.Size = new Size(740, 40);
            lblInfo.Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right;
            lblInfo.ForeColor = Color.DimGray;
            lblInfo.Text = "Só o apontamento mais novo de cada operação pode ser desfeito. Linhas em verde: liberadas.";

            grid.Location = new Point(14, 56);
            grid.Size = new Size(1072, 400);
            grid.Anchor = AnchorStyles.Top | AnchorStyles.Bottom | AnchorStyles.Left | AnchorStyles.Right;
            grid.ReadOnly = true;
            grid.AllowUserToAddRows = false;
            grid.AllowUserToDeleteRows = false;
            grid.MultiSelect = false;
            grid.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
            grid.RowHeadersVisible = false;
            grid.BackgroundColor = Color.White;
            grid.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.DisplayedCells;
            grid.SelectionChanged += (s, e) => AtualizaBotao();
            grid.DataBindingComplete += (s, e) => PintaLinhas();

            Label lblMotivo = new Label { Text = "Motivo:", AutoSize = true, Location = new Point(14, 474), Anchor = AnchorStyles.Bottom | AnchorStyles.Left };
            txtMotivo.Location = new Point(110, 470);
            txtMotivo.Size = new Size(976, 27);
            txtMotivo.MaxLength = 500;
            txtMotivo.Anchor = AnchorStyles.Bottom | AnchorStyles.Left | AnchorStyles.Right;

            Label lblSenha = new Label { Text = "Senha supervisor:", AutoSize = true, Location = new Point(14, 512), Anchor = AnchorStyles.Bottom | AnchorStyles.Left };
            txtSenha.Location = new Point(150, 508);
            txtSenha.Size = new Size(200, 27);
            txtSenha.UseSystemPasswordChar = true;
            txtSenha.Anchor = AnchorStyles.Bottom | AnchorStyles.Left;

            btnDesfazer.Text = "DESFAZER APONTAMENTO SELECIONADO";
            btnDesfazer.Font = new Font("Segoe UI", 11F, FontStyle.Bold);
            btnDesfazer.BackColor = Color.FromArgb(255, 204, 128);
            btnDesfazer.FlatStyle = FlatStyle.Popup;
            btnDesfazer.Location = new Point(14, 556);
            btnDesfazer.Size = new Size(420, 48);
            btnDesfazer.Anchor = AnchorStyles.Bottom | AnchorStyles.Left;
            btnDesfazer.Enabled = false;
            btnDesfazer.Click += (s, e) => Desfazer();

            btnFechar.Text = "Fechar";
            btnFechar.Location = new Point(966, 556);
            btnFechar.Size = new Size(120, 48);
            btnFechar.Anchor = AnchorStyles.Bottom | AnchorStyles.Right;
            btnFechar.Click += (s, e) => Close();

            Controls.AddRange(new Control[] { lblOrdem, txtOrdem, btnBuscar, lblInfo, grid, lblMotivo, txtMotivo, lblSenha, txtSenha, btnDesfazer, btnFechar });
            CancelButton = btnFechar;

            Shown += (s, e) => { if (!string.IsNullOrWhiteSpace(txtOrdem.Text)) Carregar(); else txtOrdem.Focus(); };
        }

        private void Carregar()
        {
            int nOrdem;
            if (!int.TryParse(txtOrdem.Text.Trim(), out nOrdem))
            {
                MessageBox.Show("Informe o número da ordem.", "Desfazer apontamento", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }
            try
            {
                Cursor.Current = Cursors.WaitCursor;
                Controller ct = new Controller();
                DataTable dOrd = ct.GetChaveOrdem(nOrdem.ToString());
                if (dOrd != null && dOrd.Rows.Count > 0)
                {
                    org = dOrd.Rows[0]["ORG_IN_CODIGO"].ToString();
                    fil = dOrd.Rows[0]["FIL_IN_CODIGO"].ToString();
                    seq = dOrd.Rows[0]["ORD_SEQ_IN_CODIGO"].ToString();
                }
                DataTable dt = ct.GetApontamentosDesfazer(org, fil, nOrdem.ToString(), seq);
                grid.DataSource = dt;
                if (grid.Columns.Contains("APO_IN_SEQUENCIA")) grid.Columns["APO_IN_SEQUENCIA"].Visible = false;
                if (grid.Columns.Contains("PODE")) grid.Columns["PODE"].Visible = false;
                if (grid.Columns.Contains("Situação")) grid.Columns["Situação"].AutoSizeMode = DataGridViewAutoSizeColumnMode.Fill;
                if (dt == null || dt.Rows.Count == 0)
                {
                    lblInfo.Text = "Nenhum apontamento de quantidade nesta ordem.";
                }
                else
                {
                    lblInfo.Text = "Só o apontamento mais novo de cada operação pode ser desfeito. Linhas em verde: liberadas.";
                }
                AtualizaBotao();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Erro ao buscar apontamentos: " + ex.Message, "Desfazer apontamento", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
            finally
            {
                Cursor.Current = Cursors.Default;
            }
        }

        private void PintaLinhas()
        {
            foreach (DataGridViewRow r in grid.Rows)
            {
                bool pode = r.Cells["PODE"].Value != null && r.Cells["PODE"].Value.ToString() == "S";
                r.DefaultCellStyle.BackColor = pode ? Color.FromArgb(200, 230, 201) : Color.FromArgb(245, 245, 245);
                r.DefaultCellStyle.ForeColor = pode ? Color.Black : Color.Gray;
                r.DefaultCellStyle.SelectionBackColor = pode ? Color.FromArgb(46, 125, 50) : Color.DarkGray;
            }
        }

        private DataGridViewRow LinhaSelecionada()
        {
            return grid.CurrentRow;
        }

        private void AtualizaBotao()
        {
            DataGridViewRow r = LinhaSelecionada();
            btnDesfazer.Enabled = r != null && grid.Columns.Contains("PODE")
                                  && r.Cells["PODE"].Value != null && r.Cells["PODE"].Value.ToString() == "S";
        }

        private void Desfazer()
        {
            DataGridViewRow r = LinhaSelecionada();
            if (r == null) return;
            if (txtMotivo.Text.Trim().Length < 5)
            {
                MessageBox.Show("Informe o motivo (pelo menos 5 letras).", "Desfazer apontamento", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                txtMotivo.Focus();
                return;
            }
            if (txtSenha.Text.Trim() == "")
            {
                MessageBox.Show("Informe a senha do supervisor/PCP.", "Desfazer apontamento", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                txtSenha.Focus();
                return;
            }

            string resumo = "Ordem " + txtOrdem.Text.Trim()
                          + "\nSeq. " + r.Cells["Seq"].Value + " - " + r.Cells["Operação"].Value
                          + "\nApontado em " + r.Cells["Data"].Value + " por " + r.Cells["Operador"].Value
                          + "\nBoas: " + r.Cells["Boas"].Value + "   Refugo: " + r.Cells["Refugo"].Value
                          + (r.Cells["Estoque"].Value != null && r.Cells["Estoque"].Value.ToString() == "S"
                               ? "\n\nEste apontamento deu entrada no estoque: a entrada será estornada." : "")
                          + "\n\nDeseja realmente DESFAZER este apontamento?";
            if (MessageBox.Show(resumo, "Confirme", MessageBoxButtons.YesNo, MessageBoxIcon.Warning, MessageBoxDefaultButton.Button2) != DialogResult.Yes)
            {
                return;
            }

            try
            {
                Cursor.Current = Cursors.WaitCursor;
                Controller ct = new Controller();
                DataTable dt = ct.DesfazerApontamento(org, fil, txtOrdem.Text.Trim(), seq,
                                                      r.Cells["APO_IN_SEQUENCIA"].Value.ToString(),
                                                      txtSenha.Text.Trim(), txtMotivo.Text.Trim());
                string ret = dt != null && dt.Rows.Count > 0 ? dt.Rows[0]["RETORNO"].ToString() : "ERRO";
                string msg = dt != null && dt.Rows.Count > 0 ? dt.Rows[0]["MSG"].ToString() : "Sem retorno do servidor.";
                Cursor.Current = Cursors.Default;
                if (ret == "OK")
                {
                    houveAlteracao = true;
                    MessageBox.Show(msg, "Desfazer apontamento", MessageBoxButtons.OK, MessageBoxIcon.Information);
                    txtSenha.Text = "";
                    txtMotivo.Text = "";
                    Carregar();
                }
                else
                {
                    MessageBox.Show(msg, "Não foi possível desfazer", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
            }
            catch (Exception ex)
            {
                Cursor.Current = Cursors.Default;
                MessageBox.Show("Erro ao desfazer: " + ex.Message, "Desfazer apontamento", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
    }
}
