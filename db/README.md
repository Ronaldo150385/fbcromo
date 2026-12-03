# Banco — FB Cromo (Oracle, OCPDB1036)

Fontes PL/SQL aplicados em produção, versionados junto com o app porque o
apontamento é os dois lados: a tela e a procedure que grava.

```
atual/              fontes como estão em produção
ddl/                criação de tabelas CCS
consultas/          consultas de apoio (não são objetos do banco)
backup_20260916/    fontes ANTES das alterações de 16/09 — rollback
```

Só objetos com prefixo **CCS** ou **CUS** são alterados. Objeto nativo do Mega
(`MAN_`, `PRO_`, `EST_`, `ADM_`…) é lido, nunca modificado.

---

## Alterações de 17/11/2026 (4) — Desfazer apontamento pelo app (F9)
Objetos novos:
- `CCS_P_APT_DESFAZER`, `CCS_P_APT_DESFAZER_LISTA`, `CCS_F_APT_DESFAZER_BLOQUEIO` e `CCS_F_APT_DESFAZER_SALDO`
  (fontes em `atual/`);
- o histórico `CCS_TB_APT_DESFEITO*`;
- a coluna `PRO_CADOPERADORCMPESP.OPD_BO_DESFAZ_APT`.

Regras, testes e volta: `deploys/fbcromo/desfazer-apontamento-20261117/README.md`.

## Alterações de 17/11/2026 (3) — Operação sem saldo depois de CT com refugo

**Caso:** na 109934 o desgalho (seq. 60) fechou com 12.890 boas + 198 de refugo, e mesmo assim a
PESAGEM (op. 204, seq. 70) aceitou 13.088. As operações com `OPR_BO_CONTROLASALDO = 'N'` não olham
o CT anterior.

**Mudança em `CCS_P_APONTA_ORDEM_APP_V2`** (logo depois da checagem de saldo da view): se a operação
é **sem saldo** e algum CT anterior **com saldo** teve refugo, o limite passa a ser as boas do último
CT com saldo antes dela, menos o que já foi feito na operação.
- Sem refugo antes, nada muda. Esse foi o pedido do cliente: a PESAGEM INJEÇÃO passa do injetado por
  causa da balança e do acréscimo, e continua livre.
- Impacto medido desde 01/10: só a 109934 teria sido barrada.
- Backup / volta: `oracle-soap-cli/_bkp_fbcromo_CCS_P_APONTA_ORDEM_APP_V2_202611171700.sql`.
- **Dado corrigido:** o apontamento 271988 (pesagem da 109934) foi de 13.088 para 12.890, e a ordem
  foi recalculada. O backup da linha está na tabela `MEGA.CCS_BKP_APO_109934_20261117`.

**"Ainda pode apontar" na tela Apontar Ordem**
- **Função nova `CCS_F_APT_SALDO_DISPONIVEL(org, fil, seq, ordem, seq_operacao)`:** devolve quanto
  ainda passa nas travas da V2. A regra é:
  - operação concluída → 0;
  - senão, o `SALDO_APO` da view, limitado pelo `APO_MAX` quando a operação não é a 1ª e pela trava
    do refugo acima.
  - Em falha devolve NULL.
  - **Se uma trava mudar na V2, esta função muda junto.**
- **App:** a `frmApontaOrdem` ganhou o `lblSaldoDisponivel`, em negrito, ao lado de "Quantidade que ja
  foi apontada": fica verde quando há saldo e vermelho quando é 0.
  - O valor vem de `Controller.GetSaldoDisponivel`. Se a consulta falhar, a linha fica escondida.
  - Pacote: `FB_Cromo_Apontamento_Install_20261117_SaldoDisponivel` (+ .zip).

## Alterações de 17/11/2026 (2) — Refugo nas operações intermediárias

Decisões do cliente:
- a ordem só fecha quando boas + refugo (todas as etapas) ≥ qtde;
- a reposição continua nos dois níveis: semi no meio do processo e acabado + semi no final;
- refugo não movimenta estoque nem baixa demanda.

