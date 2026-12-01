# Office Assistent — bewaren, vernietigen en overbrengen (ontwerp)

*Prototype Digitaal GemeenGoed · 1 december 2026 · besluiten van Erik Hoekstra*

## Vraag

Een bestand of één versie ervan moet echt kunnen verdwijnen: het object uit de S3-opslag, de metadata en de details in het logboek, behalve de identificatie en een merkteken dat het stuk is vernietigd. Aanleidingen zijn het *recht om te worden vergeten* (AVG art. 17), het einde van de bewaartermijn en de *overbrenging naar een archiefdienst*. Zolang er een bewaartermijn loopt of een legal hold geldt, moet de opslag weigeren. Kopieën van het stuk op andere plekken moeten herkenbaar zijn. Werkt dit ook op SMB-schijven?

## Besloten (1 december 2026)

1. **Twee regimes.** Een *persoonlijk* stuk vernietigt de maker zelf, het hele stuk of één versie. Een *zakelijk* stuk is archiefbescheid: het gaat alleen weg via een **vernietigingslijst** van informatiebeheer, na de bewaartermijn, en wordt door een ander goedgekeurd (vier ogen). Een versie van een zakelijk stuk vernietig je niet: een fout herstel je met een nieuwe versie.
2. **Het logboek blijft, de inhoud niet.** Rijen worden niet uit het logboek gehaald, want de keten van gebeurtenissen moet aantoonbaar blijven. De vertrouwelijke velden (`metadata`, `doorgegeven`, `reden`, `toelichting`, `attributen`) worden versleuteld met de sleutel van het object. Bij vernietiging gaat die sleutel weg (*crypto-shredding*) en worden de velden **afgeschermd**. Dan zijn ook back-ups en replica's onleesbaar.
3. **De verklaring blijft.** Van een vernietigd of overgebracht stuk blijven de identificatie, het objecttype, de classificatie (resultaat, klasse, waardering), het merkteken `vernietigd` met datum en wijze, en de lijst waarop het stond. Een uitgevoerde lijst is de verklaring van vernietiging of overbrenging (Archiefwet; Archiefregeling 2026).
4. **De archiefplicht gaat voor de AVG.** Een verzoek om vergetelheid vernietigt een zakelijk stuk niet vóór de bewaartermijn om. Wel kan de persoonsgegevens-sleutel (PII) van het stuk weg; dat bestond al. Een legal hold blokkeert ook dat.
5. **De opslag weigert zelf.** Bij een zakelijk stuk worden de bewaartermijn en een legal hold ook in de S3-opslag gezet (Object Lock, modus GOVERNANCE). Omdat crypto-shredding de opslag omzeilt (de sleutel staat in de database, niet in S3), toetst het platform zelf altijd eerst: legal hold, waardering *blijvend bewaren*, bewaartermijn loopt nog.
6. **Kopieën elders** herkent de assistent aan de **afdruk** in het bestand (de identificatie in de eigenschappen, of `/OaAfdruk` in een PDF). In de verkenner krijgt zo'n kopie het embleem *vernietigd* en de knop *Deze kopie verwijderen…*. De assistent verwijdert nooit uit zichzelf een kopie.
7. **Instellingen per gemeente** in het beheerportaal (zie hieronder). Wat de wet eist, zoals de toets op bewaartermijn en legal hold, is geen instelling.

## Wat er gebeurt

| Handeling | Wie | Toets | Gevolg |
|---|---|---|---|
| Persoonlijk stuk vernietigen | de maker (paneel → *Overzicht*) | instelling aan; geen legal hold | inhoud en alle versies uit de opslag; sleutel weg; metadata en titel weg; logboek afgeschermd; `object.vernietigd` |
| Versie van een persoonlijk stuk vernietigen | de maker (paneel → *Versies*) | instelling aan; niet de laatste versie; geen legal hold | die versie uit de opslag, gemarkeerd `vernietigd`; `versie.vernietigd` |
| Legal hold zetten of opheffen | informatiebeheer (rol beheerder; paneel) | reden verplicht | stuk niet te vernietigen, niet onleesbaar te maken, ook geen PII-sleutel weg; in S3 een legal hold |
| Vernietigingslijst opstellen | `vernietiging.manage` (portaal) | alleen kandidaten: zakelijk, termijn om, waardering vernietigen, geen hold, niet op een andere lijst | lijst *ter beoordeling*; titels zichtbaar om de stukken te herkennen |
| Lijst beoordelen | `vernietiging.approve` (portaal) | een ander dan de opsteller (als vier ogen aan staat) | *goedgekeurd* of *afgewezen* |
| Lijst uitvoeren | `vernietiging.manage` (portaal) | per stuk opnieuw getoetst; wat niet meer mag wordt *overgeslagen* met reden | als bij persoonlijk; daarna titels uit de lijst; `vernietigingslijst.uitgevoerd` |
| Overbrengingslijst uitvoeren | idem, met archiefdienst en kenmerk | idem; alleen waardering *blijvend bewaren* | eigen exemplaar weg, merkteken *overgebracht* met archiefdienst en kenmerk |

