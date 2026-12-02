# Office Assistent — Woo-dossiers: behandeling, taken en termijnen (ontwerp)

*Prototype Digitaal GemeenGoed · 2 december 2026 · besluiten van Erik Hoekstra*

## Vraag

Een Woo-verzoek wordt behandeld in een dossier. In de verkenner van de assistent moet een dossier als **Woo-dossier** te herkennen zijn, met ruimte voor meer soorten dossier die een eigen behandeling krijgen. Het dossier kan leeg beginnen of van een map met stukken. Alle stukken moeten gemetadateerd en geanonimiseerd worden. Het anonimiseren is eerst een concept dat de behandelaar van het dossier bevestigt. Het werk loopt via **taken** in een workflow: toegewezen aan een medewerker (ook jezelf) of een groep, voor het hele dossier of voor één bestand. De coördinator besteedt het vergaren van informatie uit aan afdelingen. De **wettelijke termijnen** zijn strikt en moeten bewaakt worden: in het paneel (module *Workflow*) en in een nieuw onderdeel *Woo-verzoeken* van het beheerportaal. Later volgen koppeling met het zaaksysteem, metadateren en anonimiseren in batch (ook PDF), en zoeken naar stukken (zoals in de mockup van de XENA-demo). Een instelling bepaalt of de eigenaar van een stuk om toestemming wordt gevraagd voor het in het dossier komt.

## Besloten (2 december 2026)

1. **Drie fasen.** Eerst de *behandeling, taken en termijnen* (fase 1). Dan *metadateren en anonimiseren in batch* (fase 2). Dan *zoeken en toevoegen* (fase 3). Alle drie zijn gebouwd.
2. **Een behandeling hoort bij een dossier.** Een *procedure* (nu alleen `woo-verzoek`) hoort bij een dossier van de bijbehorende soort (`Woo-dossier`, al een waarde van *Soort dossier*). Per dossier loopt er één tegelijk. De soorten procedure staan in het contract (`PROCEDURES`), elk met de eigen stappen, taaksoorten en soort dossier. Een nieuwe soort, zoals een bezwaarschrift, is een nieuwe regel daar, niet een nieuw model.
3. **De termijn rekent het contract uit, voor iedereen gelijk** (`wooTermijn`). Het paneel, het platform en het portaal tonen hetzelfde.
   - De beslistermijn is vier weken, vanaf de dag na ontvangst (Woo art. 4.4 lid 1).
   - Verdagen kan éénmaal met twee weken, binnen de eerste vier weken, met een reden voor de verzoeker (lid 2).
   - De termijn staat stil zolang een derde-belanghebbende een zienswijze kan geven (lid 3, opschorten). Wie dat bijhoudt, legt het begin en het einde vast.
   - Valt de laatste dag in het weekend of op een feestdag, dan schuift die naar de eerstvolgende werkdag (Algemene termijnenwet). De feestdagen zijn die van die wet: Nieuwjaarsdag, tweede Paasdag, Hemelvaartsdag, tweede Pinksterdag, Koningsdag, 5 mei en de Kerstdagen. Goede Vrijdag hoort er niet bij.
   - De stand is *op tijd*, *let op* (een week of minder), *termijn verstreken*, *opgeschort* of *besloten*.
