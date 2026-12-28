# Glossar

Erklärungen der Begriffe, die in diesem Projekt vorkommen. Die Liste wächst
mit jedem Schritt. Begriffe in alphabetischer Reihenfolge.

## Spiel-Begriffe (Mahjong)

- **Stein (Tile):** Ein einzelner Spielstein mit einer aufgedruckten Fläche
  (zum Beispiel "3 Bambus"). Intern haben Steine englische IDs wie
  `bamboo_3`.
- **Paar:** Zwei Steine mit derselben Fläche. Ziel des Spiels: alle Steine
  paarweise abräumen.
- **Match-Gruppe:** Alle Steine einer Art zusammen (z. B. alle "3 Bambus").
  Bei einer Gruppe gibt es immer gerade so viele Steine, dass sie alle
  Paare bilden können. Ausnahme: Blumen (alle untereinander) und
  Jahreszeiten (alle untereinander) bilden zusammen je eine gemeinsame
  Match-Gruppe, auch wenn die Zahlen verschieden sind.
- **Paarungsregel (tiles_match):** Die Funktion
  `MatchRules.tiles_match(a, b)` in `scripts/logic/match_rules.gd`
  (seit T10). Sie sagt ja oder nein, ob zwei Steine ein Paar bilden:
  ihre Match-Gruppen müssen gleich sein, und es müssen zwei
  verschiedene, art-behaftete Steine sein.
- **Steinart (Kind):** Die interne ID der Steinfläche, z. B. `bamboo_3`.
  Es gibt genau 42 Steinarten (seit T09 in `scripts/logic/tile_kinds.gd`
  geklärt: 27 Zahlen-Arten, 4 Winde, 3 Drachen, 4 Blumen, 4 Jahreszeiten).
- **Exemplar:** Ein einzelner physischer Stein einer Art im Spiel.
  Normale Arten: 4 Exemplare. Blumen und Jahreszeiten: je 1 Exemplar.
  Zusammen 144 Steine.
- **Steinsatz (Tile Set):** Alle 144 Steine eines Spiels. Die Liste
  wird mit `TileSetFactory.create_kind_list()` erstellt (seit T11 in
  `scripts/logic/tile_set_factory.gd`).
- **Brett (Board):** Alle Steine eines laufenden Spiels an einem Ort,
  verwaltet von der Klasse `Board` in `scripts/logic/board.gd`
  (seit T14). Es kennt u. a. `get_tile_at()` (Stein suchen) und
  `is_tile_free()` (anklickbar?).
- **frei:** Ein Stein darf angeklickt werden, wenn (1) kein Stein auf ihm
  liegt und (2) links ODER rechts neben ihm kein Stein liegt. Diese Regel
  steht seit T14 in `Board.is_tile_free()` (`scripts/logic/board.gd`).
- **Ebene (Layer):** Die Höhe eines Steins im Stapel. Ebene 0 liegt auf dem
  Tisch, darüber können Ebenen 1, 2, ... gestapelt werden.
- **Layout:** Die feste Anordnung aller Stein-Positionen eines Spiels
  (zum Beispiel das klassische "Turtle"-Layout). Layouts werden als
  JSON-Dateien in `data/layouts/` gespeichert. Geladen und geprüft
  werden sie seit T12 mit `LayoutLoader` (`scripts/logic/layout_loader.gd`).
- **Theme:** Ein Satz Startgrafiken (Ordner `Themes/<Name>/`), der aussieht,
  wie die Steine, Symbole und der Hintergrund dargestellt werden.
- **ThemeInfo:** Das Datenobjekt für ein Theme
  (`scripts/themes/theme_info.gd`, seit T30): `id` (Ordnername), `path`,
  `display_name`, `problems` (Liste der gefundenen Probleme) und
  `is_valid`. Reine Daten, keine Funktion.
- **ThemeLoader:** Die Klasse, die aus den PNGs eines Theme-Ordners
  Texturen macht (`scripts/themes/theme_loader.gd`, seit T31):
  `load_textures(info)` liefert alle 42 Steinarten als Dictionary
  (`StringName` → `Texture2D`) oder ein leeres Dictionary plus Warnung,
  wenn ein Bild fehlt oder defekt ist.
