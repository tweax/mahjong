# Handbuch – Phase 3: Darstellung und Steuerung des Bretts

Diese Seite beschreibt, wie die Steine auf dem Brett gezeichnet werden.
Geltende Regeln für alle Aufgaben dieser Phase: Anker/Container statt
fester Pixelpositionen; UI-Tests mit 1920x1080 und 3440x1440.

## T21 – TileView: Ein Stein als Szene mit vier Zuständen

### Was wurde gebaut

- `scenes/tile_view.tscn`: Die Szene eines einzelnen Spielsteins. Sie hat
  drei Kinder: `Hintergrund` (die Fläche mit der Platzhalterfarbe),
  `Bild` (ein `TextureRect` für spätere Stein-Grafiken aus Themes) und
  `Rahmen` (der helle Rand für den Zustand "gewählt", standardmäßig
  unsichtbar).
- `scripts/view/tile_view.gd`: Das Skript der Szene (`TileView`). Es kennt
  die vier Zustände `FREE` (normal), `BLOCKED` (abgedunkelt),
  `SELECTED` (heller Rahmen, leicht größer) und `HINT` (pulsierend).
- `scripts/view/board_geometry.gd`: Rechnet die Bildschirmsposition eines
  Steins aus seiner Rasterposition (`BoardGeometry.tile_position()`).
- `scenes/debug/tile_view_test.tscn` + `scripts/debug/tile_view_test.gd`:
  Die manuelle Testszene: vier Steine, Zustände per Tasten umschalten.
- `tests/test_board_geometry.gd`: Automatische Tests für die
  Positionsrechnung.

### So funktioniert es (Schritt für Schritt)

1. **Positionsrechnung:** Ein Stein belegt 2x2 Rasterzellen. Jede Zelle
   ist `GameConfig.CELL_SIZE` (64x88 px) groß. Also liegt ein Stein bei
   Rasterposition (4, 2) oben links bei x = 4 * 64 = 256 px und
   y = 2 * 88 = 176 px. Jeder Stapel-Ebene werden `GameConfig.LAYER_OFFSET`
   (-8, -8) addiert, damit Stapel optisch unterscheidbar sind.
2. **Die Szene:** `TileView` ist ein `Control`. Die Größe kommt aus
   `GameConfig.TILE_SIZE` (128x176 px), der Drehpunkt (`pivot_offset`)
   liegt in der Mitte, damit der Stein bei SELECTED/HINT von der Mitte
   aus wächst. `mouse_filter = MOUSE_FILTER_IGNORE`: Die View fängt
   keine Mausklicks ab (Klick-Erkennung kommt mit T24 über das Brett).
3. **Die Zustände:** `set_visual_state()` setzt immer zuerst den
   Grundzustand zurück (`_reset_to_base()`) und wendet dann den neuen
   Zustand an:
   - `BLOCKED`: `modulate` dunkelt die ganze View ab.
   - `SELECTED`: Der `Rahmen` wird eingeblendet und die Skala auf 1.06.
   - `HINT`: Ein endloser Tween (`create_tween()` + `set_loops()`)
     lässt die Größe weich pulsieren (1.0 <-> 1.10). Vor jedem neuen
     Puls wird der alte mit `kill()` gestoppt.
4. **Platzhalterfarbe:** Solange kein Theme geladen ist (ab T29),
   bekommt jeder Stein eine eigene Farbe: aus dem Namen der Steinart
   (`bamboo_3` ... ) wird ein Farbton berechnet. Wichtig: Jeder Stein
   bekommt einen EIGENEN Stil, sonst würde eine Farbänderung alle
   Steine färben.
   Seit K33 entscheidet nur `_update_placeholder_visibility()` über die
   Sichtbarkeit: Sobald ein gültiges Bild gesetzt ist
   (`set_texture(textur)`), wird die Platzhalterfläche ausgeblendet;
   `set_texture(null)` (z. B. Theme ohne Bild für diese Steinart)
   blendet sie wieder ein. Die Zustands-Effekte (Abdunkeln, Rahmen,
   Pulsieren) bleiben davon unberührt.

### Manuell testen

1. Die Szene `scenes/debug/tile_view_test.tscn` im Editor öffnen und
   mit F5 starten.
2. Tasten drücken: **1** = frei, **2** = blockiert, **3** = gewählt,
   **4** = Hinweis (pulsierend). Pfeiltasten links/rechts wählen den
   markierten Stein (weißer Rahmen) aus.
3. Prüfen (auch bei 3440x1440): Alle vier Zustände sind klar
   unterscheidbar.

### Wo ändere ich was?

