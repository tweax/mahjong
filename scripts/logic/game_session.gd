## game_session.gd
##
## Zweck: T19 - Die Sitzungslogik fuer EIN einzelnes Spiel: Ein
##        Layout mit einem Start-Seed starten (Brett erzeugen,
##        Auswahl und Verlauf leeren) und Klicks verarbeiten:
##        blockierte Steine melden, Stein waehlen/abwaehlen,
##        passende Paare entfernen (und in den Undo-Verlauf
##        schreiben), unpassende Paare melden und dabei den neuen
##        Stein waehlen.
## Zusammenspiel: Erzeugt das Brett mit BoardGenerator (T15),
##        prueft Paare mit MatchRules (T10), schreibt jeden
##        entfernten Zug in MoveHistory (T16) und verwaltet Tile-
##        Objekte (T09) auf einem Board (T14). Der Rest des
##        Spielflusses (State, Zuege, Zeit, Hinweis, Undo,
##        Mischen) kommt mit T20 direkt zu dieser Klasse dazu.
##        Die Spielansicht (BoardView, T22) hoert auf
##        die Signale dieser Klasse.
## Wo aendere ich was?:
##   - Klick-Regeln aendern: on_tile_clicked() und die Helfer.
##   - Weitere Spieldaten (State, Punkte): zusammen mit T20.
##   - Signale: nur hier deklarieren; Konsumenten (z. B. die
##     BoardView) verbinden sich in ihrer _ready().
## Lernhinweise:
##   - Signale sind hier TYPISIERT: "signal pair_removed(a: Tile,
##     b: Tile)". Ausloesen: signal_name.emit(arg1, arg2).
##     Verbinden: signal.connect(benannte_funktion).
##   - RefCounted: Diese Klasse ist KEIN Node und liegt auch nicht
##     im Knotenbaum - aber sie erbt von Object und kann deshalb
##     trotzdem Signale und Connects haben (Godot-Doku: Signal).
##   - Kein "seed" als Parametername: das wuerde die globale
##     Funktion seed() verdecken (Projektkonvention aus T15:
##     "seed_value").
class_name GameSession
extends RefCounted

## Ein freier Stein wurde gewaehlt (BoardView hebt ihn hervor).
signal tile_selected(tile: Tile)

## Ein gewaehlter Stein wurde abgewaehlt (Klick auf denselben Stein).
signal tile_deselected(tile: Tile)

## Ein Klick auf einen blockierten (bedeckten oder eingeklemmten)
## Stein wurde gemeldet; es passiert sonst nichts.
signal blocked_tile_clicked(tile: Tile)

## Zwei auf einander folgende gewaehlte Steine passen NICHT
## zusammen. a = der zuerst gewaehlte ("alte") Stein,
## b = der neu geklickte Stein (der jetzt gewaehlt ist).
signal invalid_selection(a: Tile, b: Tile)

## Ein passendes Paar wurde entfernt. a und b sind die zwei
## Steine (reihenfolge = Klick-Reihenfolge); sie sind beim
## Emitieren schon von Brett entfernt (removed == true).
signal pair_removed(a: Tile, b: Tile)

## Das Spielbrett mit den 144 Steinen; ist null, bis start()
## aufgerufen wurde. Die Spielansicht (BoardView, T22) liest es direkt.
var board: Board = null

## Der Zug-Verlauf fuer Undo (MoveHistory, T16). T19 schreibt nur
## hinein; das Zuruecknehmen (undo) kommt mit T20.
var verlauf := MoveHistory.new()

## Der aktuell gewaehlte Stein; null, wenn nichts gewaehlt ist.
## Bewusst privat: Auswahl aendert sich nur ueber on_tile_clicked().
var _ausgewaehlter: Tile = null


## Startet ein neues Spiel: Erzeugt das Brett fuer "layout" mit dem
## Start-Seed "seed_value" (gleicher Seed -> gleiches Brett,
## Projekt-Kernregel 5) und leert Auswahl und Verlauf.
##
## [param layout] Das Layout (Stein-Positionen, z. B. turtle.json).
## [param seed_value] Fester Start-Seed fuer den Brett-Generator.
func start(layout: LayoutData, seed_value: int) -> void:
	board = BoardGenerator.generate(layout, seed_value)
	_ausgewaehlter = null
	verlauf.clear()


## Verarbeitet einen Klick auf "tile" (kommt von BoardView, T14,
## oder aus einem Test). Regelkette aus docs/spec/05:
##   1. Stein ist nicht frei      -> blocked_tile_clicked
##   2. Nichts gewaehlt           -> Stein waehlen
##   3. Derselbe Stein geklickt   -> Stein abwaehlen
##   4. Freier Partner (passt)    -> Paar entfernen, pair_removed
##   5. Freier Stein (passt nicht)-> invalid_selection(alt, neu),
##                                   neuer Stein ist jetzt gewaehlt
##
## [param tile] Der angeklickte Stein; null wird ignoriert.
func on_tile_clicked(tile: Tile) -> void:
	if board == null or tile == null:
		return
	# Regel 1: blockierte Steine kann man nicht waehlen.
	if not board.is_tile_free(tile):
		blocked_tile_clicked.emit(tile)
		return
	# Regel 3 hat Vorrang vor 2 und 4: gleicher Stein = abwaehlen.
	if _ausgewaehlter != null and _ausgewaehlter == tile:
		_abwaehlen(tile)
		return
	# Regel 2: erstes Ende -> Stein waehlen.
	if _ausgewaehlter == null:
		_waehle(tile)
		return
	# Regel 4/5: zweiter Klick auf einen anderen freien Stein.
	if MatchRules.tiles_match(_ausgewaehlter, tile):
		_entferne_paar(_ausgewaehlter, tile)
	else:
		invalid_selection.emit(_ausgewaehlter, tile)
		_waehle(tile)


## Waehlt "tile" aus und meldet das mit tile_selected.
func _waehle(tile: Tile) -> void:
	_ausgewaehlter = tile
	tile_selected.emit(tile)


## Waehlt "tile" ab und meldet das mit tile_deselected.
func _abwaehlen(tile: Tile) -> void:
	_ausgewaehlter = null
	tile_deselected.emit(tile)


## Entfernt das passende Paar aus dem Brett, schreibt den Zug in den
## Verlauf (fuer Undo, T20) und meldet pair_removed. Die Auswahl ist
## danach leer (beide Steine sind weg).
func _entferne_paar(a: Tile, b: Tile) -> void:
	board.remove_pair(a, b)
	verlauf.push(a, b)
	_ausgewaehlter = null
	pair_removed.emit(a, b)