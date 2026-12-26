# Phase 1 – Projekt-Setup und Grundgerüst (Stufe 1)
Gilt für alle Aufgaben: AK-STD aus `03_konventionen.md`. Git-Ablauf nach jeder Aufgabe laut `06_git_und_sicherheit.md`.

### T01 – Projekt anlegen, Fenster- und Skalierungseinstellungen
- **Ziel:** Godot-4.8-Projekt mit Ordnerstruktur und den Skalierungseinstellungen. Existiert das Projekt schon, wird es geprüft und ergänzt, nicht neu angelegt.
- **Abhängigkeiten:** –
- **Dateien:** `project.godot`, Ordner aus `02_ordnerstruktur.md` (mit `.gitkeep`)
- **Schnittstelle:** –
- **Schritte:** 1. Doku zu Projekteinstellungen per Context7 prüfen (siehe `.clinerules`). 2. Projekt "Mahjong", Renderer Compatibility. 3. Ordner anlegen. 4. Viewport 1920x1080, Stretch Mode `canvas_items`, Aspect `expand`. 5. Default Texture Filter "Linear Mipmap".
- **Akzeptanzkriterien:** Projekt öffnet in Godot 4.8 ohne Fehler. Einstellungen in den Projekteinstellungen sichtbar. F5 startet leere Szene. AK-STD.
- **Teststrategie:** Manuell: Editor starten, Projekteinstellungen prüfen, Fenster breit ziehen (keine schwarzen Balken).
- **Status:** `[x]`
- **Notiz (T01):** Projekt mit Godot 4.8.stable headless importiert, ohne Fehler (Exit-Code 0). Texturfilter "Linear Mipmap" ist in `project.godot` der Wert `2` (Zuordnung 0=Nearest, 1=Linear, 2=Linear Mipmap, 3=Nearest Mipmap wurde direkt gegen die Godot-4.8-Engine geprüft). Akzeptanzkriterium "F5 startet leere Szene" ist noch nicht prüfbar, weil es (noch) keine Szene gibt; sinngemäß geprüft: Projekt öffnet ohne Fehler. Ordnerstruktur nach `02_ordnerstruktur.md` angelegt, jeder leere Ordner hat eine `.gitkeep`. Handbuch-Abschnitt: `docs/handbuch/01_phase_1_setup.md`; Glossar und Änderungsleitfaden folgen mit T05.

### T02 – Test-Runner-Gerüst
- **Ziel:** Headless lauffähiger Test-Runner mit Hilfsklasse für Prüfungen.
- **Abhängigkeiten:** T01
- **Dateien:** `tests/run_tests.gd`, `tests/test_base.gd`, `tests/test_sanity.gd`, `tests/README.md`
- **Schnittstelle:** `class_name TestBase extends RefCounted` mit `assert_true(cond: bool, msg: String)`, `assert_eq(actual, expected, msg: String)`, `failures: Array[String]`. Runner: `extends SceneTree`, sucht `res://tests/test_*.gd`, ruft jede Methode mit Präfix `test_` auf, gibt `PASS/FAIL <Datei>.<Methode>` aus, am Ende `quit(0)` oder `quit(1)`.
- **Schritte:** 1. TestBase. 2. Runner mit `DirAccess`. 3. Sanity-Test (1+1==2). 4. Startbefehle in `tests/README.md` für Windows und Linux dokumentieren (inkl. vorherigem `--import`). 5. Kurz mit einem absichtlich fehlschlagenden Test den Exit-Code 1 prüfen, danach wieder entfernen.
- **Akzeptanzkriterien:** Befehl aus `01_technik.md` zeigt PASS-Zeilen und Exit-Code 0. Fehlschlagender Test ergibt Exit-Code 1. Jede Testfunktion hat einen Kommentar, was geprüft wird und warum. AK-STD.
- **Teststrategie:** Beide Befehle ausführen.
- **Status:** `[x]`
- **Notiz (T02):** Runner nach Schnittstelle umgesetzt: findet `tests/test_*.gd` per `DirAccess`, ruft alle `test_`-Methoden auf, Ausgabe `PASS/FAIL <Datei>.<Methode>`, `quit(0)`/`quit(1)`. `test_base.gd` passt auf das Muster, wird aber im Runner ausdrücklich übersprungen (Hilfsklasse, kein Test). Verifiziert mit Godot 4.8.stable headless unter Windows: PASS-Lauf Exit-Code 0, Lauf mit absichtlich falschem Test Exit-Code 1 (Test danach entfernt). Befehle in `tests/README.md` für Windows und Linux inkl. vorherigem `--import` dokumentiert. Handbuch-Abschnitt: `docs/handbuch/01_phase_1_setup.md`.

