extends TestBase
## Tests fuer die Zug-Historie (T16): push/pop fuer das Undo und das
## Entfernen/Wiederherstellen von Steinpaaren auf dem Brett. Die Aufgabe
## steht in docs/spec/phase_2_logik.md (T16), der Code in
## scripts/logic/move_history.gd und scripts/logic/board.gd.

## Legt ein Brett aus einer Liste von Positionen an (jeder Stein mit Art
## "bamboo_1", damit die Steine fuer die Tests unterscheidbar sind).
func _brett_mit(positionen: Array) -> Board:
	var typed_positionen: Array[Vector3i] = []
	for position in positionen:
		typed_positionen.append(position)
	var board := Board.new()
	board.setup(typed_positionen)
	for tile in board.tiles:
		tile.kind = &"bamboo_1"
	return board


func test_verlauf_ist_am_anfang_leer() -> void:
	# Grundregel: Ein frischer Verlauf hat nichts drin. pop() darf dann
	# nicht abstuerzen, sondern liefert ein leeres Array.
	var verlauf := MoveHistory.new()
	assert_true(verlauf.is_empty(), "Ein frischer Verlauf ist leer")
	assert_eq(verlauf.size(), 0, "Ein frischer Verlauf hat Groesse 0")
	var zuletzt: Array = verlauf.pop()
	assert_eq(zuletzt.size(), 0, "pop() auf leerem Verlauf liefert ein leeres Array")


func test_push_und_size_zaehlen_die_zuege() -> void:
	# Jeder Zug kommt oben drauf (Stapel-Prinzip), size() zaehlt sie.
	var verlauf := MoveHistory.new()
	var board := _brett_mit([Vector3i(2, 4, 0), Vector3i(4, 4, 0), Vector3i(4, 4, 1)])
	var unten: Tile = board.get_tile_at(2, 4, 0)
	var mitte: Tile = board.get_tile_at(4, 4, 0)
	var oben: Tile = board.get_tile_at(4, 4, 1)
	verlauf.push(unten, mitte)
	assert_eq(verlauf.size(), 1, "Ein push fuegt genau einen Zug hinzu")
	assert_true(not verlauf.is_empty(), "Nach einem push ist der Verlauf nicht leer")
	verlauf.push(oben, unten)
	assert_eq(verlauf.size(), 2, "Zwei pushes ergeben Groesse 2")


func test_pop_liefert_den_zuletzt_gespielten_zug() -> void:
	# pop() holt den ZULETZT gepushten Zug heraus (Stapel-Prinzip:
	# last in, first out). Danach ist der Zug nicht mehr im Verlauf.
	var verlauf := MoveHistory.new()
	var board := _brett_mit([Vector3i(2, 4, 0), Vector3i(4, 4, 0), Vector3i(4, 4, 1)])
	var unten: Tile = board.get_tile_at(2, 4, 0)
	var mitte: Tile = board.get_tile_at(4, 4, 0)
	var oben: Tile = board.get_tile_at(4, 4, 1)
	verlauf.push(unten, mitte)
	verlauf.push(oben, unten)
	var zuletzt: Array = verlauf.pop()
	assert_eq(zuletzt.size(), 2, "pop liefert ein Paar zurueck")
	assert_true(zuletzt[0] == oben, "Der erste Stein des Zugs ist der zuletzt gespielte Stein a")
	assert_true(zuletzt[1] == unten, "Der zweite Stein des Zugs ist der zuletzt gespielte Stein b")
	assert_eq(verlauf.size(), 1, "Nach pop ist der Zug aus dem Verlauf")
	var davor: Array = verlauf.pop()
	assert_true(davor[0] == unten and davor[1] == mitte, "Der zweite pop liefert den ersten Zug")
	assert_true(verlauf.is_empty(), "Nach zwei pops ist der Verlauf leer")


func test_clear_entfernt_alle_zuege() -> void:
	# clear() leert den Verlauf komplett (z. B. wenn ein neues Spiel
	# startet und altes Undo nicht mehr moeglich sein darf).
	var verlauf := MoveHistory.new()
	var board := _brett_mit([Vector3i(2, 4, 0), Vector3i(4, 4, 0), Vector3i(4, 4, 1)])
	verlauf.push(board.tiles[0], board.tiles[1])
	verlauf.push(board.tiles[1], board.tiles[2])
	verlauf.clear()
	assert_true(verlauf.is_empty(), "clear macht den Verlauf leer")
	assert_eq(verlauf.size(), 0, "Nach clear hat der Verlauf Groesse 0")
	assert_eq(verlauf.size(), 0, "Nach clear hat der Verlauf Groesse 0")


