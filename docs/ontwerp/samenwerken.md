# De Office Assistent in samenwerkomgevingen: Nextcloud, SharePoint en Teams

Status: **Nextcloud gebouwd en lokaal getest** (Nextcloud 33.0.11; app 0.1.0, oa-adapters 0.35.0, oa-integratielaag 0.18.0). SharePoint en Teams volgen. 1 december 2026.

## Vraag

De assistent in samenwerkomgevingen als SharePoint, Teams en de Nextcloud-tegenhangers. Zoals in de verkenner: op basis van de bestandslijst en de panelen. En: moet de assistent ook geschikt worden voor de bestandsclient van Nextcloud?

## Besloten (1 december 2026)

1. **Nextcloud eerst**, want dat is hier te draaien en te toetsen. Daarna SharePoint en Teams (SPFx), die zonder Microsoft 365-tenant alleen gebouwd en niet getest kunnen worden.
2. **De afdruk op twee plekken:**
   - in de metadata van de omgeving (Nextcloud: file metadata; SharePoint straks: een kolom);
   - bij kantoorbestanden ook in het bestand zelf.

   Vastleggen maakt zo één nieuwe versie, en een stuk blijft herkenbaar als het gemaild of gedownload wordt.
3. **Teams krijgt een eigen tabblad.** Een opdracht van SPFx in de bibliotheek verschijnt niet betrouwbaar in het tabblad Bestanden van Teams.

## De bestandsclient van Nextcloud

Een aparte bouw is niet nodig:

- **De verkenner werkt al in de gesynchroniseerde map.** Het zijn lokale bestanden. De afdruk in het bestand gaat mee naar de server; een afdruk ernaast (xattr of NTFS-stroom, bij platte tekst) niet.
- **Op Windows met *Virtual Files*** gebruikt de client de Cloud Files API. Een bestand kan dan een *placeholder* zijn. De verkenner leest zo'n bestand niet voor een lijst of map (dat zou alles downloaden), alleen als het het enige gekozen bestand is (verkenner 0.8.2).
- **Een eigen Cloud Files-client** (fase 2 van de Windows-verkenner) kan niet over dezelfde map heen liggen als die van Nextcloud.
- **Het menu in de clients:** de *Client Integration API* (Nextcloud Hub 26 Winter: Desktop 33, Android 3.36, iOS 7.3). De app zet *Office Assistent* in het menu van elk bestand en elke map. Het antwoord is een link naar het bestand in Bestanden, met de zijbalk open.

## Opbouw

```
Nextcloud (Bestanden)
├─ app officeassistent (dun: PHP + 70 kB JavaScript)
│   ├─ tabblad "Assistent" in de zijbalk ──iframe──► https://oa.<domein>/verkenner#brug=bericht&ouder=<Nextcloud>
│   ├─ menu Office Assistent (Assistent openen, Metadateren, Classificeren; ook voor meer bestanden)
│   ├─ tekentjes in de lijst (uit de metadata, zonder netwerk)
│   └─ bron: WebDAV (lezen, schrijven met If-Match, PROPFIND) + eigen eindpunt voor metadata
└─ metadata per bestand: oa-afdruk, oa-kenmerken
                                         ▲ postMessage (alleen eigen iframe, alleen dat adres)
de pagina van de assistent (dezelfde als in Nemo en het Windows-venster)
└─ src/samenwerk: tekst als html, eigenschappen en afdruk in OOXML/ODF, pdf.js, werkkopie
```

- **Eén pagina voor alle verkenners.** De iframe toont `/verkenner`, met Overzicht, Objecten, Metadateren en Classificeren. De pagina krijgt een andere brug: in plaats van Python op de eigen computer (`brug.py`) een *bron* in de omgeving. Dezelfde vragen (`/status`, `/bestand/:id/afdruk` …) beantwoordt de pagina nu zelf (`src/samenwerk/brug.ts`). Ze vraagt de omgeving alleen om lezen, schrijven, metadata, de inhoud van een map, de map erboven, verwijderen, tonen en openen.
- **De bestandslogica staat in de pagina, niet in de app.** De regels van `bestanden.py` zijn overgezet naar TypeScript (`src/samenwerk/bestanden.ts`):
  - tekst als html (docx, odt, ods, odp, txt; pdf met pdf.js);
  - standaard- en eigen eigenschappen in OOXML en ODF;
  - de afdruk als documenteigenschap `oa-afdruk`.

  Kruislings getoetst: een afdruk die TypeScript schrijft, leest Python, en omgekeerd; LibreOffice opent de bestanden. Een verbetering komt bij de volgende `bijwerken.sh` overal tegelijk; de app in Nextcloud hoeft zelden bij. SharePoint krijgt dezelfde laag, met Microsoft Graph als bron.
