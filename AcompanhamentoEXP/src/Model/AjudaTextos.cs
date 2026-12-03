using System;
using System.Collections.Generic;

namespace Apontamento.src.Model
{
    /// <summary>
    /// [2026-12-02 - RONALDO FAJAN] v1.2.0 - textos da ajuda "?" de cada tela (pedido do usuário). Chave = tela.
    /// Escritos para o operador/supervisor de chão de fábrica: o que a tela mostra, como usar, regras que travam.
    /// </summary>
    public static class AjudaTextos
    {
        public sealed class Texto
        {
            public string Titulo;
            public Action<EscritorAjuda> Monta;
        }

        private static readonly Dictionary<string, Texto> vTEXTOS = new Dictionary<string, Texto>(StringComparer.OrdinalIgnoreCase);

        public static Texto Busca(string chave)
        {
            Texto t;
            return chave != null && vTEXTOS.TryGetValue(chave, out t) ? t : null;
        }

        private static void Add(string chave, string titulo, Action<EscritorAjuda> monta)
        {
            vTEXTOS[chave] = new Texto { Titulo = titulo, Monta = monta };
        }

        static AjudaTextos()
        {
            //----------------------------------------------------------------------------- Meta MMD
            Add("METAS_MMD", "Meta MMD (Montagem, Metalização e Desgalho)", e =>
            {
                e.T("O que esta tela mostra");
                e.P("Um relógio por setor (Montagem, Metalização e Desgalho) com o realizado do dia contra a meta do dia, em satélites. " +
                    "A análise é crua: conta tudo o que foi apontado no dia, sem separar programado, atrasado ou adiantado, e sem horário.");
                e.T("De onde vem o realizado");
                e.I("Montagem", "satélites apontados na operação 103 nos C.T. 10201 e 1020101.");
                e.I("Metalização", "satélites apontados na operação 107 no C.T. 10203. A frase mostra também os CICLOS (conceito antigo: satélites ÷ 6, arredondado para cima), ex.: 244 de 420 Satélites / 41 de 70 Ciclos; o % continua satélites ÷ meta.");
                e.I("Desgalho", "apontamentos da operação 105 no C.T. 10206, convertidos em satélites pelo fator da operação 103.");
                e.T("Como ler o relógio");
                e.I("Ponteiro e %", "realizado ÷ meta do dia. A marca \"META\" fica em 100%; a escala vai até 120%.");
                e.I("Cores", "verde = meta batida (mostra \"META BATIDA\" e quanto passou); azul = dia em andamento, ainda abaixo da meta; dia encerrado abaixo da meta: âmbar de 80% a 99%, vermelho abaixo de 80%.");
                e.I("Faltam", "quanto falta para a meta. Em dia já encerrado aparece \"Faltaram\".");
                e.I("Sem meta", "o dia não tem meta lançada para o setor (domingo, feriado ou dia não preenchido).");
                e.I("Último apontamento", "hora do último apontamento contado no setor.");
                e.T("Calendário do mês");
                e.B("Cada dia mostra o % da meta atingido por setor; os dias futuros mostram a meta já lançada.");
                e.B("Na janela (não na TV), clique num dia para ver aquele dia nos relógios. Dia com observação tem um ponto amarelo; a observação aparece no topo.");
                e.B("Dia encerrado fica travado: a meta e o realizado são os do fechamento (feito às 22h50 e relido às 5h).");
                e.T("Atualização e TV");
                e.B("A tela se atualiza sozinha a cada minuto. \"Atualizar\" força a leitura na hora.");
                e.B("\"Tela cheia (TV)\" abre a tela para a TV; Esc ou \"Sair da tela cheia\" volta. A TV fica sempre no dia de hoje e passa sozinha para o dia novo depois da meia-noite.");
                e.B("A tela só lê uma foto pronta (gerada pelo job do banco a cada minuto): ela não pesa no apontamento.");
                e.T("Onde se lança a meta");
                e.P("No Mega: Manufatura › Customizações › Fila da Montagem › Metas - calendário diário. Uma linha por dia, com a meta de cada setor. " +
                    "Hoje e os dias seguintes podem ser alterados; dia passado fica travado.");
            });

            //----------------------------------------------------------------------------- Metas da Injeção
            Add("METAS_INJ", "Metas da Injeção", e =>
            {
                e.T("O que esta tela mostra");
                e.P("As injetadas do dia contra a meta do dia, em ciclos (Injetadas = ciclos apontados na injetora, operação 102).");
                e.I("Relógios de cima", "Injeção FB (todas as injetoras, menos 201 e 202) e Injeção MB (injetoras 201 e 202). A meta do grupo é a soma das metas das injetoras.");
                e.I("Relógios de baixo", "um por injetora, primeiro as FB e depois as MB, sempre na mesma posição (pelo número da injetora).");
                e.I("Calendário", "% da meta de cada grupo (FB | MB) em cada dia; os dias futuros mostram a meta já calculada. Na janela (não na TV), clique num dia para vê-lo nos relógios.");
                e.T("De onde vem a meta de cada injetora");
                e.B("Nasce sozinha da programação do PCP (tela de Sequenciamento): o saldo das ordens programadas na injetora, na ordem Data PCP › prioridade › ordem.");
                e.B("Cada injetora tem uma capacidade por dia (padrão 1.200 ciclos; a 202 tem 3.400). O que passa da capacidade vai para o próximo dia de injeção (segunda a sábado, sem feriado), até caber.");
                e.B("O job recalcula a cada 10 minutos (inclusive hoje). Meta alterada à mão no Mega não é recalculada.");
                e.B("\"Sem meta\": a injetora não tinha ordem programada para o dia.");
                e.B("Molde família (produtos diferentes injetados juntos, ex.: direito/esquerdo): os ciclos da injetora contam uma vez só, divididos entre as ordens do grupo.");
                e.T("Como ler o relógio");
                e.I("Ponteiro e %", "injetadas ÷ meta. A marca \"META\" fica em 100%; a escala vai até 120%.");
                e.I("Cores", "verde = meta batida (\"META BATIDA\" + quanto passou); azul = dia em andamento, abaixo da meta; dia encerrado abaixo da meta: âmbar de 80% a 99%, vermelho abaixo de 80%.");
                e.I("Faltam", "injetadas que faltam para a meta (\"Faltaram\" em dia encerrado).");
                e.T("Atualização e TV");
                e.B("Atualiza sozinha a cada minuto; a tela só lê a foto pronta do banco, sem pesar no apontamento.");
                e.B("\"Tela cheia (TV)\" abre para a TV; Esc volta.");
                e.T("Onde se ajusta a meta");
                e.P("No Mega: Manufatura › Customizações › Fila da Montagem › Metas da Injeção (por injetora). Grade dia × injetora com capacidade, " +
                    "programado e meta. Dá para alterar a meta de hoje e dos próximos dias (vira MANUAL); dia encerrado fica travado. " +
                    "\"Adicionar\" recalcula pela programação. A capacidade da injetora fica no cadastro da máquina.");
            });

            TextosAnalise();
            TextosApontamento();
        }

