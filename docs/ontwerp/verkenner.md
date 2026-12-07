# Office Assistent — de assistent in de verkenner (ontwerp)

*Prototype Digitaal GemeenGoed · 1 december 2026 · besluiten van Erik Hoekstra*

## Vraag

De panelen van de Office Assistent werken nu in een editor (Word, LibreOffice, Collabora), op het open document. De vraag is om de assistent ook in de verkenner te gebruiken, eerst in Nemo (Linux), later als webapp naast de Windows Verkenner.

## Besloten (1 december 2026)

- **Bestanden:** lokale bestanden, en stukken in het platform van de Office Assistent via een eigen **WebDAV-ingang** van dat platform (niet via de documentendienst van het netwerk: die heeft geen classificatie of bewaartermijn en is niet voor gemeentelijke stukken).
- **Eerste functies:** eigenschappen en classificatie, en bestanden naar het platform brengen.
- **Vormen in Nemo:** een assistentvenster naast Nemo, een tabblad in *Eigenschappen*, kenmerken in de bestandslijst (pictogrammen en kolommen) en een balk boven de bestandslijst.

## Wat Nemo biedt

Nemo (6.x) heeft een Python-uitbreiding (`nemo-python`). Een eigen zijbalk zoals in LibreOffice kent Nemo niet. Bruikbaar zijn:

| Plek in Nemo | Voorziening in nemo-python | Wat de assistent er doet |
|---|---|---|
| Rechtermuismenu | `MenuProvider` | *Office Assistent* → Eigenschappen, Classificeren, Naar het platform; opent het assistentvenster voor de selectie |
| Tabblad in *Eigenschappen* | `PropertyPageProvider` | Een samenvatting (GTK) van de kenmerken, met knoppen naar het assistentvenster |
| Pictogrammen en kolommen | `InfoProvider`, `ColumnProvider` | Embleem *in het platform*, *vergrendeld*, *geanonimiseerd*; kolommen Status, Classificatie, Bewaren tot |
| Balk boven de lijst | `LocationWidgetProvider` | Per map: hoeveel stukken al in het platform staan, en een knop naar de assistent |

Het paneel staat sinds 1 december 2026 in het Nemo-venster zelf (zie *Het paneel in Nemo*); het eigen assistentvenster (GTK met WebKitGTK, zoals de webweergave in de zijbalk van LibreOffice) blijft als terugval, met hetzelfde React-paneel als in de editors. Dat model (een venster met het paneel en een lokale brug naar de bestanden) is later ook de vorm voor Windows, als webapp of klein programma naast de Verkenner.

## Opbouw (fase A: Nemo, lokale bestanden)

```
Nemo ──(nemo-python: menu, tabblad, emblemen, kolommen, balk)──┐
                                                               ▼
                                   oa-verkenner (eigen proces, één per gebruiker)
                                   ├─ assistentvenster (GTK + WebKitGTK, het paneel)
                                   ├─ brug in het venster (berichtenkanaal van WebKit, sleutel per start)
                                   └─ sessie bij de integratielaag (aanmelden zoals LibreOffice)
                                                               │
                                                               ▼
                                   integratielaag ──► platform (objecten, classificatie)
```

- **Werkomgeving `verkenner`** (oa-adapters): een adapter voor één bestand. Inhoud: de tekst uit het bestand (docx, odt, pdf, txt; de brug haalt de tekst eruit). Eigenschappen: bij docx en odt in het bestand zelf (zoals in de editor), anders alleen in het platform. Bestand opleveren: de bytes. Geen tekst vervangen, geen anonimiseren in het document.
- **Herkennen:** wat al in het platform staat, herkent de assistent aan de identificatie in het bestand (de afdruk in docx en odt, zoals nu) of, bij andere bestanden, aan het uitgebreide attribuut `user.oa.afdruk`. De kenmerken voor Nemo staan in `user.oa.kenmerken` (of, zonder attributen, in een cache in de thuismap).
- **Meerdere bestanden:** de selectie staat als lijst in een eigen module, **Objecten** (in de editors staat op die plek Onderdelen); bovenaan alleen het gekozen stuk met *Toon in de verkenner* en *Openen*. Een stuk kiezen in de lijst opent het Overzicht ervan. Per bestand het gewone paneel, en *Naar het platform (n)* voor de nieuwe bestanden in de selectie, met één objecttype voor allemaal; wat dan nog ontbreekt vul je per stuk aan.
- **Emblemen en kolommen** komen uit de kenmerken bij het bestand (identificatie, status, classificatie, bewaren tot), die het assistentvenster bijwerkt na elke handeling en op de achtergrond. Nemo leest ze zonder netwerk, dus Nemo blijft snel, ook zonder sessie.
- **Installeren:** een zip van de server met `installeer.sh` (per gebruiker, zonder root) voor de Nemo-uitbreiding en het programma; ontbrekende pakketten (`nemo-python`, `python3-gi`, `gir1.2-webkit2-4.1`, `poppler-utils`) biedt het script aan via `apt-get`.

