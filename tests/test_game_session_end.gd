## test_game_session_end.gd
##
## Zweck: Test-T20 - Spielende, Zustaende, Zaehler und Hilfs-
##        funktionen der Session (GameSession) muessen die
##        Akzeptanzkriterien aus docs/spec/phase_2_logik.md erfuellen:
##        1. Komplettes Durchspielen per last_solution -> WON mit
##           korrektem Ergebnis-Dictionary (Dokument 04).
##        2. Pause stoppt die Zeit; Klicks in Pause werden ignoriert;
##           resume() macht weiter.
##        3. Hinweis und "alle Paare" erhoehen den Zaehler und melden
##           hint_shown bzw. hints_shown.
##        4. Undo holt das letzte Paar zurueck und erhoeht den Zaehler.
##        5. Festgefahren-Brett (Steine uebrig, kein freies passendes
##           Paar) -> STUCK + no_move_available; Undo oder Mischen
##           fuehren zurueck nach PLAYING.
##        6. give_up() ist erst im Zustand STUCK wirksam und meldet
##           game_finished mit won=false.
##        7. start() setzt alle Zustaende und Zaehler zurueck.
## Zusammenspiel: Der Test-Runner (tests/run_tests.gd) findet diese
##        Datei ueber den Namen "test_*.gd". Getestet wird
##        scripts/logic/game_session.gd (T19+T20) mit SessionCounters
##        (T20), HintFinder (T18) und Shuffler (T17). MatchRules ist
##        hier nur Lesewerkzeug im Test; geaendert wird es nicht.
## Wo aendere ich was?:
##   - Neue Regel fuer Pause/Ende/Hinweise: hier einen Test ergaenzen.
##   - Festgefahren-Brett anders praeparieren: _setze_fest_brett().
## Lernhinweise:
##   - Signale werden hier ueber BENANNTE Funktionen gezaehlt
##     (Projekt-Konvention: keine Lambdas), genau wie in
##     test_game_session.gd.
##   - Das festgefahrene Brett besteht aus 6 Steinen: zwei Stapel
##     (oberer Stein bedeckt den unteren) plus zwei weit entfernte
##     Einzelsteine. Nur die beiden Einzelsteine passen zusammen
##     (bamboo_1); nach ihrem Entfernen ist kein freies Paar mehr
##     uebrig -> das Brett ist festgefahren.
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


## Erzeugt eine frische Session: Zaehler zuruecksetzen, Turtle-Brett
## mit TEST_SEED starten und alle Signale mit den benannten
## Handler-Funktionen verbinden.
func _neue_session() -> GameSession:
	_hole_layout()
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
	var session := GameSession.new()
	assert_true(session != null, "GameSession.new() muss eine Instanz liefern.")
	session.start(_layout, TEST_SEED)
	session.tile_selected.connect(_on_tile_selected)
	session.pair_removed.connect(_on_pair_removed)
	session.hint_shown.connect(_on_hint_shown)
	session.hints_shown.connect(_on_hints_shown)
	session.no_move_available.connect(_on_no_move_available)
	session.undo_done.connect(_on_undo_done)
	session.board_shuffled.connect(_on_board_shuffled)
	session.state_changed.connect(_on_state_changed)
	session.game_finished.connect(_on_game_finished)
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
## Die X-Abaende sind gross genug, dass kein Stein einen anderen
## seitlich blockiert (Halbfeld-Raster, Dokument 04).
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
func _entferne_das_freie_paar(session: GameSession) -> void:
	session.on_tile_clicked(session.board.get_tile_at(40, 0, 0))
	session.on_tile_clicked(session.board.get_tile_at(60, 0, 0))


