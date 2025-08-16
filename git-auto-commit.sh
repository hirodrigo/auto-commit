#!/bin/bash

# Git Auto Commit & Push Script para Linux/macOS
# Autor: Rodrigo
# Data: 16 de Agosto, 2025
# Descrição: Escaneia subpastas e faz commit/push automático em repositórios Git

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
GRAY='\033[0;37m'
NC='\033[0m' # No Color

# Variáveis padrão
COMMIT_MESSAGE="Auto-commit: $(date '+%Y-%m-%d %H:%M:%S')"
DRY_RUN=false
VERBOSE=false

# Função para mostrar ajuda
show_help() {
    echo "Git Auto Commit & Push Script"
    echo ""
    echo "Uso: $0 [opções]"
    echo ""
    echo "Opções:"
    echo "  -m, --message MSG    Mensagem personalizada do commit"
    echo "  -d, --dry-run        Executar em modo simulação (não faz alterações)"
    echo "  -v, --verbose        Mostrar mais detalhes"
    echo "  -h, --help          Mostrar esta ajuda"
    echo ""
    echo "Exemplos:"
    echo "  $0                                    # Commit com mensagem padrão"
    echo "  $0 -m \"Minha mensagem\"               # Commit com mensagem personalizada"
    echo "  $0 --dry-run                         # Simular execução"
    echo "  $0 -v                                # Modo verbose"
}

# Processar argumentos da linha de comando
while [[ $# -gt 0 ]]; do
    case $1 in
        -m|--message)
            COMMIT_MESSAGE="$2"
            shift 2
            ;;
        -d|--dry-run)
            DRY_RUN=true
            shift
            ;;
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            echo -e "${RED}❌ Opção desconhecida: $1${NC}"
            show_help
            exit 1
            ;;
    esac
done

# Função para output colorido
print_color() {
    local color=$1
    local text=$2
    echo -e "${color}${text}${NC}"
}

# Verificar se é repositório Git
is_git_repo() {
    local path=$1
    [ -d "$path/.git" ]
}

# Obter status do Git
get_git_status() {
    local path=$1
    cd "$path" 2>/dev/null || return 1
    git status --porcelain 2>/dev/null
}

# Processar repositório Git
process_git_repo() {
    local path=$1
    local repo_name=$(basename "$path")
    
    print_color "$CYAN" "📁 Processando: $path"
    
    # Verificar se há mudanças
    local changes=$(get_git_status "$path")
    if [ -z "$changes" ]; then
        print_color "$GREEN" "   ✅ Nenhuma mudança encontrada"
        return 0
    fi
    
    print_color "$YELLOW" "   📝 Mudanças detectadas:"
    echo "$changes" | while read -r line; do
        print_color "$GRAY" "      $line"
    done
    
    if [ "$DRY_RUN" = true ]; then
        print_color "$MAGENTA" "   🧪 [DRY RUN] Seria executado: git add ."
        print_color "$MAGENTA" "   🧪 [DRY RUN] Seria executado: git commit -m '$COMMIT_MESSAGE'"
        print_color "$MAGENTA" "   🧪 [DRY RUN] Seria executado: git push"
        return 0
    fi
    
    # Mudar para o diretório do repositório
    cd "$path" || {
        print_color "$RED" "   ❌ Erro ao acessar o diretório"
        return 1
    }
    
    # Adicionar todas as mudanças
    if ! git add . 2>/dev/null; then
        print_color "$RED" "   ❌ Erro ao adicionar arquivos"
        return 1
    fi
    
    # Fazer commit
    if ! git commit -m "$COMMIT_MESSAGE" 2>/dev/null; then
        print_color "$RED" "   ❌ Erro ao fazer commit"
        return 1
    fi
    
    # Fazer push
    if ! git push 2>/dev/null; then
        print_color "$YELLOW" "   ⚠️  Falha no push, tentando configurar upstream..."
        
        # Obter nome do branch atual
        local current_branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
        if [ -n "$current_branch" ]; then
            # Obter nome do remote (geralmente 'origin')
            local remote=$(git remote 2>/dev/null | head -n1)
            if [ -n "$remote" ]; then
                print_color "$CYAN" "   🔧 Configurando upstream: $remote/$current_branch"
                if git push -u "$remote" "$current_branch" 2>/dev/null; then
                    print_color "$GREEN" "   ✅ Upstream configurado e push realizado com sucesso!"
                    return 0
                else
                    print_color "$RED" "   ❌ Falha ao configurar upstream"
                fi
            else
                print_color "$RED" "   ❌ Nenhum remote encontrado"
            fi
        else
            print_color "$RED" "   ❌ Não foi possível determinar o branch atual"
        fi
        return 1
    fi
    
    print_color "$GREEN" "   ✅ Commit e push realizados com sucesso!"
    return 0
}

# Função principal
main() {
    print_color "$GREEN" "🚀 Iniciando Git Auto Commit & Push"
    print_color "$CYAN" "📂 Diretório atual: $(pwd)"
    print_color "$CYAN" "💬 Mensagem do commit: $COMMIT_MESSAGE"
    
    if [ "$DRY_RUN" = true ]; then
        print_color "$MAGENTA" "🧪 MODO DRY RUN - Nenhuma operação será executada"
    fi
    
    echo ""
    
    # Verificar se Git está instalado
    if ! command -v git &> /dev/null; then
        print_color "$RED" "❌ Git não está instalado"
        print_color "$YELLOW" "   Por favor, instale o Git primeiro"
        exit 1
    fi
    
    # Encontrar subpastas (excluindo pastas ocultas e node_modules)
    local subfolders=()
    while IFS= read -r -d '' folder; do
        local basename=$(basename "$folder")
        if [[ ! "$basename" =~ ^\. ]] && [[ "$basename" != "node_modules" ]]; then
            subfolders+=("$folder")
        fi
    done < <(find . -maxdepth 1 -type d -not -path . -print0)
    
    if [ ${#subfolders[@]} -eq 0 ]; then
        print_color "$YELLOW" "📭 Nenhuma subpasta encontrada no diretório atual"
        return
    fi
    
    local git_repos=()
    local successful=0
    local failed=0
    
    # Processar cada subpasta
    for folder in "${subfolders[@]}"; do
        if is_git_repo "$folder"; then
            git_repos+=($(basename "$folder"))
            
            if process_git_repo "$folder"; then
                ((successful++))
            else
                ((failed++))
            fi
            echo ""
        elif [ "$VERBOSE" = true ]; then
            print_color "$GRAY" "📁 $(basename "$folder") - Não é um repositório Git"
        fi
    done
    
    # Resumo final
    print_color "$GREEN" "📊 RESUMO:"
    print_color "$CYAN" "   📁 Total de subpastas: ${#subfolders[@]}"
    print_color "$CYAN" "   📚 Repositórios Git encontrados: ${#git_repos[@]}"
    
    if [ ${#git_repos[@]} -gt 0 ]; then
        local repos_list=$(IFS=', '; echo "${git_repos[*]}")
        print_color "$GRAY" "   Repositórios: $repos_list"
    fi
    
    print_color "$GREEN" "   ✅ Sucessos: $successful"
    print_color "$RED" "   ❌ Falhas: $failed"
}

# Executar função principal
main
