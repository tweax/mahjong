## game_session.gd
##
## Zweck: T19 - Die Sitzungslogik fuer EIN einzelnes Spiel: Ein
##        Layout mit einem Start-Seed starten (Brett erzeugen,
##        Auswahl und Verlauf leeren) und Klicks verarbeiten:
##        blockierte Steine melden, Stein waehlen/abwaehlen,
##        passende Paare entfernen (und in den Undo-Verlauf
##        schreiben), unpassende Paare melden und dabei den neuen
##        Stein waehlen.
##        T20 - Derselben Klasse gehoeren Spielende, Zustaende und
##        Hilfsfunktionen: State-Enum (PLAYING, PAUSED, WON,
##        STUCK), Sieg-Erkennung, Pause/Weiter, Zeit (tick),
##        Hinweis, Undo, Mischen und Aufgeben. Alle Zaehler
##        (Hinweise, Undos, Mischungen, Zeit, Paare) liegen in
##        SessionCounters.
## Zusammenspiel: Erzeugt das Brett mit BoardGenerator (T15),
##        prueft Paare mit MatchRules (T10), schreibt jeden
##        entfernten Zug in MoveHistory (T16), sucht Hinweise und
##        Festgefahren-Zustaende mit HintFinder (T18), mischt mit
##        Shuffler (T17) und zaehlt mit SessionCounters (T20).
##        Die Spielansicht (BoardView, T22) hoert auf
##        die Signale dieser Klasse.
## Wo aendere ich was?:
##   - Klick-Regeln aendern: on_tile_clicked() und die Helfer.
##   - Spielende-Regeln aendern: _ende_pruefen() und _spiele_beendet().
##   - Zustaete erweiteren: State-Enum und alle stellen, die den
##     Zustandpruefen (Pause blockt Klicks/Hinweise, ...).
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

##- Der Zustand der laufenden Partie (Dokument 05):
##  PLAYING = es laeuft, PAUSED = pausiert, WON = alle Steine weg,
##  STUCK = Steine uebrig, aber kein freies passendes Paar.
enum State { PLAYING, PAUSED, WON, STUCK }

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

##- T20-Signale (laut Dokument 05): die View hoert mit und setzt um.

## Ein einzelner Hinweis wurde gefunden und gezeigt (a und b sind
## ein freies, passendes Paar; Reihenfolge zufaellig).
signal hint_shown(a: Tile, b: Tile)

## "Alle Paare zeigen": pairs ist eine Liste von [a, b]-Paaren
## (jeweils zwei freie, zusammenpassende Steine).
signal hints_shown(pairs: Array)

## Es gibt keine Zuege mehr (Steine uebrig, aber kein freies
## passendes Paar); der Zustand ist jetzt STUCK.
signal no_move_available

## Ein Undo wurde ausgefuehrt; a und b sind die Steine, die
## zurueck auf das Brett gelegt wurden (Klick-Reihenfolge).
signal undo_done(a: Tile, b: Tile)

## Das Brett wurde neu gemischt; die View soll alle Steine neu
## aufbauen (andere Positionen/Klassen-Zuordnung).
signal board_shuffled

## Der Spielzustand hat sich geaendert (z. B. PLAYING -> PAUSED).
## new_state ist ein Wert aus dem State-Enum.
signal state_changed(new_state: int)

## Die Partie ist vorbei (gewonnen oder aufgegeben). result ist
## das Ergebnis-Dictionary aus Dokument 04:
## { won, seconds, hints, undos, shuffles, layout_id, theme_id }.
signal game_finished(result: Dictionary)

## Das Spielbrett mit den 144 Steinen; ist null, bis start()
## aufgerufen wurde. Die Spielansicht (BoardView, T22) liest es direkt.
var board: Board = null

## Der Zug-Verlauf fuer Undo (MoveHistory, T16). T19 schreibt nur
## hinein; T20 nimmt mit undo() wieder zurueck.
var verlauf := MoveHistory.new()

## Der aktuell gewaehlte Stein; null, wenn nichts gewaehlt ist.
## Bewusst privat: Auswahl aendert sich nur ueber on_tile_clicked().
var _ausgewaehlter: Tile = null

##- T20-Daten:

## Der aktuelle Spielzustand; startet mit PLAYING.
var zustand: State = State.PLAYING

