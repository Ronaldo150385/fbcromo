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
| `instalacao/` | `INSTALAR.bat` e `LEIA-ME.txt` do pacote de instalação |

## Compilar

1. Copie `AcompanhamentoEXP/src/Model/Conexao.Segredo.cs.exemplo` para
   `Conexao.Segredo.cs` na mesma pasta e preencha usuário e senha do banco.
   Esse arquivo **não vai para o git**.
2. Abra `Apontamento.sln` no Visual Studio (restaurar os pacotes NuGet) ou rode:

   ```
   MSBuild AcompanhamentoEXP\Apontamento.csproj /t:Build /p:OutDir=bin\v1.2.0\
   ```

Pré-requisito na máquina de desenvolvimento e nas estações: SAP Crystal Reports
Runtime 13.0.25 de 32 bits.

## Instalar nas máquinas

O pacote completo (app + Crystal Runtime + fonte de código de barras) fica
anexado na Release `v1.2.0` do GitHub, porque o instalador do Crystal passa do
limite de tamanho de arquivo do repositório. Na máquina: descompactar, rodar
`INSTALAR.bat` como administrador e abrir pelo atalho "FB Cromo Apontamento".