        //================================================================================ análise, terceiros, relatório
        private static void TextosAnalise()
        {
            Add("ORDENS_APONTADAS", "Ordens Apontadas", e =>
            {
                e.T("Para que serve");
                e.P("Consultar tudo o que foi apontado num período: quem apontou, em que C.T./máquina, quanto e em quanto tempo. " +
                    "Ao lado, o resumo do período mostra o planejado, o produzido e o atraso.");
                e.T("Como usar");
                e.I("Período / Até", "datas do apontamento (começa em hoje).");
                e.I("Ordem / Pedido", "o pedido traz as ordens ligadas a ele.");
                e.I("Produto / Operador", "digite o código ou use o \"...\" para buscar; ao sair do campo aparece a descrição. Código inexistente é avisado e o campo é limpo.");
                e.I("Setor / Centro de Trabalho", "escolher o setor recarrega a lista de C.T.; \"-- SELECIONE --\" = todos.");
                e.I("Filtrar", "carrega a grade e o resumo. Esta aba não se atualiza sozinha (o F5 vale só para a aba Apontamento). Campo vazio = sem filtro.");
                e.T("A grade");
                e.B("Uma linha por apontamento, na ordem data › ordem › sequência: atividade, produto (código, alternativo e descrição), operador, C.T., máquina, tempos inicial/final/total, quantidade, ciclos e pedidos da ordem.");
                e.I("Ciclos", "quantidade ÷ fator da operação; só aparece em C.T. que controla ciclo (injetoras) e com fator maior que 1. Fica vazio na linha de tempo.");
                e.I("Pedidos", "pedido(quantidade) de cada pedido atendido pela ordem.");
                e.I("Botão direito › Imprimir", "imprime a ordem de produção da linha selecionada.");
                e.B("As colunas podem ser arrastadas e redimensionadas.");
                e.T("Resumo do período (quadro à direita)");
                e.I("Ciclos planejados", "ciclos das ordens abertas no período.");
                e.I("Ciclos produzidos", "tudo o que foi apontado no período; abaixo, quanto disso foi do plano do dia e quanto foi do atraso.");
                e.I("Ciclos atrasados", "ciclos ainda não apontados de ordens abertas há mais de 1 dia (não depende do período; os outros filtros valem).");
                e.I("Índice de atraso", "atraso ÷ em aberto: verde até 10%, laranja até 30%, vermelho acima. Passe o mouse no quadro para ver a explicação de cada número.");
            });

            Add("PRINCIPAL", "Janela principal", e =>
            {
                e.T("Abas");
                e.I("Apontamento", "apontar as operações das ordens (ciclos, quantidade, início/fim, código de barras), informar parada, desfazer.");
                e.I("Ordens Apontadas", "consulta do que foi apontado num período, com o resumo de planejado x produzido x atraso.");
                e.I("Estatísticas por Setor", "programado x realizado da Injeção FB, Injeção MB, Montagem, Metalização e Expedição (cada setor tem o seu \"?\").");
                e.T("Menu");
                e.I("Meta MMD", "relógios de meta do dia da Montagem, Metalização e Desgalho (abre em janela própria; dá para pôr na TV).");
                e.I("Metas da Injeção", "relógios de meta do dia da Injeção FB e MB e de cada injetora.");
                e.I("Terceiros / Fechamento", "remessas e retornos das bancas e o fechamento do período.");
                e.I("Ajuda desta tela", "abre a ajuda da aba que está na frente.");
            });

            Add("TERCEIROS", "Terceiros / Fechamento", e =>
            {
                e.T("Para que serve");
                e.P("Acompanhar o que foi enviado às bancas (terceiros), o que voltou, o saldo de cada ficha e gravar o fechamento do período de cada banca para pagamento.");
                e.T("Filtros (valem para as abas 1 e 2)");
                e.I("Local", "organização / filial.");
                e.I("De / até", "período (começa no dia 1º do mês até hoje). A data final não pode ser menor que a inicial.");
                e.I("Banca (0=todas)", "digite o código ou use \"Buscar banca\".");
                e.I("Ficha (0=todas)", "número da ficha / ordem.");
                e.I("Consultar", "recarrega a aba aberta (trocar de aba também consulta).");
                e.I("Exportar CSV", "exporta a grade que está com o foco (a de baixo, se você clicou nela; senão a da aba), só as colunas visíveis, separador \";\".");
                e.T("Aba Remessas e saldo");
                e.B("Período pela DATA DE ENVIO. Uma linha por ficha + operação + banca + serviço + preço, com o saldo completo (inclui retornos depois do período).");
                e.I("Saldo", "enviado − retornado. Linha vermelha = saldo negativo (voltou mais do que foi).");
                e.I("Situação", "PENDENTE (nada voltou), PARCIAL, CONCLUÍDA (voltou tudo) ou RETORNO EXCEDENTE.");
                e.I("Preço/peça", "serviço + acabamento (Resina/Strass).");
                e.B("Selecione uma linha para ver embaixo os movimentos dela (S = remessa, R = retorno) e o nº do fechamento, se já fechado.");
                e.T("Aba Retornos / apuração do período");
                e.B("Período pela DATA DO RETORNO. Mostra os retornos confirmados; FECHAMENTO vazio = ainda pendente.");
                e.B("O valor usa o preço da remessa. No rodapé: pendentes (retornos, peças e total). Retorno sem preço bloqueia o fechamento.");
                e.T("Gravar fechamento");
                e.B("Exige uma banca escolhida e a Ficha zerada (o fechamento confere todos os retornos pendentes da banca no período).");
                e.B("Mostra o resumo (retornos, peças, total) e pede confirmação. Cada retorno entra em um único fechamento: depois de fechado, não fecha de novo.");
                e.B("Se alguém lançou retorno entre a consulta e a gravação, o sistema pede para consultar de novo.");
                e.T("Aba Fechamentos gravados");
                e.B("Lista dos fechamentos da organização/filial (os filtros de período, banca e ficha não se aplicam aqui). Selecione um para ver os retornos incluídos.");
            });

            Add("RELATORIO", "Relatório / impressão", e =>
            {
                e.T("Para que serve");
                e.P("Mostra o relatório ou a etiqueta antes de imprimir (ordem de produção, etiquetas EAN, de estoque e selo).");
                e.T("Como usar");
                e.B("Use a barra de cima para imprimir, exportar (PDF, Excel...), mudar de página e dar zoom.");
                e.B("Os modelos ficam na pasta Rel ao lado do programa. Se faltar o modelo, aparece \"Modelo do relatório não encontrado\".");
                e.B("Nas etiquetas, a impressora vem do arquivo C:\\CCSTecno\\impressoras.txt. Sem ele, aparece \"Falta um arquivo de configuração da impressora!\".");
            });
        }

