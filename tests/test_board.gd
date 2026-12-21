extends TestBase
## Tests fuer das Spielbrett (T14): Aufbau, Stein-Nachschlagen und die
## "frei"-Regel. Die Regeln stehen in docs/spec/04_datenmodelle.md
## (Abschnitt "Regel: frei"), das Brett selbst in scripts/logic/board.gd.
##
## Layout-Vereinbarung: Steine haben doppelte Groesse eines Rasterfelds.
## Zwei Steine derselben Ebene stehen mindestens 2 Rasterfelder auseinander.
## Die Bedeckt-Pruefung schaut mit Versatz -1..1 nach oben, die
## Seiten-Block-Pruefung schaut mit x-Versatz 2 und y-Versatz -1..1.

## Sonderpositionen der Seiten-Steine im Turtle-Layout.
const SEITENSTEIN_LINKS := Vector3i(0, 7, 0)
const SEITENSTEIN_RECHTS_INNEN := Vector3i(26, 7, 0)
const SEITENSTEIN_RECHTS_AUSSEN := Vector3i(28, 7, 0)


## Legt ein Brett aus einer Liste von Positionen an.
func _brett_mit(positionen: Array) -> Board:
	var typed_positionen: Array[Vector3i] = []
	for position in positionen:
		typed_positionen.append(position)
	var board := Board.new()
	board.setup(typed_positionen)
	return board


func test_setup_legt_steine_an_und_fuellt_dictionary() -> void:
	var board := _brett_mit([Vector3i(2, 4, 0), Vector3i(4, 4, 0), Vector3i(2, 4, 1)])
	assert_eq(board.tiles.size(), 3, "setup legt fuer jede Position genau einen Stein an")
	assert_eq(board.remaining_count(), 3, "Am Anfang sind alle Steine noch da")
	# Nachschlagen nach Position findet den Stein an der richtigen Stelle.
	var mitte: Tile = board.get_tile_at(4, 4, 0)
	assert_true(mitte != null, "get_tile_at findet einen vorhandenen Stein")
	assert_eq(mitte.position_key(), Vector3i(4, 4, 0), "Der gefundene Stein hat die richtige Position")
	# setup legt die Steine OHNE Art an (das Verteilen kommt erst in T15).
	assert_eq(mitte.kind, &"", "setup erzeugt Steine ohne Art")
	# Unauffindbare Position => null, kein Absturz.
	assert_true(board.get_tile_at(99, 99, 0) == null, "Unbekannte Position liefert null")


func test_einzelner_stein_ist_frei() -> void:
	var board := _brett_mit([Vector3i(4, 4, 0)])
	assert_true(board.is_tile_free(board.tiles[0]), "Ein Einzel-Stein hat nichts ueber und neben sich")
	assert_eq(board.get_free_tiles().size(), 1, "Der Einzel-Stein ist der einzige freie Stein")


func test_bedeckter_stein_ist_nicht_frei() -> void:
	var board := _brett_mit([Vector3i(4, 4, 0), Vector3i(4, 4, 1)])
	var unten: Tile = board.get_tile_at(4, 4, 0)
	var oben: Tile = board.get_tile_at(4, 4, 1)
	assert_true(not board.is_tile_free(unten), "Ein Stein mit einem Stein darauf ist nicht frei")
	assert_true(board.is_tile_free(oben), "Der obere Stein ist frei (nichts darauf, nichts daneben)")


func test_halbversatz_auch_bedeckt() -> void:
	# Der obere Stein steht halbversetzt (dx=1, dy=1) => ueberlappt trotzdem.
	var board := _brett_mit([Vector3i(4, 4, 0), Vector3i(5, 5, 1)])
	assert_true(not board.is_tile_free(board.get_tile_at(4, 4, 0)), "Halbversetzte Bedeckung blockiert auch")


func test_seitlich_eingeklemmter_stein_ist_blockiert() -> void:
	# Dreier-Reihe: der mittlere Stein hat links UND rechts einen Nachbarn.
	var board := _brett_mit([Vector3i(2, 4, 0), Vector3i(4, 4, 0), Vector3i(6, 4, 0)])
	assert_true(not board.is_tile_free(board.get_tile_at(4, 4, 0)), "Mittel-Stein ist beidseitig eingeklemmt")
	assert_true(board.is_tile_free(board.get_tile_at(2, 4, 0)), "Aussen-Stein links hat links frei")
	assert_true(board.is_tile_free(board.get_tile_at(6, 4, 0)), "Aussen-Stein rechts hat rechts frei")


func test_seitliche_blockade_mit_halbversatz() -> void:
	# Der rechte Nachbar steht halbversetzt (dy=1) => zaehlt trotzdem als Blockade.
	var board := _brett_mit([Vector3i(2, 4, 0), Vector3i(4, 4, 0), Vector3i(6, 5, 0)])
	assert_true(not board.is_tile_free(board.get_tile_at(4, 4, 0)), "Halbversetzte Nachbarn blockieren auch")


func test_eine_freie_seite_genuegt() -> void:
	# Zwei Nachbarn, aber jeder der Endsteine hat eine freie Seite.
	var board := _brett_mit([Vector3i(4, 4, 0), Vector3i(6, 4, 0)])
	assert_true(board.is_tile_free(board.get_tile_at(4, 4, 0)), "Links frei reicht, auch wenn rechts blockiert ist")
	assert_true(board.is_tile_free(board.get_tile_at(6, 4, 0)), "Rechts frei reicht, auch wenn links blockiert ist")


