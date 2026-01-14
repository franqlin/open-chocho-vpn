#!/bin/bash

echo "=== FortiVPN Manager - Teste de Dependências ==="
echo

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Função para verificar comandos
check_command() {
    if command -v "$1" >/dev/null 2>&1; then
        echo -e "✅ ${GREEN}$1${NC} - OK"
        return 0
    else
        echo -e "❌ ${RED}$1${NC} - Não encontrado"
        return 1
    fi
}

# Função para verificar módulos Python
check_python_module() {
    if python3 -c "import $1" 2>/dev/null; then
        echo -e "✅ ${GREEN}python3 $1${NC} - OK"
        return 0
    else
        echo -e "❌ ${RED}python3 $1${NC} - Não encontrado"
        return 1
    fi
}

echo "🔍 Verificando dependências obrigatórias..."
REQUIRED_OK=true

if ! check_command "openfortivpn"; then
    REQUIRED_OK=false
fi

if ! check_command "zenity"; then
    REQUIRED_OK=false
fi

if ! check_command "python3"; then
    REQUIRED_OK=false
fi

if ! check_command "notify-send"; then
    echo -e "⚠️  ${YELLOW}notify-send${NC} - Recomendado para notificações"
fi

echo
echo "🐍 Verificando módulos Python opcionais..."

GTK_OK=true
if ! check_python_module "gi"; then
    GTK_OK=false
fi

if $GTK_OK; then
    python3 -c "
try:
    import gi
    gi.require_version('Gtk', '3.0')
    gi.require_version('AppIndicator3', '0.1')
    from gi.repository import Gtk, AppIndicator3
    print('✅ GTK e AppIndicator3 - OK')
except Exception as e:
    print('❌ GTK/AppIndicator3 - Erro:', e)
    exit(1)
" 2>/dev/null || GTK_OK=false
fi

echo
echo "📊 Resumo:"
if $REQUIRED_OK; then
    echo -e "✅ ${GREEN}Dependências obrigatórias${NC} - Todas OK"
else
    echo -e "❌ ${RED}Dependências obrigatórias${NC} - Algumas faltando"
    echo "   Execute: ./install.sh para instalar"
fi

if $GTK_OK; then
    echo -e "✅ ${GREEN}System Tray (GTK)${NC} - Disponível"
else
    echo -e "⚠️  ${YELLOW}System Tray (GTK)${NC} - Não disponível"
    echo "   O programa funcionará apenas com Zenity"
fi

echo
echo "🚀 Status geral:"
if $REQUIRED_OK; then
    echo -e "${GREEN}✅ Pronto para usar!${NC}"
    echo "   Execute: ./fortivpn_manager.py"
else
    echo -e "${RED}❌ Instale as dependências primeiro${NC}"
    echo "   Execute: ./install.sh"
fi

# Verificar se openfortivpn pode ser executado
echo
echo "🔐 Testando permissões do OpenFortiVPN..."
if sudo -n openfortivpn --help >/dev/null 2>&1; then
    echo -e "✅ ${GREEN}Sudo sem senha${NC} - Configurado"
elif sudo openfortivpn --help >/dev/null 2>&1; then
    echo -e "⚠️  ${YELLOW}Sudo com senha${NC} - Funcionará, mas pedirá senha"
else
    echo -e "❌ ${RED}Erro no sudo${NC} - Problema de permissões"
fi