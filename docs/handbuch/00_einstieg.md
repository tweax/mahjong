# Handbuch – Einstieg (T05)

Diese Datei ist der Starthilfe-Text für alle, die das Projekt zum ersten
Mal angreifen. Voraussetzung: Man kennt Programmieren, aber (noch) nicht
Godot. Godot-Version: **4.8 stable**.

## Was ist dieses Projekt?

Ein 2D-Mahjong-Spiel (Steine paarweise abräumen), gebaut mit der Godot
Engine und der Skriptsprache GDScript. Die Details stehen in der
Spezifikation `SPEC.md` (Index) und in `docs/spec/`.

## Was ich brauche

- Godot 4.8 stable (herunterladen von godotengine.org, kein Installer
  nötig, es ist eine einzige Datei).
- Git (für den Umgang mit dem Repository).
- Godot-Pfad einmalig als Umgebungsvariable `GODOT_BIN` setzen (der Pfad
  selbst gehört nicht ins Repository). Godot wird immer darüber gestartet,
  z. B. `& $env:GODOT_BIN --headless --path . -s res://tests/run_tests.gd`.

## 1. Projekt öffnen

1. Den Godot-Editor starten.
2. Im Fenster "Projektmanager" auf **"Importieren"** klicken.
3. Den Projektordner auswählen (den Ordner, in dem die Datei
   `project.godot` liegt) oder direkt die Datei `project.godot` doppelklicken.
4. Das Projekt öffnet ohne Fehlermeldung. Beim ersten Mal baut Godot im
   Hintergrund den Cache-Ordner `.godot/` (dieser Ordner gehört nicht ins
   Repository, `.gitignore` sorgt dafür).

## 2. Spiel starten

**Stand jetzt (nach T08):** Das Spiel hat eine Startszene (das Hauptmenü,
angelegt in T07) und seit T08 einen festen 16:9-Spielbereich mit
Hintergrund. Im Editor oben rechts auf das Play-Symbol (F5) drücken – das
Hauptmenü erscheint. Es gibt noch keinen spielbaren Inhalt (ab T25).

Prüfen, ob alles ok ist, macht man über:
- die Tests (siehe nächster Abschnitt) und den Secret-Scan,
- die Auflösungs-Testhilfe: Szene `scenes/debug/scale_test.tscn` starten
  und mit F1 bis F7 die Fenstergrößen umschalten (Details:
  `docs/handbuch/01_phase_1_setup.md`, Abschnitt T08).

## 3. Tests starten

Tests laufen ohne Fenster ("headless"), das ist schneller und funktioniert
auch ohne Bildschirm. Im Terminal im Projektordner ausführen:

1. Einmalig vor dem ersten Lauf (baut den Cache für `class_name`-Klassen):

   ```
   godot --headless --path . --import
   ```

2. Dann die Tests:

   - Windows: `godot.exe --headless --path . -s res://tests/run_tests.gd`
   - Linux: `godot --headless --path . -s res://tests/run_tests.gd`

3. Ergebnis: Pro Testfall erscheint eine `PASS`- oder `FAIL`-Zeile. Am Ende
   steht `PASS - alle Tests ok` (alles gut) oder `FAIL - mindestens ein
   Test hat Fehler`. Details in `tests/README.md`.

## 4. Secret-Scan ausführen (vor jedem Commit)

Der Secret-Scan prüft alle Projekt-Dateien auf sensible Daten (Passwörter,
Token, Schlüssel) und verbotene Dateinamen:

- Windows: `godot.exe --headless --path . -s res://tools/check_secrets.gd`
- Linux: `godot --headless --path . -s res://tools/check_secrets.gd`

Ergebnis: `Secret-Scan BESTANDEN` oder `Secret-Scan FEHLGESCHLAGEN` mit
Liste der Funde. Details und Verhalten bei Funden: `tests/README.md` und
`docs/handbuch/01_phase_1_setup.md` (Abschnitt T04).

## 5. Git-Ablauf (Kurzfassung)

Das Repository liegt auf GitHub. Der komplette Ablauf steht in
`docs/spec/06_git_und_sicherheit.md`. Kurz:

1. Vor der Arbeit: `git status` (Arbeitsverzeichnis sauber?) und
   `git pull --ff-only` (neuesten Stand holen).
2. Arbeiten und Änderungen prüfen: `git status` und `git diff`.
3. Vor dem Commit: alle Tests und der Secret-Scan müssen bestehen.
4. Nur die Dateien der aktuellen Aufgabe gezielt hinzufügen:
   `git add <Datei1> <Datei2>` (kein blindes `git add .`).
5. Commit mit Aufgabennummer: `git commit -m "T05: Kurzbeschreibung"`.
6. `git push`.

Verboten (immer): `git push --force`, `git reset --hard`, `git rebase`,
Zugangsdaten irgendwo eintragen. Bei Git-Fehlern: stoppen und melden.

**Sensible Daten** (Passwörter, Token, Steam-Zugangsdaten, persönliche
Pfade) gehören niemals ins Repository. Die Regeln dafür stehen in
`docs/spec/06_git_und_sicherheit.md`.

## Ordnerübersicht (in einfachen Worten)

| Ordner | Was liegt drin? |
|---|---|
| `scenes/` | Szenen (Bühnen mit allem, was sichtbar ist) |
| `scripts/` | Skript-Dateien (der Code), sortiert nach Aufgabe |
| `scripts/config/` | `game_config.gd`: alle einstellbaren Werte |
| `scripts/logic/` | Spielregeln ohne Grafik (kommt ab Phase 2) |
| `scripts/view/`, `scripts/ui/` | Darstellung und Bedienelemente |
| `scripts/audio/`, `scripts/themes/`, `scripts/debug/` | Sounds, Themes, Testhilfen |
| `autoload/` |programme, die beim Start immer mitlaufen (Log, Ereignisse) |
| `assets/` | Bilder, Sounds, Symbole (Endgültige Dateien) |
| `data/` | Spiel-Daten als Text: Layouts und Übersetzungen |
| `Themes/` | Startgrafiken der Spieler (Stein-Bilder) |
| `docs/` | Spezifikation (`docs/spec/`) und dieses Handbuch (`docs/handbuch/`) |
| `tests/` | Test-Runner und Testdateien |
| `tools/` | Werkzeug-Skripte (Secret-Scan) |
| `steam/` | Steam-Build-Dateien (erst ab Stufe 2 wichtig) |

Weitere Dateien der Hauptordner:

| Datei | Was ist das? |
|---|---|
| `project.godot` | Die Projektdatei von Godot (Einstellungen) |
| `SPEC.md` | Index und Aufgabenliste des Projekts |
| `.clinerules` | Regeln für den KI-Agenten |
| `.gitignore` | Liste: was Git nicht ins Repository aufnimmt |

## Nächste Schritte zum Lernen

1. `docs/spec/03_konventionen.md` lesen: Wie wird Code in diesem Projekt
   geschrieben (Kommentare, Namensgebung, Tests zuerst).
2. `docs/glossar.md`: Erklärung der Begriffe (Stein, Paar, Ebene, Signal,
   Autoload ...).
3. `docs/aenderungsleitfaden.md`: "Ich möchte ... ändern -> wo?"