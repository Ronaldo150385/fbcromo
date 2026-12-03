# FB Cromo - App de Apontamento

App WinForms (.NET Framework 4.6, 32 bits) do chão de fábrica da FB Cromo:
apontamento de ordens, terceiros, etiquetas, Meta MMD, Metas da Injeção e
Estatísticas por Setor. Fala com o Oracle do Mega pelo web service SOAP
configurado no `App.config`.

Versão atual: **1.2.0** (03/12/2026). Histórico em [CHANGELOG.md](CHANGELOG.md).

## Pastas

| Pasta | Conteúdo |
|---|---|
| `AcompanhamentoEXP/` | Fonte do app (`Apontamento.csproj`) |
| `db/atual/` | Fontes PL/SQL que o app usa (o que está em produção) |
| `db/ddl/` | DDL de tabelas customizadas |
| `db/v1.2.0/` | Scripts aplicados no banco na v1.2.0 (Estatísticas por Setor e Metas) |

## Compilar

1. Copie `AcompanhamentoEXP/src/Model/Conexao.Segredo.cs.exemplo` para
   `Conexao.Segredo.cs` na mesma pasta e preencha usuário e senha do banco.
   Esse arquivo **não vai para o git**.
2. Abra `Apontamento.sln` no Visual Studio (restaurar os pacotes NuGet) ou rode:

   ```
   MSBuild AcompanhamentoEXP\Apontamento.csproj /t:Build /p:OutDir=bin\v1.2.0\
   ```

## Usar o app

O app roda direto da pasta de saída do build: basta `AcompanhamentoEXP.exe`,
`AcompanhamentoEXP.exe.config` e a pasta `Rel\` (relatório da Ordem de Produção).

Para imprimir a Ordem de Produção, a máquina precisa de:
- SAP Crystal Reports Runtime 13.0.25 de 32 bits;
- fonte de código de barras C39HrP36DlTt (Code 39).