func test_entfernen_macht_verdeckte_steine_frei() -> void:
	# Abnahmekriterium T16: Nach dem Entfernen eines Paares sind die
	# darunter liegenden Steine frei (die frei-Regel von T14 rechnet
	# automatisch mit removed = true).
	var board := _brett_mit([Vector3i(2, 4, 0), Vector3i(4, 4, 0), Vector3i(4, 4, 1)])
	var unten: Tile = board.get_tile_at(4, 4, 0)
	var oben: Tile = board.get_tile_at(4, 4, 1)
	var frei_links: Tile = board.get_tile_at(2, 4, 0)
	assert_true(not board.is_tile_free(unten), "Vorher: unten ist bedeckt und nicht frei")
	# Paar entfernen: oben + frei_links werden abgeraeumt.
	board.remove_pair(oben, frei_links)
	assert_true(oben.removed and frei_links.removed, "Beide Steine des Paars sind entfernt")
	assert_true(board.is_tile_free(unten), "Nach dem Entfernen ist der bedeckte Stein frei")
	assert_eq(board.remaining_count(), 1, "Ein Paar weniger auf dem Brett")


func test_wiederherstellen_stellt_den_zustand_wieder_her() -> void:
	# Abnahmekriterium T16: Nach remove_pair + restore_pair ist das Brett
	# zustandsidentisch zum Zustand davor: Die removed-Marken sind zurueck
	# und die frei-Regel ergibt wieder dieselben Ergebnisse.
	var board := _brett_mit([Vector3i(2, 4, 0), Vector3i(4, 4, 0), Vector3i(4, 4, 1)])
	var unten: Tile = board.get_tile_at(4, 4, 0)
	var oben: Tile = board.get_tile_at(4, 4, 1)
	var frei_links: Tile = board.get_tile_at(2, 4, 0)
	# Schritt 1: Den Zustand VORHER festhalten.
	var war_unten_frei: bool = board.is_tile_free(unten)
	var war_oben_frei: bool = board.is_tile_free(oben)
	var war_links_frei: bool = board.is_tile_free(frei_links)
	var war_anzahl: int = board.remaining_count()
	# Schritt 2: Ein Paar entfernen und es danach zurueckholen.
	board.remove_pair(oben, frei_links)
	assert_true(oben.removed and frei_links.removed, "Nach remove_pair sind beide Steine entfernt")
	board.restore_pair(oben, frei_links)
	assert_true(not oben.removed, "Nach restore_pair ist Stein a nicht mehr entfernt")
	assert_true(not frei_links.removed, "Nach restore_pair ist Stein b nicht mehr entfernt")
	# Schritt 3: Zustand ist wieder derselbe wie vor dem Entfernen.
	assert_eq(board.is_tile_free(unten), war_unten_frei, "Die frei-Regel fuer unten ist wieder wie vorher")
	assert_eq(board.is_tile_free(oben), war_oben_frei, "Die frei-Regel fuer oben ist wieder wie vorher")
	assert_eq(board.is_tile_free(frei_links), war_links_frei, "Die frei-Regel fuer den Seiten-Stein ist wieder wie vorher")
	assert_eq(board.remaining_count(), war_anzahl, "Die Stein-Anzahl ist wieder wie vorher")


func test_remove_pair_mit_null_aendert_nichts() -> void:
	# Sonderfall: Ein null-Stein (oder ein Stein, der nicht auf diesem
	# Brett steht) darf das Brett nicht veraendern und keinen Fehler
	# machen - abgeraeumt wird nur, was wirklich am Brett steht.
	var board := _brett_mit([Vector3i(2, 4, 0), Vector3i(4, 4, 0)])
	var fremder_stein: Tile = Tile.new(&"bamboo_1", 99, 99, 99)
	# Beide "Steine" sind ungueltig: null und ein Fremd-Stein.
	board.remove_pair(fremder_stein, null)
	assert_eq(board.remaining_count(), 2, "Ungueltige Steine werden nicht vom Brett entfernt")
	assert_true(not fremder_stein.removed, "Der Fremd-Stein selbst bleibt unangetastet")
	# Ein gueltiger Stein neben einem ungueltigen: Nur der gueltige wird
	# entfernt, der ungueltige wird ignoriert (kein Absturz).
	board.remove_pair(fremder_stein, board.tiles[0])
	assert_true(board.tiles[0].removed, "Der gueltige Stein wird entfernt, der Fremd-Stein ignoriert")
	assert_eq(board.remaining_count(), 1, "Nur der gueltige Stein zaehlt weniger")