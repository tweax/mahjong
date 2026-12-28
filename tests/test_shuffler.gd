## test_shuffler.gd
##
## Zweck: Prueft den Mischer (Shuffler, Aufgabe T18). Der Mischer verteilt
##        die noch liegenden Steine neu, damit nach einer festgefahrenen
##        Runde weitergespielt werden kann - ohne dass dabei ungewollte
##        Steine entstehen oder verschwinden.
## Zusammenspiel: Benutzt Shuffler (T18), Board/Tile (T14),
##        BoardGenerator (T15) fuer ein gueltiges Ausgangsbrett,
##        HintFinder (T17) fuer die "gibt es noch einen Zug"-Pruefung
##        und MatchRules/TileKinds (T09/T10) fuer die Match-Regeln.
##        Erbt von TestBase (assert_true, assert_eq, failures).
## Wo aenderst du was?:
##   - Die Shuffle-Regeln: scripts/logic/shuffler.gd
##   - Die Paar-Regeln: scripts/logic/match_rules.gd
## Lernhinweise:
##   - Ein "Midgame-Zustand" entsteht hier ganz natuerlich: Wir erzeugen
##     ein loesbares Brett und entfernen ein paar Paarchen ueber
##     Board.remove_pair(). Was uebrig bleibt, ist ein realistischer
##     Zwischenstand einer laufenden Partie.
extends TestBase

## Hilfs-Funktion: erzeugt ein Brett im Turtle-Layout und entfernt
## "anzahl_paare" Paare ueber die Loesung des Generators, bis ein
## echter Midgame-Zustand uebrig ist.
## [param seed] Seed fuer den Brett-Generator (gleicher Seed = gleiches Brett).
## [param anzahl_paare] Wie viele Paare vorab entfernt werden sollen.
## [return] Das Brett mit den verbleibenden Steinen.
func _erzeuge_midgame_brett(seed: int, anzahl_paare: int) -> Board:
	# Das Turtle-Layout laden (genauso wie in tests/test_board_generator.gd)
	# und daraus ein garantielt loesbares Brett erzeugen. Wichtig: Der
	# Brett-Generator nimmt einen INT-Seed, nicht einen Zufalls-Generator -
	# daraus leitet er intern alle Versuche ab (Wiederholbarkeit).
	var layout: LayoutData = LayoutLoader.load_from_file("res://data/layouts/turtle.json")
	assert_true(layout != null, "Turtle-Layout sollte laden")
	var board := BoardGenerator.generate(layout, seed)
	assert_true(board != null, "Brett-Generator sollte mit Seed " + str(seed) + " erfolgreich sein")
	# Ein Paar nach dem anderen ueber die Loesung entfernen. Da die
	# Loesung die Paare in legitimer Reihenfolge enthaelt, ist jedes
	# dieser Paare beim Entfernen noch frei und passt zusammen.
	for index: int in range(anzahl_paare):
		var paar: Array = BoardGenerator.last_solution[index]
		board.remove_pair(paar[0], paar[1])
	return board


## Sammelt die Steinarten aller liegenden (nicht entfernten) Steine
## als sortierte Liste, damit wir "selbe Steine" pruefen koennen.
## [return] Sortierte Liste der Arten (als String, zum Vergleichen).
func _gesammelte_arten(board: Board) -> Array:
	var arten: Array = []
	for tile: Tile in board.tiles:
		if not tile.removed:
			arten.append(String(tile.kind))
	arten.sort()
	return arten


## Hilfs-Funktion: spielt die Loesung BoardGenerator.last_solution auf
## dem Brett ab. Jede Paar-Gruppe muss dabei frei sein und zusammenpassen.
## [return] true, wenn das Brett dabei komplett leergeraeumt wurde.
func _replaye_loesung(board: Board) -> bool:
	for paar: Array in BoardGenerator.last_solution:
		var stein_a: Tile = paar[0]
		var stein_b: Tile = paar[1]
		if not board.is_tile_free(stein_a):
			return false
		if not board.is_tile_free(stein_b):
			return false
		if not MatchRules.tiles_match(stein_a, stein_b):
			return false
		board.remove_pair(stein_a, stein_b)
	return board.remaining_count() == 0


