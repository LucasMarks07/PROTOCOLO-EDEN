#!/bin/sh
# Gera "Protocolo Eden.exe" (precisa do mingw-w64: sudo apt install mingw-w64)
set -e
cd "$(dirname "$0")"
x86_64-w64-mingw32-windres -c 65001 app.rc -O coff -o app.res
x86_64-w64-mingw32-gcc -O2 -s -municode -mwindows -static launcher.c app.res -o "../Protocolo Eden.exe" -ladvapi32 -lshell32
echo "Pronto: ../Protocolo Eden.exe"

# Instalador (precisa do nsis: sudo apt install nsis)
# Monta a pasta jogo/ com o .exe, o README e a pasta src, depois roda:
#   makensis instalador.nsi
