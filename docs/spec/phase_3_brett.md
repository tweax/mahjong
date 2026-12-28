# Phase 3 – Darstellung und Steuerung des Bretts
Gilt für alle Aufgaben: AK-STD. UI-Regeln: Anker/Container, keine festen Pixelpositionen. Teststrategie bei UI immer mit 1920x1080 und 3440x1440.

### T21 – TileView (Szene und Zustände)
- **Ziel:** Ein einzelner Stein als Szene mit den Zuständen frei, blockiert, gewählt, Hinweis.
- **Abhängigkeiten:** T09
- **Dateien:** `scripts/view/board_geometry.gd`, `scripts/view/tile_view.gd`, `scenes/tile_view.tscn`, `scripts/debug/tile_view_test.gd`, `scenes/debug/tile_view_test.tscn`, `tests/test_board_geometry.gd`
- **Schnittstelle:** `BoardGeometry` (rechnet nur; die Werte `TILE_SIZE = Vector2(128, 176)`, `CELL_SIZE = Vector2(64, 88)`, `LAYER_OFFSET = Vector2(-8, -8)` liegen in `GameConfig`; `static func tile_position(tile: Tile) -> Vector2`). `TileView extends Control` mit `enum VisualState { FREE, BLOCKED, SELECTED, HINT }`, `func setup(new_tile: Tile) -> void`, `func set_texture(texture: Texture2D) -> void`, `func set_visual_state(new_state: VisualState) -> void`. BLOCKED: abgedunkelt (abschaltbar, siehe Einstellung `dim_blocked_tiles`). SELECTED: heller Rahmen und leicht größer. HINT: pulsierend (Tween). `mouse_filter = IGNORE`.
- **Schritte:** 1. Geometrie. 2. Szene mit `TextureRect` und Rahmen. 3. Platzhalterfarbe pro Steinart, solange kein Theme geladen ist.
- **Akzeptanzkriterien:** Alle vier Zustände sind klar unterscheidbar. AK-STD.
- **Teststrategie:** Manuell mit Testszene, Zustände per Tasten umschalten.
- **Status:** `[x]` – erledigt. Notiz: Die Parameternamen der Schnittstelle weichen von der ursprünglichen Angabe ab (`new_tile` statt `tile`, `texture` statt `tex`, `new_state` statt `s`). Grund: `03_konventionen.md` verbietet Abkürzungen; `tile` als Parametername hätte zudem den Membershadowing-Konflikt mit der Instanzvariablen `tile`. Der Code und die Doku stimmen damit überein.
  - **Notiz (Einstellung `dim_blocked_tiles`, „Einfacher Modus“):** Der Zustand `BLOCKED` bleibt logisch immer erhalten (der Stein ist weiterhin nicht wählbar); nur die Abdunklung hängt später von der Einstellung `dim_blocked_tiles` ab (siehe `phase_6_menues.md` T39/T44). Auswahlrahmen (SELECTED) und Hinweis (HINT) bleiben immer sichtbar, unabhängig von der Einstellung. Ein Klick auf einen blockierten Stein behält das Feedback (Schütteln und Ton).
  - **K13-Nachtrag (Platzierung der Darstellungs-Konstanten):** Die einstellbaren Werte der Darstellung (`FARB_BLOCKIERT`, `FARB_NEUTRAL`, `SKALA_GEWAHLT`, `SKALA_HINWEIS_KLEIN`, `SKALA_HINWEIS_GROSS`, `DAUER_HINWEIS_PULS`, `ECKEN_RADIUS`, `PLATZHALTER_SAETTIGUNG`, `PLATZHALTER_HELLHEIT`) bleiben bewusst oben in `scripts/view/tile_view.gd` und ziehen nicht nach `scripts/config/game_config.gd` um. Begründung (Konventionsregel 6, "nur lokal relevante Konstanten stehen oben im Script"): Alle diese Werte werden ausschließlich in `tile_view.gd` selbst benutzt (per Suche im Projekt geprüft) und beschreiben nur das Aussehen eines einzelnen Steins, keine globalen Spielwerte wie `TILE_SIZE` oder `HINT_DURATION`. So bleiben die Einstellschrauben direkt beim Code, der sie nutzt. Ergänzend wurden in K13 die Magic Numbers in `_placeholder_color()` benannt (`PLATZHALTER_SAETTIGUNG`, `PLATZHALTER_HELLHEIT`), der Kommentar zur Farbregel korrigiert und eine fehlende Leerzeile vor `setup()` eingefügt.

