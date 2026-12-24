#!/data/data/com.termux/files/usr/bin/bash

# ==========================================
# SYNERIUS | PUBLIC INTELLIGENCE TOOLKIT
# Version 1.1
# ==========================================

RED='\033[1;31m'
DARKRED='\033[0;31m'
WHITE='\033[1;37m'
GRAY='\033[0;90m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
CYAN='\033[1;36m'
RESET='\033[0m'

line() {
    echo -e "${DARKRED}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
}

banner() {
    clear
    echo -e "${RED}"
    echo '  ███████╗██╗   ██╗███╗   ██╗███████╗'
    echo '  ██╔════╝╚██╗ ██╔╝████╗  ██║██╔════╝'
    echo '  ███████╗ ╚████╔╝ ██╔██╗ ██║█████╗'
    echo '  ╚════██║  ╚██╔╝  ██║╚██╗██║██╔══╝'
    echo '  ███████║   ██║   ██║ ╚████║███████╗'
    echo '  ╚══════╝   ╚═╝   ╚═╝  ╚═══╝╚══════╝'
    echo -e "${RESET}"
    echo -e "       ${WHITE}S Y N E R I U S${RESET}"
    echo -e "    ${GRAY}PUBLIC INTELLIGENCE TOOLKIT${RESET}"
    echo -e "         ${RED}VERSION 1.1${RESET}"
    line
}

pause() {
    echo
    read -rp "Pressione ENTER para continuar..."
}