## Het paneel in Nemo (besloten 1 december 2026)

Nemo kent geen eigen zijpaneel voor uitbreidingen. De uitbreiding draait in het Nemo-proces en zet de bestandsweergave (de `GtkPaned` met `NemoWindowPane`) samen met het paneel in een nieuwe verstelbare verdeling, rechts van de bestanden, zoals in de demo. Daarin draait dezelfde webweergave en brug als in het eigen venster (`oa_verkenner/web.py`).

- **Selectie volgen:** Nemo meldt een andere selectie niet aan uitbreidingen. Het paneel volgt haar zelf: in de lijstweergave via de selectie van de `GtkTreeView` (model `NemoListModel`, kolom 0 is het bestand), in de pictogram- en compacte weergave via het signaal `selection-changed` van `NemoIconViewContainer` met de namen uit de toegankelijkheidslaag. Geen selectie: de documenten in de map. Blijft het gekozen bestand in de selectie, dan blijft het paneel staan.
- **Bediening:** de knop *Paneel* in de balk en Ctrl+Alt+A; open of dicht en de breedte worden onthouden (`~/.config/oa-verkenner/nemo.json`). Het menu *Office Assistent* opent het paneel op Metadateren of Classificeren.
- **Na een wijziging** laat de uitbreiding Nemo de emblemen en kolommen meteen opnieuw lezen en telt de balk opnieuw.
- **Afweging:** dit leunt op de opbouw van het Nemo-venster (Nemo 6), die geen vast koppelvlak is. Lukt het plaatsen niet, of staat `"paneelInNemo": false` in de instellingen, dan opent het eigen venster. Een paneel kost per Nemo-venster het geheugen van een webweergave; het wordt pas geladen als het open gaat.

## Gewone WebDAV-schijven en de afdruk in het bestand (besloten 1 december 2026)

Een stuk moet geregistreerd kunnen worden waar het ook staat, ook op een gekoppelde WebDAV-schijf (Nextcloud, SharePoint en dergelijke). Daarom staat de identificatie (de afdruk) in het bestand zelf, niet alleen ernaast:

- **docx, xlsx, pptx, odt, ods, odp:** documenteigenschap `oa-afdruk`, zoals de editors haar schrijven.
- **pdf:** `/OaAfdruk` in het Info-woordenboek, als incrementele update: alleen toevoegen, de bestaande bytes blijven gelijk. Een digitale handtekening blijft geldig (getoetst met pyHanko: intact en geldig, de toevoeging geldt als toegestane metadata-update). Ook pdf's met kruisverwijzings- en objectstromen en gelineariseerde pdf's; niet versleutelde pdf's.
- **txt, md, csv:** geen plek in het bestand; het uitgebreide attribuut `user.oa.afdruk`, of op een schijf zonder attributen niets (herkennen op hash is een latere stap).

Of de inhoud sinds de laatste versie is gewijzigd, bepaalt de assistent op de tekst (de html-weergave), niet op de bytes; de afdruk verandert de tekst niet.

Nemo geeft een gekoppelde schijf (`davs://`, ook `smb://`, `sftp://`) via gvfs een pad onder `/run/user/…/gvfs/`; dat gebruikt de verkenner. Op zo'n schijf (en op andere netwerkkoppelingen) opent Nemo voor kolommen en emblemen geen bestanden: ze komen uit een lijst op de eigen computer (`~/.cache/oa-verkenner/kenmerken.json`), die geldt zolang grootte en tijd van het bestand gelijk zijn. Het paneel leest de afdruk (bij een pdf alleen het eind van het bestand) en vult die lijst. Schrijven gaat via een **werkkopie** op de eigen computer (`~/.cache/oa-verkenner/werkkopie/`): de assistent haalt het bestand één keer op, alle wijzigingen van één handeling (afdruk en documenteigenschappen) gaan in de werkkopie, en kort na de laatste wijziging gaat het in één upload terug. Elke upload is bij een documentendienst een versie; zonder werkkopie werden het er tientallen per keer vastleggen, en gvfs weigert een tweede schrijfactie terwijl het de vorige nog verstuurt ("Operation not supported").

