extends TestBase
## Tests fuer den Brett-Generator (T15): Die loesbare Verteilung der
## Steinarten auf dem Spielbrett. Der Generator steht in
## scripts/logic/board_generator.gd, die Aufgabe in
## docs/spec/phase_2_logik.md (T15).
##
## Akzeptanzkriterien aus der Phasendatei, die hier geprueft werden:
## - 200 verschiedene Seeds auf dem Turtle-Layout: alle 144 Steine haben
##   eine Art, und das Replay der Loesung raeumt jedes Paar legal ab
##   (beide Steine frei, MatchRules.tiles_match), bis das Brett leer ist.
## - Gleicher Seed gleiches Brett.
## - Scheitert die Verteilung (zu wenige freie Steine), kommt false
##   zurueck und das Brett bleibt unveraendert.

## So viele verschiedene Seeds prueft der grosse Loesbarkeits-Test.
const ANZAHL_SEEDS_ZUM_TESTEN := 200

## Gewuenschte Anzahl Paare auf einem vollen 144-Steine-Brett.
const ERWARTETE_PAAR_ANZAHL := 72

## Cache: Das Turtle-Layout soll pro Testlauf nur einmal gelesen werden.
var _turtle_layout: LayoutData = null


## Legt ein Brett aus einer Liste von Positionen an (ohne Art).
## Gleiches Muster wie in tests/test_board.gd.
func _brett_mit(positionen: Array) -> Board:
	var typed_positionen: Array[Vector3i] = []
	for position in positionen:
		typed_positionen.append(position)
	var board := Board.new()
	board.setup(typed_positionen)
	return board


## Liefert das Turtle-Layout und liest es nur beim ersten Aufruf.
func _hole_turtle_layout() -> LayoutData:
	if _turtle_layout == null:
		_turtle_layout = LayoutLoader.load_from_file("res://data/layouts/turtle.json")
	return _turtle_layout


## Spielt die Loesung BoardGenerator.last_solution auf dem Brett ab.
## Jedes Paar muss in seinem Schritt legal abgeraeumt werden koennen:
## beide Steine nicht entfernt, beide frei, und sie bilden ein Paar.
## Rueckgabe: true, wenn alles legal ablief UND am Ende kein Stein mehr
## auf dem Brett liegt.
func _replay_loesung(board: Board) -> bool:
	for paar in BoardGenerator.last_solution:
		var stein_a: Tile = paar[0]
		var stein_b: Tile = paar[1]
		# Schon entfernter Stein? Dann wurde die Loesung falsch aufgezeichnet.
		if stein_a.removed or stein_b.removed:
			return false
		# Nur freie Steine darf man anklicken.
		if not board.is_tile_free(stein_a) or not board.is_tile_free(stein_b):
			return false
		# Die beiden Steine muessen ein Paar bilden.
		if not MatchRules.tiles_match(stein_a, stein_b):
			return false
		# Paar abraeumen und naechsten Schritt pruefen.
		stein_a.removed = true
		stein_b.removed = true
	return board.remaining_count() == 0


## Der grosse Abnahmetest: 200 Seeds, jedes Brett muss losbar sein.
func test_200_seeds_alle_bretter_sind_loesbar() -> void:
	var layout := _hole_turtle_layout()
	assert_true(layout != null, "turtle.json laedt")
	if layout == null:
		return
	for seed_wert in range(ANZAHL_SEEDS_ZUM_TESTEN):
		var board := BoardGenerator.generate(layout, seed_wert)
		if board == null:
			assert_eq(seed_wert, -1, "Seed %d: generate() liefert null" % seed_wert)
			return
		# Jeder Stein muss eine Art haben.
		var art_fehlt_anzahl := 0
		for tile in board.tiles:
			if tile.kind == &"":
				art_fehlt_anzahl += 1
		if art_fehlt_anzahl > 0:
			assert_eq(seed_wert, -1, "Seed %d: %d Steine ohne Art" % [seed_wert, art_fehlt_anzahl])
			return
		# Die Loesung muss alle 72 Paare enthalten ...
		if BoardGenerator.last_solution.size() != ERWARTETE_PAAR_ANZAHL:
			assert_eq(seed_wert, -1, "Seed %d: Loesung hat %d Paare statt %d" % [seed_wert, BoardGenerator.last_solution.size(), ERWARTETE_PAAR_ANZAHL])
			return
		# ... und jedes Paar muss sich in dieser Reihenfolge legal
		# abraeumen lassen, bis das Brett leer ist.
		if not _replay_loesung(board):
			assert_eq(seed_wert, -1, "Seed %d: Loesung raeumt das Brett nicht legal ab" % seed_wert)
			return
	# Nur wenn NIEMAND scheiterte, wird hier nichts gemeldet: der Test besteht.
	assert_true(true, "Alle %d Seeds liefern ein vollstaendig loesbares Brett" % ANZAHL_SEEDS_ZUM_TESTEN)