### T03 – Git-Regeln, `.clinerules` und `.gitignore`
- **Ziel:** Agentenregeln und Git-Schutz einrichten, Git-Ablauf (Commit und Push nach jeder Aufgabe) einmal real prüfen.
- **Abhängigkeiten:** T01
- **Dateien:** `.clinerules`, `.gitignore`
- **Schnittstelle:** `.clinerules` enthält **genau** diesen Inhalt:
  ```
  # Godot 4.8 Projekt-Regeln WICHTIG!
  - Wir entwickeln in **Godot 4.8 (stable)**.
  - Nutze vor dem Schreiben von Godot-Code immer das Context7 MCP-Tool (`query-docs`) mit der Library-ID `/godotengine/godot-docs`, um aktuelle APIs, Node-Eigenschaften und GDScript-Syntax für Godot 4.8 zu prüfen.
  - Vermeide veraltete Syntax oder Workarounds aus Godot 4.0–4.3.
  ```
  `.gitignore` enthält mindestens die Muster aus `06_git_und_sicherheit.md` (Abschnitt "Pflichtmuster").
- **Schritte:** 1. `.clinerules` anlegen. 2. `.gitignore` anlegen oder ergänzen (bestehende Einträge behalten). 3. Prüfen: `git ls-files` enthält nichts aus `.godot/`, keine Schlüssel, keine Zugangsdaten. 4. Dateien manuell auf Geheimnisse prüfen (das Scan-Skript kommt erst in T04). 5. Commit `T03: ...` und `git push`, um den Ablauf zu prüfen.
- **Akzeptanzkriterien:** `.clinerules` ist identisch mit dem Text oben. `.gitignore` enthält alle Pflichtmuster. Commit liegt im Remote. Bei Git-Fehlern wurde gestoppt und gemeldet, nichts erzwungen. AK-STD (soweit schon anwendbar).
- **Teststrategie:** `git status`, `git log -1`, Remote im Browser ansehen.
- **Status:** `[x]`
- **Notiz (T03):** `.clinerules` lag bereits als unbegleitete Datei vor und war exakt mit dem geforderten Text identisch (Zeichengleichheit geprüft, inklusive Gedankenstrich in "4.0–4.3"); sie wurde unverändert übernommen und committet. `.gitignore` neu angelegt mit allen Pflichtmustern aus `06_git_und_sicherheit.md`; die Einträge `.clinerules`, `Themes/`, `data/` und `docs/` werden bewusst NICHT ignoriert. `.godot/` war vorher als unbegleiteter Ordner sichtbar und wird durch die neue `.gitignore` ausgeblendet (wie gewünscht nie im Repository). Prüfung `git ls-files`: enthält keinen Eintrag aus `.godot/`, keine Schlüssel oder Zugangsdaten. Manuelle Geheimnisprüfung beider Dateien ohne Befund (Scan-Skript kommt erst in T04). Commit und Push ohne Git-Fehler. Handbuch-Abschnitt: `docs/handbuch/01_phase_1_setup.md`.

