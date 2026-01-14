# FortiVPN Manager

Um gerenciador gráfico para OpenFortiVPN usando Zenity e system tray, desenvolvido em Python.

## 🚀 Características

- **Interface Gráfica**: Utiliza Zenity para diálogos limpos e nativos
- **System Tray**: Ícone na bandeja do sistema com menu contextual
- **Configuração Persistente**: Salva configurações de conexão
- **Gerenciamento de Senha**: Opção para salvar senha localmente (criptografada)
- **Notificações**: Notificações do sistema para status de conexão
- **Linha de Comando**: Suporte completo para automação via CLI

## 📋 Pré-requisitos

### Dependências do Sistema
- `openfortivpn` - Cliente VPN Fortinet
- `zenity` - Interface gráfica para scripts
- `libnotify-bin` - Notificações do sistema
- `python3` - Python 3.6 ou superior

### Dependências Python (Opcionais)
- `python3-gi` - Para system tray (GTK)
- `gir1.2-appindicator3-0.1` - Para indicador na bandeja

**Nota**: Se as dependências GTK não estiverem disponíveis, o programa funciona apenas com Zenity.

## 🛠️ Instalação

### Instalação Automática
```bash
# Clone ou baixe o projeto
cd openVPN
chmod +x install.sh
./install.sh
```

### Instalação Manual

#### Ubuntu/Debian:
```bash
sudo apt update
sudo apt install openfortivpn zenity libnotify-bin python3-gi gir1.2-appindicator3-0.1
```

#### Fedora:
```bash
sudo dnf install openfortivpn zenity libnotify python3-gobject
```

#### Arch Linux:
```bash
sudo pacman -S openfortivpn zenity libnotify python-gobject
```

### Configurar Permissões (Recomendado)
Para evitar digitar senha sudo a cada conexão:
```bash
sudo visudo -f /etc/sudoers.d/fortivpn-manager
```
Adicione:
```
seu_usuario ALL=(ALL) NOPASSWD: /usr/bin/openfortivpn, /usr/bin/pkill
```

## 💻 Uso

### Interface Gráfica
```bash
# Executar interface principal
./fortivpn_manager.py

# Ou usar o launcher criado na instalação
fortivpn-manager
```

### Linha de Comando
```bash
# Conectar VPN
./fortivpn_manager.py connect

# Desconectar VPN
./fortivpn_manager.py disconnect

# Abrir configurações
./fortivpn_manager.py config

# Ver status
./fortivpn_manager.py status
```

## ⚙️ Configuração

### Primeira Execução
1. Execute o programa: `./fortivpn_manager.py`
2. Clique em "Configurações" ou escolha "Configurar"
3. Preencha:
   - **Host**: Endereço do servidor FortiGate
   - **Porta**: Porta SSL VPN (geralmente 443)
   - **Usuário**: Seu nome de usuário
   - **Senha**: Sua senha (opcional salvar)
   - **Salvar Senha**: Se deve memorizar a senha

### Arquivo de Configuração
As configurações são salvas em: `~/.config/fortivpn_manager.json`

Exemplo:
```json
{
  "host": "vpn.empresa.com",
  "port": "443",
  "username": "joao.silva",
  "password": "",
  "save_password": false
}
```

## 🖥️ Interface System Tray

Quando executado com suporte GTK, o programa cria um ícone na bandeja do sistema com:

- **Status**: Mostra se está conectado/desconectado
- **Conectar**: Inicia conexão VPN
- **Desconectar**: Para conexão VPN
- **Configurações**: Abre diálogo de configuração
- **Sair**: Encerra o programa

### Ícones
- 🌐 **Desconectado**: `network-vpn`
- 🔒 **Conectado**: `network-vpn-symbolic`

## 🔧 Solução de Problemas

### "Comando não encontrado: openfortivpn"
```bash
# Ubuntu/Debian
sudo apt install openfortivpn

# Fedora
sudo dnf install openfortivpn
```

### "Erro de certificado SSL"
O programa usa `--trusted-cert 1` por padrão. Para certificados específicos:
1. Conecte manualmente uma vez: `sudo openfortivpn vpn.empresa.com:443 -u usuario`
2. Anote o fingerprint do certificado
3. Edite o script para usar: `--trusted-cert FINGERPRINT`

### "Permissão negada"
Configure as permissões sudo conforme descrito na seção de instalação.

### System Tray não aparece
Instale as dependências GTK:
```bash
sudo apt install python3-gi gir1.2-appindicator3-0.1
```

### Interface apenas com Zenity
Se GTK não estiver disponível, o programa oferece uma interface alternativa usando apenas Zenity com menu de seleção.

## 📁 Estrutura do Projeto

```
openVPN/
├── fortivpn_manager.py     # Programa principal
├── install.sh              # Script de instalação
└── README.md              # Esta documentação
```

## 🔐 Segurança

- **Senhas**: Se optar por salvar, são armazenadas em texto plano em `~/.config/`
- **Permissões**: O arquivo de configuração tem permissões 600 (apenas usuário)
- **Sudo**: Apenas `openfortivpn` e `pkill` têm permissão sudo sem senha

## 🐛 Logs e Debug

Para debug, execute com output completo:
```bash
python3 -u fortivpn_manager.py 2>&1 | tee debug.log
```

Logs do OpenFortiVPN:
```bash
sudo openfortivpn -v vpn.empresa.com:443 -u usuario
```

## 📝 Licença

Este projeto é distribuído sob licença MIT. Veja o arquivo LICENSE para detalhes.

## 🤝 Contribuição

1. Fork do projeto
2. Crie uma branch para sua feature
3. Commit suas mudanças
4. Push para a branch
5. Abra um Pull Request

## 📞 Suporte

- **Issues**: Use o sistema de issues do repositório
- **Documentação**: Este README
- **OpenFortiVPN**: [Documentação oficial](https://github.com/adrienverge/openfortivpn)

## 🔄 Changelog

### v1.0.0
- Interface gráfica com Zenity
- System tray com GTK
- Configuração persistente
- Suporte a linha de comando
- Script de instalação automática
- Documentação completa