| Änderung | Datei / Stelle |
|---|---|
| Dunkelfarbe, Rahmen-Farbe, Puls-Geschwindigkeit/Größe | `scripts/view/tile_view.gd`, Konstanten `FARB_*`, `SKALA_*`, `DAUER_HINWEIS_PULS` |
| Steingröße oder Stapel-Versatz | `scripts/config/game_config.gd` (`TILE_SIZE`, `CELL_SIZE`, `LAYER_OFFSET`) |
| Die Positions-Rechnung | `scripts/view/board_geometry.gd` (`tile_position()`); ZUERST den Test `tests/test_board_geometry.gd` anpassen! |
| Der Aufbau der Szene (Kinder) | `scenes/tile_view.tscn` |
| Die Platzhalterfarben-Regel | `scripts/view/tile_view.gd` (`_placeholder_color()`, Konstanten `PLATZHALTER_SAETTIGUNG`, `PLATZHALTER_HELLHEIT`) |
| Wann die Platzhalterfarbe sichtbar ist (K33) | `scripts/view/tile_view.gd` (`_update_placeholder_visibility()`); Tests: `tests/test_tile_view_platzhalter.gd` |

### Typische Änderungen

- **"Der Puls soll langsamer sein":** `DAUER_HINWEIS_PULS` in
  `tile_view.gd` erhöhen (Wert in Sekunden pro Halbschritt).
- **"Stapel soll stärker hervorstehen":** `LAYER_OFFSET` in
  `game_config.gd` z. B. auf (-12, -12) setzen.
- **"Neuer Zustand X":** enum `VisualState` in `tile_view.gd` ergänzen,
  den Fall im `match` in `set_visual_state()` bauen und in der
  Testszene eine neue Taste zuordnen.

### Begriffe

- **View:** Die Darstellung eines Datensatzes (hier: eines Steins).
  Die Logik (`scripts/logic/`) weiß nichts von Views.
- **Zustand (State):** Eine erlaubte Anzeige-Form eines Steins
  (frei, blockiert, gewählt, Hinweis).
- **Tween:** Eine Animation über die Zeit, z. B. das Pulsieren.
- **Rasterzelle:** Die Hälfte eines Steins (64x88 px); Steine liegen
  immer auf halben Zellabständen (siehe `docs/spec/04_datenmodelle.md`).
- **pivot_offset:** Der Punkt, von dem aus ein `Control` skaliert bzw.
  gedreht wird.

## T22 – BoardView: Alle Steine aufbauen und positionieren

### Was wurde gebaut

- `scripts/view/board_view.gd`: Die Klasse `BoardView` (ein `Node2D`,
  ein Kind der Spiel-View). Sie legt für jeden Stein des Bretts eine
  `TileView` an, positioniert sie mit `BoardGeometry` und hält die
  FREE/BLOCKED-Zustände synchron zur Brett-Logik.

### So funktioniert es (Schritt für Schritt)

1. **Aufbau (`build(board)`):** Zuerst werden alte Views entfernt
   (`_alle_views_entfernen()`), dann die Größe gesetzt und finally pro
   Stein eine View erzeugt. Wichtig: `build()` ist bewusst auch für
   einen zweiten Aufruf gebaut (neues Spiel mit demselben Brett).
2. **Reihenfolge beim Erzeugen:** Die View wird erst in den Raum gehängt
   (`add_child()`), dann wird `setup(Stein)` aufgerufen. Grund: `setup()`
   braucht die Kinder der Szene (`@onready`-Variablen wie `Hintergrund`),
   die erst beim Hereinkommen in den Baum gesetzt werden (dasselbe Muster
   wie in der T21-Testszene `scripts/debug/tile_view_test.gd`).
3. **Position und Zeichen-Reihenfolge:** Die Bildschirmsposition kommt
   aus `BoardGeometry.tile_position()` (Rechnung steht in
   `scripts/view/board_geometry.gd`). `z_index = Stein.z` sorgt dafür,
   dass höhere Stapel-Ebenen immer über niedrigeren gezeichnet werden.
4. **Zustände (`refresh_free_states()`):** Pro Stein wird gefragt:
   `board.is_tile_free(Stein)`? Freie Steine bekommen `FREE`, blockierte
   `BLOCKED`. Gewählt (`SELECTED`) und Hinweis (`HINT`) schaltet T24
   bzw. T34 ein.
5. **Zugriff von außen:** `get_view(tile)` liefert die View zu einem
   Stein, `remove_tile_view(tile)` hängt sie vorübergehend aus (für den
   Rückgängig-Zug, T34), `restore_tile_view(tile)` hängt sie wieder ein.
   `get_board_size()` liefert die Brett-Größe für das Einpassen (T23).

### Manuell testen

1. Im Editor eine leere Node2D-Szene anlegen, das Skript
   `scripts/view/board_view.gd` anhängen und die Szene starten.
2. Im Skript kurz `build(BoardGenerator.generate(
   LayoutLoader.load_from_file("res://data/layouts/turtle.json"), 1))`
   in `_ready()` aufrufen (oder die Zeile in der Godot-Konsole
   nachstellen).