gvfs meldt een geweigerde upload niet aan het programma (schrijven en sluiten lukken; de server houdt het oude bestand). De assistent controleert daarom na de upload of het bestand er staat (grootte en tijd, bij twijfel de inhoud). Lukt het niet, dan blijft de werkkopie bewaard, ook na herstarten (`index.json`), meldt het paneel de reden met de knop *Opnieuw opslaan*, en probeert de assistent het opnieuw bij de volgende wijziging, bij het starten en bij het afsluiten. Is het bestand intussen door iemand anders gewijzigd, dan overschrijft de assistent dat niet.

In Nemo draait de koppeling met de bestanden in een eigen hulpproces (`oa_verkenner/hulp.py`): Nemo geeft Python-threads in een uitbreiding maar af en toe de beurt, en een trage netwerkschijf mag Nemo niet ophouden.

## Nautilus en Dolphin (besloten 7 december 2026)

Nemo is de verkenner van Cinnamon (Linux Mint). GNOME en Ubuntu hebben Nautilus (Bestanden), KDE Plasma heeft Dolphin. De brug, het lezen en schrijven van bestanden en het assistentvenster (`oa-verkenner`) hangen niet aan Nemo; alleen de uitbreiding zelf. Wat de uitbreidingen tonen (kolommen, emblemen, menu, eigenschappen) staat in `oa_verkenner/weergave.py`, gedeeld door Nemo en Nautilus.

| | Nemo | Nautilus (43 en later) | Dolphin |
|---|---|---|---|
| Menu Office Assistent | ja | ja (nautilus-python 4) | ja (servicemenu, `~/.local/share/kio/servicemenus/`, uitvoerbaar) |
| Kolommen | ja | ja | nee: Dolphin kent geen eigen kolommen |
| Emblemen | ja (+ tekentjes achter de naam) | ja | later: vraagt een C++-plugin (KOverlayIconPlugin) per distributie |
| Eigenschappen | tabblad | blok *Office Assistent* (alleen tekst) | nee |
| Balk boven de lijst, paneel in het venster | ja | nee: geen toegang tot het venster sinds GTK 4 | nee: geen API voor een eigen paneel |
| Paneel | in Nemo, volgt de selectie | eigen venster, via het menu | eigen venster, via het menu |

*Toon in de verkenner* kiest de verkenner van het bureaublad (`XDG_CURRENT_DESKTOP`; `OA_VERKENNER` gaat voor) en opent die met het bestand geselecteerd. `installeer.sh` installeert voor elke verkenner die er staat; `OA_VERKENNERS="nautilus dolphin"` beperkt dat. Dolphin toont de acties van een servicemenu op alfabet, niet in de volgorde van het bestand.

## Fase B: de WebDAV-ingang van het platform

Het platform kent objecten met versies, metadata en classificatie, maar geen namen en mappen. Een WebDAV-ingang maakt daar een bestandssysteem van, per gemeente en per persoon:

```
davs://dav.<domein>/
  Mijn stukken/                       wat jij hebt vastgelegd
  Recent/                             gewijzigd in de afgelopen 30 dagen, waar je bij mag
  Per objecttype/<objecttype>/
  Per zaak/<zaaknummer>/              als het stuk aan een zaak is gekoppeld
  Nieuw/                              hierheen kopiëren = naar het platform brengen
```

- **Namen:** `<titel> (<eerste 8 tekens van de identificatie>).<extensie>`, zodat twee stukken met dezelfde titel uit elkaar blijven.
- **Lezen:** de nieuwste versie die je mag lezen, ontsleuteld door het platform. Met een te laag niveau (PPL) de geanonimiseerde versie, of het stuk is niet zichtbaar.
- **Vergrendeld:** alleen lezen (PUT geeft 403); een wijziging gaat via een wijzigingsvoorstel in het paneel.
- **Inloggen:** WebDAV-programma's (Nemo via gvfs, Windows, macOS) kennen alleen gebruikersnaam en wachtwoord. Daarom app-wachtwoorden, per apparaat aan te maken en in te trekken, alleen gehasht bewaard.
- **Plaats:** een eigen kleine dienst (`oa-dav`) naast de integratielaag. Next.js kan WebDAV-methoden als PROPFIND en LOCK niet afhandelen.

## Besloten voor de WebDAV-ingang (1 december 2026)

