using System.Collections.Generic;
using System.Data;
using AcompanhamentoEXP.src.Model;

namespace Apontamento.src.Model
{
    partial class Controller
    {
        /// <summary>
        /// [2026-12-01 - RONALDO FAJAN] v1.1.0 - aba Estatisticas por Setor (MEGA.CCS_PCK_ESTAT_SETOR).
        /// procedure = P_GET_INJ_RESUMO | P_GET_INJ_DIAS | P_GET_INJ_MAQUINAS | P_GET_INJ_ORDENS;
        /// datas dd/MM/yyyy = periodo da Data Prevista PCP.
        /// </summary>
        public DataTable GetEstatSetor(string procedure, string dtIni, string dtFim)
        {
            try
            {
                return ChamaEstatSetor(procedure, dtIni, dtFim);
            }
            catch (System.Exception ex)
            {
                //[2026-12-01] pacote recompilado: a sessao do pool perde o estado (ORA-04068) uma vez; repete
                if (ex.Message.Contains("ORA-04068") || ex.Message.Contains("ORA-04061"))
                {
                    return ChamaEstatSetor(procedure, dtIni, dtFim);
                }
                throw;
            }
        }

        private DataTable ChamaEstatSetor(string procedure, string dtIni, string dtFim)
        {
            return new Conexao().GetProcedure("CCS_PCK_ESTAT_SETOR." + procedure,
                new List<string> { "pDTINI", "pDTFIM" },
                new List<object> { dtIni, dtFim });
        }
    }
}
