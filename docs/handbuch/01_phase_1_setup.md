# Handbuch – Phase 1: Projekt-Setup und Grundgerüst

Dieses Handbuch erklärt, was in Phase 1 gebaut wurde und wie man es ändert.
Einfache Sprache, mit Dateinamen und Funktionsnamen. Für den Einstieg siehe
später `00_einstieg.md` (wird in Aufgabe T05 angelegt).

## T01 – Projekt anlegen, Fenster- und Skalierungseinstellungen

### Was wurde gebaut
- `project.godot`: die Projektdatei von Godot. Sie heißt so und liegt im
  Hauptordner des Projekts. Darin stehen alle wichtigen Grundeinstellungen.
- Ordnerstruktur: alle Ordner aus `docs/spec/02_ordnerstruktur.md` wurden
  angelegt. Leere Ordner enthalten eine Datei `.gitkeep`, damit Git sie
  behalten darf (Git speichert sonst leere Ordner nicht).

### So funktioniert es (Schritt für Schritt)
1. Godot 4.8 starten und dann auf "Importieren" klicken.
2. Die Datei `project.godot` auswählen und öffnen.
3. Das Projekt öffnet ohne Fehler. Über "Projekt > Projekteinstellungen"
   sind die folgenden Werte sichtbar:
   - **Anzeige > Fenster > Viewport-Breite/-Höhe:** 1920 x 1080.
     Das ist die Referenzgröße, also die Größe des Spielfelds in 16:9.
   - **Anzeige > Fenster > Streckungsmodus:** `canvas_items`.
     Das Spielfeld wird scharf auf jede Fenstergröße skaliert.
   - **Anzeige > Fenster > Streckungsverhältnis:** `expand`.
     Breitere Fenster (21:9, 32:9) zeigen mehr Hintergrund statt schwarzer
     Balken. Das Spielfeld selbst bleibt unverändert.
   - **Rendering > Renderer > Rendering-Methode:** `gl_compatibility`
     (Compatibility). Der einfache Renderer, der auf alter Hardware läuft
     und für 2D-Spiele völlig ausreicht.
   - **Rendering > Texturen > Canvas-Texturen > Standard-Texturfilter:**
     `Linear Mipmap`. In der Datei steht dafür die Zahl `2`. Mipmap sorgen
     dafür, dass verkleinerte Steine scharf bleiben und nicht flimmern.

### Wo ändere ich was?
- Fenstergröße, Streckmodus, Renderer, Texturfilter:
  Datei `project.godot` (oder im Editor: Projekt > Projekteinstellungen).
- Die Zahl hinter `textures/canvas_textures/default_texture_filter` bedeutet:
  0 = Nearest, 1 = Linear, **2 = Linear Mipmap**, 3 = Nearest Mipmap.
  (Diese Zuordnung wurde direkt in Godot 4.8 nachgeprüft.)
- Spätere einstellbare Werte (Steingröße, Hinweisdauer usw.) kommen in
  Aufgabe T05 in `scripts/config/game_config.gd`.

### Typische Änderungen
- **Ich möchte ein größeres Startfenster:** `project.godot`, Werte
  `window/size/viewport_width` und `window/size/viewport_height` ändern.
  Achtung: 1920x1080 ist bewusst so, siehe Spezifikation `01_technik.md`.
- **Ich sehe schwarze Balken bei breitem Fenster:** Prüfen, ob
  `window/stretch/aspect="expand"` in `project.godot` steht.

### Begriffe
- **Viewport:** Die Zeichenfläche des Spiels in Pixeln (hier 1920x1080).
- **Stretch Mode / Streckmodus:** Wie das Spiel auf die tatsächliche
  Fenstergröße skaliert wird.
- **Renderer:** Das Programm, das die Grafik berechnet. "Compatibility" ist
  die einfachste und ältere Variante, gut für 2D.
- **Mipmap:** Verkleinerte Kopien einer Textur in mehreren Größen. Sie
  verhindern, dass kleine Texturen flimmern oder unscharf werden.
- **.gitkeep:** Eine leere Datei. Git ignoriert leere Ordner; mit dieser
  Datei bleibt der Ordner im Repository erhalten.
