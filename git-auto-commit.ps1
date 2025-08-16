# Git Auto Commit & Push Script para Windows PowerShell
# Autor: Rodrigo
# Data: 16 de Agosto, 2025
# Descrição: Escaneia subpastas e faz commit/push automático em repositórios Git

param(
    [string]$CommitMessage = "Auto-commit: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')",
    [switch]$DryRun = $false,
    [switch]$Verbose = $false
)

function Write-ColorOutput {
    param(
        [string]$Text,
        [string]$Color = "White"
    )
    Write-Host $Text -ForegroundColor $Color
}

function Test-GitRepo {
    param([string]$Path)
    return Test-Path (Join-Path $Path ".git")
}

function Get-GitStatus {
    param([string]$Path)
    Push-Location $Path
    try {
        $status = git status --porcelain 2>$null
        return $status
    }
    catch {
        return $null
    }
    finally {
        Pop-Location
    }
}

function Invoke-GitCommitPush {
    param(
        [string]$Path,
        [string]$Message
    )
    
    Push-Location $Path
    try {
        Write-ColorOutput "📁 Processando: $Path" "Cyan"
        
        # Verificar se há mudanças
        $changes = Get-GitStatus $Path
        if (-not $changes) {
            Write-ColorOutput "   ✅ Nenhuma mudança encontrada" "Green"
            return $true
        }
        
        Write-ColorOutput "   📝 Mudanças detectadas:" "Yellow"
        $changes | ForEach-Object { Write-ColorOutput "      $_" "Gray" }
        
        if ($DryRun) {
            Write-ColorOutput "   🧪 [DRY RUN] Seria executado: git add ." "Magenta"
            Write-ColorOutput "   🧪 [DRY RUN] Seria executado: git commit -m '$Message'" "Magenta"
            Write-ColorOutput "   🧪 [DRY RUN] Seria executado: git push" "Magenta"
            return $true
        }
        
        # Adicionar todas as mudanças
        git add .
        if ($LASTEXITCODE -ne 0) {
            Write-ColorOutput "   ❌ Erro ao adicionar arquivos" "Red"
            return $false
        }
        
        # Fazer commit
        git commit -m $Message
        if ($LASTEXITCODE -ne 0) {
            Write-ColorOutput "   ❌ Erro ao fazer commit" "Red"
            return $false
        }
        
        # Fazer push
        git push
        if ($LASTEXITCODE -ne 0) {
            Write-ColorOutput "   ⚠️  Falha no push, tentando configurar upstream..." "Yellow"
            
            # Obter nome do branch atual
            $currentBranch = git rev-parse --abbrev-ref HEAD 2>$null
            if ($LASTEXITCODE -eq 0 -and $currentBranch) {
                # Obter nome do remote (geralmente 'origin')
                $remote = git remote 2>$null | Select-Object -First 1
                if ($remote) {
                    Write-ColorOutput "   🔧 Configurando upstream: $remote/$currentBranch" "Cyan"
                    git push -u $remote $currentBranch
                    if ($LASTEXITCODE -eq 0) {
                        Write-ColorOutput "   ✅ Upstream configurado e push realizado com sucesso!" "Green"
                        return $true
                    } else {
                        Write-ColorOutput "   ❌ Falha ao configurar upstream" "Red"
                    }
                } else {
                    Write-ColorOutput "   ❌ Nenhum remote encontrado" "Red"
                }
            } else {
                Write-ColorOutput "   ❌ Não foi possível determinar o branch atual" "Red"
            }
            return $false
        }
        
        Write-ColorOutput "   ✅ Commit e push realizados com sucesso!" "Green"
        return $true
    }
    catch {
        Write-ColorOutput "   ❌ Erro inesperado: $($_.Exception.Message)" "Red"
        return $false
    }
    finally {
        Pop-Location
    }
}

# Função principal
function Start-GitAutoCommit {
    Write-ColorOutput "🚀 Iniciando Git Auto Commit & Push" "Green"
    Write-ColorOutput "📂 Diretório atual: $(Get-Location)" "Cyan"
    Write-ColorOutput "💬 Mensagem do commit: $CommitMessage" "Cyan"
    
    if ($DryRun) {
        Write-ColorOutput "🧪 MODO DRY RUN - Nenhuma operação será executada" "Magenta"
    }
    
    Write-ColorOutput "`n" "White"
    
    # Obter todas as subpastas
    $subfolders = Get-ChildItem -Directory -Path "." | Where-Object { $_.Name -notlike ".*" -and $_.Name -ne "node_modules" }
    
    if ($subfolders.Count -eq 0) {
        Write-ColorOutput "📭 Nenhuma subpasta encontrada no diretório atual" "Yellow"
        return
    }
    
    $gitRepos = @()
    $successful = 0
    $failed = 0
    
    foreach ($folder in $subfolders) {
        $folderPath = $folder.FullName
        
        if (Test-GitRepo $folderPath) {
            $gitRepos += $folder.Name
            
            if (Invoke-GitCommitPush -Path $folderPath -Message $CommitMessage) {
                $successful++
            } else {
                $failed++
            }
            Write-ColorOutput "" "White"
        } elseif ($Verbose) {
            Write-ColorOutput "📁 $($folder.Name) - Não é um repositório Git" "Gray"
        }
    }
    
    # Resumo final
    Write-ColorOutput "📊 RESUMO:" "Green"
    Write-ColorOutput "   📁 Total de subpastas: $($subfolders.Count)" "Cyan"
    Write-ColorOutput "   📚 Repositórios Git encontrados: $($gitRepos.Count)" "Cyan"
    
    if ($gitRepos.Count -gt 0) {
        Write-ColorOutput "   Repositórios: $($gitRepos -join ', ')" "Gray"
    }
    
    Write-ColorOutput "   ✅ Sucessos: $successful" "Green"
    Write-ColorOutput "   ❌ Falhas: $failed" "Red"
}

# Verificar se Git está disponível
try {
    git --version | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw "Git não encontrado"
    }
}
catch {
    Write-ColorOutput "❌ Git não está instalado ou não está no PATH" "Red"
    Write-ColorOutput "   Por favor, instale o Git: https://git-scm.com/download/win" "Yellow"
    exit 1
}

# Executar função principal
Start-GitAutoCommit

# Exemplo de uso:
# .\git-auto-commit.ps1                                    # Commit com mensagem padrão
# .\git-auto-commit.ps1 -CommitMessage "Minha mensagem"    # Commit com mensagem personalizada
# .\git-auto-commit.ps1 -DryRun                           # Simular execução sem fazer alterações
# .\git-auto-commit.ps1 -Verbose                          # Mostrar mais detalhes