### T22 – BoardView: Steine aufbauen und positionieren – [x]
- **Ziel:** Alle Steine des Bretts als Views anzeigen.
- **Abhängigkeiten:** T14, T21
- **Dateien:** `scripts/view/board_view.gd`
- **Schnittstelle:** `BoardView extends Node2D`: `build(board: Board) -> void`, `refresh_free_states() -> void` (setzt FREE/BLOCKED), `get_view(tile: Tile) -> TileView`, `remove_tile_view(tile: Tile) -> void`, `restore_tile_view(tile: Tile) -> void`, `get_board_size() -> Vector2`. Reihenfolge: niedrigere Ebenen zuerst, `z_index = tile.z`.
- **Schritte:** 1. Views anlegen, positionieren mit `BoardGeometry`. 2. Größe aus Layout berechnen.
- **Akzeptanzkriterien:** Turtle-Layout wird korrekt aufgebaut, Ebenen überdecken sich richtig, freie und blockierte Steine sind sichtbar unterscheidbar. AK-STD.
- **Teststrategie:** Manuell mit Testszene.
- **Status:** `[x]`
- **Erledigt (Hinweise):** `BoardView` ist ein `Node2D`; die View-Wieder­verwendung läuft über `remove_tile_view()`/`restore_tile_view()` (Aushängen/Einhängen, kein Neuanlegen). Wichtigste Erkenntnis aus der Umsetzung: In `_view_fuer_stein_erzeugen()` muss die View erst per `add_child()` in den Baum, DANN `setup()` aufrufen – `setup()` braucht die `@onready`-Kinder der Szene (gleiches Muster wie in `scripts/debug/tile_view_test.gd`). Verifiziert wurde die Umsetzung headless mit einem temporären `SceneTree`-Skript (144 Steine: Kinder-Anzahl, Position je Stein über `BoardGeometry.tile_position()`, `z_index = Stein.z`, FREE/BLOCKED-Modulation gegen `board.is_tile_free()`, Remove/Restore, `get_board_size()`, zweiter `build()`-Aufruf); das Skript wurde nach dem erfolgreichen Lauf wieder gelöscht. Doku: neuer Abschnitt T22 in `docs/handbuch/03_phase_3_darstellung.md` (das in der Aufgabe genannte `docs/handbuch/02_datenfluss.md` existiert nicht; das Handbuch ist phasenbasiert aufgebaut, entsprechend wurde die Phase-3-Datei aktualisiert).