- **.gitkeep:** Eine leere Datei. Git ignoriert leere Ordner; mit dieser
  Datei bleibt der Ordner im Repository erhalten.

## T02 – Test-Runner-Gerüst

### Was wurde gebaut
- `tests/test_base.gd`: die Hilfsklasse `TestBase` für alle Tests. Sie
  stellt `assert_true()` und `assert_eq()` bereit und sammelt Fehler in der
  Liste `failures`.
- `tests/run_tests.gd`: der Runner. Er sucht alle Dateien `tests/test_*.gd`,
  ruft in jeder Datei alle Methoden mit Präfix `test_` auf und meldet pro
  Methode `PASS` oder `FAIL`.
- `tests/test_sanity.gd`: drei Beispieltests (Rechnen, Texte, Listen), die
  den Aufbau zeigen und den Runner selbst prüfen.
- `tests/README.md`: Kurzanleitung zum Starten und Erweitern der Tests.

### So starte ich die Tests
1. Einmalig vor dem ersten Lauf (baut den Cache für `class_name`-Klassen):
   `godot --headless --path . --import`
2. Dann (Windows): `godot.exe --headless --path . -s res://tests/run_tests.gd`
   oder (Linux): `godot --headless --path . -s res://tests/run_tests.gd`
3. Am Ende erscheint `PASS - alle Tests ok` (Exit-Code 0) oder
   `FAIL - mindestens ein Test hat Fehler` (Exit-Code 1). Der Exit-Code
   lässt sich z. B. für spätere Automatisierung auswerten.

### So baue ich einen neuen Test
1. Neue Datei `tests/test_thema.gd` anlegen (Name muss mit `test_` anfangen).
2. Erste Zeile: `extends TestBase`.
3. Pro Testfall eine Methode `func test_beschreibung() -> void:` mit
   `assert_true(...)` oder `assert_eq(...)`-Aufrufen. Der Runner findet sie
   automatisch; nirgends muss ein Name eingetragen werden.

### Wo ändere ich was?
- Neuer Testfall: neue `test_`-Methode in der passenden `test_*.gd`-Datei.
- Neue Prüf-Funktion (z. B. `assert_not_null`): in `tests/test_base.gd`.
- Suchlogik des Runners (welche Dateien es als Test erkennt):
  `tests/run_tests.gd`, Funktion `find_test_files()`.

### Wichtige Eigenheiten
- `test_base.gd` passt zwar auf das Muster `test_*.gd`, ist aber die
  Hilfsklasse und kein Test. Der Runner überspringt sie bewusst.
- Ein Test stoppt nicht beim ersten Fehler: alle Prüfungen einer Methode
  laufen durch, jeder Fehler bekommt eine eigene Meldung.
- Getestet wurde der Runner in beide Richtungen: mit nur funktionierenden
  Tests (PASS, Exit-Code 0) und mit einem absichtlich falschen Test
  (FAIL, Exit-Code 1). Der falsche Test wurde danach wieder entfernt.

### Begriffe
- **Headless:** Godot ohne Fenster starten. Schneller und auf Servern ohne
  Bildschirm möglich.
- **Exit-Code:** Die Nummer, mit der ein Programm endet. 0 bedeutet "alles
  gut", anything else "es gab ein Problem". Programme können den Exit-Code
  auslesen (z. B. um zu entscheiden, ob ein Build weitergeht).
- **Sanity-Test:** Ein kleiner Test, der zuerst prüft, ob die Grundeinstellungen
  (hier: der Runner selbst) überhaupt funktionieren.
- **`class_name`:** Macht eine GDScript-Klasse im ganzen Projekt unter einem
  Namen verfügbar, z. B. `TestBase`.

## T03 – Git-Regeln, `.clinerules` und `.gitignore`

### Was wurde gebaut
- `.clinerules`: die Regeln für den KI-Agenten. Sie schreibt vor, in
  Godot 4.8 (stable) zu entwickeln, die Godot-Doku vor jedem Godot-Code
  über das Context7-Werkzeug zu prüfen und veraltete Syntax zu vermeiden.
  Der Inhalt ist in der Spezifikation (`docs/spec/phase_1_setup.md`, T03)
  fest vorgegeben und wurde genau so übernommen.
