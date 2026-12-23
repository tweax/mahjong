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