### T23 – BoardFit: Einpassen und Zentrieren
- **Ziel:** Brett in den Spielbereich (GameFrame, 16:9) skalieren. Das Ergebnis hängt nicht vom Seitenverhältnis des Fensters ab, ein breiteres Fenster zeigt nur mehr Hintergrund.
- **Abhängigkeiten:** T22
- **Dateien:** `scripts/view/board_fit.gd`, `scripts/view/board_area.gd`, `tests/test_board_fit.gd`
- **Schnittstelle:** `BoardFit`: `static func compute(board_size: Vector2, frame_size: Vector2, fill_ratio: float = GameConfig.BOARD_FILL_RATIO) -> Dictionary` (`{ "scale": float, "offset": Vector2 }`, uniform, zentriert, nie verzerrt). `BoardArea extends Control` liegt im GameFrame, enthält `BoardView` und berechnet bei `resized` neu. `frame_size` ist immer die Größe des GameFrame, nie die Fenstergröße.
- **Schritte:** 1. Test. 2. Funktion. 3. Control.
- **Akzeptanzkriterien:** Test: Für Fenster 1920x1080, 2520x1080 (21:9) und 3840x1080 (32:9) ist der GameFrame gleich groß (1920x1080) und `compute` liefert identische Werte, das Spielfeld ist also in jedem breiten Fenster gleich groß. Für 1280x720 und 1920x1200 (16:10) passt das Brett komplett in den GameFrame, ist zentriert, Skala x gleich Skala y. AK-STD.
- **Teststrategie:** Automatisch für `compute`, manuell für das Control.
- **Status:** `[x]`
- **Erledigt (Hinweise):** `BoardFit.compute()` liefert `{"scale": float, "offset": Vector2}`: einheitliche Skalierung (kleinere der beiden Achsen-Skalen gewinnt, multiplikativ `fill_ratio` über `GameConfig.BOARD_FILL_RATIO = 0.95`), zentrierter Versatz, bei ungültigen Größen sicher `{0.0, (0,0)}`. `BoardArea` füllt per `PRESET_FULL_RECT` den GameFrame, lauscht auf das `resized`-Signal der eigenen Fläche (eigene Größe = GameFrame-Größe, nie Fenstergröße) und wendet Position + Skalierung auf die `BoardView` an; `set_board()`/`get_board_view()` bereiten T24/T25 vor. Der Akzeptanzkriterium-Test vergleicht `compute` über `FrameCalculator.compute_frame_rect()` für 1920x1080, 2520x1080 (21:9) und 3840x1080 (32:9) – identisches Ergebnis – sowie 1280x720 und 1920x1200 (16:10) auf Passen, Zentrierung und unverzerrt. Hinweis: Nach Anlegen neuer `class_name`-Dateien muss einmal `--headless --import` laufen, sonst findet der Test-Runner die globale Klasse nicht. 5 neue Tests in `tests/test_board_fit.gd`, alle 118 Tests grün, Secret-Scan bestanden. Doku: neuer Abschnitt T23 in `docs/handbuch/03_phase_3_darstellung.md`. Korrekturen K25/K29 (HUD-Anordnung): Seit K25 füllt die `BoardArea` den GameFrame nicht mehr per `PRESET_FULL_RECT`, sondern liegt im `VBoxContainer` „Inhalt" im GameFrame unter der HUD-Leiste (Anordnung seit K29; K25 hatte das HUD noch als linke Spalte in einem HBoxContainer); Größe und Position verwaltet der Container. `compute()` bekommt als `frame_size` seither die eigene Größe der `BoardArea` (der Platz unter der HUD-Leiste im GameFrame), nie die Fenster- oder GameFrame-Gesamtgröße. Die Rechenregel selbst (einheitlich, zentriert) ist unverändert; Handbuch-Abschnitt T23 entsprechend aktualisiert.

### T24 – TilePicker: Stein unter einem Brett-Punkt finden (reine Rechnung)
- **Ziel:** Reine Berechnung: den obersten, nicht entfernten Stein finden, der an einem gegebenen Brett-Punkt liegt. Keine Nodes, keine Eingabe – die Umrechnung der Mausposition mit Skala und Offset in Brettkoordinaten ist Aufgabe K20 (siehe `docs/spec/korrekturen.md`).
- **Abhängigkeiten:** T23
- **Dateien:** `scripts/view/tile_picker.gd`, `tests/test_tile_picker.gd`
- **Schnittstelle:** `TilePicker`: `static func pick(board: Board, board_point: Vector2) -> Tile` – nur nicht entfernte Steine, von der höchsten Ebene abwärts geprüft, Trefferfläche ist das Rechteck aus `BoardGeometry.tile_position()` mit Größe `GameConfig.TILE_SIZE` (128x176); `null`, wenn kein Stein getroffen wird. `board_point` ist immer in Brett-Pixeln; `TilePicker` kennt keine Skala und keinen Versatz.
- **Zahlenbeispiel:** Ein kleines Brett mit drei Steinen (ohne Versatz gerechnet):
  - Stein A (x=4, y=2, Ebene 0): Position (4*64, 2*88) = (256, 176), Rechteck (256, 176) bis (384, 352).
  - Stein B (x=4, y=2, Ebene 1): Position (256-8, 176-8) = (248, 168), Rechteck (248, 168) bis (376, 344). B liegt über A.
  - Stein C: bereits entfernt und wird ignoriert.
  - `pick(board, Vector2(300, 250))`: (300, 250) liegt in beiden Rechtecken A und B → Rückgabe **B** (höhere Ebene gewinnt).
  - `pick(board, Vector2(400, 250))` und `pick(board, Vector2(-10, 100))`: außerhalb aller Rechtecke → Rückgabe `null`.