- `.gitignore`: die Liste aller Dateien und Ordner, die Git NICHT ins
  Repository aufnehmen soll. Sie schützt zwei Dinge:
  1. Große oder maschinelle Dateien (z. B. den Godot-Cache `.godot/`)
     bleiben außen vor.
  2. Geheimnisse (Passwörter, Token, Schlüssel, lokale Steam-Konfiguration)
     können versehentlich nie hochgeladen werden.

### So funktioniert es (Schritt für Schritt)
1. Git fragt bei `git add .` oder `git status` für jede Datei: Ist sie in
   `.gitignore` gelistet? Trifft ein Muster zu, wird die Datei ignoriert
   und taucht nicht mehr als "untracked" auf.
2. Wichtig zu wissen: `.gitignore` wirkt nur für Dateien, die Git noch
   NICHT kennt. Schon einmal committete Dateien bleiben trotzdem im
   Repository, egal was in der Liste steht. Deshalb kommt die Liste so
   früh (vor dem ersten Commit von Code und Daten).
3. Die Muster aus `docs/spec/06_git_und_sicherheit.md` sind alle
   eingetragen. Bewusst FEHLT in der Liste: `.clinerules`, `Themes/`,
   `data/` und `docs/` – diese Inhalte gehören ins Repository.

### Wo ändere ich was?
- Neue Agentenregel: Datei `.clinerules` (Achtung: der Text ist in
  `docs/spec/phase_1_setup.md` (T03) festgelegt; Änderungen dort erst
  abstimmen).
- Etwas soll künftig nicht mehr mitcommittet werden: passendes Muster
  in `.gitignore` ergänzen, eine Zeile pro Muster, mit Kommentar für den
  Abschnitt.
- Ein bereits committetes Datei-Trotzdem-ignorbierens: nicht möglich mit
  `.gitignore` allein; zuerst aus der Version entfernen. Im Zweifel
  nachfragen, bevor daran gearbeitet wird.

### Typische Änderungen
- **Ich sehe plötzlich viele neue Dateien in `git status`:** Prüfen, ob
  `.gitignore` die Datei nicht ausnahmsweise braucht. Ein neuer Ordner
  mit Cache-Daten? Muster ergänzen.
- **Ein Dokument soll nicht hochgeladen werden:** Muster ergänzen und
  prüfen, ob die Datei schon im Repository ist (`git ls-files <Datei>`).

### Begriffe
- **.gitignore:** Textdatei mit Muster, die Git sagt, welche Dateien es
  bei `git add` und `git status` übersehen soll.
- **Muster:** Ein Eintrag in `.gitignore`. `*.log` ignoriert z. B. alle
  Dateien mit Endung `.log`, `.godot/` ignoriert den ganzen Ordner.
- **Untracked:** Eine Datei, die im Arbeitsordner liegt, aber von Git noch
  nie gespeichert (committet) wurde.
- **Secret** – Eine geheime Information (Passwort, API-Schlüssel, Token).
  Secrets gehören niemals in ein Repository, das geteilt oder veröffentlicht
- **Secret** – Eine geheime Information (Passwort, API-Schlüssel, Token).
  Secrets gehören niemals in ein Repository, das geteilt oder veröffentlicht
  wird.

## T04 – Secret-Scan-Skript

### Was wurde gebaut
- `tools/secret_scanner.gd`: Die Klasse `SecretScanner` mit zwei Prüf-
  Funktionen. `find_problems_in_text(...)` durchsucht einen Text Zeile für
  Zeile nach verdächtigen Mustern, `is_forbidden_file_name(...)` prüft, ob
  ein Dateiname auf einer Verbotsliste steht (z. B. `.env` oder Dateien mit
  Endung `.pem`).
- `tools/check_secrets.gd`: Der Start-Befehl für den Scan. Er fragt Git alle
  Projekt-Dateien ab, scannt jede Textdatei und beendet sich mit Exit-Code
  0 (alles ok) oder 1 (Funde oder Fehler).
- `tools/check_secrets_allowlist.txt`: Liste bekannter, harmloser Treffer
  (Doku und Testmaterial) mit Begründung. Nur der Pfad pro Zeile zählt.
