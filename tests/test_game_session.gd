## test_game_session.gd
##
## Zweck: Test-T19 - Die Sitzungslogik (GameSession) muss die fuenf
##        Akzeptanzkriterien aus docs/spec/05 erfuellen:
##        1. Klick auf blockierten Stein  -> blocked_tile_clicked
##        2. Klick auf freien Stein       -> tile_selected
##        3. Nochmal auf denselben Stein  -> tile_deselected
##        4. Klick auf passenden Partner  -> pair_removed, beide weg
##        5. Klick auf unpassenden Stein  -> invalid_selection(alt,neu),
##           danach ist der NEUE Stein gewaehlt.
##        Zusaetzlich: start() erzeugt ein Brett und leert den Verlauf.
## Zusammenspiel: Der Test-Runner (tests/run_tests.gd) findet diese
##        Datei ueber den Namen "test_*.gd". Getestet wird
##        scripts/logic/game_session.gd (T19), das auf Board (T14),
##        BoardGenerator (T15) und MoveHistory (T16) aufsetzt.
## Wo aendere ich was?:
##   - Neue Klick-Regel in GameSession: hier einen Test ergaenzen.
##   - Layout-Datei anders: TURTLE_PFAD anpassen.
## Lernhinweise:
##   - Signale werden hier ueber BENANNTHE Funktionen gezaehlt
##     (Projekt-Konvention: keine Lambdas). Jede Test-Session
##     verbindet in _neue_session() alle Signale mit den Zaehlern.
##   - Ein passendes FREIES Paar findet der Test ueber
##     BoardGenerator.last_solution: Das Loesungs-Paar 0 wird als
##     erstes entfernt, also sind beide Steine beim Start frei.
##   - Ein NICHT-passendes Paar sucht der Test unter den freien
##     Steinen mit der MatchRules-Pruefung (MatchRules ist hier nur
##     Lesewerkzeug im Test; geaendert wird es nicht).
extends TestBase

## Pfad der Test-Layout-Datei (res:// = Projekt-Root).
const TURTLE_PFAD: String = "res://data/layouts/turtle.json"

## Fester Start-Seed: identischer Seed -> identisches Brett.
const TEST_SEED: int = 20261222

## Das Layout, das die Tests gemeinsam benutzen; wird beim ersten
## Bedarf per _hole_layout() geladen (kein before-Hook im Runner).
var _layout: LayoutData = null

##-Zaehler und Merk-variablen fuer die Signal-Handler.
var _anzahl_selected: int = 0
var _anzahl_deselected: int = 0
var _anzahl_blocked: int = 0
var _anzahl_invalid: int = 0
var _anzahl_pair_removed: int = 0
var _letzter_selected: Tile = null
var _letztes_deselected: Tile = null
var _letztes_blocked: Tile = null
var _letztes_invalid_a: Tile = null
var _letztes_invalid_b: Tile = null
var _letztes_paar_a: Tile = null
var _letztes_paar_b: Tile = null


## Laedt das Turtle-Layout (einmalig) und merkt es in "_layout".
func _hole_layout() -> void:
	if _layout == null:
		_layout = LayoutLoader.load_from_file(TURTLE_PFAD)


## Erzeugt eine frische Session (Zaehler zuruecksetzen, Brett starten,
## alle Signale mit den benannten Handler-Funktionen verbinden).
func _neue_session() -> GameSession:
	_hole_layout()
	_anzahl_selected = 0
	_anzahl_deselected = 0
	_anzahl_blocked = 0
	_anzahl_invalid = 0
	_anzahl_pair_removed = 0
	_letzter_selected = null
	_letztes_deselected = null
	_letztes_blocked = null
	_letztes_invalid_a = null
	_letztes_invalid_b = null
	_letztes_paar_a = null
	_letztes_paar_b = null
	var session := GameSession.new()
	assert_true(session != null, "GameSession.new() muss eine Instanz liefern.")
	session.start(_layout, TEST_SEED)
	session.tile_selected.connect(_on_tile_selected)
	session.tile_deselected.connect(_on_tile_deselected)
	session.blocked_tile_clicked.connect(_on_blocked_tile_clicked)
	session.invalid_selection.connect(_on_invalid_selection)
	session.pair_removed.connect(_on_pair_removed)
	return session


