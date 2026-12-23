# Phase 2 – Spiellogik (ohne Grafik, mit automatischen Tests)
Gilt für alle Aufgaben: AK-STD. Logik-Code nutzt keine Nodes und keine Autoloads. **Test zuerst schreiben, dann umsetzen.** Diese Phase ist der beste Einstieg zum Wiederlernen: Der Code ist reine Logik, besonders einfach geschrieben und Schritt für Schritt kommentiert (Regeln aus `03_konventionen.md`). Zahlen und Grenzwerte (z. B. Versuche des Generators) stehen in `GameConfig`.

### T09 – Steinarten (TileKinds) und Tile
- **Ziel:** Alle 42 Steinarten, Match-Gruppen und die Datenklasse für einen Stein.
- **Abhängigkeiten:** T02
- **Dateien:** `scripts/logic/tile_kinds.gd`, `scripts/logic/tile.gd`, `tests/test_tile_kinds.gd`
- **Schnittstelle:** `TileKinds`: `static func all_kinds() -> Array[StringName]` (42), `static func copies_of(kind: StringName) -> int` (4 oder 1), `static func match_group(kind: StringName) -> StringName`, `static func is_valid_kind(kind: StringName) -> bool`. `Tile`: Felder laut `04`, `func position_key() -> Vector3i`.
- **Schritte:** 1. Test. 2. Konstanten und Funktionen. 3. Tile.
- **Akzeptanzkriterien:** 42 eindeutige IDs. `match_group(&"flower_3") == &"flower"`, `season_*` analog, `bamboo_3` bleibt `bamboo_3`. AK-STD.
- **Teststrategie:** Automatisch (`test_tile_kinds.gd`).
- **Status:** `[x]` – erledigt. Notiz: Die Exemplar-Zahlen (4 bzw. 1) liegen als `COPIES_OF_NORMAL_KIND` / `COPIES_OF_SINGLE_KIND` in `GameConfig` (regelkonform: einstellbare Werte in GameConfig). Handbuch-Abschnitt in `docs/handbuch/02_phase_2_logik.md` neu angelegt.

### T10 – Paarungsregel tiles_match
- **Ziel:** Regel, wann zwei Steine ein Paar bilden.
- **Abhängigkeiten:** T09
- **Dateien:** `scripts/logic/match_rules.gd`, `tests/test_match_rules.gd`
- **Schnittstelle:** `static func tiles_match(a: Tile, b: Tile) -> bool`
- **Schritte:** 1. Test mit Tabelle. 2. Umsetzung wie Beispiel in `03`.
- **Akzeptanzkriterien:** Gleiche ID true. `character_3` und `character_4` false. `flower_1`/`flower_4` true. `season_2`/`flower_2` false. `dragon_red`/`dragon_green` false. Derselbe Stein zweimal false. AK-STD.
- **Teststrategie:** Automatisch.
- **Status:** `[x]` – erledigt. Notiz: Zusätzlich beschlossen (nicht in den Akzeptanzkriterien, aber sinnvoll): Steine OHNE Art (`kind == &""`) bilden kein Paar – leere Steine sind nur vorbereitete Positionen. Die Regel ist richtungsunabhängig (a/b und b/a gleich), das prüft die Test-Tabelle mit 14 Fällen. Godot musste nach dem Anlegen von `class_name MatchRules` einmal headless im Editor-Modus gescannt werden, damit der Test-Runner die neue Klasse kennt.

