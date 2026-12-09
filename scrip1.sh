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