## Akzeptanzkriterium 1: Komplettes Durchspielen per last_solution
## ergibt WON; game_finished meldet das vollstaendige Ergebnis-
## Dictionary aus Dokument 04; danach laeuft die Zeit nicht mehr.
func test_vollstaendige_partie_ergibt_sieg() -> void:
	var session := _neue_session()
	# Die Loesung wird in ihrer eigenen Reihenfolge abgespielt:
	# Jedes Paar ist in diesem Moment garantiert frei.
	for paar: Array in BoardGenerator.last_solution:
		session.tick(0.25)
		session.on_tile_clicked(paar[0])
		session.on_tile_clicked(paar[1])
	assert_eq(session.zustand, GameSession.State.WON, "Alle 144 Steine entfernt -> WON.")
	assert_eq(session.board.remaining_count(), 0, "Das Brett ist leer.")
	assert_eq(_anzahl_pair_removed, 72, "Es wurden 72 Paare entfernt.")
	assert_eq(_anzahl_game_finished, 1, "game_finished kommt genau einmal.")
	assert_true(_letztes_ergebnis["won"] == true, "Ergebnis: won == true.")
	assert_eq(_letztes_ergebnis["seconds"], 18.0, "Ergebnis: 72 * 0.25 s vergangen.")
	assert_eq(_letztes_ergebnis["hints"], 0, "Ergebnis: keine Hinweise genutzt.")
	assert_eq(_letztes_ergebnis["undos"], 0, "Ergebnis: keine Undos.")
	assert_eq(_letztes_ergebnis["shuffles"], 0, "Ergebnis: nicht gemischt.")
	assert_eq(_letztes_ergebnis["layout_id"], _layout.id, "Ergebnis: die Layout-id.")
	assert_eq(_letztes_ergebnis["theme_id"], session.theme_id, "Ergebnis: die Theme-id.")
	assert_eq(_anzahl_state_changed, 1, "state_changed: PLAYING -> WON, einmal.")
	# Nach dem Sieg laeuft die Zeit nicht weiter.
	session.tick(5.0)
	assert_eq(session.zaehler.elapsed_seconds, 18.0, "Im Zustand WON zaehlt tick() die Zeit nicht mehr.")


## Akzeptanzkriterium 2: Pause stoppt die Zeit und blockiert Klicks;
## resume() fuehrt zum Zustand PLAYING zurueck.
func test_pause_stoppt_zeit_und_blockiert_klicks() -> void:
	var session := _neue_session()
	session.pause()
	assert_eq(session.zustand, GameSession.State.PAUSED, "pause() setzt den Zustand PAUSED.")
	assert_eq(_letzter_neuer_zustand, GameSession.State.PAUSED, "state_changed meldet den neuen Zustand.")
	var paar: Array = BoardGenerator.last_solution[0]
	session.on_tile_clicked(paar[0])
	assert_eq(_anzahl_selected, 0, "Klicks in Pause werden ignoriert.")
	session.tick(5.0)
	assert_eq(session.zaehler.elapsed_seconds, 0.0, "In Pause laeuft die Zeit nicht.")
	session.resume()
	assert_eq(session.zustand, GameSession.State.PLAYING, "resume() setzt den Zustand PLAYING.")
	session.on_tile_clicked(paar[0])
	assert_eq(_anzahl_selected, 1, "Nach resume() funktionieren Klicks wieder.")
	session.tick(2.0)
	assert_eq(session.zaehler.elapsed_seconds, 2.0, "Nach resume() laeuft die Zeit wieder.")


