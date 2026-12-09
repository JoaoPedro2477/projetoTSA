#!/usr/bin/bash

echo "Scrip a funcionar"

# Obter a memória RAM total e livre
cat /proc/meminfo | grep MemTotal
cat /proc/meminfo | grep MemFree