username_search() {
    banner
    echo -e "${WHITE} [ USERNAME FINDER ]${RESET}"
    line
    echo "Pesquisa em mecanismos públicos."
    echo
    read -rp "Nome de usuário: " USERNAME

    if [[ ! "$USERNAME" =~ ^[A-Za-z0-9._-]{2,32}$ ]]; then
        echo -e "${RED}Nome inválido.${RESET}"
        pause
        return
    fi

    SITES=(
        "Instagram|instagram.com"
        "TikTok|tiktok.com"
        "X / Twitter|x.com"
        "Reddit|reddit.com"
        "GitHub|github.com"
        "Twitch|twitch.tv"
        "Pinterest|pinterest.com"
        "YouTube|youtube.com"
        "Roblox|roblox.com"
        "Steam|steamcommunity.com"
        "Facebook|facebook.com"
        "Threads|threads.net"
    )

    while true; do
        banner
        echo -e " ${CYAN}USUÁRIO:${RESET} $USERNAME"
        line

        for i in "${!SITES[@]}"; do
            printf " ${RED}%02d${RESET}  %s\n" "$((i+1))" "${SITES[$i]%%|*}"
        done

        echo
        echo " 00  Voltar"
        line
        read -rp "SYNERIUS > " OPTION

        [[ "$OPTION" == "0" || "$OPTION" == "00" ]] && break

        if [[ "$OPTION" =~ ^[0-9]+$ ]] &&
           (( OPTION >= 1 && OPTION <= ${#SITES[@]} )); then

            DOMAIN="${SITES[$((OPTION-1))]#*|}"
            URL="https://www.google.com/search?q=site%3A${DOMAIN}+%22${USERNAME}%22"

            echo
            echo -e "${GREEN}[+] Pesquisa preparada:${RESET}"
            echo "$URL"

            if command -v termux-open-url >/dev/null 2>&1; then
                read -rp "Abrir no navegador? (s/n): " OPEN
                [[ "$OPEN" =~ ^[Ss]$ ]] && termux-open-url "$URL"
            fi
            pause
        else
            echo -e "${RED}Opção inválida.${RESET}"
            sleep 1
        fi
    done
}

valid_ipv4() {
    local IP="$1"
    local OCTET
    local -a PARTS

    [[ "$IP" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || return 1

    IFS='.' read -r -a PARTS <<< "$IP"

    for OCTET in "${PARTS[@]}"; do
        (( 10#$OCTET <= 255 )) || return 1
    done

    return 0
}

valid_ipv6_format() {
    local IP="$1"

    [[ "$IP" == *:* ]] || return 1
    [[ "$IP" =~ ^[0-9A-Fa-f:.]+$ ]] || return 1
    [[ "$IP" != *:::* ]] || return 1

    return 0
}

ip_lookup() {
    banner
    echo -e "${WHITE} [ IP INTELLIGENCE ]${RESET}"
    line
    echo -e " ${GREEN}IPv4${RESET} e ${CYAN}IPv6${RESET} suportados"
    echo
    read -rp "Digite o endereço IP: " IP

    if valid_ipv4 "$IP"; then
        IP_TYPE="IPv4"
    elif valid_ipv6_format "$IP"; then
        IP_TYPE="IPv6"
    else
        echo
        echo -e "${RED}[!] Formato de IP inválido.${RESET}"
        pause
        return
    fi

    echo
    echo -e "${YELLOW}[*] Consultando banco de dados...${RESET}"

    DATA=$(curl -fsS --max-time 20 \
        "https://ipwho.is/${IP}")

    if [[ -z "$DATA" ]] || \
       [[ "$(echo "$DATA" | jq -r '.success // false')" != "true" ]]; then
        echo
        echo -e "${RED}[!] Consulta não concluída.${RESET}"
        echo "Verifique o IP ou tente novamente."
        pause
        return
    fi

    echo
    banner
    echo -e "${GREEN} [ CONSULTA CONCLUÍDA ]${RESET}"
    line

    echo -e "${WHITE} IDENTIFICAÇÃO${RESET}"
    echo -e " ${GRAY}Endereço:${RESET}   $(echo "$DATA" | jq -r '.ip // "N/A"')"
    echo -e " ${GRAY}Protocolo:${RESET}  $IP_TYPE"
    echo -e " ${GRAY}Tipo:${RESET}       $(echo "$DATA" | jq -r '.type // "N/A"')"

    line
    echo -e "${WHITE} LOCALIZAÇÃO APROXIMADA${RESET}"
    echo -e " ${GRAY}País:${RESET}       $(echo "$DATA" | jq -r '.country // "N/A"')"
    echo -e " ${GRAY}Região:${RESET}     $(echo "$DATA" | jq -r '.region // "N/A"')"
    echo -e " ${GRAY}Cidade:${RESET}     $(echo "$DATA" | jq -r '.city // "N/A"')"
    echo -e " ${GRAY}CEP:${RESET}        $(echo "$DATA" | jq -r '.postal // "N/A"')"
    echo -e " ${GRAY}Continente:${RESET} $(echo "$DATA" | jq -r '.continent // "N/A"')"

    line
    echo -e "${WHITE} CONEXÃO${RESET}"
    echo -e " ${GRAY}Provedor:${RESET}   $(echo "$DATA" | jq -r '.connection.isp // "N/A"')"
    echo -e " ${GRAY}Organização:${RESET} $(echo "$DATA" | jq -r '.connection.org // "N/A"')"
    echo -e " ${GRAY}ASN:${RESET}        $(echo "$DATA" | jq -r '.connection.asn // "N/A"')"
    echo -e " ${GRAY}Domínio:${RESET}    $(echo "$DATA" | jq -r '.connection.domain // "N/A"')"

    line
    echo -e "${WHITE} INFORMAÇÕES ADICIONAIS${RESET}"
    echo -e " ${GRAY}Latitude:${RESET}   $(echo "$DATA" | jq -r '.latitude // "N/A"')"
    echo -e " ${GRAY}Longitude:${RESET}  $(echo "$DATA" | jq -r '.longitude // "N/A"')"
    echo -e " ${GRAY}Fuso:${RESET}       $(echo "$DATA" | jq -r '.timezone.id // "N/A"')"
    echo -e " ${GRAY}Horário:${RESET}    $(echo "$DATA" | jq -r '.timezone.current_time // "N/A"')"

    line
    echo -e "${YELLOW}[!] Dados de localização são estimativas.${RESET}"
    echo -e "${GRAY}A consulta não identifica o proprietário do IP.${RESET}"

    pause
}

while true; do
    banner

    echo -e "${WHITE} [ MENU PRINCIPAL ]${RESET}"
    echo
    echo -e " ${RED}01${RESET}  Username Finder"
    echo -e " ${RED}02${RESET}  IP Intelligence (IPv4 / IPv6)"
    echo -e " ${RED}00${RESET}  Sair"
    echo
    line

    read -rp "SYNERIUS > " CHOICE

    case "$CHOICE" in
        1|01) username_search ;;
        2|02) ip_lookup ;;
        0|00) clear; echo -e "${RED}SYNERIUS encerrada.${RESET}"; exit 0 ;;
        *) echo -e "${RED}Opção inválida.${RESET}"; sleep 1 ;;
    esac
done


#!/data/data/com.termux/files/usr/bin/bash

RED='\033[1;31m'
WHITE='\033[1;37m'
GRAY='\033[0;90m'
RESET='\033[0m'

banner() {
clear
echo -e "${RED}"
echo '  ███████╗██╗   ██╗███╗   ██╗███████╗██████╗ ██╗██╗   ██╗███████╗'
echo '  ██╔════╝╚██╗ ██╔╝████╗  ██║██╔════╝██╔══██╗██║██║   ██║██╔════╝'
echo '  ███████╗ ╚████╔╝ ██╔██╗ ██║█████╗  ██████╔╝██║██║   ██║███████╗'
echo '  ╚════██║  ╚██╔╝  ██║╚██╗██║██╔══╝  ██╔══██╗██║╚██╗ ██╔╝╚════██║'
echo '  ███████║   ██║   ██║ ╚████║███████╗██║  ██║██║ ╚████╔╝ ███████║'
echo '  ╚══════╝   ╚═╝   ╚═╝  ╚═══╝╚══════╝╚═╝  ╚═╝╚═╝  ╚═══╝  ╚══════╝'
echo -e "${RESET}"
echo -e "          ${WHITE}PUBLIC INTELLIGENCE TOOLKIT${RESET}"
echo -e "          ${GRAY}VERSION 1.0 | TERMUX${RESET}"
echo
}

pause() {
    echo
    read -rp "Pressione ENTER para continuar..."
}

username_search() {
    banner
    echo -e "${WHITE}USERNAME FINDER${RESET}"
    echo "Pesquisa de usuários em fontes públicas."
    echo
    read -rp "Nome de usuário: " USERNAME

    if [[ ! "$USERNAME" =~ ^[A-Za-z0-9._-]{2,32}$ ]]; then
        echo -e "${RED}Nome de usuário inválido.${RESET}"
        pause
        return
    fi

    SITES=(
        "Instagram|instagram.com"
        "TikTok|tiktok.com"
        "X / Twitter|x.com"
        "Reddit|reddit.com"
        "GitHub|github.com"
        "Twitch|twitch.tv"
        "Pinterest|pinterest.com"
        "YouTube|youtube.com"
        "Roblox|roblox.com"
        "Steam|steamcommunity.com"
        "Facebook|facebook.com"
        "Threads|threads.net"
    )

    while true; do
        banner
        echo "Usuário pesquisado: $USERNAME"
        echo

        for i in "${!SITES[@]}"; do
            echo "$((i+1))) ${SITES[$i]%%|*}"
        done

        echo "0) Voltar"
        echo
        read -rp "SYNERIUS > " OPTION

        [[ "$OPTION" == "0" ]] && break

        if [[ "$OPTION" =~ ^[0-9]+$ ]] &&
           (( OPTION >= 1 && OPTION <= ${#SITES[@]} )); then

            DOMAIN="${SITES[$((OPTION-1))]#*|}"
            URL="https://www.google.com/search?q=site%3A${DOMAIN}+%22${USERNAME}%22"

            echo
            echo "Pesquisa pública:"
            echo "$URL"

            if command -v termux-open-url >/dev/null 2>&1; then
                read -rp "Abrir no navegador? (s/n): " OPEN
                [[ "$OPEN" =~ ^[Ss]$ ]] && termux-open-url "$URL"
            fi

            pause
        else
            echo "Opção inválida."
            sleep 1
        fi
    done
}

ip_lookup() {
    banner
    echo -e "${WHITE}IP LOOKUP${RESET}"
    echo
    read -rp "Digite o IPv4: " IP

    if [[ ! "$IP" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
        echo -e "${RED}Formato IPv4 inválido.${RESET}"
        pause
        return
    fi

    IFS='.' read -r -a OCTETS <<< "$IP"
    for OCTET in "${OCTETS[@]}"; do
        if (( 10#$OCTET > 255 )); then
            echo "Endereço IPv4 inválido."
            pause
            return
        fi
    done

    echo
    echo "Consultando..."
    DATA=$(curl -fsS --max-time 15 "https://ipwho.is/${IP}")

    if [[ -z "$DATA" ]] || [[ "$(echo "$DATA" | jq -r '.success')" != "true" ]]; then
        echo "Não foi possível consultar esse IP."
        pause
        return
    fi

    echo
    echo -e "${RED}===== RESULTADO =====${RESET}"
    echo "IP:       $(echo "$DATA" | jq -r '.ip')"
    echo "Tipo:     $(echo "$DATA" | jq -r '.type')"
    echo "País:     $(echo "$DATA" | jq -r '.country')"
    echo "Região:   $(echo "$DATA" | jq -r '.region')"
    echo "Cidade:   $(echo "$DATA" | jq -r '.city')"
    echo "CEP:      $(echo "$DATA" | jq -r '.postal')"
    echo "Provedor: $(echo "$DATA" | jq -r '.connection.isp')"
    echo "ASN:      $(echo "$DATA" | jq -r '.connection.asn')"
    echo "Domínio:  $(echo "$DATA" | jq -r '.connection.domain')"
    echo "Fuso:     $(echo "$DATA" | jq -r '.timezone.id')"

    echo
    echo -e "${GRAY}Localização aproximada. Não identifica o proprietário do IP.${RESET}"
    pause
}

while true; do
    banner
    echo -e "${WHITE}MENU PRINCIPAL${RESET}"
    echo
    echo "1) Username Finder"
    echo "2) IP Lookup"
    echo "0) Sair"
    echo
    read -rp "SYNERIUS > " CHOICE

    case "$CHOICE" in
        1) username_search ;;
        2) ip_lookup ;;
        0) clear; exit 0 ;;
        *) echo "Opção inválida."; sleep 1 ;;
    esac
done

