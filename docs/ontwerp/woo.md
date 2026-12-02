# Office Assistent — Woo-dossiers: behandeling, taken en termijnen (ontwerp)

*Prototype Digitaal GemeenGoed · 2 december 2026 · besluiten van Erik Hoekstra*

## Vraag

Een Woo-verzoek wordt behandeld in een dossier. In de verkenner van de assistent moet een dossier als **Woo-dossier** te herkennen zijn, met ruimte voor meer soorten dossier die een eigen behandeling krijgen. Het dossier kan leeg beginnen of van een map met stukken. Alle stukken moeten gemetadateerd en geanonimiseerd worden. Het anonimiseren is eerst een concept dat de behandelaar van het dossier bevestigt. Het werk loopt via **taken** in een workflow: toegewezen aan een medewerker (ook jezelf) of een groep, voor het hele dossier of voor één bestand. De coördinator besteedt het vergaren van informatie uit aan afdelingen. De **wettelijke termijnen** zijn strikt en moeten bewaakt worden: in het paneel (module *Workflow*) en in een nieuw onderdeel *Woo-verzoeken* van het beheerportaal. Later volgen koppeling met het zaaksysteem, metadateren en anonimiseren in batch (ook PDF), en zoeken naar stukken (zoals in de mockup van de XENA-demo). Een instelling bepaalt of de eigenaar van een stuk om toestemming wordt gevraagd voor het in het dossier komt.

## Besloten (2 december 2026)

1. **Drie fasen.** Eerst de *behandeling, taken en termijnen* (fase 1, gebouwd). Dan *metadateren en anonimiseren in batch* (fase 2). Dan *zoeken en toevoegen* (fase 3).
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
10. **Toestemming van de eigenaar** is een instelling per gemeente (*standaard uit*): `wooToestemmingEigenaar`. Ze gaat werken in fase 3. Komt een stuk van een ander in een Woo-dossier, dan krijgt de maker een taak *Toestemming eigenaar*. Bij bezwaar beslist de behandelaar. Een bezwaar houdt het stuk niet tegen, want de Woo vraagt alle informatie over het onderwerp.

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

## Fase 2: metadateren en anonimiseren in batch

- **Batch over het dossier.** In de verkenner, op een Woo-dossier: *alle stukken metadateren* (de ontbrekende verplichte velden, met voorstellen) en *alle stukken anonimiseren*. Per stuk ontstaat een concept met plaatshouders, zoals nu. Het werk loopt als taken (*metadateren*, *anonimiseren*) die je over medewerkers kunt verdelen.
- **PDF.** Een PDF wordt gelezen met pdf.js. Het concept toont de passages op de pagina. Openbaarmaking gebeurt als PDF/A met zwarte vlakken en de grond erin. De tekstlaag eronder wordt echt verwijderd, niet alleen bedekt.
- **Per passage de weigeringsgrond.** Een gelakte passage krijgt een Woo-grond (art. 5.1 lid 1 en 2, 5.2), bijvoorbeeld *5.1.2.e persoonlijke levenssfeer*. De grond staat in het register van de anonimisering naast de soort persoonsgegeven. Voorstellen komen uit de soort: een naam of BSN geeft 5.1.2.e.
- **Bevestigen.** Het concept wordt pas definitief na een taak *anonimisering bevestigen* voor de behandelaar (of de coördinator). Wie anonimiseerde, mag niet zelf bevestigen.
- **Inventarislijst.** Uit het dossier volgt de lijst die bij het besluit hoort. Per stuk: nummer, titel, datum, beoordeling (*openbaar*, *deels openbaar*, *niet openbaar*, *reeds openbaar*) en de toegepaste gronden. Uitvoer als PDF/A en als CSV, en als bijlage in het dossier vastgelegd.

## Fase 3: zoeken en toevoegen

- **Zoeken in de verkenner** volgens de mockup in de XENA-demo: één zoekveld en filters op bron, soort, periode en classificatie, met de treffers als lijst (module *Objecten*). Vanuit de treffers voeg je stukken toe aan het Woo-dossier.
- **Bronnen.** Eerst de zoekindex van het platform (die gebruikt al OpenSearch) en de eigen schijven van de verkenner (WebDAV, lokaal). Later Nextcloud en andere systemen.
- **Centrale zoekindex van de gemeente.** Het zoeken gaat via één koppelvlak in de integratielaag (`zoek(vraag, filters) → treffers`) met adapters per bron. Een gemeente met een centrale index, zoals **Apache OpenSearch** of **Apache Solr**, sluit die aan als adapter: de index levert treffers met een verwijzing naar de bron. De assistent toont en voegt toe. De rechten blijven die van de bron: de assistent haalt een stuk op als de medewerker zelf.
- **Toestemming van de eigenaar** (de instelling hierboven): bij toevoegen van een stuk van een ander, de taak *Toestemming eigenaar*.

## Stand (2 december 2026)

Fase 1 is gebouwd en getest: oa-contract 0.17.0, opendop-mini 0.23.0 (migratie 016), oa-kern 0.17.0, oa-paneel 0.26.0, oa-adapters 0.36.0 (Nextcloud-app 0.1.1), oa-integratielaag 0.19.0 en oa-beheer 0.23.0 (migratie 011). Het platform heeft 92 tests, het portaal 75 en het contract 35. De hele weg is in de browser doorlopen via de Nextcloud-app: behandeling starten op een stuk in een Woo-dossier, een taak aan een werkgroep, die oppakken, en verdagen. De beslistermijn kwam daarbij goed uit: ontvangen 2 december 2026, verdaagd, uiterlijk 13 januari 2027.

Open:
- koppeling met het zaaksysteem (de verzoeker, het besluit terug), op het kenmerk;
- meldingen bij een naderende termijn (mail of melding in Nextcloud);
- fase 2 en 3.