3. Prüfen: Alle 144 Steine liegen in Turtle-Form; blockierte Steine sind
   abgedunkelt. Nach `remove_tile_view()` eines freien Steins fehlt er
   sichtbar; `restore_tile_view()` bringt ihn zurück.

### Wo ändere ich was?

| Änderung | Datei / Stelle |
|---|---|
| Wie ein Zustand gesetzt wird | `scripts/view/tile_view.gd` (`set_visual_state()`) |
| Positions-Rechnung | `scripts/view/board_geometry.gd` (`tile_position()`) |
| Aufbau des Bretts (welche Layout-Datei) | Aufrufer von `build()` (ab T23/T25) bzw. `data/layouts/` |
| Brett-Größe für das Einpassen | `get_board_size()` in `scripts/view/board_view.gd` |

### Begriffe

- **BoardView:** Die Sammel-Darstellung aller Steine eines Bretts; sie
  übersetzt Brett-Zustände (Logik) in Stein-Zustände (Darstellung).
- **z_index:** Die Zeichen-Reihenfolge: Höhere `z_index`-Werte werden
  später (also sichtbar darüber) gezeichnet.

## T23 – BoardFit: Einpassen und Zentrieren

### Was wurde gebaut

- `scripts/view/board_fit.gd`: Die Klasse `BoardFit` (ein `RefCounted`,
  nur rechnen, keine Nodes). `compute()` liefert die einheitliche
  Skalierung und den zentrierten Versatz, mit dem das Brett in den
  Spielbereich (GameFrame) passt.
- `scripts/view/board_area.gd`: Die Klasse `BoardArea` (ein `Control`,
  die Brett-Fläche im GameFrame). Sie enthält die `BoardView` und passt
  das Brett bei jeder Größenänderung neu an.

### So funktioniert es (Schritt für Schritt)

1. **Die Einpass-Rechnung (`BoardFit.compute()`):** Vom Spielbereich
   darf das Brett höchstens `fill_ratio` (Standard:
   `GameConfig.BOARD_FILL_RATIO`, also 95 Prozent) ausfüllen. Pro Achse
   wird die nötige Skalierung gerechnet; die KLEINERE gewinnt. So passt
   das Brett in beide Richtungen hinein, und da es nur EINE Skalierung
   für x und y gibt, wird nie verzerrt.
2. **Zentrieren:** Der Rest (Spielbereich minus skaliertes Brett) wird
   halbiert: links/rechts und oben/unten bleibt gleich viel Luft.
3. **Warum breite Fenster dasselbe Ergebnis liefern:** `compute()`
   rechnet ausschließlich mit der Größe der `BoardArea` (dem Platz
   unter der HUD-Leiste im GameFrame), nie mit der Fenstergröße. In einem
   21:9- oder 32:9-Fenster ist der GameFrame nach `FrameCalculator`
   gleich groß (1920x1080) und damit auch die `BoardArea`, das Ergebnis
   ist also identisch – das breitere Fenster zeigt nur mehr Hintergrund.
4. **Die Fläche (`BoardArea`):** Liegt seit K29 unter der HUD-Leiste im
   `VBoxContainer` `Inhalt` des GameFrames und lauscht auf das
   `resized`-Signal der eigenen Fläche. Bei jeder Änderung:
   `BoardFit.compute()` mit der eigenen Größe (das ist der Platz unter
   der HUD-Leiste, nie die ganze GameFrame- oder
   Fenstergröße), dann `position` (Versatz) und `scale` (einheitlich) auf
   die `BoardView` anwenden. `set_board()` baut eine neue Partie auf;
   `get_board_view()` liefert die Ansicht für T24.
5. **Sonderfall leeres Brett:** Bei Größe 0 kommt sicher
   `{"scale": 0.0, "offset": (0,0)}` zurück, nie eine Division durch 0.

### Manuell testen

1. Das Spiel ist ab T25 verdrahtet; bis dahin kann man die Rechnung
   nachstellen: `BoardFit.compute(Vector2(1920, 1496),
   Vector2(1920, 1080))` in der Godot-Konsole ausführen.
2. Erwartet: Skala ≈ 0.686 (die Höhen-Grenze gewinnt), Versatz ≈
   (0, 68.4) – das Brett steht mittig, der 32:9-Test im Test-Runner
   (`tests/test_board_fit.gd`) prüft alle Fenstergrößen automatisch.

### Wo ändere ich was?

| Änderung | Datei / Stelle |
|---|---|
| Die Einpass-Regel selbst | `scripts/view/board_fit.gd` (zuerst Test ändern!) |
| Wie viel Prozent gefüllt werden darf | `GameConfig.BOARD_FILL_RATIO` in `scripts/config/game_config.gd` |
| Wann neu eingepasst wird | `_on_selbst_resized()` in `scripts/view/board_area.gd` |
| Der GameFrame-Aufbau (Warum 16:9) | `scripts/view/frame_calculator.gd` |