Como era (verificado em 17/11):
- Fora da última operação, a V2 aponta pela `CCS_P_APONTA_SEMDDE_ORDEM`, que grava
  `APO_RE_QUANTIDADEREF = 0` fixo. O refugo lançado no app ficava pendente ('N')
  na `CCS_TB_APT_SUBPRODUTO`.
- Na última operação, só as boas entram no estoque (EDO / TPM 9). Não há
  movimento RF nem baixa de demanda (MP sai por requisição avulsa).
- O encerramento é feito pela `P_PROCESSOPENDENTEAPONTAMENTO` (sem prefixo CCS,
  não alterar), que fecha **toda** ordem com recebido + refugado ≥ qtde.

**`atual/CCS_P_APT_GRAVA_REFUGO_OPER.sql`** (nova, já criada no banco, VALID)
- Grava o refugo e os motivos (somados por motivo) no apontamento que a SEMDDE
  acabou de inserir.
- Marca o lançamento como apontado.
- Recalcula `ORD_RE_QTDE_REFUGADA` com o total de todas as operações.
- Encerra a ordem se boas + refugo ≥ qtde.
- Sem COMMIT. Erro sobe para a V2, que desfaz o apontamento.
- Testes com desfazer no final (ordem 98533):
  - 380 + 20 na op. 40 deixou a op. 60 com saldo 380 e a ordem AB com 20 refugadas;
  - 0 + 400 encerrou a ordem.

**`atual/CCS_F_APT_OPER_CONCLUIDA.sql`** (nova, já no banco, VALID) — operação
concluída = boas + refugo da operação ≥ qtde da ordem − refugo das operações
anteriores com saldo. Exemplo: ordem 400 com 20 refugadas no verniz top → o desgalho
conclui com 380. Saldo 0 com a etapa anterior ainda no meio **não** conta como
concluída. Remessa/retorno de terceiros ficam fora (NULL). O cálculo é feito na hora,
sem `POD_ST_SITUACAO='EN'`, para que o estorno reabra a operação sozinho.
- Teste com desfazer (98533):
  - verniz 380+20 → op40 S, op60 N/380;
  - + desgalho 380 → op60 S;
  - verniz 200 + desgalho 200 → op60 N com saldo 0.
- Histórico desde 01/10: quase só ordens canceladas teriam sido barradas; casos
  reais foram só a 98422 (+25) e a 101210 (+5.376).

**`atual/CCS_P_APONTA_ORDEM_APP_V2.sql`** — **publicada em 17/11 11:48** (35 KB, via
`deploy-grande.js`: CCS_TB_DEPLOY_TMP + DBMS_SQL). Backup da produção:
`oracle-soap-cli/_bkp_fbcromo_CCS_P_APONTA_ORDEM_APP_V2_202611171200.sql`.
- Bloqueia o 'APT' em operação concluída: "OPERAÇÃO JÁ CONCLUÍDA...".
- Chama `CCS_P_APT_GRAVA_REFUGO_OPER` depois da SEMDDE e antes da `P_ATUALIZA_PROG_ORDEM`.

**`atual/CCS_PCK_APONTAMENTO.sql`** — **ressincronizado com a produção** (o arquivo
estava sem a "Ordem Pai" de 16/10). Mudança: a grade
(`P_GET_ORDENS_ABERTAS_INT`) ganhou `POD_REF_ANT` (refugo das operações anteriores),
e `CUMPRIDA` e o "Ocultar cumpridas" passam a descontá-lo. Assim o desgalho com
380/400 sai da tela. **Publicado em 17/11 11:49** (`deploy-grande.js`). Backup:
`oracle-soap-cli/_bkp_fbcromo_CCS_PCK_APONTAMENTO_BODY_202611171200.sql`.

**Volta rápida** (se algo der errado): `node deploy-grande.js ../../../oracle-soap-cli/_rollback_fbcromo_CCS_P_APONTA_ORDEM_APP_V2_202611171200.sql CCS_P_APONTA_ORDEM_APP_V2`
e `... _rollback_fbcromo_CCS_PCK_APONTAMENTO_BODY_202611171200.sql CCS_PCK_APONTAMENTO`.

