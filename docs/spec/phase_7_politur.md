# Phase 7 – Politur, Export und Test der spielbaren Version (Stufe 1, ohne Steam)
In dieser Phase gibt es **keinen Steam-Code, kein GodotSteam, keine `steam_appid.txt`**. Ziel ist Meilenstein M1: eine vollständig spielbare, getestete Version auf Windows und Linux. Gilt für alle Aufgaben: AK-STD.

### T48 – Politur: Animationen und Übergänge
- **Ziel:** Das Spiel wirkt flüssig, ohne die Bedienung zu bremsen.
- **Abhängigkeiten:** T27, T38, T40
- **Dateien:** `scripts/view/tile_view.gd`, `scripts/game/game_controller.gd`, `scripts/config/game_config.gd`, `scripts/ui/*.gd` (je nach Bedarf)
- **Schnittstelle:** Animationsdauern als Konstanten in `GameConfig` (max. 0.3 s). Stein entfernen (Ausblenden), ungültiger Zug (kurzes Schütteln), Menü-Übergang (Einblenden). Klicks werden während Animationen nie blockiert.
- **Schritte:** 1. Je Effekt umsetzen. 2. Sounds prüfen. 3. Handbuch: Wie funktioniert ein Tween, wo stelle ich Dauern ein.
- **Akzeptanzkriterien:** Animationen laufen ohne Ruckeln, schnelles Klicken bleibt möglich. AK-STD.
- **Teststrategie:** Manuell.
- **Status:** `[ ]`

### T49 – Erweiterbarkeit der Layouts prüfen
- **Ziel:** Nachweis, dass neue Layouts ohne Codeänderung funktionieren.
- **Abhängigkeiten:** T45
- **Dateien:** `data/layouts/test_wide.json` (Testlayout, gerade Steinanzahl), `tests/test_all_layouts.gd`
- **Schnittstelle:** Test lädt alle Layouts aus `res://data/layouts`, validiert sie und generiert je 20 Seeds mit Lösungs-Replay.
- **Schritte:** 1. Testlayout anlegen (per Generatorskript oder von Hand). 2. Test. 3. Im Spiel spielen. 4. Testlayout entfernen oder behalten. 5. Handbuch: "Neues Layout hinzufügen" als Anleitung.
- **Akzeptanzkriterien:** Layout erscheint in der Auswahl und ist lösbar spielbar, ohne dass Code geändert wird. Anleitung im Handbuch ist vollständig. AK-STD.
- **Teststrategie:** Automatisch und manuell.
- **Status:** `[ ]`

### T50 – Export-Presets für Windows und Linux (ohne Steam)
- **Ziel:** Zwei Export-Presets.
- **Abhängigkeiten:** T49
- **Dateien:** `export_presets.cfg`, Handbuch-Abschnitt "Export"
- **Schnittstelle:** Presets "Windows Desktop" (x86_64) und "Linux" (x86_64). Pck nicht eingebettet. Include-Filter für Daten (`data/*, data/layouts/*`). Exclude-Filter: `Themes/*, tools/*, tests/*, docs/*, steam_appid.txt, steam/*`. Icon gesetzt. Passende Export-Templates für Godot 4.8 installiert. Keine Zugangsdaten und keine absoluten Benutzerpfade in der Datei (vor dem Commit prüfen).
- **Schritte:** 1. Doku per Context7 prüfen. 2. Presets. 3. Testexport beider Plattformen. 4. Prüfen, dass `Themes/` nicht im Pck steckt.
- **Akzeptanzkriterien:** Beide Exporte starten, finden Layouts (aus dem Pck) und, nach T51, Themes (neben der Exe). Secret-Scan besteht. AK-STD.
- **Teststrategie:** Manuell.
- **Status:** `[ ]`

