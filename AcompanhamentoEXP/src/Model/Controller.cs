using AcompanhamentoEXP.src.Model;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.IO;


namespace Apontamento.src.Model
{
    partial class Controller
    {
        public string RetornaUsuario(string pUSU_ST_NOME, string pUSU_ST_SENHA)
        {
            string sValor = "0";
            try
            {
                Conexao con = new Conexao();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();
                //Limpa Parâmetros
                parametros.Clear(); valores.Clear();
                //Adiciona Parâmetros
                parametros.Add("pUSU_ST_NOME"); valores.Add(pUSU_ST_NOME.ToString());
                parametros.Add("pUSU_ST_SENHA"); valores.Add(pUSU_ST_SENHA.ToString());


                DataTable dt = new DataTable();
                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_VALIDA_USUARIO_MEGA", parametros, valores);

                sValor = dt.Rows[0]["ERRO"].ToString();
                Usuario.Id = Convert.ToInt32(dt.Rows[0]["USU_IN_CODIGO"].ToString());
                Usuario.Nome = dt.Rows[0]["USU_ST_NOME"].ToString();

                return sValor;
            }
            catch (Exception ex)
            {
                throw;
            }

        }

        public static class ConfigHelper
        {
            private static string filePath = @"C:\CCSTecno\site.txt"; // Caminho do arquivo

            public static string GetSiteValue_naousar(string parametro = "SITE")
            {
                if (!File.Exists(filePath))
                    throw new FileNotFoundException("Arquivo de configuração não encontrado: " + filePath);

                foreach(var linha in File.ReadLines(filePath))
                {
                    if (linha.StartsWith("SITE:") && parametro.Equals("SITE"))
                    {
                        string[] parts = linha.Split(':'); // Divide no ":"
                        if (parts.Length > 1)
                        {
                            string number = parts[1].Trim().Split(' ')[0]; // Obtém apenas o número antes dos comentários
                            if (number == "1")
                                return "PVAL";
                            else if (number == "2")
                                return "PVPOR";
                        }
                    }
                    else if (linha.StartsWith("LOGIN:") && parametro.Equals("LOGIN"))
                    {
                        string[] parts = linha.Split(':'); // Divide no ":"
                        if (parts.Length > 1)
                        {
                            return parts[1].Trim().Split(' ')[0]; // RETORNA O VALOR
                        }
                    }
                    else if (linha.StartsWith("ORDENS_FILA:") && parametro.Equals("ORDENS_FILA"))
                    {
                        string[] parts = linha.Split(':'); // Divide no ":"
                        if (parts.Length > 1)
                        {
                            return parts[1].Trim().Split(' ')[0]; // RETORNA O VALOR
                        }
                    }
                }

                if (parametro.Equals("ORDENS_FILA") || parametro.Equals("LOGIN"))
                {
                    // significa que nao achou o parametro no arquivo txt, retorna negativo
                    return "N";
                }

                //string line = File.ReadAllText(filePath).Trim(); // Lê a linha inteira
               /* if (line.StartsWith("SITE:") && parametro.Equals("SITE"))
                {
                    string[] parts = line.Split(':'); // Divide no ":"
                    if (parts.Length > 1)
                    {
                        string number = parts[1].Trim().Split(' ')[0]; // Obtém apenas o número antes dos comentários
                        if (number == "1")
                            return "PVAL";
                        else if (number == "2")
                            return "PVPOR";
                    }
                }else if (line.StartsWith("ORDENS_FILA:") && parametro.Equals("ORDENS_FILA"))
                {
                    string[] parts = line.Split(':'); // Divide no ":"
                    if (parts.Length > 1)
                    {
                        return parts[1].Trim().Split(' ')[0]; // RETORNA O VALOR
                        
                    }
                }*/

                throw new Exception("Formato inválido no arquivo site.txt.");
            }

            /// <summary>
            /// [2026-09-03 - RONALDO FAJAN] Antes, sem o arquivo de configuracao a lista vinha
            /// com o texto "Nenhuma impressora encontrada" como se fosse uma impressora: o
            /// operador clicava em imprimir e so recebia "Erro ao enviar para impressora".
            /// Agora, na falta do arquivo, caimos nas impressoras instaladas no Windows.
            /// </summary>
            public static List<string> GetImpressorasDisponiveis()
            {
                string arqImpressoras = @"C:\CCSTecno\impressoras.txt";

                if (File.Exists(arqImpressoras))
                {
                    List<string> doArquivo = File.ReadAllLines(arqImpressoras)
                                                 .Select(line => line.Trim())
                                                 .Where(line => !string.IsNullOrWhiteSpace(line))
                                                 .ToList();
                    if (doArquivo.Count > 0)
                    {
                        return doArquivo;
                    }
                }

                List<string> instaladas = new List<string>();
                foreach (string p in System.Drawing.Printing.PrinterSettings.InstalledPrinters)
                {
                    instaladas.Add(p);
                }

                if (instaladas.Count == 0)
                {
                    instaladas.Add(TEXTO_SEM_IMPRESSORA);
                }

                return instaladas;
            }

            /// <summary>Texto exibido quando nao ha nenhuma impressora para escolher.</summary>
            public const string TEXTO_SEM_IMPRESSORA = "Nenhuma impressora encontrada";





        }


        public DataTable GetSetoresCentros(string selecione)
        {
            try
            {

                // Obtém o valor do arquivo site.txt

                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                // Passa o valor correto para a procedure
                parametros.Add("PSELECIONE"); valores.Add(selecione);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_SETORES_CENTROS", parametros, valores);
                return dt;
            }catch(Exception ex)
            {
                throw ex;
            }
        }
        
        public DataTable GetCentros(string selecione, string setor)
        {
            try
            {

                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                // Passa o valor correto para a procedure
                parametros.Add("PSELECIONE"); valores.Add(selecione);
                parametros.Add("PSETOR"); valores.Add(setor);


                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_CENTROS", parametros, valores);
                return dt;
            }catch(Exception ex)
            {
                throw ex;
            }
        }





