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

namespace Apontamento.src.Screens.Relatorios
{
    public partial class frmApontaOrdemBarras : Form
    {
        public string ordem, centro, operacao, inicio, fim, operador, org, fil, seq, seq_operacao;



        private void frmApontaOrdemBarras_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Escape)
            {
                this.Close();
            }
        }

        private void label4_Click(object sender, EventArgs e)
        {

        }

        private void cmbMaquina_KeyUp(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                txtSenha.Focus();
            }
        }

        private void textBox1_TextChanged(object sender, EventArgs e)
        {

        }

        private void cmbTipo_KeyUp(object sender, KeyEventArgs e)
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
        }

        private void txtSenha_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                ApontarCodigoBarras();
            }
        }

        private void btnConfirmar_Click(object sender, EventArgs e)
        {
            ApontarCodigoBarras();
        }

        private void ApontarCodigoBarras()
        {
            try
            {
                string codigo = codigoDeBarras.Text.Trim();

                if (codigo.Length < 7)
                {
                    MessageBox.Show("Código de barras inválido. Mínimo 7 caracteres.", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    return;
                }

                string org = "10";
                string fil = "900";
                string seq = "1";

                // Quebra o código: ex: 5140058
                string ordemLida = codigo.Substring(0, codigo.Length - 4);
                string seq_operacao = codigo.Substring(codigo.Length - 4, 3);
                string tipoLido = codigo.Last().ToString();


                string tipoApt;
                if (tipoLido == "8")
                {
                    tipoApt = "INI";
                }
                else if (tipoLido == "9")
                {
                    tipoApt = "FIM";
                }
                else
                {
                    MessageBox.Show("Código de barras inválido: final deve ser 8 (início) ou 9 (fim)", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    return;
                }

                

                if (string.IsNullOrEmpty(txtSenha.Text))
                {
                    MessageBox.Show("Informe a senha", "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    return;
                }

                Controller con = new Controller();
                DataTable dt = con.ApontaOrdemCodigoBarras(
                    org,
                    fil,
                    ordemLida,
                    seq,
                    seq_operacao,
                    tipoApt,
                    centro,
                    !cmbMaquina.Visible ? "N" : cmbMaquina.SelectedValue.ToString(),
                    operacao,
                    cmbOperadores.SelectedValue.ToString() ,
                    //"0",
                    txtSenha.Text
                );

                if (dt.Rows[0]["RETORNO"].ToString() == "ERRO")
                {
                    MessageBox.Show(dt.Rows[0]["MSG"].ToString(), "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                }
                else
                {
                    //MessageBox.Show(dt.Rows[0]["MSG"].ToString(), "Informação", MessageBoxButtons.OK, MessageBoxIcon.Information);
                    this.Close();
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Erro: " + ex.Message, "Atenção", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            }
        }


        public frmApontaOrdemBarras()
        {
            InitializeComponent();
            //[2026-12-02 - RONALDO FAJAN] ajuda "?" (pedido do usuario: em todas as telas)
            global::Apontamento.src.Model.Ajuda.Instala(this, "APONTA_BARRAS");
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

        private void getMaquinas()
        {
            lblMaquina.Visible = false;
            cmbMaquina.Visible = false;
            cmbMaquina.Items.Clear();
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

        private void frmApontaOrdemBarras_Shown(object sender, EventArgs e)
        {
            this.KeyPreview = true;
            getMaquinas();
            cmbTipo.SelectedValue = 0;
            getUsuarios();
            txtSenha.Text = "";
            lblOrdem.Text = "Ordem: " + ordem;
            lblOperacao.Text = "Operação: " + operacao;
            lblInicio.Text = "Início: " + inicio;
            lblFim.Text = "Fim: " + fim;
            if (!string.IsNullOrEmpty(operador))
            {
                cmbOperadores.SelectedValue = operador;
            }

        }


        //private void textBox1_KeyDown(object sender, KeyEventArgs e)
        //{
        //    if (e.KeyCode == Keys.Enter)
        //    {
        //        string codigo = codigoDeBarras.Text.Trim();
        //        if (codigo.Length < 8)
        //        {
        //            MessageBox.Show("Código inválido");
        //            return;
        //        }

        //        // Exemplo: 5140058 = ordem:514, seq:005, tipo:8
        //        string ordemLida = codigo.Substring(0, codigo.Length - 4);           // 514
        //        string seqLida = codigo.Substring(codigo.Length - 4, 3);             // 005
        //        string tipoLido = codigo.Last().ToString();                          // 8 ou 9

        //        this.ordem = ordemLida;
        //        this.seq = seqLida;
        //        this.seq_operacao = seqLida;   // Assumindo que é o mesmo valor
        //        this.cmbTipo.Text = tipoLido == "8" ? "INÍCIO" : "FIM";

        //        ApontarCodigoBarras();
        //    }
        //}


        private void textBox1_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Enter)
            {
                // 1. Evita o "ding" do Windows e previne que o Enter selecione o texto ou mude de linha
                e.SuppressKeyPress = true;
                e.Handled = true;

                string codigoAtual = codigoDeBarras.Text.Trim();

                // 2. Lógica de "Acumular":
                // Se o tamanho for menor que o mínimo esperado (ex: 8), assumimos que o leitor
                // enviou um "Enter" no meio da leitura (split scan) ou ainda está digitando.
                if (codigoAtual.Length < 8)
                {
                    // Garante que o cursor fique no final do texto para receber os próximos números (0058)
                    codigoDeBarras.SelectionStart = codigoDeBarras.Text.Length;

                    // Retorna silenciosamente. NÃO mostre MessageBox aqui.
                    // Isso permite que o resto do código de barras seja digitado no campo.
                    return;
                }

                // 3. Se chegou aqui, temos o tamanho completo (20380058). Pode processar.
                // Exemplo: 5140058 = ordem:514, seq:005, tipo:8 (ajuste conforme sua lógica real)

                // Dica: Sua lógica original de substring pode precisar de ajuste se o tamanho total mudar.
                // Baseado no seu exemplo de 8 dígitos:
                if (codigoAtual.Length >= 8)
                {
                    try
                    {
                        // Proteção para não quebrar se a lógica de substring falhar
                        string ordemLida = codigoAtual.Substring(0, codigoAtual.Length - 4);
                        string seqLida = codigoAtual.Substring(codigoAtual.Length - 4, 3);
                        string tipoLido = codigoAtual.Last().ToString();

                        this.ordem = ordemLida;
                        this.seq = seqLida;
                        this.seq_operacao = seqLida;
                        this.cmbTipo.Text = tipoLido == "8" ? "INÍCIO" : "FIM";

                        ApontarCodigoBarras();
                    }
                    catch
                    {
                        // Só mostre erro se realmente falhar o processamento, não na validação de tamanho
                        MessageBox.Show("Formato do código incorreto.", "Erro");
                        codigoDeBarras.Clear();
                    }
                }
            }
        }


    }
}