### Typische Änderungen

- **"Das Brett soll mehr/weniger Platz füllen":** `BOARD_FILL_RATIO` in
  `scripts/config/game_config.gd` ändern (höher = näher an den Rand,
  niedriger = mehr Luft). Danach den Test-Runner laufen lassen
  (`tests/test_board_fit.gd` prüft die Rechnung automatisch).
- **"Die Einpass-Regel soll anders rechnen"** (z. B. oben mehr Luft
  lassen statt immer mittig): ZUERST den Test in
  `tests/test_board_fit.gd` an die neue Regel anpassen, dann
  `scripts/view/board_fit.gd` (`_einheitliche_skalierung()` und/oder
  `_zentrierter_versatz()`) umschreiben. So bleibt der Test die
  Sicherheitsleine für die Rechnung.
- **"Das Brett soll bei Fensteränderung nicht sofort neu eingepasst
  werden":** das `resized`-Signal bzw. `_on_selbst_resized()` in
  `scripts/view/board_area.gd` anpassen (z. B. Entprellen/Einlesen
  verzögern).

### Begriffe

- **GameFrame:** Das 16:9-Rechteck im Fenster, in dem das Spiel
  stattfindet. Alle Einpass-Rechnungen nutzen seine Größe.
- **fill_ratio:** Der erlaubte Anteil des Spielbereichs, den das Brett
  ausfüllen darf (0 bis 1); Standard 0.95 aus `GameConfig`.
- **Einheitliche Skalierung:** Dieselbe Zahl für x und y; dadurch bleibt
  das Brett unverzerrt.
## T24 – TilePicker: Welcher Stein liegt unter einem Brett-Punkt?

### Was wurde gebaut

- `scripts/view/tile_picker.gd`: Die Klasse `TilePicker` (ein `RefCounted`,
  nur rechnen, keine Nodes). `pick(board, board_point)` sucht den Stein
  unter einem Punkt in Brettkoordinaten.
- `tests/test_tile_picker.gd`: Sechs automatische Tests, u. a. das
  Zahlenbeispiel aus dem Spec, entfernte Steine, Punkte außerhalb des
  Bretts, Skalierung/Versatz, die Rechteck-Grenzenregel und leere Bretter.
- Hinweis: Der Maus-Teil (Umrechnung der Bildschirm-Koordinaten mit
  Skala/Versatz der `BoardArea`, Signale `tile_clicked`/`tile_hovered`)
  war die Korrekturaufgabe **K20** – erledigt, siehe Abschnitt K20 unten.

### So funktioniert es (Schritt für Schritt)

1. **Treffer-Rechteck:** Jeder Stein bekommt ein Rechteck: oben links aus
   `BoardGeometry.tile_position(tile)` (Rasterposition mal Zellgröße plus
   Stapel-Versatz), Größe `GameConfig.TILE_SIZE` (128x176 px).
2. **Grenzen-Regel:** `Rect2.has_point()` rechnet die linke/obere Kante
   zum Rechteck, die rechte/untere Kante nicht dazu. Dadurch überlappen
   sich aneinandergrenzende Rechtecke nie doppelt – jeder Punkt gehört
   pro Ebene höchstens zu einem Stein.
3. **Stapel:** Enthält mehrere Rechtecke den Punkt, gewinnt der Stein mit
   der höheren Ebene (z) – der optisch vorderste. Bei gleicher Ebene
   gewinnt der zuerst Gefundene; das ist gleichwertig, die Steine „von der
   höchsten Ebene abwärts" zu prüfen (Spec-Formulierung).
4. **Entfernte Steine zählen nie:** Steine mit `removed = true` werden
   übersprungen und können nie getroffen werden.
5. **Keine Eingabe, keine Nodes:** `pick()` bekommt den Punkt bereits in
   Brett-Pixeln. Die Umrechnung der Bildschirm-Position (Skala/Versatz
   aus der `BoardArea`) macht der Aufrufer – das ist Aufgabe K20
   (Abschnitt unten).

### Zahlenbeispiel (aus dem Spec)

Stapel A (z = 0), B (z = 1), C (z = 2, entfernt) auf Rasterposition (4, 2):

- A: oben links (4·64, 2·88) = (256, 176) bis (384, 352).
- B: (256−8, 176−8) = (248, 168) bis (376, 344).
- C: (240, 160) bis (368, 336) – aber entfernt.
- Punkt (300, 250): trifft A, B und das entfernte C → Ergebnis: **B**
  (höchste Ebene unter den treffbaren Steinen).

### Manuell testen

1. Test-Runner ausführen: `& $env:GODOT_BIN --headless --path . -s
   res://tests/run_tests.gd` – alle Tests inklusive `test_tile_picker.gd`
   müssen grün sein.