- **Schritte:** 1. Test. 2. Picker.
- **Akzeptanzkriterien:** Bei überlappenden Steinen wird der obere gewählt. Entfernte Steine werden nie gefunden. Klicks neben dem oder über das Brett geben `null` zurück. Skalierung 1.0 und 0.5: Der Test rechnet denselben sichtbaren Klickpunkt mit beiden Skalierungen (inklusive Versatz) in Brettkoordinaten um und prüft, dass `pick` in beiden Fällen denselben Stein liefert – Beispiel aus dem Zahlenbeispiel oben: Skala 1.0, Versatz (0, 0): Bildschirm (300, 250) → Brett (300, 250); Skala 0.5, Versatz (160, 90): Bildschirm (310, 215) → Brett ((310-160)/0.5, (215-90)/0.5) = (300, 250); beide Male wird B gefunden. AK-STD.
- **Teststrategie:** Automatisch für `pick` (der Maus-Teil läuft manuell in K20).
- **Status:** `[x]`
- **Notiz (Aufgabe geteilt):** T24 wurde in zwei Teile geteilt. Hier bleibt nur der reine Rechenteil (`TilePicker.pick` mit `tests/test_tile_picker.gd`). Der Rest – Umrechnung der Mausposition mit Skala und Offset in Brettkoordinaten sowie die Signale `tile_clicked` und `tile_hovered` in `BoardArea` – ist die Korrekturaufgabe **K20** (`docs/spec/korrekturen.md`), die Vorrang vor T25 hat.
- **Erledigt (Hinweise):** `TilePicker.pick(board, board_point)` ist eine reine statische Funktion ohne Nodes: Sie durchläuft alle Steine von `board.tiles`, überspringt entfernte, baut aus `BoardGeometry.tile_position()` mit Größe `GameConfig.TILE_SIZE` (128x176) ein Treffer-Rechteck und behält unter allen treffenden Steinen den mit der höchsten Ebene z (`Rect2.has_point`: linke/obere Kante gehört zum Rechteck, rechte/untere nicht – aneinandergrenzende Rechtecke überlappen sich nie doppelt). Bei Gleichstand auf gleicher Ebene gewinnt der zuerst gefundene Stein; das ist gleichwertig zur Spec-Formulierung „von der höchsten Ebene abwärts prüfen". Der Maus-Teil (Umrechnung Bildschirm→Brett mit Skala/Versatz, Signale `tile_clicked`/`tile_hovered`) bleibt K20. TDD: erst Test geschrieben (rot: `TilePicker` nicht gefunden), dann Implementiert; 6 neue Tests in `tests/test_tile_picker.gd`, alle Tests grün, Secret-Scan bestanden. Hinweis: Nach dem Anlegen einer neuen `class_name`-Datei einmalig `--headless --import` ausführen, damit der Test-Runner die globale Klasse findet (wie bei T23). Doku: neuer Abschnitt T24 in `docs/handbuch/03_phase_3_darstellung.md`.

