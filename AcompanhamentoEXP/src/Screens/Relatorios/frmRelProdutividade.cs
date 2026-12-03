using Apontamento.src.Model;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace AcompanhamentoEXP.src.Screens.Relatorios
{
    public partial class frmRelProdutividade : Form
    {
        public frmRelProdutividade()
        {
            InitializeComponent();
        }

        private void btnVisualizar_Click(object sender, EventArgs e)
        {
            string atividade;
            if (cmbAtividade.Text.Equals("Todas"))
            {
                atividade = "T";
            }else if (cmbAtividade.Text.Equals("Produtiva"))
            {
                atividade = "P";
            }
            else
            {
                atividade = "I";
            }

            string agrupamento;
            if (cmbAgrupamento.Text.Equals("Nenhum"))
            {
                agrupamento = "NA";
            }
            else if (cmbAgrupamento.Text.Equals("Centro de Trabalho"))
            {
                agrupamento = "MAQ";
            }
            else if (cmbAgrupamento.Text.Equals("Máquina"))
            {
                agrupamento = "CMAQ";
            }
            else
            {
                agrupamento = "CEL";
            }

            string agrupamentoS;
            if (cmbAgrupamentoS.Text.Equals("Ordem Operação"))
            {
                agrupamentoS = "OP";
            }
            else if (cmbAgrupamentoS.Text.Equals("Ordem"))
            {
                agrupamentoS = "ORD";
            }
            else if (cmbAgrupamentoS.Text.Equals("Produto"))
            {
                agrupamentoS = "PRO";
            }
            else if (cmbAgrupamentoS.Text.Equals("Detalhamento"))
            {
                agrupamentoS = "DET";
            }
            else if (cmbAgrupamentoS.Text.Equals("Máquina"))
            {
                agrupamentoS = "CMAQ";
            }
            else if (cmbAgrupamentoS.Text.Equals("Centro de Trabalho"))
            {
                agrupamentoS = "MAQ";
            }
            else if (cmbAgrupamentoS.Text.Equals("Operador"))
            {
                agrupamentoS = "OPD";
            }
            else
            {
                agrupamentoS = "NA";
            }


            frmRelatorio frm = new frmRelatorio();
            frm.report = "CCS_POSICAO_REALIZADO.rpt";

            /*StringDictionary param_val = new StringDictionary();
            param_val.Add("PRO_ST_ALTERNATIVO", txtAlternativo.Text);
            param_val.Add("DATA_INI", dtIni.Text);
            param_val.Add("DATA_FIN", dtFim.Text);
            param_val.Add("MAQ_IN_CODIGO", txtCT.Text);
            param_val.Add("AGRUPAMENTO", agrupamento);
            param_val.Add("TIPO_ATIVIDADE", atividade);
            param_val.Add("PRO_IN_CODIGO", txtProduto.Text);
            param_val.Add("ORG_IN_CODIGO", "10");
            param_val.Add("FIL_IN_CODIGO", "100");
            param_val.Add("EXIBE_DETALHES", cbDetalhes.Checked ? "S" : "N");
            param_val.Add("ORD_IN_CODIGO", txtOrdem.Text);
            param_val.Add("AGRUPAMENTO_PRINCIPAL", agrupamentoS);
            param_val.Add("TURNO", txtTurno.Text);
            param_val.Add("EXIBE_OPERADOR", cbOperador.Checked ? "S" : "N");
            param_val.Add("EXIBE_OBS", cbObservacoes.Checked ? "S" : "N");
            param_val.Add("CEL_IN_CODIGO", txtSetor.Text);*/

            List<string> parametros = new List<string>();
            List<object> valores = new List<object>();

            parametros.Add("PRO_ST_ALTERNATIVO");
            parametros.Add("DATA_INI");
            parametros.Add("DATA_FIN");
            parametros.Add("MAQ_IN_CODIGO");
            parametros.Add("AGRUPAMENTO_PRINCIPAL");
            parametros.Add("TIPO_ATIVIDADE");
            parametros.Add("PRO_IN_CODIGO");
            parametros.Add("ORG_IN_CODIGO");
            parametros.Add("FIL_IN_CODIGO");
            parametros.Add("EXIBE_DETALHES");
            parametros.Add("ORD_IN_CODIGO");
            parametros.Add("AGRUPAMENTO");
            parametros.Add("TURNO");
            parametros.Add("EXIBE_OPERADOR");
            parametros.Add("EXIBE_OBS");
            parametros.Add("CEL_IN_CODIGO");

            valores.Add(txtAlternativo.Text);
            valores.Add(Convert.ToDateTime(dtIni.Text).ToString("dd/MM/yyyy")); 
            valores.Add(Convert.ToDateTime(dtFim.Text).ToString("dd/MM/yyyy")); 
            valores.Add(txtCT.Text);
            valores.Add(agrupamento);
            valores.Add(atividade);
            valores.Add(txtProduto.Text);
            valores.Add("10");
            valores.Add("100");
            valores.Add(cbDetalhes.Checked ? "S" : "N");
            valores.Add(txtOrdem.Text);
            valores.Add(agrupamentoS);
            valores.Add(txtTurno.Text);
            valores.Add(cbOperador.Checked ? "S" : "N");
            valores.Add(cbObservacoes.Checked ? "S" : "N");
            valores.Add(txtSetor.Text);




            frm.parametros = parametros;
            frm.valores = valores;
            frm.Show();


        }

        private void txtSetor_DragLeave(object sender, EventArgs e)
        {
            
        }

        private void txtProduto_Leave(object sender, EventArgs e)
        {
            if (!txtProduto.Text.Equals("") && !txtProduto.Text.Equals("0"))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getProduto(txtProduto.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    //lblProduto.Text = dt.Rows[0]["Produto"].ToString();
                }
                else
                {
                    MessageBox.Show($"Produto da código [{txtProduto.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    txtProduto.Text = "0";
                }
            }
            else
            {
                txtProduto.Text = "0";
            }
        }

        private void btnProduto_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_PRODUTO";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtProduto.Text = result[0].ToString();
            }
        }

        private void btnSetor_Click(object sender, EventArgs e)
        {
            frmBusca frm = new frmBusca();
            frm.procedure = "P_GET_SETOR";
            frm.ShowDialog();
            var result = frm.result;
            if (result.Count > 0)
            {
                txtSetor.Text = result[0].ToString();
            }
        }

        private void txtSetor_Leave(object sender, EventArgs e)
        {
            if (!txtSetor.Text.Equals("") && !txtSetor.Text.Equals("0"))
            {
                Controller con = new Controller();
                DataTable dt = new DataTable();
                dt = con.getSetores(txtSetor.Text);
                if (dt != null && dt.Rows.Count > 0)
                {
                    //lblProduto.Text = dt.Rows[0]["Produto"].ToString();
                }
                else
                {
                    MessageBox.Show($"Setor de código [{txtSetor.Text}] não existe!", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    txtSetor.Text = "0";
                }
            }
            else
            {
                txtSetor.Text = "0";
            }
        }
    }
}