## Akzeptanzkriterium 3: request_hint() und request_all_pairs()
## erhoehen den Hinweis-Zaehler und melden die Paare; in Pause
## werden sie ignoriert.
func test_hinweise_zaehlen_und_melden() -> void:
	var session := _neue_session()
	session.request_hint()
	assert_eq(session.zaehler.hints, 1, "Ein Hinweis erhoeht den Zaehler.")
	assert_eq(_anzahl_hint_shown, 1, "hint_shown wird emittiert.")
	assert_true(MatchRules.tiles_match(_letztes_hint_a, _letztes_hint_b), "Das Hinweis-Paar passt zusammen.")
	assert_true(session.board.is_tile_free(_letztes_hint_a) and session.board.is_tile_free(_letztes_hint_b), "Beide Hinweis-Steine sind frei.")
	session.request_all_pairs()
	assert_eq(session.zaehler.hints, 2, "Auch 'alle Paare' zaehlt als EIN Hinweis.")
	assert_eq(_anzahl_hints_shown, 1, "hints_shown wird emittiert.")
	assert_true(_letztes_hints_shown.size() > 0, "Es wird mindestens ein Paar gelistet.")
	for paar: Array in _letztes_hints_shown:
		assert_true(MatchRules.tiles_match(paar[0], paar[1]), "Jedes gelistete Paar passt zusammen.")
	# In Pause sind keine Hinweis-Wuensche wirksam.
	session.pause()
	session.request_hint()
	session.request_all_pairs()
	assert_eq(session.zaehler.hints, 2, "Hinweise in Pause werden ignoriert.")
	assert_eq(_anzahl_hint_shown, 1, "In Pause kommt kein hint_shown.")
	assert_eq(_anzahl_hints_shown, 1, "In Pause kommt kein hints_shown.")


## Akzeptanzkriterium 4a: Undo ohne Verlauf tut nichts.
func test_undo_ohne_verlauf_tut_nichts() -> void:
	var session := _neue_session()
	session.undo()
	assert_eq(session.zaehler.undos, 0, "Ein Undo aus leerem Verlauf zaehlt nicht.")
	assert_eq(_anzahl_undo_done, 0, "Ohne Undo passiert nichts (kein undo_done).")
	assert_eq(session.board.remaining_count(), 144, "Das Brett bleibt unangetastet.")


## Akzeptanzkriterium 4b: Undo holt das zuletzt entfernte Paar
## zurueck, erhoeht den Zaehler und meldet undo_done.
func test_undo_holt_letztes_paar_zurueck() -> void:
	var session := _neue_session()
	var paar: Array = BoardGenerator.last_solution[0]
	session.on_tile_clicked(paar[0])
	session.on_tile_clicked(paar[1])
	assert_eq(session.board.remaining_count(), 142, "Das Paar ist entfernt.")
	session.undo()
	assert_eq(session.zaehler.undos, 1, "Der Undo erhoeht den Zaehler.")
	assert_eq(_anzahl_undo_done, 1, "undo_done wird emittiert.")
	assert_true(_letztes_undo_a == paar[0] and _letztes_undo_b == paar[1], "undo_done meldet das zurueckgeholte Paar.")
	assert_eq(session.board.remaining_count(), 144, "Beide Steine liegen wieder auf dem Brett.")
	assert_true(not paar[0].removed and not paar[1].removed, "Die Steine sind nicht mehr entfernt.")
	assert_eq(session.verlauf.size(), 0, "Der Zug ist aus dem Verlauf verschwunden.")
	# Ein Weiterer Undo gibt es nicht mehr: der Verlauf ist leer.
	session.undo()
	assert_eq(session.zaehler.undos, 1, "Der zweite Undo zaehlt nicht (Verlauf leer).")


## Akzeptanzkriterium 5a: Praepariertes Brett ohne moeglichen Zug
## -> STUCK und no_move_available; Klicks werden ignoriert;
## undo fuehrt zurueck nach PLAYING.
func test_festgefahren_undo_fuehrt_zurueck() -> void:
	var session := _neue_session()
	_setze_fest_brett(session)
	_entferne_das_freie_paar(session)
	assert_eq(_anzahl_pair_removed, 1, "Das freie Paar wurde entfernt.")
	assert_eq(session.zustand, GameSession.State.STUCK, "Steine uebrig, kein freies Paar -> STUCK.")
	assert_eq(_anzahl_no_move, 1, "no_move_available wird gemeldet.")
	# Klicks im Zustand STUCK werden ignoriert.
	# Vorher auf null setzen: Der Zaehler zaehlt ALLE Selektionen
	# seit dem Session-Start, inklusive des Selektions-Klicks in
	# _entferne_das_freie_paar - die ist hier nicht gemeint.
	_anzahl_selected = 0
	session.on_tile_clicked(session.board.get_tile_at(0, 0, 1))
	assert_eq(_anzahl_selected, 0, "Klicks bei STUCK werden ignoriert.")
	session.undo()
	assert_eq(session.zaehler.undos, 1, "Der Undo aus STUCK zaehlt.")
	assert_eq(session.zustand, GameSession.State.PLAYING, "Undo fuehrt zurueck nach PLAYING.")
	assert_eq(session.board.remaining_count(), 6, "Alle sechs Steine liegen wieder da.")
	assert_eq(session.board.get_free_tiles().size(), 4, "Wieder 4 freie Steine (je einer pro Stapel + die Einzelsteine).")