### T25 – Game-Szene verdrahten
- **Ziel:** Spielbare Partie: Session, Brett und Eingabe verbunden.
- **Abhängigkeiten:** T20, T24
- **Dateien:** `scenes/game.tscn`, `scripts/game/game_controller.gd`
- **Schnittstelle:** `GameController`: erzeugt `GameSession`, lädt `turtle.json` über `LayoutLoader`, startet mit Zufallsseed, ruft `session.tick(delta)` in `_process`, sendet `GameEvents.game_started(layout_id, theme_id)` beim Start und `GameEvents.game_finished(result)` am Ende (Stufe 1 braucht keine Steam-Kenntnis), verbindet `tile_clicked` mit `on_tile_clicked`, reagiert auf Session-Signale (Hervorhebung, Entfernen mit kurzem Fade per Tween, `refresh_free_states()`).
- **Schritte:** 1. Szene. 2. Controller. 3. Konsolen-Ausgabe der Seed-Nummer.
- **Akzeptanzkriterien:** Eine komplette Partie ist per Maus spielbar bis zum Sieg. Ungültige Klicks stören nicht. AK-STD.
- **Teststrategie:** Manuell, 1920x1080 und 3440x1440, mindestens eine Partie.
- **Status:** `[x]` – erledigt. Notiz: `scenes/game.tscn` bindet das Script `game_frame.gd` auf einem Control-Knoten ein (kein GameFrame-Script, sondern Control mit Script; die Szene enthält zusätzlich `BoardArea` und ein vorübergehendes `StatusLabel`). `scripts/game/game_controller.gd` erzeugt die `GameSession`, lädt `turtle.json` über `LayoutLoader`, zieht per `RandomNumberGenerator` einen Zufalls-Seed und schreibt ihn in die Konsole, verbindet `tile_clicked` direkt mit `session.on_tile_clicked`, ruft `session.tick(delta)` in `_process` und sendet `GameEvents.game_started(layout_id, theme_id)` bzw. leitet `game_finished(result)` weiter. Auswahl-Hervorhebung, Entfernen mit Fade-Tween (`GameConfig.ANIMATION_DURATION`) und `refresh_free_states()` laufen über Handler auf die Session-Signale; Undo stellt die Views per `restore_tile_view()` wieder her, Mischen rebuilt die `BoardView`. Hinweis: Die in T25 angelegte Szene referenziierte zunächst eine nicht existierende `game_frame.tscn`; das wurde im Korrektur-Commit `T08: game.tscn auf GameFrame-Script umgestellt` behoben. Doku: neuer Abschnitt T25 in `docs/handbuch/03_phase_3_darstellung.md`.