        public DataTable GetOperacoes(string centro)
        {
            try
            {

                // Obtém o valor do arquivo site.txt
                //string siteSelecionado = ConfigHelper.GetSiteValue();

                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                // Passa o valor correto para a procedure
                //parametros.Add("PSITE"); valores.Add(siteSelecionado);

                parametros.Add("pCENTRO"); valores.Add(centro);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_OPERACOES", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable GetOperacoesOrdem(string ordem)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pORDEM"); valores.Add(ordem);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_OPERACOES_ORDEM", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex; 
            }
        }
        public DataTable GetCiclosOrdem(string org, string seq, string fil, string ordem, string sequencia_oper, string centro)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pORG"); valores.Add(org);
                parametros.Add("pSEQ"); valores.Add(seq);
                parametros.Add("pFIL"); valores.Add(fil);
                parametros.Add("pORDEM"); valores.Add(ordem);
                parametros.Add("pSEQOPERACAO"); valores.Add(sequencia_oper);
                parametros.Add("pCENTRO"); valores.Add(centro);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_CICLOS_ORDEM", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex; 
            }
        }

        public DataTable ApontaOrdem(string org, string fil, string ordem, string seq, string seqOperacao, string qtde, string operador, string senha, string centro, string maquina, string sys_guid = "")
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("PORG_IN_CODIGO"); valores.Add(Convert.ToInt32(org));
                parametros.Add("PFIL_IN_CODIGO"); valores.Add(Convert.ToInt32(fil));
                parametros.Add("PORD_IN_CODIGO"); valores.Add(Convert.ToInt32(ordem));
                parametros.Add("PORD_SEQ_IN_CODIGO"); valores.Add(Convert.ToInt32(seq));
                parametros.Add("PPFL_IN_SEQOPERACAO"); valores.Add(Convert.ToInt32(seqOperacao));
                parametros.Add("PQUANTIDADE"); valores.Add(Convert.ToInt32(qtde));
                parametros.Add("PTIPO_OPERACAO"); valores.Add("APT");
                parametros.Add("PUSUARIO"); valores.Add(Usuario.Id);
                parametros.Add("POPERADOR"); valores.Add(operador);
                parametros.Add("PSENHA"); valores.Add(senha);
                parametros.Add("pSYS_GUID"); valores.Add(sys_guid);
               // parametros.Add("PCENTRO"); valores.Add(centro);
               // parametros.Add("PMAQUINA"); valores.Add(maquina);

                dt = con.GetProcedure("CCS_P_APONTA_ORDEM_APP_V2", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        //[2026-11-17 - RONALDO FAJAN] Antes da V2: diz se quantidade boa + refugo pendente da
        //transacao (sys_guid) passa do permitido na operacao. RETORNO = 'AVISO' pede confirmacao.
        public DataTable ValidaAvisoRefugo(string org, string fil, string ordem, string seq, string seqOperacao, string qtde, string sys_guid)
        {
            Conexao con = new Conexao();
            List<string> parametros = new List<string>();
            List<object> valores = new List<object>();

            parametros.Add("pORG");         valores.Add(Convert.ToInt32(org));
            parametros.Add("pFILIAL");      valores.Add(Convert.ToInt32(fil));
            parametros.Add("pORDEM");       valores.Add(Convert.ToInt32(ordem));
            parametros.Add("pSEQ");         valores.Add(Convert.ToInt32(seq));
            parametros.Add("pSEQOPERACAO"); valores.Add(Convert.ToInt32(seqOperacao));
            parametros.Add("pQUANTIDADE");  valores.Add(Convert.ToInt32(qtde));
            parametros.Add("pSYS_GUID");    valores.Add(sys_guid);

            return con.GetProcedure("CCS_P_APT_AVISO_QTDE_REFUGO", parametros, valores);
        }

        // [2026-11-17 - RONALDO FAJAN] Desfazer apontamento (frmDesfazerApontamento)
        public DataTable GetChaveOrdem(string ordem)
        {
            Conexao con = new Conexao();
            string sql = "SELECT ORG_IN_CODIGO, FIL_IN_CODIGO, ORD_SEQ_IN_CODIGO FROM MEGA.PRO_ORDENS"
                       + " WHERE ORG_TAB_IN_CODIGO = 53 AND ORD_TAB_IN_CODIGO = 218 AND ORD_IN_CODIGO = "
                       + Convert.ToInt32(ordem) + " AND ROWNUM = 1";
            return con.GetDataTable(sql);
        }

        public DataTable GetApontamentosDesfazer(string org, string fil, string ordem, string seq)
        {
            Conexao con = new Conexao();
            List<string> parametros = new List<string>();
            List<object> valores = new List<object>();
            parametros.Add("pORG");    valores.Add(Convert.ToInt32(org));
            parametros.Add("pFILIAL"); valores.Add(Convert.ToInt32(fil));
            parametros.Add("pORDEM");  valores.Add(Convert.ToInt32(ordem));
            parametros.Add("pSEQ");    valores.Add(Convert.ToInt32(seq));
            return con.GetProcedure("CCS_P_APT_DESFAZER_LISTA", parametros, valores);
        }

        public DataTable DesfazerApontamento(string org, string fil, string ordem, string seq, string apo, string senha, string motivo)
        {
            Conexao con = new Conexao();
            List<string> parametros = new List<string>();
            List<object> valores = new List<object>();
            parametros.Add("pORG");     valores.Add(Convert.ToInt32(org));
            parametros.Add("pFILIAL");  valores.Add(Convert.ToInt32(fil));
            parametros.Add("pORDEM");   valores.Add(Convert.ToInt32(ordem));
            parametros.Add("pSEQ");     valores.Add(Convert.ToInt32(seq));
            parametros.Add("pAPO");     valores.Add(Convert.ToInt32(apo));
            parametros.Add("pSENHA");   valores.Add(senha);
            parametros.Add("pMOTIVO");  valores.Add(motivo);
            parametros.Add("pUSUARIO"); valores.Add(Usuario.Id);
            parametros.Add("pSIMULAR"); valores.Add("N");
            return con.GetProcedure("CCS_P_APT_DESFAZER", parametros, valores);
        }

        // [2026-11-17 - RONALDO FAJAN] saldo que ainda pode ser apontado (mesmas travas da V2)
        public DataTable GetSaldoDisponivel(string org, string fil, string ordem, string seq, string seqOperacao)
        {
            Conexao con = new Conexao();
            string sql = "SELECT MEGA.CCS_F_APT_SALDO_DISPONIVEL("
                       + Convert.ToInt32(org) + ", " + Convert.ToInt32(fil) + ", "
                       + Convert.ToInt32(seq) + ", " + Convert.ToInt32(ordem) + ", "
                       + Convert.ToInt32(seqOperacao) + ") AS SALDO FROM DUAL";
            return con.GetDataTable(sql);
        }

        public DataTable ApontaOrdemTempo(string org, string fil, string ordem, string seq, string seqOperacao, string tipo, string centro, string maquina, string operacao, string operador, string senha)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("PORG_IN_CODIGO"); valores.Add(Convert.ToInt32(org));
                parametros.Add("PFIL_IN_CODIGO"); valores.Add(Convert.ToInt32(fil));
                parametros.Add("PORD_IN_CODIGO"); valores.Add(Convert.ToInt32(ordem));
                parametros.Add("PORD_SEQ_IN_CODIGO"); valores.Add(Convert.ToInt32(seq));
                parametros.Add("PPFL_IN_SEQOPERACAO"); valores.Add(Convert.ToInt32(seqOperacao));
                parametros.Add("PTIPO_OPERACAO"); valores.Add(tipo);
                parametros.Add("PUSUARIO"); valores.Add(Usuario.Id);
                parametros.Add("pOPERADOR"); valores.Add(operador);
                parametros.Add("pCENTRO"); valores.Add(centro);
                parametros.Add("pMAQUINA"); valores.Add(maquina);
                parametros.Add("pOPERACAO"); valores.Add(operacao);
                parametros.Add("pSENHA"); valores.Add(senha);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_APONTA_ORDEM_APP", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable ApontaOrdemCodigoBarras(string org, string fil, string ordem, string seq, string seqOperacao, string tipo, string centro, string maquina, string operacao, string operador, string senha)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("PORG_IN_CODIGO"); valores.Add(Convert.ToInt32(org));
                parametros.Add("PFIL_IN_CODIGO"); valores.Add(Convert.ToInt32(fil));
                parametros.Add("PORD_IN_CODIGO"); valores.Add(Convert.ToInt32(ordem));
                parametros.Add("PORD_SEQ_IN_CODIGO"); valores.Add(Convert.ToInt32(seq));
                parametros.Add("PPFL_IN_SEQOPERACAO"); valores.Add(Convert.ToInt32(seqOperacao));
                parametros.Add("PTIPO_OPERACAO"); valores.Add(tipo);
                parametros.Add("PUSUARIO"); valores.Add(Usuario.Id);
                parametros.Add("pOPERADOR"); valores.Add(operador);
                parametros.Add("pCENTRO"); valores.Add(centro);
                parametros.Add("pMAQUINA"); valores.Add(maquina);
                parametros.Add("pOPERACAO"); valores.Add(operacao);
                parametros.Add("pSENHA"); valores.Add(senha);

                    dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_APONTA_ORDEM_APP_BARRAS", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }


        public DataTable ApontaSubProduto(string ordem, string seqOperacao, string produto, 
            string qtde, string operacao, string id, bool refugo, string ocorrencia, string sys_guid)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();


                parametros.Add("PORD_IN_CODIGO"); valores.Add(Convert.ToInt32(ordem));
                parametros.Add("PPFL_IN_SEQOPERACAO"); valores.Add(Convert.ToInt32(seqOperacao));
                parametros.Add("pPRODUTO"); valores.Add(produto);
                parametros.Add("PQUANTIDADE"); valores.Add(qtde);
                parametros.Add("pREFUGO"); valores.Add(refugo ? "S" : "N");
                parametros.Add("PUSUARIO"); valores.Add(Usuario.Id);
                parametros.Add("pTIPO"); valores.Add(operacao);
                parametros.Add("pID"); valores.Add(id);
                parametros.Add("pOCORRENCIA"); valores.Add(ocorrencia);
                parametros.Add("pSYS_GUID"); valores.Add(sys_guid);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_CRUD_SUB_PRODUTO", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable ConsultaApontamentosSub(string ordem, string seqOperacao, string sysGuid)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();


                parametros.Add("PORD_IN_CODIGO"); valores.Add(Convert.ToInt32(ordem));
                parametros.Add("PPFL_IN_SEQOPERACAO"); valores.Add(Convert.ToInt32(seqOperacao));
                parametros.Add("PSYS_GUID"); valores.Add(sysGuid);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_APONTAMENTOS_SUB", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }


        public DataTable EncerraOrdem(string org, string fil, string ordem, string seq, string seqOperacao, string operador, string senha)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("PORG_IN_CODIGO");       valores.Add(org);
                parametros.Add("PFIL_IN_CODIGO");       valores.Add(fil);
                parametros.Add("PORD_IN_CODIGO");       valores.Add(ordem);
                parametros.Add("PORD_SEQ_IN_CODIGO");   valores.Add(seq);
                parametros.Add("PPFL_IN_SEQOPERACAO");  valores.Add(seqOperacao);
                parametros.Add("PQUANTIDADE");          valores.Add(0);
                parametros.Add("PTIPO_OPERACAO");       valores.Add("ENC");
                parametros.Add("PUSUARIO");             valores.Add(Usuario.Id);
                parametros.Add("POPERADOR");            valores.Add(operador);
                parametros.Add("PSENHA");               valores.Add(senha);
                parametros.Add("pSYS_GUID");            valores.Add("");

                dt = con.GetProcedure("CCS_P_APONTA_ORDEM_APP_V2", parametros, valores);
                return dt; 
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable GetOrdensFila(string centro, string operacao, string ordem, string produto, string cor)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pCENTRO"); valores.Add(centro);
                parametros.Add("pOPERACAO"); valores.Add(operacao);
                parametros.Add("pORDEM"); valores.Add(ordem);
                parametros.Add("pPRODUTO"); valores.Add(produto);
                parametros.Add("pCOR"); valores.Add(cor);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_ORDENS_FILA", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable GetOrdensEncerradas(string dtIni, string dtFim, string ordem, string produto)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pDTINI"); valores.Add(dtIni);
                parametros.Add("pDTFIM"); valores.Add(dtFim);
                parametros.Add("pORDEM"); valores.Add(ordem);
                parametros.Add("pPRODUTO"); valores.Add(produto);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_ORDENS_ENCERRADAS", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }
          public DataTable GetOrdensApontadas(string dtIni, string dtFim, string ordem, string pedido, string produto, string operador, string setor, string centro)
        {
            //dtAptIni.Text, dtAptFim.Text, txtAptOrdem.Text, txtAptPedido.Text, txtAptProduto.Text, txtAptOperador.Text, cmbAptSetor.SelectedValue.ToString(), cmbAptCentroTrabalho.SelectedValue.ToString() );
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pDTINI"); valores.Add(dtIni);
                parametros.Add("pDTFIM"); valores.Add(dtFim);
                parametros.Add("pORDEM"); valores.Add(ordem);
                parametros.Add("pPEDIDO"); valores.Add(pedido);
                parametros.Add("pPRODUTO"); valores.Add(produto);
                parametros.Add("pOPERADOR"); valores.Add(operador);
                parametros.Add("pSETOR"); valores.Add(setor);
                parametros.Add("pCENTRO"); valores.Add(centro);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_ORDENS_APONTADAS", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        /// <summary>
        /// [2026-09-08 - RONALDO FAJAN] Resumo da aba Ordens Apontadas: ciclos planejados
        /// (ordens abertas no periodo) x ciclos produzidos (apontados no periodo) e o
        /// atraso (ciclos ainda nao apontados de ordens abertas ha mais de um dia).
        /// Recebe os mesmos filtros da grid para o painel andar junto com ela.
        /// </summary>
        public DataTable GetResumoApontadas(string dtIni, string dtFim, string ordem, string pedido, string produto, string operador, string setor, string centro)
        {
            try
            {
                Conexao con = new Conexao();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pDTINI"); valores.Add(dtIni);
                parametros.Add("pDTFIM"); valores.Add(dtFim);
                parametros.Add("pORDEM"); valores.Add(ordem);
                parametros.Add("pPEDIDO"); valores.Add(pedido);
                parametros.Add("pPRODUTO"); valores.Add(produto);
                parametros.Add("pOPERADOR"); valores.Add(operador);
                parametros.Add("pSETOR"); valores.Add(setor);
                parametros.Add("pCENTRO"); valores.Add(centro);

                return con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_RESUMO_APONTADAS", parametros, valores);
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable GetConsultaEstoque(string almoxarifado, string localizacao, string produto)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pALM"); valores.Add(almoxarifado);
                parametros.Add("pLOC"); valores.Add(localizacao);
                parametros.Add("pPRODUTO"); valores.Add(produto);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_CONSULTA_ESTOQUE", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable GetRessuprimento(string produto, string demanda)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pPRODUTO"); valores.Add(produto);
                parametros.Add("pDEMANDA"); valores.Add(demanda);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_RESUPRIMENTOS", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable GetProdutividade(string dtIni, string dtFim, string centro, string celula, string ordem)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pDTINI"); valores.Add(dtIni);
                parametros.Add("pDTFIM"); valores.Add(dtFim);
                parametros.Add("pCENTRO"); valores.Add(centro);
                parametros.Add("pCELULA"); valores.Add(celula);
                parametros.Add("pORDEM"); valores.Add(ordem);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_PRODUTIVIDADE", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable GetParadas(string dtIni, string dtFim, string centro, string celula)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pDTINI"); valores.Add(dtIni);
                parametros.Add("pDTFIM"); valores.Add(dtFim);
                parametros.Add("pCENTRO"); valores.Add(centro);
                parametros.Add("pCELULA"); valores.Add(celula);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_PARADAS", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }


        public DataTable GetConsultaKardex(string dtIni, string dtFim, string documento, string almoxarifado, string localizacao, string produto)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pDTINI"); valores.Add(dtIni);
                parametros.Add("pDTFIM"); valores.Add(dtFim);
                parametros.Add("pDOCUMENTO"); valores.Add(documento);
                parametros.Add("pALM"); valores.Add(almoxarifado);
                parametros.Add("pLOC"); valores.Add(localizacao);
                parametros.Add("pPRODUTO"); valores.Add(produto);
                parametros.Add("pUSUARIO"); valores.Add(Usuario.Id);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_CONSULTA_KARDEX", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable GetConsultaMovimentos(string dtIni, string dtFim, string almoxarifado, string localizacao, string produto, string edsd)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pDTINI"); valores.Add(dtIni);
                parametros.Add("pDTFIM"); valores.Add(dtFim);
                parametros.Add("pALM"); valores.Add(almoxarifado);
                parametros.Add("pLOC"); valores.Add(localizacao);
                parametros.Add("pPRODUTO"); valores.Add(produto);
                parametros.Add("pEDSD"); valores.Add(edsd);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_CONSULTA_MOVIMENTOS", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }



        public DataTable MovimentaEstoque(string almoxarifadoOri, string localizacaoOri, string almoxarifadoDest, string localizacaoDest, string produto, string qtde, string obs)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pOPERACAO");   valores.Add(14);
                parametros.Add("pFILIAL");     valores.Add(100);
                parametros.Add("pPRODUTO");    valores.Add(produto);
                parametros.Add("pAMX_ORI");    valores.Add(almoxarifadoOri);
                parametros.Add("pLOC_ORI");    valores.Add(localizacaoOri);
                parametros.Add("pAMX_DES");    valores.Add(almoxarifadoDest);
                parametros.Add("pLOC_DES");    valores.Add(localizacaoDest);
                parametros.Add("pDOCUMENTO");  valores.Add(0);
                parametros.Add("pQUANTIDADE"); valores.Add(qtde);
  
                parametros.Add("pOBSERVACAO"); valores.Add(obs);
                parametros.Add("pUSUARIO"); valores.Add(Usuario.Id);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_MOVIMENTA_ESTOQUE", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        /// <param name="mostrarCumpridas">
        /// [2026-09-03 - RONALDO FAJAN] true chama a casca que devolve tambem as operacoes
        /// ja cumpridas (checkbox "Ocultar cumpridas" desmarcado na tela). As duas cascas
        /// tem a mesma assinatura porque o webservice liga os parametros por posicao.
        /// </param>
        public DataTable GetOrdensAbertas(string centro, string operacao, string ordem, string produto, string cor, bool mostrarCumpridas = false)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pCENTRO"); valores.Add(centro);
                parametros.Add("pOPERACAO"); valores.Add(operacao);
                parametros.Add("pORDEM"); valores.Add(ordem);
                parametros.Add("pPRODUTO"); valores.Add(produto);
                parametros.Add("pCOR"); valores.Add(cor);

                dt = con.GetProcedure(mostrarCumpridas
                                      ? "CCS_PCK_APONTAMENTO.P_GET_ORDENS_ABERTAS_CUMP"
                                      : "CCS_PCK_APONTAMENTO.P_GET_ORDENS_ABERTAS", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        /// <summary>
        /// [2026-09-03 - RONALDO FAJAN] Paradas por setor / motivo / operador (aba Paradas).
        /// </summary>
        public DataTable GetParadasSetor()
        {
            try
            {
                Conexao con = new Conexao();
                return con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_PARADAS_SETOR", new List<string>(), new List<object>());
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        /// <summary>
        /// [2026-09-03 - RONALDO FAJAN] Base dos graficos de parada: setor, centro e motivo.
        /// </summary>
        public DataTable GetParadasCT()
        {
            try
            {
                Conexao con = new Conexao();
                return con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_PARADAS_CT", new List<string>(), new List<object>());
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        /// <summary>
        /// [2026-09-03 - RONALDO FAJAN] Alimenta a aba Estatisticas: uma linha por centro
        /// de trabalho com a carga que ainda tem trabalho (firmes/planejadas, abertas e,
        /// dentro das abertas, atrasadas x em dia), alem dos ciclos que faltam.
        /// </summary>
        public DataTable GetEstatisticaCT()
        {
            try
            {
                Conexao con = new Conexao();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                return con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_ESTATISTICA_CT", parametros, valores);
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        /// <summary>
        /// [2026-10-06 - RONALDO FAJAN] Aba Estatisticas > Acompanhamento Producao: uma linha
        /// com os numeros do quadro de producao. Datas (dd/MM/yyyy) = periodo da Data Prevista PCP,
        /// que vale para os disponiveis e para os dias de injecao/metalizacao; o resto e do dia.
        /// </summary>
        public DataTable GetPainelProducao(string dtIni, string dtFim)
        {
            Conexao con = new Conexao();
            List<string> parametros = new List<string>();
            List<object> valores = new List<object>();

            parametros.Add("pDTINI"); valores.Add(dtIni);
            parametros.Add("pDTFIM"); valores.Add(dtFim);

            return con.GetProcedure("CCS_PCK_PAINEL_PRODUCAO.P_GET_PAINEL_PRODUCAO", parametros, valores);
        }

        public DataTable GetOrdensAlocadas(string centro, string operacao)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pCENTRO"); valores.Add(centro);
                parametros.Add("pOPERACAO"); valores.Add(operacao);
               

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_ORDENS_ALOCADAS", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable AbreOrdem(string ordem, string produto, string cps, string lis)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pORD_IN_CODIGO"); valores.Add(ordem);
                parametros.Add("pPRODUTO");       valores.Add(produto);
                parametros.Add("pCPS");           valores.Add(cps);
                parametros.Add("pLIS");           valores.Add(lis);
                parametros.Add("pUSUARIO");       valores.Add(Usuario.Id);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_ABRE_ORDEM", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }


        public DataTable GetProdutividade(string dtIni, string dtFim)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pDTINI"); valores.Add(dtIni);
                parametros.Add("pDTFIM"); valores.Add(dtFim);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_REL_PRODUTIVIDADE", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable GetPlanoSum(string produto)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pPRO_IN_CODIGO"); valores.Add(produto);

                dt = con.GetProcedure("CCS_P_PLANO_SUM_PCP_APT", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }


        public DataTable GetListaMateriais(string produto, string cps)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pPRODUTO"); valores.Add(produto);
                parametros.Add("pCPS"); valores.Add(cps);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_CONSULTA_LM", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }


        public DataTable GetProcesso(string produto)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pPRODUTO"); valores.Add(produto);
               // parametros.Add("pCPS"); valores.Add(cps);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_CONSULTA_PROCESSO", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }


        public DataTable GetOrdemImp(string ordem)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
               
                string sql = $@"SELECT V.*,
                    NVL(
                      (SELECT ACA.PRO_ST_DESCRICAO
                         FROM MEGA.EST_PRODUTOSCMPESP PCE, MEGA.EST_PRODUTOS ACA
                        WHERE PCE.PRO_TAB_IN_CODIGO = V.PRO_TAB_IN_CODIGO
                          AND PCE.PRO_PAD_IN_CODIGO = V.PRO_PAD_IN_CODIGO
                          AND PCE.PRO_IN_CODIGO     = V.PRO_IN_CODIGO
                          AND PCE.PRO_TAB_IN_CODIGO = ACA.PRO_TAB_IN_CODIGO
                          AND PCE.PRO_PAD_IN_CODIGO = ACA.PRO_PAD_IN_CODIGO
                          AND PCE.CFG_IN_ACABAMENTO = ACA.PRO_IN_CODIGO
                          AND ROWNUM = 1),
                      CASE WHEN INSTR(V.PRO_ST_NARRATIVA, ' - ') > 0
                           THEN SUBSTR(V.PRO_ST_NARRATIVA, INSTR(V.PRO_ST_NARRATIVA, ' - ') + 3)
                      END
                    ) AS COR_PRODUTO,
                    CASE WHEN V.PRO_ST_ALTERNATIVO LIKE '%-I'
                           OR V.PRO_ST_ALTERNATIVO LIKE '%-P'
                           OR V.PRO_ST_ALTERNATIVO LIKE '%-IP.%'
                         THEN (SELECT LISTAGG(D.PRO_ST_DESCRICAO, CHR(10)) WITHIN GROUP (ORDER BY D.PRO_ST_ALTERNATIVO)
                                 FROM CUS_VW_ORDENS_DDE D
                                WHERE D.ORD_IN_CODIGO = V.ORD_IN_CODIGO)
                    END AS MATERIA_PRIMA
                    FROM CUS_VW_ORDENS V WHERE V.ORD_IN_CODIGO = {ordem}";
                dt = con.GetDataTable(sql);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable GetOrdemDDEImp(string ordem)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();

                string sql = $"SELECT * FROM CUS_VW_ORDENS_DDE V WHERE V.ORD_IN_CODIGO = {ordem}";
                dt = con.GetDataTable(sql);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable GetOrdemPROGImp(string ordem)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();

                string sql = $"SELECT * FROM CUS_VW_ORDENS_PROG V WHERE V.ORD_IN_CODIGO = {ordem}";
                dt = con.GetDataTable(sql);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        /// <summary>
        /// [2026-09-03 - RONALDO FAJAN] Alimenta o subrelatorio Sub_Especificacoes do
        /// Ordem_Producao_CCS.rpt. Sem esta consulta o subrelatorio ficava ligado ao
        /// Oracle e o Crystal tentava abrir conexao propria (erro 12154 - TNS).
        /// </summary>
        public DataTable GetOrdemESPECImp(string ordem)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();

                string sql = $"SELECT * FROM CUS_VW_ORDENS_ESPEC_IT V WHERE V.ORD_IN_CODIGO = {ordem}";
                dt = con.GetDataTable(sql);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        /// <summary>
        /// [2026-09-03 - RONALDO FAJAN] Alimenta o subrelatorio Sub_Origens.
        /// </summary>
        public DataTable GetOrdemORIImp(string ordem)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();

                string sql = $"SELECT * FROM CUS_VW_ORDENS_ORI V WHERE V.ORD_IN_CODIGO = {ordem}";
                dt = con.GetDataTable(sql);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable GetBatente(string ordem)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();

                /*string sql = $@"SELECT REPLACE(CCS_F_CHECA_ORDEM_BATENTE(pORG_IN_CODIGO => 10,
                                                                 pFIL_IN_CODIGO => 100,
                                                                 pORD_IN_CODIGO => {ordem}), CHR(13), '#NEWLINE#') RETORNO FROM DUAL
";
                dt = con.GetDataTable(sql);*/

                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pORG_IN_CODIGO"); valores.Add(10);
                parametros.Add("pFIL_IN_CODIGO"); valores.Add(100);
                parametros.Add("pORD_IN_CODIGO"); valores.Add(ordem);
                dt = con.GetProcedure("CCS_P_CHECA_ORDEM_BATENTE", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable getPesquisa(string procedure, string filtro, string parametro = "", string pacote = "CCS_PCK_APONTAMENTO")
        {
            Conexao con = new Conexao();
            DataTable dt = new DataTable();
            List<string> param = new List<string>();
            List<object> val = new List<object>();

            param.Add("P1"); val.Add(string.IsNullOrEmpty(parametro) ? "0" : parametro);
            param.Add("pFILTRO"); val.Add(filtro);

            WebService.WebServiceSoapClient ws = new WebService.WebServiceSoapClient();
            dt = con.GetProcedure($"{pacote}.{procedure}", param, val);
            return dt;
        }

        public DataTable getProduto(string Codigo, string alternativo = "N")
        {
            Conexao con = new Conexao();
            DataTable dt = new DataTable();
            List<string> param = new List<string>();
            List<object> val = new List<object>();

            param.Add("P1"); val.Add(Codigo);
            param.Add("pFILTRO"); val.Add("");

            WebService.WebServiceSoapClient ws = new WebService.WebServiceSoapClient();
            if (alternativo.Equals("N"))
            {
                dt = con.GetProcedure($"CCS_PCK_APONTAMENTO.P_GET_PRODUTO", param, val);
            }
            else
            {
                dt = con.GetProcedure($"CCS_PCK_APONTAMENTO.P_GET_PRODUTO_ALTERNATIVO", param, val);
            }
            return dt;
        }

        public DataTable getOcorrencia(string Codigo)
        {
            Conexao con = new Conexao();
            DataTable dt = new DataTable();
            List<string> param = new List<string>();
            List<object> val = new List<object>();

            param.Add("P1"); val.Add(Codigo);
            param.Add("pFILTRO"); val.Add("");

            WebService.WebServiceSoapClient ws = new WebService.WebServiceSoapClient();

            dt = con.GetProcedure($"CCS_PCK_APONTAMENTO.P_GET_OCORRENCIA_REFUGO", param, val);


            return dt;
        }

        public DataTable getOperador(string Codigo)
        {
            Conexao con = new Conexao();
            DataTable dt = new DataTable();
            List<string> param = new List<string>();
            List<object> val = new List<object>();

            param.Add("P1"); val.Add(Codigo);
            param.Add("pFILTRO"); val.Add("");

            WebService.WebServiceSoapClient ws = new WebService.WebServiceSoapClient();

            dt = con.GetProcedure($"CCS_PCK_APONTAMENTO.P_GET_OPERADOR", param, val);
            
            
            return dt;
        }


        public DataTable getSetores(string Codigo)
        {
            Conexao con = new Conexao();
            DataTable dt = new DataTable();
            List<string> param = new List<string>();
            List<object> val = new List<object>();

            param.Add("P1"); val.Add(Codigo);
            param.Add("pFILTRO"); val.Add("");

            WebService.WebServiceSoapClient ws = new WebService.WebServiceSoapClient();
            dt = con.GetProcedure($"CCS_PCK_APONTAMENTO.P_GET_SETOR", param, val);
            return dt;
        }


        public DataTable getComposicao(string Codigo, string Codigo2)
        {
            Conexao con = new Conexao();
            DataTable dt = new DataTable();
            List<string> param = new List<string>();
            List<object> val = new List<object>();

            param.Add("P1"); val.Add(Codigo);
            param.Add("P2"); val.Add(Codigo2);

            WebService.WebServiceSoapClient ws = new WebService.WebServiceSoapClient();
            dt = con.GetProcedure($"CCS_PCK_APONTAMENTO.P_GET_COMPOSICAO_ORDEM", param, val);
            return dt;
        }

        public DataTable getAlmoxarifado(string Codigo)
        {
            Conexao con = new Conexao();
            DataTable dt = new DataTable();
            List<string> param = new List<string>();
            List<object> val = new List<object>();

            param.Add("P1"); val.Add(Codigo);
            param.Add("pFILTRO"); val.Add("");

            WebService.WebServiceSoapClient ws = new WebService.WebServiceSoapClient();
            dt = con.GetProcedure($"CCS_PCK_APONTAMENTO.P_GET_ALMOXARIFADO", param, val);
            return dt;
        }

        public DataTable getLocalizacao(string Codigo, string Codigo2)
        {
            Conexao con = new Conexao();
            DataTable dt = new DataTable();
            List<string> param = new List<string>();
            List<object> val = new List<object>();

            param.Add("P1"); val.Add(Codigo);
            param.Add("P2"); val.Add(Codigo2);

            WebService.WebServiceSoapClient ws = new WebService.WebServiceSoapClient();
            dt = con.GetProcedure($"CCS_PCK_APONTAMENTO.P_GET_LOCALIZACAO", param, val);
            return dt;
        }

        public DataTable CriaOrdem(string produto, string composicao, string quantidade)
        {
            Conexao con = new Conexao();
            DataTable dt = new DataTable();
            List<string> param = new List<string>();
            List<object> val = new List<object>();

            param.Add("pPRO_IN_CODIGO"); val.Add(produto);
            param.Add("pCPS_IN_CODIGO"); val.Add(composicao);
            param.Add("pQUANTIDADE"); val.Add(quantidade);
            param.Add("pFilial"); val.Add(100);

            WebService.WebServiceSoapClient ws = new WebService.WebServiceSoapClient();
            dt = con.GetProcedure($"CCS_PCK_APONTAMENTO.P_CRIA_ORDEM", param, val);
            return dt;
        }

        public DataTable ExcluirOrdem(string ordem)
        {
            Conexao con = new Conexao();
            DataTable dt = new DataTable();
            List<string> param = new List<string>();
            List<object> val = new List<object>();

            param.Add("pORDEM"); val.Add(ordem);

            WebService.WebServiceSoapClient ws = new WebService.WebServiceSoapClient();
            dt = con.GetProcedure($"CCS_PCK_APONTAMENTO.P_EXCLUI_ORDEM", param, val);
            return dt;
        }

        public DataTable CrudTransf(string id, string descricao, string tipo, string amxOri, string locOri, string amxDes, string locDes, string uso_consumo)
        {
            Conexao con = new Conexao();
            DataTable dt = new DataTable();
            List<string> param = new List<string>();
            List<object> val = new List<object>();

            param.Add("pUSUARIO"); val.Add(Usuario.Id);
            param.Add("pID"); val.Add(id);
            param.Add("pDESCRICAO"); val.Add(descricao);
            param.Add("pTIPO"); val.Add(tipo);
            param.Add("pAMXORI"); val.Add(amxOri);
            param.Add("pLOCORI"); val.Add(locOri);
            param.Add("pAMXDES"); val.Add(amxDes);
            param.Add("pLOCDES"); val.Add(locDes);
            param.Add("pUSO_CONSUMO"); val.Add(uso_consumo);

            WebService.WebServiceSoapClient ws = new WebService.WebServiceSoapClient();
            dt = con.GetProcedure($"CCS_PCK_APONTAMENTO.P_CRUD_TRANSF", param, val);
            return dt;
        }

        public DataTable CrudTransfItem(string id, string idCapa, string tipo, string produto, string amxOri, string locOri, string amxDest, string locDest, string qtde, string obs)
        {
            Conexao con = new Conexao();
            DataTable dt = new DataTable();
            List<string> param = new List<string>();
            List<object> val = new List<object>();

            param.Add("pUSUARIO"); val.Add(Usuario.Id);
            param.Add("pID"); val.Add(id);
            param.Add("pIDCAPA"); val.Add(idCapa);
            param.Add("pTIPO"); val.Add(tipo);
            param.Add("pPRODUTO"); val.Add(produto);
            param.Add("pAMXORI"); val.Add(amxOri);
            param.Add("pLOCORI"); val.Add(locOri);
            param.Add("pAMXDES"); val.Add(amxDest);
            param.Add("pLOCDES"); val.Add(locDest);
            param.Add("pQTDE"); val.Add(qtde);
            param.Add("pOBS"); val.Add(obs);

            WebService.WebServiceSoapClient ws = new WebService.WebServiceSoapClient();
            dt = con.GetProcedure($"CCS_PCK_APONTAMENTO.P_CRUD_TRANSF_ITEM", param, val);
            return dt;
        }

        public DataTable GetTransferenciasCapa(string documento, string env_rec, string encerradas)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pUSUARIO"); valores.Add(Usuario.Id);
                parametros.Add("pDOCUMENTO"); valores.Add(documento);
                parametros.Add("pENV_REC"); valores.Add(env_rec);
                parametros.Add("pENCERRADAS"); valores.Add(encerradas);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_TRANSF_CAPA", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable GetTransferenciasItens(string documento, string env_rec)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pDOCUMENTO"); valores.Add(documento);
                parametros.Add("pENV_REC"); valores.Add(env_rec);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_TRANSF_ITEM", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }


        public DataTable recebeTransferenciaitem(string codigocapa, string codigoitem)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pUSUARIO"); valores.Add(Usuario.Id);
                parametros.Add("pIDCAPA"); valores.Add(codigocapa);
                parametros.Add("pIDITEM"); valores.Add(codigoitem);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_RECEBE_ITEM", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable RelFichaTrans(string idcapa, string exibe)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pIDCAPA"); valores.Add(idcapa);
                parametros.Add("pEXIBE_QTDE"); valores.Add(exibe);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_REL_FICHA_TRANSF", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable RelFichaTransMulti(string idsCapa, string exibe)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pIDSCAPA"); valores.Add(idsCapa);
                parametros.Add("pEXIBE_QTDE"); valores.Add(exibe);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_REL_FICHA_TRANSF_MULTI", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable RelFichaInventario(string alm, string loc)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pALM"); valores.Add(alm);
                parametros.Add("pLOC"); valores.Add(loc);
                parametros.Add("pUSUARIO"); valores.Add(Usuario.Id);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_REL_INVENTARIO", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable RelEtiquetaEstoque(string ordem)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pALM"); valores.Add(ordem);  

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_REL_ESTOQUE", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }


        public DataTable RelEtiquetaEAN(string ordem)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pALM"); valores.Add(ordem); 
 
                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_REL_EAN", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }


        public DataTable RelEtiquetaSelo(string ordem)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();
                 
                parametros.Add("pLOC"); valores.Add(ordem);
 
                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_REL_SELO", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable GetUsuarios()
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();


                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_USUARIOS", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable GetMaquinasCentro(string centro)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("PCENTRO"); valores.Add(centro);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_MAQUINAS_CENTRO", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }
        
        public DataTable GetDadosOrdem(string pFilial, string pOrdem, string pSeqOperacao)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pFILIAL"); valores.Add(pFilial);
                parametros.Add("pORDEM"); valores.Add(pOrdem);
                parametros.Add("pPLF_IN_SEQOPERACAO"); valores.Add(pSeqOperacao);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_DADOS_ORDEM", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        //[2026-11-05 - RONALDO FAJAN] Enviado a Banca: diz se a operacao e REMESSA/RETORNO de
        //terceiros e qual banca recebeu a remessa (CCS_PCK_APT_BANCA).
        public DataTable GetDadosBanca(string pFilial, string pOrdem, string pSeqOperacao)
        {
            Conexao con = new Conexao();
            List<string> parametros = new List<string>();
            List<object> valores = new List<object>();

            parametros.Add("pFILIAL");      valores.Add(pFilial);
            parametros.Add("pORDEM");       valores.Add(pOrdem);
            parametros.Add("pSEQOPERACAO"); valores.Add(pSeqOperacao);

            return con.GetProcedure("CCS_PCK_APT_BANCA.P_GET_DADOS_BANCA", parametros, valores);
        }

        //[2026-11-05 - RONALDO FAJAN] Grava a banca como pendente para a transacao (sys_guid);
        //a CCS_P_APONTA_ORDEM_APP_V2 confirma junto com o apontamento.
        public DataTable GravaBanca(string sys_guid, string org, string fil, string ordem, string seqOperacao, string fornecedor)
        {
            Conexao con = new Conexao();
            List<string> parametros = new List<string>();
            List<object> valores = new List<object>();

            parametros.Add("pSYS_GUID");      valores.Add(sys_guid);
            parametros.Add("pORG");           valores.Add(org);
            parametros.Add("pFILIAL");        valores.Add(fil);
            parametros.Add("pORDEM");         valores.Add(ordem);
            parametros.Add("pSEQOPERACAO");   valores.Add(seqOperacao);
            parametros.Add("pAGN_IN_CODIGO"); valores.Add(fornecedor);
            parametros.Add("pUSUARIO");       valores.Add(Usuario.Id);

            return con.GetProcedure("CCS_PCK_APT_BANCA.P_GRAVA_BANCA", parametros, valores);
        }

        public DataTable getBanca(string Codigo)
        {
            return getPesquisa("P_GET_BANCAS", "", Codigo, "CCS_PCK_APT_BANCA");
        }

        
        public DataTable GetParadasValCiclo(string centro, string maquina)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("PCENTRO"); valores.Add(centro);
                parametros.Add("PMAQUINA"); valores.Add(maquina);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_MOT_PARADAS_VAL_CICLO", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }
          
        public DataTable ApontarParada(string filial, string centro, string maquina, string atividade, string senha)
        {
            
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pFILIAL"); valores.Add(filial);
                parametros.Add("PCENTRO"); valores.Add(centro);
                parametros.Add("PMAQUINA"); valores.Add(maquina);
                parametros.Add("PATIVIDADE"); valores.Add(atividade);
                parametros.Add("PSENHA"); valores.Add(senha);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_APONTAR_PARADA", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }



        public DataTable GetFotoProdOrdem(string org, string ordem, string plf_seq, string fil, string ord_seq)
        {
            try
            {

                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string>();
                List<object> valores = new List<object>();

                parametros.Add("pORG_IN_CODIGO"); valores.Add(org);
                parametros.Add("pORD_IN_CODIGO"); valores.Add(ordem);
                parametros.Add("ORD_SEQ_IN_CODIGO"); valores.Add(ord_seq);
                parametros.Add("PLF_IN_SQOPERACAO"); valores.Add(plf_seq);
                parametros.Add("FIL_IN_CODIGO"); valores.Add(fil);

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_FOTO_PROD_ORDEM", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public DataTable GetDadosEtiqueta(string ordem)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string> { "pORD_IN_CODIGO" };
                List<object> valores = new List<object> { ordem };

                dt = con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_DADOS_ETIQUETA", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        //[2026-10-21 - RONALDO FAJAN] Etiqueta simplificada: pedido, cliente, referencia e narrativa
        //do PA (ordem pai), satelite do item e quantidade total da ordem.
        public DataTable GetDadosEtiquetaSimplificada(string ordem)
        {
            try
            {
                Conexao con = new Conexao();
                DataTable dt = new DataTable();
                List<string> parametros = new List<string> { "pORD_IN_CODIGO" };
                List<object> valores = new List<object> { ordem };

                dt = con.GetProcedure("CCS_P_GET_DADOS_ETIQ_SIMPL", parametros, valores);
                return dt;
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }


        public DataTable GetListaOrdens()
        {
            try
            {
                Conexao con = new Conexao();
                return con.GetProcedure("CCS_PCK_APONTAMENTO.P_GET_LISTA_ORDEM", new List<string>(), new List<object>());
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }





    }
}