2. Wichtig nach dem Anlegen einer neuen `class_name`-Datei: einmalig
   `--headless --import` ausführen, damit die globale Klasse registriert
   ist (sonst findet der Test-Runner `TilePicker` nicht).

### Wo ändere ich was?

| Änderung | Datei / Stelle |
|---|---|
| Die Treffer-Regel selbst | `scripts/view/tile_picker.gd` (`pick()`); ZUERST den Test `tests/test_tile_picker.gd` anpassen! |
| Steingröße der Treffer-Rechtecke | `GameConfig.TILE_SIZE` in `scripts/config/game_config.gd` |
| Lage oben links der Rechtecke | `BoardGeometry.tile_position()` in `scripts/view/board_geometry.gd` |
| Maus-Umrechnung (Bildschirm → Brett) | `scripts/view/board_area.gd` (`zu_brettkoordinaten()`), siehe Abschnitt K20 unten |

### Begriffe

- **Treffer-Rechteck:** Der rechteckige Bereich, in dem ein Punkt als
  Treffer für einen Stein zählt.
- **Reine Rechnung:** Funktionen, die nur rechnen und weder Spielzustand
  noch Oberfläche anfassen (keine Nodes, keine Signale).

## K20 – BoardArea: Mausposition in Brettkoordinaten umrechnen und Signale senden

### Was wurde gebaut

- `scripts/view/board_area.gd` (geändert): Die zwei Signale
  `tile_clicked(tile)` und `tile_hovered(tile)`, der Godot-Handler
  `_gui_input()` für Linksklicks und Mausbewegungen sowie die statische
  Funktion `zu_brettkoordinaten(maus_position, versatz, skalierung)`.
- `tests/test_board_area.gd`: Vier automatische Tests für die
  Umrechnung – die Zahlenbeispiele aus dem Spec (Skala 1.0 ohne Versatz,
  Skala 0.5 mit Versatz (160, 90)), ein Klick daneben und der Schutz vor
  Division durch 0 (Skalierung 0.0).

### So funktioniert es (Schritt für Schritt)

1. **Ereignisse:** `_gui_input()` bekommt alle Maus-Ereignisse der
   Fläche; `event.position` ist schon relativ zum eigenen Ursprung. Die
   Stein-Views sind Mausklick-ignoriert (`MOUSE_FILTER_IGNORE`), deshalb
   kommt der Klick hierher und nicht in eine `TileView`.
2. **Umrechnung:** `zu_brettkoordinaten()` rechnet
   `brett_punkt = (maus_position - versatz) / skalierung`, mit Versatz
   und Skalierung genau aus dem `BoardFit`-Ergebnis (das steht auf der
   `BoardView`). Bei Skalierung 0 (z. B. leeres Brett) kommt sicher
   `Vector2.ZERO` zurück, nie eine Division durch 0.
3. **Treffer suchen:** `TilePicker.pick(_board, brett_punkt)` findet den
   Stein (bei Stapeln den obersten); entfernte Steine zählen nie mit.
4. **Signale:** Bei Linksklick wird `tile_clicked` gesendet, bei der
   Mausbewegung `tile_hovered` – jeweils nur bei Treffer. Klicks ins
   Leere und Hovers über freiem Brett senden kein Signal. `tile_hovered`
   feuert nur beim Wechsel auf einen anderen Stein, nicht bei jeder
   Mausbewegung (Merk-Variable `_hover_stein`).
5. **Brett-Merkmal:** `set_board()` merkt das Brett zusätzlich in
   `_board`, damit die Klick-Erkennung ohne die `BoardView` zu fragen
   rechnen kann; ohne Brett (`_board == null`) passiert nichts.

### Zahlenbeispiel (aus dem Spec)

Einpass-Ergebnis: Skalierung 0.5, Versatz (160, 90). Maus auf
(310, 215) → Brettkoordinaten ((310 − 160) / 0.5, (215 − 90) / 0.5) =
(300, 250). Laut T24-Zahlenbeispiel liegt (300, 250) in den Rechtecken
der Steine A (Ebene 0) und B (Ebene 1) → `pick` liefert **B** →
`tile_clicked(B)` bzw. `tile_hovered(B)`. Ein Klick auf (50, 50) rechnet
auf (−220, −80) um: außerhalb aller Rechtecke → kein Signal.

### Manuell testen

1. Test-Runner ausführen: `& $env:GODOT_BIN --headless --path . -s
   res://tests/run_tests.gd` – alle Tests inklusive `test_board_area.gd`
   müssen grün sein.
2. UI-Regel: in der Spiel-Szene (sobald T25 sie verdrahtet) mit 1920x1080
   und 3440x1440 prüfen: Klick auf einen Stein meldet genau diesen Stein,
   Klicks daneben nichts; das Einpass-Ergebnis ist in beiden Fenstern
   identisch (die `BoardArea` misst immer ihre eigene Größe).

