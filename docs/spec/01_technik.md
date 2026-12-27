# 01 – Technische Entscheidungen

## Festgelegte Entscheidungen (verbindlich)
1. **Godot 4.8 stable** (Release 10.12.2026), GDScript mit statischer Typisierung. Alle APIs und Plugins müssen zu 4.8 passen. Vor jedem Godot-Code wird die aktuelle Doku per Context7 geprüft (siehe `.clinerules`). Syntax und Workarounds aus Godot 4.0-4.3 werden vermieden. Der Test-Runner-Aufruf (`-s`, `--headless`, `--import`) und Projekteinstellungen werden in T01/T02 gegen die 4.8-Doku geprüft.
2. **Layouts:** Zum Start nur "Turtle" (144 Steine). Weitere Layouts werden nur durch Hinzufügen einer JSON-Datei ergänzt (kein Codeeingriff). Gescannt werden `res://data/layouts/` und `<Exe-Ordner>/Layouts/`.
3. **Sound:** Echte Dateien, zunächst Platzhalter (`.wav`, per Skript erzeugt). Godot spielt kein MIDI. Ersetzbar durch Dateien gleichen Namens.
4. **Tests:** Eigener minimaler Test-Runner, headless, ohne Plugin (Begründung unten).
5. **Standard-Theme:** Selbst erzeugte PNGs, 256x352 px, transparenter Hintergrund, nur Zahlen/Buchstaben/Symbole/Farben.
6. **Zwei Entwicklungsstufen** (siehe unten).
7. **Lesbarkeit vor Kürze:** Der Code soll für einen wiedereinsteigenden Fachinformatiker ohne KI verständlich und änderbar sein (siehe `03_konventionen.md`).
8. **Git:** Der Agent committet und pusht nach jeder Aufgabe selbstständig. Sensible Daten kommen nie ins Repository (siehe `06_git_und_sicherheit.md`).

## Entwicklungsstufen
- **Stufe 1 (Phasen 1-7, T01-T54): Spielbare Version ohne Steam.** Vollständig spielbar, getestet, exportierbar auf Windows und Linux. Es gibt keinen Steam-Code, kein GodotSteam, keine `steam_appid.txt`. Meilenstein M1, Git-Tag `v0.1-spielbar`.
- **Stufe 2 (Phase 8, T55-T64): Steam-Anbindung.** Wird nur ergänzt. Der Spielcode bleibt unverändert: Statistik und Achievements hören auf den Signalbus `GameEvents`. Das Spiel bleibt auch ohne Steam startbar. Meilenstein M2, Tag `v1.0.0`.
- Stufe 2 beginnt erst, wenn T54 abgeschlossen ist.

## Plattformen
- Windows x86_64 und Linux x86_64. Nichts anderes planen (Steam Deck läuft über den Linux-Build).
- Pfade nur mit `/`. Speicherstände/Einstellungen nur unter `user://`.
- Linux ist case-sensitive: Dateinamen im Code und auf der Platte müssen exakt übereinstimmen (siehe 04, Theme-Schema).
- Stufe 2: GodotSteam als GDExtension (`.dll` und `.so`) plus Steam-Redistributables neben der Exe.

## Fenster, Spielbereich und Skalierung (16:9, 16:10, 21:9, 32:9)
**Grundsatz: Breite Fenster erweitern nur den Hintergrund. Das Spielfeld und alle Inhalte bleiben unverändert.**

