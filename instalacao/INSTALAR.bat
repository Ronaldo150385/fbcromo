@echo off
setlocal
title FB Cromo - Instalacao do App de Apontamento v1.2.0
rem [2026-12-03 - RONALDO FAJAN]
rem Instala tudo que a maquina precisa para o app de apontamento:
rem   1) SAP Crystal Reports Runtime 13.0.25 (SP25) 32 bits - impressao da Ordem
rem   2) Fonte de codigo de barras C39HrP36DlTt (Code 39)
rem   3) O app em C:\FBCromo\Apontamento + atalho na Area de Trabalho
rem Pode rodar mais de uma vez: o que ja estiver instalado e pulado e o app e
rem atualizado por cima.

net session >nul 2>&1
if errorlevel 1 goto :ELEVAR

set "BASE=%~dp0Pre-requisitos"
set "MSI=%BASE%\crystal-CRRuntime_32bit_13_0_25.msi"
set "TTF=%BASE%\Fontes\c39hrp36dltt.ttf"
set "CR_GUID={0DB2FE07-5757-4D3F-82C1-DB76D26A15DF}"
set "ORIGEM=%~dp0App"
set "DESTINO=C:\FBCromo\Apontamento"
set "ERROS=0"

echo.
echo ============================================================
echo  [1/3] Crystal Reports Runtime 13.0.25 - 32 bits
echo ============================================================
reg query "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\%CR_GUID%" >nul 2>&1 && goto :CR_JA
reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\%CR_GUID%" >nul 2>&1 && goto :CR_JA
if not exist "%MSI%" goto :CR_SEM_ARQ
echo  Instalando... aguarde, leva alguns minutos.
msiexec /i "%MSI%" /qb /norestart
set "RC=%errorlevel%"
if "%RC%"=="0" echo  Instalado.
if "%RC%"=="3010" echo  Instalado. O Windows pede reinicio para concluir.
if not "%RC%"=="0" if not "%RC%"=="3010" echo  ERRO na instalacao do Crystal. Codigo: %RC%
if not "%RC%"=="0" if not "%RC%"=="3010" set "ERROS=1"
goto :FONTE

:CR_JA
echo  Ja instalado. Nada a fazer.
goto :FONTE

:CR_SEM_ARQ
echo  ERRO: instalador nao encontrado em "%MSI%"
set "ERROS=1"

:FONTE
echo.
echo ============================================================
echo  [2/3] Fonte de codigo de barras C39HrP36DlTt
echo ============================================================
if exist "%WINDIR%\Fonts\c39hrp36dltt.ttf" goto :FONTE_JA
if not exist "%TTF%" goto :FONTE_SEM_ARQ
copy /y "%TTF%" "%WINDIR%\Fonts\" >nul
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts" /v "C39HrP36DlTt (TrueType)" /t REG_SZ /d "c39hrp36dltt.ttf" /f >nul
rem Carrega a fonte na sessao atual, para valer sem precisar sair do Windows
powershell -NoProfile -Command "Add-Type -Namespace W -Name G -MemberDefinition '[DllImport(\"gdi32.dll\", CharSet=CharSet.Unicode)] public static extern int AddFontResource(string f);'; [void][W.G]::AddFontResource($env:WINDIR + '\Fonts\c39hrp36dltt.ttf')"
if not exist "%WINDIR%\Fonts\c39hrp36dltt.ttf" goto :FONTE_ERRO
echo  Instalada para todos os usuarios.
goto :APP

:FONTE_JA
echo  Ja instalada. Nada a fazer.
goto :APP

:FONTE_SEM_ARQ
echo  ERRO: fonte nao encontrada em "%TTF%"
set "ERROS=1"
goto :APP

:FONTE_ERRO
echo  ERRO ao copiar a fonte para %WINDIR%\Fonts
set "ERROS=1"

:APP
echo.
echo ============================================================
echo  [3/3] App de Apontamento v1.2.0 em %DESTINO%
echo ============================================================
if not exist "%ORIGEM%\AcompanhamentoEXP.exe" goto :APP_SEM_ARQ

:APP_ABERTO
tasklist /fi "imagename eq AcompanhamentoEXP.exe" 2>nul | find /i "AcompanhamentoEXP.exe" >nul
if errorlevel 1 goto :APP_COPIA
echo  O app esta aberto nesta maquina. Feche o app e pressione uma tecla.
pause >nul
goto :APP_ABERTO

:APP_COPIA
robocopy "%ORIGEM%" "%DESTINO%" /E /R:2 /W:2 /NFL /NDL /NJH /NJS /NP >nul
if errorlevel 8 goto :APP_ERRO
powershell -NoProfile -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('CommonDesktopDirectory') + '\FB Cromo Apontamento.lnk'); $s.TargetPath='%DESTINO%\AcompanhamentoEXP.exe'; $s.WorkingDirectory='%DESTINO%'; $s.IconLocation='%DESTINO%\AcompanhamentoEXP.exe,0'; $s.Save()"
echo  Instalado. Atalho "FB Cromo Apontamento" criado na Area de Trabalho.
goto :FIM

:APP_SEM_ARQ
echo  ERRO: app nao encontrado em "%ORIGEM%"
set "ERROS=1"
goto :FIM

:APP_ERRO
echo  ERRO ao copiar o app para %DESTINO%
set "ERROS=1"

:FIM
echo.
echo ============================================================
if "%ERROS%"=="0" echo  Concluido. Abra o app pelo atalho "FB Cromo Apontamento".
if not "%ERROS%"=="0" echo  Terminou com ERRO - veja as mensagens acima.
echo ============================================================
echo.
pause
exit /b

:ELEVAR
echo Pedindo permissao de administrador...
powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
exit /b