## Kern-Pruefung: Vor- und Nach-Mischen muss DIESELBE Menge an
## Steinarten vorliegen. Der Mischer darf keine Steine erfinden oder
## verlieren - er verteilt nur die vorhandenen neu.
## Wir probieren das mit mehreren Seeds und mehreren Zwischenstaenden.
func test_mischen_erhaelt_die_selbe_steiliste() -> void:
	# Mehrere Zwischenstaende: frueh (40 Paare weg), mitte (60) und
	# spaet (68 von 72 Paaren weg). Dazu mehrere Seeds.
	for anzahl_paare: int in [40, 60, 68]:
		for seed: int in [1, 2, 3]:
			var board := _erzeuge_midgame_brett(seed, anzahl_paare)
			var arten_vorher: Array = _gesammelte_arten(board)
			var misch_rng := RandomNumberGenerator.new()
			misch_rng.seed = seed + 100
			var ok: bool = Shuffler.shuffle(board, misch_rng)
			assert_true(ok, "Mischen sollte gelingen (Seed " + str(seed) + ", " + str(anzahl_paare) + " Paare entfernt)")
			var arten_nachher: Array = _gesammelte_arten(board)
			assert_eq(arten_nachher, arten_vorher, "Steiliste muss unveraendert sein (Seed " + str(seed) + ", " + str(anzahl_paare) + " Paare)")


## Kern-Pruefung: Nach dem Mischen muss das Brett wieder komplett
## leerraumbar sein. Die beim Mischen gespeicherte Loesung muss also
## alle Paare in legitimer Reihenfolge enthalten.
func test_mischen_laedt_brett_das_wieder_loesbar_ist() -> void:
	for anzahl_paare: int in [30, 55, 70]:
		for seed: int in [7, 8]:
			var board := _erzeuge_midgame_brett(seed, anzahl_paare)
			var misch_rng := RandomNumberGenerator.new()
			misch_rng.seed = seed * 10 + 1
			var ok: bool = Shuffler.shuffle(board, misch_rng)
			assert_true(ok, "Mischen sollte gelingen")
			assert_true(HintFinder.has_move(board), "Nach dem Mischen muss mindestens ein Zug existieren")
			var geloest: bool = _replaye_loesung(board)
			assert_true(geloest, "Die Loesung muss das Restbrett vollstaendig leerraeumen koennen")


## Entfernte Steine duerfen vom Mischen NICHT angefasst werden: Sie
## bleiben entfernt und behalten ihre Art. Sonst wuerden im Spiel
## ploetzlich Steine auftauchen, die schon weg sind.
func test_mischen_aendert_entfernte_steine_nicht() -> void:
	var board := _erzeuge_midgame_brett(5, 20)
	# Merken, welche Steine schon entfernt sind und welche Art sie haben.
	var entfernte_vorher: Array = []
	for tile: Tile in board.tiles:
		if tile.removed:
			entfernte_vorher.append([tile, String(tile.kind)])
	var misch_rng := RandomNumberGenerator.new()
	misch_rng.seed = 99
	var ok: bool = Shuffler.shuffle(board, misch_rng)
	assert_true(ok, "Mischen sollte gelingen")
	for eintrag: Array in entfernte_vorher:
		var tile: Tile = eintrag[0]
		var art: String = eintrag[1]
		assert_true(tile.removed, "Entfernte Steine muessen entfernt bleiben")
		assert_eq(String(tile.kind), art, "Entfernte Steine duerfen ihre Art nicht aendern")


## Das Mischen darf nur die Steinarten verteilen, nie die Positionen
## veraendern: Jeder Stein muss nach shuffle() noch an exakt derselben
## Rasterstelle (x, y, z) liegen. Sonst wuerde die Darstellung (die die
## Positionen der Steine fuer die Pixelposition benutzt) nicht mehr zum
## Logik-Brett passen. Pruefung mit einem Midgame-Brett: Vorher jede
## Position merken, mischen, danach dieselbe Position nachrechnen.
func test_mischen_laesst_positionen_unveraendert() -> void:
	var board := _erzeuge_midgame_brett(13, 45)
	# Vorher: Jeder Stein merkt sich seine Rasterposition als String.
	var positionen_vorher: Array = []
	for tile: Tile in board.tiles:
		positionen_vorher.append([tile, str(tile.position_key())])
	var misch_rng := RandomNumberGenerator.new()
	misch_rng.seed = 4712
	assert_true(Shuffler.shuffle(board, misch_rng), "Mischen sollte gelingen")
	for eintrag: Array in positionen_vorher:
		var tile: Tile = eintrag[0]
		var position: String = eintrag[1]
		assert_eq(str(tile.position_key()), position, "Jeder Stein muss seine Position behalten")


