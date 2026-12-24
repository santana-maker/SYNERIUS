#!/data/data/com.termux/files/usr/bin/bash

set -e

RED='\033[1;31m'
WHITE='\033[1;37m'
GREEN='\033[1;32m'
RESET='\033[0m'

echo -e "${RED}"
echo "  ███████╗██╗   ██╗"
echo "  ██╔════╝╚██╗ ██╔╝"
echo "  ███████╗ ╚████╔╝"
echo "  ╚════██║  ╚██╔╝"
echo "  ███████║   ██║"
echo "  ╚══════╝   ╚═╝"
echo -e "${WHITE}  SYNERIUS INSTALLER"
echo -e "${RESET}"

if ! command -v pkg >/dev/null 2>&1; then
    echo "Este instalador foi desenvolvido para Termux."
    exit 1
fi

echo "[1/3] Instalando dependências..."
pkg install curl jq -y

echo "[2/3] Baixando SYNERIUS..."
curl -fL \
"https://raw.githubusercontent.com/santana-maker/SYNERIUS/main/SYNERIUS.sh" \
-o "$PREFIX/bin/synerius"

chmod +x "$PREFIX/bin/synerius"

echo "[3/3] Finalizando instalação..."

echo -e "${GREEN}SYNERIUS instalado com sucesso!${RESET}"
echo "Para iniciar, digite: synerius"
