# 05 – Architektur

## Autoloads (Reihenfolge)
**Stufe 1:** 1. `GameLog` – Log mit Präfix. 2. `GameEvents` – Signalbus (`game_started`, `game_finished`). 3. `SettingsManager` – Einstellungen laden/speichern/anwenden (nutzt `SettingsStore`). 4. `AudioManager` – Sounds und Busse. 5. `ThemeManager` – Themes scannen, aktuelles Theme, Texturen. 6. `StatsManager` – Statistik (nutzt `StatsStore`, hört auf `GameEvents`). 7. `SaveManager` – Spielstand-Datei. 8. `SceneRouter` – Szenenwechsel und Hintergrund.
**Stufe 2:** 9. `SteamManager` – einziger Zugriff auf GodotSteam. 10. `AchievementTracker` – hört auf `GameEvents.game_finished`, wertet aus, meldet an `SteamManager` und den lokalen Speicher.
Stufe 1 kennt keine Steam-Klassen. Stufe 2 ändert keinen Spielcode, sie hört nur zu.

## Schichten
```
 Logik (scripts/logic, RefCounted, ohne Nodes/Autoloads)
   Tile, TileKinds, MatchRules, TileSetFactory, LayoutData/Loader/Registry,
   Board, BoardGenerator, MoveHistory, HintFinder, Shuffler,
   GameSession (+ SessionCounters), Stores (Settings, Stats, Achievement), SavegameCodec
        ^ Signale                          | Aufrufe
        |                                  v
 Darstellung (scripts/view): FrameCalculator, BoardGeometry, BoardArea, BoardView, TileView, BoardFit, TilePicker, BoardCursor
 UI (scripts/ui): GameFrame, BackgroundView, HUD, Menüs, Dialoge
 Steuerung: GameController verbindet Session, View, HUD, Autoloads
 Konfiguration: GameConfig (nur Konstanten)
```

Hinweis: `BoardArea` (`scripts/view/board_area.gd`, seit T23; seit K25 rechte Hälfte des `HBoxContainer`s `Inhalt` im GameFrame, links daneben die HUD-Spalte) enthält die `BoardView` und wendet das `BoardFit`-Ergebnis bei jeder Größenänderung an.

## Fenster-Aufbau jeder Szene
```
Szene (Control, Vollbild)
  GameFrame (16:9-Spielbereich, zentriert)  <- alle Inhalte: Brett, HUD, Menüs
SceneRouter-CanvasLayer (hinten): BackgroundView (füllt das ganze Fenster)
```

## Signal-Fluss einer Partie
```
Maus/Tastatur -> BoardArea/BoardCursor --tile_clicked(tile)--> GameController
GameController -> GameSession.on_tile_clicked(tile)
GameSession --tile_selected / tile_deselected--> BoardView (Hervorhebung)
GameSession --pair_removed(a,b)--> BoardView (Animation), HUD (Zähler), AudioManager
GameSession --invalid_selection / blocked_tile_clicked--> AudioManager, TileView (Schütteln)
GameSession --hint_shown(a,b) / hints_shown(pairs)--> BoardView
GameSession --board_shuffled / undo_done--> BoardView (neu aufbauen / Stein zurück)
GameSession --state_changed(state)--> HUD, PauseOverlay, EndDialog
GameController --game_started / game_finished(result)--> GameEvents
GameEvents --> StatsManager                      (Stufe 1)
GameEvents --> AchievementTracker -> SteamManager (Stufe 2)
HUD --hint_pressed / undo_pressed / shuffle_pressed / pause_pressed--> GameController
ThemeManager --theme_changed(id)--> BoardView (Texturen setzen)
SettingsManager --setting_changed(key, value)--> AudioManager, Display, Sprache
```

## GameSession (Schnittstelle)
```gdscript
enum State { PLAYING, PAUSED, WON, STUCK }
signal tile_selected(tile: Tile)
signal tile_deselected(tile: Tile)
signal blocked_tile_clicked(tile: Tile)
signal invalid_selection(a: Tile, b: Tile)
signal pair_removed(a: Tile, b: Tile)
signal hint_shown(a: Tile, b: Tile)
signal hints_shown(pairs: Array)
signal no_move_available
signal undo_done(a: Tile, b: Tile)
signal board_shuffled
signal state_changed(new_state: int)
signal game_finished(result: Dictionary)
func start(layout: LayoutData, seed_value: int) -> void
func on_tile_clicked(tile: Tile) -> void
func request_hint() -> void
func request_all_pairs() -> void
func undo() -> void
func shuffle() -> void
func pause() -> void
func resume() -> void
func tick(delta: float) -> void   # vom GameController jedes Frame aufgerufen
func give_up() -> void            # nur aus STUCK wirksam
```

## Board (Schnittstelle)
```gdscript
var tiles: Array[Tile]
func setup(positions: Array[Vector3i]) -> void
func get_tile_at(x: int, y: int, z: int) -> Tile
func is_tile_free(tile: Tile) -> bool
func get_free_tiles() -> Array[Tile]
func remove_pair(a: Tile, b: Tile) -> void
func restore_pair(a: Tile, b: Tile) -> void
func remaining_count() -> int
```