1. **Een versie ontstaat alleen via de assistent.** Opslaan via WebDAV gaat naar een werkkopie in `oa-dav` (per persoon en stuk); een versie in het platform ontstaat pas met *Vastleggen* in het paneel. Een versie in het platform is vastgelegd en onveranderlijk (Archiefregeling: integriteit, metadata); tussentijds opslaan door een editor is dat niet. De werkkopie is zichtbaar in de verkenner (kenmerk *niet vastgelegd*) en in het paneel, zodat niemand denkt dat iets is vastgelegd terwijl het alleen is opgeslagen. Afgewogen: bij sluiten automatisch vastleggen (de sessiecache uit XENA Deel I, hoofdstuk 17) en elke opslag een versie.
2. **App-wachtwoorden, 90 dagen geldig.** Per apparaat aan te maken na inloggen met de tweede factor, in te trekken, alleen voor WebDAV, alleen gehasht bewaard. Een app-wachtwoord omzeilt de authenticator; de korte geldigheid en het intrekken per apparaat beperken dat.
3. **Mappen:** *Mijn stukken*, *Recent*, *Per objecttype* en *Per zaak*, plus *Nieuw* om stukken naar het platform te brengen.

## Volgorde

1. Fase A: oa-verkenner met het assistentvenster en het rechtermuismenu, de werkomgeving `verkenner` in het paneel, eigenschappen, classificatie en naar het platform voor lokale bestanden. Daarna het tabblad in *Eigenschappen*, de emblemen en kolommen, en de balk.
2. Fase B: `oa-dav`, eerst lezen (bladeren, openen, kenmerken), dan schrijven naar de werkkopie, vastleggen via het paneel, `Nieuw/` en de app-wachtwoorden.
3. Fase C: de webapp-vorm voor Windows.

## Stand (1 december 2026)

Fase A is gebouwd (oa-adapters 0.25.0, oa-integratielaag 0.17.0, uitrol 0.40.0). Lokaal getest, op een virtueel scherm tegen een lokaal platform: in Nemo de balk, de vier kolommen en de emblemen; het assistentvenster met Overzicht, Metadateren, Classificeren en Hulp; meerdere bestanden in één keer naar het platform, met de afdruk in het bestand (docx) of in het attribuut (pdf), waarna Nemo de nieuwe stand toont. Daarna (verkenner 0.2.0, oa-adapters 0.26.0, uitrol 0.41.0) het paneel in Nemo zelf, getest in de lijst- en pictogramweergave, met het rechtermuismenu, Ctrl+Alt+A, de knop *Paneel* en vastleggen vanuit het paneel. Daarna (verkenner 0.3.0, oa-adapters 0.27.0, uitrol 0.42.0) gewone WebDAV-schijven en de afdruk in de pdf, getest met een WebDAV-server (wsgidav) gekoppeld via gvfs zoals in Linux Mint: een stuk van een collega herkend en uit het platform getoond, twee nieuwe stukken vastgelegd met de afdruk in het bestand op de server. Daarna (verkenner 0.4.0, oa-adapters 0.28.0, uitrol 0.43.0) de werkkopie, getest met een WebDAV-server die uploads telt en kan weigeren zoals de documentendienst (405): één upload per bestand per handeling, een geweigerde upload gemeld en later alsnog gelukt. Daarna (verkenner 0.5.0, oa-adapters 0.29.0, uitrol 0.44.0) vernietigde stukken (embleem, *Deze kopie verwijderen…*; zie `vernietigen.md`) en een proef op SMB-shares (Samba via gvfs): herkenning als netwerkschijf, afdruk en eigenschappen op de server, verwijderen, en een geweigerde schrijfactie gemeld met de wijziging veilig in de werkkopie. Op SMB via gvfs bestaan geen xattrs; de kenmerken komen dan uit de cache en de afdruk. Daarna (verkenner 0.6.0, oa-adapters 0.30.0, uitrol 0.45.0) mappen als map, dossier of zaak, met `.oa-map` in de map; zie `aggregaties.md`. Nog niet beproefd: het tabblad in *Eigenschappen* met de muis, en Nemo op een echte Linux Mint-werkplek met inloggen via Keycloak in het paneel. Fase B en C zijn niet begonnen.

Daarna (verkenner 0.10.0, oa-adapters 0.39.0, uitrol 0.56.0, 7 december 2026) Nautilus en Dolphin, getest op Ubuntu 24.04 op een virtueel scherm. **Nautilus 46** (nautilus-python 4.0): kolommen en emblemen in de lijstweergave, het menu met submenu, *Office Assistent voor deze map* op de achtergrond, *Metadateren* opent het assistentvenster met het bestand, en het blok *Office Assistent* in Eigenschappen. **Dolphin 23.08** (KF5): het servicemenu met submenu; *Metadateren* opent het assistentvenster op Metadateren. Nemo daarna opnieuw bekeken: ongewijzigd. Nog niet beproefd: Dolphin onder Plasma 6 (KF6), en Nautilus 47 of later (Fedora 43 had een tijd nautilus-python 4.0 bij Nautilus 49 met API 4.1).
