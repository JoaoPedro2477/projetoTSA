#!/usr/bin/bash

echo "Scrip a funcionar"

#!/usr/bin/env bash

# Mostrar a data e a hora atuais
printf '\n=== Data e hora ===\n'
date '+%d/%m/%Y %H:%M:%S'

# Mostrar o sistema operativo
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

printf '\n=== Memória RAM ===\n'

case "$OSTYPE" in
    msys|cygwin)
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

# Mostrar informações sobre o processador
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

# Mostrar a temperatura da placa gráfica
printf '\n=== Temperatura da placa gráfica ===\n'

if command -v nvidia-smi >/dev/null 2>&1; then
    temperatura=$(nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits)
    printf 'Temperatura da GPU: %s °C\n' "$temperatura"
else
    echo "Não foi possível obter a temperatura da GPU."
fi

# Mostrar os endereços IP das interfaces de rede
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


# Mostrar o estado das interfaces e as rotas de rede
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