**Teste do ciclo completo (com desfazer, autorizado em 17/11), ordem 98533:** verniz 380+20 → desgalho 380 →
pesagem 380 sem refugo: operações concluídas em sequência, ordem EN com rec 380 + ref 20 = 400, estoque ED 380 / EDO 380.

**`CCS_P_APT_AVISO_QTDE_REFUGO`** — em operação concluída devolve OK, porque quem
barra é a V2. Já em produção.

**`atual/CCS_P_APT_AVISO_QTDE_REFUGO.sql`** — na última operação sem controle de
saldo (pesagem do injetado, 204), o permitido = boas da última etapa com saldo −
já apontado nela. Exemplo: a 96504 tinha 3.330 pesadas com 24 injetadas. Já em
produção. Backup: `oracle-soap-cli/_bkp_fbcromo_CCS_P_APT_AVISO_QTDE_REFUGO_202611171100.sql`.

---

## Alterações de 17/11/2026 — Aviso de quantidade boa + refugo

Desde 09/11 o refugo passou a ser digitado também como quantidade boa (ex.: ordem
108651, op. 100: saldo 176, apontado 176 bons + 176 de refugo). O recebido fecha
igual ao pedido, o estoque entra a mais e a reposição não sai, porque o processo
oficial repõe pedido − recebido. A trava da V2 compara só a quantidade boa com o
`POD_RE_QTDE_APO_MAX` e deixa o refugo de fora.

Decisão do cliente: **avisar, não bloquear**.

**`atual/CCS_P_APT_AVISO_QTDE_REFUGO.sql`** (nova, só leitura)
- Soma o refugo pendente da transação (`CCS_TB_APT_SUBPRODUTO` pelo `SYS_GUID`) e
  compara quantidade + refugo com o `POD_RE_QTDE_APO_MAX` da
  `CCS_VW_SALDO_PROG_ORDEM_APO_NEW`, a mesma regra de saldo da V2.
- `RETORNO = 'AVISO'` quando passa do permitido.
- Devolve `'OK'` nestes casos: sem regra de saldo; quando a própria V2 já vai
  recusar (boa sozinha acima do saldo, fora da 1ª operação), para não avisar duas
  vezes pelo mesmo motivo; e em qualquer falha.

- **Correção no mesmo dia:** o permitido passou a ser o `POD_RE_QTDE_SALDO_APO` (o que
  resta). Nas operações com `OPR_BO_PERMITE_TOL='S'` (102, 106, 205), o
  `POD_RE_QTDE_APO_MAX` é o **total** da ordem × tolerância, sem descontar o já
  apontado, e o caso da 108651 não avisava. O APO_MAX continua sendo usado só para
  saber se a V2 vai recusar. Backup da 1ª versão:
  `oracle-soap-cli/_bkp_fbcromo_CCS_P_APT_AVISO_QTDE_REFUGO_202611171000.sql`.

**App:** `frmApontaOrdem.Apontar()` chama a rotina antes da banca e da V2. Com
`AVISO`, abre o `frmAvisoRefugo` (faixa amarela com ⚠, números, pergunta). O padrão
de Enter, Esc e foco é **NÃO**. Com SIM, o apontamento segue igual a antes.

Pacote: `FB_Cromo_Apontamento_Install_20261117_AvisoRefugo` (= Servicos de 05/11 + aviso).

---

## Alterações de 05/11/2026 — Enviado a Banca

Remessa e retorno de industrialização são um **par de operações** da ordem: a
REMESSA no CT 30102 (operações 303/305/307/309) e o RETORNO no CT 30103
(304/306/308/310), logo depois. Até aqui, nada registrava para qual fornecedor o
material tinha ido.

**`ddl/CCS_TB_APT_BANCA.sql`**
- `CCS_TB_APT_BANCA_CT` diz qual CT é remessa (`S`) e qual é retorno (`R`).
  `APC_BO_OBRIGATORIO` nasce `'N'`; com `'S'`, a V2 recusa remessa sem banca
  (erro -20951). Só ligar depois que todas as estações estiverem com o exe de 05/11.
- `CCS_TB_APT_BANCA` tem uma linha por apontamento: `S` = banca informada na saída,
  `R` = conferência do retorno, com a banca copiada da remessa
  (`APB_IN_CODIGO_REM` / `PLF_IN_SQOPERACAO_REM`).