### T04 – Secret-Scan-Skript
- **Ziel:** Vor jedem Commit automatisch prüfen, dass keine sensiblen Daten im Repository landen.
- **Abhängigkeiten:** T02, T03
- **Dateien:** `tools/secret_scanner.gd`, `tools/check_secrets.gd`, `tools/check_secrets_allowlist.txt`, `tests/test_secret_scanner.gd`
- **Schnittstelle:** `SecretScanner` (RefCounted): `static func find_problems_in_text(file_name: String, text: String) -> Array[String]`, `static func is_forbidden_file_name(file_name: String) -> bool`. `check_secrets.gd` (`extends SceneTree`): holt per `OS.execute("git", ["ls-files", "-co", "--exclude-standard"])` alle versionierbaren Dateien, scannt Textdateien, gibt Funde mit Datei und Zeile aus (Treffer selbst gekürzt/maskiert) und `quit(1)` bei Fund, sonst `quit(0)`. Option `--history`: scannt zusätzlich `git log --all -p`. Muster und verbotene Dateinamen siehe `06_git_und_sicherheit.md`.
- **Schritte:** 1. Tests mit Beispieltexten (je ein Treffer pro Muster, ein harmloser Text). 2. Scanner. 3. Skript. 4. Befehl in `tests/README.md` und im Handbuch dokumentieren.
- **Akzeptanzkriterien:** Testtexte mit Passwort, Token, privatem Schlüssel, `+login name`, absolutem Benutzerpfad werden gefunden, harmlose Texte nicht. Verbotene Dateinamen (`.env`, `*.pem`, `ssfn*`, `cline_mcp_settings.json`) werden gefunden. Das Skript läuft unter Windows und Linux, Exit-Code 0 im sauberen Projekt. Treffer werden nie im Klartext ausgegeben. AK-STD.
- **Teststrategie:** Automatisch plus manuell: temporäre Datei `test_secret.txt` mit `password=abc` anlegen, Skript muss anschlagen, Datei danach löschen.
- **Status:** `[x]` – Scanner-Klasse + Tests (TDD), Scan-Skript mit Standard- und `--history`-Modus, Allowlist mit Begründungen. Alle 12 Tests grün, Standard-Scan und `--history`-Scan bestehen (Exit-Code 0), manuell geprüft: temporäre Datei mit Beispiel-Wert schlägt an und wird maskiert gemeldet. Doku in `tests/README.md` und Handbuch T04. Hinweis: Der Verlauf enthält alte Doku-Fassung und lokale Cline-Checkpoint-Refs mit harmlosen Treffern – dafür Allowlist-Einträge mit Begründung.

### T05 – Handbuch-Gerüst und GameConfig
- **Ziel:** Dokumentation für den Wiedereinstieg und zentrale Konfigurationsdatei anlegen.
- **Abhängigkeiten:** T01
- **Dateien:** `docs/handbuch/00_einstieg.md`, `docs/glossar.md`, `docs/aenderungsleitfaden.md`, `scripts/config/game_config.gd`
- **Schnittstelle:** `GameConfig` (`class_name GameConfig extends RefCounted`) nur mit Konstanten, jede mit Kommentar (Was, Einheit, Wirkung bei Änderung): `REFERENCE_SIZE = Vector2(1920, 1080)`, `MIN_WINDOW_SIZE = Vector2i(1280, 720)`, `TILE_SIZE = Vector2(128, 176)`, `CELL_SIZE = Vector2(64, 88)`, `LAYER_OFFSET = Vector2(-8, -8)`, `BOARD_FILL_RATIO = 0.95`, `HINT_DURATION = 3.0`, `GENERATOR_MAX_ATTEMPTS = 50`, `ANIMATION_DURATION = 0.2`. Weitere Konstanten kommen mit späteren Aufgaben dazu.
- **Schritte:** 1. `00_einstieg.md`: Projekt öffnen, Spiel starten, Tests starten, Git-Ablauf, Ordnerübersicht in einfachen Worten. 2. Glossar mit den ersten Begriffen (Stein, Paar, frei, Ebene, Layout, Theme, Match-Gruppe, Signal, Autoload). 3. Änderungsleitfaden als Tabelle "Ich möchte ... -> Datei/Konstante" (zunächst Steingröße, Hinweisdauer). 4. GameConfig.
- **Akzeptanzkriterien:** Ein Leser mit Programmierkenntnissen, aber ohne Godot-Erfahrung, kann nach `00_einstieg.md` Projekt öffnen, starten und Tests ausführen. Jede Konstante hat einen verständlichen Kommentar. AK-STD.
- **Teststrategie:** Anleitung selbst Schritt für Schritt durchgehen.
- **Status:** `[x]`
- **Notiz (T05):** Alle vier Dateien angelegt; GameConfig mit allen neun geforderten Konstanten (identische Namen und Werte wie in der Schnittstelle), jede mit Kommentar (Was, Einheit, Wirkung bei Änderung). Godot-4.8-Syntax für `const` mit Typangabe vorab per Context7 geprüft. Verifiziert: Projekt-Import ohne Fehler (Exit-Code 0), `game_config.gd` mit `--check-only` ohne Fehler/Warnungen, alle Tests bestehen (Exit-Code 0), Secret-Scan besteht (Exit-Code 0). Teststrategie umgesetzt: In `00_einstieg.md` dokumentierte Befehle (Import, Tests, Secret-Scan) selbst ausgeführt; "Spiel starten" ist bewusst als "noch nicht möglich (keine Szene bis T08)" dokumentiert – das Akzeptanzkriterium "starten" ist damit bis T08 sinngemäß nicht voll prüfbar. `00_einstieg.md`, `docs/glossar.md` und `docs/aenderungsleitfaden.md` enthalten keine chinesischen Zeichen und keine sensiblen Daten.