4. **Taken staan in het platform, niet in een eigen workflow-engine.** Een taak heeft een soort, staat op naam van een medewerker of een werkgroep en heeft een uiterste datum. Ze gaat over de behandeling (het hele dossier) of over één stuk. De soorten zijn: *informatie vergaren, metadateren, anonimiseren, anonimisering bevestigen, toestemming eigenaar, zienswijze* en *overig*. De statussen zijn: *open, bezig, afgerond, geweigerd* (met reden) en *vervallen* (bij afronden). Wie een taak heeft (of in de werkgroep zit) handelt haar af; wie haar gaf en de coördinator kunnen dat ook. Een BPMN-engine is voor dit doel te zwaar. De stappen zijn een vaste reeks die de coördinator zelf zet. De eerste vergaartaak zet een net ontvangen verzoek door naar *Informatie vergaren*.
5. **Werkgroepen zijn van de gemeente en worden beheerd in het portaal.** Een werkgroep is een afdeling of team: een naam en leden (de `sub` uit Keycloak). Werkgroepen zijn iets anders dan de *groepen* van het portaal, die gaan over rechten van beheeraccounts. Een werkgroep kan vervallen, maar wordt niet verwijderd, want oude taken verwijzen ernaar.
6. **Wie een taak kan krijgen.** In de assistent kies je uit de werkgroepen, jezelf en de medewerkers die de assistent al gebruikten. Het platform onthoudt die (naam en `sub`, per gemeente, één keer per uur bijgewerkt). In het portaal kies je de leden van een werkgroep uit Keycloak.
7. **Het logboek van de behandeling staat apart** van de gebeurtenissen van het dossier. Een taak toewijzen is geen nieuwe versie van het dossier. De keten van gebeurtenissen van een stuk blijft zo over het stuk gaan.
8. **Geen gegevens van de verzoeker in het platform.** De behandeling kent een kenmerk (het zaaknummer) en een onderwerp. Wie het verzoek deed, staat in het zaaksysteem. Daar komt later de koppeling (fase 2 of later), op het kenmerk.
9. **Rechten.** In het platform zijn de behandeling en de taken zichtbaar voor de hele gemeente, zoals zakelijke stukken. Wijzigen mag de coördinator, de behandelaar, wie de behandeling startte en informatiebeheer (rol beheerder). In het portaal geeft `woo.view` het overzicht, `woo.manage` het beheer van werkgroepen en de instelling, en het afronden.
10. **Toestemming van de eigenaar** is een instelling per gemeente (*standaard uit*): `wooToestemmingEigenaar`. Zie fase 3. Komt een stuk van een ander in een Woo-dossier, dan krijgt de maker een taak *Toestemming eigenaar*. Bij bezwaar beslist de behandelaar. Een bezwaar houdt het stuk niet tegen, want de Woo vraagt alle informatie over het onderwerp.

## Wat er gebeurt (fase 1)

| Handeling | Wie | Waar | Gevolg |
|---|---|---|---|
| Behandeling starten | elke medewerker | paneel → *Workflow*, op het Woo-dossier of een stuk erin | procedure met ontvangstdatum, kenmerk en onderwerp; de starter is coördinator; termijn loopt |
| Stap zetten | coördinator, behandelaar, beheerder | paneel → *Workflow* (klik op een stap) | stap gewijzigd; in het logboek |
| Verdagen | idem | paneel | +2 weken; alleen binnen de eerste vier weken en één keer; reden verplicht |
| Opschorten en hervatten | idem | paneel | termijn staat stil van … tot en met … |
| Besluit vastleggen | idem | paneel | stand *besloten* |
| Afronden | idem; ook `woo.manage` in het portaal | paneel of portaal | open taken vervallen; een nieuwe behandeling bij hetzelfde dossier kan weer |
| Taak toewijzen | elke medewerker | paneel → *Workflow* | aan medewerker of werkgroep, dossier of één stuk, uiterste datum (niet na de beslistermijn) |
| Taak afhandelen | toegewezene, lid van de werkgroep, gever, coördinator | paneel → *Workflow* → *Van jou verwacht* | *bezig*, *afgerond* (met uitkomst) of *geweigerd* (met reden) |
| Werkgroep beheren | `woo.manage` | portaal → *Woo-verzoeken* | naam, omschrijving, leden; vervallen |
| Bewaken | `woo.view` | portaal → *Woo-verzoeken* | tellers per stand, de lijst met de meest dringende bovenaan, per verzoek de taken en het logboek |

De module *Workflow* staat in de editors, in de verkenner en in de Nextcloud-app (ook als menu-item *Office Assistent → Workflow*). Bovenaan staat altijd *Van jou verwacht*: je open taken, ook die van je werkgroepen. Daaronder volgt de behandeling van het dossier waar het stuk in zit, of de taken bij dit ene stuk.

## Fase 2: metadateren en lakken in batch (gebouwd, 2 december 2026)