### T11 – Steinsatz-Fabrik
- **Ziel:** Liste aller 144 Steinarten und 72 Paare.
- **Abhängigkeiten:** T09
- **Dateien:** `scripts/logic/tile_set_factory.gd`, `tests/test_tile_set_factory.gd`
- **Schnittstelle:** `static func create_kind_list() -> Array[StringName]` (144 Einträge), `static func create_pairs(rng: RandomNumberGenerator) -> Array` (72 Einträge, je `[kind_a, kind_b]`, Blumen und Jahreszeiten zufällig untereinander gepaart, Reihenfolge gemischt).
- **Schritte:** 1. Test. 2. Umsetzung.
- **Akzeptanzkriterien:** 144 Steine, jede normale ID genau 4x, Blumen/Jahreszeiten je 1x. 72 Paare, bei jedem gilt gleiche Match-Gruppe. Gleiche Seeds liefern gleiche Ergebnisse. AK-STD.
- **Teststrategie:** Automatisch (`test_tile_set_factory.gd`).
- **Status:** `[x]` – erledigt. Notiz: Godot 4.8 hat fuer `RandomNumberGenerator` keine eingebaute Misch-Funktion (es gibt kein `shuffle_array`; `Array.shuffle()` benutzt den globalen Zufalls-Seed und waere damit nicht reproduzierbar). Deshalb eigenstaendiger Fisher-Yates-Mischschritt `_mische_mit_rng()` in `tile_set_factory.gd`, angetrieben vom uebergebenen Generator. Zusaetzlich der Test-Runner (`tests/run_tests.gd`) gehaertet: `load()` liefert bei Uebersetzungs-Fehlern trotzdem ein GDScript-Objekt, und `script.new()` muesste dann stillschweigend fehlschlagen – der Runner haette faelschlich "PASS" gemeldet. Pruefung per `can_instantiate()` und `null`-Checks ergaenzt (waehrend T11 aufgefallen, als die erste Fabrik-Version Parse-Fehler hatte).

### T12 – Layout laden und validieren
- **Ziel:** JSON-Layouts parsen und prüfen.
- **Abhängigkeiten:** T02
- **Dateien:** `scripts/logic/layout_data.gd`, `scripts/logic/layout_loader.gd`, `tests/test_layout_loader.gd`
- **Schnittstelle:** `LayoutData`: `id: String`, `display_name: String`, `cols: int`, `rows: int`, `positions: Array[Vector3i]`. `LayoutLoader`: `static func parse(json_text: String) -> LayoutData` (null bei Fehler), `static func load_from_file(path: String) -> LayoutData`, `static func validate(data: LayoutData) -> Array[String]` (leer = gültig). Regeln siehe `04`.
- **Schritte:** 1. Tests mit Inline-JSON-Strings (gültig, ungerade Anzahl, Überlappung, schwebender Stein, falsche Version, kaputtes JSON). 2. Umsetzung.
- **Akzeptanzkriterien:** Jeder Fehlerfall liefert eine verständliche Fehlermeldung, kein Absturz. AK-STD.
- **Teststrategie:** Automatisch.
- **Status:** `[x]` – erledigt. Notiz: Godot 4.8 musste nach dem Anlegen der neuen `class_name`-Klassen (`LayoutData`, `LayoutLoader`) einmal headless im Editor-Modus gescannt werden (`--headless --editor --quit`), damit der Test-Runner die Klassen kennt. Zwei Bugs beim ersten Testlauf gefunden und behoben: (1) `validate` prüfte bei schwebenden Steinen die falsche Position (der Stein selbst statt des Platzes direkt darunter), (2) das Test-Layout `JSON_SCHWEBEND` enthielt versehentlich Auflage unter dem "schwebenden" Stein.