## Sonderfall Blumen und Jahreszeiten: Diese Arten pairen sich frei
## innerhalb ihrer Gruppe (jede Blume zu jeder Blume). Der Mischer muss
## auch dann korrekt arbeiten, wenn nur noch Sonder-Arten uebrig sind.
func test_mischen_funktioniert_auch_mit_blumen_und_jahreszeiten() -> void:
	# Ein kleines Brett mit genau 8 Positionen bauen (2 Reihen, je 4 Steine).
	var positionen: Array[Vector3i] = []
	for x: int in [0, 2, 4, 6]:
		positionen.append(Vector3i(x, 0, 0))
		positionen.append(Vector3i(x, 0, 2))
	var board := Board.new()
	board.setup(positionen)
	# Alle 8 Positionen mit den Blumen- und Jahreszeiten-Arten fuellen.
	var sonder_arten: Array = []
	for art: StringName in TileKinds.all_kinds():
		var gruppe: StringName = TileKinds.match_group(art)
		if gruppe == TileKinds.MATCH_GROUP_BLUMEN or gruppe == TileKinds.MATCH_GROUP_JAHRESZEITEN:
			sonder_arten.append(art)
	assert_eq(sonder_arten.size(), 8, "Es gibt genau 4 Blumen und 4 Jahreszeiten")
	for index: int in range(positionen.size()):
		board.tiles[index].kind = sonder_arten[index]
	# Ein Blumen-Paar (zwei Blumensteine) entfernen, damit nur noch
	# 2 Blumen und 4 Jahreszeiten uebrig sind - der Sonderfall muss
	# gerade bleiben.
	var blumen_index_a: int = -1
	var blumen_index_b: int = -1
	for index: int in range(sonder_arten.size()):
		if TileKinds.match_group(sonder_arten[index]) == TileKinds.MATCH_GROUP_BLUMEN:
			if blumen_index_a == -1:
				blumen_index_a = index
			else:
				blumen_index_b = index
	board.remove_pair(board.tiles[blumen_index_a], board.tiles[blumen_index_b])
	var arten_vorher: Array = _gesammelte_arten(board)
	var misch_rng := RandomNumberGenerator.new()
	misch_rng.seed = 123
	var ok: bool = Shuffler.shuffle(board, misch_rng)
	assert_true(ok, "Mischen muss auch mit Sonder-Gruppen gelingen")
	assert_eq(_gesammelte_arten(board), arten_vorher, "Steiliste muss erhalten bleiben")


## Wenn weniger als zwei Steine uebrig sind, kann kein Paar mehr
## gebildet werden. Der Mischer muss das mit false melden.
func test_weniger_als_zwei_steine_liefert_false() -> void:
	var layout: LayoutData = LayoutLoader.load_from_file("res://data/layouts/turtle.json")
	var board := BoardGenerator.generate(layout, 11)
	# Alle Paare bis auf das letzte entfernen -> es bleiben genau zwei
	# Steine uebrig.
	for index: int in range(BoardGenerator.last_solution.size() - 1):
		var paar: Array = BoardGenerator.last_solution[index]
		board.remove_pair(paar[0], paar[1])
	# Damit NUR EIN Stein uebrig ist, markieren wir einen der beiden
	# letzten Steine zusaetzlich manuell als entfernt. (remove_pair geht
	# hier nicht: es braucht immer ein komplettes, passendes Paar.)
	var letztes_paar: Array = BoardGenerator.last_solution[-1]
	letztes_paar[0].removed = true
	assert_eq(board.remaining_count(), 1, "Vor dem Mischen soll genau ein Stein uebrig sein")
	var misch_rng := RandomNumberGenerator.new()
	misch_rng.seed = 5
	var ok: bool = Shuffler.shuffle(board, misch_rng)
	assert_true(not ok, "Bei weniger als zwei Steinen muss false zurueckkommen")


