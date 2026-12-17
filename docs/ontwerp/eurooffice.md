# Euro-Office naast Collabora (proef)

*oa-uitrol 0.65.0, oa-adapters 0.46.0 — 17 december 2026*

Euro-Office is de Document Server die Nextcloud sinds juni 2026 als *Nextcloud
Office* aanbiedt: een Europese afsplitsing van ONLYOFFICE, met dezelfde
editors en dezelfde plugin-API. Deze proef zet Euro-Office naast Collabora op
VPS 1, koppelt het aan Nextcloud (`cloud.<domein>`) en brengt de Office
Assistent erin als plugin, met samen bewerken.

## Waar het staat

| Wat | Adres | Toelichting |
|---|---|---|
| Collabora | `office.<domein>/` | ongewijzigd |
| Euro-Office | `office.<domein>/eurooffice/` | Caddy haalt `/eurooffice` eraf en zet het pad in `X-Forwarded-Host` (de *virtual path* van ONLYOFFICE); zo maakt de server zijn eigen adressen goed. Geen nieuw DNS-record nodig. |
| Nextcloud → Euro-Office | `http://eurooffice/` | intern, over het compose-netwerk (`DocumentServerInternalUrl`) |
| Euro-Office → Nextcloud | `https://cloud.<domein>` | het publieke adres (geen `StorageUrl`) |
| Plugin | `sdkjs-plugins/office-assistent/` in de container | `oa-adapters/eurooffice-plugin/pakket`, alleen-lezen gekoppeld uit de broncode; Caddy zet er `Cache-Control: no-cache` op |
| Paneel | `oa.<domein>/eurooffice-extensie/` | in een iframe van de plugin; `frame-ancestors` staat `office.` en `cloud.` toe |

Image: de door Nextcloud ondertekende build
`ghcr.io/nextcloud-releases/office-documentserver:v9.3.7` (instelbaar met
`EUROOFFICE_IMAGE` en `EUROOFFICE_VERSIE`; de communitybuilds staan op
`ghcr.io/euro-office/documentserver`).

## Koppeling met Nextcloud

`nextcloud/voor-start.sh` doet het bij elke start van Nextcloud, als
`EUROOFFICE_JWT` gezet is:

- app `eurooffice` (*Nextcloud Office connector*), of, als die niet te
  installeren is, de ONLYOFFICE-connector (`onlyoffice`, zelfde API en
  instellingen). De app `eurooffice` staat pas vanaf **Nextcloud 34** in de
  appwinkel; deze omgeving draait standaard 33.
- `DocumentServerUrl`, `DocumentServerInternalUrl`, `jwt_secret` (gedeeld met
  de server, 64 tekens), `jwt_header`.
- `NEXTCLOUD_OFFICE`: `beide` (standaard; kiezen via *Openen met*),
  `eurooffice` (Collabora-koppeling uit) of `collabora`.

## De plugin

Zelfde opzet als de Collabora-extensie: een kleine plugin met een brug, en het
paneel op het adres van de integratielaag. De brug voert alleen twee vaste
functies uit (`oaKit`, `oaRtc`) met `Asc.plugin.executeCommand`, met de
argumenten als JSON; geen vrije code uit het paneel. Details en
aandachtspunten: `oa-adapters/eurooffice-plugin/README.md`.

Samen bewerken werkt met dezelfde ankers als LibreOffice en Word (verborgen
bladwijzers `_oa_<id>`), zodat een document heen en weer kan tussen editors.

## Afwegingen

- **Pad in plaats van subdomein.** `office.<domein>` bestond al (Collabora);
  een eigen subdomein vraagt een DNS-record. Collabora gebruikt `/eurooffice`
  niet. Wil je later toch een eigen naam: een `eurooffice.{$DOMEIN}`-blok met
  alleen `reverse_proxy eurooffice:80`, en `DocumentServerUrl` aanpassen.
- **Geheugen.** Euro-Office vraagt minstens 4 GB. Met Collabora, Nextcloud en
  de rest is 8 GB op VPS 1 het minimum; anders Collabora uit.
- **Licentie.** Euro-Office is AGPL-3.0 (zoals ONLYOFFICE). ONLYOFFICE betwist
  de afsplitsing; dat raakt het gebruik van de AGPL-code niet, maar volg het.
  De meegeleverde plugin-SDK (`vendor/plugins.js`) is Apache-2.0.

## Aanzetten

    sudo /opt/oa-uitrol/server/eurooffice-aan.sh
    sudo /opt/oa-uitrol/server/bijwerken.sh
    curl -s https://office.<domein>/eurooffice/healthcheck    # true

## Niet getoetst

Niets hiervan is al in een echte Euro-Office geprobeerd: de Caddy-route (het
virtuele pad), de koppeling met Nextcloud 33 via de ONLYOFFICE-connector, de
plugin en de kit. De kit is getoetst tegen een nagebootste editor.
