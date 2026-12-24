# TidyMeter Mac Cleaner

[English](README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · **Deutsch** · [Français](README.fr.md) · [Español](README.es.md) · [Português](README.pt.md)

[Mac-App herunterladen (ZIP)](https://github.com/yernsun/mac-cleaner/releases/latest/download/TidyMeter-Mac-Cleaner-universal.zip) · [Aktuelle Version](https://github.com/yernsun/mac-cleaner/releases/latest) · [Befehlszeile und JSON](#befehlszeile-und-json) · [FAQ](#faq)

**TidyMeter ist ein kostenloser, quelloffener Mac Cleaner zur Analyse des Speicherplatzes unter macOS.** Die App sortiert Ordner und große Dateien nach Speicherbedarf, prüft die Caches von Browsern und Entwicklungswerkzeugen und findet doppelte Downloads. Klicke auf die Lupe neben einem Ergebnis, um das Objekt im Finder zu prüfen.

**Open Source · Keine Werbung · Keine Telemetrie · Kein Hintergrunddienst**

TidyMeter greift nur lesend auf deine Dateien zu. Die App verschiebt und löscht keine Dateien, leert den Papierkorb nicht und lädt keine Ergebnisse hoch. Alle Scans laufen lokal und ohne Benutzerkonto. Du kannst den [Quellcode einsehen](Sources), den [Build-Ablauf prüfen](.github/workflows/build.yml) oder die App selbst kompilieren.

![TidyMeter Mac Cleaner zeigt unter macOS die Caches von Chrome, npm, VS Code, Homebrew und pip nach Größe sortiert an](docs/images/tidymeter-mac-cleaner-de.png)

*Die Bildschirmfotos zeigen fiktive Daten. Aus den Beispielgrößen lässt sich nicht ableiten, wie viel Speicherplatz auf deinem Mac frei wird.*

## Was läuft auf deinem Mac?

| Merkmal | Was du selbst überprüfen kannst |
| --- | --- |
| Offener Quellcode | Das [Build-Skript](build.sh) kompiliert die Swift-Dateien aus [Sources](Sources) mit dem macOS-SDK. Es installiert weder Drittanbieterpakete noch Werbe-SDKs. |
| Lokale Dateianalyse | Der [Ordnerscan](Sources/TreeWalk.swift) liest die Metadaten des Dateisystems. Die [Prüfung der Downloads](Sources/Downloads.swift) liest gleich große Dateien, um ihre Hashwerte zu vergleichen. Über `/usr/bin/hdiutil info -plist` ermittelt sie, welche Images eingebunden sind. |
| Kein Tracking | Die App enthält weder Nutzungsanalyse noch Werbung, Kontoverwaltung, eine Schnittstelle für Fernbefehle oder automatische Updates. Prüfe dazu den [Programmstart](Sources/main.swift) und die [Finder-Aktionen](Sources/App.swift). |
| Kein gespeicherter Scanverlauf | Scanergebnisse und die in der Symbolleiste gewählte Sprache bleiben nur im Arbeitsspeicher. Die [Befehlszeile](Sources/CLI.swift) gibt Ergebnisse auf der Standardausgabe aus. Du entscheidest, ob du einen Bericht speicherst. |
| Keine dauerhaft laufenden Komponenten | Die App installiert weder Anmeldeobjekte noch Hilfsprogramme mit erhöhten Rechten, Launch Agents oder Hintergrunddienste. Mit ⌘Q beendest du die Sitzung. |

## TidyMeter installieren

| Voraussetzung | Details |
| --- | --- |
| macOS | Ab macOS 13 Ventura |
| Hardware | Eine Universal-2-App für Macs mit Apple-Chip und Intel-Prozessor |
| Sprachen | Deutsch, Englisch, vereinfachtes und traditionelles Chinesisch, Japanisch, Französisch, Spanisch und Portugiesisch |
| Lizenz | [Apache 2.0](LICENSE) |

### Mac-App herunterladen

1. Lade die [aktuelle stabile Version als ZIP](https://github.com/yernsun/mac-cleaner/releases/latest/download/TidyMeter-Mac-Cleaner-universal.zip) herunter. Dafür ist keine Anmeldung bei GitHub nötig.
2. Zur optionalen Prüfung vor dem Entpacken lade [SHA256SUMS](https://github.com/yernsun/mac-cleaner/releases/latest/download/SHA256SUMS) von der [Release-Seite](https://github.com/yernsun/mac-cleaner/releases/latest) derselben Version in den Ordner mit der ZIP-Datei. Führe dort `shasum -a 256 -c SHA256SUMS` aus.
3. Entpacke das Archiv und verschiebe `TidyMeter Mac Cleaner.app` in den Ordner „Programme“.

Die Version `v1.2.0` und lokale Builds mit den Standardeinstellungen tragen eine Ad-hoc-Signatur und sind nicht von Apple notarisiert. macOS kann den Start einer heruntergeladenen Kopie blockieren. Nach der Einrichtung werden künftige Versionen mit einer Developer ID signiert und von Apple notarisiert. Ob eine bestimmte Version bereits notarisiert ist, steht in den jeweiligen [Versionshinweisen](https://github.com/yernsun/mac-cleaner/releases). Du kannst die App auch lokal aus dem Quellcode erstellen.

### App aus dem Quellcode erstellen

Auf einem Mac mit installiertem Xcode und dem zugehörigen Swift-Compiler führst du folgende Befehle aus.

```bash
git clone https://github.com/yernsun/mac-cleaner.git
cd mac-cleaner
./build.sh
./test.sh "dist/TidyMeter Mac Cleaner.app"
open "dist/TidyMeter Mac Cleaner.app"
```

Der [GitHub-Actions-Workflow](.github/workflows/build.yml) erstellt die App für beide Prozessorarchitekturen. Er startet bei jedem Push, bei Pull Requests für `main` und bei manueller Ausführung. Vor dem Hochladen entpackt er das ZIP-Archiv, prüft die Signatur der App und führt die Tests aus.

Für die automatische Veröffentlichung musst du zuerst die Apple-Zugangsdaten gemäß der [Anleitung für Maintainer](docs/NOTARIZATION.md) einrichten. Wenn du ein Tag im Format `vX.Y.Z` pushst und die Versionsnummer mit der in [Info.plist](Resources/Info.plist) übereinstimmt, erstellt und testet der Workflow die App und veröffentlicht sie auf GitHub Releases. Schlägt die Signierung oder die Notarisierung fehl, bricht der Workflow die Veröffentlichung für dieses Tag ab.

## Speicherplatz auf dem Mac freigeben

Starte mit dem **Schnellscan** (⌘R). Er prüft bekannte Speicherorte für Caches und App-Daten sowie die oberste Ebene des Ordners „Downloads“. Mit **Benutzerordner scannen** erhältst du einen umfassenderen Überblick. Mit **Ordner wählen …** (⌘O) prüfst du ein einzelnes Projekt.

| Was du suchst | Wo du es findest | Worauf du achten solltest |
| --- | --- | --- |
| Caches von Browsern und Entwicklungswerkzeugen | **Caches** | Prüfe die Caches von Chrome, npm, pip, uv, Homebrew und Xcode. Nutze möglichst die Bereinigungsfunktion der jeweiligen App und behalte Pakete für Offline-Installationen. |
| Alte Installationsdateien | **DMG-Dateien** | Prüfe, ob die Installation abgeschlossen ist und ob alle wichtigen Dateien auf dem Image auch an anderer Stelle vorhanden sind. |
| Doppelte Downloads | **Duplikate** | Öffne über den Link zuerst das vorgeschlagene Original, bevor du die zusätzlichen Kopien im Finder auswählst. |
| Große Dateien und Ordner | **Ordner** und **Große Dateien** | Öffne einzelne Unterordner oder lass dir alle Dateien anzeigen, die im gesamten Scanbereich mindestens 100 MB belegen. |
| Virtuelle Festplatten von Docker, lokale KI-Modelle und Backups | **Genau prüfen** | Prüfe Abhängigkeiten und Wiederherstellungsoptionen. Diese Objekte zählen nicht zur Summe unter „Zuerst prüfen“. |

Wenn zum Beispiel ein Projekt nach einem Build deutlich mehr Speicherplatz belegt, wähle den Projektordner aus und öffne seinen größten Unterordner. Klicke auf die Lupe, um ein Objekt im Finder anzuzeigen. Nachdem du Dateien selbst archiviert oder entfernt hast, kannst du mit **Erneut scannen** die Änderung messen.

## Wie funktioniert die Duplikatsuche?

Der Schnellscan gruppiert gleich große lokale Dateien ab 1 MB direkt im Ordner „Downloads“ und vergleicht ihre SHA-256-Hashwerte. Pro Gruppe schlägt er eine Datei zum Behalten vor und listet die übrigen Kopien auf. **Im Finder auswählen** markiert ausschließlich die angezeigten zusätzlichen Kopien. Prüfe ihre Namen und ihren Verwendungszweck, bevor du entscheidest, welche du entfernen möchtest.

![Duplikatsuche von TidyMeter im Dunkelmodus mit doppelten Downloads, vorgeschlagenen Originalen und Dateigrößen aus einem Beispiel](docs/images/tidymeter-duplicate-finder-de.png)

Die Duplikatsuche überspringt Images mit der Endung `.dmg`, Dateien mit Hardlinks und Cloud-Platzhalter. Ein Ordnerscan ermittelt nur die Größen. Er sucht auf dem Laufwerk nicht nach Duplikaten.

## Befehlszeile und JSON

Die Befehlszeilenschnittstelle (CLI) ist in der App enthalten. Die folgenden Beispiele gehen von einem lokalen Build aus. Führe sie im Stammverzeichnis des Repositorys aus.

```bash
tidymeter="./dist/TidyMeter Mac Cleaner.app/Contents/MacOS/TidyMeter"

# Caches, nicht eingebundene Images und doppelte Downloads prüfen.
"$tidymeter" --quick --lang de

# Die größten Ordner und Dateien unter „Dokumente“ auflisten.
"$tidymeter" --scan "$HOME/Documents"

# Einen maschinenlesbaren Ordnerbericht speichern.
"$tidymeter" --scan "$HOME/Downloads" --json > downloads.json
```

Beide Befehle unterstützen `--json` und `--lang system|en|zh-Hans|zh-Hant|ja|de|fr|es|pt`. Die grafische Oberfläche verwendet standardmäßig die Systemsprache. Über das Globusmenü kannst du die Sprache für die laufende Sitzung wechseln, ohne erneut zu scannen. Die CLI verwendet ebenfalls die Systemsprache, sofern du keine andere Sprache mit `--lang` angibst.

- Die Textausgabe des Ordnerscans listet bis zu 25 Ordner und 25 Dateien auf. Die JSON-Ausgabe enthält alle Einträge ab 100 MB mit Größenangaben in Byte.
- In der JSON-Ausgabe des Schnellscans heißen die Schlüssel unter `items` in allen Sprachen `cache`, `image`, `duplicate` und `review`.
- JSON-Berichte können vollständige Pfade und Dateinamen enthalten. Prüfe sie, bevor du sie weitergibst.

## FAQ

### Ist dieser Mac Cleaner kostenlos?

Ja. Mit TidyMeter kannst du die Speicherbelegung kostenlos prüfen und eine manuelle Bereinigung planen. Der Quellcode steht unter der Apache-Lizenz 2.0. Es gibt weder kostenpflichtige Versionen noch In-App-Käufe.

### Wie prüfe ich die App auf Hintertüren oder versteckte Netzwerkaktivität?

Prüfe den [Programmcode](Sources) und den [Workflow](.github/workflows/build.yml) für genau den Commit, den du verwenden möchtest. Die App enthält keinen Netzwerkclient und lädt keinen Code aus dem Internet nach. Du kannst die App auch direkt aus dem geprüften Quellcode erstellen.

Um den Download zu prüfen, speichere `TidyMeter-Mac-Cleaner-universal.zip` und `SHA256SUMS` aus [demselben Release](https://github.com/yernsun/mac-cleaner/releases/latest) im selben Ordner. Führe dort `shasum -a 256 -c SHA256SUMS` aus. Die Ausgabe `TidyMeter-Mac-Cleaner-universal.zip: OK` bestätigt, dass die Prüfsumme des ZIP-Archivs mit der veröffentlichten Prüfsumme übereinstimmt.

### Wie deinstalliere ich TidyMeter?

Beende TidyMeter und verschiebe `TidyMeter Mac Cleaner.app` in den Papierkorb. Es gibt keinen Hilfsdienst zu deinstallieren und keine Datenbank mit Scanergebnissen zu entfernen. Lösche separat gespeicherte ZIP-Dateien und Berichte, wenn du sie nicht mehr benötigst. macOS kann die üblichen Daten zu Fenstern, Zugriffsrechten und Diagnosen aufbewahren.

### Löscht TidyMeter automatisch überflüssige Dateien?

Nein. TidyMeter zeigt dir, was Speicherplatz belegt, und führt dich im Finder zu den betreffenden Objekten. Du entscheidest selbst, ob du einen Browser-Cache löschst, ein Installationsprogramm entfernst oder den Papierkorb leerst.

### Warum ist ein Ordner größer als die Summe der angezeigten Dateien?

Die Gesamtgröße enthält auch Objekte unter 100 MB. Jeder übergeordnete Ordner umfasst außerdem seine Unterordner. Wer Größen über mehrere Ebenen hinweg addiert, zählt denselben Speicherplatz mehrfach. Der Ordnerscan misst die belegten Speicherblöcke, bleibt auf einem Volume und folgt keinen symbolischen Links. Dateien mit Hardlinks zählen pro Durchlauf nur einmal.

### Warum wird weniger Speicherplatz frei, als die gelöschten Dateien belegt haben?

Dateien im Papierkorb, gemeinsam genutzte APFS-Blöcke und lokale Schnappschüsse können weiterhin Speicherplatz belegen. Der von macOS geschätzte verfügbare Speicherplatz enthält bereits den freien Speicherplatz. Mehr dazu findest du in den Apple-Anleitungen zur [Speicherkapazität](https://support.apple.com/guide/disk-utility/dskutl1005/mac) und zu [lokalen Schnappschüssen von Time Machine](https://support.apple.com/en-us/102154).

### Warum sind manche Ordner nur teilweise lesbar?

Zugriffsrechte unter macOS, offline nicht verfügbare Ordner und Änderungen während des Scans können die Ergebnisse einschränken. In den **Scan-Details** siehst du die übersprungenen Pfade. Das Terminal und die grafische App können unterschiedliche Zugriffsrechte haben. **Papierkorb prüfen** erfasst nur den Papierkorb im Benutzerordner des aktuellen Benutzers.

## Entwicklung

TidyMeter ist in Swift und SwiftUI geschrieben. Die Übersetzungen und die lokalisierten Hinweise zu Zugriffsrechten findest du unter [Resources](Resources). Die Tests prüfen die Übereinstimmung der Übersetzungsschlüssel und Formatplatzhalter, die lokalisierte CLI-Ausgabe und die Berechnung der Speicherbelegung. Mit `./Tools/screenshots.sh` kannst du die Bildschirmfotos unter macOS neu erstellen. Der Renderer verwendet [Beispieldaten](Tools/Preview.swift) und die SwiftUI-Ansichten der App.