func test_entfernte_steine_blockieren_nicht_mehr() -> void:
	# Fall 1: Der obere Stein wird entfernt => der untere wird frei.
	var board := _brett_mit([Vector3i(4, 4, 0), Vector3i(4, 4, 1)])
	board.get_tile_at(4, 4, 1).removed = true
	assert_true(board.is_tile_free(board.get_tile_at(4, 4, 0)), "Ohne Bedeckung ist der untere Stein frei")
	# Fall 2: Ein Seiten-Nachbar wird entfernt => der Mittel-Stein wird frei.
	var reihe := _brett_mit([Vector3i(2, 4, 0), Vector3i(4, 4, 0), Vector3i(6, 4, 0)])
	reihe.get_tile_at(2, 4, 0).removed = true
	assert_true(reihe.is_tile_free(reihe.get_tile_at(4, 4, 0)), "Ohne linken Nachbarn ist der Mittel-Stein frei")
	# Entfernte Steine tauchen in get_free_tiles() nicht auf.
	assert_true(not reihe.get_free_tiles().has(reihe.get_tile_at(2, 4, 0)), "Entfernte Steine sind nicht frei")


func test_turtle_startzustand() -> void:
	var layout: LayoutData = LayoutLoader.load_from_file("res://data/layouts/turtle.json")
	assert_true(layout != null, "turtle.json laedt")
	var board := Board.new()
	board.setup(layout.positions)
	assert_eq(board.tiles.size(), 144, "Das Turtle-Brett hat 144 Steine")
	assert_eq(board.remaining_count(), 144, "Am Anfang sind alle 144 Steine da")
	# Die erwarteten freien Steine im Startzustand, hergeleitet aus der
	# frei-Regel. Wichtig: Die Zeilen y=6 und y=8 haben KEINE freien
	# Endsteine, weil ihre Endsteine an die Seiten-Steine (0,7) bzw.
	# (26,7) grenzen. Die Deck-Ebenen 2 und 3 sind voll, deshalb ist auf
	# Ebene 3 kein Stein frei; der Deckstein (13,7,4) ist frei.
	var erwartet: Array[Vector3i] = [
		# Ebene 0: Endsteine der Zeilen.
		Vector3i(2, 0, 0), Vector3i(24, 0, 0),
		Vector3i(6, 2, 0), Vector3i(20, 2, 0),
		Vector3i(4, 4, 0), Vector3i(22, 4, 0),
		Vector3i(4, 10, 0), Vector3i(22, 10, 0),
		Vector3i(6, 12, 0), Vector3i(20, 12, 0),
		Vector3i(2, 14, 0), Vector3i(24, 14, 0),
		# Seiten-Steine: links und der aussen rechte sind frei,
		# (26,7) ist zwischen (24,6/8) und (28,7) eingeklemmt.
		SEITENSTEIN_LINKS, SEITENSTEIN_RECHTS_AUSSEN,
		# Ebene 1: linke und rechte Spalte (x=8 und x=18), je 6 Steine.
		Vector3i(8, 2, 1), Vector3i(8, 4, 1), Vector3i(8, 6, 1),
		Vector3i(8, 8, 1), Vector3i(8, 10, 1), Vector3i(8, 12, 1),
		Vector3i(18, 2, 1), Vector3i(18, 4, 1), Vector3i(18, 6, 1),
		Vector3i(18, 8, 1), Vector3i(18, 10, 1), Vector3i(18, 12, 1),
		# Ebene 2: linke und rechte Spalte (x=10 und x=16), je 4 Steine.
		Vector3i(10, 4, 2), Vector3i(10, 6, 2), Vector3i(10, 8, 2), Vector3i(10, 10, 2),
		Vector3i(16, 4, 2), Vector3i(16, 6, 2), Vector3i(16, 8, 2), Vector3i(16, 10, 2),
		# Ebene 4: der Deckstein ist frei (nichts darauf, nichts daneben).
		Vector3i(13, 7, 4),
	]
	var erwartet_set: Dictionary[Vector3i, bool] = {}
	for position in erwartet:
		erwartet_set[position] = true
	var frei := board.get_free_tiles()
	assert_eq(frei.size(), erwartet.size(), "Im Turtle-Start sind genau %d Steine frei" % erwartet.size())
	for tile in frei:
		assert_true(erwartet_set.has(tile.position_key()), \
			"Unerwarteter freier Stein: " + str(tile.position_key()))
	# Explizit die Abnahme aus der Aufgabe: die beiden Seiten-Steine
	# links und rechts sind frei, der mittlere rechte ist eingeklemmt.
	assert_true(board.is_tile_free(board.get_tile_at(0, 7, 0)), "Der linke Seiten-Stein ist frei")
	assert_true(board.is_tile_free(board.get_tile_at(28, 7, 0)), "Der aussen rechte Seiten-Stein ist frei")
	assert_true(not board.is_tile_free(board.get_tile_at(26, 7, 0)), "Der innen rechte Seiten-Stein ist eingeklemmt")