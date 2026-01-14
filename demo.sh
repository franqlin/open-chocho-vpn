#!/bin/bash

echo "=== FortiVPN Manager - Exemplo de Uso ==="
echo

# Este é um script de demonstração que mostra os recursos do FortiVPN Manager

echo "🚀 Testando o FortiVPN Manager..."
echo

# Mostrar ajuda
echo "📋 Opções de linha de comando:"
echo "   ./fortivpn_manager.py           - Interface gráfica"
echo "   ./fortivpn_manager.py connect   - Conectar VPN"
echo "   ./fortivpn_manager.py disconnect - Desconectar VPN"  
echo "   ./fortivpn_manager.py config    - Configurações"
echo "   ./fortivpn_manager.py status    - Ver status"
echo

# Verificar status
echo "📊 Status atual da VPN:"
./fortivpn_manager.py status
echo

# Mostrar configurações
echo "⚙️  Arquivo de configuração salvo em:"
echo "   ~/.config/fortivpn_manager.json"
echo

if [ -f "$HOME/.config/fortivpn_manager.json" ]; then
    echo "📄 Configuração atual:"
    cat "$HOME/.config/fortivpn_manager.json"
else
    echo "📄 Ainda não há configuração salva."
    echo "   Execute: ./fortivpn_manager.py config"
fi

echo
echo "🎮 Para testar a interface gráfica:"
echo "   ./fortivpn_manager.py"
echo
echo "💡 Dica: Configure primeiro as credenciais VPN antes de conectar!"
echo "   ./fortivpn_manager.py config"