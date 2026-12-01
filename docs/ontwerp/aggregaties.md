# Office Assistent — mappen, dossiers en zaken (ontwerp)

*Prototype Digitaal GemeenGoed · 1 december 2026 · besluiten van Erik Hoekstra*

## Vraag

In de verkenner kan niet alleen een bestand geregistreerd zijn, maar ook een map: als gewone map, of als dossier of zaak. Selecteer je een map, dan haalt de assistent op wat er van die map in het platform staat. De panelen Metadateren en Classificeren moeten daarop werken. De eigenschappen van een map kunnen overerven naar wat erin zit, en dat zijn niet alleen bestanden: een dossier kan ook stukken bevatten die alleen in de objectopslag staan.

## Uitgangspunt: de map is niet het dossier

Erven omdat een bestand in een map staat, is de aanname die OpenDOP bestrijdt (Deel I, 2.5): dat een document hoort bij de plek waar het toevallig staat. Wie een stuk naar een andere map sleept, verandert dan stil de bewaartermijn. Een dossier staat bovendien zelden op één plek. Daarom volgen we OpenDOP Deel I, hoofdstuk 8: een collectie met een expliciete bevat-relatie.

## Besloten (1 december 2026)

1. **De aggregatie is een object in het platform**, zonder eigen inhoud: soort map, dossier of zaak (MDTO aggregatieniveau). Ze heeft metadata, een classificatie, een legal hold en een plek in het logboek. De map in de verkenner is alleen een plek waar ze te zien is.
2. **Een object hoort bij een aggregatie via een expliciete relatie** (`onderdeel_van`), met een gebeurtenis (`relatie.onderdeel-van`, `relatie.losgemaakt`). Staat een bestand in een geregistreerde map, dan stelt het paneel voor het erbij te voegen; de medewerker bevestigt. Wordt een stuk verplaatst, dan verandert er niets vanzelf.
3. **Erven via een verwijzing, niet als kopie.** Sluit de zaak of verandert de klasse, dan volgen de stukken erin.
4. **Bepalend:** de classificatie en de bewaartermijn (een stuk wijkt alleen af met een reden), een legal hold, en de minimale vertrouwelijkheid. **Voorstel:** informatiecategorie, taak, zaak en dossier, als het stuk ze nog niet heeft.
5. **Een zaak woont in het zaaksysteem** (ZGW Zaken-API). De OA wordt geen tweede zaaksysteem: een zaak-aggregatie heeft het zaaknummer en eventueel de URL van de zaak, zonder zaakgegevens op te halen.
6. **De identificatie van een map** staat in een verborgen bestand in de map: `.oa-map`. Dat werkt op elke schijf, ook op SMB en WebDAV zonder uitgebreide attributen, en het gaat mee als iemand de map kopieert. Het platform blijft de bron.

## In het platform (opendop-mini)