- **ThemeManager:** Der Autoload, der das aktive Theme verwaltet
  (`autoload/theme_manager.gd`, seit T32): `refresh_themes()` scannt den
  Theme-Ordner, `set_current_theme(id)` lädt ein Theme und macht es aktiv
  (ungültig: Warnung und Fallback auf „Standard"), `get_texture(kind)`
  liefert die Textur einer Steinart aus dem aktiven Theme (oder null),
  `get_current_id()` und `get_theme_infos()` liefern den State. Beim Wechsel
  wird das Signal `theme_changed(theme_id)` gesendet; die Debug-Taste T
  wechselt zur Laufzeit durch alle gültigen Themes.
- **ThemeScanner:** Die Klasse, die Theme-Ordner findet und prüft
  (`scripts/themes/theme_scanner.gd`, seit T30): `get_themes_root()`
  bestimmt die Theme-Wurzel (Ordner neben der Executable oder
  `res://Themes/`), `scan()` listet alle Themes alphabetisch auf,
  `check_theme()` prüft, ob alle 42 Stein-PNGs exakt richtig
  geschrieben vorliegen.
- **Zug-Verlauf (MoveHistory):** Der Stapel aller abgeräumten
  Steinpaare, seit T16 in `scripts/logic/move_history.gd`. Er merkt
  sich jeden Zug als `[Stein a, Stein b]` und liefert den letzten
  Zug per `pop()` zurück – die Grundlage für den Undo-Button.
- **Stapel-Prinzip (LIFO):** "Last in, first out": Wer den Verlauf
  zurücknimmt, holt immer den ZULETZT gemerkten Zug als erstes
  zurück. Genau so funktioniert ein Stapel echter Teller.
- **remove_pair / restore_pair:** Die beiden `Board`-Funktionen
  (seit T16 in `scripts/logic/board.gd`): `remove_pair(a, b)` räumt
  zwei Steine vom Brett ab (`removed = true`), `restore_pair(a, b)`
  holt sie wieder zurück – der Spielzustand ist danach exakt der von
  vorher.

## Godot- und Programmier-Begriffe

- **Signal:** Eine Godot-Benachrichtigung. Ein Objekt "sendet" ein Signal
  ("Ich wurde angeklickt!"), andere Objekte haben dafür eine Funktion
  hinterlegt und reagieren darauf. So bleiben Programme lose verbunden.
  Auslösen heißt `emit`, Verbinden heißt `connect`.
- **Signal-Bus:** Eine zentrale Stelle, an der Spielereignisse nur
  "ausgerufen" werden. Im Projekt: `autoload/game_events.gd` (Autoload
  `GameEvents`) mit den Signalen `game_started` und `game_finished`.
  Spätere Module (Statistik, Steam) hören auf diese Signale, statt am
  Spielcode etwas zu ändern.
- **Autoload:** Ein Programm (Skript), das beim Start des Spiels einmalig
  geladen wird und immer im Hintergrund mitläuft, egal welche Szene gerade
  sichtbar ist. Im Projekt seit T06: `GameLog` (Log-Ausgabe) und
  `GameEvents` (Signal-Bus), seit T07: `SceneRouter` (Szenenwechsel).
  Eingetragen in `project.godot`.
- **Dictionary:** Eine Tabelle aus Schlüssel und Wert, z. B.
  `{"won": true}`. Wird unter anderem für die Ergebnis-Daten von
  `GameEvents.game_finished` benutzt.
- **StringName:** Ein besonderer Godot-Text (`&"bamboo_3"`), der nur
  einmal im Speicher angelegt wird und dadurch schnell zu vergleichen
  ist. Alle Steinarten-IDs sind StringNames.
- **static func:** Eine Funktion ohne Objekt ("statisch"), die direkt
  über den Namen der Klasse aufgerufen wird, z. B.
  `TileKinds.all_kinds()`. Sie hat keinen Zugriff auf Instanz-Daten.
- **Szene (Scene):** Eine "Bühne" in Godot: eine Datei (`.tscn`) mit allen
  Knoten (Nodes), die sichtbar oder abrufbar sind, z. B. das Hauptmenü.
- **Szenenwechsel:** Die aktuelle Szene wird durch eine andere ersetzt
  (Godot-Funktion `change_scene_to_file`). Im Projekt immer über den
  Autoload `SceneRouter` mit seinen Funktionen `go_to_...`.
- **Startszene (Main Scene):** Die Szene, die beim Spielstart zuerst
  geladen wird. Eingestellt über `run/main_scene` in `project.godot`;
  im Projekt: `scenes/main_menu.tscn`.
- **Platzhalterszene:** Eine vorübergehende Szene mit nur Text und Buttons.
  Sie markiert, wo später der echte Inhalt kommt (z. B. `scenes/game.tscn`).
- **`call_deferred`:** Ein Aufruf, der erst am Ende des aktuellen Bildes
  ausgeführt wird. Wichtig für Szenenwechsel, damit sie nie mitten im
  Aufbau einer Szene passieren (Godot würde das mit einem Fehler ablehnen).
- **`_ready()`:** Eine Godot-Funktion, die einmal aufgerufen wird, wenn ein
  Knoten und alle seine Kinder bereit sind (Szene vollständig geladen).
- **Pause-Overlay:** Eine dunkle, halbtransparente Fläche über dem Spiel, die im
  Zustand PAUSED eingeblendet wird und das Brett verdeckt, damit die Steine in der
  Pause nicht erkennbar sind. Im Projekt: `scenes/pause_overlay.tscn` mit den
  Knöpfen Fortsetzen, Neues Spiel und Hauptmenü (seit T37).
- **Fokusverlust:** Das Anwendungsfenster ist nicht mehr das aktive Fenster
  (z. B. nach Alt-Tab oder Klick auf ein anderes Programm). Godot meldet das mit
  der Benachrichtigung `NOTIFICATION_APPLICATION_FOCUS_OUT`; das Spiel pausiert
  dann automatisch (seit T37, `_notification()` im GameController).
- **Sieg-Dialog:** Die Ansicht von `show_win()` im Spielende-Dialog: zeigt die
  Ergebnis-Werte der Partie (Zeit als „MM:SS“, Hinweise, Undos) und die Knöpfe
  „Neues Spiel“ und „Hauptmenü“. Erscheint, wenn die Session `game_finished`
  sendet (seit T38, `scenes/end_dialog.tscn`).
- **Festfahren-Dialog:** Die Ansicht von `show_stuck()` im Spielende-Dialog:
  bietet die drei Wege zurück ins Spiel („Mischen“, „Zug zurück“,
  „Neues Spiel“), ohne die Szene zu verlassen. Erscheint im Zustand `STUCK`
  (seit T38).
- **Node (Knoten):** Ein Baustein einer Szene, z. B. ein Sprite (Bild),
  ein Button oder eine Fläche. Nodes werden zu Bäumen zusammengesetzt.
- **Control:** Eine Art von Node für die Oberfläche (Buttons, Labels,
  Flächen). Sie kann positioniert, skaliert und in Container eingeordnet
  werden.
- **Viewport:** Die Zeichenfläche des Spiels in Pixeln. Dieses Projekt
  rechnet in einer Referenz-Viewport von 1920x1080 (`GameConfig.REFERENCE_SIZE`).
- **Stretch Mode (Streckmodus):** Wie Godot das Spiel auf die tatsächliche
  Fenstergröße skaliert. Hier: `canvas_items` mit `expand`.
- **GDScript:** Die Skriptsprache von Godot, ähnlich wie Python. Dateien
  enden auf `.gd`.
- **`class_name`:** Ein Schlüsselwort in GDScript. Damit wird eine Klasse
  im ganzen Projekt unter einem Namen verfügbar (z. B. `GameConfig`).
- **const (Konstante):** Ein fester Wert, der zur Laufzeit nicht geändert
  werden kann. Die globalen einstellbaren Werte des Spiels stehen in
  `scripts/config/game_config.gd`; nur lokal relevante Konstanten, die
  ein einzelnes Skript ausschließlich selbst benutzt, dürfen oben in
  diesem Skript stehen (Beispiel: die Darstellungs-Konstanten in
  `scripts/view/tile_view.gd`, siehe T21-Notiz in `phase_3_brett.md`).
- **Vector2 / Vector2i:** Ein Wert mit zwei Zahlen (x und y), oft eine
  Größe in Pixeln. `Vector2i` nimmt nur ganze Zahlen.
- **JSON:** Ein Textformat, um Daten auszutauschen und zu speichern. Im
  Projekt: Layout-Dateien und Speichstände.
- **Test-Runner:** Das Skript `tests/run_tests.gd`, das alle Tests
  automatisch ausführt und PASS/FAIL meldet.
- **Headless:** Godot ohne Fenster starten. Schneller und ohne Bildschirm
  möglich.
- **Exit-Code:** Die Zahl, mit der ein Programm endet: 0 = alles ok,
  alles andere = Problem.
- **Secret-Scan:** Das Skript `tools/check_secrets.gd`, das vor jedem Commit
  prüft, dass keine sensiblen Daten im Repository landen.
- **Seitenverhältnis (Aspect Ratio):** Das Verhältnis von Breite zu Höhe,
  z. B. 16:9 (= 1920/1080). 21:9 und 32:9 sind breitere Formate, 16:10 ist
  etwas höher als 16:9.
- **GameFrame (Spielbereich):** Das Control (`scripts/ui/game_frame.gd`),
  in dem alle Spielinhalte liegen. Es ist immer im Seitenverhältnis der
  Referenz-Viewport (16:9) und im Fenster zentriert – so bleibt der Inhalt
  bei jedem Seitenverhältnis unverzerrt.
- **FrameCalculator:** Die Rechenklasse
  (`scripts/view/frame_calculator.gd`) mit der statischen Funktion
  `compute_frame_rect(...)`. Sie rechnet das größte Rechteck mit dem
  Seitenverhältnis der Referenz-Viewport, das ins Fenster passt.
- **BackgroundView:** Das Control (`scripts/ui/background_view.gd`), das
  immer das ganze Fenster füllt (Farbverlauf oder optionales PNG-Bild im
  Modus "Cover"). Der SceneRouter hält es auf einer eigenen `CanvasLayer`
  (Ebene -1), damit der Hintergrund jeden Szenenwechsel überlebt.
- **CanvasLayer:** Eine zusätzliche Zeichenebene. Nodes auf niedrigeren
  Ebenen-Nummern liegen weiter hinten.
- **Cover (Streckmodus für Bilder):** Das Bild wird so groß skaliert, dass
  es die Fläche komplett ausfüllt; überstehende Ränder werden abgeschnitten
  (ohne Verzerrung). Godot: `STRETCH_KEEP_ASPECT_COVERED`.
- **Auflösungs-Testhilfe:** `scripts/debug/resolution_tester.gd` mit der
  Testszene `scenes/debug/scale_test.tscn`. Nur im Debug-Build; die Tasten
  F1 bis F7 setzen sieben Fenstergroessen, um das Verhalten bei
  verschiedenen Seitenverhältnissen zu prüfen. Seit T28 hängt die Hilfe
  auch an der Spiel-Szene `scenes/game.tscn` (Debug-Builds), damit sich
  das echte Spiel direkt durchschalten lässt; Befunde kommen in
  `docs/test_report.md`.
- **Seed (Startwert):** Der Startwert eines Zufallszahlen-Generators
  (`RandomNumberGenerator`). Derselbe Seed erzeugt immer dieselbe
  Zahlenfolge. Seit T11 benutzt, damit ein gemischtes Steinset bei
  gleichem Seed reproduzierbar ist. Seit T15 auch für Bretter:
  `BoardGenerator.generate()` mit gleichem `seed_value` erzeugt
  immer dasselbe Brett; bei Fehlschlag wird der Seed je Versuch um
  eins erhöht (abgeleiteter Seed).
- **Lösbare Verteilung:** Eine Verteilung der Steinarten auf ein
  Brett, bei der das Brett garantiert komplett abgeräumt werden
  kann. Seit T15 vom `BoardGenerator`
  (`scripts/logic/board_generator.gd`) per Rückwärts-Verfahren
  erzeugt; die Abräum-Reihenfolge steht in
  `BoardGenerator.last_solution`.
- **Mischen (Shuffle):** Die Reihenfolge einer Liste wird zufällig
  durchgemischt. In diesem Projekt per Fisher-Yates-Verfahren in
  `_mische_mit_rng()` (seit T11 in `tile_set_factory.gd`, seit T18
  auch in `shuffler.gd`): seeded, also reproduzierbar – anders als
  `Array.shuffle()`, das den globalen Zufalls-Seed des Spiels benutzt.
- **Mischen des Spielstands (Shuffler):** Seit T18 verteilt
  `Shuffler.shuffle()` (`scripts/logic/shuffler.gd`) nur die
  VERBLEIBENDEN Steine eines Spielstands neu, sodass das Restbrett
  danach garantiert lösbare Verteilung hat (Rückwärts-Verfahren aus
  T15 auf einem „Mini-Brett“). Entfernte Steine bleiben unberührt;
  bei Fehlschlag bleibt das ganze Brett unverändert.
- **Fisher-Yates:** Einfaches Misch-Verfahren: Eine Liste wird von
  hinten nach vorne durchlaufen, und jedes Element wird mit einem
  zufällig gewählten Element aus den noch nicht gemischten vertauscht.
- **GameSession (Sitzung):** Seit T19 verwaltet `GameSession`
  (`scripts/logic/game_session.gd`) EIN einzelnes Spiel:
  `start(layout, seed_value)` erzeugt das Brett,
  `on_tile_clicked(tile)` verarbeitet Klicks. Die Sitzung merkt
  sich, welcher Stein gerade gewählt ist, und meldet jedes
  Ereignis als Signal (gewählt, abgewählt, blockiert,
  ungültige Auswahl, Paar entfernt). Seit T20 gehören dazu die
  Spielzustände (Zustand/State), Pause und Weiter, die Spielzeit
  (tick) sowie die Hilfsfunktionen Hinweis, Alle-Paare-zeigen,
  Undo, Mischen und Aufgeben. Alle Zähler dieser Partie stecken
  in SessionCounters.
- **Auswahl:** Seit T19 merkt sich die `GameSession` genau EINEN
  gewählten freien Stein. Klickt man einen zweiten freien Stein:
  passt er zum gewählten, wird das Paar entfernt; passt er nicht,
  wird der neue Stein gewählt (`invalid_selection` meldet das
  vorher). Ein blockierter Stein kann nie gewählt werden.
- **SessionCounters:** Seit T20 stecken alle Zähler einer Partie in
  `SessionCounters` (`scripts/logic/session_counters.gd`):
  `hints`, `undos`, `shuffles`, `elapsed_seconds` und
  `pairs_removed`. Die `GameSession` besitzt genau eine Instanz
  ("zaehler"); `reset()` setzt alle Zähler bei Spielstart auf 0
  zurück. Die Werte fließen ins Ergebnis-Dictionary und später in
  die Statistik.
- **Zustand (State):** Der aktuelle Zustand einer Partie. Seit T20
  als `State`-Enum in `scripts/logic/game_session.gd`:
  `PLAYING` (es läuft), `PAUSED` (pausiert), `WON` (alle Steine
  entfernt), `STUCK` (Steine übrig, aber kein freies passendes
  Paar). Jede Änderung meldet die `GameSession` mit dem Signal
  `state_changed`. Nur in PLAYING reagieren Klicks, Zeit und
  Hinweise; Undo und Mischen gehen auch aus STUCK.
- **Festgefahren (STUCK):** Ein Spielzustand (seit T20 in der
  `GameSession`): Es liegen noch Steine auf dem Brett, aber es
  gibt kein freies, zusammenpassendes Paar mehr. Die Session
  wechselt nach STUCK und sendet `no_move_available`. Undo oder
  Mischen führen zurück nach PLAYING; Aufgeben (`give_up()`, nur
  aus STUCK wirksam) beendet die Partie mit `won = false`.
- **Ergebnis-Dictionary (game_finished):** Die Ergebnisdaten einer
  Partie, die seit T20 über das Signal `game_finished` der
  `GameSession` gesendet werden. Aufbau (Dokument
  `04_datenmodelle.md`): `{ won, seconds, hints, undos, shuffles,
  layout_id, theme_id }`. Gesendet wird genau einmal: bei Sieg
  (automatisch) oder nach `give_up()`.
- **View (Darstellung):** Die sichtbare Darstellung eines Datensatzes.
  Seit T21 gibt es die `TileView` (`scripts/view/tile_view.gd`, Szene
  `scenes/tile_view.tscn`): einen Stein als `Control` mit den vier
  Zuständen FREE (frei), BLOCKED (blockiert), SELECTED (gewählt) und
  HINT (Hinweis, pulsierend). Die Logik (`scripts/logic/`) weiß nichts
  von Views; sie wird erst in Phase 3 darüber gelegt.
- **Rasterzelle:** Die halbe Steingröße (64x88 px, `GameConfig.CELL_SIZE`).
  Ein Stein belegt 2x2 Rasterzellen. Steine dürfen auf halben Zellabständen
  liegen (siehe `docs/spec/04_datenmodelle.md`). Die Umrechnung
  Rasterposition -> Pixel macht `BoardGeometry.tile_position()` (seit T21
  in `scripts/view/board_geometry.gd`), getestet in
  `tests/test_board_geometry.gd`.
- **pivot_offset:** Der Punkt, von dem aus ein `Control` skaliert oder
  gedreht wird. In der `TileView` liegt er in der Mitte, damit der Stein
  bei SELECTED und HINT gleichmäßig von der Mitte aus wächst.
- **Tween:** Eine Animation über die Zeit in Godot: Sie ändert eine
  Eigenschaft (z. B. `scale`) weichen Schritten. Mit `set_loops()`
  (ohne Zahl) wiederholt sie sich endlos, bis `kill()` sie stoppt.
  Seit T21 nutzt sie die `TileView` für den pulsierenden Hinweis-Zustand.
- **BoardFit:** Seit T23 die Rechenklasse (`scripts/view/board_fit.gd`,
  ein `RefCounted`, keine Nodes): `compute(board_size, frame_size,
  fill_ratio)` rechnet, wie das Brett ohne Verzerrung in eine Fläche
  passt. Ergebnis als Dictionary: `{"scale": Skalierung,
  "offset": Versatz}`. Die Rechnung hängt nur von der übergebenen
  Flächen-Größe ab (seit K25: die Größe der `BoardArea`, des Platzes
  rechts neben dem HUD im GameFrame), nie von der Fenstergröße.
  Getestet in `tests/test_board_fit.gd`.
- **BoardArea:** Seit T23 das `Control` (`scripts/view/board_area.gd`),
  die Brett-Fläche im GameFrame. Sie liegt seit K25 als rechte Hälfte
  des `HBoxContainer`s „Inhalt" im GameFrame (links daneben die HUD-
  Spalte; Größe und Position verwaltet der Container, kein
  `PRESET_FULL_RECT` mehr), enthält die `BoardView` und wendet das
  `BoardFit`-Ergebnis (Versatz und einheitliche Skalierung) bei jeder
  Größenänderung (`resized`-Signal) neu an. Seit K20 rechnet sie
  Mauspositionen mit Skala/Versatz in Brettkoordinaten zurück
  (`zu_brettkoordinaten()`), findet den Stein mit `TilePicker.pick()`
  und meldet ihn über die Signale `tile_clicked` bzw. `tile_hovered`.
  Ab T25 liegt sie in der Game-Szene.
