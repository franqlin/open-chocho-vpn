#!/bin/bash

echo "=== FortiVPN Manager - Desinstalação ==="
echo

# Função para confirmar ação
confirm() {
    read -p "$1 [s/N]: " response
    case "$response" in
        [sS][iI][mM]|[sS]) 
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

# Remover link simbólico
if [ -L "/usr/local/bin/fortivpn-manager" ]; then
    if confirm "🗑️  Remover link simbólico /usr/local/bin/fortivpn-manager?"; then
        sudo rm -f /usr/local/bin/fortivpn-manager
        echo "✅ Link simbólico removido"
    fi
fi

# Remover arquivo .desktop
DESKTOP_FILE="$HOME/.local/share/applications/fortivpn-manager.desktop"
if [ -f "$DESKTOP_FILE" ]; then
    if confirm "🗑️  Remover launcher do menu de aplicações?"; then
        rm -f "$DESKTOP_FILE"
        echo "✅ Launcher removido"
    fi
fi

# Remover configurações sudo
SUDOERS_FILE="/etc/sudoers.d/fortivpn-manager"
if [ -f "$SUDOERS_FILE" ]; then
    if confirm "🔐 Remover configurações de sudo?"; then
        sudo rm -f "$SUDOERS_FILE"
        echo "✅ Configurações sudo removidas"
    fi
fi

# Remover arquivo de configuração
CONFIG_FILE="$HOME/.config/fortivpn_manager.json"
if [ -f "$CONFIG_FILE" ]; then
    if confirm "⚙️  Remover arquivo de configuração (senhas salvas serão perdidas)?"; then
        rm -f "$CONFIG_FILE"
        echo "✅ Configurações removidas"
    fi
fi

# Desinstalar pacotes (opcional)
echo
echo "📦 Desinstalação de pacotes:"
echo "   Os pacotes openfortivpn, zenity, etc. podem ser usados por outros programas."
echo "   Para removê-los, execute manualmente:"
echo
echo "   Ubuntu/Debian:"
echo "     sudo apt remove openfortivpn zenity libnotify-bin"
echo
echo "   Fedora:"
echo "     sudo dnf remove openfortivpn zenity libnotify"
echo

echo "✅ Desinstalação concluída!"
echo "   Os arquivos do projeto em $(pwd) não foram removidos."