### T06 – GameLog und GameEvents (Autoloads)
- **Ziel:** Einheitliche Log-Ausgabe und ein Signalbus für Spielereignisse, damit spätere Erweiterungen (Statistik, Steam) nichts im Spielcode ändern müssen.
- **Abhängigkeiten:** T01
- **Dateien:** `autoload/game_log.gd`, `autoload/game_events.gd`, `project.godot` (Autoloads)
- **Schnittstelle:** `GameLog`: `info(msg: String)`, `warn(msg: String)` (nutzt `push_warning`), `error(msg: String)` (nutzt `push_error`), Präfixe `[INFO]`, `[WARN]`, `[ERROR]`. `GameEvents`: `signal game_started(layout_id: String, theme_id: String)`, `signal game_finished(result: Dictionary)`. Keine Logik.
- **Schritte:** 1. Skripte ohne `class_name`. 2. Autoloads eintragen. 3. Aufruf in der Hauptszene testen. 4. Handbuch: Was ist ein Autoload, was ist ein Signal.
- **Akzeptanzkriterien:** `GameLog.info("test")` erscheint mit Präfix in der Konsole. Beide Autoloads laden ohne Fehler. AK-STD.
- **Teststrategie:** Manuell in `_ready()` der Platzhalterszene.
- **Status:** `[x]`
- **Notiz (T06):** Beide Skripte ohne `class_name` angelegt (`extends Node`), in `project.godot` als Autoloads `GameLog` und `GameEvents` eingetragen (aktiviert, `*`-Präfix). Autoload-Syntax und `push_warning`/`push_error` vorher per Context7 für Godot 4.8 geprüft. Teststrategie sinngemäß umgesetzt: Die Platzhalterszene kommt erst mit T07, stattdessen Prüfung mit einer temporären Checkszene (nachher gelöscht, nicht committet): `GameLog.info` erschien mit Präfix `[INFO]` in der Konsole, `warn`/`error` als WARNING/ERROR mit Präfix, beide `GameEvents`-Signale wurden verbunden, ausgelöst und empfangen; Exit-Code 0, beide Autoloads ohne Fehler geladen. Alle 12 Tests bestehen (Exit-Code 0), Secret-Scan besteht (Exit-Code 0). Godot hat für die neuen Skripte `.uid`-Dateien erzeugt; wie bei den früheren Aufgaben mitcommittet. Handbuch-Abschnitt: `docs/handbuch/01_phase_1_setup.md`.