### T26 – HUD im Spielbereich
- **Ziel:** Anzeige und Buttons.
- **Abhängigkeiten:** T08, T25
- **Dateien:** `scenes/hud.tscn`, `scripts/ui/hud.gd`
- **Schnittstelle:** `Hud` im `GameFrame`: Zeit (mm:ss), verbleibende Steine, Buttons Menü, Neu, Hinweis, Undo, Mischen, Pause. Signale `menu_pressed`, `new_game_pressed`, `hint_pressed`, `undo_pressed`, `shuffle_pressed`, `pause_pressed`. `func update_time(seconds: float) -> void`, `func update_remaining(count: int) -> void`, `func set_button_enabled(name: StringName, enabled: bool) -> void`. Texte per `tr("HUD_...")` (bis T42 erscheinen die Schlüssel).
- **Schritte:** 1. Szene mit Containern (oben Info, unten oder seitlich Buttons). 2. Skript.
- **Akzeptanzkriterien:** Buttons groß und klar (Mindesthöhe 64 px bei 1080p), bei 21:9 genau wie bei 16:9 im Spielbereich (nicht am Fensterrand), Zeit läuft. AK-STD.
- **Teststrategie:** Manuell, 1920x1080 und 3440x1440.
- **Status:** `[x]` – erledigt. Notiz: `scenes/hud.tscn` (Wurzel `Hud`,
  seit K29 ein `HBoxContainer` mit `mouse_filter = IGNORE`) enthält
  `ZeitLabel`, `SteineLabel`, ein Füllelement (`Abstand`, Expand) und
  die `KnopfLeiste` (sechs Buttons in einer Reihe, Mindesthöhe 64 px,
  ohne Expand). `scripts/ui/hud.gd` (`Hud`) bietet die sechs
  Signale `menu_pressed` … `pause_pressed`, `update_time(seconds)`
  (mm:ss), `update_remaining(count)` und `set_button_enabled(name,
  enabled)`; Texte als `tr("HUD_...")`-Schlüssel bis T42. Die Szene
  ist in `scenes/game.tscn` als oberstes Kind des `VBoxContainer`s
  `Inhalt` im `GameFrame` eingehängt (darunter die `BoardArea`; das
  temporäre `StatusLabel` entfernt); seit K29 setzt `hud.gd::_ready()`
  die Mindesthöhe auf `GameConfig.HUD_BAR_HEIGHT`; der
  `GameController` verbindet die Signale in `_ready()` (Menü →
  SceneRouter, Neu → neue Partie, Hinweis/Undo/Mischen → Session,
  Pause → Umschalter `_on_pause_gedrueckt`) und versorgt `update_time`
  / `update_remaining` aus `_process()`. Klicks gehen durch Wurzel,
  Beschriftungen und Abstände (`MOUSE_FILTER_IGNORE`) zum Brett durch.
  Doku: T26-Abschnitt in `docs/handbuch/03_phase_3_darstellung.md`
  (korrigiert: beschrieb zuvor fälschlich fünf Felder, vier Buttons
  und `set_werte`/`set_aktion_aktiv` statt der tatsächlichen
  Schnittstelle).

  Korrektur K25 (Spieltest-Funde): Der Spieltest zeigte zwei Fehler –
  das HUD stand unten und überdeckte das Brett, und es ließ sich kein
  Stein mehr anklicken. Ursache: Die Wurzel hatte zwar
  `MOUSE_FILTER_IGNORE`, aber die Kind-Container (MarginContainer,
  VBoxContainer, HBoxContainer) standen defaultmäßig auf
  `MOUSE_FILTER_STOP` und haben die Klicks über der Brettfläche
  geschluckt; dazu lag das HUD als Vollflächen-Overlay über dem
  `BoardArea`. Fix (damals): Die HUD wurde daraufhin die linke Spalte im
  `HBoxContainer` „Inhalt" (`scenes/game.tscn`) neben dem `BoardArea`,
  alle anzeigenden Knoten stehen auf `MOUSE_FILTER_IGNORE`, nur die
  Buttons auf `STOP`; der GameController findet sie unter
  `$GameFrame/Inhalt/Hud`. Details: K25 in `docs/spec/korrekturen.md`.

Korrektur K29 (HUD-Leiste oben): Das HUD steht seit K29 nicht mehr als
Spalte links, sondern als Leiste oben im Spielbereich: `Inhalt`
(`scenes/game.tscn`) ist ein `VBoxContainer` mit der HUD-Leiste oben
und der `BoardArea` darunter (Expand + Fill in beide Richtungen); die
Leiste selbst ist ein `HBoxContainer` (Zeit/Steine links, Füllelement
mit Expand, Knöpfe rechts in einer Reihe). Höhe fest über
`GameConfig.HUD_BAR_HEIGHT` (96 px) vorgegeben. Details: K29 in
`docs/spec/korrekturen.md`.