### T13 – Turtle-Layout als JSON
- **Ziel:** `turtle.json` mit 144 Steinen.
- **Abhängigkeiten:** T12
- **Dateien:** `tools/generate_turtle_layout.gd`, `data/layouts/turtle.json`, `tests/test_turtle_layout.gd`
- **Schnittstelle:** Generator (`extends SceneTree`) erzeugt die Datei nach der Tabelle in `04`.
- **Schritte:** 1. Generatorskript schreiben und ausführen (`godot --headless --path . -s res://tools/generate_turtle_layout.gd`). 2. Test schreiben.
- **Akzeptanzkriterien:** Datei lädt, `validate()` ist leer, 144 Steine, Ebenen 87/36/16/4/1. AK-STD.
- **Teststrategie:** Automatisch.
- **Status:** `[x]` – erledigt. Notiz: Der Generator `tools/generate_turtle_layout.gd` (`godot --headless --path . -s res://tools/generate_turtle_layout.gd`) erzeugt `data/layouts/turtle.json` aus der Turtle-Tabelle in `04_datenmodelle.md`, validiert sein Ergebnis mit `LayoutLoader.validate()` und verweigert das Schreiben bei Fehlern (144 Steine, Ebenen 87/36/16/4/1). Dabei wurden die Regeln 4/5 aus `04_datenmodelle.md` wie dort beschrieben angewendet: Ueberlappung = `abs(dx)<2 UND abs(dy)<2` (die Seiten-Steine (26,7)/(28,7) bleiben gueltig) und Auflage = "irgendeine Ueberlappung mit einem Stein der Ebene darunter" (die halbversetzt liegenden oberen Ebenen 1-4; mit der strengen Regel "exakt direkt darunter" waeren alle 21 Ober-Steine schwebend). Das T12-`validate()` pruefte die Auflage noch als exakt gleiche Position; es nutzt jetzt die neue Methode `LayoutData.ueberlappend()` (einzige Implementierung von Regel 4, auch fuer T14 vorgesehen). Zwei neue Tests in `test_layout_loader.gd`: Halbversatz ist gueltig, reiner Kantenkontakt (genau 2 Halbfelder Abstand) wird als Schweben abgelehnt. Der Test-Runner hat keinen `before()`-Hook, deshalb laedt `test_turtle_layout.gd` das Layout ueber einen Lazy-Helfer.

### T14 – Board: Positionssuche und is_tile_free
- **Ziel:** Brett mit Steinen und der Regel "frei".
- **Abhängigkeiten:** T09, T12
- **Dateien:** `scripts/logic/board.gd`, `tests/test_board.gd`
- **Schnittstelle:** siehe `05` (Board). `setup(positions)` legt Tiles ohne Art an und füllt das Dictionary.
- **Schritte:** 1. Tests mit Mini-Layouts. 2. `get_tile_at`, `is_tile_free` mit Regeln aus `04`, `get_free_tiles`, `remaining_count`.
- **Akzeptanzkriterien:** Einzelner Stein frei. Von oben bedeckter Stein nicht frei (auch bei halbem Versatz, z. B. dy=1). Stein mit Nachbarn links und rechts blockiert. Eine freie Seite genügt. Entfernte Steine blockieren nicht mehr. Im Turtle-Start sind genau die erwarteten Steine frei (mindestens die beiden Seitensteine links und rechts). AK-STD.
- **Teststrategie:** Automatisch.
- **Status:** `[x]` – erledigt. Notiz: `Board` in `scripts/logic/board.gd` mit `setup()`, `get_tile_at()` (Dictionary-Nachschlag in O(1) ueber `Tile.position_key()`), `is_tile_free()` (Regeln aus `04_datenmodelle.md`: bedeckt = Versatz -1..1 auf Ebene z+1; links/rechts = x-Versatz +-2 mit y-Versatz -1..1; eine freie Seite genuegt), `get_free_tiles()` und `remaining_count()`. Abweichung zur Schnittstelle in `05`: `remove_pair()`/`restore_pair()` fehlen absichtlich – laut Phasendatei sind sie T16. 8 Tests in `tests/test_board.gd`, darunter ein Turtle-Startzustand-Test mit den 26 erwarteten freien Steinen. `setup()` legt Tiles mit leerem `kind` an – die Artverteilung kommt mit T15.