## Die Zaehler dieser Partie (SessionCounters, T20): Hinweise,
## Undos, Mischungen, gespielte Sekunden, entfernte Paare.
var zaehler := SessionCounters.new()

## Die Id des aktiven Themes; kommt spaeter vom ThemeManager (UI,
## Stufe 1) und fliesst ins Ergebnis-Dictionary. Solange kein
## ThemeManager existiert bleibt sie "" (die Klick-Logik braucht
## sie nicht).
var theme_id: String = ""

## Die Id des aktiven Layouts; wird in start() gesetzt und fliesst
## ins Ergebnis-Dictionary (Dokument 04).
var layout_id: String = ""

## Der Seed der letzten start(); das Mischen (T17) und der Hinweis
## (T18) benoetigen einen Zufalls-Generator. Damit ein Spiel bei
## gleichem Ablauf reproduzierbar bleibt (Projekt-Kernregel 5),
## wird er in start() mit dem Start-Seed geshaerft.
var _seed_value: int = 0

## Der Zufalls-Generator fuer Hinweis und Mischen; wird in start()
## auf _seed_value gesetzt (seeden statt seed() -> kein Konflikt
## mit der globalen Funktion seed(), Projektkonvention).
var _rng := RandomNumberGenerator.new()


## Startet ein neues Spiel: Erzeugt das Brett fuer "layout" mit dem
## Start-Seed "seed_value" (gleicher Seed -> gleiches Brett,
## Projekt-Kernregel 5), leert Auswahl und Verlauf und setzt mit
## T20 auch Zaehler und Zustand zurueck.
##
## [param layout] Das Layout (Stein-Positionen, z. B. turtle.json).
## [param seed_value] Fester Start-Seed fuer den Brett-Generator.
func start(layout: LayoutData, seed_value: int) -> void:
	board = BoardGenerator.generate(layout, seed_value)
	layout_id = layout.id
	_seed_value = seed_value
	_rng.seed = seed_value
	_ausgewaehlter = null
	verlauf.clear()
	zaehler.reset()
	_setze_zustand(State.PLAYING)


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
	# T20: Nur im Zustand PLAYING reagiert die Session auf Klicks.
	# In Pause, bei Sieg oder Festgefahren werden Klicks ignoriert.
	if zustand != State.PLAYING:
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
## Verlauf (fuer Undo), zaehlt es mit (T20) und meldet pair_removed.
## Die Auswahl ist danach leer (beide Steine sind weg). Zum Schluss
## prueft _ende_pruefen(), ob das Spiel zu Ende ist (Sieg/Festgefahren).
func _entferne_paar(a: Tile, b: Tile) -> void:
	board.remove_pair(a, b)
	verlauf.push(a, b)
	_ausgewaehlter = null
	zaehler.pairs_removed += 1
	pair_removed.emit(a, b)
	_ende_pruefen()


##- =========================== T20: Ende =========================

## Prueft nach jedem Zug, ob die Partie vorbei ist (Dokument 05):
##   - Alle 144 Steine entfernt        -> WON + game_finished(true).
##   - Steine uebrig, kein freies
##     passendes Paar                  -> STUCK + no_move_available
##     (Undo oder Mischen fuehren zurueck nach PLAYING).
func _ende_pruefen() -> void:
	if board.remaining_count() == 0:
		_setze_zustand(State.WON)
		_spiele_beendet(true)
		return
	if not HintFinder.has_move(board):
		_setze_zustand(State.STUCK)
		no_move_available.emit()


##- ========================= T20: Zustaende ======================

## Wechselt in "neuer_zustand" und meldet das mit state_changed.
## Ist der Zustand derselbe, passiert nichts (kein Signal).
func _setze_zustand(neuer_zustand: State) -> void:
	if zustand == neuer_zustand:
		return
	zustand = neuer_zustand
	state_changed.emit(neuer_zustand)


## Pausiert die Partie. Nur aus PLAYING moeglich (Akzeptanzkriterium
## T20); tick() stoppt damit automatisch die Zeit.
func pause() -> void:
	if zustand != State.PLAYING:
		return
	_setze_zustand(State.PAUSED)


## Setzt eine pausierte Partie fort. Nur aus PAUSED moeglich.
func resume() -> void:
	if zustand != State.PAUSED:
		return
	_setze_zustand(State.PLAYING)


##- ======================= T20: Hilfsfunktionen =================