### Besloten

11. **Het stuk zelf blijft ongemoeid.** Wat openbaar wordt gemaakt, is de *geanonimiseerde weergave* van de beoordeelde versie. Die bestond al: een afgeleide html naast de versie, met een PDF/A ervan. Het origineel is archiefbescheid en verandert niet door een Woo-verzoek. Dat is het verschil met het anonimiseren in de editor, waar de geanonimiseerde versie de nieuwe versie van het stuk wordt (en het origineel alleen nog voor PPL 3 leesbaar is).
12. **Plaatshouders, nu met de grond per passage.** Een gelakte passage wordt `[PERSOON 1 · 5.1.2.e]`: dezelfde waarde krijgt in een stuk dezelfde plaatshouder, en de weigeringsgrond staat erbij, zoals in Woo-besluiten gebruikelijk. De plaatshouders zijn per stuk genummerd op volgorde. De oorspronkelijke waarden gaan nergens heen: alleen het paneel ziet ze zolang de beoordeling open staat. Bij de Woo hoeft er geen register met versleutelde waarden bij, want het origineel blijft bewaard.
13. **Voorstellen per soort, de behandelaar beslist.** Een naam, een adres, een telefoonnummer of een e-mailadres krijgt 5.1.2.e (persoonlijke levenssfeer). Een BSN, een documentnummer of een rijbewijsnummer krijgt 5.1.1.e (identificatienummers). Gezondheid, religie, etniciteit, biometrie en strafrechtelijke gegevens krijgen 5.1.1.d. Een plaats, een organisatie, een datum, een bedrag, een zaaknummer en een KvK- of btw-nummer worden standaard *niet* gelakt. Per passage kan de behandelaar de grond wijzigen of niet lakken, en hij kan zelf tekst toevoegen die overal in het stuk wordt gelakt. Die keuzes worden bewaard en gelden bij opnieuw lakken (een nieuwe versie) weer.
14. **Beoordeling per stuk:** *openbaar*, *deels openbaar* (gelakte passages), *niet openbaar* (het hele stuk, met de gronden) of *reeds openbaar* (met de vindplaats). Een stuk met een nieuwere versie dan de beoordeelde is *verouderd* en moet opnieuw.
15. **Vier ogen.** Een concept bevestigt een ander dan wie het maakte. Dat kan de coördinator, de behandelaar, een beheerder of wie een taak *Anonimisering bevestigen* heeft. Een concept maken kunnen de coördinator, de behandelaar, een beheerder en wie in de behandeling een open taak heeft. Is alles bevestigd, dan worden de taken om te bevestigen vanzelf afgerond.
16. **PDF.** Een PDF wordt gelezen via zijn html-weergave: de tekst die pdf.js eruit haalde toen het stuk werd vastgelegd. De gelakte versie is een nieuwe PDF/A uit de gelakte html, dus de gelakte tekst zit er echt niet meer in, ook niet onder een zwart vlak. De opmaak van de oorspronkelijke PDF gaat daarbij verloren. Lakken in de PDF zelf (zwarte vlakken op de pagina, de tekstlaag eronder verwijderd) is een latere stap.
17. **De inventarislijst** volgt uit het dossier en de beoordelingen: nummer, titel, datum, beoordeling, gronden en toelichting, op datum. Hij is te bekijken (html, af te drukken), te downloaden als CSV (puntkomma, voor Excel) en *in het dossier vast te leggen* als stuk. In dat laatste geval wordt de lijst zelf beoordeeld als *openbaar*, want hij gaat mee met het besluit. Onderaan staan de toegepaste gronden met hun omschrijving uit de wet.

### Wat er gebeurt

In de module *Workflow*, bij een Woo-verzoek, staat het blok **Stukken**. Daarin staan alle zakelijke stukken in het dossier, ook die in mappen daarin, met de stand van elk stuk.