### T07 – SceneRouter und Platzhalterszenen
- **Ziel:** Szenenwechsel zwischen Hauptmenü, Spiel und Einstellungen.
- **Abhängigkeiten:** T06
- **Dateien:** `autoload/scene_router.gd`, `scenes/main_menu.tscn`, `scenes/game.tscn`, `scenes/settings_menu.tscn` (Platzhalter)
- **Schnittstelle:** `func go_to_main_menu() -> void`, `func go_to_game() -> void`, `func go_to_settings() -> void`. Szenenpfade als Konstanten.
- **Schritte:** 1. Autoload. 2. Platzhalterszenen mit Label und Zurück-Button. 3. Startszene = Hauptmenü.
- **Akzeptanzkriterien:** Zwischen den Szenen wechseln funktioniert ohne Fehler. AK-STD.
- **Teststrategie:** Manuell, 1920x1080.
- **Status:** `[x]`
- **Notiz (T07):** Autoload `SceneRouter` (`autoload/scene_router.gd`, ohne `class_name`) mit den drei Funktionen `go_to_main_menu()`, `go_to_game()`, `go_to_settings()` und den Pfad-Konstanten `SCENE_PATH_*`. Wichtiger Befund beim Testen: Ein Szenenwechsel direkt aus `_ready()` der Startszene wird von Godot 4.8 mit "Parent node is busy adding/removing children" abgelehnt; der Router ruft `change_scene_to_file` deshalb per `call_deferred` auf (per Context7-Check als korrektes Godot-4.8-Muster verifiziert, Fehler reproduziert und danach behoben). Drei Platzhalterszenen (`scenes/main_menu.tscn`, `scenes/game.tscn`, `scenes/settings_menu.tscn`) mit Label, Buttons und kleinen Skripten in `scripts/ui/`; `run/main_scene` = Hauptmenü; Autoload in `project.godot` eingetragen. Teststrategie sinngemäß umgesetzt (manuell, headless): temporärer Check-Autoload (nachher entfernt, nicht committet) wechselte Hauptmenü → Spiel → Einstellungen → Hauptmenü; alle drei Wechsel ohne Fehler (leere stderr, Bestätigungsmeldungen der Platzhalter-Skripte). Alle 12 Tests bestehen (Exit-Code 0), Secret-Scan besteht (Exit-Code 0). Godot hat `.uid`-Dateien für die neuen Skripte erzeugt; mitcommittet. Handbuch-Abschnitt: `docs/handbuch/01_phase_1_setup.md`.