## Reicht "delta" Sekunden an die Spielzeit weiter. Nur im Zustand
## PLAYING laeuft die Zeit (Akzeptanzkriterium T20); negative oder
## unmotivierte Spruenge (delta <= 0) werden ignoriert.
##
## [param delta] Vergangene Sekunden seit dem letzten Aufruf
## (die UI liefert sie pro Frames via delta).
func tick(delta: float) -> void:
	if zustand != State.PLAYING:
		return
	if delta <= 0.0:
		return
	zaehler.elapsed_seconds += delta


## Sucht ein freies, passendes Paar (HintFinder, T18) und zeigt es
## mit hint_shown; der Hinweis-Zaehler steigt. Nur aus PLAYING.
## Gibt es kein Paar, passiert nichts.
func request_hint() -> void:
	if zustand != State.PLAYING:
		return
	var paar: Array = HintFinder.find_hint(board, _rng)
	if paar.is_empty():
		return
	zaehler.hints += 1
	hint_shown.emit(paar[0], paar[1])


## Zeigt ALLE aktuell moeglichen Paare (HintFinder, T18) mit
## hints_shown; das Zaehlen als EIN Hinweis gilt auch hier
## (Akzeptanzkriterium T20). Nur aus PLAYING.
func request_all_pairs() -> void:
	if zustand != State.PLAYING:
		return
	var alle_paare: Array = HintFinder.find_all_pairs(board)
	zaehler.hints += 1
	hints_shown.emit(alle_paare)


## Nimmt den letzten Zug zurueck: Das zuletzt entfernte Paar kommt
## aus dem Verlauf (MoveHistory) zurueck auf das Brett, die
## Auswahl wird geleert und der Zustand verlaesst ggf. STUCK
## (Akzeptanzkriterium T20). Erst der History-Pop entscheidet: ein
## leerer Verlauf bedeutet "nichts zum Zuruecknehmen".
## Nur aus PLAYING oder STUCK wirksam (nicht in Pause, nicht nach
## Sieg); der Hinweis-Zaehler steigt NICHT (Akzeptanzkriterium T20).
func undo() -> void:
	if zustand != State.PLAYING and zustand != State.STUCK:
		return
	if verlauf.is_empty():
		return
	var paar: Array = verlauf.pop()
	var a: Tile = paar[0]
	var b: Tile = paar[1]
	board.restore_pair(a, b)
	zaehler.undos += 1
	_ausgewaehlter = null
	if zustand == State.STUCK:
		_setze_zustand(State.PLAYING)
	undo_done.emit(a, b)


## Mischt die verbleibenden Steine neu (Shuffler, T17) und setzt
## den Zustand auf PLAYING zurueck. Loest damit ein festgefahrenes
## Brett (Akzeptanzkriterium T20); der Misch-Zaehler steigt nur bei
## Erfolg. Scheitert das Mischen (Extremfall, Brett bleibt dann
## unveraendert), passiert nichts und der Zaehler steigt nicht.
## Nur aus PLAYING oder STUCK wirksam.
func shuffle() -> void:
	if zustand != State.PLAYING and zustand != State.STUCK:
		return
	if not Shuffler.shuffle(board, _rng):
		return
	zaehler.shuffles += 1
	_ausgewaehlter = null
	if zustand == State.STUCK:
		_setze_zustand(State.PLAYING)
	board_shuffled.emit()


## Gibt die Partie auf: nur im Zustand STUCK wirksam (Akzeptanzkriterium
## T20). Endet das Spiel mit won=false und meldet game_finished;
## danach ist die Zeit angehalten (Zustand ist nicht mehr PLAYING).
func give_up() -> void:
	if zustand != State.STUCK:
		return
	_spiele_beendet(false)


##- ========================= T20: Spiel-Ende =====================

## Beendet die Partie und meldet das Ergebnis als Dictionary
## (Feld-Reihenfolge und Inhalte: Dokument 04). wird genau einmal
## aufgerufen - bei Sieg (gewonnen=true, automatisch) oder bei
## give_up() (gewonnen=false).
func _spiele_beendet(gewonnen: bool) -> void:
	var ergebnis: Dictionary = {
		"won": gewonnen,
		"seconds": zaehler.elapsed_seconds,
		"hints": zaehler.hints,
		"undos": zaehler.undos,
		"shuffles": zaehler.shuffles,
		"layout_id": layout_id,
		"theme_id": theme_id,
	}
	game_finished.emit(ergebnis)