| Einstellung | Wert | Begründung |
|---|---|---|
| Basisauflösung | 1920x1080 | Referenzgröße des Spielbereichs |
| Stretch Mode | `canvas_items` | Scharfe 2D-Darstellung in jeder Auflösung |
| Stretch Aspect | `expand` | Keine schwarzen Balken, das sichtbare Fenster darf wachsen |
| Spielbereich (`GameFrame`) | größtes 16:9-Rechteck im Fenster, verkleinert um `GameConfig.FRAME_FILL_RATIO` (0.85), zentriert | Brett, HUD, Menüs und Dialoge sind unabhängig vom Seitenverhältnis; der Hintergrund bleibt rundherum sichtbar (K26) |
| HUD-Leiste | feste Höhe `GameConfig.HUD_BAR_HEIGHT` (96 px), Leiste oben im GameFrame, Brett darunter (K29) | Zeit, Rest-Steine und Aktions-Buttons immer am oberen Rand des Spielbereichs, unabhängig vom Seitenverhältnis |
| Hintergrund (`BackgroundView`) | füllt immer das ganze Fenster ("Cover") | 21:9/32:9 zeigen mehr Hintergrund links/rechts, 16:10 oben/unten |
| Mindestfenster | 1280x720 (per `get_window().min_size`) | Menüs bleiben bedienbar |
| Renderer | Compatibility | Läuft auf alter und neuer Hardware, reicht für 2D, Steam-Overlay funktioniert damit auch im Editor |
| Texturfilter | Linear Mipmap | Verkleinerte Steine bleiben scharf |

Regeln:
- Alle Inhalte liegen im `GameFrame`. UI nur mit Ankern und Containern, keine festen Pixelpositionen.
- `BoardFit` skaliert das Brett uniform im `GameFrame` und nutzt nie die Fenstergröße.
- Abdunkelnde Overlays (z. B. Pause) bedecken das ganze Fenster, ihr Inhalt liegt im `GameFrame`.
- Runtime-Texturen bekommen Mipmaps (`Image.generate_mipmaps()`).

## Theme-Pfade
- Editor: `res://Themes/` (Projektroot, `Themes/` im Export-Filter ausgeschlossen).
- Export: `<Ordner der Exe>/Themes/` (`OS.get_executable_path().get_base_dir()`). Fallback `res://Themes/`.
- Bilder zur Laufzeit: `Image.load_from_file()` und `ImageTexture.create_from_image()`.
- Ungültige Themes: Warnung im Log, Fallback auf "Standard".

## Teststrategie
- Eigener Runner `tests/run_tests.gd` (extends `SceneTree`), Aufruf:
  - Linux: `godot --headless --path . -s res://tests/run_tests.gd`
  - Windows: `godot.exe --headless --path . -s res://tests/run_tests.gd`
- Einmalig vorher: `godot --headless --path . --import` (baut den `class_name`-Cache).
- Der Runner findet `tests/test_*.gd`, ruft alle Methoden `test_*` auf, schreibt PASS/FAIL, Exit-Code 0 oder 1.
- Begründung: Die Logik hängt an keinem Node. Ein Plugin (gdUnit4) brächte Versionsabhängigkeiten und mehr API, bei der ein lokales Modell leicht Fehler macht. Tests dienen zugleich als lesbare Beispiele für die Regeln.
- **Logik-Code darf keine Autoloads verwenden** (im `-s`-Modus nicht zuverlässig verfügbar) und nutzt `push_warning()` statt `GameLog`.
- Autoload-Skripte haben **kein** `class_name` (Namenskonflikt mit dem Autoload-Namen).
- Zusätzlich: `godot --headless --path . -s res://tools/check_secrets.gd` vor jedem Commit.

## Annahmen
1. Logische Steingröße im Spiel 128x176 px (Bilddateien 256x352 für Schärfe).
2. Einzelspieler, kein Punktesystem, nur Zeit und Zähler.
3. Keine Steam Cloud in Version 1.0 (später optional).
4. Gamepad/Tastatur steuern über einen Auswahl-Cursor auf freien Steinen, keine Maus-Emulation.
5. GodotSteam: Welche GDExtension-Version zu Godot 4.8 passt, wird in T59 geprüft und hier eingetragen. Funktionsnamen gegen deren Doku prüfen.
6. Standard-Theme sind Platzhalter, eigene Grafiken folgen später durch Austausch der Dateien.
7. Zielsprachen DE (Standard) und EN. Der Hintergrund ist zunächst ein Farbverlauf, ein Bild (`assets/backgrounds/background.png`) kann später ohne Codeänderung ergänzt werden.
8. Das GitHub-Repository kann öffentlich sein oder werden: Es wird behandelt, als wäre es öffentlich.