De opslag ruimt de objecten op in een taak van de worker (`opruimen`): alle S3-versies van het object, ook bij versiebeheer. De taak `opslagbescherming` zet bij een zakelijk stuk na classificeren of een nieuwe versie de bewaartermijn en een legal hold in S3. Bij lokale opslag (ontwikkeling) gaat het bestand weg en zijn die stappen leeg.

### Het logboek

- Nieuwe gebeurtenissen van een object hebben hun vertrouwelijke velden versleuteld (AES-GCM met de sleutel van het object, gebonden aan `<object>/gebeurtenis/<id>`). Bij lezen ontsleutelt het platform ze; is de sleutel weg, dan staat er *onleesbaar*.
- Uitzonderingen: bij `object.onleesbaar-gemaakt`, `pii.vernietigd` en `legalhold.*` blijft de reden leesbaar, want die moet de vernietiging zelf overleven.
- Een trigger staat op het logboek nog maar één wijziging toe: **afschermen**, dat wil zeggen de vertrouwelijke velden weghalen, `"afgeschermd": true` zetten en eventueel de actor vervangen door `afgeschermd`. Al het andere blijft append-only.
- Gebeurtenissen van vóór migratie 014 zijn niet versleuteld; bij vernietiging worden ook die afgeschermd.

## Instellingen in het beheerportaal

Pagina **Informatie → Bewaren en vernietigen**, per gemeente.

| Instelling | Standaard | Recht |
|---|---|---|
| Medewerkers mogen een persoonlijk stuk vernietigen | aan | `bewaren.manage` |
| Medewerkers mogen één versie van een persoonlijk stuk vernietigen | aan | `bewaren.manage` |
| Vier ogen bij vernietigingslijsten | aan | `bewaren.manage` |
| Bewaartermijn en legal hold ook in de opslag (S3 Object Lock) | aan | `bewaren.manage` |

Op dezelfde pagina staan de kandidaten (vernietigen en overbrengen), het opstellen van een lijst, het beoordelen en uitvoeren, en de verklaring om af te drukken. De nieuwe rechten zijn `vernietiging.view`, `vernietiging.manage`, `vernietiging.approve` en `bewaren.manage`; geef ze in het portaal aan een groep (*Groepen*). Elke handeling komt in de audit van het portaal en in het logboek van het platform.

## Netwerkschijven (WebDAV, SMB)

De verkenner werkt op een netwerkschijf via het pad dat gvfs ervoor maakt; voor WebDAV en SMB is dat hetzelfde mechanisme. Getest op 1 december 2026 met Samba 4.19 via gvfs (`smb://`):

- de schijf wordt herkend als netwerkschijf (werkkopie, één upload per handeling);
- de afdruk in een PDF en eigenschappen in een ODS komen op de server en worden teruggelezen;
- *Deze kopie verwijderen…* haalt het bestand van de server;
- een geweigerde schrijfactie (share alleen-lezen) wordt gemeld; de wijziging blijft in de werkkopie en het bestand op de server blijft ongewijzigd. SMB meldt eerlijk *geen schrijfrechten*, in tegenstelling tot WebDAV via gvfs, dat een geweigerde upload stil laat lijken te slagen. De assistent controleert daarom altijd na het opslaan.
- Nemo toont de balk en de kolommen van de assistent ook op de SMB-share.

**Beperking:** SMB via gvfs kent geen uitgebreide attributen (xattr). De kenmerken in de bestandslijst komen dan uit de cache van de assistent en uit de afdruk in het bestand, niet uit een xattr.

## Stand (1 december 2026)

- Platform (opendop-mini 0.21.0, migratie 014): vernietigen, legal hold, vernietigingslijsten, instellingen per gemeente, versleuteld logboek met afschermen, S3 Object Lock.
- Paneel (oa-paneel 0.24.3): *Vernietigen…* en *Legal hold* in het overzicht, *Vernietigen* per versie, het merkteken *vernietigd* of *overgebracht*.
- Verkenner (oa-adapters 0.29.0, verkenner 0.5.0): embleem *vernietigd*, kolom Status, *Deze kopie verwijderen…*.
- Beheerportaal (oa-beheer 0.22.0, migratie 010): de pagina en de rechten.
- Nog niet: een overbrenging naar een e-depot als bestand (een pakket met de stukken en hun metadata). Nu bevestigt informatiebeheer met archiefdienst en kenmerk dat de stukken zijn ontvangen.
