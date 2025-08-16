@echo off
REM Git Auto Commit & Push Script para Windows (Batch)
REM Autor: Rodrigo
REM Data: 16 de Agosto, 2025
REM Descrição: Escaneia subpastas e faz commit/push automático em repositórios Git

setlocal enabledelayedexpansion

REM Variáveis padrão
set "COMMIT_MESSAGE=Auto-commit: %date% %time%"
set "DRY_RUN=false"
set "VERBOSE=false"

REM Processar argumentos
:parse_args
if "%~1"=="" goto :start_script
if /i "%~1"=="-m" (
    set "COMMIT_MESSAGE=%~2"
    shift
    shift
    goto :parse_args
)
if /i "%~1"=="--message" (
    set "COMMIT_MESSAGE=%~2"
    shift
    shift
    goto :parse_args
)
if /i "%~1"=="-d" (
    set "DRY_RUN=true"
    shift
    goto :parse_args
)
if /i "%~1"=="--dry-run" (
    set "DRY_RUN=true"
    shift
    goto :parse_args
)
if /i "%~1"=="-v" (
    set "VERBOSE=true"
    shift
    goto :parse_args
)
if /i "%~1"=="--verbose" (
    set "VERBOSE=true"
    shift
    goto :parse_args
)
if /i "%~1"=="-h" goto :show_help
if /i "%~1"=="--help" goto :show_help

echo [91mOpcao desconhecida: %~1[0m
goto :show_help

:show_help
echo Git Auto Commit ^& Push Script
echo.
echo Uso: %~nx0 [opcoes]
echo.
echo Opcoes:
echo   -m, --message MSG    Mensagem personalizada do commit
echo   -d, --dry-run        Executar em modo simulacao (nao faz alteracoes)
echo   -v, --verbose        Mostrar mais detalhes
echo   -h, --help          Mostrar esta ajuda
echo.
echo Exemplos:
echo   %~nx0                                    # Commit com mensagem padrao
echo   %~nx0 -m "Minha mensagem"               # Commit com mensagem personalizada
echo   %~nx0 --dry-run                         # Simular execucao
echo   %~nx0 -v                                # Modo verbose
exit /b 0

:start_script
echo [92m🚀 Iniciando Git Auto Commit ^& Push[0m
echo [96m📂 Diretorio atual: %CD%[0m
echo [96m💬 Mensagem do commit: %COMMIT_MESSAGE%[0m

if "%DRY_RUN%"=="true" (
    echo [95m🧪 MODO DRY RUN - Nenhuma operacao sera executada[0m
)

echo.

REM Verificar se Git está instalado
git --version >nul 2>&1
if errorlevel 1 (
    echo [91m❌ Git nao esta instalado ou nao esta no PATH[0m
    echo [93m   Por favor, instale o Git: https://git-scm.com/download/win[0m
    exit /b 1
)

REM Inicializar contadores
set /a SUCCESSFUL=0
set /a FAILED=0
set /a TOTAL_FOLDERS=0
set /a GIT_REPOS=0

REM Processar cada subpasta
for /d %%d in (*) do (
    set /a TOTAL_FOLDERS+=1
    set "FOLDER=%%d"
    
    REM Pular pastas ocultas e node_modules
    if /i not "!FOLDER:~0,1!"=="." if /i not "!FOLDER!"=="node_modules" (
        if exist "%%d\.git" (
            set /a GIT_REPOS+=1
            call :process_git_repo "%%d"
        ) else (
            if "%VERBOSE%"=="true" (
                echo [37m📁 %%d - Nao e um repositorio Git[0m
            )
        )
    )
)

REM Resumo final
echo [92m📊 RESUMO:[0m
echo [96m   📁 Total de subpastas: %TOTAL_FOLDERS%[0m
echo [96m   📚 Repositorios Git encontrados: %GIT_REPOS%[0m
echo [92m   ✅ Sucessos: %SUCCESSFUL%[0m
echo [91m   ❌ Falhas: %FAILED%[0m

exit /b 0

:process_git_repo
set "REPO_PATH=%~1"
echo [96m📁 Processando: %REPO_PATH%[0m

REM Entrar no diretório
pushd "%REPO_PATH%" 2>nul
if errorlevel 1 (
    echo [91m   ❌ Erro ao acessar o diretorio[0m
    set /a FAILED+=1
    goto :eof
)

REM Verificar se há mudanças
git status --porcelain > temp_status.txt 2>nul
if errorlevel 1 (
    echo [91m   ❌ Erro ao verificar status do Git[0m
    del temp_status.txt 2>nul
    popd
    set /a FAILED+=1
    goto :eof
)

REM Verificar se o arquivo de status está vazio
for %%A in (temp_status.txt) do set "STATUS_SIZE=%%~zA"
if "%STATUS_SIZE%"=="0" (
    echo [92m   ✅ Nenhuma mudanca encontrada[0m
    del temp_status.txt
    popd
    set /a SUCCESSFUL+=1
    goto :eof
)

echo [93m   📝 Mudancas detectadas:[0m
for /f "delims=" %%i in (temp_status.txt) do (
    echo [37m      %%i[0m
)
del temp_status.txt

if "%DRY_RUN%"=="true" (
    echo [95m   🧪 [DRY RUN] Seria executado: git add .[0m
    echo [95m   🧪 [DRY RUN] Seria executado: git commit -m "%COMMIT_MESSAGE%"[0m
    echo [95m   🧪 [DRY RUN] Seria executado: git push[0m
    popd
    set /a SUCCESSFUL+=1
    goto :eof
)

REM Adicionar todas as mudanças
git add . >nul 2>&1
if errorlevel 1 (
    echo [91m   ❌ Erro ao adicionar arquivos[0m
    popd
    set /a FAILED+=1
    goto :eof
)

REM Fazer commit
git commit -m "%COMMIT_MESSAGE%" >nul 2>&1
if errorlevel 1 (
    echo [91m   ❌ Erro ao fazer commit[0m
    popd
    set /a FAILED+=1
    goto :eof
)

REM Fazer push
git push >nul 2>&1
if errorlevel 1 (
    echo [93m   ⚠️  Falha no push, tentando configurar upstream...[0m
    
    REM Obter nome do branch atual
    for /f "tokens=*" %%a in ('git rev-parse --abbrev-ref HEAD 2^>nul') do set "CURRENT_BRANCH=%%a"
    if defined CURRENT_BRANCH (
        REM Obter nome do remote (geralmente 'origin')
        for /f "tokens=*" %%b in ('git remote 2^>nul') do (
            set "REMOTE=%%b"
            goto :found_remote
        )
        :found_remote
        if defined REMOTE (
            echo [96m   🔧 Configurando upstream: !REMOTE!/!CURRENT_BRANCH![0m
            git push -u !REMOTE! !CURRENT_BRANCH! >nul 2>&1
            if not errorlevel 1 (
                echo [92m   ✅ Upstream configurado e push realizado com sucesso![0m
                popd
                set /a SUCCESSFUL+=1
                echo.
                goto :eof
            ) else (
                echo [91m   ❌ Falha ao configurar upstream[0m
            )
        ) else (
            echo [91m   ❌ Nenhum remote encontrado[0m
        )
    ) else (
        echo [91m   ❌ Nao foi possivel determinar o branch atual[0m
    )
    popd
    set /a FAILED+=1
    goto :eof
)

echo [92m   ✅ Commit e push realizados com sucesso![0m
popd
set /a SUCCESSFUL+=1
echo.
goto :eof