- **Metadata aanvullen (n):** de verplichte velden die bij stukken leeg zijn, één keer invullen. Het veld komt bij elk stuk waar het leeg is; wat al is ingevuld, blijft.
- **Alles lakken (n):** voor elk stuk zonder (actuele) beoordeling leest de assistent de html, herkent de persoonsgegevens, lakt ze met de voorgestelde grond en legt de gelakte weergave en een concept vast. Een fout bij één stuk stopt de rest niet.
- **Per stuk:**
  - de herkende passages met *lakken* en *grond*;
  - *iets lakken wat de assistent miste*;
  - de beoordeling en een toelichting;
  - het *voorbeeld* van de gelakte versie, of na bevestigen de opgeslagen gelakte versie;
  - *Bevestigen*, alleen voor een ander dan wie beoordeelde.
- **Bevestigen (n):** alle concepten van anderen in één keer.
- **Inventarislijst:** bekijken, als CSV, of in het dossier vastleggen.

In het beheerportaal toont *Woo-verzoeken* per verzoek de stukken met hun beoordeling, de gronden en wie beoordeelde of bevestigde.

### Platform

- Migratie 017: tabel `woo_stukken` (per behandeling en stuk) met de beoordeling, passages, keuzes, toevoegingen, gronden, wie beoordeelde en wie bevestigde.
- Routes:
  - `GET /procedures/:id/stukken`;
  - `PUT /procedures/:id/stukken/:object` (concept);
  - `POST …/bevestigen`;
  - `GET /procedures/:id/inventaris?formaat=csv|html`.
- De diensten accepteren per treffer een eigen label (de plaatshouder met de grond).

## Fase 3: zoeken en opnemen (gebouwd, 2 december 2026)

Zoals de zoekpagina in de XENA-demo: zoeken om te bewerken of voor een Woo-verzoek, met een vaste zoektaal, filters en voorstellen, en het opnemen van stukken in het Woo-dossier.

### Besloten

18. **Een Woo-dossier bevat verwijzingen naar een vaste versie, geen kopieën.** Een stuk dat elders staat (in zijn eigen dossier of zaak) blijft daar: het Woo-dossier verwijst naar de versie die het had bij opnemen. Dat sluit aan bij de demo, en bij de archiefregel dat een stuk bij zijn eigen dossier of zaak hoort (met de classificatie daarvan). Komt er later een nieuwere versie, dan blijft de vastgezette versie de beoordeelde; de lijst meldt *nieuwere versie*.
19. **Vastgezet zolang het verzoek loopt.** Een stuk in een lopend Woo-verzoek (in het dossier, of via een verwijzing) wordt niet vernietigd of onleesbaar gemaakt. Het staat ook niet op een vernietigingslijst. Het platform toetst dat bij elke vernietiging. Een legal hold per versie in de objectopslag is een latere stap.
20. **Waar gezocht wordt.**
    - **Het register**, altijd. Daarin wordt gezocht op naam, kenmerken en identificatie, en via de zoekindex (OpenSearch) ook op de inhoud. Staat de index uit, dan zoekt het register op naam en kenmerken; dat staat er dan ook bij. Een versleuteld stuk staat met zijn inhoud niet in de index en wordt gevonden op naam of kenmerken. De zoekindex draait op VPS 2, naast het platform (ze bevat leesbare tekst en hoort in dezelfde vertrouwenszone als de opslag). `bijwerken.sh` zet haar aan; de worker vult en houdt haar vanzelf bij (migratie 019).
    - **De eigen schijven**, op naam. In de verkenner (Nemo, Windows) zijn dat de eigen map en de gekoppelde schijven (gvfs, SMB, WebDAV; op Windows de stations). Het zoeken is begrensd in tijd en aantal, omdat een netwerkschijf groot en traag kan zijn. In Nextcloud zijn het de bestanden van de medewerker, via WebDAV SEARCH (de zoekfunctie van Nextcloud), alleen wat hij mag zien.
    - **Een centrale zoekindex van de gemeente**: Apache OpenSearch of Apache Solr, ingericht met `OA_ZOEKBRONNEN` (in de integratielaag), met een veldtoewijzing per bron.