### T15 – Lösbare Verteilung (BoardGenerator)
- **Ziel:** Steinarten so verteilen, dass das Brett garantiert lösbar ist.
- **Abhängigkeiten:** T11, T14
- **Dateien:** `scripts/logic/board_generator.gd`, `tests/test_board_generator.gd`
- **Schnittstelle:** `static var last_solution: Array` (Paare in Abräumreihenfolge). `static func assign_kinds(board: Board, pairs: Array, rng: RandomNumberGenerator) -> bool` und `static func generate(layout: LayoutData, seed_value: int) -> Board`.
- **Algorithmus (rückwärts):** Solange nicht entfernte Positionen existieren: freie Positionen holen, zwei zufällige wählen, das nächste Paar aus `pairs` zuweisen, beide vorübergehend als entfernt markieren, Paar in `last_solution` speichern. Gibt es weniger als zwei freie Positionen: Abbruch (false). Am Ende die vorübergehend entfernten Steine zurücksetzen. `generate` versucht bei Fehlschlag mit abgeleitetem Seed erneut (max. `MAX_ATTEMPTS = 50`).
- **Schritte:** 1. Test (Replay der `last_solution`). 2. Umsetzung.
- **Akzeptanzkriterien:** Für 200 verschiedene Seeds auf dem Turtle-Layout: alle 144 Steine haben eine Art, Replay der Lösung entfernt jedes Paar legal (beide frei, `tiles_match`) bis das Brett leer ist. Gleicher Seed gleiches Brett. AK-STD.
- **Teststrategie:** Automatisch.
- **Status:** `[x]` – erledigt. Notiz: `BoardGenerator` in
`scripts/logic/board_generator.gd` mit `assign_kinds()` (Rückwärts-Verfahren: freie
Steine holen, zwei zufällige wählen, nächstes Paar zuweisen, beide vorübergehend als
entfernt markieren, Paar in `last_solution` merken; bei weniger als zwei freien Steinen
Abbruch mit `false` und Zurücksetzen) und `generate()` (bis `GENERATOR_MAX_ATTEMPTS`
Versuche mit abgeleitetem Seed `seed_value + Versuch`). 5 Tests in
`tests/test_board_generator.gd`, darunter die Abnahme: 200 Seeds auf dem Turtle-Layout,
jedes Brett hat 144 Arten und das Replay der `last_solution` räumt jedes Paar legal ab
(`is_tile_free` + `tiles_match`), bis das Brett leer ist. Neuer Fund beim Testen: Neue
`class_name`-Dateien werden erst nach einem `--editor --quit`-Import im
Global-Class-Cache registriert, sonst "Parse error" im Test-Runner.

### T16 – Paar entfernen, Verlauf, Undo
- **Ziel:** Züge ausführen und rückgängig machen.
- **Abhängigkeiten:** T14
- **Dateien:** `scripts/logic/move_history.gd`, `scripts/logic/board.gd` (ändern), `tests/test_move_history.gd`
- **Schnittstelle:** `MoveHistory`: `push(a: Tile, b: Tile) -> void`, `pop() -> Array` (leer wenn nichts da), `is_empty() -> bool`, `size() -> int`, `clear() -> void`. Board: `remove_pair(a, b)`, `restore_pair(a, b)`.
- **Schritte:** 1. Tests. 2. Umsetzung.
- **Akzeptanzkriterien:** Nach Entfernen werden verdeckte Steine frei. Nach Wiederherstellen ist der Zustand identisch zu vorher. `pop()` auf leerem Verlauf liefert leeres Array. AK-STD.
- **Teststrategie:** Automatisch.
- **Status:** `[x]` – erledigt. Notiz: `MoveHistory` in `scripts/logic/move_history.gd` mit `push(a, b)`, `pop()` (leeres Array wenn nichts da), `is_empty()`, `size()`, `clear()` – genau die Schnittstelle aus der Spezifikation. Der eigentliche Undo-Button kommt mit T19/T20 (GameSession): `verlauf.pop()` + `Board.restore_pair(a, b)`. `Board.remove_pair(a, b)` und `restore_pair(a, b)` in `scripts/logic/board.gd`; beide ignorieren null/Steine, die nicht am Brett stehen. 7 Tests in `tests/test_move_history.gd`, darunter die Abnahmekriterien: verdeckte Steine werden nach dem Entfernen frei, und nach `restore_pair()` ist das Brett zustandsidentisch (frei-Regel, `remaining_count`).

