# Office Assistent — documenteigenschappen en de titel (ontwerp)

*Prototype Digitaal GemeenGoed · 20 november 2026 · besluiten van Erik Hoekstra*

## Uitgangspunten (besloten)

1. Elk document heeft een titel (WCAG 2.2, succescriterium 2.4.2). De titel staat in de documenteigenschap *Titel*. Een regel met het opmaakprofiel *Titel* in de tekst is niet verplicht, maar er is er hooguit één.
2. Kop 1 mag vaker voorkomen: een document met meerdere hoofdstukken heeft meerdere koppen 1. De regel "meer dan één kop 1" is vervallen.
3. Staan er meer regels met het opmaakprofiel *Titel* in het document, dan ruimt de medewerker dat eerst op met de toegankelijkheidstoets. Pas daarna vult de assistent de documenteigenschap en de metadata met de titel.
4. Documenteigenschappen en metadata vullen elkaar aan, in beide richtingen. De documenteigenschappen bevatten zo veel mogelijk van de metadatavelden, omdat ze bij publicatie in het kader van de Woo de vindbaarheid bepalen.
5. Voor publicatie worden ook de documenteigenschappen geanonimiseerd. De naam van de auteur wordt de naam van de organisatie.
6. Gegevens over de medewerker (volledige naam, afdeling, rubricering) komen via Keycloak uit de identiteitsvoorziening van de gemeente (IAM, Entra ID of vergelijkbaar).

## Het opmaakprofiel Titel in de html

De adapters zetten een regel met het opmaakprofiel *Titel* om naar `<h1 data-oa-stijl="titel">`. Het attribuut is vastgelegd in het contract (`TITEL_ATTRIBUUT`, `TITEL_WAARDE`). Bij het herstellen gaat het attribuut mee terug: een herstel aan de titelregel laat het opmaakprofiel *Titel* staan, en "Maak hier kop 1 van" haalt het weg.

## Toegankelijkheidstoets

| Situatie | Bevinding | Herstel |
|---|---|---|
| Eén regel *Titel*, eigenschap *Titel* leeg of anders | Fout, 2.4.2 | Eigenschap *Titel* = de tekst van die regel |
| Geen regel *Titel*, eigenschap *Titel* leeg | Fout, 2.4.2 | Vraag om de titel; die gaat in de eigenschap |
| Meer dan één regel *Titel* | Waarschuwing per extra regel, 2.4.2 | "Maak hier kop 1 van"; de eigenschap wacht tot er één over is |
| Werkomgeving kan geen eigenschappen schrijven | Melding | Handmatig via Bestand → Eigenschappen |

De bevinding over de eigenschap heeft de bron `bestand`. Een bevinding van de toegankelijkheidsdienst over de titel van het bestand vervangt de assistent door deze bevinding.

## Van eigenschappen naar metadata (voorstellen)

Bij het openen van het paneel leest de assistent de documenteigenschappen en stelt waarden voor, alleen voor velden die nog leeg zijn:

- **titel**: de enige regel *Titel*; anders de eigenschap *Titel*; anders de eerste kop 1 (of de titel van de eerste dia). Bij meer regels *Titel* geen voorstel, met een aanwijzing onder het veld.
- **auteur**: de naam van de ingelogde medewerker; anders de eigenschap *Auteur*.
- **trefwoorden** en **omschrijving**: de gelijknamige eigenschappen (voor de omschrijving anders het *Onderwerp*).
- **taal**: de eigenschap *Taal* ("nl-NL" wordt "nl"; bij RGBZ "dut"), als het model die taal kent.
- **alle andere velden** (besloten 15 december 2026): een eigen eigenschap met het label of de naam van het veld, ongeacht hoofdletters, leestekens en wat tussen haakjes staat ("Informatiecategorie (Woo)" = "informatiecategorie"). Zo komen ook waarden terug die de assistent eerder in het bestand zette, of die een ander systeem meegaf. Bij een keuzeveld alleen een waarde uit de lijst; bij een datum alleen een datum. De informatiecategorie en de status ook uit de standaardeigenschappen *Categorie* en *Status*. De eigenschappen van de assistent zelf (*Identificatie*, *Organisatie*, *Versie*, *Metadatamodel*, `oa-afdruk`) tellen niet mee.

Het platform leidt: de assistent stelt voor, de medewerker beslist.

## Van metadata naar eigenschappen (na vastleggen)

Na het vastleggen schrijft de assistent de metadata in de documenteigenschappen, niet bij een persoonlijk stuk. Welk veld waarheen gaat, volgt uit de rol in het metadatamodel:

| Rol | Standaardeigenschap |
|---|---|
| titel | Titel |
| omschrijving | Opmerkingen (Word, Excel, PowerPoint) / Beschrijving (LibreOffice) |
| trefwoorden | Trefwoorden |
| auteur | Auteur |
| taal | Taal (twee letters) |
| status | Status |
| informatiecategorie | Categorie |

Alle andere velden gaan als eigen eigenschap mee, onder hun label (bijvoorbeeld *Vertrouwelijkheid*, *Zaak*). Eigenschappen die met `oa-` beginnen zijn van de assistent zelf en tellen niet mee.

## Pdf (besloten 15 december 2026)

Een pdf krijgt dezelfde gegevens als een kantoorbestand, als incrementele update: alles komt achter het bestand, de bestaande bytes blijven gelijk.

