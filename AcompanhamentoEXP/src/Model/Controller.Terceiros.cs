using System.Collections.Generic;
using System.Data;
using AcompanhamentoEXP.src.Model;

namespace Apontamento.src.Model
{
    partial class Controller
    {
        public DataTable Terceiros(string metodo, string[] nomes, params object[] valores)
        {
            return new Conexao().GetProcedure("CCS_PCK_BANCA_SERVICO." + metodo,
                new List<string>(nomes), new List<object>(valores));
        }
        public DataTable ServicosBanca(string org, string fil, string ordem)
        {
            return Terceiros("P_GET_SERVICOS", new[] { "pORG", "pFILIAL", "pORDEM" }, org, fil, ordem);
        }
        //[2026-11-30 - RONALDO FAJAN] servico 0 = sem servico adicional; acab "S"/"N" = Resina/Strass.
        public DataTable PreparaServicoBanca(string guid, string org, string fil, string ordem, string op, string banca, object servico, string acab)
        {
            return Terceiros("P_PREPARA2", new[] { "pSYS_GUID", "pORG", "pFILIAL", "pORDEM", "pSEQOPERACAO", "pAGN_IN_CODIGO", "pSERVICO", "pACAB", "pUSUARIO" },
                guid, org, fil, ordem, op, banca, servico, acab, Usuario.Id);
        }
        //[2026-11-30 - RONALDO FAJAN] Acabamento terceiro: PRECO_ACAB, TRAVADO, MARCADO, ORIGEM, MENSAGEM.
        public DataTable AcabamentoBanca(string org, string fil, string ordem, string op)
        {
            return Terceiros("P_GET_ACABAMENTO", new[] { "pORG", "pFILIAL", "pORDEM", "pSEQOPERACAO" }, org, fil, ordem, op);
        }
        //[2026-11-30 - RONALDO FAJAN] Bancas da remessa (enviado/retornado/saldo por banca).
        public DataTable BancasOperacao(string org, string fil, string ordem, string op)
        {
            return Terceiros("P_GET_BANCAS_OPERACAO", new[] { "pORG", "pFILIAL", "pORDEM", "pSEQOPERACAO" }, org, fil, ordem, op);
        }
        //[2026-11-30 - RONALDO FAJAN] Retorno: banca escolhida, pendente ate a V2 confirmar.
        public DataTable PreparaRetornoBanca(string guid, string org, string fil, string ordem, string op, object banca)
        {
            return Terceiros("P_PREPARA_RETORNO", new[] { "pSYS_GUID", "pORG", "pFILIAL", "pORDEM", "pSEQOPERACAO", "pAGN_IN_CODIGO", "pUSUARIO" },
                guid, org, fil, ordem, op, banca, Usuario.Id);
        }
        public DataTable LocaisTerceiros()
        {
            return new Conexao().GetDataTable("SELECT DISTINCT ORG_IN_CODIGO, FIL_IN_CODIGO, 'Org. ' || ORG_IN_CODIGO || ' / Filial ' || FIL_IN_CODIGO LOCAL FROM MEGA.PRO_ORDENS ORDER BY 1,2");
        }
    }
}