- **Standaardobjecttypen** `map`, `dossier` en `zaak` (gedeeld, versie 1; `x-oa-aggregatie` in het schema): naam, omschrijving, informatiecategorie, vertrouwelijkheid, taak en status (lopend of afgesloten). Een dossier heeft een kenmerk, een zaak een zaaknummer en eventueel de zaak-URL.
- Een aggregatie is altijd **zakelijk**; een versie toevoegen wordt geweigerd (`aggregatie-geen-inhoud`). Een persoonlijk stuk kan niet in een aggregatie. Een aggregatie kan in een andere zitten, maar niet in zichzelf.
- **De bewaartermijn gaat in bij afsluiten** (status `afgesloten`). Afsluiten kan pas als de aggregatie, of een aggregatie erboven, geclassificeerd is. De stukken erin krijgen dezelfde brondatum.
- **Classificatie erven:** een stuk zonder afwijking krijgt de classificatie en bewaartermijn van de dichtstbijzijnde aggregatie met een classificatie. Zelf classificeren kan alleen met `afwijkingReden` (gebeurtenis `classificatie.afgeweken`). Met `POST /objecten/:id/classificatie/volgen` volgt het stuk weer de aggregatie.
- **Vertrouwelijkheid:** een stuk is ten minste zo vertrouwelijk als de strengste aggregatie erboven, in de volgorde van de waardelijst. Bij erbij voegen of bij een strengere aggregatie wordt het stuk verhoogd, met een gebeurtenis. Lager zetten wordt geweigerd.
- **Legal hold** op een aggregatie geldt voor alles erin: niet vernietigen, niet onleesbaar maken, geen PII-sleutel vernietigen. In S3 krijgt alles erin de legal hold en de bewaartermijn (taak `opslagbescherming` doorloopt de hele aggregatie).
- **Vernietigen:** een stuk in een aggregatie gaat mee met de aggregatie; het staat niet los op een vernietigingslijst. Een aggregatie is pas kandidaat als alles erin mag: geen legal hold, en wie afwijkt is ook aan de beurt. Uitvoeren vernietigt het diepst eerst en dan de aggregatie zelf.
- **Lezen:** `GET /objecten/:id` geeft `aggregatie`, `onderdeelVan` (de keten, dichtstbijzijnde eerst), `afwijking`, `geerfd` (`classificatie`, `vertrouwelijkheid`, `voorstel`) en bij een aggregatie `aantalOnderdelen`. `GET /objecten/:id/onderdelen` geeft wat er direct in zit. Een stuk erbij voegen of losmaken gaat met `POST /objecten/:id/onderdeel-van`.
- Migratie 015: de kolommen `aggregatie`, `onderdeel_van` en `afwijking` in `objecten`.

## In het paneel en de verkenner

- **Een map selecteren** (of geen selectie: de open map) toont de map zelf bovenaan de lijst, met daaronder de bestanden erin.
- **Overzicht bij een map:** soort, naam, identificatie, status, klasse en bewaren (*geldt voor alles erin, tenzij een stuk afwijkt*), en de inhoud in drie groepen:
  - wat in de map staat en erbij hoort;
  - wat in de map staat en in het platform, maar er niet bij hoort (met *Erbij voegen*);
  - wat erbij hoort maar ergens anders staat.
- **Metadateren bij een map:** eerst de keuze *Map*, *Dossier* of *Zaak* (in plaats van zakelijk of persoonlijk), dan de velden van dat type. De naam wordt voorgesteld uit de mapnaam. Na vastleggen staat `.oa-map` in de map.
- **Classificeren bij een map:** het gewone formulier; de stukken volgen die klasse.
- **Bij een stuk in een aggregatie:**
  - Overzicht toont *Hoort bij dossier …*, met *Losmaken*.
  - Staat het bestand in een geregistreerde map waar het niet bij hoort, dan stelt het paneel voor het erbij te voegen.
  - Metadateren toont *Ten minste vertrouwelijk, zoals dossier …* en de voorstellen uit het dossier.
  - Classificeren toont *volgt de classificatie van dossier …*, met *Afwijken…* (reden verplicht) en, na afwijken, *Weer de classificatie daarvan volgen*.
- **Naar het platform (n)** bij een geregistreerde map heeft het vinkje *Ook bij dossier … voegen* (standaard aan).
- **In Nemo:** het embleem en de kolommen ook bij mappen; de balk zegt *deze map is een dossier in het platform*. Bij een vernietigde map haalt *Deze kopie verwijderen…* alleen `.oa-map` weg, nooit de map.

## Pictogrammen, emblemen en kolommen (1 december 2026)

Zoals in de demo.

- **Mappictogram:** een map die een zaak of dossier is, krijgt in Nemo het pictogram van de demo. Er is een pictogram voor de zaak, voor elke soort dossier (projectdossier, objectdossier, personeelsdossier, Woo-dossier) en een algemeen dossierpictogram. Een gewone map blijft een gele map met het embleem.
  - Nemo bewaart het pictogram per gebruiker op de eigen computer (gvfs-metadata `metadata::custom-icon`), ook voor netwerkschijven.
  - De assistent zet het als hij de kenmerken van de map bijwerkt.
