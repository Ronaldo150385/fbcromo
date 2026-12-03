using System.Collections.Generic;
using System.Data;
using AcompanhamentoEXP.src.Model;

namespace Apontamento.src.Model
{
    partial class Controller
    {
        /// <summary>
        /// [2026-12-02 - RONALDO FAJAN] v1.2.0 - aba Metas de Produção (MEGA.CCS_PCK_META_PRODUCAO).
        /// procedure = P_GET_METAS | P_GET_INJETORAS | P_GET_HISTORICO; data dd/MM/yyyy (vazio = hoje).
        /// </summary>
        public DataTable GetMetas(string procedure, string data)
        {
            try
            {
                return ChamaMetas(procedure, data);
            }
            catch (System.Exception ex)
            {
                //pacote recompilado: a sessao do pool perde o estado (ORA-04068) uma vez; repete
                if (ex.Message.Contains("ORA-04068") || ex.Message.Contains("ORA-04061"))
                {
                    return ChamaMetas(procedure, data);
                }
                throw;
            }
        }

        private DataTable ChamaMetas(string procedure, string data)
        {
            return new Conexao().GetProcedure("CCS_PCK_META_PRODUCAO." + procedure,
                new List<string> { "pDATA" },
                new List<object> { data ?? "" });
        }
    }
}