### T08 – GameFrame, Hintergrund und Auflösungs-Testhilfe
- **Ziel:** Alle Inhalte liegen in einem festen 16:9-Spielbereich. Breitere Fenster (21:9, 32:9) zeigen nur zusätzlichen Hintergrund links und rechts, höhere (16:10) oben und unten. Das Spielfeld ändert sich dadurch nie.
- **Abhängigkeiten:** T05, T07
- **Dateien:** `scripts/view/frame_calculator.gd`, `scripts/ui/game_frame.gd`, `scripts/ui/background_view.gd`, `scripts/debug/resolution_tester.gd`, `scenes/debug/scale_test.tscn`, `autoload/scene_router.gd` (ändern), Platzhalterszenen aus T07 (ändern)
- **Schnittstelle:** `FrameCalculator` (RefCounted): `static func compute_frame_rect(window_size: Vector2, reference_size: Vector2, fill_ratio: float = 1.0) -> Rect2` (größtes Rechteck mit dem Seitenverhältnis von `reference_size`, das ins Fenster passt, um `fill_ratio` verkleinert – seit K26, gültig 0.5 bis 1.0, wird vorher begrenzt – und zentriert). Der Anteil kommt aus `GameConfig.FRAME_FILL_RATIO` (Startwert 0.85, K26). `GameFrame extends Control`: setzt bei `resized` des Elternknotens Position und Größe mit `FrameCalculator`. `BackgroundView extends Control`: füllt immer das ganze Fenster (Farbverlauf per `GradientTexture2D` im Code, Modus "Cover"), lädt optional `res://assets/backgrounds/background.png`, falls vorhanden. `SceneRouter` hält eine `BackgroundView` auf einer eigenen `CanvasLayer` hinter allen Szenen. Jede Szene hat als Wurzel ein `Control` (Vollbild) mit einem `GameFrame`-Kind, in das alle Inhalte kommen. `ResolutionTester`: nur bei `OS.is_debug_build()`, Tasten F1-F7 setzen 1280x720, 1920x1080, 1920x1200, 2560x1080, 3440x1440, 3840x2160, 3840x1080.
- **Schritte:** 1. Test für `FrameCalculator` (z. B. Fenster 2520x1080 -> Rect(300, 0, 1920, 1080); 1920x1200 -> Rect(0, 60, 1920, 1080); 1920x1080 -> Rect(0, 0, 1920, 1080)). 2. Rechenklasse. 3. GameFrame. 4. Hintergrund. 5. Tester und Testszene mit farbigem Rahmen im GameFrame. 6. Handbuch: Warum Spielbereich, wie Stretch Mode und GameFrame zusammenspielen.
- **Akzeptanzkriterien:** Bei allen F-Tasten-Größen füllt der Hintergrund das ganze Fenster, ohne schwarze Balken. Der farbige Rahmen im GameFrame hat in 21:9 und 32:9 dieselbe Größe und Position (relativ zur Höhe) wie in 16:9. Test für `FrameCalculator` besteht. AK-STD.
- **Teststrategie:** Automatisch für `FrameCalculator`, manuell in allen 7 Größen (Fokus 1920x1080 und 3440x1440).
- **Status:** `[x]`
- **Notiz (T08):** Tests zuerst (`tests/test_frame_calculator.gd`, 8 Testfälle inkl. der geforderten Beispiele 2520x1080 -> Rect(300,0,1920,1080), 1920x1200 -> Rect(0,60,1920,1080), 1920x1080 -> Rect(0,0,1920,1080); rot läuft gelassen, dann grün). Rechenklasse `FrameCalculator` (RefCounted, statisch, reine Mathematik, Godot-API-Berührung: keine), `GameFrame` (lauscht per Code auf `resized` der Wurzel, API `Control.resized`, `set_anchors_and_offsets_preset`, `PRESET_FULL_RECT` per Context7 für 4.8 geprüft) und `BackgroundView` (Vollbild-Anker, `GradientTexture2D` im Code, `TextureRect.STRETCH_KEEP_ASPECT_COVERED`, optionales `res://assets/backgrounds/background.png` via `ResourceLoader.exists()`). `SceneRouter` erzeugt den Hintergrund beim Start auf eigener `CanvasLayer` (Ebene -1), überlebt Szenenwechsel. Alle drei Platzhalterszenen umgebaut: Wurzel-Vollbild-Control + `GameFrame`-Kind, Inhalte im GameFrame. Testhilfe `scripts/debug/resolution_tester.gd` (nur bei `OS.is_debug_build()`; F1-F7 = 1280x720, 1920x1080, 1920x1200, 2560x1080, 3440x1440, 3840x2160, 3840x1080; `DisplayServer.window_set_size` per Context7-Check) mit Testszene `scenes/debug/scale_test.tscn` (farbiger Rahmen im GameFrame). Verifiziert: alle Tests bestanden (Exit-Code 0), beide Szenen headless geladen ohne Fehler (Exit-Code 0), Secret-Scan besteht. Manuelle Größen-Prüfung (F-Tasten) kann im headless-Agent nicht ersetzt werden; die Rechenlogik ist automatisch abgesichert, die Testszene liegt für die manuelle Prüfung bereit. Doku aktualisiert: Handbuch-Abschnitt T08, Glossar (7 neue Begriffe), Änderungsleitfaden, 00_einstieg (Startszene jetzt vorhanden).
