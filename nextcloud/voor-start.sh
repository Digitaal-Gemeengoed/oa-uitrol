#!/bin/sh
# Nextcloud op VPS 1: bij elke start (hook "before-starting" van het image
# nextcloud, als www-data). Zet de Office Assistent aan met het adres van de
# assistent, en koppelt Collabora en/of Euro-Office als die op deze VPS draaien. Fouten hier
# houden Nextcloud niet tegen; ze staan in het logboek van de container.
set -u
occ() { php /var/www/html/occ "$@"; }

# Een nieuwe versie van de app (uit de broncode, zie vps1-toegang.yml): Nextcloud
# vraagt dan om "occ upgrade" en toont tot die tijd alleen een updatepagina.
if occ status --output=json 2>/dev/null | grep -q '"needsDbUpgrade":true'; then
  occ upgrade --no-interaction >/dev/null && echo "Nextcloud: bijgewerkt (nieuwe app-versie)" || echo "Nextcloud: occ upgrade lukte niet"
fi
occ app:enable officeassistent >/dev/null && echo "Office Assistent: aan" || echo "Office Assistent: aanzetten lukte niet"
[ -n "${OA_BASIS:-}" ] && occ config:app:set officeassistent basis --value="$OA_BASIS" >/dev/null

# Nederlands, en geen welkomstvenster (dat staat voor het paneel).
occ config:system:set default_language --value=nl >/dev/null
occ config:system:set default_locale --value=nl_NL >/dev/null
occ config:system:set default_phone_region --value=NL >/dev/null
occ config:system:set maintenance_window_start --type=integer --value=2 >/dev/null
occ app:disable firstrunwizard >/dev/null 2>&1 || true
occ background:cron >/dev/null

# Collabora op deze VPS (profiel "collabora"): documenten openen in Collabora.
if [ -n "${OA_COLLABORA_INTERN:-}" ]; then
  if ! occ app:list --output=json 2>/dev/null | grep -q '"richdocuments"'; then
    occ app:install richdocuments >/dev/null 2>&1 || echo "Collabora-koppeling (richdocuments) installeren lukte niet; probeer het later met occ app:install richdocuments"
  fi
  occ app:enable richdocuments >/dev/null 2>&1 || true
  occ config:app:set richdocuments wopi_url --value="$OA_COLLABORA_INTERN" >/dev/null 2>&1 || true
  occ config:app:set richdocuments public_wopi_url --value="${OA_COLLABORA_PUBLIEK:-}" >/dev/null 2>&1 || true
  occ richdocuments:activate-config >/dev/null 2>&1 || true
fi
# Euro-Office op deze VPS (profiel "eurooffice", proef): documenten openen in
# Euro-Office. Alleen als de gedeelde sleutel (JWT) gezet is (server/eurooffice-aan.sh).
# De koppeling is de app "eurooffice" (Nextcloud Office connector, in de appwinkel
# vanaf Nextcloud 34); lukt die niet, dan de ONLYOFFICE-connector (zelfde API,
# zelfde instellingen). Zie docs/ontwerp/eurooffice.md.
if [ -n "${OA_EUROOFFICE_JWT:-}" ]; then
  EO_APP=""
  for app in eurooffice onlyoffice; do
    if occ app:list --output=json 2>/dev/null | grep -q "\"$app\""; then EO_APP="$app"; break; fi
    if occ app:install "$app" >/dev/null 2>&1; then EO_APP="$app"; break; fi
  done
  if [ -z "$EO_APP" ]; then
    echo "Euro-Office: geen koppelingsapp te installeren (eurooffice of onlyoffice); probeer het later met occ app:install eurooffice"
  else
    occ app:enable "$EO_APP" >/dev/null 2>&1 || true
    occ config:app:set "$EO_APP" DocumentServerUrl --value="${OA_EUROOFFICE_PUBLIEK:-}" >/dev/null
    occ config:app:set "$EO_APP" DocumentServerInternalUrl --value="${OA_EUROOFFICE_INTERN:-}" >/dev/null
    occ config:app:set "$EO_APP" jwt_secret --value="$OA_EUROOFFICE_JWT" >/dev/null
    occ config:app:set "$EO_APP" jwt_header --value="Authorization" >/dev/null
    # De Document Server haalt bestanden op bij cloud.<domein> (het publieke adres): geen StorageUrl.
    echo "Euro-Office: gekoppeld via de app $EO_APP"
  fi
fi

# Welke editor opent documenten als beide er zijn: beide (kiezen via "Openen met"),
# alleen eurooffice of alleen collabora.
case "${OA_NEXTCLOUD_OFFICE:-beide}" in
  eurooffice) occ app:disable richdocuments >/dev/null 2>&1 || true ;;
  collabora)
    occ app:disable eurooffice >/dev/null 2>&1 || true
    occ app:disable onlyoffice >/dev/null 2>&1 || true
    ;;
esac
exit 0