## Handler: zaehlt tile_selected und merkt den Stein.
func _on_tile_selected(tile: Tile) -> void:
	_anzahl_selected += 1
	_letzter_selected = tile


## Handler: zaehlt tile_deselected und merkt den Stein.
func _on_tile_deselected(tile: Tile) -> void:
	_anzahl_deselected += 1
	_letztes_deselected = tile


## Handler: zaehlt blocked_tile_clicked und merkt den Stein.
func _on_blocked_tile_clicked(tile: Tile) -> void:
	_anzahl_blocked += 1
	_letztes_blocked = tile


## Handler: zaehlt invalid_selection und merkt beide Steine.
func _on_invalid_selection(a: Tile, b: Tile) -> void:
	_anzahl_invalid += 1
	_letztes_invalid_a = a
	_letztes_invalid_b = b


## Handler: zaehlt pair_removed und merkt beide Steine.
func _on_pair_removed(a: Tile, b: Tile) -> void:
	_anzahl_pair_removed += 1
	_letztes_paar_a = a
	_letztes_paar_b = b


## Erstes Loesungs-Paar von BoardGenerator: beide Steine sind beim
## Start frei (das Paar wird laut Loesung als Erstes entfernt) und
## passt zu sich selbst.
func _freies_paar(session: GameSession) -> Array:
	return BoardGenerator.last_solution[0]


## Sucht zwei FREIE Steine, die NICHT zusammenpassen. Gibt ein leeres
## Array zurueck, wenn es keines gibt (beim Turtle-Brett praktisch nie).
func _suche_nicht_passendes_paar(session: GameSession) -> Array:
	var freie_steine: Array = session.board.get_free_tiles()
	for a in freie_steine:
		for b in freie_steine:
			if a != b and not MatchRules.tiles_match(a, b):
				return [a, b]
	return []


## Liefert den ersten bedeckten Stein des Bretts (oder null).
func _erster_bedeckter_stein(session: GameSession) -> Tile:
	for tile in session.board.tiles:
		if not session.board.is_tile_free(tile):
			return tile
	return null


## Akzeptanzkriterium 1: Klick auf einen blockierten Stein meldet
## blocked_tile_clicked und waehlt NICHTS aus.
func test_klick_auf_blockierten_stein() -> void:
	var session := _neue_session()
	var bedeckt: Tile = _erster_bedeckter_stein(session)
	assert_true(bedeckt != null, "Das Turtle-Brett hat bedeckte Steine.")
	session.on_tile_clicked(bedeckt)
	assert_eq(_anzahl_blocked, 1, "blocked_tile_clicked muss genau einmal kommen.")
	assert_true(_letztes_blocked == bedeckt, "Gemeldet wird der angeklickte Stein.")
	assert_eq(_anzahl_selected, 0, "Ein blockierter Stein wird nicht gewaehlt.")


## Akzeptanzkriterium 2: Klick auf einen freien Stein (nichts
## gewaehlt) waehlt ihn und meldet tile_selected.
func test_klick_auf_freien_stein_waehlt() -> void:
	var session := _neue_session()
	var paar: Array = _freies_paar(session)
	session.on_tile_clicked(paar[0])
	assert_eq(_anzahl_selected, 1, "tile_selected muss genau einmal kommen.")
	assert_true(_letzter_selected == paar[0], "Gewaelht wird der angeklickte Stein.")


## Akzeptanzkriterium 3: Klick auf den bereits gewaehlten Stein
## waehlt ihn ab und meldet tile_deselected.
func test_nochnal_klick_waehlt_ab() -> void:
	var session := _neue_session()
	var paar: Array = _freies_paar(session)
	session.on_tile_clicked(paar[0])
	session.on_tile_clicked(paar[0])
	assert_eq(_anzahl_selected, 1, "Beim ersten Klick wird gewaehlt.")
	assert_eq(_anzahl_deselected, 1, "tile_deselected muss genau einmal kommen.")
	assert_true(_letztes_deselected == paar[0], "Abgewaehlt wird derselbe Stein.")