## Akzeptanzkriterium 5b: Mischen loest das Festgefahren-Sein;
## das Brett bleibt vollstaendig, danach gibt es wieder einen Zug.
func test_festgefahren_mischen_fuehrt_zurueck() -> void:
	var session := _neue_session()
	_setze_fest_brett(session)
	_entferne_das_freie_paar(session)
	assert_eq(session.zustand, GameSession.State.STUCK, "Vor dem Mischen: STUCK.")
	session.shuffle()
	assert_eq(session.zaehler.shuffles, 1, "Das Mischen erhoeht den Zaehler.")
	assert_eq(_anzahl_board_shuffled, 1, "board_shuffled wird emittiert.")
	assert_eq(session.zustand, GameSession.State.PLAYING, "Mischen fuehrt zurueck nach PLAYING.")
	assert_eq(session.board.remaining_count(), 4, "Mischen entfernt und fuegt keine Steine hinzu.")
	assert_true(HintFinder.has_move(session.board), "Nach dem Mischen gibt es wieder einen moeglichen Zug.")


## Akzeptanzkriterium 6: give_up() ist erst im Zustand STUCK
## wirksam und meldet game_finished mit won=false.
func test_give_up_geht_nur_beim_festgefahren_sein() -> void:
	var session := _neue_session()
	session.give_up()
	assert_eq(_anzahl_game_finished, 0, "give_up() im Zustand PLAYING wird ignoriert.")
	_setze_fest_brett(session)
	_entferne_das_freie_paar(session)
	session.give_up()
	assert_eq(_anzahl_game_finished, 1, "Im Zustand STUCK meldet give_up() das Spielende.")
	assert_true(_letztes_ergebnis["won"] == false, "Ergebnis: won == false (aufgegeben).")
	assert_eq(_letztes_ergebnis["layout_id"], _layout.id, "Ergebnis: die Layout-id steht drin.")


## Akzeptanzkriterium 7: start() setzt Zustand, Zaehler und Verlauf
## eines bereits gespielten Spiels vollstaendig zurueck.
func test_start_setzt_alles_zurueck() -> void:
	var session := _neue_session()
	var paar: Array = BoardGenerator.last_solution[0]
	session.on_tile_clicked(paar[0])
	session.on_tile_clicked(paar[1])
	session.request_hint()
	session.undo()
	session.tick(3.0)
	session.start(_layout, TEST_SEED)
	assert_eq(session.zustand, GameSession.State.PLAYING, "Nach start() laeuft das Spiel.")
	assert_eq(session.zaehler.hints, 0, "Hinweis-Zaehler zurueckgesetzt.")
	assert_eq(session.zaehler.undos, 0, "Undo-Zaehler zurueckgesetzt.")
	assert_eq(session.zaehler.pairs_removed, 0, "Paar-Zaehler zurueckgesetzt.")
	assert_eq(session.zaehler.elapsed_seconds, 0.0, "Zeit zurueckgesetzt.")
	assert_eq(session.verlauf.size(), 0, "Der Zug-Verlauf ist leer.")
	assert_eq(session.board.remaining_count(), 144, "Das neue Brett hat alle 144 Steine.")