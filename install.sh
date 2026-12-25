#!/data/data/com.termux/files/usr/bin/bash
set -e

RED='\033[1;31m'
WHITE='\033[1;37m'
GREEN='\033[1;32m'
RESET='\033[0m'

VERSION="7bd46faeeb116b27251da55c3c9433e6ac2a4c3a"
URL="https://raw.githubusercontent.com/santana-maker/SYNERIUS/$VERSION/SYNERIUS.sh"

echo -e "${RED}SYNERIUS INSTALLER${RESET}"

pkg install curl jq dnsutils whois coreutils -y

mkdir -p "$PREFIX/bin"

curl -fL "$URL" -o "$PREFIX/bin/synerius"
chmod +x "$PREFIX/bin/synerius"

echo -e "${GREEN}SYNERIUS 2.0 instalado com sucesso!${RESET}"
echo "Execute: synerius"