### T27 – Tastatur- und Gamepad-Steuerung
- **Ziel:** Spielbar ohne Maus.
- **Abhängigkeiten:** T25
- **Dateien:** `scripts/view/board_cursor.gd`, `project.godot` (InputMap laut `04`), `tests/test_board_cursor.gd`
- **Schnittstelle:** `BoardCursor`: `static func find_next(board: Board, from: Tile, direction: Vector2i) -> Tile` (nächster FREIER Stein in Richtung, sonst `from`). Node-Teil: bewegt Cursor-Rahmen, `select` löst `tile_clicked` aus, Hotkeys `hint`, `undo`, `shuffle`, `pause`, `new_game` rufen die HUD-Signale.
- **Schritte:** 1. Test für `find_next`. 2. Cursor. 3. InputMap.
- **Akzeptanzkriterien:** Cursor springt nur auf freie Steine, alle Richtungen funktionieren, Auswahl und Hotkeys auch per Gamepad. AK-STD.
- **Teststrategie:** Automatisch für `find_next`, manuell mit Tastatur (und Gamepad, falls vorhanden).
- **Status:** `[zurückgestellt]` – wird vor T48 nachgeholt.
  - **Grund:** Bewusst zurückgestellt und später nachgeholt; alle übrigen Aufgaben bleiben davon unberührt.
  - **Stand:** Es gibt keine uncommitteten T27-Dateien (kein Stash nötig). Teilweise Arbeit liegt bereits committet in Commit `d1d39bf` (dort irrtümlich als "T53" beschriftet): der `[input]`-Abschnitt in `project.godot` mit den Aktionen `undo`, `hint`, `pause` und `menu` (alte Spec, enthält das nicht mehr vorgesehene `menu`) sowie `tests/test_input_actions.gd`. `scripts/view/board_cursor.gd` und `tests/test_board_cursor.gd` existieren (noch) nicht.
  - `tests/test_input_actions.gd` prüfte die alte Spec und war im Test-Runner fehlerhaft; es wurde mit `git mv` nach `tests/zurueckgestellt/test_input_actions.gd` verschoben (der Runner liest nur Dateien direkt in `tests/`) und wird mit T27 neu geschrieben und zurück verschoben.
  - **Bei der Wiederaufnahme:** Die Tastenbelegung richtet sich nach der korrigierten Spec in `docs/spec/04_datenmodelle.md` ("Eingabeaktionen"): kein WASD, keine Aktion `menu`, `show_all_pairs` auf `A`, `Strg+Z` mit `keycode`. Der committete `[input]`-Abschnitt in `project.godot` muss entsprechend korrigiert werden.
  - **Hinweis zu Commit `d1d39bf`:** Der Commit `d1d39bf` trägt irrtümlich das Label T53, er gehört zu T27 (Eingabeaktionen). Er trägt die alte Belegung (u. a. `menu`) in `project.godot` ein, die mit T27 durch die Tabelle in `docs/spec/04_datenmodelle.md` ersetzt wird.

### T28 – Skalierungstest Phase 3
- **Ziel:** Brett, HUD und Hintergrund in allen Seitenverhältnissen prüfen und beheben.
- **Abhängigkeiten:** T26
- **Dateien:** je nach Befund
- **Schnittstelle:** –
- **Schritte:** 1. Spiel mit F1-F7 durchschalten. 2. Befunde in `docs/test_report.md` notieren. 3. Fehler beheben.
- **Akzeptanzkriterien:** In 1280x720, 1920x1080, 1920x1200, 2560x1080, 3440x1440, 3840x2160, 3840x1080: Brett unverzerrt, zentriert, vollständig sichtbar, Steine klickbar. **In 21:9 und 32:9 sind Brett und HUD genauso groß und liegen an derselben Stelle wie in 16:9 mit gleicher Höhe, nur der Hintergrund ist breiter.** AK-STD.
- **Teststrategie:** Manuell, Tabelle ausfüllen.
- **Status:** `[x]` – Testbericht `docs/test_report.md` angelegt; der
  ResolutionTester hängt seitdem auch an `scenes/game.tscn` (nur
  Debug-Build), damit sich das echte Spiel mit F1–F7 durchschalten lässt.
  Manuelle Prüfung in allen sieben Größen durchgeführt und vom Entwickler
  bestätigt: keine Fehler, nichts zu beheben.