**`atual/CCS_PCK_APT_BANCA.sql`** (novo)
- `P_GET_BANCAS`: busca do `frmBusca`, todos os fornecedores ativos (código, nome,
  razão social ou CNPJ).
- `P_GET_DADOS_BANCA`: devolve `TIPO_TERCEIRO` (REMESSA/RETORNO/NAO) e a banca da
  remessa, com o enviado e o retornado.
- `P_GRAVA_BANCA`: o app grava a banca como **pendente** (`P`) para o `SYS_GUID` da
  tela, antes de chamar a V2.
- `P_CONFIRMA_BANCA`: chamada pela V2 **antes do COMMIT**. Confirma a remessa ou
  grava a linha do retorno. Remessa sem banca (exe antigo) também vira linha `C`,
  com o fornecedor vazio.

**`atual/CCS_P_APONTA_ORDEM_APP_V2.sql`**
- Uma chamada a `P_CONFIRMA_BANCA` antes do `COMMIT` final, só em `APT`.
- Só o -20951 interrompe o apontamento. Qualquer outra falha do package (por
  exemplo, ficar inválido) é ignorada ali, para não parar o apontamento das outras
  operações.
- Este arquivo foi ressincronizado com a produção: estava sem a alteração de 28/10.

**App:** aba "Enviado a Banca" no `frmApontaOrdem`. Na remessa a aba é obrigatória;
no retorno é só leitura, e o título da aba já mostra a banca. O `frmBusca` ganhou
`pacote` para pesquisar fora do `CCS_PCK_APONTAMENTO`.

**`consultas/rel_banca_remessa_retorno.sql`**: enviado × retornado por banca. O
retorno não é travado pela quantidade enviada, e a diferença aparece aqui.

> Backup da V2 anterior: `MEGA.CCS_TB_CODE_BACKUP_CDX`, tag
> `antes_enviado_banca_20261105`, e o arquivo
> `oracle-soap-cli/_bkp_fbcromo_CCS_P_APONTA_ORDEM_APP_V2_202611051000.sql`.
> Rollback: recompilar esse fonte. O package e as tabelas podem ficar no banco.

---

## Alterações de 16/09/2026

### `CCS_PCK_APONTAMENTO`

**Refugo por operação.** `P_GET_DADOS_ORDEM` devolvia `PERMITE_REGUGO='S'` apenas
quando a operação apontada era a última da ordem — refugo em etapa intermediária
não tinha por onde ser registrado. Passou a liberar em toda operação **produtiva**,
identificada por `OPR_BO_CONTROLASALDO='S'`. As operações opcionais (remessa e
retorno de industrialização) seguem sem a aba, por serem só movimentação.

> O nome da coluna `PERMITE_REGUGO` foi mantido com o erro de digitação original:
> é por ele que o app lê o retorno em `frmApontaOrdem.getDadosOrdem`.

**Colunas de refugo na grid.** `P_GET_ORDENS_ABERTAS_INT` ganhou `Qtde Refugada` e
`Apontado + Refugado`. `Qtde Restante` e `Ciclos Restantes` passaram a descontar os
dois — antes a tela mostrava saldo que o banco já não deixava apontar.

**`P_GET_CICLOS_ORDEM` — `OR` reescrito como `UNION ALL`.** O predicado seletivo
(`ORD_IN_CODIGO = pORDEM`) estava dentro de um `OR`, e o único predicado fora dele
era `ORG_IN_CODIGO`. Quando o otimizador não expandia esse `OR`, sobrava como acesso
único o índice `IDX$$_00330002`, sobre `PRO_APONTAORDEM(ORG_IN_CODIGO)` — coluna com
**um único valor distinto em 213 mil linhas**. O range scan lia a tabela toda e o
nested loop com 7 tabelas em cima gerava **232 milhões de buffer gets: 37 minutos
por execução**, prendendo a thread do gateway até a API parar de responder (503).