21. **De index is nooit de bron van waarheid (OA-ADR-007), ook niet de centrale.**
    - Een treffer met een identificatie van het register wordt daar bevestigd, met de rechten van de medewerker; wat het register niet bevestigt, valt weg.
    - Een treffer zonder identificatie toont de assistent alleen als de gemeente dat per bron aanzet (`ookZonderIdentificatie`), voor een index met alleen openbare stukken of een die zelf op rechten filtert.
    - Fragmenten worden ontsmet: alleen `<mark>` blijft over.
    - Een bron die niet antwoordt, houdt de rest niet tegen.
22. **De zoektaal** is die van de demo: woorden (allemaal), `"een zin"`, `-uitsluiten`, en velden `naam:`, `door:`, `soort:` (formaat) en `dossier:`. Bij een zoekindex gaan alleen de woorden naar de index; velden en uitsluitingen past het register toe.
23. **Persoonlijk valt erbuiten.** Om te bewerken vind je je eigen persoonlijke stukken (op wat het register ervan weet), nooit die van een ander. Voor een Woo-verzoek vind je alleen zakelijke stukken, zoals de demo zegt: een werkdocument hoort daarom niet op de persoonlijke schijf.
24. **Toestemming van de eigenaar** (instelling, standaard uit).
    - Neemt iemand een stuk van een ander op, dan krijgt de maker een taak *Toestemming* en wacht het stuk.
    - Alleen de eigenaar zelf geeft akkoord of maakt bezwaar. Bij akkoord is het stuk opgenomen.
    - Bij bezwaar beslist de coördinator of de behandelaar. Neemt die het stuk toch op, dan moet dat met een reden, en die komt in het logboek. Een bezwaar houdt het stuk niet tegen: de Woo vraagt alle informatie over het onderwerp.
25. **De zoekslag** legt vast hoe er is gezocht: de zoekvraag, de filters, waar gezocht is, het aantal resultaten en hoeveel er werd toegevoegd. Zo is later te verantwoorden dat de zoektocht volledig was. De zoekslagen staan in het logboek, in het portaal en onderaan de inventarislijst. Een voorgestelde zoekterm die al in een zoekslag zat, krijgt een vinkje.

### Wat er gebeurt

De module **Zoeken** staat in de editors, in de verkenner en in Nextcloud.

- **Om te bewerken:** het zoekveld (met de zoektaal), de bronnen, de resultaten uit het register, van de schijven en uit de centrale index, verfijnen met aantallen per waarde, en sorteren op relevantie, laatst gewijzigd of naam.
- **Voor een Woo-verzoek:**
  - bovenaan *Van jou verwacht*: verzoeken om toestemming, met Akkoord of Bezwaar;
  - het Woo-dossier met de beslistermijn en de resterende dagen;
  - voorstellen uit het onderwerp (*Zoektermen bij dit dossier*);
  - per resultaat:
    - *Toevoegen aan dossier*, of de stand (in het dossier, opgenomen met de vastgezette versie, wacht op de eigenaar, bezwaar);
    - bij bezwaar *Toch opnemen* met een reden;
    - *Uit dossier halen*;
  - *Alle resultaten toevoegen*;
  - *Zoekslag vastleggen*;
  - het tabblad **Inventaris**: de stukken (in het dossier of via een verwijzing, met versie), wat bij de eigenaar ligt, en de zoekslagen.

Een bestand op een schijf dat nog niet in het platform staat, leg je eerst vast (*Toon in map*, dan Metadateren). Daarna voeg je het toe.

### Platform en integratielaag

- **Migratie 018:** `woo_verwijzingen` (de vastgezette versie, de status, de eigenaar en zijn taak) en `woo_zoekslagen`.
- **Routes van het platform:**
  - `POST /procedures/:id/verwijzingen`;
  - `POST …/verwijzingen/:object/intrekken` en `…/opnemen` (met een reden);
  - `GET` en `POST /procedures/:id/zoekslagen`.
