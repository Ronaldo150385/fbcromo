using Apontamento.src.Model;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace AcompanhamentoEXP.src.Screens
{
    public partial class frmApontaOrdem : Form
    {
        public string ordem, centro, operacao, qtdeOrdem, qtdeApontada, org, fil, seq, seq_operacao, operador, ciclos;
        public bool aponta_inifim;
        private string sys_guid;
        //[2026-11-05 - RONALDO FAJAN] REMESSA / RETORNO de terceiros (CCS_TB_APT_BANCA_CT) ou NAO
        private string tipoTerceiro = "NAO";
        private ComboBox cmbServicoBanca;
        private bool falhaServicoBanca;
        private bool falhaConsultaBanca;
        //[2026-11-30 - RONALDO FAJAN] Acabamento terceiro (Resina/Strass, tabela de preco 2 / tipo 1)
        private CheckBox chkAcabBanca;
        private Label lblValorBanca;
        private decimal precoAcabBanca;
        private bool falhaAcabBanca;
        //[2026-11-30 - RONALDO FAJAN] Varias bancas na mesma operacao: retorno escolhe a banca
        private ComboBox cmbBancaRetorno;
        private DataTable bancasRetorno;

        private void btnInserirSub_Click(object sender, EventArgs e)
        {
            CrudSubProduto("I", "");

            txtProduto.Text = "";
            txtProduto.Focus();
            lblProduto.Text = "";
            txtQtdeSub.Text = "";
            //[2026-09-16 - RONALDO FAJAN] Nao desmarcar: ver getDadosOrdem. Linha gravada
            //com APTS_CH_REFUGO='N' nunca e consumida e trava a operacao.
            cbRefugo.Checked = true;

        }

        private void excluirToolStripMenuItem_Click(object sender, EventArgs e)
        {
            try
            {
                if (MessageBox.Show("Deseja realmente excluir o registro", "Confirme", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
                {
                    if (gApontamentos != null && gApontamentos.Rows.Count >= 0)
                    {
                        CrudSubProduto("D", gApontamentos["APTS_IN_CODIGO", gApontamentos.CurrentRow.Index].Value.ToString());
                    }

                    ConsultaApontamentos();
                }
            }
            catch (Exception ex) { }
            
        }

        private void txtQtdeSub_KeyPress(object sender, KeyPressEventArgs e)
        {
            if(e.KeyChar == 13)
            {
                CrudSubProduto("I", "");

                txtProduto.Text = "";
                txtProduto.Focus();
                lblProduto.Text = "";
                txtQtdeSub.Text = "";
            }
        }

        private void lblMaquina_Click(object sender, EventArgs e)
        {

        }

        private void cmbMaquina_SelectedIndexChanged(object sender, EventArgs e)
        {

        }

        private void txtSenha_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                Apontar();
            }
        }

        private void txtCiclos_KeyUp(object sender, KeyEventArgs e)
        {
            
            try
            {
                if(e.KeyCode == Keys.Enter)
                {
                    txtQtde.Focus();
                }
                if (string.IsNullOrEmpty(txtCiclos.Text))
                {
                    txtQtde.Text = "";
                }
                if (Convert.ToDecimal(ciclos) > 1)
                {
                    txtQtde.Text = Convert.ToString(Math.Round(Convert.ToDecimal(txtCiclos.Text) * Convert.ToDecimal(ciclos), 6));
                }

            }
            catch (Exception ex) { }
        }

        private void txtQtde_KeyUp(object sender, KeyEventArgs e)
        {
            try
            {
                if (e.KeyCode == Keys.Enter)
                {
                    if (cmbMaquina.Visible)
                    {
                        cmbMaquina.Focus();
                    }
                    else
                    {
                        txtSenha.Focus();
                    }
                }
                if (string.IsNullOrEmpty(txtQtde.Text))
                {
                    txtCiclos.Text = "";
                }
                if (Convert.ToDecimal(ciclos) > 1)
                {
                    txtCiclos.Text = Convert.ToString(Math.Round(Convert.ToDecimal(txtQtde.Text) / Convert.ToDecimal(ciclos), 6));
                }
            }
            catch (Exception ex) { }
        }

        private void cmbMaquina_KeyUp(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                txtSenha.Focus();
            }
        }

        private void frmApontaOrdem_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Escape)
            {
                this.Close();
            }
        }

        private void chBoxImprimeEtiqueta_CheckedChanged(object sender, EventArgs e)
        {

        }

        private void txtQtde_TextChanged(object sender, EventArgs e)
        {

        }

        private void CrudSubProduto(string operacao, string id)
        {
            try
            {
                Controller con = new Controller();

                /*if (txtProduto.Text.Equals("") && operacao.Equals("I"))
                {
                    MessageBox.Show("Informe o Produto", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    return;
                }*/

                if (txtOcorrencia.Text.Equals("") && operacao.Equals("I"))
                {
                    MessageBox.Show("Informe a Ocorrência", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    return;
                }

                if (txtQtdeSub.Text.Equals("") && operacao.Equals("I"))
                {
                    MessageBox.Show("Informe a quantidade", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    return;
                }

                DataTable dt = con.ApontaSubProduto(ordem, seq_operacao, txtProduto.Text, txtQtdeSub.Text, operacao, id, cbRefugo.Checked, txtOcorrencia.Text, sys_guid);

                if (!dt.Rows[0]["RETORNO"].ToString().Equals("OK"))
                {
                    MessageBox.Show(dt.Rows[0]["MSG"].ToString(), "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }

                ConsultaApontamentos();
            }catch(Exception ex)
            {
                MessageBox.Show($"Falha ao inserir apontamento {ex.Message}", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Error);

            }

        }

        private void txtOcorrencia_Leave(object sender, EventArgs e)
        {
            if (!txtOcorrencia.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getOcorrencia(txtOcorrencia.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblOcorrencia.Text = dt.Rows[0]["Descrição"].ToString();
                }
                else
                {
                    MessageBox.Show($"Ocorrência de código [{txtOcorrencia.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    lblOcorrencia.Text = "";
                    txtOcorrencia.Text = "";
                }
            }
        }

        private void btnOcorrencia_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_OCORRENCIA_REFUGO";
            frm.p1 = "";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtOcorrencia.Text = result[0].ToString();
                lblOcorrencia.Text = result[1].ToString();
            }
        }

        public void ConsultaApontamentos()
        {
            Cursor.Current = Cursors.WaitCursor;
            DataTable dt = new DataTable();
            Controller ct = new Controller();
            dt = ct.ConsultaApontamentosSub(ordem, seq_operacao, sys_guid);

            gApontamentos.DataSource = dt;
            gApontamentos.AutoGenerateColumns = true;
            gApontamentos.AutoResizeColumns();
            // gFila.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells;
            Cursor.Current = Cursors.Default;

            gApontamentos.AllowUserToOrderColumns = true;
            gApontamentos.AllowUserToOrderColumns = true;
            gApontamentos.AllowUserToResizeColumns = true;

            gApontamentos.Columns["APTS_IN_CODIGO"].Visible = false;

            gApontamentos.Columns["Descrição"].Width = 200;
            gApontamentos.Columns["Alternativo"].Width = 130;
        }

        private void btnProduto_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_PRODUTO_ORDEM";
            frm.p1 = ordem;
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtProduto.Text = result[0].ToString();
                lblProduto.Text = result[1].ToString();
            }
        }

        private void txtProduto_Leave(object sender, EventArgs e)
        {
            if (!txtProduto.Text.Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getProduto(txtProduto.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    lblProduto.Text = dt.Rows[0]["Produto"].ToString();
                }
                else
                {
                    MessageBox.Show($"Produto da código [{txtProduto.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    lblProduto.Text = "";
                    txtProduto.Text = "";
                }
            }
        }

        private void frmApontaOrdem_Shown(object sender, EventArgs e)
        {
            Cursor.Current = Cursors.WaitCursor;
            chBoxImprimeEtiqueta.Checked = false;
            this.KeyPreview = true;

            tabControl1.TabPages.Remove(tabSubProduto);
            tabControl1.TabPages.Remove(tabBanca);

            getDadosOrdem();
            getDadosBanca();
            getMaquinas();
            getUsuarios();

            if (!string.IsNullOrEmpty(operador))
            {
                cmbOperadores.SelectedValue = operador;
            }
            Cursor.Current = Cursors.Default;

            txtSenha.Text = "";
            lblOrdem.Text = "Ordem: " + ordem;
            lblOperacao.Text = "Operação: " + operacao;
            lblQtdeOrdem.Text = "Quantidade da ordem: " + qtdeOrdem;
            lblQtdeApontada.Text = "Quantidade que ja foi apontada: " + qtdeApontada;
            MostraSaldoDisponivel();

            lblCiclos.Visible = false;
            txtCiclos.Visible = false;
            lblQtdeConv.Visible = false;
            //txtQtde.Left = 302;
            txtQtde.Focus();

            try
            {
                if(Convert.ToInt32(ciclos) > 1)
                {
                    //txtQtde.Left = 620;
                    lblCiclos.Visible   = true;
                    txtCiclos.Visible   = true;
                    lblQtdeConv.Visible = true;
                    txtCiclos.Focus();
                }
            }
            catch (Exception ex) { }

            this.KeyPreview = true;

            //ConsultaApontamentos();
        }


        private void getDadosOrdem()
        {
          

            Controller con = new Controller();
            DataTable dt = con.GetDadosOrdem(fil, ordem, seq_operacao);

            sys_guid = dt.Rows[0]["SYS_GUID"].ToString();
            lblTransacao.Text = "Transação: " + sys_guid;

            if (dt.Rows[0]["PERMITE_REGUGO"].ToString().Equals("S"))
            {
                 tabControl1.TabPages.Add(tabSubProduto);

                 //[2026-09-16 - RONALDO FAJAN] Refugo sempre marcado, e o campo sai da tela.
                 //Desmarcar gravava a linha em CCS_TB_APT_SUBPRODUTO com APTS_CH_REFUGO='N',
                 //que o apontamento NUNCA consome (o bloco que limpa exige 'S') - a linha
                 //ficava pendente para sempre e travava a operacao a cada nova tentativa.
                 //Os 1.041 lancamentos ja existentes na base sao 100% 'S': o modo
                 //"subproduto" nunca foi usado, so oferecia risco.
                 cbRefugo.Checked = true;
                 cbRefugo.Visible = false;
            }



        }
        //[2026-11-05 - RONALDO FAJAN] Enviado a Banca.
        //Na REMESSA para terceiros a aba pede o fornecedor que recebeu o material; no RETORNO
        //mostra, so para informacao, a banca da remessa. Nas demais operacoes a aba nao aparece.
        //Falha na consulta nao impede o apontamento: a operacao segue como se nao fosse de terceiros.
        private void getDadosBanca()
        {
            tipoTerceiro = "NAO";
            try
            {
                Controller con = new Controller();
                DataTable dt = con.GetDadosBanca(fil, ordem, seq_operacao);
                if (dt == null || dt.Rows.Count == 0 || !dt.Columns.Contains("TIPO_TERCEIRO"))
                {
                    falhaConsultaBanca = centro == "30102" || centro == "30103";
                    return;
                }

                DataRow r = dt.Rows[0];
                tipoTerceiro = Campo(r, "TIPO_TERCEIRO");
                string banca = Campo(r, "BANCA");
                string enviado = Campo(r, "QTDE_ENVIADA");
                string dtEnvio = Campo(r, "DT_ENVIO");
                string detalhe = "CNPJ/CPF: " + Campo(r, "CNPJ") + Environment.NewLine +
                                 "Cidade: " + Campo(r, "CIDADE");

                if (tipoTerceiro.Equals("REMESSA"))
                {
                    tabControl1.TabPages.Add(tabBanca);
                    lblBancaTitulo.Text = "Enviado a Banca:";
                    txtBanca.Enabled = true;
                    btnBanca.Enabled = true;
                    txtBanca.Text = Campo(r, "AGN_IN_CODIGO");
                    txtBancaNome.Text = banca;
                    lblBancaInfo.Text = string.IsNullOrEmpty(banca)
                        ? "Informe o fornecedor (banca) que vai receber o material."
                        : "Esta ordem já foi enviada a esta banca: " + enviado + " peça(s), último envio em " + dtEnvio + "." +
                          Environment.NewLine + Environment.NewLine + detalhe;
                    AtualizaTituloBanca();
                    CarregaServicosBanca();
                    CarregaAcabamentoBanca();
                    ResumoBancasRemessa();
                    if (!string.IsNullOrEmpty(Campo(r, "SERVICO")))
                        lblBancaInfo.Text += Environment.NewLine + "Serviço já enviado: " + Campo(r, "SERVICO") + " | Preço preservado: " + Campo(r, "PRECO");
                }
                else if (tipoTerceiro.Equals("RETORNO"))
                {
                    tabControl1.TabPages.Add(tabBanca);
                    lblBancaTitulo.Text = "Remessa enviada à Banca:";
                    txtBanca.Enabled = false;
                    btnBanca.Enabled = false;
                    txtBanca.Text = Campo(r, "AGN_IN_CODIGO");
                    txtBancaNome.Text = string.IsNullOrEmpty(banca) ? "(remessa sem banca informada)" : banca;
                    lblBancaInfo.Text = string.IsNullOrEmpty(banca)
                        ? "A remessa desta ordem (operação " + Campo(r, "SEQ_REMESSA") + ") foi apontada sem a banca."
                        : "Enviado: " + enviado + " peça(s) em " + dtEnvio + Environment.NewLine +
                          "Já retornado: " + Campo(r, "QTDE_RETORNADA") + " peça(s)" + Environment.NewLine + Environment.NewLine +
                          detalhe;
                    tabBanca.Text = string.IsNullOrEmpty(banca) ? "Banca: não informada" : "Banca: " + banca;
                    lblBancaInfo.Text += Environment.NewLine + "Serviço: " + Campo(r, "SERVICO") + " | Preço da remessa: " + Campo(r, "PRECO");
                    //[2026-11-30 - RONALDO FAJAN] Acabamento Resina/Strass herdado da remessa
                    if (Campo(r, "ACABAMENTO") == "S")
                        lblBancaInfo.Text += Environment.NewLine + "Acabamento Resina/Strass: R$ " + Dec(Campo(r, "PRECO_ACAB")).ToString("N6") + " por peça";
                    else if (Campo(r, "ACABAMENTO") == "N")
                        lblBancaInfo.Text += Environment.NewLine + "Acabamento Resina/Strass: não cobrado nesta remessa";
                    CarregaBancasRetorno();
                }
            }
            catch (Exception ex)
            {
                tipoTerceiro = "NAO";
                falhaConsultaBanca = centro == "30102" || centro == "30103";
            }
        }

        private void CarregaServicosBanca()
        {
            falhaServicoBanca = true;
            //[2026-11-30 - RONALDO FAJAN] Layout com o acabamento: servico, acabamento, valor por peca e info.
            lblBancaInfo.Location = new Point(15, 222);
            lblBancaInfo.Size = new Size(730, 115);
            lblBancaInfo.Font = new Font("Microsoft Sans Serif", 10F);
            var lbl = new Label { Text = "Serviço adicional (envios adicionais mantêm o serviço e o preço da primeira remessa):", AutoSize = true, Location = new Point(15, 98) };
            cmbServicoBanca = new ComboBox { Location = new Point(15, 118), Width = 720, DropDownStyle = ComboBoxStyle.DropDownList, Font = new Font("Microsoft Sans Serif", 11F) };
            cmbServicoBanca.SelectedIndexChanged += (s2, e2) => AtualizaValorBanca();
            tabBanca.Controls.Add(lbl); tabBanca.Controls.Add(cmbServicoBanca);
            try
            {
                DataTable servicos = new Controller().ServicosBanca(org, fil, ordem);
                //[2026-11-30 - RONALDO FAJAN] Remessa so com o acabamento: codigo 0 = sem servico.
                DataRow sem = servicos.NewRow();
                sem["CODIGO"] = 0; sem["SERVICO"] = "(SEM SERVIÇO ADICIONAL - SÓ ACABAMENTO)"; sem["PRECO"] = 0;
                servicos.Rows.InsertAt(sem, 0);
                servicos.Columns.Add("ESCOLHA", typeof(string));
                foreach (DataRow r in servicos.Rows) r["ESCOLHA"] = Dec(r["CODIGO"]) == 0 ? r["SERVICO"].ToString() : r["SERVICO"] + " — R$ " + Convert.ToDecimal(r["PRECO"]).ToString("N6");
                cmbServicoBanca.DisplayMember = "ESCOLHA"; cmbServicoBanca.ValueMember = "CODIGO";
                cmbServicoBanca.DataSource = servicos; cmbServicoBanca.SelectedIndex = -1;
                falhaServicoBanca = false;
                if (servicos.Rows.Count <= 1) lblBancaInfo.Text = "Nenhum serviço ativo cadastrado. Cadastre em Materiais / Customizações / Serviços de Terceiros.";
            }
            catch (Exception ex) { lblBancaInfo.Text = "Falha ao consultar serviços: " + ex.Message; }
        }

        //[2026-11-30 - RONALDO FAJAN] Acabamento terceiro (Resina/Strass): preco do item na tabela 2 / tipo 1,
        //somado ao servico. Cobrado uma vez por ordem; o banco decide quando o campo fica travado
        //(envio adicional da mesma operacao, ja cobrado em outra remessa, item sem preco).
        private void CarregaAcabamentoBanca()
        {
            falhaAcabBanca = true;
            precoAcabBanca = 0;
            chkAcabBanca = new CheckBox { AutoSize = true, Location = new Point(15, 156), Font = new Font("Microsoft Sans Serif", 11F, FontStyle.Bold), Text = "Acrescentar acabamento Resina/Strass", Enabled = false };
            lblValorBanca = new Label { AutoSize = false, Location = new Point(15, 186), Size = new Size(730, 30), Font = new Font("Microsoft Sans Serif", 11F, FontStyle.Bold), ForeColor = Color.DarkGreen };
            chkAcabBanca.CheckedChanged += (s2, e2) => AtualizaValorBanca();
            tabBanca.Controls.Add(chkAcabBanca); tabBanca.Controls.Add(lblValorBanca);
            try
            {
                DataTable dt = new Controller().AcabamentoBanca(org, fil, ordem, seq_operacao);
                if (dt == null || dt.Rows.Count == 0 || !dt.Columns.Contains("PRECO_ACAB"))
                    throw new Exception("sem retorno do banco");
                DataRow r = dt.Rows[0];
                precoAcabBanca = Dec(Campo(r, "PRECO_ACAB"));
                bool travado = Campo(r, "TRAVADO") != "N";
                chkAcabBanca.Checked = Campo(r, "MARCADO") == "S" && precoAcabBanca > 0;
                chkAcabBanca.Enabled = !travado;
                chkAcabBanca.Text = precoAcabBanca > 0
                    ? "Acrescentar acabamento Resina/Strass: R$ " + precoAcabBanca.ToString("N6") + " por peça"
                    : "Acabamento Resina/Strass: não se aplica";
                string msg = Campo(r, "MENSAGEM");
                if (!string.IsNullOrEmpty(msg))
                    lblBancaInfo.Text = msg + Environment.NewLine + lblBancaInfo.Text;
                //[2026-11-30 - RONALDO FAJAN] Servico unico por ordem/operacao: depois da 1a remessa fica travado.
                if (Campo(r, "SERV_TRAVADO") == "S")
                    TravaServicoBanca(Dec(Campo(r, "SERV_CODIGO")), Campo(r, "SERV_NOME"));
                falhaAcabBanca = false;
            }
            catch (Exception ex)
            {
                chkAcabBanca.Checked = false;
                chkAcabBanca.Enabled = false;
                lblBancaInfo.Text = "Falha ao consultar o acabamento: " + ex.Message + Environment.NewLine + lblBancaInfo.Text;
            }
            txtQtde.TextChanged -= txtQtde_ValorBanca;
            txtQtde.TextChanged += txtQtde_ValorBanca;
            AtualizaValorBanca();
        }

        private void txtQtde_ValorBanca(object sender, EventArgs e) { AtualizaValorBanca(); }

        private void AtualizaValorBanca()
        {
            if (lblValorBanca == null) return;
            decimal servico = 0;
            if (cmbServicoBanca != null && cmbServicoBanca.SelectedIndex >= 0)
            {
                DataRowView v = cmbServicoBanca.SelectedItem as DataRowView;
                if (v != null && Dec(v["CODIGO"]) != 0) servico = Dec(v["PRECO"]);
            }
            decimal acab = chkAcabBanca != null && chkAcabBanca.Checked ? precoAcabBanca : 0;
            decimal unit = servico + acab;
            int qtde;
            string total = int.TryParse(txtQtde.Text, out qtde) && qtde > 0 ? "   x " + qtde + " pç = R$ " + (unit * qtde).ToString("N2") : "";
            lblValorBanca.Text = "Por peça: serviço R$ " + servico.ToString("N6") + " + acabamento R$ " + acab.ToString("N6") +
                                 " = R$ " + unit.ToString("N6") + total;
            lblValorBanca.ForeColor = unit > 0 ? Color.DarkGreen : Color.Firebrick;
        }

        //[2026-11-30 - RONALDO FAJAN] Servico da 1a remessa desta operacao (0 = sem servico adicional).
        private void TravaServicoBanca(decimal codigo, string nome)
        {
            if (cmbServicoBanca == null || falhaServicoBanca) return;
            DataTable servicos = cmbServicoBanca.DataSource as DataTable;
            if (servicos == null) return;
            for (int i = 0; i < servicos.Rows.Count; i++)
            {
                if (Dec(servicos.Rows[i]["CODIGO"]) == codigo)
                {
                    cmbServicoBanca.SelectedIndex = i;
                    cmbServicoBanca.Enabled = false;
                    return;
                }
            }
            falhaServicoBanca = true;
            lblBancaInfo.Text = "O serviço da 1ª remessa desta operação (" + (string.IsNullOrEmpty(nome) ? "sem serviço" : nome) +
                                ") não está ativo no cadastro. Procure o PCP/TI." + Environment.NewLine + lblBancaInfo.Text;
        }

        //[2026-11-30 - RONALDO FAJAN] Remessa: o que ja foi enviado nesta operacao, por banca.
        private void ResumoBancasRemessa()
        {
            try
            {
                DataTable dt = new Controller().BancasOperacao(org, fil, ordem, seq_operacao);
                if (dt == null || dt.Rows.Count == 0 || !dt.Columns.Contains("AGN_IN_CODIGO")) return;
                var sb = new StringBuilder("Já enviado nesta operação:");
                foreach (DataRow r in dt.Rows)
                    sb.Append(Environment.NewLine + "  " + Campo(r, "AGN_IN_CODIGO") + " " + Campo(r, "BANCA") + ": " +
                              Dec(Campo(r, "ENVIADO")).ToString("N0") + " pç (retornado " + Dec(Campo(r, "RETORNADO")).ToString("N0") + ")");
                lblBancaInfo.Text = sb + Environment.NewLine + lblBancaInfo.Text;
            }
            catch (Exception) { }
        }

        //[2026-11-30 - RONALDO FAJAN] Retorno: a ordem pode ter ido para mais de uma banca.
        //O operador escolhe quem devolveu; com uma banca so ela ja vem selecionada.
        private void CarregaBancasRetorno()
        {
            bancasRetorno = null;
            try
            {
                DataTable dt = new Controller().BancasOperacao(org, fil, ordem, seq_operacao);
                if (dt == null || !dt.Columns.Contains("AGN_IN_CODIGO")) throw new Exception("sem retorno do banco");
                if (dt.Rows.Count == 0) return; // remessa sem banca (exe antigo): segue como antes
                dt.Columns.Add("ESCOLHA", typeof(string));
                foreach (DataRow r in dt.Rows)
                    r["ESCOLHA"] = Campo(r, "AGN_IN_CODIGO") + " - " + Campo(r, "BANCA") + "  |  enviado " + Dec(Campo(r, "ENVIADO")).ToString("N0") +
                                   ", retornado " + Dec(Campo(r, "RETORNADO")).ToString("N0") + ", saldo " + Dec(Campo(r, "SALDO")).ToString("N0");
                bancasRetorno = dt;
                lblBancaInfo.Location = new Point(15, 150);
                lblBancaInfo.Size = new Size(730, 185);
                lblBancaInfo.Font = new Font("Microsoft Sans Serif", 10F);
                var lbl = new Label { Text = "Banca que está devolvendo:", AutoSize = true, Location = new Point(15, 98) };
                cmbBancaRetorno = new ComboBox { Location = new Point(15, 118), Width = 720, DropDownStyle = ComboBoxStyle.DropDownList, Font = new Font("Microsoft Sans Serif", 11F) };
                tabBanca.Controls.Add(lbl); tabBanca.Controls.Add(cmbBancaRetorno);
                cmbBancaRetorno.DisplayMember = "ESCOLHA"; cmbBancaRetorno.ValueMember = "AGN_IN_CODIGO";
                cmbBancaRetorno.DataSource = dt;
                cmbBancaRetorno.SelectedIndex = dt.Rows.Count == 1 ? 0 : -1;
                cmbBancaRetorno.SelectedIndexChanged += (s2, e2) => MostraBancaRetorno();
                MostraBancaRetorno();
            }
            catch (Exception ex)
            {
                falhaConsultaBanca = true;
                lblBancaInfo.Text = "Falha ao consultar as bancas da remessa: " + ex.Message;
            }
        }

        private void MostraBancaRetorno()
        {
            DataRowView v = cmbBancaRetorno == null ? null : cmbBancaRetorno.SelectedItem as DataRowView;
            if (v == null)
            {
                txtBanca.Text = ""; txtBancaNome.Text = "";
                tabBanca.Text = "Banca: escolher (" + bancasRetorno.Rows.Count + " bancas)";
                lblBancaInfo.Text = "Esta remessa foi dividida entre " + bancasRetorno.Rows.Count + " bancas. Escolha a banca que está devolvendo.";
                return;
            }
            txtBanca.Text = v["AGN_IN_CODIGO"].ToString();
            txtBancaNome.Text = v["BANCA"].ToString();
            tabBanca.Text = "Banca: " + v["BANCA"];
            string info = "Enviado: " + Dec(v["ENVIADO"]).ToString("N0") + " pç (último envio " + v["ULTIMO_ENVIO"] + ")" + Environment.NewLine +
                          "Já retornado: " + Dec(v["RETORNADO"]).ToString("N0") + " pç  |  Saldo: " + Dec(v["SALDO"]).ToString("N0") + " pç" + Environment.NewLine +
                          "Serviço: " + (v["SERVICO"] == DBNull.Value ? "(sem serviço)" : v["SERVICO"].ToString()) + " | Preço: R$ " + Dec(v["PRECO"]).ToString("N6");
            if (Convert.ToString(v["ACABAMENTO"]) == "S")
                info += Environment.NewLine + "Acabamento Resina/Strass: R$ " + Dec(v["PRECO_ACAB"]).ToString("N6") + " por peça";
            lblBancaInfo.Text = info;
        }

        private static decimal Dec(object v)
        {
            if (v == null || v == DBNull.Value) return 0;
            if (v is decimal) return (decimal)v;
            if (v is double) return Convert.ToDecimal((double)v);
            if (v is int || v is long || v is short) return Convert.ToDecimal(v);
            decimal d;
            string t = v.ToString().Trim();
            if (decimal.TryParse(t, System.Globalization.NumberStyles.Any, System.Globalization.CultureInfo.CurrentCulture, out d)) return d;
            if (decimal.TryParse(t, System.Globalization.NumberStyles.Any, System.Globalization.CultureInfo.InvariantCulture, out d)) return d;
            return 0;
        }

        private static string Campo(DataRow r, string coluna)
        {
            if (!r.Table.Columns.Contains(coluna) || r[coluna] == DBNull.Value)
            {
                return "";
            }
            return r[coluna].ToString();
        }

        private void AtualizaTituloBanca()
        {
            tabBanca.Text = string.IsNullOrEmpty(txtBancaNome.Text)
                ? "Enviado a Banca (informar)"
                : "Enviado a Banca: " + txtBancaNome.Text;
        }

        private void txtBanca_Leave(object sender, EventArgs e)
        {
            txtBancaNome.Text = "";
            if (!txtBanca.Text.Trim().Equals(""))
            {
                Controller con = new Controller();
                DataTable dt = con.getBanca(txtBanca.Text.Trim());
                if (dt != null && dt.Rows.Count > 0 && dt.Columns.Contains("Fornecedor"))
                {
                    txtBancaNome.Text = dt.Rows[0]["Fornecedor"].ToString();
                }
                else
                {
                    MessageBox.Show($"Fornecedor de código [{txtBanca.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    txtBanca.Text = "";
                }
            }
            AtualizaTituloBanca();
        }

        private void btnBanca_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.pacote = "CCS_PCK_APT_BANCA";
            frm.procedure = "P_GET_BANCAS";
            frm.p1 = "";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 1)
            {
                txtBanca.Text = result[0].ToString();
                txtBancaNome.Text = result[1].ToString();
                AtualizaTituloBanca();
            }
        }

        private void getMaquinas()
        {
            lblMaquina.Visible = false;
            cmbMaquina.Visible = false;

            if (aponta_inifim)// a maquina ja foi apontada no apt de inicio de ciclo, nao precisa informar a maquina novamente para apt de qtde
            {
                return;
            }

            Controller con = new Controller();
            DataTable dt = con.GetMaquinasCentro(centro);

            if (dt.Rows.Count > 1)// SEMPRE VEM O SELECIONE, POR ISSO MAIOR QUE 1
            {
                lblMaquina.Visible = true;
                cmbMaquina.Visible = true;
                cmbMaquina.ValueMember = "CMAQ_IN_CODIGO";
                cmbMaquina.DisplayMember = "CMAQ_ST_DESCRICAO";
                cmbMaquina.DataSource = dt;
                cmbMaquina.SelectedIndex = 0;
            }


        }


        public frmApontaOrdem()
        {
            //[2026-12-01 - RONALDO FAJAN] v1.1.0 - grades centralizadas (padrao do app)
            Load += (sGrade, eGrade) => Apontamento.src.Model.GradeCentralizada.Aplica(this);
            InitializeComponent();
            //[2026-12-02 - RONALDO FAJAN] ajuda "?" (pedido do usuario: em todas as telas)
            global::Apontamento.src.Model.Ajuda.Instala(this, "APONTA_QTDE");
        }

        private void getUsuarios()
        {
            Controller con = new Controller();
            DataTable dt = con.GetUsuarios();

            cmbOperadores.ValueMember = "GRU_IN_CODIGO";
            cmbOperadores.DisplayMember = "GRU_ST_NOME";
            cmbOperadores.DataSource = dt;
            cmbOperadores.SelectedIndex = 0;

        }

        private void btnConfirmar_Click(object sender, EventArgs e)
        {
            Apontar();
        }

        //[2026-11-17 - RONALDO FAJAN] true = pode apontar. Falha na consulta nao impede o apontamento:
        //o aviso e so uma confirmacao, e a V2 continua com as travas dela.
        // [2026-11-17 - RONALDO FAJAN] Quanto ainda pode ser apontado na operacao,
        // com as mesmas travas da CCS_P_APONTA_ORDEM_APP_V2 (CCS_F_APT_SALDO_DISPONIVEL).
        // So informativo: em qualquer falha a linha fica escondida.
        private void MostraSaldoDisponivel()
        {
            lblSaldoDisponivel.Visible = false;
            try
            {
                Controller con = new Controller();
                DataTable dt = con.GetSaldoDisponivel(org, fil, ordem, seq, seq_operacao);
                if (dt == null || dt.Rows.Count == 0 || dt.Rows[0][0] == DBNull.Value)
                {
                    return;
                }
                decimal saldo = Convert.ToDecimal(dt.Rows[0][0]);
                lblSaldoDisponivel.Text = "Ainda pode apontar: " + saldo.ToString("N0");
                lblSaldoDisponivel.ForeColor = saldo > 0 ? System.Drawing.Color.DarkGreen : System.Drawing.Color.Firebrick;
                lblSaldoDisponivel.Visible = true;
            }
            catch (Exception)
            {
                lblSaldoDisponivel.Visible = false;
            }
        }

        private bool ConfirmaAvisoRefugo(Controller con)
        {
            DataTable dtAviso;
            try
            {
                dtAviso = con.ValidaAvisoRefugo(org, fil, ordem, seq, seq_operacao, txtQtde.Text, sys_guid);
            }
            catch (Exception)
            {
                return true;
            }

            if (dtAviso == null || dtAviso.Rows.Count == 0 || !dtAviso.Columns.Contains("RETORNO")
                || !dtAviso.Rows[0]["RETORNO"].ToString().Equals("AVISO"))
            {
                return true;
            }

            DataRow r = dtAviso.Rows[0];
            using (frmAvisoRefugo frm = new frmAvisoRefugo(ordem, operacao,
                       Numero(r, "QTDE_BOA"), Numero(r, "QTDE_REFUGO"), Numero(r, "QTDE_PERMITIDA")))
            {
                return frm.ShowDialog(this) == DialogResult.Yes;
            }
        }

        private static decimal Numero(DataRow r, string coluna)
        {
            if (!r.Table.Columns.Contains(coluna) || r[coluna] == DBNull.Value)
            {
                return 0;
            }
            try
            {
                return Convert.ToDecimal(r[coluna]);
            }
            catch (Exception)
            {
                return 0;
            }
        }

        private void Apontar()
        {
            try
            {
                if (falhaConsultaBanca)
                {
                    MessageBox.Show("Não foi possível consultar os dados de terceiros. Reabra a tela antes de apontar.", "Terceiros", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    return;
                }
                if (Convert.ToInt32(txtQtde.Text) >= 0)
                {
                   // if (MessageBox.Show("Deseja realmente apontar essa quantidade?", "Confirme", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
                   // {

                        /*  if (cmbOperadores.SelectedIndex <= -1)
                          {
                              MessageBox.Show("Informe o operador", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                              return;
                          }*/

                        if (string.IsNullOrEmpty(txtSenha.Text))
                        {
                            MessageBox.Show("Informe a senha", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                            return;
                        }

                        Controller con = new Controller();
                        DataTable dt = new DataTable();

                        //[2026-11-17 - RONALDO FAJAN] Quantidade boa + refugo acima do permitido: avisa e
                        //pede confirmacao (nao bloqueia). Vem antes da banca para nada ficar gravado se o
                        //operador voltar para corrigir.
                        if (!ConfirmaAvisoRefugo(con))
                        {
                            txtQtde.Focus();
                            txtQtde.SelectAll();
                            return;
                        }

                        //[2026-11-05 - RONALDO FAJAN] Remessa para terceiros exige a banca. Ela e
                        //gravada pendente nesta transacao (sys_guid) e a V2 confirma junto com o apontamento.
                        if (tipoTerceiro.Equals("REMESSA") && Convert.ToInt32(txtQtde.Text) > 0)
                        {
                            if (string.IsNullOrEmpty(txtBanca.Text.Trim()) || string.IsNullOrEmpty(txtBancaNome.Text.Trim()))
                            {
                                MessageBox.Show("Informe o fornecedor no campo \"Enviado a Banca\".", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                                tabControl1.SelectedTab = tabBanca;
                                txtBanca.Focus();
                                return;
                            }

                            if (falhaServicoBanca || cmbServicoBanca == null || cmbServicoBanca.SelectedIndex < 0)
                            {
                                MessageBox.Show("Selecione o serviço da remessa (ou \"SEM SERVIÇO ADICIONAL\"). O cadastro fica em Materiais / Customizações.", "Serviço", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                                tabControl1.SelectedTab = tabBanca;
                                return;
                            }
                            //[2026-11-30 - RONALDO FAJAN] Remessa precisa de valor: servico e/ou acabamento Resina/Strass.
                            if (falhaAcabBanca)
                            {
                                MessageBox.Show("Não foi possível consultar o acabamento Resina/Strass. Reabra a tela antes de apontar.", "Acabamento", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                                tabControl1.SelectedTab = tabBanca;
                                return;
                            }
                            string acabBanca = chkAcabBanca != null && chkAcabBanca.Checked ? "S" : "N";
                            if (Dec(cmbServicoBanca.SelectedValue) == 0 && acabBanca == "N")
                            {
                                MessageBox.Show("Selecione um serviço ou marque o acabamento Resina/Strass: a remessa ficaria sem valor.", "Serviço", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                                tabControl1.SelectedTab = tabBanca;
                                return;
                            }
                            DataTable dtBanca = con.PreparaServicoBanca(sys_guid, org, fil, ordem, seq_operacao, txtBanca.Text.Trim(), cmbServicoBanca.SelectedValue, acabBanca);
                            if (dtBanca == null || dtBanca.Rows.Count == 0 || !dtBanca.Rows[0][0].ToString().Equals("OK"))
                            {
                                string msgBanca = (dtBanca != null && dtBanca.Rows.Count > 0 && dtBanca.Columns.Count > 1)
                                    ? dtBanca.Rows[0][1].ToString()
                                    : "sem retorno do banco";
                                MessageBox.Show("Falha ao gravar a banca: " + msgBanca, "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
                                return;
                            }
                        }
                        //[2026-11-30 - RONALDO FAJAN] Retorno: grava a banca escolhida (pendente) e avisa
                        //quando a quantidade passa do saldo daquela banca (nao bloqueia).
                        if (tipoTerceiro.Equals("RETORNO") && bancasRetorno != null && bancasRetorno.Rows.Count > 0 && Convert.ToInt32(txtQtde.Text) > 0)
                        {
                            DataRowView bv = cmbBancaRetorno == null ? null : cmbBancaRetorno.SelectedItem as DataRowView;
                            if (bv == null)
                            {
                                MessageBox.Show("Esta remessa foi para mais de uma banca. Escolha a banca que está devolvendo.", "Banca", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                                tabControl1.SelectedTab = tabBanca;
                                return;
                            }
                            decimal saldoBanca = Dec(bv["SALDO"]);
                            if (Convert.ToInt32(txtQtde.Text) > saldoBanca)
                            {
                                if (MessageBox.Show("A quantidade (" + txtQtde.Text + ") passa do saldo da banca " + bv["BANCA"] + " (" + saldoBanca.ToString("N0") + " pç)." +
                                                    Environment.NewLine + Environment.NewLine + "Confirmar o retorno assim mesmo?", "Retorno acima do saldo",
                                                    MessageBoxButtons.YesNo, MessageBoxIcon.Warning, MessageBoxDefaultButton.Button2) != DialogResult.Yes)
                                {
                                    tabControl1.SelectedTab = tabBanca;
                                    return;
                                }
                            }
                            DataTable dtRet = con.PreparaRetornoBanca(sys_guid, org, fil, ordem, seq_operacao, bv["AGN_IN_CODIGO"]);
                            if (dtRet == null || dtRet.Rows.Count == 0 || !dtRet.Rows[0][0].ToString().Equals("OK"))
                            {
                                string msgRet = (dtRet != null && dtRet.Rows.Count > 0 && dtRet.Columns.Count > 1) ? dtRet.Rows[0][1].ToString() : "sem retorno do banco";
                                MessageBox.Show("Falha ao gravar a banca do retorno: " + msgRet, "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
                                return;
                            }
                        }
                        dt = con.ApontaOrdem(org, fil, ordem, seq, seq_operacao, txtQtde.Text,
                            //cmbOperadores.SelectedValue.ToString(), 
                            "0",
                            txtSenha.Text,
                            centro,
                            !cmbMaquina.Visible ? "N" : cmbMaquina.SelectedValue.ToString(),
                            sys_guid
                            );
                        if (!string.IsNullOrEmpty(dt.Rows[0][0].ToString()) && !dt.Rows[0][0].ToString().Equals("OK"))
                        {
                            MessageBox.Show("Falha ao realizar operação: " + dt.Rows[0][0].ToString() + ": " + dt.Rows[0][1].ToString(), "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
                        }
                        else
                        {
                            //MessageBox.Show("Operação realizada com sucesso!", "Informação", MessageBoxButtons.OK, MessageBoxIcon.Information);

                            // Verifica se deve imprimir etiqueta
                            if (chBoxImprimeEtiqueta.Checked)
                            {
                                try
                                {
                                    string qtde = txtQtde.Text.Trim();
                                    var formEtiqueta = new Apontamento.frmEtiqueta(ordem, "", qtde);
                                    formEtiqueta.ShowDialog(); // Modal para manter controle de foco
                                }
                                catch (Exception ex)
                                {
                                    MessageBox.Show("Erro ao imprimir etiqueta: " + ex.Message, "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
                                }
                            }

                            this.Close();


                        }
                   // }
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Falha ao realizar operação: " + ex.Message, "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
    }
}
