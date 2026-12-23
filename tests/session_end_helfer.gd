## session_end_helfer.gd
##
## Zweck: Gemeinsamer Aufbau fuer die zwei T20-Testdateien
##        (test_game_session_end.gd = Spielende/Zustaende und
##        test_game_session_hilfen.gd = Zaehler/Hilfsfunktionen).
##       -frueher standen alle Tests in einer grossen Datei; die
##        Korrekturaufgabe K08 hat sie aufgeteilt. Diese Datei
##        enthaelt nur den gemeinsamen Aufbau, keine eigenen Tests:
##        frische Session mit Signal-Zaehlern, Layout-Lader und das
##        festgefahren praeparierte Brett.
## Zusammenspiel: Erbt von TestBase. Die beiden T20-Testdateien
##        erben von dieser Datei ("extends SessionEndHelfer"). Der
##        Test-Runner (tests/run_tests.gd) ueberspringt diese Datei,
##        weil ihr Name nicht mit "test_" beginnt (der Runner fuehrt
##        nur Dateien test_*.gd aus).
## Wo aendere ich was?:
##   - Neuer Signal-Zaehler fuer die T20-Tests: hier eine Zaehl-
##     Variable, ein Handler und eine Zeile in _setze_zaehler_zurueck()
##     ergaenzen und das Signal in _verbinde_signale() verbinden.
##   - Festgefahren-Brett anders praepariieren: _setze_fest_brett().
##   - Andere Layout-Datei: TURTLE_PFAD anpassen.
## Lernhinweise:
##   - "class_name SessionEndHelfer" macht die Klasse im ganzen Projekt
##     unter diesem Namen verfuegbar; so koennen die Testdateien von
##     ihr erben. Wie TestBase ist sie ein RefCounted (leichtgewichtiges
##     Objekt, das die Engine per Referenz-Zaehler verwaltet).
##   - Eine neue class_name-Klasse kennt Godot erst nach einem Import-
##     Lauf ("godot --headless --path . --import"); sonst meldet er
##     "Could not find class".
class_name SessionEndHelfer
extends TestBase

## Pfad der Test-Layout-Datei (res:// = Projekt-Root).
const TURTLE_PFAD: String = "res://data/layouts/turtle.json"

## Fester Start-Seed: identischer Seed -> identisches Brett.
const TEST_SEED: int = 20261222

## Das Turtle-Layout; wird einmalig per _hole_layout() geladen.
var _layout: LayoutData = null

##- Zaehler und Merk-variablen fuer die Signal-Handler.
var _anzahl_selected: int = 0
var _anzahl_pair_removed: int = 0
var _anzahl_hint_shown: int = 0
var _letztes_hint_a: Tile = null
var _letztes_hint_b: Tile = null
var _anzahl_hints_shown: int = 0
var _letztes_hints_shown: Array = []
var _anzahl_no_move: int = 0
var _anzahl_undo_done: int = 0
var _letztes_undo_a: Tile = null
var _letztes_undo_b: Tile = null
var _anzahl_board_shuffled: int = 0
var _anzahl_state_changed: int = 0
var _letzter_neuer_zustand: int = -1
var _anzahl_game_finished: int = 0
var _letztes_ergebnis: Dictionary = {}


## Laedt das Turtle-Layout (einmalig) und merkt es in "_layout".
func _hole_layout() -> void:
	if _layout == null:
		_layout = LayoutLoader.load_from_file(TURTLE_PFAD)


## Setzt alle Zaehler und Merk-Variablen dieses Helfers zurueck.
## Wird vor jeder neuen Session aufgerufen, damit ein Test nie die
## Signale eines frueheren Tests mitzaehlt.
func _setze_zaehler_zurueck() -> void:
	_anzahl_selected = 0
	_anzahl_pair_removed = 0
	_anzahl_hint_shown = 0
	_letztes_hint_a = null
	_letztes_hint_b = null
	_anzahl_hints_shown = 0
	_letztes_hints_shown = []
	_anzahl_no_move = 0
	_anzahl_undo_done = 0
	_letztes_undo_a = null
	_letztes_undo_b = null
	_anzahl_board_shuffled = 0
	_anzahl_state_changed = 0
	_letzter_neuer_zustand = -1
	_anzahl_game_finished = 0
	_letztes_ergebnis = {}


## Verbindet alle Signale der Session mit den benannten Zaehl-
## Handler-Funktionen (Projekt-Konvention: keine Lambdas).
## [param session] Die Session, deren Signale verbinden wird.
func _verbinde_signale(session: GameSession) -> void:
	session.tile_selected.connect(_on_tile_selected)
	session.pair_removed.connect(_on_pair_removed)
	session.hint_shown.connect(_on_hint_shown)
	session.hints_shown.connect(_on_hints_shown)
	session.no_move_available.connect(_on_no_move_available)
	session.undo_done.connect(_on_undo_done)
	session.board_shuffled.connect(_on_board_shuffled)
	session.state_changed.connect(_on_state_changed)
	session.game_finished.connect(_on_game_finished)