- **Werkkopie:** alle wijzigingen van één handeling (afdruk, eigenschappen) gaan in één keer terug, 1,5 s na de laatste. Drie wijzigingen geven één versie. Schrijven gaat met `If-Match`: is het bestand intussen gewijzigd (door iemand anders of in Collabora), dan overschrijft de assistent het niet.
- **Herkennen:** de lijst leest alleen metadata. Kies je één bestand dat nog geen metadata heeft, dan leest de assistent de afdruk in het bestand (een gemailde of geüploade kopie) en vult de metadata aan.
- **Mappen:** een map, dossier of zaak krijgt de afdruk in de metadata van de map. Daarnaast schrijft de app `.oa-map` in de map, zoals de verkenner, zodat het via de desktopclient ook op de eigen computer klopt.

## Beveiliging

- **De iframe:**
  - De pagina beantwoordt alleen berichten van het venster erboven, van het adres dat bij het openen is opgegeven (`#ouder=`).
  - De app beantwoordt alleen berichten uit haar eigen iframe, van het ingestelde adres van de assistent.
  - Nextcloud staat de iframe toe (`frame-src` via de app).
  - De assistent staat alleen de adressen in `OA_SAMENWERK` toe als `frame-ancestors`, gelezen tijdens het draaien (`proxy.ts`); alle andere pagina's blijven `frame-ancestors 'self'`.
- **Inloggen in een iframe:**
  - Op hetzelfde domein (cloud.haarlem.nl en oa.haarlem.nl) werkt het cookie.
  - Op een ander domein stuurt de browser het niet mee, en Keycloak laat zich niet in een iframe zetten. Dan toont de pagina een knop *Inloggen*. Die opent een eigen venster op het adres van de assistent; na het inloggen vraagt dat venster een sessiesleutel (zoals het aanmeldvenster van Word) en geeft die alleen aan een pagina op hetzelfde adres. De pagina stuurt de sleutel mee als `Authorization`.
  - Getoetst met Nextcloud op `localhost` en de assistent op `127.0.0.1`.
- **Metadata zetten:**
  - Niet via WebDAV PROPPATCH. Nextcloud 33 zet het schrijfrecht van zo'n sleutel na de eerste wijziging terug op "niet wijzigen": `saveMetadata` neemt de waarde over in de bekende sleutels, zonder het recht.
  - Daarom een eigen eindpunt (`PUT /ocs/v2.php/apps/officeassistent/api/v1/metadata/{fileId}`): alleen `oa-afdruk` en `oa-kenmerken`, alleen geldige json, alleen voor wie het bestand mag wijzigen.
  - Lezen gaat wel via WebDAV, en zo ook de lijst (`nc:metadata-oa-…`, geregistreerd in een init-script vóór Bestanden de lijst ophaalt).

## Een Nextcloud om te proberen (VPS 1)

Voor de proefomgeving draait Nextcloud op VPS 1, op `cloud.<domein>` (profiel `nextcloud` in `vps1-toegang.yml`):

- Doordat het hetzelfde domein is als `oa.<domein>`, werkt het inloggen in het tabblad met het cookie, zonder inlogvenster.
- De app komt rechtstreeks uit de broncode.
- Documenten openen in de Collabora die er al draait.
- Het staat aan als VPS 1 minstens 4 GB geheugen heeft.

Voor echte documenten van een gemeente hoort Nextcloud op een eigen server, of koppelt de assistent aan de Nextcloud die de gemeente al heeft (`OA_SAMENWERK`). Het inloggen in Nextcloud zelf is nog apart; inloggen via Keycloak (app user_oidc) is een volgende stap.

## Grenzen (Nextcloud)

- **Geen extra kolommen.** Bestanden kent geen kolommen van apps in de gewone weergave. Wat in Nemo de kolommen Status en Lock zeggen, staat hier in de tekentjes en in de tooltip.
- **Verwijderen** (een vernietigde kopie) gaat naar de prullenbak van Nextcloud, niet meteen weg.
- **Een pdf of platte tekst** krijgt de afdruk alleen in de metadata. De pdf-schrijver uit de verkenner (incrementele update) is nog niet overgezet.
- **Niet beproefd:**
  - met Keycloak (lokaal is getest met testgebruikers; het inlogvenster is nagebootst met een "niet ingelogd" in de browser);
  - met de echte desktop- en mobiele clients (alleen het antwoord van het eindpunt is getoetst);
  - met gedeelde mappen tussen gebruikers.

## SharePoint en Teams (volgt)

- **Een SPFx-oplossing:**
  - een ListView Command Set *Office Assistent* in documentbibliotheken (vanaf SPFx 1.23 met groepen);
  - een paneel met dezelfde iframe;
  - een web part voor een tabblad of persoonlijke app in Teams.
- **De bron:** Microsoft Graph voor lezen en schrijven, en voor de metadata een kolom in de bibliotheek.
- **Inloggen:** via het inlogvenster, zoals hierboven. `frame-ancestors`: `https://*.sharepoint.com` en de domeinen van Teams, in `OA_SAMENWERK`.
- **Niet te toetsen zonder tenant;** dat moet bij een gemeente gebeuren.