As duas pernas do `OR` são mutuamente exclusivas (`= pORDEM` × `IS NULL`), então o
`UNION ALL` devolve o mesmo conjunto — conferido em 4 ordens, mesma contagem e mesma
assinatura de conteúdo. E, sem `OR`, não existe expansão para o otimizador deixar de
fazer: o plano ruim deixa de ser alcançável. Medido depois: 1.056 a 16.229 gets por
execução, contra 232.267.679.

> Os índices `IDX$$_00330002` e `IDX$$_00330003` (criados em 14/09, sobre colunas de
> valor único) continuam no banco. Esta consulta não depende mais deles, mas qualquer
> outra com `OR` na mesma forma pode cair na mesma armadilha.

### `CCS_P_ATUAPONTA_ESTOQUE_ORD`

**Total de refugo da ordem.** Era gravado por atribuição (`ord_re_qtde_refugada = `
refugo daquela operação, com o acúmulo comentado) e só no fechamento da última
operação. Passou a ser **recalculado por soma dos apontamentos**: idempotente,
reexecutar não duplica e o estorno se reflete sozinho.

**Vínculo de auditoria.** Passou a gravar `APO_IN_SEQUENCIA` em
`CCS_TB_APT_SUBPRODUTO` — a coluna existia e nunca era preenchida, então não havia
como ligar um refugo ao apontamento que o consumiu.

**Abatimento da quantidade necessária** das operações seguintes ficou restrito às
operações **sem** controle de saldo. Onde `OPR_BO_CONTROLASALDO='S'`, o saldo vem de
`CCS_F_SALDO_ORD_OP_APO`, que já entrega apenas o produzido da operação anterior — a
subtração ali não mudava o saldo, só reescrevia o plano original, sem rastro e sem
volta no estorno.

**Bloqueio por refugo pendente.** O laço sobre `CCS_TB_APT_SUBPRODUTO` olhava apenas
ordem + operação, enquanto o bloco que **consome** o refugo filtra por
`APTS_ST_SYSGUID`. A assimetria fazia um apontamento correto quebrar por pendência
alheia — a ordem 92014 recusou 162 peças por um lançamento de 100 em aberto, e dois
operadores na mesma ordem/operação derrubavam um ao outro. Agora o laço filtra pelo
**GUID da transação corrente**, e a mensagem diz o que fazer em vez de
`APONTAMENTO DE SUBPRODUTO NÃO ESTA CONFIGURADO`.

> O bloco de movimentação de estoque do refugo (almoxarifado 12 REPROVAÇÃO, ações
> 464/485, tipos 17/770) **segue desativado** por decisão de negócio — o `RAISE` é a
> primeira linha do laço e todo o código abaixo dele é inalcançável. Os cadastros
> existem, se um dia for necessário ligar.

### `CCS_P_GERA_OPR_COMPL_REFUGO` (novo) + `CCS_TB_OPR_COMPL_REFUGO`

Ordem **OPR complementar** do refugo, no nível do **componente**.

A demanda entra pelo acabado e desce pela estrutura: o pedido gera a ordem do
acabado (grupo 157 BASE) e a explosão gera a do injetado (grupo 141), amarrada
pelo `ORD_IN_CODIGO_PRINC`. Quando o **injetado** refuga, ele encerra entregando
menos do que o acabado precisa — caso 90763/90764: o acabado demanda 500 do
injetado 10953, o injetado entregou 475 e o estoque ficou em 475. Como esta base
não deixa a operação seguinte andar sem saldo, o acabado ficaria estrangulado.

O processo oficial (`CCS_P_GERA_ORD_PDV_FABE_REP`) **não cobre isso, e está certo
em não cobrir**: ele age por pedido, no nível do acabado, e só depois que todas as
ordens do item fecham (`EXISTE_ORDEM_ABERTA = 'N'`). Aqui o acabado ainda está
aberto e precisa do saldo antes de rodar.

A rotina repõe o componente para a **mesma** ordem principal — não cria acabado
novo. Nasce tipo **OPR** e situação **FP**, como as do processo oficial. A
quantidade é `LEAST(demanda − entregue, refugado)`: diferença por qualquer outro
motivo não é assunto dela.