### Wo ändere ich was?

| Änderung | Datei / Stelle |
|---|---|
| Die Umrechnungs-Regel (Maus → Brett) | `scripts/view/board_area.gd` (`zu_brettkoordinaten()`); ZUERST den Test `tests/test_board_area.gd` anpassen! |
| Was bei Klick/Hover passiert (Signale) | `scripts/view/board_area.gd` (`_klick_verarbeiten()`, `_hover_verarbeiten()`) |
| Die Treffer-Regel (welcher Stein gewinnt) | `scripts/view/tile_picker.gd` (`pick()`); Test `tests/test_tile_picker.gd` |
| Skala/Versatz der Umrechnung | entsteht in `BoardFit.compute()` (`scripts/view/board_fit.gd`) und steht auf der `BoardView` |

### Begriffe

- **Brettkoordinaten:** Pixelpositionen im unskalierten, unverschobenen
  Brett (das Koordinatensystem, in dem `BoardGeometry` rechnet).
- **Hover:** Die Maus ohne Klick über einem Objekt bewegen.

## T25 – Game-Szene verdrahten

### Was wurde gebaut

- `scenes/game.tscn`: Die Spiel-Szene. Der Wurzel-Knoten `Game` (Control)
  trägt das Script `game_controller.gd`; der Knoten `GameFrame` ist ein
  Control mit dem Script `game_frame.gd` (wie in `main_menu.tscn` –
  GameFrame ist ein Script, keine eigene Szene); darin liegt die
  `BoardArea` über den vollen GameFrame (`anchors_preset = 15`). Ein
  `StatusLabel` zeigt vorübergehend einen Text; das echte HUD kommt mit
  T26.
- `scripts/game/game_controller.gd`: Der Steuermann, der Session, Brett
  und Eingabe verbindet.

### So funktioniert es (Schritt für Schritt)

1. **Start (`_start_partie()`):** Das Turtle-Layout wird über
   `LayoutLoader` geladen, ein Zufalls-Seed per
   `RandomNumberGenerator` gezogen und in die Konsole geschrieben
   (Nachstellbarkeit). Danach startet die Session (`session.start(layout,
   seed)`), das Brett landet über `BoardArea.set_board()` in der Ansicht,
   und `GameEvents.game_started(layout_id, theme_id)` geht an die
   Autoload-Listener.
2. **Zeit:** `_process(delta)` ruft jeden Bild `session.tick(delta)` auf;
   die Spielzeit zählt nur im Zustand PLAYING (Pause stoppt sie).
3. **Eingabe:** `BoardArea.tile_clicked` ist direkt mit
   `session.on_tile_clicked` verbunden – der Controller schreibt die
   Klick-Regeln nicht selbst. Ungültige Klicks (blockierte Steine, Leere)
   stören nichts, weil die Session sie einfach ignoriert.
4. **Darstellung über Signale:** Die Session kennt die Ansicht nicht; der
   Controller lauscht auf ihre Signale und übersetzt: `tile_selected` /
   `tile_deselected` / `selection_invalid` setzen die
   Hervorhebung (`TileView.VisualState.SELECTED`/`FREE`), `pair_removed`
   lässt beide Views per Tween verblassen (`modulate:a` auf 0 innerhalb
   von `GameConfig.ANIMATION_DURATION`) und danach werden die Views
   ausgehängt und `refresh_free_states()` aufgerufen, `undo_done` hängt
   die Views per `restore_tile_view()` wieder ein, `board_shuffled`
   baut die `BoardView` komplett neu auf, `game_finished` wird als
   `GameEvents.game_finished(result)` weitergereicht.

### Manuell testen

1. `& $env:GODOT_BIN --headless --path . res://scenes/game.tscn --quit-after 30`
   darf ohne ERROR/WARNING laufen und die Seed-Nummer ausgeben.
2. UI-Regel: Partie mit der Maus bis zum Sieg spielen, bei 1920x1080 und
   3440x1440; ungültige Klicks (blockierte Steine, Klick ins Leere) dürfen
   das Spiel nicht stören.

### Wo ändere ich was?

| Änderung | Datei / Stelle |
|---|---|
| Start-Layout (Stufe 1: turtle.json) | `scripts/game/game_controller.gd` (`LAYOUT_PFAD`) |
| Dauer des Entfernen-Fades | `GameConfig.ANIMATION_DURATION` (`scripts/config/game_config.gd`) |
| Klick-Regeln (was ein Klick bewirkt) | `scripts/logic/game_session.gd` – NICHT im Controller |
| Aufbau der Spiel-Szene (Knoten, Skripte) | `scenes/game.tscn` |

### Begriffe

- **Verdrahten:** Die Bauteile (Session, Brett, Eingabe) werden über
  Signale lose verbunden, statt dass eines alles direkt aufruft.