- **`GET /zoeken`** kent nu het doel (bewerken of woo), de behandeling, filters (formaat, classificatie, bescherming, vertrouwelijkheid, informatiecategorie) en sorteren. Per treffer staan erbij: de map, het dossier of de zaak, laatst gewijzigd en door wie, de bescherming (legal hold, onder bewaartermijn, vastgezet voor Woo, versleuteld) en de stand bij de behandeling. Het antwoord heeft facetten.
- **De integratielaag:**
  - `GET /api/lees/zoeken/centraal` (OpenSearch en Solr, `OA_ZOEKBRONNEN`);
  - doorgeven van de nieuwe routes.
- **Brug van de verkenner:** `GET /zoek?woord=…&niet=…`.
- **Nextcloud-app:** zoeken via WebDAV SEARCH.

## Stand (2 december 2026)

**Fase 1** (behandeling, taken en termijnen) is gebouwd en getest. Versies: oa-contract 0.17.0, opendop-mini 0.23.0 (migratie 016), oa-kern 0.17.0, oa-paneel 0.26.0, oa-adapters 0.36.0 (Nextcloud-app 0.1.1), oa-integratielaag 0.19.0 en oa-beheer 0.23.0 (migratie 011).

**Fase 2** (metadata en lakken in batch, gronden per passage, vier ogen, inventarislijst) is gebouwd en getest. Versies: oa-contract 0.18.0, oa-services 0.8.0, opendop-mini 0.24.0 (migratie 017), oa-kern 0.18.0, oa-paneel 0.27.0, oa-adapters 0.37.0, oa-integratielaag 0.20.0 en oa-beheer 0.24.0. Aantallen tests: platform 98, portaal 75, contract 38, kern 29, diensten 27.

In de browser is de hele weg doorlopen via de Nextcloud-app, met een dossier van acht stukken waaronder een PDF:
- metadata van zeven stukken in één keer aangevuld;
- alles gelakt als concept;
- een brief nagekeken: drie passages niet gelakt, één grond gewijzigd, e-mail en telefoon toegevoegd;
- het voorbeeld bekeken;
- geen knop Bevestigen voor de eigen concepten (vier ogen);
- bevestigd door een ander;
- de inventarislijst bekeken en in het dossier vastgelegd.

Lokaal stond er voor de herkenning een eenvoudige vervanger van OpenAnonymiser in; op de servers draait het echte model.

**Fase 3** (zoeken en opnemen) is gebouwd en getest. Versies: oa-contract 0.19.0, opendop-mini 0.25.0 (migratie 018), oa-kern 0.19.0, oa-paneel 0.28.0, oa-adapters 0.38.0 (verkenner, Nextcloud-app 0.1.2), oa-integratielaag 0.21.0 en oa-beheer 0.25.0. Aantallen tests: platform 104, contract 41, integratielaag 12, de brug van de verkenner 3 nieuw.

In de browser is de hele weg doorlopen via de Nextcloud-app:
- zoeken om te bewerken en voor een Woo-verzoek, in het register en in Nextcloud;
- een voorgestelde zoekterm, verfijnen, en een stuk van elders opnemen (versie vastgezet, het stuk blijft in zijn projectdossier);
- de zoekslag vastleggen en de inventaris bekijken;
- toestemming: akkoord gegeven bij *Van jou verwacht*; een ander maakte bezwaar en het stuk is toch opgenomen, met een reden;
- de centrale index, met een nagebootste OpenSearch: een treffer uit het register herkend als al opgenomen, het fragment ontsmet.

Niet getest: het zoeken op de schijven in een echte Nemo of Windows Verkenner (wel de brug met unittests), en een echte OpenSearch of Solr van een gemeente.

Open:
- koppeling met het zaaksysteem (de verzoeker, het besluit terug), op het kenmerk;
- legal hold per versie in de objectopslag (S3 Object Lock) voor vastgezette versies;
- zoeken in de inhoud op de schijven (nu op naam), en meer bronnen (SharePoint, Teams);
- meldingen bij een naderende termijn (mail of melding in Nextcloud);
- lakken in de PDF zelf, met behoud van de opmaak;
- openbaarmaken: de bevestigde gelakte versies en de inventarislijst als pakket voor het besluit en voor de publicatie (bijvoorbeeld op open.overheid.nl).
