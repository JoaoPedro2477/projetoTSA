#!/usr/bin/env bash

# Função para mostrar a data e hora
data_hora() {
    printf '\n=== Data e hora ===\n'
    date '+%d/%m/%Y %H:%M:%S'
}

# Função para mostrar o sistema operativo
sistema_operativo() {
    printf '\n=== Sistema operativo ===\n'

    case "$OSTYPE" in
        msys*|cygwin*)
            powershell.exe -NoProfile -Command '(Get-CimInstance Win32_OperatingSystem).Caption'
            ;;
        linux*)
            (
                . /etc/os-release
                printf '%s\n' "$PRETTY_NAME"
            )
            ;;
        *)
            uname -s
            ;;
    esac
}

# Função para mostrar a memória RAM
memoria_ram() {
    printf '\n=== Memória RAM ===\n'

    case "$OSTYPE" in
        msys*|cygwin*)
            powershell.exe -NoProfile -Command '
                $os = Get-CimInstance Win32_OperatingSystem
                "RAM total: {0:N2} GiB" -f ($os.TotalVisibleMemorySize / 1MB)
                "RAM livre: {0:N2} GiB" -f ($os.FreePhysicalMemory / 1MB)
            '
            ;;
        linux*)
            awk '
                /^MemTotal:/ { printf "RAM total: %.2f GiB\n", $2 / 1048576 }
                /^MemFree:/  { printf "RAM livre: %.2f GiB\n", $2 / 1048576 }
            ' /proc/meminfo
            ;;
    esac
}

# Função para mostrar o processador
processador() {
    printf '\n=== Processador ===\n'

    case "$OSTYPE" in
        msys*|cygwin*)
            powershell.exe -NoProfile -Command '
                Get-CimInstance Win32_Processor |
                    Format-List Name, NumberOfCores, NumberOfLogicalProcessors
            '
            ;;
        linux*)
            lscpu
            ;;
    esac
}

# Função para mostrar a temperatura da placa gráfica
temperatura_gpu() {
    printf '\n=== Temperatura da placa gráfica ===\n'

    if command -v nvidia-smi >/dev/null 2>&1; then
        temperatura=$(nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits)
        printf 'Temperatura da GPU: %s °C\n' "$temperatura"
    else
        echo "Não foi possível obter a temperatura da GPU."
    fi
}

# Função para mostrar os endereços IP
enderecos_ip() {
    printf '\n=== Endereços IP ===\n'

    case "$OSTYPE" in
        msys*|cygwin*)
            powershell.exe -NoProfile -Command '
                Get-NetIPAddress |
                    Format-Table InterfaceAlias, AddressFamily, IPAddress
            '
            ;;
        linux*)
            ip -br address show
            ;;
    esac
}

# Função para mostrar as interfaces e rotas de rede
interfaces_rotas() {
    printf '\n=== Interfaces de rede ===\n'

    case "$OSTYPE" in
        msys*|cygwin*)
            powershell.exe -NoProfile -Command '
                Get-NetAdapter | Format-Table Name, Status, LinkSpeed

                Write-Output "=== Rotas IPv4 e IPv6 ==="
                Get-NetRoute |
                    Format-Table InterfaceAlias, DestinationPrefix, NextHop
            '
            ;;
        linux*)
            ip -br link show

            printf '\n=== Rotas IPv4 ===\n'
            ip -4 route show

            printf '\n=== Rotas IPv6 ===\n'
            ip -6 route show
            ;;
    esac
}

# Menu principal
while true; do
    clear

    echo "======================================"
    echo "       MONITORIZAÇÃO DO SISTEMA"
    echo "======================================"
    echo "1 - Data e hora"
    echo "2 - Sistema operativo"
    echo "3 - Memória RAM"
    echo "4 - Processador"
    echo "5 - Temperatura da placa gráfica"
    echo "6 - Endereços IP"
    echo "7 - Interfaces de rede e rotas"
    echo "8 - Mostrar todas as informações"
    echo "0 - Sair"
    echo "======================================"

    read -p "Escolha uma opção: " opcao || break

    case "$opcao" in
        1) data_hora ;;
        2) sistema_operativo ;;
        3) memoria_ram ;;
        4) processador ;;
        5) temperatura_gpu ;;
        6) enderecos_ip ;;
        7) interfaces_rotas ;;
        8)
            data_hora
            sistema_operativo
            memoria_ram
            processador
            temperatura_gpu
            enderecos_ip
            interfaces_rotas
            ;;
        0)
            echo "A terminar o programa..."
            break
            ;;
        *)
            echo "Opção inválida!"
            ;;
    esac

    echo ""
    read -p "Prima ENTER para voltar ao menu..." || break
done