- **Soort dossier:** dossier versie 2 heeft het verplichte veld *Soort dossier*. Dossiers van versie 1 houden het algemene pictogram.
- **Emblemen** (op het pictogram): het belangrijkste, zie hieronder bij de tekentjes.
- **Kolommen:**
  - **Status (OA):** de status als het object die heeft (in bewerking, definitief, lopend, afgesloten), anders zakelijk, persoonlijk of nog metadateren.
  - **Lock:** wat het object vastzet. Dat is *in gebruik door …* (een kantoorprogramma heeft het open: het vergrendelbestand van LibreOffice of Office ernaast), *vergrendeld* (de status), *legal hold* (ook van de aggregatie) en *bewaartermijn* (Object Lock).
  - **Classificatie:** kort, bijvoorbeeld *11.1.6 Verleend*.
  - **Bewaring:** de datum, *blijvend bewaren*, of de termijn met *nog niet ingegaan*.
  - **Kenmerk:** het zaaknummer of dossierkenmerk.
  - **Gewijzigd door (OA):** wie het laatst iets vastlegde in het platform.
- **Tekentjes achter de naam** (alleen Nemo; de Windows Verkenner kan het niet). In de lijstweergave staan in de naamkolom kleine tekentjes in de stijl en kleuren van de demo: vertrouwelijk, in gebruik, wijzigingsvoorstel, legal hold, onder bewaartermijn, vergrendeld, persoonlijk en nog metadateren, met een tooltip.
  - Nemo heeft daar geen koppelvlak voor. De uitbreiding draait in het Nemo-proces en voegt de tekentjes toe aan de naamkolom van de lijst (een GtkTreeView), zoals het paneel in het venster.
  - Bij het tekenen wordt niets gelezen; de kenmerken komen van het lezen per bestand.
  - Nemo laat de naam de kolom vullen, dus de tekentjes staan rechts in de naamkolom, niet direct achter de tekst.
  - In de pictogramweergave kan dit niet. Daar blijven de belangrijkste emblemen op het pictogram: in het platform, legal hold, vergrendeld, persoonlijk, in gebruik en vernietigd.
- Nemo toont alleen tekst in kolommen, dus zonder de gekleurde labels van de demo. *In gebruik* ziet Nemo pas bij vernieuwen (F5) of opnieuw openen van de map: Nemo meldt verborgen vergrendelbestanden niet.

## Afwegingen

- **Live erven** (gekozen) tegenover een kopie bij vastleggen. Live betekent dat een sluitende zaak meteen doorwerkt en dat er één bron is. Daar staat tegenover dat de classificatie van een stuk kan veranderen zonder handeling op dat stuk. Dat is verantwoord, omdat de wijziging aan de aggregatie zelf een gebeurtenis is.
- **Vertrouwelijkheid verhogen bij erbij voegen** (gekozen) in plaats van weigeren. Weigeren zou de medewerker eerst laten zoeken waarom. Verhogen is de veilige kant, en het staat in het logboek.
- **`.oa-map` zichtbaar op Windows.** Op een Windows-share ziet een medewerker het bestand (de verborgen-vlag kan via gvfs niet). Dat nemen we voor lief: het is klein en zegt wat het is.

## Stand (1 december 2026)

- Gebouwd: oa-contract 0.16.2, opendop-mini 0.22.0 (migratie 015), oa-kern 0.16.3, oa-paneel 0.24.4, oa-adapters 0.30.0 (verkenner 0.6.0), oa-integratielaag 0.17.2. Pictogrammen en kolommen: oa-contract 0.16.3, opendop-mini 0.22.1, oa-adapters 0.31.0 (verkenner 0.7.0), getest in Nemo.
- Getest:
  - het platform (4 nieuwe tests; 87 van 87 geslaagd);
  - in Nemo op een virtueel scherm: een map vastleggen als dossier; twee bestanden vastleggen en er meteen bij voegen (vertrouwelijkheid verhoogd); erven van de classificatie; afwijken met een reden; het embleem en de kolommen bij de map.
- Nog niet:
  - aggregatietypen in het metadatamodel per gemeente (beheerportaal); nu gelden de gedeelde standaardtypen;
  - de zaak ophalen uit de Zaken-API;
  - een aggregatie in een aggregatie vanuit de verkenner (submap erbij voegen; in het platform kan het al).