- **Einheitliche Skalierung / zentrierter Versatz:** Die beiden Teile der
  Einpass-Regel seit T23 (`BoardFit.compute()`). Einheitlich bedeutet:
  EINE Skalierung für Breite und Höhe, die kleinere der beiden
  Achsen-Skalen gewinnt – dadurch wird das Brett nie verzerrt und passt
  in beide Richtungen hinein (höchstens `GameConfig.BOARD_FILL_RATIO`,
  also 95 Prozent, vom Spielbereich). Der zentrierte Versatz halbiert
  den Rest: links/rechts und oben/unten bleibt gleich viel Luft, das
  Brett steht mittig.
- **GameController (Verdrahtung):** Seit T25 das Skript
  (`scripts/game/game_controller.gd`), das in `_ready()` die Bauteile der
  Spiel-Szene lose über Signale verbindet: Klicks der `BoardArea` gehen
  direkt an die `GameSession` (`on_tile_clicked`), und die Signale der
  Session (Auswahl, Paar entfernt, Undo, Mischen, Spielende) werden in
  `_on_...`-Handler übersetzt, die die Darstellung aktualisieren (Steine
  hervorheben, per Tween verblassen lassen, Frei/Blockiert-Zustände
  erneuern). Der Controller hat KEINE eigene Spiellogik – die Regeln
  stehen in `scripts/logic/game_session.gd`. Beim Start lädt er das
  Layout (`LAYOUT_PFAD`), zieht einen Zufalls-Seed und sendet
  `GameEvents.game_started`; `game_finished` wird von der Session an
   `GameEvents` weitergereicht. Seit T26 hält er auch die HUD und
   schickt ihr nach jedem Zug die neuen Werte.