## Gleicher Seed gleiches Brett: zwei Laeufe mit Seed 42 muessen auf
## jeder Position dieselbe Steinart haben.
func test_gleicher_seed_liefert_gleiches_brett() -> void:
	var layout := _hole_turtle_layout()
	var brett_a := BoardGenerator.generate(layout, 42)
	var brett_b := BoardGenerator.generate(layout, 42)
	assert_true(brett_a != null, "Erster Lauf mit Seed 42 liefert ein Brett")
	assert_true(brett_b != null, "Zweiter Lauf mit Seed 42 liefert ein Brett")
	if brett_a == null or brett_b == null:
		return
	var abweichungen := 0
	# setup() legt die Steine in Positions-Reihenfolge an, daher
	# koennen die beiden Bretter Stein fuer Stein verglichen werden.
	for index in range(brett_a.tiles.size()):
		if brett_a.tiles[index].kind != brett_b.tiles[index].kind:
			abweichungen += 1
	assert_eq(abweichungen, 0, "Gleicher Seed erzeugt auf allen 144 Positionen dieselbe Art")


## Kleiner Erfolg-Fall: Zwei benachbarte Steine, ein Paar. Die Paare
## werden zugewiesen, last_solution enthaelt genau ein Paar und das
## Replay raeumt das Brett leer.
func test_assign_kinds_auf_kleinem_brett() -> void:
	var board := _brett_mit([Vector3i(2, 4, 0), Vector3i(4, 4, 0)])
	var paare: Array = [[&"wind_east", &"wind_east"]]
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var erfolg := BoardGenerator.assign_kinds(board, paare, rng)
	assert_true(erfolg, "Zwei benachbarte Steine lassen sich mit einem Paar verteilen")
	assert_eq(board.get_tile_at(2, 4, 0).kind, &"wind_east", "Der linke Stein hat die Paar-Art")
	assert_eq(board.get_tile_at(4, 4, 0).kind, &"wind_east", "Der rechte Stein hat die Paar-Art")
	assert_eq(BoardGenerator.last_solution.size(), 1, "Die Loesung enthaelt genau ein Paar")
	assert_true(_replay_loesung(board), "Das eine Paar laesst sich legal abraeumen")
	assert_eq(board.remaining_count(), 0, "Nach dem Replay liegt kein Stein mehr auf dem Brett")


## Fehlerfall: Ein Steinstapel von zweiueber-einander Steinen. Der
## untere Stein ist von Anfang an bedeckt, es ist nie mehr als EIN
## freier Stein frei. Die Verteilung muss false liefern und das Brett
## unveraendert lassen (keine Arten, nichts entfernt).
func test_assign_kinds_schlaegt_fehl_wenn_zu_wenig_freie_steine() -> void:
	var board := _brett_mit([Vector3i(4, 4, 0), Vector3i(4, 4, 1)])
	var paare: Array = [[&"bamboo_3", &"bamboo_3"]]
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var erfolg := BoardGenerator.assign_kinds(board, paare, rng)
	assert_true(not erfolg, "Ein Stapel hat nie zwei freie Steine: expect false")
	assert_eq(board.remaining_count(), 2, "Nach dem Fehlschlag sind beide Steine noch da")
	assert_eq(board.get_tile_at(4, 4, 0).kind, &"", "Der untere Stein hat keine Art")
	assert_eq(board.get_tile_at(4, 4, 1).kind, &"", "Der obere Stein hat keine Art")
	assert_true(not board.get_tile_at(4, 4, 0).removed, "Kein Stein wurde zurueckgelassen")
	assert_true(not board.get_tile_at(4, 4, 1).removed, "Kein Stein wurde zurueckgelassen")


## Fehlerfall: Die Anzahl Paare passt nicht zur Steinanzahl. Zwei
## Steine, aber zwei Paare angeboten -> sofort false, nichts verteilt.
func test_assign_kinds_lehnt_falsche_anzahl_paare_ab() -> void:
	var board := _brett_mit([Vector3i(2, 4, 0), Vector3i(4, 4, 0)])
	var paare: Array = [[&"bamboo_1", &"bamboo_1"], [&"circle_2", &"circle_2"]]
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var erfolg := BoardGenerator.assign_kinds(board, paare, rng)
	assert_true(not erfolg, "2 Paare fuer 2 Steine abgelehnt: Anzahl passt nicht")
	assert_eq(board.remaining_count(), 2, "Das Brett ist unveraendert geblieben")
	assert_eq(board.get_tile_at(2, 4, 0).kind, &"", "Es wurde keine Art verteilt")
	assert_true(true, "Alle %d Seeds liefern ein vollstaendig loesbares Brett" % ANZAHL_SEEDS_ZUM_TESTEN)