### T51 – Export-Skripte
- **Ziel:** Reproduzierbarer Release-Ordner.
- **Abhängigkeiten:** T50
- **Dateien:** `tools/export_release.sh`, `tools/export_release.ps1`
- **Schnittstelle:** Skripte exportieren headless (`godot --headless --path . --export-release "<Preset>" build/<plattform>/Mahjong...`), kopieren `Themes/` und `Layouts/` in den Build-Ordner. Pfad zur Godot-Exe als Variable am Anfang (kein fester Benutzerpfad in der Datei: per Umgebungsvariable `GODOT_BIN` oder Parameter). Kein Steam-Teil (kommt in T60).
- **Schritte:** 1. Beide Skripte, jede Zeile kommentiert. 2. Je auf dem eigenen System testen.
- **Akzeptanzkriterien:** Ein Befehl erzeugt einen lauffähigen Ordner nach Schema in `02`. AK-STD.
- **Teststrategie:** Manuell auf Windows und Linux.
- **Status:** `[ ]`

### T52 – Test der spielbaren Version auf Windows und Linux
- **Ziel:** Gleiches Verhalten auf beiden Systemen, ohne Steam.
- **Abhängigkeiten:** T51
- **Dateien:** `docs/test_report.md`
- **Schnittstelle:** –
- **Schritte:** Checkliste je System: alle automatischen Tests, Start des Exports, Themes aus Exe-Ordner (inkl. falsch geschriebener Datei), Layout aus `Layouts/`, Savegame unter `user://`, Fullscreen/Fenstermodus, Sound, Pause bei Fokusverlust, vollständige Partie bis Sieg und bis "keine Züge", Performance (60 FPS im Spiel).
- **Akzeptanzkriterien:** Checkliste für beide Systeme ausgefüllt, keine offenen Fehler. AK-STD.
- **Teststrategie:** Manuell.
- **Status:** `[ ]`

### T53 – Skalierungs-Endtest (Export)
- **Ziel:** Alle Seitenverhältnisse im Export prüfen.
- **Abhängigkeiten:** T51
- **Dateien:** `docs/test_report.md`
- **Schnittstelle:** –
- **Schritte:** Export in 1280x720, 1920x1080, 1920x1200, 2560x1080, 3440x1440, 3840x2160, 3840x1080 testen: Hauptmenü, Einstellungen, Spiel, Pause, Endedialog. Screenshots ablegen (ohne persönliche Daten, z. B. Benutzernamen in der Taskleiste).
- **Akzeptanzkriterien:** Überall unverzerrt, nichts abgeschnitten, Texte lesbar. In 21:9 und 32:9 ist nur der Hintergrund breiter, Brett, HUD und Menüs sind gleich groß wie in 16:9 mit gleicher Höhe. AK-STD.
- **Teststrategie:** Manuell, Tabelle ausfüllen.
- **Status:** `[ ]`

### T54 – Meilenstein M1: Spielbare Version abschließen
- **Ziel:** Stand ohne Steam sauber abschließen und markieren.
- **Abhängigkeiten:** T52, T53
- **Dateien:** `README.md`, `docs/handbuch/*` (prüfen), `docs/aenderungsleitfaden.md` (ergänzen)
- **Schnittstelle:** –
- **Schritte:** 1. `README.md` (Projekt, Starten, Tests, Ordner, Lizenzhinweise der Abhängigkeiten). 2. Handbuch auf Vollständigkeit prüfen: jede Aufgabe T01-T53 hat einen Abschnitt. 3. Alle automatischen Tests und Secret-Scan inkl. `--history`. 4. Alle Stufe-1-Punkte der Definition of Done abhaken. 5. Git-Tag `v0.1-spielbar` setzen und pushen. 6. Kurzbericht an mich: was funktioniert, was bewusst fehlt (Steam).
- **Akzeptanzkriterien:** Spiel ist ohne Steam vollständig spielbar. Tag liegt im Remote. Repository enthält weder `steam_appid.txt` noch Steam-Bibliotheken noch Geheimnisse. AK-STD.
- **Teststrategie:** Test-Runner, Secret-Scan, Durchspielen.
- **Status:** `[ ]`