- **HUD:** Seit T26 die Infospalte am linken Rand des GameFrames
  (`scenes/hud.tscn`, Skript `scripts/ui/hud.gd`): Zeit (MM:SS) und
  Rest-Steine oben in der Spalte, darunter die sechs Buttons Menü, Neu,
  Hinweis, Undo, Mischen und Pause, die ihre Klicks als Signale
  (`menu_pressed` usw.) an den Controller weitergeben. Die HUD rechnet
  nichts selbst und kennt keine Spielregeln. Seit K25 liegt sie als
  schmale Spalte (Mindestbreite `GameConfig.HUD_SPALTE_BREITE`) links
  neben der `BoardArea` im `HBoxContainer` „Inhalt" des GameFrames und
  überdeckt das Brett nicht mehr; anzeigende Knoten sind
  `MOUSE_FILTER_IGNORE`, nur die Buttons fangen Klicks (`STOP`).
- **Hinweis-Markierung (T34):** Die Sichtbarmachung eines gefundenen
  Paares. Der `GameController` verbindet den HUD-Knopf „Hinweis“ mit
  `session.request_hint()`; das Signal `hint_shown(a, b)` setzt beide
  `TileView`s in den Zustand `HINT`. Zwei Stile, einstellbar über
  `GameConfig.HINT_STYLE`: `"pulse"` (der Stein pulsiert) und
  `"outline"` (statischer, farbiger Rahmen, Konstante `FARB_HINWEIS`).
  Die Markierung endet nach `GameConfig.HINT_DURATION` Sekunden
  (Einmal-Timer im Controller) oder beim nächsten Brett-Klick.
- **HUD-Meldung (`show_message`, T34):** Vorübergehende Textmeldung in
  der HUD-Leiste (`MeldungLabel` in `scenes/hud.tscn`), z. B.
  „Kein Zug mehr möglich“ bei `no_move_available`. Sie blendet sich
  nach `GameConfig.HINT_DURATION` Sekunden selbst wieder aus.
- **Einfacher Modus:** Die Einstellung `dim_blocked_tiles` (Abschnitt
  `[game]` in `user://settings.cfg`, Standard `true`), schaltbar per
  Schalter „Einfacher Modus: blockierte Steine abdunkeln“ im
  Einstellungsmenü (T44). Ist sie aus, werden blockierte Steine nicht
  mehr abgedunkelt; der Zustand `BLOCKED` bleibt logisch bestehen und
  der Klick darauf weiterhin nicht wählbar (mit Feedback: Schütteln
  und Ton). Auswahlrahmen und Hinweis bleiben immer sichtbar. Das
  Aussehen der Abdunklung bestimmt die Farbkonstante `FARB_BLOCKIERT`
  in `scripts/view/tile_view.gd`.