| Wat | Waar in de pdf |
|---|---|
| titel, omschrijving (onderwerp), auteur, trefwoorden | het Info-woordenboek (*Title*, *Subject*, *Author*, *Keywords*) én de XMP-metadata (dc:title, dc:description, dc:creator, pdf:Keywords), zodat ze overeenkomen (PDF/A) |
| taal | /Lang in de catalogus (en dc:language) |
| status, categorie en alle andere velden | eigen velden in het Info-woordenboek, onder hun label (*Eigenschappen > Aangepast* in Acrobat) |
| de afdruk | /OaAfdruk in het Info-woordenboek |

Teksten staan als UTF-16BE (met BOM): elke lezer kan dat. Versleutelde pdf's krijgen niets in het bestand; de afdruk staat dan naast het bestand (attribuut of metadata van de samenwerkomgeving). Dezelfde regels in de verkenner (`oa_verkenner/pdf.py`) en in Nextcloud (`samenwerk/pdfbestand.ts`), met dezelfde testbestanden.

## Digitale handtekeningen (besloten 15 december 2026)

Voordat de assistent iets in een bestand schrijft, kijkt hij of het digitaal is ondertekend. Zo ja, dan vraagt hij de medewerker één keer wat er moet gebeuren (de keuze blijft bewaard per bestand):

- **Word, Excel, PowerPoint en OpenDocument.** De handtekening dekt ook de eigenschappen: na het schrijven is ze niet meer geldig. Keuzes: *Handtekening verwijderen en toevoegen* of *Niets in het bestand zetten*. Verwijderen haalt `_xmlsignatures/` (met de relatie en de inhoudstypen) of `META-INF/documentsignatures.xml` (met de regel in het manifest) weg.
- **Pdf.** De gegevens komen achter de ondertekende versie. Getoetst met pyHanko: Info-velden, XMP en de afdruk gelden als de lichtste soort wijziging (*LTA updates*); de handtekening blijft intact en geldig, ook bij een certificering die geen wijzigingen toestaat. De taal (/Lang) wijzigt de catalogus; pyHanko keurt dat af, dus bij een ondertekende pdf zet de assistent de taal niet. Keuzes: *Toevoegen, handtekening laten staan*, *Handtekening verwijderen* of *Niets in het bestand zetten*. Adobe Acrobat kan een toevoeging na ondertekening wel als wijziging melden; dat staat in de vraag. Verwijderen gebeurt ook incrementeel: de handtekeningvelden verliezen hun waarde en zichtbare stempel, de catalogus verliest /Perms en het formulier /SigFlags. De ondertekende versie staat nog in het bestand (zo werkt een incrementele pdf), maar geen lezer toont nog een handtekening.
- **Niets in het bestand zetten**: de afdruk staat dan alleen naast het bestand (uitgebreid attribuut, of metadata van de samenwerkomgeving) en de metadata alleen in het platform.

Na het verwijderen meldt de assistent dat de medewerker het document opnieuw kan ondertekenen (waarmerken), zodra die functie er is.

## Anonimiseren

Bij het bevestigen van een anonimisering in het document vervangt de assistent ook in de documenteigenschappen elke gevonden waarde door de plaatshouder (de langste waarden eerst). De eigenschap *Auteur* wordt de naam van de organisatie ("Gemeente Haarlem"), zodat de geanonimiseerde versie geen naam van een medewerker meer bevat.

## Per werkomgeving

| Werkomgeving | Lezen | Schrijven | Bijzonderheden |
|---|---|---|---|
| Word | ja | ja | Office.js kent geen *Taal* en *Status*: die gaan als eigen eigenschap mee. |
| Excel | ja (ExcelApi 1.7) | ja | Als Word. |
| PowerPoint | ja (PowerPointApi 1.7) | ja | Als Word. |
| LibreOffice | ja | ja | *Categorie* en *Status* bestaan niet als standaardeigenschap: eigen eigenschap. *Taal* als Locale. |
| Collabora (WOPI) | nee | nee | De assistent valt zichtbaar terug: de bevinding vraagt om handmatig invullen. |
| Demo-tekstverwerker | ja | ja | Knop *Titel* in de werkbalk. |
| Verkenner en Nextcloud | ja | ja | Kantoorbestanden en pdf, in het bestand zelf; eerst de vraag bij een digitale handtekening. |

## Open punten

- **Publicatie via DiWoo.** De koppeling moet nog worden uitgewerkt. Het voorstel aan het platform is: metadata in de documenteigenschappen, PDF/A-2 als formaat en een koppeling met het publicatiedepot van de gemeente op basis van S3.
- **PDF/A-2.** Bij omzetten naar PDF/A moeten de documenteigenschappen in de XMP-metadata terechtkomen (dc:title, dc:creator, dc:language). Voor pdf's die de assistent bijwerkt gebeurt dat nu (Info en XMP gelijk); bij het omzetten zelf vraagt het nog een controle per werkomgeving.
- **Waarmerken.** Een document opnieuw ondertekenen na het verwijderen van een handtekening (of na vastleggen) bestaat nog niet.
- **Handtekeningen in de editors.** Word en LibreOffice melden zelf dat een handtekening vervalt als je een ondertekend document wijzigt; de assistent vraagt daar niets extra.
- **Gebruikersgegevens uit Keycloak.** Afdeling en rubricering zijn nog niet aangesloten. Ze vragen een mapper in Keycloak per identiteitsvoorziening.
