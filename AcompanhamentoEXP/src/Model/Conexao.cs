using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.ServiceModel;
using System.Text;
using System.Threading.Tasks;



namespace Apontamento.src.Model
{
    //[2026-12-03 - RONALDO FAJAN] Usuario e senha do banco ficam em
    //Conexao.Segredo.cs, que NAO vai para o git (.gitignore). Para compilar numa
    //maquina nova, copie Conexao.Segredo.cs.exemplo para Conexao.Segredo.cs e
    //preencha. Ver README.md.
    partial class Conexao
    {
        private string vBANCO = "OCPDB1036";

        //[2026-09-16 - RONALDO FAJAN] Prazo por tipo de chamada.
        //Leitura falha rapido, para o terminal nao ficar congelado quando a API cai
        //(era 1 minuto por clique). Escrita continua folgada DE PROPOSITO: cortar uma
        //gravacao no meio deixaria o operador sem saber se o apontamento gravou.
        private static readonly TimeSpan TIMEOUT_LEITURA = TimeSpan.FromSeconds(30);
        private static readonly TimeSpan TIMEOUT_ESCRITA = TimeSpan.FromSeconds(90);

        /// <summary>
        /// [2026-09-16 - RONALDO FAJAN] Classifica a chamada pelo nome da procedure.
        /// O que NAO casar aqui e tratado como escrita de proposito: na duvida, prazo
        /// maior (que e o comportamento que ja existia). Assim, se alguem criar uma
        /// procedure nova, o pior caso e ela demorar mais para desistir - nunca uma
        /// gravacao ser cortada antes da hora.
        /// </summary>
        private static bool EhLeitura(string procedure)
        {
            string vNOME = (procedure ?? "").ToUpperInvariant();

            return vNOME.Contains(".P_GET_")
                || vNOME.Contains(".P_CONSULTA_")
                || vNOME.Contains(".P_REL_")
                || vNOME.Contains(".P_VALIDA_");
        }

        private static WebService.WebServiceSoapClient CriaCliente(TimeSpan pTIMEOUT)
        {
            WebService.WebServiceSoapClient ws = new WebService.WebServiceSoapClient();

            ws.Endpoint.Binding.OpenTimeout = TimeSpan.FromSeconds(15);
            ws.Endpoint.Binding.CloseTimeout = TimeSpan.FromSeconds(15);
            ws.Endpoint.Binding.SendTimeout = pTIMEOUT;
            ws.Endpoint.Binding.ReceiveTimeout = pTIMEOUT;

            return ws;
        }

        /// <summary>
        /// [2026-09-16 - RONALDO FAJAN] Fecha o canal WCF SEMPRE. Antes o cliente era
        /// criado a cada chamada e nunca fechado, prendendo socket e handle em terminal
        /// que fica dias aberto - e o limite padrao e de 2 conexoes por endpoint, entao
        /// as chamadas seguintes entravam em fila atras dos canais presos.
        /// </summary>
        private static void Encerra(ICommunicationObject pWS)
        {
            if (pWS == null)
            {
                return;
            }

            try
            {
                if (pWS.State == CommunicationState.Faulted)
                {
                    pWS.Abort();
                }
                else
                {
                    pWS.Close();
                }
            }
            catch
            {
                pWS.Abort();
            }
        }

        public DataTable GetProcedure(string procedure, List<string> parametros, List<object> valores)
        {
            WebService.WebServiceSoapClient ws = null;

            try
            {
                string vProcedure = procedure;
                //vProcedure = procedure.Replace("CCS_PCK_APONTAMENTO", "CCS_PCK_APONTAMENTO_TESTE");

                ws = CriaCliente(EhLeitura(vProcedure) ? TIMEOUT_LEITURA : TIMEOUT_ESCRITA);

                return ws.GetProcedureObj(vBANCO, vUSUARIO, vSENHA, vProcedure, parametros.ToArray(), valores.ToArray());
            }
            finally
            {
                Encerra(ws);
            }
        }

        public DataTable GetDataTable(string sql)
        {
            WebService.WebServiceSoapClient ws = null;

            try
            {
                ws = CriaCliente(TIMEOUT_LEITURA);

                return ws.GetDataSet(vBANCO, vUSUARIO, vSENHA, sql).Tables[0];
            }
            finally
            {
                Encerra(ws);
            }
        }
    }
}