### T17 – Hinweis-Logik (HintFinder)
- **Ziel:** Mögliche Paare finden.
- **Abhängigkeiten:** T10, T14
- **Dateien:** `scripts/logic/hint_finder.gd`, `tests/test_hint_finder.gd`
- **Schnittstelle:** `static func find_all_pairs(board: Board) -> Array[Array]` (jedes Element `[Tile, Tile]`, jedes Paar nur einmal), `static func find_hint(board: Board, rng: RandomNumberGenerator) -> Array` (leer wenn keins), `static func has_move(board: Board) -> bool`.
- **Schritte:** 1. Tests mit präparierten Brettern. 2. Freie Steine nach Match-Gruppe gruppieren, Kombinationen bilden.
- **Akzeptanzkriterien:** 4 freie gleiche Steine ergeben 6 Paare. Blumen untereinander werden gefunden. Kein Paar: leere Liste, `has_move` false. AK-STD.
- **Teststrategie:** Automatisch.
- **Status:** `[x]` – erledigt. Notiz: `HintFinder` in `scripts/logic/hint_finder.gd` mit genau der Schnittstelle aus der Spezifikation: `find_all_pairs(board)` (freie Steine via `Board.get_free_tiles()`, Gruppierung per `TileKinds.match_group()`, dann alle Zweier-Kombinationen pro Gruppe – 4 gleiche Steine ergeben 6 Paare, Blumen/Jahreszeiten matchen untereinander), `find_hint(board, rng)` (Zufalls-Paar, nur aus dem übergebenen seeded `RandomNumberGenerator`, leer wenn keins möglich) und `has_move(board)`. Steine ohne Art werden übersprungen. 11 Tests in `tests/test_hint_finder.gd`, darunter alle Abnahmekriterien: 4 gleiche freie Steine = 6 Paare, Blumen untereinander gefunden, ohne Paar leere Liste + `has_move` false, und Hinweis-Reproduzierbarkeit bei gleichem Seed. Neuer Fund beim Testen: Eine Testreihe mit Steinen im Abstand 2 blockiert einander auf beiden Seiten (Regel T14) – für "viele Paare" müssen die Steine weit auseinander.

### T18 – Mischen (Shuffler)
- **Ziel:** Verbleibende Steine neu verteilen, Lösbarkeit erhalten.
- **Abhängigkeiten:** T15, T17
- **Dateien:** `scripts/logic/shuffler.gd`, `tests/test_shuffler.gd`
- **Schnittstelle:** `static func shuffle(board: Board, rng: RandomNumberGenerator) -> bool` (false, wenn weniger als 2 Steine übrig).
- **Algorithmus:** Verbleibende Arten sammeln, nach Match-Gruppe zu Paaren bilden, `BoardGenerator.assign_kinds` nur auf den verbleibenden Positionen anwenden (Lösbarkeit bleibt garantiert).
- **Schritte:** 1. Tests. 2. Umsetzung.
- **Akzeptanzkriterien:** Vielfachmenge der Arten vor und nach dem Mischen gleich. Entfernte Steine unverändert. Danach existiert mindestens ein Zug, und `last_solution` löst das Restbrett vollständig. AK-STD.
- **Teststrategie:** Automatisch (mehrere Seeds, mehrere Spielstände).
- **Status:** `[x]` – erledigt. Notiz: `Shuffler` in `scripts/logic/shuffler.gd`: `shuffle(board, rng)` sammelt die liegenden Steine, bildet nach Match-Gruppe (`TileKinds.match_group()`, Regel T10) eine Paar-Liste und wendet `BoardGenerator.assign_kinds()` (T15) auf einem "Mini-Brett" (neues Board nur mit den verbleibenden Positionen) an – dadurch GARANTIERT lösbare Restverteilung, ohne dass entfernte Steine angefasst werden (assign_kinds setzt sonst alle removed-Marken zurück). Erst bei Erfolg werden Arten und Lösung auf die echten Steine zurückkopiert; danach löst `BoardGenerator.last_solution` das echte Restbrett vollständig. Fisher-Yates-Mischen nur mit dem übergebenen seeded `rng` (reproduzierbar), höchstens `GameConfig.GENERATOR_MAX_ATTEMPTS` Versuche; bei "<2 Steine" oder ungerader Gruppengröße false, Brett bleibt in allen Fehlerfällen unverändert. 6 Tests in `tests/test_shuffler.gd` decken alle Akzeptanzkriterien ab (Steiliste gleich, Restbrett abräumbar, entfernte Steine unverändert, Blumen-/Jahreszeiten-Paare, Fehlerfälle); Teststrategie wie specified (mehrere Seeds, mehrere Spielstände). Alle 13 Testdateien grün. Hinweis: Neue Klasse erst nach Editor-Scan im globalen Klasse-Cache sichtbar (Parse-Fehler sonst im Test-Runner).
  - **Korrektur nach Prüfung** (Commit `T18: Korrektur nach Prüfung`): alle 4 Prüffunde behoben – (1) doppeltes Glossar-Bullet „Seedbarer Zufall" im Handbuch entfernt, (2) Test `test_mischen_mit_gleichem_seed_ist_reproduzierbar` ergänzt (Reproduzierbarkeit war behauptet, aber ungetestet), (3) Test `test_ungerade_matchgruppe_liefert_false_und_aendert_nichts` ergänzt (Fehlerfall ungerade Match-Gruppe war implementiert, aber ungetestet), (4) irreführender Kommentar im Blumen-/Jahreszeiten-Test korrigiert; Handbuch-Testzahl auf 8 aktualisiert. Keine Funde blieben offen.