- `tests/test_secret_scanner.gd`: Tests für den Scanner. Jeder Test zeigt
  ein Muster aus der Sicherheits-Doku: Beispiel-Treffer müssen gefunden,
  harmloser Text darf nicht gefunden werden.

### So starte ich den Secret-Scan
Im Projektordner (dort, wo `project.godot` liegt):

- **Windows:** `godot.exe --headless --path . -s res://tools/check_secrets.gd`
- **Linux:** `godot --headless --path . -s res://tools/check_secrets.gd`

Am Ende erscheint `Secret-Scan BESTANDEN` (Exit-Code 0) oder
`Secret-Scan FEHLGESCHLAGEN` mit einer Liste der Funde (Exit-Code 1).
Optional hängt man `-- --history` an: dann wird zusätzlich der gesamte
Git-Verlauf (`git log --all -p`) geprüft.

Wichtig: Gefundene Werte werden **nie im Klartext** ausgegeben. Gemeldet
wird nur Dateiname, Zeilennummer und Art des Musters.

Was der Scanner sucht (Details in `docs/spec/06_git_und_sicherheit.md`):
Zeilen mit Passwort- oder Token-Wörtern und einem Wert dahinter, Kopfzeilen
privater Schlüssel-Dateien, bekannte Token-Präfixe, steamcmd-Anmeldungen
mit Namen und absolute Pfade mit Benutzernamen. Dazu die Verbotsliste für
Dateinamen.

### Was tun bei einem Fund?
1. Nicht committen – der Exit-Code 1 blockiert den Commit-Gedanken von selbst.
2. Die gemeldete Datei ansehen und den Fund entfernen oder die Datei
   löschen.
3. Scan erneut ausführen, bis er besteht.
4. War trotzdem schon ein Commit mit Geheimnissen raus: sofort stoppen und
   den Auftraggeber informieren (siehe `docs/spec/06_git_und_sicherheit.md`).

### Wo ändere ich was?
- **Neues Suchmuster:** Konstante in `tools/secret_scanner.gd` ergänzen und
  in `_erstelle_muster_liste()` eintragen; passenden Test in
  `tests/test_secret_scanner.gd` ergänzen.
- **Neuer verbotener Dateiname:** `VERBOTENE_DATEINAME_MUTER` in
  `tools/secret_scanner.gd` ergänzen.
- **Harmloser Treffer in Doku/Test:** Eintrag in
  `tools/check_secrets_allowlist.txt` (Format: `pfad | Begruendung`).
  Neue Einträge nur mit Zustimmung des Auftraggebers.

### Begriffe
- **Scanner:** Ein Programm, das Texte automatisch nach verdächtigen
  Mustern durchsucht.
- **Muster (RegEx):** Eine Kurz-Schreibweise für „Text, der wie so aussieht".
  Der Scanner nutzt reguläre Ausdrücke, um zeilenweise Treffer zu finden.
- **Maskiert:** Ein Fund wird so angezeigt, dass der geheime Wert selbst
  nicht sichtbar wird – nur Datei, Zeile und Muster-Art.
- **Allowlist:** Eine Liste von Ausnahmen. Dateien darauf sind bekannte,
  harmlose Treffer (z. B. Beispiel-Trigger in der Doku).
- **Exit-Code:** Die Zahl, mit der ein Programm endet: 0 bedeutet Erfolg,
  alles andere bedeutet Fehler. Skripte und CI können daran erkennen, ob
  der Scan bestanden hat.
  wird.

## T06 – GameLog und GameEvents (Autoloads)

### Was wurde gebaut
- `autoload/game_log.gd`: das Log-Skript `GameLog`. Es hat drei Funktionen:
  `info()`, `warn()` und `error()`. Jede Meldung bekommt ein Präfix
  (`[INFO]`, `[WARN]`, `[ERROR]`), damit man in der Konsole sofort sieht,
  wie wichtig sie ist.
- `autoload/game_events.gd`: der Signal-Bus `GameEvents`. Hier stehen nur
  Signale (Benachrichtigungen) über Spielereignisse, aktuell
  `game_started` (Spiel beginnt) und `game_finished` (Spiel endet).
  Absichtlich ohne Logik.
