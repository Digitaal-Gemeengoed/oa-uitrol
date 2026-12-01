# De Office Assistent naast de Windows Verkenner

Status: gebouwd (verkenner-windows 0.1.0), **nog niet op Windows getest**. 1 december 2026.

## Vraag

In Nemo (Linux) zit de assistent in de verkenner zelf: een paneel rechts in het venster, kolommen *Status* en *Lock*, emblemen, tekentjes achter de naam en een eigen pictogram voor een dossier of zaak (zie [verkenner](verkenner.md)). Hoe komen we daar in de Windows Verkenner zo dicht mogelijk bij?

## Wat Windows toelaat

| In Nemo | In de Windows Verkenner | Nu (fase 1) |
|---|---|---|
| Paneel in het venster, volgt de selectie | Geen paneel van derden in het venster. Het voorbeeldvenster (preview handler) is alleen-lezen en per bestandstype | Eigen venster rechts naast de Verkenner, volgt de selectie |
| Rechtermuismenu *Office Assistent* | Klassiek menu (register, HKCU); in Windows 11 onder *Meer opties weergeven*. Het nieuwe menu vraagt een verpakte app met `IExplorerCommand` | Klassiek menu met een submenu |
| Kolommen Status, Lock, Classificatie, Bewaring | Alleen via een property handler per bestandstype, of via de Cloud Files API (eigen kolommen en statussen) | Nee |
| Emblemen | Overlay-pictogrammen: maximaal 15 voor heel Windows, OneDrive en Dropbox nemen de meeste | Nee |
| Tekentjes achter de naam | Niet mogelijk | Nee (blijft Nemo-exclusief) |
| Pictogram dossier of zaak | `desktop.ini` in de map | Ja |
| Afdruk in het bestand | Zelfde als Linux (documenteigenschappen) | Ja |
| Afdruk bij platte tekst (xattr) | NTFS alternatieve gegevensstroom | Ja |
| Gekoppelde schijf (WebDAV, SMB) | SMB werkt; de WebDAV-client (WebClient) is door Microsoft afgeschreven | SMB; netwerkpaden gelden als *op afstand* |

## Opbouw

- **Venster**: pywebview met WebView2 (Edge). Het laadt `/verkenner` van de integratielaag, dezelfde pagina als in Nemo, met `#brug=pywebview`. De pagina praat met de lokale bestandslaag via `window.pywebview.api.vraag` in plaats van via HTTP op localhost.
- **Bestandslaag**: dezelfde Python-modules als in Nemo (`oa_verkenner.bestanden`, `brug`, `pdf`), met Windows-takken:
  - mappen in `%LOCALAPPDATA%\OfficeAssistent`;
  - gegevensstromen in plaats van xattr;
  - `desktop.ini` voor het pictogram;
  - pypdf in plaats van pdftotext;
  - `explorer /select` en `os.startfile`.
- **Toegang**: `Api.vraag` antwoordt alleen als de pagina in het venster van het eigen adres komt en de sleutel van deze sessie meegeeft. Een andere pagina in het venster krijgt 403.
- **Eén venster**: kies je in de Verkenner drie bestanden en dan *Metadateren*, dan start Windows drie keer het programma. Het eerste wordt het venster (slotbestand `venster.lock`); de andere sturen hun pad via een lokale socket (adres en geheim in `venster.json`). Wat binnen 0,6 seconde binnenkomt, komt als één selectie in het paneel.
- **Selectie volgen**: elke 0,6 seconde vraagt het venster aan het voorste Verkenner-venster (Shell.Application, pywin32) welk tabblad actief is en wat daar geselecteerd is. Niets geselecteerd: de open map.
- **Installeren**: `installeer.cmd` start `installeer.ps1`, zonder beheerdersrechten. Het haalt Python 3.12 (embeddable, x64 of arm64) van python.org en pywebview, pywin32 en pypdf van PyPI. Het zet het menu in HKCU en een snelkoppeling in het Startmenu. `verwijder.cmd` haalt alles weg; mappen met een `desktop.ini` van ons houden dat pictogram tot de assistent het weghaalt.
- **Download**: `/verkenner/oa-verkenner-windows.zip` van de integratielaag, met het eigen adres in `instellingen.json`.

## Grenzen

- Niet getest op Windows. Wat hier is getoetst (Linux): de brug in het venster, één venster bij meerdere starts, de keuze van het tabblad, de selectie, de toegangscontrole, `desktop.ini` (met nagebootste Windows-aanroepen), de syntaxis van de PowerShell-scripts.
- Windows 11 toont het menu pas onder *Meer opties weergeven*.
- De selectie volgen werkt alleen voor de Verkenner zelf, niet voor bestandsdialogen of andere bestandsbeheerders.
- Bij een nieuwe Verkenner-versie kan het kiezen van het actieve tabblad (op venstertitel) mis gaan; dan volgt het venster het eerste tabblad.
- Een map met een eigen pictogram van iemand anders (een andere `IconResource`) laten we met rust.

## Fase 2: een Cloud Files-client

De volledige gelijkwaardigheid met Nemo (kolommen, statussen, Lock) kan alleen als de assistent een *sync provider* wordt, zoals OneDrive: een map in de Verkenner die het platform spiegelt, met eigen kolommen en statussen per bestand (Cloud Files API, `StorageProviderSyncRootManager`). Dat vraagt een verpakte app (MSIX, ondertekend) en code in C# of C++. Het past bij de documentendienst als bron: de map toont wat in het platform staat. Het naastvenster blijft dan het paneel.