### T19 – GameSession: Auswahl und Zugablauf
- **Ziel:** Klick-Logik und Signale.
- **Abhängigkeiten:** T15, T16
- **Dateien:** `scripts/logic/game_session.gd`, `tests/test_game_session.gd`
- **Schnittstelle:** Signale und `start`, `on_tile_clicked` laut `05`. Ablauf: Nicht frei: `blocked_tile_clicked`. Nichts gewählt: wählen. Gleicher Stein: abwählen. Anderer freier Stein, passt: `pair_removed`, Verlauf. Passt nicht: `invalid_selection(alt, neu)`, danach ist der neue Stein gewählt.
- **Schritte:** 1. Tests mit Signal-Zählern. 2. Umsetzung. `extends RefCounted`.
- **Akzeptanzkriterien:** Alle fünf Fälle lösen die richtigen Signale aus, Brett-Zustand stimmt. AK-STD.
- **Teststrategie:** Automatisch.
- **Status:** `[x]` – erledigt. Notiz: `GameSession` in `scripts/logic/game_session.gd` (`extends RefCounted`) mit der Schnittstelle aus Dokument 05: `start(layout, seed_value)` erzeugt das Brett per `BoardGenerator.generate()` (gleicher Seed = gleiches Brett) und leert Auswahl und Zug-Verlauf; `on_tile_clicked(tile)` verarbeitet die fünf Klick-Fälle: blockiert -> `blocked_tile_clicked`, nichts gewaehlt -> `tile_selected`, gleicher Stein -> `tile_deselected`, passender freier Partner -> `Board.remove_pair()` + `MoveHistory.push()` + `pair_removed(a, b)`, unpassender freier Stein -> `invalid_selection(alt, neu)` und der neue Stein ist gewaehlt. Alle Signale typisiert. 6 Tests in `tests/test_game_session.gd` mit Signal-Zählern decken alle Akzeptanzkriterien ab (inkl. Brett-Zustand und Reproduzierbarkeit bei gleichem Seed). Hinweis: `Tile` hat keine `selected`-Eigenschaft — die Auswahl ist Session-interner Zustand, im Test ueber das Abwaehl-Signal belegt. Der eigentliche Undo (`verlauf.pop()` + `restore_pair`) und die Spiel-Zustaende (Pause, Zeit, Sieg, Festgefahren) kommen mit T20. Fund beim Testen: Der Test-Runner zaehlt Laufzeit-Skriptfehler (z. B. Zugriff auf eine nicht existierende Property) nicht als Fehler, weil er nur die `failures`-Liste von `TestBase` auswertet — Tests koennten so falsch "PASS" melden; Tests daher immer ohne Skriptfehler laufen lassen.
### T20 – Spielende, Zustände, Zähler und Hilfsfunktionen
- **Ziel:** Spielende-Erkennung, Zähler und Hilfsfunktionen in der Session.
- **Abhängigkeiten:** T17, T18, T19
- **Dateien:** `scripts/logic/session_counters.gd`, `scripts/logic/game_session.gd` (ändern, bei über 150 Codezeilen aufteilen), `tests/test_game_session_end.gd`
- **Schnittstelle:** `SessionCounters`: `hints`, `undos`, `shuffles`, `elapsed_seconds`, `pairs_removed`. Session: `request_hint()`, `request_all_pairs()` (zählt als ein Hinweis), `undo()`, `shuffle()`, `pause()`, `resume()`, `tick(delta)`, Zustände aus `05`. Gewonnen bei `remaining_count() == 0`, `STUCK` wenn Steine übrig, aber kein Zug. `game_finished(result)` bei WON; bei STUCK erst, wenn der Spieler aufgibt (`give_up()`).
- **Schritte:** 1. Tests. 2. Umsetzung. 3. `tick` zählt nur im Zustand PLAYING.
- **Akzeptanzkriterien:** Komplettes Durchspielen per `last_solution` ergibt WON mit korrektem Ergebnis-Dictionary. Präpariertes Brett ohne Zug ergibt STUCK, danach Undo oder Mischen zurück zu PLAYING. Pause stoppt die Zeit, Klicks in Pause werden ignoriert. Hinweis, Undo und Mischen erhöhen die Zähler. AK-STD.
- **Teststrategie:** Automatisch.
- **Status:** `[x]` – erledigt. Notiz: `SessionCounters` in `scripts/logic/session_counters.gd` mit `hints`, `undos`, `shuffles`, `elapsed_seconds`, `pairs_removed` und `reset()`. `GameSession` in `scripts/logic/game_session.gd` um T20 erweitert: `State`-Enum (PLAYING, PAUSED, WON, STUCK), Sieg-Erkennung in `_ende_pruefen()` (alle Steine weg → WON + `game_finished`; kein freies passendes Paar → STUCK + `no_move_available`), `pause()`/`resume()`, `tick(delta)` zählt nur in PLAYING, `request_hint()`/`request_all_pairs()` (zählen als EIN Hinweis, via HintFinder T18 und eigenem `_rng`), `undo()` (MoveHistory-Pop + `Board.restore_pair()`, verlässt STUCK → PLAYING), `shuffle()` (Shuffler T17, löst STUCK), `give_up()` (nur aus STUCK, `game_finished` mit `won=false`). Ergebnis-Dictionary genau nach Dokument 04: `{won, seconds, hints, undos, shuffles, layout_id, theme_id}`. Neue Signale: `hint_shown`, `hints_shown`, `no_move_available`, `undo_done`, `board_shuffled`, `state_changed`, `game_finished` – alle typisiert. 9 Tests in `tests/test_game_session_end.gd` decken alle Akzeptanzkriterien ab (inkl. Komplettdurchspiel per `last_solution` → WON, festgefahren praepariertes Brett, `start()`-Reset). Fund beim Testen: wie bei T14/T17 musste die neue `class_name`-Klasse `SessionCounters` per `--import` registriert werden, sonst "Could not find class". Ein Test-Fehler: Der Signal-Zaehler `_anzahl_selected` zaehlt seit dem Session-Start – der STUCK-Test setzt ihn vor der Pruefung zurueck, sonst zaehlt der Selektions-Klick des Test-Helpers mit. Korrekturaufgabe K08 hat die 9 Tests spaeter aufgeteilt: Spielende/Zustaende in tests/test_game_session_end.gd, Zaehler/Hilfsfunktionen in tests/test_game_session_hilfen.gd; der gemeinsame Aufbau liegt in tests/session_end_helfer.gd (class_name SessionEndHelfer, vom Runner wegen des Namens nicht als Test-Datei ausgefuehrt). Korrekturaufgabe K09 hat die Groesse von game_session.gd geprueft: bewusst akzeptiert (371 Zeilen gesamt, aber nur 145 Codezeilen ohne Kommentare und Leerzeilen - die Grenze von ca. 150 Codezeilen aus 03_konventionen.md ist eingehalten; der Ueberschuss stammt aus den geforderten Kopf- und Schrittkommentaren). Kein Aufteilen und keine Straffung der Kommentare noetig.
