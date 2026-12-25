
#!/data/data/com.termux/files/usr/bin/bash

# ==========================================
# SYNERIUS | PUBLIC INTELLIGENCE TOOLKIT
# Version 2.0 - AUGMENTED
# ==========================================

RED='\033[1;31m'
DARKRED='\033[0;31m'
WHITE='\033[1;37m'
GRAY='\033[0;90m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
CYAN='\033[1;36m'
MAGENTA='\033[1;35m'
RESET='\033[0m'

HISTORY_FILE="${HOME}/.synerius_history"
mkdir -p "$(dirname "$HISTORY_FILE")"

check_deps() {
    local missing=()
    command -v curl >/dev/null 2>&1 || missing+=("curl")
    command -v jq >/dev/null 2>&1 || missing+=("jq")
    command -v dig >/dev/null 2>&1 || missing+=("dnsutils")
    command -v whois >/dev/null 2>&1 || missing+=("whois")
    command -v sha1sum >/dev/null 2>&1 || missing+=("coreutils")

    if ((${#missing[@]})); then
        echo -e "${YELLOW}[!] Dependências faltando: ${missing[*]}${RESET}"
        echo "Instale com: pkg install curl jq dnsutils whois coreutils"
        read -rp "ENTER para continuar..."
    fi
}

line() {
    printf "${DARKRED}"
    printf '━%.0s' $(seq 1 50)
    printf "${RESET}\n"
}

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
    echo -e "       ${WHITE}S Y N E R I U S${RESET} ${MAGENTA}v2.0${RESET}"
    echo -e "    ${GRAY}PUBLIC INTELLIGENCE TOOLKIT${RESET}"
    line
}

pause() {
    echo
    read -rp "Pressione ENTER para continuar..."
}

add_history() {
    [[ -z "$1" ]] && return
    printf '%s\t%s\n' "$2" "$1" >> "$HISTORY_FILE"
    sort -u "$HISTORY_FILE" | tail -n 10 > "${HISTORY_FILE}.tmp"
    mv "${HISTORY_FILE}.tmp" "$HISTORY_FILE"
}

show_history() {
    banner
    echo -e "${CYAN}ÚLTIMAS CONSULTAS${RESET}"
    line
    if [[ -s "$HISTORY_FILE" ]]; then
        while IFS=$'\t' read -r type target; do
            printf " [%s] %s\n" "$type" "$target"
        done < "$HISTORY_FILE"
    else
        echo "Nenhum histórico registrado."
    fi
    pause
}

valid_ip() {
    local IP="$1"
    if [[ "$IP" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
        IFS='.' read -ra PARTS <<< "$IP"
        for OCTET in "${PARTS[@]}"; do
            ((10#$OCTET <= 255)) || return 1
        done
        return 0
    elif [[ "$IP" == *:* && "$IP" =~ ^[0-9A-Fa-f:.]+$ ]]; then
        return 0
    fi
    return 1
}

# MODULE 1 - USERNAME HUNTER
username_search() {
    banner
    echo -e "${WHITE}[ USERNAME HUNTER ]${RESET}"
    line
    read -rp "Nome de usuário: " USERNAME

    if [[ ! "$USERNAME" =~ ^[A-Za-z0-9._-]{2,32}$ ]]; then
        echo -e "${RED}Nome inválido.${RESET}"
        pause
        return
    fi

    add_history "$USERNAME" "USER"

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
        "Medium|medium.com"
        "Dev.to|dev.to"
        "HackerOne|hackerone.com"
    )

    while true; do
        banner
        echo -e "${CYAN}ALVO: $USERNAME${RESET}"
        line
        echo "01 - Pesquisa individual"
        echo "02 - Hunter Mode (links)"
        echo "03 - Abrir tudo no navegador"
        echo "00 - Voltar"
        line
        read -rp "SYNERIUS > " MODE

        case "$MODE" in
            1)
                while true; do
                    banner
                    for i in "${!SITES[@]}"; do
                        printf "%02d - %s\n" "$((i+1))" "${SITES[$i]%%|*}"
                    done
                    echo "00 - Voltar"
                    read -rp "Escolha: " OPTION
                    [[ "$OPTION" == "0" || "$OPTION" == "00" ]] && break

                    if [[ "$OPTION" =~ ^[0-9]+$ ]] &&
                       ((OPTION >= 1 && OPTION <= ${#SITES[@]})); then
                        DOMAIN="${SITES[$((OPTION-1))]#*|}"
                        URL="https://www.google.com/search?q=site%3A${DOMAIN}+%22${USERNAME}%22"
                        echo "$URL"
                        if command -v termux-open-url >/dev/null 2>&1; then
                            read -rp "Abrir? (s/n): " OPEN
                            [[ "$OPEN" =~ ^[Ss]$ ]] && termux-open-url "$URL"
                        fi
                        pause
                    else
                        echo "Opção inválida."
                    fi
                done
                ;;
            2)
                for site in "${SITES[@]}"; do
                    NAME="${site%%|*}"
                    DOMAIN="${site#*|}"
                    echo "$NAME: https://www.google.com/search?q=site%3A${DOMAIN}+%22${USERNAME}%22"
                done
                pause
                ;;
            3)
                if ! command -v termux-open-url >/dev/null 2>&1; then
                    echo "termux-open-url não encontrado."
                else
                    read -rp "Abrir todas as pesquisas? (s/n): " CONF
                    if [[ "$CONF" =~ ^[Ss]$ ]]; then
                        for site in "${SITES[@]}"; do
                            DOMAIN="${site#*|}"
                            termux-open-url "https://www.google.com/search?q=site%3A${DOMAIN}+%22${USERNAME}%22"
                            sleep 0.5
                        done
                    fi
                fi
                pause
                ;;
            0|00) break ;;
            *) echo "Opção inválida."; sleep 1 ;;
        esac
    done
}

# MODULE 2 - IP INTELLIGENCE
ip_lookup() {
    banner
    echo -e "${WHITE}[ IP INTELLIGENCE ]${RESET}"
    line
    read -rp "Digite o IP: " IP

    if ! valid_ip "$IP"; then
        echo -e "${RED}Formato de IP inválido.${RESET}"
        pause
        return
    fi

    add_history "$IP" "IP"
    echo -e "${YELLOW}Consultando API...${RESET}"

    DATA=$(curl -fsS --max-time 20 "https://ipwho.is/${IP}" 2>/dev/null)

    if [[ -z "$DATA" ]] || [[ "$(jq -r '.success // false' <<< "$DATA")" != "true" ]]; then
        echo -e "${RED}Falha na consulta.${RESET}"
        pause
        return
    fi

    banner
    echo -e "${GREEN}[ RELATÓRIO DE IP ]${RESET}"
    line
    echo "IP: $(jq -r '.ip // "N/A"' <<< "$DATA")"
    echo "Tipo: $(jq -r '.type // "N/A"' <<< "$DATA")"
    echo "Provedor: $(jq -r '.connection.isp // "N/A"' <<< "$DATA")"
    echo "ASN: $(jq -r '.connection.asn // "N/A"' <<< "$DATA")"
    echo "Domínio: $(jq -r '.connection.domain // "N/A"' <<< "$DATA")"
    line
    echo "País: $(jq -r '.country // "N/A"' <<< "$DATA")"
    echo "Região: $(jq -r '.region // "N/A"' <<< "$DATA")"
    echo "Cidade: $(jq -r '.city // "N/A"' <<< "$DATA")"
    echo "Latitude: $(jq -r '.latitude // "N/A"' <<< "$DATA")"
    echo "Longitude: $(jq -r '.longitude // "N/A"' <<< "$DATA")"
    echo -e "${GRAY}A localização é aproximada e não identifica um endereço residencial.${RESET}"

    if command -v dig >/dev/null 2>&1; then
        line
        echo "DNS reverso:"
        dig +short -x "$IP"
    fi
    pause
}

# MODULE 3 - DOMAIN RECON
domain_recon() {
    banner
    echo -e "${WHITE}[ DOMAIN RECON ]${RESET}"
    line
    read -rp "Domínio (ex: example.com): " DOMAIN
    DOMAIN="${DOMAIN,,}"
    DOMAIN="${DOMAIN#http://}"
    DOMAIN="${DOMAIN#https://}"
    DOMAIN="${DOMAIN%%/*}"

    if [[ ! "$DOMAIN" =~ ^([a-zA-Z0-9-]+\.)+[a-zA-Z]{2,}$ ]]; then
        echo "Domínio inválido."
        pause
        return
    fi

    add_history "$DOMAIN" "DOMAIN"
    banner
    echo -e "${GREEN}[ ANÁLISE DE DOMÍNIO ]${RESET}"
    echo "Alvo: $DOMAIN"
    line

    if command -v whois >/dev/null 2>&1; then
        echo "WHOIS (resumo):"
        whois "$DOMAIN" 2>/dev/null |
            grep -iE "registrar:|creation date:|registry expiry|name server:" |
            head -n 12
        line
    fi

    if command -v dig >/dev/null 2>&1; then
        for TYPE in A AAAA MX NS TXT; do
            echo "$TYPE:"
            dig +short "$TYPE" "$DOMAIN" | head -n 8
            echo
        done
    fi

    pause
}

# MODULE 4 - CREDENTIAL CHECKER
credential_checker() {
    banner
    echo -e "${WHITE}[ CREDENTIAL CHECKER ]${RESET}"
    line
    echo "Análise local de força e consulta de vazamentos."
    echo "A senha não será salva nem enviada em texto puro."
    echo
    read -rsp "Senha para análise: " PASS
    echo

    if [[ -z "$PASS" ]]; then
        echo "Nenhuma senha informada."
        pause
        return
    fi

    local LEN=${#PASS}
    local SCORE=0
    ((LEN >= 8)) && ((SCORE+=1))
    ((LEN >= 12)) && ((SCORE+=1))
    [[ "$PASS" =~ [A-Z] ]] && ((SCORE+=1))
    [[ "$PASS" =~ [a-z] ]] && ((SCORE+=1))
    [[ "$PASS" =~ [0-9] ]] && ((SCORE+=1))
    [[ "$PASS" =~ [^a-zA-Z0-9] ]] && ((SCORE+=1))

    line
    echo "Comprimento: $LEN caracteres"

    case "$SCORE" in
        0|1|2) echo -e "${RED}Força: FRACA${RESET}" ;;
        3|4) echo -e "${YELLOW}Força: MODERADA${RESET}" ;;
        *) echo -e "${GREEN}Força: FORTE${RESET}" ;;
    esac

    if command -v sha1sum >/dev/null 2>&1 &&
       command -v curl >/dev/null 2>&1; then
        SHA1=$(printf '%s' "$PASS" | sha1sum | awk '{print toupper($1)}')
        PREFIX="${SHA1:0:5}"
        SUFFIX="${SHA1:5}"

        echo
        echo "Consultando banco de senhas comprometidas..."
        HIBP_DATA=$(curl -fsS --max-time 15 \
            "https://api.pwnedpasswords.com/range/$PREFIX" 2>/dev/null)

        if [[ -n "$HIBP_DATA" ]]; then
            COUNT=$(awk -F: -v s="$SUFFIX" 'toupper($1)==s {print $2}' <<< "$HIBP_DATA")
            if [[ -n "$COUNT" ]]; then
                echo -e "${RED}[!] Encontrada em vazamentos: $COUNT ocorrência(s).${RESET}"
            else
                echo -e "${GREEN}[+] Não encontrada na base consultada.${RESET}"
            fi
        else
            echo -e "${YELLOW}[!] Serviço indisponível.${RESET}"
        fi
    fi

    unset PASS SHA1 PREFIX SUFFIX HIBP_DATA
    pause
}

# MAIN MENU
main_menu() {
    check_deps

    while true; do
        banner
        show_history 2>/dev/null
        echo
        echo -e "${WHITE} [ MENU PRINCIPAL ]${RESET}"
        line
        echo -e "${RED}01${RESET} - Username Hunter"
        echo -e "${RED}02${RESET} - IP Intelligence"
        echo -e "${RED}03${RESET} - Domain Recon"
        echo -e "${RED}04${RESET} - Credential Checker"
        echo -e "${RED}05${RESET} - Histórico"
        echo -e "${RED}00${RESET} - Sair"
        line
        read -rp "SYNERIUS > " CHOICE

        case "$CHOICE" in
            1|01) username_search ;;
            2|02) ip_lookup ;;
            3|03) domain_recon ;;
            4|04) credential_checker ;;
            5|05) show_history ;;
            0|00) clear; echo "SYNERIUS encerrado."; exit 0 ;;
            *) echo "Opção inválida."; sleep 1 ;;
        esac
    done
}

main_menu