## Akzeptanzkriterium 4: Klick auf einen passenden freien Partner
## meldet pair_removed; beide Steine sind vom Brett verschwunden.
func test_klick_auf_passenden_partner_entfernt_paar() -> void:
	var session := _neue_session()
	var paar: Array = _freies_paar(session)
	var vor_rest: int = session.board.remaining_count()
	session.on_tile_clicked(paar[0])
	session.on_tile_clicked(paar[1])
	assert_eq(_anzahl_pair_removed, 1, "pair_removed muss genau einmal kommen.")
	assert_true(_letztes_paar_a == paar[0] and _letztes_paar_b == paar[1], "Gemeldet wird das angeklickte Paar.")
	assert_true(paar[0].removed and paar[1].removed, "Beide Steine sind entfernt.")
	assert_eq(session.board.remaining_count(), vor_rest - 2, "Nach dem Entfernen sind zwei Steine weniger.")
	assert_eq(session.verlauf.size(), 1, "Der Zug ist im Undo-Verlauf gelandet.")


## Akzeptanzkriterium 5: Klick auf einen UNPASSenden freien Stein
## meldet invalid_selection(alt, neu); danach ist der neue Stein
## gewaehlt (Beleg: zweiter Klick auf ihn meldet tile_deselected).
func test_klick_auf_unpassenden_stein_wechselt_auswahl() -> void:
	var session := _neue_session()
	var paar: Array = _freies_paar(session)
	var unpassend: Array = _suche_nicht_passendes_paar(session)
	assert_eq(unpassend.size(), 2, "Es muss zwei freie, unpassende Steine geben.")
	var alt: Tile = paar[0]
	# Der "neue" Stein ist der erste freie Stein, der nicht zu alt passt.
	var neu: Tile = unpassend[1] if unpassend[0] == alt else unpassend[0]
	session.on_tile_clicked(alt)
	session.on_tile_clicked(neu)
	assert_eq(_anzahl_invalid, 1, "invalid_selection muss genau einmal kommen.")
	assert_true(_letztes_invalid_a == alt, "invalid_selection meldet (alt, neu): a ist der alte Stein.")
	assert_true(_letztes_invalid_b == neu, "invalid_selection meldet (alt, neu): b ist der neue Stein.")
	assert_eq(_anzahl_pair_removed, 0, "Ein unpassendes Paar wird NICHT entfernt.")
	# Beleg dafuer, dass der NEUE Stein gewaehlt ist: Ein zweiter Klick
	# auf ihn meldet tile_deselected (abwaehlen kann nur der gewaehlte Stein).
	session.on_tile_clicked(neu)
	assert_eq(_anzahl_deselected, 1, "Der neue Stein laesst sich abwaehlen (er ist gewaehlt).")


## start() erzeugt ein Brett mit 144 Steinen; der Verlauf ist nach
## dem Start leer (Vorbereitung fuer Undo in T20) und derselbe Seed
## erzeugt dasselbe Brett (Reproduzierbarkeit, Projekt-Kernregel 5).
func test_start_erzeugt_brett_und_leert_verlauf() -> void:
	var session := _neue_session()
	assert_true(session.board != null, "Nach start() existiert ein Brett.")
	assert_eq(session.board.tiles.size(), 144, "Das Turtle-Brett hat 144 Steine.")
	assert_eq(session.board.remaining_count(), 144, "Beim Start ist nichts entfernt.")
	assert_eq(session.verlauf.size(), 0, "Der Zug-Verlauf ist nach dem Start leer.")
	# Gleiches Layout, gleicher Seed -> gleiche Stein-Ordnung.
	var session_zwei := GameSession.new()
	session_zwei.start(_layout, TEST_SEED)
	var gleich: bool = true
	for i in session.board.tiles.size():
		if session.board.tiles[i].position_key() != session_zwei.board.tiles[i].position_key():
			gleich = false
			break
	assert_true(gleich, "Gleicher Seed erzeugt dasselbe Brett (Reproduzierbarkeit).")