- `project.godot`: neuer Abschnitt `[autoload]`. Dort sind beide Skripte
  als Autoloads eingetragen (Zeile beginnt mit `*` = aktiviert).

### Was ist ein Autoload?
Ein Autoload ist ein Skript, das beim Spielstart **einmalig** geladen wird
und immer im Hintergrund mitläuft – egal, welche Szene gerade sichtbar ist.
Godot erzeugt aus dem Skript automatisch einen Node. Im ganzen Spiel ist es
unter seinem Namen verfügbar: Man schreibt einfach `GameLog.info("...")`,
ohne die Datei einzubinden. Eingetragen wird ein Autoload in
`project.godot` (oder im Editor: Projekt > Projekteinstellungen >
Globals > Autoload). Autoload-Skripte müssen von `Node` erben und haben
keine `class_name`.

### Was ist ein Signal?
Ein Signal ist eine Godot-Benachrichtigung: "Etwas ist passiert!". Ein
Empfänger meldet (connect) eine Funktion an, ein Sender löst das Signal aus
(emit). Alle Empfänger werden aufgerufen. So bleiben Programme lose
verbunden: Das Spiel kennt zum Beispiel die spätere Statistik nicht
persönlich, die Statistik hört nur auf `GameEvents.game_finished`.

### So funktioniert es (Schritt für Schritt)
1. Spiel starten (oder Testskript laufen lassen). Godot lädt beide
   Autoloads aus `project.godot`, bevor irgendeine Szene startet.
2. Irgendwo im Spiel: `GameLog.info("Runde gestartet")` – in der Konsole
   erscheint `[INFO] Runde gestartet`.
3. `GameLog.warn("...")` und `GameLog.error("...")` melden als WARNING
   bzw. ERROR (Godot-Funktionen `push_warning` / `push_error`).
4. Ereignis senden: `GameEvents.game_started.emit("turtle", "Standard")`.
5. Ereignis empfangen: in der empfangenden Datei eine Funktion
   `func auf_spielstart(layout_id: String, theme_id: String) -> void:`
   anlegen und verbinden:
   `GameEvents.game_started.connect(auf_spielstart)`.

### Wo ändere ich was?
- **Präfixe der Meldungen ändern:** `autoload/game_log.gd`, Konstanten
  `PREFIX_INFO`, `PREFIX_WARN`, `PREFIX_ERROR`.
- **Neues Log-Level (z. B. DEBUG):** in `autoload/game_log.gd` nach dem
  Muster der vorhandenen Funktionen ergänzen.
- **Neues Spielereignis:** in `autoload/game_events.gd` eine neue Zeile
  `signal ...` nach dem Muster der vorhandenen ergänzen.
- **Autoloads ein-/ausschalten:** `project.godot`, Abschnitt `[autoload]`
  (`*` vor dem Pfad = aktiv).

### Typische Änderungen
- **Ich möchte eine Meldung anders formatiert sehen:** Präfix-Konstanten in
  `autoload/game_log.gd` anpassen.
- **Ein neues Modul (z. B. Statistik) soll auf Spielende reagieren:**
  Funktion mit passendem Dictionary-Parameter anlegen und in `_ready()` mit
  `GameEvents.game_finished.connect(...)` verbinden. Nichts am Spielcode
  ändern.

### Begriffe
- **Autoload:** Beim Start einmalig geladenes Hintergrund-Skript, im ganzen
  Spiel unter seinem Namen verfügbar (siehe oben).
- **Signal-Bus:** Eine zentrale Stelle (hier `GameEvents`), an der
  Ereignisse nur "ausgerufen" werden. Empfänger hören von selbst hin.
- **emit / connect:** `emit` löst ein Signal aus, `connect` meldet eine
  Funktion als Empfänger an.
- **Dictionary:** Eine Tabelle aus Schlüssel und Wert, z. B.
  `{"won": true}`. Wird für `game_finished` als Ergebnis-Daten benutzt.

## T07 – SceneRouter und Platzhalterszenen

