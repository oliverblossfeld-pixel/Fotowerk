# Fotowerk

Ein Foto-Editor für iPad und Mac, geschrieben in Swift/SwiftUI. Derselbe Code läuft auf beiden Geräten; alle Bilder werden lokal verarbeitet.

## Funktionen

- Foto öffnen (aus Fotos oder Dateien, auf dem Mac mit ⌘O oder Drag & Drop) oder mit leerer Leinwand starten
- Zuschneiden (frei oder festes Seitenverhältnis), drehen, spiegeln
- Anpassen: Helligkeit, Kontrast, Sättigung, Wärme, Verblassen, Vignette
- Filter mit Vorschaubildern
- Text (Farbe, Schrift, Größe, Fett, Kontur) und Sticker als verschieb-, skalier- und drehbare Ebenen
- Pinsel zum freien Malen
- Widerrufen / Wiederholen
- Export in voller Auflösung: in die Fotos-Mediathek (iPad) oder als PNG/JPG-Datei

## iPad (ab iPadOS 17)

1. Die kostenlose App **Swift Playgrounds** aus dem App Store laden.
2. Dieses Repository als ZIP laden (auf GitHub: Code → Download ZIP) und in der Dateien-App entpacken.
3. `Fotowerk.swiftpm` antippen – es öffnet sich in Swift Playgrounds – und auf „Abspielen“ tippen.

Auf dem Mac lässt sich `Fotowerk.swiftpm` auch in Xcode öffnen und von dort auf ein iPad oder iPhone übertragen.

## Mac (Apple Silicon, ab macOS 14)

```sh
./Mac/build.sh
open Fotowerk.app
```

Kein Xcode-Projekt – `build.sh` ruft `swiftc` direkt auf (die Xcode Command Line Tools genügen). Neue `.swift`-Dateien in `Fotowerk.swiftpm/` werden automatisch mitgebaut.

## Aufbau

Alle Quelldateien liegen in `Fotowerk.swiftpm/`:

- `Package.swift` – Beschreibung des App-Pakets für Swift Playgrounds und Xcode
- `App.swift` – App, Menübefehle, Hauptansicht (breit und schmal), Öffnen und Exportieren
- `Plattform.swift` – Unterschiede zwischen iPad und Mac, Akzentfarbe
- `Editor.swift` – Zustand: Dokument, Verlauf, Auswahl, Werkzeug, Export
- `Dokument.swift` – Datenmodell (Ebenen, Bearbeitungsstand), Drehen/Spiegeln/Zuschneiden
- `Stage.swift` – Leinwand mit Finger- und Maus-Bedienung
- `Panels.swift` – Seitenleiste mit den Bedienfeldern der Werkzeuge
- `Zeichnen.swift` – Zeichnen des Dokuments für Vorschau und Export
- `Farbe.swift` – Farbmatrix für Regler und Filter
- `Bild.swift` – Laden, Skalieren und Speichern von Bildern