> Roda **depois** do commit do apontamento e não propaga exceção — uma falha aqui
> nunca pode invalidar um apontamento já gravado. O registro de controle é gravado
> **antes** de `CCS_P_INSERE_PROG_ORDEM` (que comita por dentro), senão uma falha
> no meio deixaria ordem órfã sem registro e passível de duplicata.

Ainda **não há gancho automático**: a procedure só roda se for chamada.

### Dados

71 linhas órfãs removidas de `CCS_TB_APT_SUBPRODUTO` (29 ordens, 51.453 unidades):
refugo lançado na tela e nunca consumido por um apontamento. Backup em
`MEGA.CCS_TB_APT_SUBPROD_ORFAS_160926`, reversível por `INSERT` de volta.

A causa segue aberta: **o refugo é gravado ao clicar, antes do CONFIRMAR**. Enquanto
for assim, órfã volta a nascer sempre que alguém lança e fecha a tela.

---

## `consultas/rel_refugo_apontado.sql`

Refugos apontados por ordem, operação, operador e motivo.
Parâmetros: `:pORDEM` (zero = todas), `:pDT_INICIAL`, `:pDT_FINAL`.

A operação está no grão de propósito: somar a ordem inteira infla o número, porque a
mesma peça é apontada em cada etapa do roteiro (a ordem 90764, de 500 peças, somava
975). Os joins do motivo e do operador são **outer**: registro sem motivo lançado ou
sem operador aparece assim mesmo, em vez de sumir justamente no caso que pede atenção.
# Terceiros: servicos e fechamento — 05/11/2026

**Atualizacao posterior: servicos sem raiz.** Cadastro recarregado com 19 combinacoes de servico/preco da tabela original, sem filtro por produto. Fonte/migracao: `servicos-sem-raiz.js`. Pacote atual: `FB_Cromo_Apontamento_Install_20261105_Servicos.zip`. Registro: `chats/fbcromo/2026-11-05 - Servicos de terceiros sem validacao de raiz.md`. A carga por raiz abaixo e historica e nao deve ser repetida.

Cadastro por raiz do produto + servico: `ddl/CCS_TB_BANCA_SERVICO.sql`, carga de 46 combinacoes em `ddl/CCS_TB_BANCA_SERVICO_CARGA.sql`. Objetos publicados na FB Cromo. Nao repetir a carga.

Package `CCS_PCK_BANCA_SERVICO` e trigger `CCS_TRG_BANCA_SERVICO`; `CCS_PCK_APT_BANCA` preserva preco na remessa e herda no retorno. Fechamento por data do retorno, com trava contra duplicidade, conferencia da previa e historico. Forms Mega 901258/901259 em Materiais / Customizacoes / Servicos de Terceiros. Fontes em `mega-forms/fbcromo` na raiz do workspace.

Pacote: `FB_Cromo_Apontamento_Install_20261105_Terceiros.zip`. Registro completo em `chats/fbcromo/2026-11-05 - Terceiros cadastro de servicos e fechamento por periodo.md`. Build e testes aprovados; instalacao nas estacoes e abertura dos forms no cliente Mega ainda pendentes.


# Acabamento terceiro (Resina/Strass) — 30/11/2026

Preço por peça na **tabela de preço 2 / tipo 1** do Mega (`VEN_PRECOPRODUTO`), somado ao serviço da
remessa (CT 30102). Na aba "Enviado a Banca", a remessa tem a caixa "Acrescentar acabamento" (valor
da tabela) e o serviço passa a ser opcional (`(SEM SERVIÇO ADICIONAL)` = código 0). É preciso ter serviço e/ou acabamento.

- **Preço:** 1ª remessa da família (`ORD_IN_CODIGO_PRINC` + mesmo produto), depois o item exato, depois
  o modelo (raiz) quando os itens cadastrados do modelo têm um preço único. Com preços diferentes
  (resina × strass), sai sem acabamento e pede o cadastro do item. Item sem preço: segue sem acabamento.
- **Uma vez por ordem:** envio adicional da mesma operação segue a 1ª remessa dela; outra remessa
  da ordem fica travada em "já cobrado na seq X". Remessas anteriores a 30/11 ficam sem acabamento.
