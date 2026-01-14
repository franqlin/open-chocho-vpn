#!/usr/bin/env python3
"""
OpenFortiVPN Manager with Zenity GUI and System Tray
Gerenciador do OpenFortiVPN com interface Zenity e System Tray
"""

import os
import sys
import json
import subprocess
import threading
import time
from pathlib import Path
import signal

try:
    import gi
    gi.require_version('Gtk', '3.0')
    gi.require_version('AppIndicator3', '0.1')
    from gi.repository import Gtk, AppIndicator3, GLib
    HAS_GTK = True
except ImportError:
    HAS_GTK = False
    print("Warning: GTK/AppIndicator3 não disponível, usando apenas Zenity")

class FortiVPNManager:
    def __init__(self):
        self.config_file = Path.home() / '.config' / 'fortivpn_manager.json'
        self.config_file.parent.mkdir(exist_ok=True)
        self.vpn_process = None
        self.connected = False
        self.indicator = None
        
        # Configurações padrão
        self.config = {
            'host': '',
            'port': '443',
            'username': '',
            'password': '',
            'save_password': False
        }
        
        self.load_config()
        
        if HAS_GTK:
            self.setup_system_tray()
        
    def load_config(self):
        """Carrega configurações do arquivo JSON"""
        try:
            if self.config_file.exists():
                with open(self.config_file, 'r') as f:
                    saved_config = json.load(f)
                    self.config.update(saved_config)
        except Exception as e:
            self.show_error(f"Erro ao carregar configurações: {e}")
    
    def save_config(self):
        """Salva configurações no arquivo JSON"""
        try:
            with open(self.config_file, 'w') as f:
                json.dump(self.config, f, indent=2)
        except Exception as e:
            self.show_error(f"Erro ao salvar configurações: {e}")
    
    def show_error(self, message):
        """Exibe mensagem de erro usando Zenity"""
        subprocess.run([
            'zenity', '--error',
            '--text', message,
            '--width', '400'
        ])
    
    def show_info(self, message):
        """Exibe mensagem informativa usando Zenity"""
        subprocess.run([
            'zenity', '--info',
            '--text', message,
            '--width', '400'
        ])
    
    def show_notification(self, message):
        """Exibe notificação do sistema"""
        subprocess.run([
            'notify-send',
            'FortiVPN Manager',
            message,
            '--icon=network-vpn'
        ])
    
    def show_config_dialog(self):
        """Exibe diálogo de configuração usando Zenity"""
        # Criar formulário com zenity
        form_data = [
            'Host:', self.config.get('host', ''),
            'Porta:', self.config.get('port', '443'),
            'Usuário:', self.config.get('username', ''),
            'Senha:', self.config.get('password', '') if self.config.get('save_password') else ''
        ]
        
        try:
            result = subprocess.run([
                'zenity', '--forms',
                '--title', 'Configuração FortiVPN',
                '--text', 'Configure a conexão VPN:',
                '--add-entry', 'Host',
                '--add-entry', 'Porta',
                '--add-entry', 'Usuário',
                '--add-password', 'Senha',
                '--add-combo', 'Salvar Senha',
                '--combo-values', 'Sim|Não'
            ], 
            input=f"{self.config.get('host', '')}\n{self.config.get('port', '443')}\n{self.config.get('username', '')}\n{'Sim' if self.config.get('save_password') else 'Não'}\n",
            text=True, capture_output=True)
            
            if result.returncode == 0:
                values = result.stdout.strip().split('|')
                if len(values) >= 5:
                    self.config['host'] = values[0].strip()
                    self.config['port'] = values[1].strip()
                    self.config['username'] = values[2].strip()
                    password = values[3].strip()
                    save_password = values[4].strip() == 'Sim'
                    
                    self.config['save_password'] = save_password
                    if save_password:
                        self.config['password'] = password
                    else:
                        self.config['password'] = ''
                    
                    self.save_config()
                    self.show_info("Configurações salvas com sucesso!")
                    return True
        except Exception as e:
            self.show_error(f"Erro no diálogo de configuração: {e}")
        
        return False
    
    def get_password(self):
        """Obtém senha do usuário se não estiver salva"""
        if self.config.get('save_password') and self.config.get('password'):
            return self.config['password']
        
        try:
            result = subprocess.run([
                'zenity', '--password',
                '--title', 'Senha FortiVPN'
            ], capture_output=True, text=True)
            
            if result.returncode == 0:
                return result.stdout.strip()
        except Exception as e:
            self.show_error(f"Erro ao obter senha: {e}")
        
        return None
    
    def check_dependencies(self):
        """Verifica se as dependências estão instaladas"""
        dependencies = ['openfortivpn', 'zenity']
        missing = []
        
        for dep in dependencies:
            if subprocess.run(['which', dep], capture_output=True).returncode != 0:
                missing.append(dep)
        
        if missing:
            self.show_error(f"Dependências não encontradas: {', '.join(missing)}\n\nInstale com:\nsudo apt install {' '.join(missing)}")
            return False
        
        return True
    
    def connect_vpn(self):
        """Conecta ao VPN"""
        if self.connected:
            self.show_info("VPN já está conectada!")
            return
        
        if not self.config.get('host') or not self.config.get('username'):
            if not self.show_config_dialog():
                return
        
        password = self.get_password()
        if not password:
            self.show_error("Senha é obrigatória!")
            return
        
        # Comando openfortivpn
        cmd = [
            'sudo', 'openfortivpn',
            f"{self.config['host']}:{self.config['port']}",
            '-u', self.config['username'],
            '--trusted-cert', '1'  # Aceitar certificados não confiáveis
        ]
        
        def run_vpn():
            try:
                self.vpn_process = subprocess.Popen(
                    cmd,
                    stdin=subprocess.PIPE,
                    stdout=subprocess.PIPE,
                    stderr=subprocess.PIPE,
                    text=True
                )
                
                # Enviar senha
                self.vpn_process.stdin.write(password + '\n')
                self.vpn_process.stdin.flush()
                
                # Aguardar conexão
                time.sleep(3)
                
                if self.vpn_process.poll() is None:
                    self.connected = True
                    self.show_notification("VPN conectada com sucesso!")
                    if self.indicator:
                        GLib.idle_add(self.update_indicator_status)
                else:
                    error_output = self.vpn_process.stderr.read()
                    self.show_error(f"Falha na conexão VPN:\n{error_output}")
                    
            except Exception as e:
                self.show_error(f"Erro ao conectar VPN: {e}")
        
        # Executar em thread separada
        threading.Thread(target=run_vpn, daemon=True).start()
    
    def disconnect_vpn(self):
        """Desconecta do VPN"""
        if not self.connected:
            self.show_info("VPN não está conectada!")
            return
        
        try:
            if self.vpn_process:
                self.vpn_process.terminate()
                self.vpn_process.wait(timeout=10)
                self.vpn_process = None
            
            # Matar qualquer processo openfortivpn restante
            subprocess.run(['sudo', 'pkill', '-f', 'openfortivpn'], capture_output=True)
            
            self.connected = False
            self.show_notification("VPN desconectada!")
            
            if self.indicator:
                GLib.idle_add(self.update_indicator_status)
                
        except Exception as e:
            self.show_error(f"Erro ao desconectar VPN: {e}")
    
    def setup_system_tray(self):
        """Configura o system tray"""
        if not HAS_GTK:
            return
            
        self.indicator = AppIndicator3.Indicator.new(
            "fortivpn-manager",
            "network-vpn",
            AppIndicator3.IndicatorCategory.SYSTEM_SERVICES
        )
        
        self.indicator.set_status(AppIndicator3.IndicatorStatus.ACTIVE)
        self.indicator.set_menu(self.create_menu())
        self.update_indicator_status()
    
    def create_menu(self):
        """Cria o menu do system tray"""
        menu = Gtk.Menu()
        
        # Status
        self.status_item = Gtk.MenuItem(label="Status: Desconectado")
        self.status_item.set_sensitive(False)
        menu.append(self.status_item)
        
        # Separador
        separator = Gtk.SeparatorMenuItem()
        menu.append(separator)
        
        # Conectar
        self.connect_item = Gtk.MenuItem(label="Conectar")
        self.connect_item.connect("activate", lambda x: self.connect_vpn())
        menu.append(self.connect_item)
        
        # Desconectar
        self.disconnect_item = Gtk.MenuItem(label="Desconectar")
        self.disconnect_item.connect("activate", lambda x: self.disconnect_vpn())
        menu.append(self.disconnect_item)
        
        # Configurações
        config_item = Gtk.MenuItem(label="Configurações")
        config_item.connect("activate", lambda x: self.show_config_dialog())
        menu.append(config_item)
        
        # Separador
        separator2 = Gtk.SeparatorMenuItem()
        menu.append(separator2)
        
        # Sair
        quit_item = Gtk.MenuItem(label="Sair")
        quit_item.connect("activate", self.quit_app)
        menu.append(quit_item)
        
        menu.show_all()
        return menu
    
    def update_indicator_status(self):
        """Atualiza o status no indicator"""
        if not self.indicator:
            return
            
        if self.connected:
            self.status_item.set_label(f"Status: Conectado ({self.config.get('host', '')})")
            self.indicator.set_icon("network-vpn-symbolic")
            self.connect_item.set_sensitive(False)
            self.disconnect_item.set_sensitive(True)
        else:
            self.status_item.set_label("Status: Desconectado")
            self.indicator.set_icon("network-vpn")
            self.connect_item.set_sensitive(True)
            self.disconnect_item.set_sensitive(False)
    
    def quit_app(self, widget=None):
        """Sai da aplicação"""
        if self.connected:
            self.disconnect_vpn()
        Gtk.main_quit()
    
    def run(self):
        """Executa o programa principal"""
        if not self.check_dependencies():
            sys.exit(1)
        
        if len(sys.argv) > 1:
            # Modo comando
            if sys.argv[1] == 'connect':
                self.connect_vpn()
            elif sys.argv[1] == 'disconnect':
                self.disconnect_vpn()
            elif sys.argv[1] == 'config':
                self.show_config_dialog()
            elif sys.argv[1] == 'status':
                status = "Conectado" if self.connected else "Desconectado"
                print(f"Status: {status}")
            else:
                print("Uso: fortivpn_manager.py [connect|disconnect|config|status]")
        else:
            # Modo interface gráfica
            if not HAS_GTK:
                # Fallback para zenity se GTK não estiver disponível
                self.zenity_interface()
            else:
                # System tray mode
                signal.signal(signal.SIGINT, signal.SIG_DFL)
                try:
                    Gtk.main()
                except KeyboardInterrupt:
                    self.quit_app()
    
    def zenity_interface(self):
        """Interface simples usando apenas Zenity"""
        while True:
            choices = [
                "Conectar VPN",
                "Desconectar VPN", 
                "Configurações",
                "Status",
                "Sair"
            ]
            
            try:
                result = subprocess.run([
                    'zenity', '--list',
                    '--title', 'FortiVPN Manager',
                    '--text', 'Escolha uma opção:',
                    '--column', 'Ação'
                ] + choices, capture_output=True, text=True)
                
                if result.returncode != 0:
                    break
                
                choice = result.stdout.strip()
                
                if choice == "Conectar VPN":
                    self.connect_vpn()
                elif choice == "Desconectar VPN":
                    self.disconnect_vpn()
                elif choice == "Configurações":
                    self.show_config_dialog()
                elif choice == "Status":
                    status = "Conectado" if self.connected else "Desconectado"
                    self.show_info(f"Status da VPN: {status}")
                elif choice == "Sair":
                    break
                    
            except Exception as e:
                self.show_error(f"Erro na interface: {e}")
                break
        
        if self.connected:
            self.disconnect_vpn()

if __name__ == "__main__":
    manager = FortiVPNManager()
    manager.run()