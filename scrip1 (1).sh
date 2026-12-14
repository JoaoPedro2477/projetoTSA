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