- **Banco:** `ddl/CCS_TB_APT_BANCA_ACAB.sql` (`APB_CH_ACAB`, `APB_RE_PRECO_ACAB`,
  `APB_ST_ORIGEM_ACAB`, `BFI_RE_PRECO_ACAB`); `CCS_PCK_BANCA_SERVICO` (`P_CALC_ACAB`,
  `P_GET_ACABAMENTO`, `P_PREPARA2`; `P_PREPARA` = exe antigo, com o acabamento padrão);
  `CCS_PCK_APT_BANCA` (confirma e recalcula sob o lock da ordem, o retorno herda, a `P_GET_DADOS_BANCA` traz
  o acabamento). `PRECO` nos movimentos e `BFI_RE_PRECO` no fechamento = serviço + acabamento.
- Backup: `CCS_TB_CODE_BACKUP_CDX` tag `antes_acab_terceiro_20261130` e `acab-terceiro-backup/`.
- Testes: `test-acab-terceiro.js` (tudo em ROLLBACK, inclusive os preços de teste na tabela 2).
- App: compilado em 30/11 e aberto para avaliação; **pacote ainda não gerado** (mais ajustes virão).

## Várias bancas na mesma remessa — 30/11/2026 (tarde)

A ordem pode sair aos poucos e ser dividida entre bancas. **O serviço é único por ordem/operação**
(o da 1ª remessa, qualquer banca); a banca é livre em cada envio. O acabamento segue a 1ª remessa da operação.
- `CCS_PCK_BANCA_SERVICO`: `P_PREPARA2` sem trava de banca; `P_GET_ACABAMENTO` devolve
  `SERV_TRAVADO`/`SERV_CODIGO` (o app trava o combo); `P_GET_BANCAS_OPERACAO` (enviado/retornado/saldo
  por banca, na remessa ou no retorno); `P_PREPARA_RETORNO` (banca escolhida no retorno, linha 'R' pendente).
- `CCS_PCK_APT_BANCA.P_CONFIRMA_BANCA`: na remessa, sem trava de banca; no retorno, usa a pendente
  da transação (banca escolhida) e herda preço/serviço/acabamento da remessa daquela banca. Sem pendente
  (exe antigo) = última banca, como antes. Com remessa dividida, o exe antigo atribui o retorno errado.
- App: retorno com combo da banca (uma banca = já selecionada) e aviso Sim/Não quando passa do saldo dela.
- `consultas/rel_banca_remessa_retorno.sql` agrupa por banca.
- Backup: tag `antes_multibanca_20261130` (+ `backup-antes_multibanca_20261130/`). Testes: `test-acab-terceiro.js bancas servico`.

## Desfazer apontamento de terceiros — 30/11/2026

O F9 (desfazer) passou a aceitar remessa e retorno de terceiros. A trava fixa de 17/11 caiu.
- `CCS_PCK_BANCA_SERVICO.P_BANCA_DO_APONTAMENTO` acha o registro da banca do apontamento:
  último 'C' da operação, mesma quantidade, confirmado até 10 minutos do apontamento. Se não achar, bloqueia ("procure o TI").
  Bloqueia também:
  - remessa: quando a banca já devolveu mais do que sobraria sem ela;
  - retorno: quando já entrou em fechamento.
- `CCS_F_APT_DESFAZER_BLOQUEIO` (regra 2) usa a procedure acima.
- `CCS_P_APT_DESFAZER` (passo 3b): o registro da banca vira `APB_CH_SITUACAO = 'D'`, com `DES_IN_CODIGO`
  apontando para o `CCS_TB_APT_DESFEITO`. Não apaga nada, e todas as consultas usam só 'C'.
- DDL: `ddl/CCS_TB_APT_BANCA_DESFEITO.sql` (constraint P/C/D + coluna `DES_IN_CODIGO`).
- Backup: tag `antes_desfazer_banca_20261130`. Sem troca de exe.
- **Deploy:** a spec nova da `CCS_PCK_BANCA_SERVICO` invalida o body até o body novo subir. Publicar spec e body
  em seguida (em 30/11 ficaram cerca de 20 s inválidos, sem apontamento de terceiros nesse intervalo).