### Was wurde gebaut
- `autoload/scene_router.gd`: der Szenenwechsel-Autoload `SceneRouter`. Er
  hat drei Funktionen: `go_to_main_menu()`, `go_to_game()` und
  `go_to_settings()`. Die Szenenpfade stehen als Konstanten
  (`SCENE_PATH_MAIN_MENU`, `SCENE_PATH_GAME`, `SCENE_PATH_SETTINGS`) oben
  in der Datei.
- `scenes/main_menu.tscn`, `scenes/game.tscn`, `scenes/settings_menu.tscn`:
  drei Platzhalterszenen. Jede zeigt einen zentrierten Text (Label) und
  Buttons. Das Hauptmenü hat "Spiel starten" und "Einstellungen", die
  beiden anderen einen "Zurück zum Hauptmenü"-Button.
- `scripts/ui/main_menu.gd`, `scripts/ui/game_placeholder.gd`,
  `scripts/ui/settings_placeholder.gd`: die kleinen Skripte der Szenen. Sie
  verbinden die Buttons mit dem SceneRouter und melden beim Laden eine
  Log-Zeile (hilfreich beim Testen).
- `project.godot`: zwei neue Einträge. `run/main_scene` legt fest, dass das
  Spiel im Hauptmenü startet, und im Abschnitt `[autoload]` steht jetzt
  auch `SceneRouter`.

### So funktioniert es (Schritt für Schritt)
1. Spiel starten: Godot lädt die Autoloads (inkl. `SceneRouter`) und dann
   die Startszene `scenes/main_menu.tscn` (eingestellt über
   `run/main_scene` in `project.godot`).
2. Klick auf einen Button: Das Signal "pressed" des Buttons ist in der
   Szene (.tscn) mit einer `_on_...`-Funktion des Szenen-Skripts verbunden.
3. Die Funktion ruft z. B. `SceneRouter.go_to_game()` auf.
4. Der SceneRouter wechselt die Szene mit
   `get_tree().change_scene_to_file(...)`. Der Wechsel ist verschoben
   (`call_deferred`), damit er nie mitten im Aufbau einer Szene passiert –
   das wäre ein Godot-Fehler.
5. Gelingt der Wechsel nicht, meldet der SceneRouter einen Fehler über
   `GameLog.error(...)`.

### Wo ändere ich was?
- **Wohin ein Button führt:** das passende Szenen-Skript in `scripts/ui/`,
  Funktion `_on_..._button_pressed()`.
- **Szenenpfade:** `autoload/scene_router.gd`, Konstanten `SCENE_PATH_...`.
- **Texte und Layout der Platzhalter:** die .tscn-Dateien in `scenes/`
  (Label-Text, Button-Text).
- **Welche Szene beim Start erscheint:** `project.godot`,
  `run/main_scene`.
- **Eine neue Szene ergänzen:** neue .tscn in `scenes/`, im SceneRouter
  eine neue Konstante und eine neue `go_to_...`-Funktion nach dem Muster.

### Typische Änderungen
- **Ich möchte eine neue Szene (z. B. Hilfebildschirm):** Datei
  `scenes/hilfe.tscn` anlegen (Kopie einer vorhandenen Platzhalterszene
  ist ein guter Startpunkt), im SceneRouter `SCENE_PATH_HILFE` und
  `go_to_hilfe()` ergänzen, in der Quellszene einen Button verbinden.
- **Ein Button soll etwas anderes tun:** die `_on_...`-Funktion in
  `scripts/ui/main_menu.gd` (oder dem jeweiligen Szenen-Skript) anpassen.

### Begriffe
- **Szene (.tscn):** Eine Datei mit allen Knoten (Nodes) eines Bildschirms,
  z. B. das Hauptmenü.
- **Startszene (main scene):** Die Szene, die beim Spielstart zuerst
  geladen wird. Hier: `scenes/main_menu.tscn`.
- **Platzhalterszene:** Eine vorübergehende Szene mit nur Text und Buttons.
  Sie markiert, wo später der echte Inhalt kommt.
- **Szenenwechsel:** Die aktuelle Szene wird durch eine andere ersetzt
  (`change_scene_to_file`). Der Inhalt der alten Szene verwirft dabei.