## Prueft den Fehlerfall, in dem das Mischen nicht moeglich ist:
## Zwei Steine, die senkrecht uebereinander liegen, koennen sich nie
## gegenseitig frei machen (der obere deckt den unteren). Der Mischer
## muss false liefern und das Brett UNVERAENDERT lassen.
func test_wenn_mischen_scheitert_bleibt_das_brett_unveraendert() -> void:
	# Zwei Positionen: eine direkt auf der anderen (Stapel).
	# Typed Array, damit board.setup() (Parameter Array[Vector3i]) den
	# korrekten Typ bekommt - gleiches Muster wie ueberall sonst.
	var positionen: Array[Vector3i] = [Vector3i(4, 4, 0), Vector3i(4, 4, 1)]
	var board := Board.new()
	board.setup(positionen)
	# Beide Steine bekommen DIESELBE Art (bamboo_1), damit ueberhaupt ein
	# Paar gebildet wird. Scheitert das Mischen, dann ausschliesslich an
	# der Geometrie: der untere Stein ist bedeckt und nie frei. (Mit
	# zwei verschiedenen Arten wie bamboo_1/bamboo_2 wuerde schon die
	# Paar-Bildung scheitern - dann testete dieser Test die Geometrie
	# nicht.)
	board.tiles[0].kind = &"bamboo_1"
	board.tiles[1].kind = &"bamboo_1"
	var arten_vorher: Array = _gesammelte_arten(board)
	var misch_rng := RandomNumberGenerator.new()
	misch_rng.seed = 77
	var ok: bool = Shuffler.shuffle(board, misch_rng)
	assert_true(not ok, "Bei zwei gestapelten Steinen muss false zurueckkommen")
	assert_eq(_gesammelte_arten(board), arten_vorher, "Bei Fehlschlag darf sich die Art nicht aendern")


## Gleicher Seed = gleiches gemischtes Brett: Der Mischer darf nur den
## uebergebenen rng benutzen (kein Array.shuffle() mit globalem Zufall),
## sonst waere das Spiel bei gleichem Seed nicht wiederholbar. Wir
## erzeugen ZWEI baugleich identische Midgame-Bretter und mischen jedes
## mit einem eigenen, aber GLEICH eingestellten Generator.
func test_mischen_mit_gleichem_seed_ist_reproduzierbar() -> void:
	# Gleicher Seed und gleiche Anzahl entfernter Paare = gleiche
	# Ausgangsbretter (BoardGenerator ist selbst seed-abhaengig).
	var board_a: Board = _erzeuge_midgame_brett(21, 50)
	var board_b: Board = _erzeuge_midgame_brett(21, 50)
	var misch_rng_a := RandomNumberGenerator.new()
	misch_rng_a.seed = 4711
	var misch_rng_b := RandomNumberGenerator.new()
	misch_rng_b.seed = 4711
	assert_true(Shuffler.shuffle(board_a, misch_rng_a), "Mischen auf Brett A sollte gelingen")
	assert_true(Shuffler.shuffle(board_b, misch_rng_b), "Mischen auf Brett B sollte gelingen")
	# Beide Bretter haben dieselbe Positions-Reihenfolge. An jeder
	# Stelle muss danach DIESELBE Art stehen - sonst war der Zufall
	# nicht allein auf den uebergebenen Generator zurueckzufuehren.
	for index: int in range(board_a.tiles.size()):
		var art_a: String = String(board_a.tiles[index].kind)
		var art_b: String = String(board_b.tiles[index].kind)
		assert_eq(art_a, art_b, "Gleicher Seed muss an Position " + str(index) + " die gleiche Art ergeben")


## Fehlerfall ungerade Match-Gruppe: Zwei bamboo_1 und ein bamboo_2
## lassen sich nicht komplett zu Paaren bilden (bamboo_2 hat nur ein
## Exemplar uebrig). Der Mischer muss das mit false melden und das
## Brett UNVERAENDERT lassen - wie bei jedem anderen Fehlschlag auch.
func test_ungerade_matchgruppe_liefert_false_und_aendert_nichts() -> void:
	# Drei Positionen weit auseinander: kein Stapel, keine Blockade.
	# Wichtig: Es geht hier NUR um die Paar-Bildung, nicht um die
	# Geometrie (die wird separat im Fehlerfall-Test oben geprueft).
	var positionen: Array[Vector3i] = [Vector3i(0, 0, 0), Vector3i(6, 0, 0), Vector3i(12, 0, 0)]
	var board := Board.new()
	board.setup(positionen)
	# Zwei Steine der einen Art, einer der anderen: die Gruppe
	# bamboo_2 hat eine UNGERADE Anzahl und kann nicht paaren.
	board.tiles[0].kind = &"bamboo_1"
	board.tiles[1].kind = &"bamboo_1"
	board.tiles[2].kind = &"bamboo_2"
	var arten_vorher: Array = _gesammelte_arten(board)
	var misch_rng := RandomNumberGenerator.new()
	misch_rng.seed = 31
	var ok: bool = Shuffler.shuffle(board, misch_rng)
	assert_true(not ok, "Bei einer ungeraden Match-Gruppe muss false zurueckkommen")
	assert_eq(_gesammelte_arten(board), arten_vorher, "Bei Fehlschlag darf sich die Art nicht aendern")