        //================================================================================ apontamento
        private static void TextosApontamento()
        {
            Add("APONTAMENTO", "Apontamento", e =>
            {
                e.T("Passo a passo");
                e.B("Escolha o Setor, o Centro de Trabalho e a Operação no alto. A grade \"Ordens Abertas\" mostra as ordens daquela operação.");
                e.B("Se precisar, filtre por Ordem, Pedido ou Produto e tecle Enter.");
                e.B("Clique na ordem: aparecem a foto do produto, a narrativa, as operações da ordem e os ciclos já apontados.");
                e.B("Aponte pela tecla de atalho ou pelo botão direito do mouse sobre a ordem.");
                e.T("Teclas de atalho (agem sobre a ordem selecionada)");
                e.I("F1", "apontar ciclo (início/fim), só em operação que aponta início e fim.");
                e.I("F2", "apontar quantidade (boas, refugo e terceiros).");
                e.I("F3", "encerrar a operação (pede operador e senha).");
                e.I("F5", "atualizar as listas. Depois de encerrar (F3) ou apontar por código de barras (F8), tecle F5 para ver a lista atualizada.");
                e.I("F6", "imprimir etiqueta.");
                e.I("F7", "informar parada do C.T.");
                e.I("F8", "apontar por código de barras.");
                e.I("F9", "desfazer um apontamento (exige senha de supervisor/PCP).");
                e.T("Cores");
                e.I("Ordens Abertas", "verde = a ordem tem saldo para apontar; cinza = operação já cumprida; branco = demais. Situação \"ATRASADA\" em vermelho = mais de 1 dia em aberto.");
                e.I("Ocultar operações cumpridas", "vem marcada. Desmarque para ver também as cumpridas (em cinza), por exemplo para encerrá-las com F3.");
                e.I("Ordens Alocadas (faixa de cima)", "ordens com ciclo em curso no C.T.: \"CICLO LONGO\" em laranja; \"ORDEM ENCERRADA\" em vermelho.");
                e.I("Operações da ordem", "linha verde = operação encerrada (EN).");
                e.T("Botão direito sobre a ordem");
                e.B("Imprimir Etiqueta / Etiqueta Simplificada / Ordem com Quantidade / Imprimir › Ordem.");
                e.B("Apontar Início/Fim, Apontar Quantidade, Encerrar Operação, Apontar por Código de Barras.");
                e.T("Foto e narrativa");
                e.B("\"Tela Cheia\" amplia a foto do produto. A narrativa traz a cor/observação da ordem.");
            });

            Add("APONTA_QTDE", "Apontar quantidade", e =>
            {
                e.T("Passo a passo");
                e.B("Confira a ordem, a operação e o \"Ainda pode apontar\" (verde = tem saldo; vermelho = já chegou no limite).");
                e.B("Em operação de injeção (fator de ciclo maior que 1), digite os CICLOS: a quantidade em peças é calculada sozinha (e vice-versa).");
                e.B("Digite a quantidade BOA. Se o C.T. tiver máquinas, escolha a máquina.");
                e.B("Digite a sua senha e tecle Enter ou clique em CONFIRMAR. O operador é identificado pela senha.");
                e.B("Marque \"Imprime Etiqueta\" para já imprimir a etiqueta da quantidade apontada.");
                e.B("Enter passa de campo; Esc fecha sem gravar.");
                e.T("Aba Refugo (quando a operação permite)");
                e.B("Escolha a ocorrência (\"...\" para buscar), digite a quantidade e clique em Inserir. Para tirar, botão direito › Excluir.");
                e.B("O refugo é gravado junto com o apontamento, ao CONFIRMAR.");
                e.B("NÃO some o refugo na quantidade boa. Se boa + refugo passar do permitido, aparece um aviso para conferir.");
                e.T("Aba Enviado a Banca (terceiros)");
                e.I("Remessa", "informe a banca (\"...\" para buscar) e o serviço (ou \"SEM SERVIÇO ADICIONAL\"); marque o acabamento Resina/Strass se houver. A tela mostra o valor por peça e o total. Depois da 1ª remessa o serviço fica travado.");
                e.I("Retorno", "mostra a banca da remessa. Se a remessa foi para mais de uma banca, escolha a banca que está devolvendo. Retorno acima do saldo pede confirmação.");
                e.T("Se der erro");
                e.B("A mensagem do sistema aparece na tela e nada é gravado. Corrija e confirme de novo.");
            });

            Add("APONTA_TEMPO", "Apontar início/fim", e =>
            {
                e.T("Passo a passo");
                e.B("Escolha o Operador.");
                e.B("Tipo: INÍCIO ao começar o ciclo, FIM ao terminar.");
                e.B("Se o C.T. tiver máquinas, escolha a máquina.");
                e.B("Digite a senha e tecle Enter (ou CONFIRMAR). Esc fecha sem gravar.");
                e.T("Regras");
                e.B("Só vale para operações que apontam início e fim.");
                e.B("Se o sistema recusar, a mensagem aparece na tela e nada é gravado.");
            });

            Add("APONTA_BARRAS", "Apontar por código de barras", e =>
            {
                e.T("Passo a passo");
                e.B("Escolha o Operador e digite a SENHA primeiro.");
                e.B("Leia o código de barras da ordem. O leitor tecla Enter sozinho e o apontamento é feito na hora.");
                e.T("O código");
                e.B("Formato: número da ordem + sequência da operação (3 dígitos) + tipo: 8 = início, 9 = fim. Ex.: 5140058 = ordem 514, operação 005, início.");
                e.B("Código com outro final ou curto demais é recusado com aviso.");
                e.T("Depois");
                e.B("A janela fecha sozinha quando grava. Na tela principal, tecle F5 para ver a lista atualizada.");
            });

            Add("ORDEM_QTDE", "Imprimir ordem com quantidade", e =>
            {
                e.T("Para que serve");
                e.P("Imprimir a ordem de produção com outra quantidade no cabeçalho (por exemplo, para dividir a ordem em partes).");
                e.T("Como usar");
                e.B("Digite a quantidade para imprimir (maior que zero) e clique em VISUALIZAR ORDEM DE PRODUÇÃO (ou Enter).");
                e.B("Só a quantidade do cabeçalho muda; materiais e roteiro continuam com os valores da ordem inteira.");
                e.B("Não grava nada no sistema.");
            });

            Add("AVISO_REFUGO", "Aviso: quantidade + refugo acima do permitido", e =>
            {
                e.T("Por que este aviso apareceu");
                e.P("A quantidade boa digitada somada ao refugo lançado passa do que ainda é permitido apontar nesta operação.");
                e.T("O que fazer");
                e.B("O refugo NÃO deve ser digitado também no campo Quantidade. Se as peças refugadas já estão na quantidade boa, clique em \"NÃO, VOLTAR E CORRIGIR\".");
                e.B("Só clique em \"SIM, FINALIZAR MESMO ASSIM\" se tiver certeza de que as quantidades estão certas.");
                e.B("Enter ou Esc = NÃO (volta sem gravar nada).");
            });

            Add("DESFAZER", "Desfazer apontamento", e =>
            {
                e.T("Para que serve");
                e.P("Desfazer um apontamento lançado errado, com autorização do supervisor/PCP. Fica registrado no histórico.");
                e.T("Passo a passo");
                e.B("A ordem selecionada já vem preenchida. Para outra ordem (inclusive encerrada), digite o número e clique em Buscar.");
                e.B("Selecione o apontamento: linha VERDE = pode desfazer; CINZA = não pode.");
                e.B("Escreva o motivo (pelo menos 5 letras) e a senha do supervisor/PCP.");
                e.B("Clique em DESFAZER APONTAMENTO SELECIONADO e confirme.");
                e.T("Regras");
                e.B("Só o apontamento mais novo de cada operação pode ser desfeito.");
                e.B("Não libera se o C.T. seguinte já apontou, ou se o estoque/reposição não permitem.");
                e.B("Se o apontamento deu entrada no estoque, a entrada é estornada junto.");
                e.B("Só autoriza o operador cadastrado como liberado para desfazer apontamento.");
                e.B("É tudo ou nada: se der erro, nada é desfeito.");
            });

            Add("ESCOLHE_OPERADOR", "Encerrar operação: operador", e =>
            {
                e.T("Para que serve");
                e.P("Confirmar quem está encerrando a operação (F3). Encerrar = a operação não recebe mais apontamento.");
                e.T("Como usar");
                e.B("Confira o operador (vem o da ordem) e digite a senha. Clique em CONFIRMAR.");
                e.B("Depois de encerrar, tecle F5 na tela principal para atualizar a lista.");
            });

            Add("ETIQUETA", "Impressão de etiqueta", e =>
            {
                e.T("Como usar");
                e.B("Digite a ordem e tecle Enter: os dados aparecem na prévia.");
                e.B("Confira a quantidade e a impressora e clique em Imprimir Etiqueta.");
                e.I("Etiqueta normal", "pedido, cliente, referência, cor e código de barras (produto + quantidade). Quantidade em número inteiro.");
                e.I("Etiqueta simplificada", "pedido, cliente, referências, ordem e ordem pai, sem código de barras. A quantidade vem com o total da ordem e pode ser alterada.");
                e.T("Impressora");
                e.B("A lista vem de C:\\CCSTecno\\impressoras.txt (sem o arquivo, aparecem as impressoras do Windows).");
                e.B("Se a impressora não estiver instalada nesta máquina, aparece um aviso.");
            });

            Add("NOVA_ORDEM", "Nova ordem", e =>
            {
                e.T("Como usar");
                e.B("Informe o produto (\"...\" para buscar); a composição padrão vem sozinha, e pode ser trocada.");
                e.B("Digite a quantidade e clique em Confirmar. O número da ordem criada aparece na tela.");
            });

            Add("BUSCA", "Pesquisar", e =>
            {
                e.T("Como usar");
                e.B("Digite parte do código ou do nome e tecle Enter (ou Filtrar).");
                e.B("Dê duplo clique na linha, ou selecione e clique em Selecionar.");
                e.B("Fechar no X volta sem escolher nada.");
            });

            Add("FOTO", "Foto do produto", e =>
            {
                e.P("Foto do produto da ordem selecionada, em tamanho original. Feche no X para voltar.");
            });
        }
    }
}