- **`call_deferred`:** Führt einen Aufruf erst am Ende des aktuellen
  Bildes aus. Wichtig bei Szenenwechseln, die aus `_ready()` kommen können.
- **`_ready()`:** Godot-Funktion, die einmal aufgerufen wird, wenn ein Knoten
  und seine Kinder bereit sind (Szene vollständig geladen).

## T08 – GameFrame, Hintergrund und Auflösungs-Testhilfe

### Was wurde gebaut
- `scripts/view/frame_calculator.gd`: die Rechenklasse `FrameCalculator`.
  Eine einzige statische Funktion `compute_frame_rect(fenster_groesse,
  referenz_groesse, fill_ratio)` rechnet das größte 16:9-Rechteck aus, das
  ins Fenster passt, verkleinert es optional um `fill_ratio` (K26) und
  zentriert es. Sie tut nur Mathematik, keine Grafik.
- Wo stelle ich die Größe des Spielbereichs ein? In
  `scripts/config/game_config.gd`: `FRAME_FILL_RATIO` (seit K26, Startwert
  0.85). Er sagt, wie viel Prozent des größten möglichen 16:9-Rechtecks der
  Spielbereich nutzen darf: 1.0 = volle Größe wie früher, kleiner (z. B.
  0.85) = der Spielbereich wird etwas kleiner und mittig gesetzt, der
  Hintergrund bleibt rundherum sichtbar. Gültiger Bereich 0.5 bis 1.0;
  ungültige Werte werden automatisch auf diesen Bereich begrenzt.
- `scripts/ui/game_frame.gd`: das Control `GameFrame`. Es lauscht auf
  `resized` der Szenen-Wurzel und setzt bei jeder Fensteränderung Position
  und Größe auf das Ergebnis von `FrameCalculator`. Alle Spielinhalte
  liegen als Kinder dieses Control und sind damit unabhängig vom
  Seitenverhältnis des Fensters.
- `scripts/ui/background_view.gd`: das Control `BackgroundView`. Es füllt
  immer das ganze Fenster (Vollbild-Anker) und zeigt einen dezenten
  Farbverlauf, der im Code per `GradientTexture2D` erzeugt wird. Liegt
  später eine Datei `assets/backgrounds/background.png`, wird sie
  automatisch stattdessen genommen (Modus "Cover").
- `autoload/scene_router.gd` (geändert): Der SceneRouter erzeugt beim Start
  eine `BackgroundView` auf einer eigenen `CanvasLayer` mit der
  Ebenen-Nummer -1. Der Hintergrund liegt damit hinter allen Szenen und
  überlebt jeden Szenenwechsel.
- `scenes/main_menu.tscn`, `scenes/game.tscn`, `scenes/settings_menu.tscn`
  (geändert): Jede Platzhalterszene hat jetzt als Wurzel ein Vollbild-
  Control mit einem `GameFrame`-Kind; die Inhalte (Labels, Buttons) liegen
  im GameFrame.
- `scripts/debug/resolution_tester.gd` und `scenes/debug/scale_test.tscn`:
  die Auflösungs-Testhilfe (nur im Debug-Build). F1 bis F7 setzen sieben
  Fenstergrößen; eine Beschriftung zeigt die aktuelle Größe.
- `tests/test_frame_calculator.gd`: die Tests für die Rechenklasse.

### Warum ein Spielbereich (GameFrame)?
Das Spielfeld ist immer 16:9 (`GameConfig.REFERENCE_SIZE` = 1920x1080).
Ein Monitor kann aber 16:10 (1920x1200) oder 21:9 (3440x1440) sein. Ohne
Sonderbehandlung entstünden zwei Übel: Verzerrung (Ränder gestreckt) oder
schwarze Balken (Ränder leer). Die Lösung dieses Projekts:
1. Der Stretch Mode `expand` in `project.godot` vergrößert die sichtbare
   Fläche immer auf die echte Fenstergröße. Godot rechnet also nie selbst
   um, das Spiel sieht die ganze Fensterbreite.
