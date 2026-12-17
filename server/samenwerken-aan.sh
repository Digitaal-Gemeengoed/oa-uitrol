#!/usr/bin/env bash
# Samen bewerken (RTC 0.1) aanzetten: de samenwerkdienst op VPS 3 en de
# koppeling op VPS 1. Proof of concept; zie oa-samenwerken/README.md.
#
# Eerst op VPS 3 (diensten):
#   sudo /opt/oa-uitrol/server/samenwerken-aan.sh
# Dat toont een regel voor VPS 1. Daarna op VPS 1 (toegang):
#   sudo /opt/oa-uitrol/server/samenwerken-aan.sh <sleutel>
#
# Uitzetten: op VPS 3 "samenwerken" uit COMPOSE_PROFILES halen en op VPS 1
# SAMENWERKEN_SLEUTEL leegmaken, dan bijwerken.sh (VPS 3, dan VPS 1).

HIER="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib.sh
. "$HIER/lib.sh"
moet_root
ROL="$(rol)"
cd "$OA_UITROL" || exit 1
[ -s .env ] || stop "Nog niet geïnstalleerd. Gebruik installeer.sh."

case "$ROL" in
  diensten)
    meld "Samen bewerken aanzetten op VPS 3"
    vul_env_aan .env SAMENWERKEN_SLEUTEL "$(geheim 32)"
    vul_env_aan .env SW_VERSLEUTELSLEUTEL "$(openssl rand -base64 32)"
    vul_env_aan .env SW_DB_WACHTWOORD "$(geheim 24)"
    profiel_aan .env samenwerken
    # Poort 4300 alleen voor VPS 1 (de filterregels staan in docker-filter.sh).
    install -m 755 "$HIER/docker-filter.sh" /usr/local/sbin/oa-docker-filter
    /usr/local/sbin/oa-docker-filter diensten && ok "Filter bijgewerkt: poort 4300 alleen voor VPS 1"
    SLEUTEL="$(grep -m1 '^SAMENWERKEN_SLEUTEL=' .env | cut -d= -f2)"
    cat <<EOF

  Draai nu op deze VPS:   sudo $OA_UITROL/server/bijwerken.sh

  En daarna op VPS 1 (toegang):

    sudo $OA_UITROL/server/samenwerken-aan.sh $SLEUTEL

  Die regel bevat een sleutel: wis hem na gebruik uit Kladblok.
EOF
    ;;
  toegang)
    SLEUTEL="${1:-}"
    [[ "$SLEUTEL" =~ ^[a-f0-9]{64}$ ]] || stop "Geef de sleutel die samenwerken-aan.sh op VPS 3 toonde."
    meld "Samen bewerken aanzetten op VPS 1"
    zet_env .env SAMENWERKEN_SLEUTEL "$SLEUTEL"
    ok "SAMENWERKEN_SLEUTEL gezet"
    echo
    echo "  Draai nu op deze VPS:   sudo $OA_UITROL/server/bijwerken.sh"
    echo "  Daarna: https://oa.$(grep -m1 '^DOMEIN=' .env | cut -d= -f2)/samenwerken/gezond hoort {\"ok\":true,…} te geven."
    ;;
  *)
    stop "Dit script is voor VPS 3 (diensten) en VPS 1 (toegang)."
    ;;
esac