- **Tween:** Eine Animation über die Zeit; hier senkt er die Deckkraft
  (`modulate:a`) einer Stein-View auf 0, bevor sie ausgehängt wird.

## T26 – HUD im Spielbereich

### Was wurde gebaut

- `scenes/hud.tscn`: Die HUD-Szene. Seit K29 eine Leiste: Die Wurzel
  (`Hud`) ist ein `HBoxContainer` mit `ZeitLabel` und `SteineLabel`
  links, einem Füllelement (`Abstand`, Expand) und rechts der
  `KnopfLeiste` (HBox) mit den sechs Buttons `MenuButton`, `NeuButton`,
  `HinweisButton`, `UndoButton`, `MischButton`, `PauseButton`
  (Mindesthöhe 64 px, nebeneinander, ohne Expand). Die Szene sitzt als
  oberstes Kind im `VBoxContainer` `Inhalt` des GameFrames; die Höhe
  setzt `hud.gd::_ready()` auf `GameConfig.HUD_BAR_HEIGHT` (96 px);
  das `BoardArea` sitzt darunter und wird nicht überdeckt.
- `scripts/ui/hud.gd`: Das Skript der Szene (`Hud`). Es zeigt die
  Werte der Session an und sendet Klicks auf die sechs Buttons als
  Signale weiter – es rechnet nichts selbst.

### So funktioniert es (Schritt für Schritt)

1. **Werte anzeigen:** `update_time(seconds)` formatiert die Sekunden
   als `mm:ss` (`%02d:%02d`) und schreibt sie ins `ZeitLabel`;
   `update_remaining(count)` zeigt die Rest-Steine an. Der
   `GameController` ruft beides in `_process()` jeden Frame auf; die
   HUD entscheidet nur, wie die Zahlen aussehen.
2. **Sechs Buttons:** `MenuButton`, `NeuButton`, `HinweisButton`,
   `UndoButton`, `MischButton`, `PauseButton` senden die Signale
   `menu_pressed`, `new_game_pressed`, `hint_pressed`,
   `undo_pressed`, `shuffle_pressed`, `pause_pressed`. Der Controller
   verbindet sie in `_ready()` mit den echten Aktionen (Menü →
   SceneRouter, Neu → neue Partie, Hinweis/Undo/Mischen → Session,
   Pause → Umschalter zwischen Pausieren und Fortsetzen).
3. **Buttons sperren:** `set_button_enabled(name, enabled)` sperrt
   oder entsperrt einen Button bei seinem Namen (`"menu"`,
   `"new_game"`, `"hint"`, `"undo"`, `"shuffle"`, `"pause"`). Die
   Regel WELCHE Aktionen wann erlaubt sind kommt mit T28; bis dahin
   sind alle Buttons aktiv.
4. **Keine Überlappung mit dem Brett (Korrekturen K25/K29):** Das HUD
   sitzt als eigene Leiste mit fester Höhe am oberen Rand des
   GameFrames; das Brett liegt darunter in der restlichen Fläche und
   wird nicht verdeckt – alle Steine sind anklickbar. Defensive:
   Auch rein anzeigende Knoten (Wurzel-`Control`, `MarginContainer`,
   Container, Labels, Abstände) sind auf `MOUSE_FILTER_IGNORE` gesetzt;
   nur die Buttons fangen Klicks ab (`Stop`).
5. **Keine Logik:** Die HUD kennt keine Session-Zustände und keine
   Regeln. Sie zeigt Zahlen an und leitet Klicks weiter – wie die
   `BoardArea` bei den Steinen.
6. **Übersetzungsschlüssel:** Alle Texte sind `tr("HUD_...")`-Schlüssel;
   bis T42 (Übersetzungen) erscheint der Schlüsselname selbst als Text
   – das ist gewollt.

### Manuell testen

1. `& $env:GODOT_BIN --headless --path . res://scenes/game.tscn
   --quit-after 60` darf ohne ERROR/WARNING laufen; die HUD-Werte
   (Zeit zählt, Steine 144) erscheinen direkt beim Start.
2. UI-Regel: Partie mit der Maus spielen (1920x1080 UND 3440x1440):
   Alle Steine auf dem Brett sind anklickbar (die HUD-Leiste überdeckt
   das Feld nicht); die sechs Buttons stehen nebeneinander in der
   Leiste oben und sind anklickbar; die Werte ändern sich beim
   Spielen mit. Pause hält die Zeit an, ein zweiter Klick setzt fort.

### Wo ändere ich was?

