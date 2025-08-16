# Git Auto Commit & Push Scripts

🚀 Coleção de scripts para automação de commits e pushes em repositórios Git em lote.

## 📋 Descrição

Este projeto fornece scripts para diferentes sistemas operacionais que escaneiam automaticamente as subpastas do diretório atual, identificam repositórios Git e executam commits e pushes automáticos quando há mudanças detectadas.

## 🗂️ Arquivos Disponíveis

- **`git-auto-commit.ps1`** - Script PowerShell para Windows
- **`git-auto-commit.sh`** - Script Bash para Linux/macOS  
- **`git-auto-commit.bat`** - Script Batch para Windows (alternativo)

## ⚡ Funcionalidades

- ✅ Escaneia automaticamente subpastas
- ✅ Identifica repositórios Git válidos
- ✅ Detecta mudanças nos repositórios
- ✅ Executa commit automático com mensagem personalizada
- ✅ Faz push para repositórios remotos
- ✅ **Configura upstream automaticamente** quando necessário
- ✅ Suporte a modo dry-run (simulação)
- ✅ Output colorido e informativo
- ✅ Tratamento de erros robusto
- ✅ Resumo final da execução

## 🚀 Como Usar

### Windows PowerShell

```powershell
# Executar com mensagem padrão
.\git-auto-commit.ps1

# Executar com mensagem personalizada
.\git-auto-commit.ps1 -CommitMessage "Minha mensagem de commit"

# Modo simulação (não faz alterações)
.\git-auto-commit.ps1 -DryRun

# Modo verbose (mais detalhes)
.\git-auto-commit.ps1 -Verbose

# Combinar opções
.\git-auto-commit.ps1 -CommitMessage "Update files" -Verbose
```

### Linux/macOS (Bash)

```bash
# Dar permissão de execução (primeira vez)
chmod +x git-auto-commit.sh

# Executar com mensagem padrão
./git-auto-commit.sh

# Executar com mensagem personalizada
./git-auto-commit.sh -m "Minha mensagem de commit"
./git-auto-commit.sh --message "Minha mensagem de commit"

# Modo simulação (não faz alterações)
./git-auto-commit.sh -d
./git-auto-commit.sh --dry-run

# Modo verbose (mais detalhes)
./git-auto-commit.sh -v
./git-auto-commit.sh --verbose

# Ver ajuda
./git-auto-commit.sh -h
./git-auto-commit.sh --help
```

### Windows Batch

```cmd
# Executar com mensagem padrão
git-auto-commit.bat

# Executar com mensagem personalizada
git-auto-commit.bat -m "Minha mensagem de commit"
git-auto-commit.bat --message "Minha mensagem de commit"

# Modo simulação (não faz alterações)
git-auto-commit.bat -d
git-auto-commit.bat --dry-run

# Modo verbose (mais detalhes)
git-auto-commit.bat -v
git-auto-commit.bat --verbose

# Ver ajuda
git-auto-commit.bat -h
git-auto-commit.bat --help
```

## 📁 Estrutura de Exemplo

```
meu-projeto/
├── projeto1/          # Repositório Git - será processado
│   ├── .git/
│   └── arquivo.txt
├── projeto2/          # Repositório Git - será processado  
│   ├── .git/
│   └── codigo.js
├── pasta-comum/       # Não é repositório Git - será ignorado
│   └── arquivo.txt
├── .pasta-oculta/     # Pasta oculta - será ignorado
└── node_modules/      # Pasta node_modules - será ignorado
```

## 🎯 Comportamento do Script

1. **Escaneia subpastas**: Procura por todas as subpastas do diretório atual
2. **Filtra repositórios Git**: Identifica pastas que contêm `.git`
3. **Verifica mudanças**: Usa `git status --porcelain` para detectar alterações
4. **Executa operações Git**:
   - `git add .` - Adiciona todas as mudanças
   - `git commit -m "mensagem"` - Faz commit com mensagem
   - `git push` - Envia para repositório remoto
   - **Se push falhar**: Configura upstream automaticamente com `git push -u origin branch-atual`

## ⚠️ Avisos Importantes

- **Sempre teste primeiro com `--dry-run`** antes de executar em repositórios importantes
- **Configuração automática de upstream**: Os scripts tentarão configurar automaticamente o upstream se o push falhar
- O script ignora automaticamente:
  - Pastas ocultas (começam com `.`)
  - Pasta `node_modules`
  - Pastas que não são repositórios Git

## 🔧 Pré-requisitos

- **Git** instalado e configurado no sistema
- **Windows**: PowerShell 5.1+ ou Command Prompt
- **Linux/macOS**: Bash shell
- Repositórios devem ter pelo menos um remote configurado (geralmente `origin`)

## 📊 Exemplo de Saída

```
🚀 Iniciando Git Auto Commit & Push
📂 Diretório atual: C:\Users\user\meus-projetos
💬 Mensagem do commit: Auto-commit: 2025-08-16 14:30:25

📁 Processando: C:\Users\user\meus-projetos\projeto1
   📝 Mudanças detectadas:
      M  arquivo.txt
      A  novo-arquivo.js
   ✅ Commit e push realizados com sucesso!

📁 Processando: C:\Users\user\meus-projetos\projeto2  
   ✅ Nenhuma mudança encontrada

📁 Processando: C:\Users\user\meus-projetos\projeto3
   📝 Mudanças detectadas:
      M  README.md
   ⚠️  Falha no push, tentando configurar upstream...
   🔧 Configurando upstream: origin/main
   ✅ Upstream configurado e push realizado com sucesso!

📊 RESUMO:
   📁 Total de subpastas: 5
   📚 Repositórios Git encontrados: 3
   Repositórios: projeto1, projeto2, projeto3
   ✅ Sucessos: 3
   ❌ Falhas: 0
```

## 🤝 Contribuindo

Sinta-se à vontade para sugerir melhorias, reportar bugs ou contribuir com novas funcionalidades!

## 📝 Licença

Este projeto é de domínio público. Use como desejar!

---

**Autor**: Rodrigo  
**Data**: 16 de Agosto, 2025