2. `GameFrame` rechnet selbst das größte 16:9-Rechteck im Fenster,
   verkleinert es um `GameConfig.FRAME_FILL_RATIO` (seit K26: 0.85, also
   85 Prozent) und setzt sich zentriert hinein. Der Inhalt bleibt überall
   gleich groß und unverzerrt; der Hintergrund bleibt rundherum sichtbar.
3. `BackgroundView` füllt den restlichen Rand (bei 21:9 links und rechts,
   bei 16:10 oben und unten) mit dem Hintergrund. Nie schwarze Balken.

### So funktioniert es (Schritt für Schritt)
1. Fenstergroesse aendert sich: Die Szenen-Wurzel (ein Control) wird neu
   dimensioniert und loest ihr `resized`-Signal aus.
2. `GameFrame._on_eltern_resized()` wird aufgerufen und rechnet mit
   `FrameCalculator.compute_frame_rect(fenster_groesse,
   GameConfig.REFERENCE_SIZE, GameConfig.FRAME_FILL_RATIO)`.
3. Das Ergebnis ist ein `Rect2`: Position + Groesse des zentrierten
   16:9-Rechtecks. GameFrame setzt genau diese Werte.
4. Der Hintergrund steht auf einer eigenen `CanvasLayer` (Ebene -1) des
   SceneRouters und wird nie vom Szenenwechsel beruehrt.

### Die Testhilfe so benutzen
1. Die Testszene starten: im Editor `scenes/debug/scale_test.tscn` oeffnen
   und mit F6 (Szene laufen lassen) starten – oder per Befehl:
   `godot.exe --path . res://scenes/debug/scale_test.tscn`.
2. F1 bis F7 setzen die Fenstergrößen: F1 = 1280x720, F2 = 1920x1080,
   F3 = 1920x1200, F4 = 2560x1080, F5 = 3440x1440, F6 = 3840x2160,
   F7 = 3840x1080.
3. Prüfpunkte: Der Farbverlauf füllt in jeder Größe das ganze Fenster
   (keine schwarzen Balken). Der grüne Rahmen (der GameFrame) hat in
   21:9 (F4, F5) und 32:9 (F7) dieselbe Größe wie in 16:9 (F2); nur der
   sichtbare Hintergrund links/rechts wächst.
4. Die Testhilfe läuft nur im Debug-Build (`OS.is_debug_build()`); in
   exportierten Spielen sind die Tasten inaktiv.

### Wo ändere ich was?
- **Die Rechenregel (welches Rechteck, zentriert):** zuerst der Test
  `tests/test_frame_calculator.gd`, dann
  `scripts/view/frame_calculator.gd`.
- **Die Farben des Hintergrunds:** `scripts/ui/background_view.gd`,
  Methode `_verlauf_erzeugen()`.
- **Ein eigenes Hintergrund-Bild:** Datei als
  `assets/backgrounds/background.png` ablegen; nichts zu ändern.
- **Die Fenstergrößen der Testhilfe:** `scripts/debug/resolution_tester.gd`,
  Liste `TEST_GROESSEN`.
- **Die Referenzgröße des Spielfelds:** `GameConfig.REFERENCE_SIZE` in
  `scripts/config/game_config.gd` (gemeinsam mit den Fenstereinstellungen
  in `project.godot` abstimmen).

### Begriffe
- **Seitenverhältnis (Aspect Ratio):** Das Verhältnis von Breite zu Höhe,
  z. B. 16:9 = 1920/1080. 21:9 ist ein breiteres Format.
- **GameFrame (Spielbereich):** Das Control, in dem alle Spielinhalte
  liegen. Es ist immer im 16:9-Seitenverhältnis und im Fenster zentriert.
- **Cover:** Bild-Skalierungsmodus: Das Bild wird so groß skaliert, dass
  es die Fläche komplett füllt; überstehende Ränder werden abgeschnitten
  (ohne Verzerrung). Godot: `STRETCH_KEEP_ASPECT_COVERED`.
- **CanvasLayer:** Eine zusätzliche Zeichenebene in Godot. Kleine
  Ebenen-Nummern liegen weiter hinten. Der Hintergrund liegt auf Ebene -1.
- **GradientTexture2D:** Eine Textur, die Godot aus einem Farbverlauf
  (Gradient) in Pixeln erzeugt – hier für den Hintergrund.