## Erzeugt eine frische Session: Zaehler zuruecksetzen, Turtle-Brett
## mit TEST_SEED starten und alle Signale verbinden.
## Rueckgabe: Die frische GameSession.
func _neue_session() -> GameSession:
	_hole_layout()
	_setze_zaehler_zurueck()
	var session := GameSession.new()
	assert_true(session != null, "GameSession.new() muss eine Instanz liefern.")
	session.start(_layout, TEST_SEED)
	_verbinde_signale(session)
	return session


## Handler: zaehlt tile_selected.
func _on_tile_selected(tile: Tile) -> void:
	_anzahl_selected += 1


## Handler: zaehlt pair_removed.
func _on_pair_removed(a: Tile, b: Tile) -> void:
	_anzahl_pair_removed += 1


## Handler: zaehlt hint_shown und merkt beide Steine.
func _on_hint_shown(a: Tile, b: Tile) -> void:
	_anzahl_hint_shown += 1
	_letztes_hint_a = a
	_letztes_hint_b = b


## Handler: zaehlt hints_shown und merkt die Paar-Liste.
func _on_hints_shown(pairs: Array) -> void:
	_anzahl_hints_shown += 1
	_letztes_hints_shown = pairs


## Handler: zaehlt no_move_available.
func _on_no_move_available() -> void:
	_anzahl_no_move += 1


## Handler: zaehlt undo_done und merkt beide Steine.
func _on_undo_done(a: Tile, b: Tile) -> void:
	_anzahl_undo_done += 1
	_letztes_undo_a = a
	_letztes_undo_b = b


## Handler: zaehlt board_shuffled.
func _on_board_shuffled() -> void:
	_anzahl_board_shuffled += 1


## Handler: zaehlt state_changed und merkt den neuen Zustand.
func _on_state_changed(neuer_zustand: int) -> void:
	_anzahl_state_changed += 1
	_letzter_neuer_zustand = neuer_zustand


## Handler: zaehlt game_finished und merkt das Ergebnis-Dictionary.
func _on_game_finished(result: Dictionary) -> void:
	_anzahl_game_finished += 1
	_letztes_ergebnis = result


## Ersetzt das Turtle-Brett durch ein festgefahren praepariertes
## Brett mit 6 Steinen:
##   - zwei Stapel bei x=0 und x=20 (der Stein auf z=1 bedeckt den
##     auf z=0, also ist nur der obere Stein frei),
##   - zwei weit entfernte Einzelsteine bei x=40 und x=60 (frei).
## Nur die beiden Einzelsteine passen zusammen (bamboo_1); die
## Stapel enthalten bamboo_2 bzw. character_1. Nach Entfernen des
## bamboo_1-Paares gibt es kein freies passendes Paar mehr.
## Die X-Abstaende sind gross genug, dass kein Stein einen anderen
## seitlich blockiert (Halbfeld-Raster, Dokument 04).
## [param session] Die Session, deren Brett ersetzt wird.
func _setze_fest_brett(session: GameSession) -> void:
	var positionen: Array[Vector3i] = [
		Vector3i(0, 0, 0), Vector3i(0, 0, 1),
		Vector3i(20, 0, 0), Vector3i(20, 0, 1),
		Vector3i(40, 0, 0), Vector3i(60, 0, 0),
	]
	var brett := Board.new()
	brett.setup(positionen)
	# Stapel-Paare: der untere Stein ist von oben bedeckt, der obere frei.
	brett.get_tile_at(0, 0, 0).kind = &"bamboo_2"
	brett.get_tile_at(0, 0, 1).kind = &"bamboo_2"
	brett.get_tile_at(20, 0, 0).kind = &"character_1"
	brett.get_tile_at(20, 0, 1).kind = &"character_1"
	# Die beiden freien Einzelsteine: das einzige passende Paar.
	brett.get_tile_at(40, 0, 0).kind = &"bamboo_1"
	brett.get_tile_at(60, 0, 0).kind = &"bamboo_1"
	session.board = brett


## Entfernt im festgefahren praepariereten Brett das einzige freie
## Paar (die beiden bamboo_1-Einzelsteine) per Klick.
## [param session] Die Session mit dem festgefahrenen Brett.
func _entferne_das_freie_paar(session: GameSession) -> void:
	session.on_tile_clicked(session.board.get_tile_at(40, 0, 0))
	session.on_tile_clicked(session.board.get_tile_at(60, 0, 0))