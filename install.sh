#!/bin/bash

echo "=== FortiVPN Manager - Script de Instalação ==="
echo

# Verificar se está executando como root
if [ "$EUID" -eq 0 ]; then
    echo "❌ Não execute este script como root!"
    exit 1
fi

# Função para verificar se comando existe
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Verificar dependências do sistema
echo "🔍 Verificando dependências..."

DEPS_MISSING=()

if ! command_exists openfortivpn; then
    DEPS_MISSING+=("openfortivpn")
fi

if ! command_exists zenity; then
    DEPS_MISSING+=("zenity")
fi

if ! command_exists notify-send; then
    DEPS_MISSING+=("libnotify-bin")
fi

# Instalar dependências se necessário
if [ ${#DEPS_MISSING[@]} -ne 0 ]; then
    echo "📦 Instalando dependências: ${DEPS_MISSING[*]}"
    
    # Detectar distribuição
    if command_exists apt; then
        # Debian/Ubuntu
        sudo apt update
        sudo apt install -y "${DEPS_MISSING[@]}"
    elif command_exists dnf; then
        # Fedora
        sudo dnf install -y "${DEPS_MISSING[@]}"
    elif command_exists yum; then
        # CentOS/RHEL
        sudo yum install -y "${DEPS_MISSING[@]}"
    elif command_exists pacman; then
        # Arch Linux
        sudo pacman -S --noconfirm "${DEPS_MISSING[@]}"
    else
        echo "❌ Gerenciador de pacotes não suportado."
        echo "Instale manualmente: ${DEPS_MISSING[*]}"
        exit 1
    fi
fi

# Verificar dependências Python (GTK)
echo "🐍 Verificando dependências Python..."

python3 -c "
try:
    import gi
    gi.require_version('Gtk', '3.0')
    gi.require_version('AppIndicator3', '0.1')
    from gi.repository import Gtk, AppIndicator3
    print('✅ GTK e AppIndicator3 disponíveis')
except ImportError as e:
    print('⚠️  GTK/AppIndicator3 não disponível:', e)
    print('   O programa funcionará apenas com Zenity')
"

# Tornar o script executável
chmod +x fortivpn_manager.py

# Criar link simbólico no PATH (opcional)
echo
read -p "🔗 Criar link simbólico em /usr/local/bin? [s/N]: " CREATE_LINK
if [[ $CREATE_LINK =~ ^[Ss]$ ]]; then
    sudo ln -sf "$(pwd)/fortivpn_manager.py" /usr/local/bin/fortivpn-manager
    echo "✅ Link criado: fortivpn-manager"
fi

# Criar arquivo .desktop para launcher
echo "🚀 Criando launcher..."
DESKTOP_FILE="$HOME/.local/share/applications/fortivpn-manager.desktop"
mkdir -p "$(dirname "$DESKTOP_FILE")"

cat > "$DESKTOP_FILE" << EOF
[Desktop Entry]
Name=FortiVPN Manager
Comment=Gerenciador do OpenFortiVPN com interface gráfica
Exec=$(pwd)/fortivpn_manager.py
Icon=network-vpn
Terminal=false
Type=Application
Categories=Network;System;
StartupNotify=true
EOF

chmod +x "$DESKTOP_FILE"

# Criar arquivo de configuração do sudo
echo "🔐 Configurando permissões sudo..."
SUDOERS_FILE="/etc/sudoers.d/fortivpn-manager"

# Verificar se já existe
if [ ! -f "$SUDOERS_FILE" ]; then
    echo "Será necessário configurar permissões sudo para o openfortivpn."
    echo "Isso permitirá executar o openfortivpn sem pedir senha toda vez."
    echo
    read -p "Configurar permissões sudo? [s/N]: " CONFIGURE_SUDO
    
    if [[ $CONFIGURE_SUDO =~ ^[Ss]$ ]]; then
        # Criar regra sudo
        echo "# FortiVPN Manager - Permitir openfortivpn sem senha" | sudo tee "$SUDOERS_FILE" > /dev/null
        echo "$USER ALL=(ALL) NOPASSWD: /usr/bin/openfortivpn, /usr/bin/pkill" | sudo tee -a "$SUDOERS_FILE" > /dev/null
        sudo chmod 440 "$SUDOERS_FILE"
        echo "✅ Permissões sudo configuradas"
    else
        echo "⚠️  Será necessário inserir senha sudo a cada conexão"
    fi
fi

# Instruções de uso
echo
echo "🎉 Instalação concluída!"
echo
echo "📋 Como usar:"
echo "  • Interface gráfica:    ./fortivpn_manager.py"
if command_exists fortivpn-manager; then
    echo "  • Comando global:       fortivpn-manager"
fi
echo "  • Conectar:            ./fortivpn_manager.py connect"
echo "  • Desconectar:         ./fortivpn_manager.py disconnect"
echo "  • Configurar:          ./fortivpn_manager.py config"
echo "  • Ver status:          ./fortivpn_manager.py status"
echo
echo "📱 O programa também aparecerá no menu de aplicações como 'FortiVPN Manager'"
echo
echo "⚠️  Lembre-se de configurar host, porta, usuário e senha na primeira execução!"