#!/usr/bin/env bash
# Euro-Office (proef) aanzetten op VPS 1: de Document Server naast Collabora,
# op office.<domein>/eurooffice/, gekoppeld aan Nextcloud op cloud.<domein>,
# met de Office Assistent als plugin. Zie docs/ontwerp/eurooffice.md.
#
#   sudo /opt/oa-uitrol/server/eurooffice-aan.sh
#   sudo /opt/oa-uitrol/server/bijwerken.sh
#
# Welke editor opent documenten in Nextcloud: NEXTCLOUD_OFFICE in .env, met
# beide (standaard: kiezen via "Openen met"), eurooffice of collabora.
# Uitzetten: "eurooffice" uit COMPOSE_PROFILES en EUROOFFICE_JWT leegmaken,
# dan bijwerken.sh en in Nextcloud de app eurooffice (of onlyoffice) uitzetten.

HIER="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib.sh
. "$HIER/lib.sh"
moet_root
[ "$(rol)" = toegang ] || stop "Dit script is voor VPS 1 (toegang)."
cd "$OA_UITROL" || exit 1
[ -s .env ] || stop "Nog niet geïnstalleerd. Gebruik installeer.sh."
grep -q '^NEXTCLOUD=aan' .env || waarschuw "Nextcloud staat uit (NEXTCLOUD=aan in .env). Euro-Office werkt alleen met Nextcloud; de rest gaat wel door."

meld "Euro-Office aanzetten op VPS 1"
# Euro-Office vraagt minstens 4 GB naast Collabora, Nextcloud en de rest.
if [ "$(geheugen_mb)" -lt 7600 ]; then
  waarschuw "Deze VPS heeft $(geheugen_mb) MB geheugen. Met Collabora, Nextcloud en Euro-Office samen is 8 GB het minimum; zet zo nodig Collabora uit (profiel collabora)."
fi
# De gedeelde sleutel van Nextcloud en de Document Server: minstens 32 tekens.
vul_env_aan .env EUROOFFICE_JWT "$(geheim 32)"
vul_env_aan .env EUROOFFICE_VERSIE "v9.3.7"
vul_env_aan .env NEXTCLOUD_OFFICE "beide"
profiel_aan .env eurooffice
ok "Profiel eurooffice aan"

DOMEIN="$(grep -m1 '^DOMEIN=' .env | cut -d= -f2)"
NC="$(grep -m1 '^NEXTCLOUD_VERSIE=' .env | cut -d= -f2)"
case "${NC%%-*}" in
  ''|*[!0-9]*) ;;
  *) [ "${NC%%-*}" -lt 34 ] && waarschuw "Nextcloud $NC: de koppeling Euro-Office (app eurooffice) staat pas vanaf Nextcloud 34 in de appwinkel. Tot dan gebruikt de start de ONLYOFFICE-connector (zelfde werking). Bijwerken gaat per hoofdversie: NEXTCLOUD_VERSIE=34-apache, bijwerken.sh, dan pas 35." ;;
esac
cat <<EOF

  Draai nu:   sudo $OA_UITROL/server/bijwerken.sh

  De eerste start van Euro-Office duurt een paar minuten (lettertypen).
  Controleren:
    curl -s https://office.$DOMEIN/eurooffice/healthcheck      (hoort "true" te geven)
  In Nextcloud (https://cloud.$DOMEIN) een .docx openen: met NEXTCLOUD_OFFICE=beide
  via "Openen met" → Euro-Office. Daarin: Plugins → Office Assistent.
EOF