| Änderung | Datei / Stelle |
|---|---|
| Die angezeigten Werte und ihr Aussehen | `scenes/hud.tscn` (Labels) bzw. `scripts/ui/hud.gd` (`update_time()`, `update_remaining()`) |
| Das Zeitformat (z. B. mit Stunden) | `scripts/ui/hud.gd` (`update_time()`) |
| Die Texte der Beschriftungen/Buttons | `scenes/hud.tscn` (Label-/ButtonTexte, `HUD_...`-Schlüssel) |
| Wo die HUD-Leiste sitzt und wie hoch sie ist | `scenes/game.tscn` (`Inhalt`-Container, `size_flags`) bzw. `GameConfig.HUD_BAR_HEIGHT` (Leistenhöhe) |
| Was ein Knopf auslöst | `scripts/game/game_controller.gd` (Signal-Verbindungen in `_ready()`, `_on_pause_gedrueckt()`) |
| Wann Buttons gesperrt werden | ab T28: Aufrufer von `set_button_enabled()` (Controller) |

### Begriffe

- **HUD (Head-Up Display):** Die Informations- und Knopfleiste im
  Spielbild: Zeit, Rest-Steine und die sechs Aktions-Buttons.
- **HUD-Leiste (seit K29):** Das HUD steht als Leiste mit fester Höhe
  (`GameConfig.HUD_BAR_HEIGHT`) am oberen Rand des GameFrames
  (nicht des Fensters): Zeit und Reststeine links, Buttons rechts in
  einer Reihe, das Brett darunter. Es überdeckt das Brett nicht; alle
  Steine sind ohne Klick-Weiterleitung anklickbar.

## T28 – Skalierungstest Phase 3

### Was wurde gebaut

- `docs/test_report.md`: Die Testbericht-Datei für manuelle Befunde. Der
  Abschnitt T28 enthält die Tabelle mit den sieben Fenstergrößen (F1 bis
  F7); die Spalten "Befund" füllt der Entwickler nach der manuellen
  Prüfung ein.
- `scenes/game.tscn` (geändert): Der Knoten `ResolutionTester` hängt jetzt
  auch an der Spiel-Szene. Damit lässt sich das ECHTE Spiel (echtes Brett,
  echtes HUD) mit F1 bis F7 durch die sieben Fenstergrößen schalten.
- `scripts/debug/resolution_tester.gd` (nur Kopfkommentar): vermerkt die
  Einbindung in der Spiel-Szene. Die Tasten-Logik selbst ist unverändert;
  der Debug-Build-Schutz (`OS.is_debug_build()`) war schon vorher drin.

### So funktioniert es (Schritt für Schritt)

1. **Sieben Fenstergrößen:** F1 = 1280x720, F2 = 1920x1080 (Referenz),
   F3 = 1920x1200, F4 = 2560x1080, F5 = 3440x1440, F6 = 3840x2160 (4K),
   F7 = 3840x1080 (32:9). Die Liste steht in `TEST_GROESSEN`.
2. **Was zu prüfen ist (pro Größe):** Das Brett bleibt unverzerrt,
   zentriert und vollständig sichtbar; die Steine bleiben anklickbar; bei
   den breiten Formaten (F4, F5, F7) sind Brett und HUD gleich groß und
   an der gleichen Position wie bei 16:9 mit gleicher Höhe – das breitere
   Fenster zeigt nur mehr Hintergrund.
3. **Warum das rechnerisch schon abgesichert ist:** Die Rechnung dahinter
   decken `tests/test_frame_calculator.gd` (Spielbereich bei sieben
   Fenstergrößen) und `tests/test_board_fit.gd` (Skalierung/Zentrierung)
   automatisch ab. Der manuelle Teil prüft, was nur im echten Fenster
   sichtbar/klickbar ist.
4. **Befunde:** Ergebnisse kommen in die Tabelle in `docs/test_report.md`.

### Manuell testen

1. `& $env:GODOT_BIN --path . res://scenes/game.tscn` starten (ECHTES
   Fenster, nicht Headless) und mit F1 bis F7 durchschalten.
2. Pro Größe die Prüfspalten in `docs/test_report.md` abhaken und den
   Befund eintragen.

### Wo ändere ich was?

| Änderung | Datei / Stelle |
|---|---|
| Eine Fenstergröße ändern oder ergänzen | `scripts/debug/resolution_tester.gd` (`TEST_GROESSEN`) |
| Die Prüfspalten der manuellen Prüfung | `docs/test_report.md` (Tabelle T28) |
| Die Einpass-Rechnung hinter den Prüfspalten | `scripts/view/board_fit.gd` bzw. `scripts/view/frame_calculator.gd` – ZUERST die Tests anpassen! |

### Begriffe

- **Testbericht:** Die Datei `docs/test_report.md`, in der manuelle
  Prüfbefunde gesammelt werden; automatische Läufe macht der Test-Runner.
- **Debug-Build-Schutz:** Der ResolutionTester reagiert nur, wenn
  `OS.is_debug_build()` true ist – im Release-Spiel können die Spieler die
  Fenstergröße nicht verstellen.