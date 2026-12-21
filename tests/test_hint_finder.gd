extends TestBase
## Tests fuer die Hinweis-Logik (T17): HintFinder findet alle moeglichen
## Paare unter den freien Steinen. Die Aufgabe steht in
## docs/spec/phase_2_logik.md (T17), der Code in
## scripts/logic/hint_finder.gd.

## Legt ein Brett aus einem Plan an. Der Plan ist eine Liste von Eintraegen,
## jeder Eintrag ist [Position, Art]. So koennen die Tests sich einfach
## kleine, genau bekannte Bretter bauen.
func _brett_mit(plan: Array) -> Board:
	# Schritt 1: Alle Positionen sammeln und das Brett aufbauen.
	var board := Board.new()
	var positionen: Array[Vector3i] = []
	for eintrag in plan:
		positionen.append(eintrag[0])
	board.setup(positionen)
	# Schritt 2: Jede Position bekommt die gewuenschte Art.
	for eintrag in plan:
		var position: Vector3i = eintrag[0]
		var stein: Tile = board.get_tile_at(position.x, position.y, position.z)
		stein.kind = eintrag[1]
	return board


## Baut aus einer Paar-Liste eine Liste von Text-Schluesseln, einer pro Paar.
## Die beiden Positionen eines Paares werden alphabetisch sortiert, damit
## (a, b) und (b, a) denselben Schluessel bekommen. So kann der Test
## pruefen, ob dasselbe Paar doppelt vorkommt.
func _paare_als_schluessel(paare: Array[Array]) -> Array[String]:
	var schluessel: Array[String] = []
	for paar in paare:
		var text_a: String = str(paar[0].position_key())
		var text_b: String = str(paar[1].position_key())
		# Schritt 1: Die beiden Texte in eine feste Reihenfolge bringen.
		if text_a > text_b:
			var hilfe: String = text_a
			text_a = text_b
			text_b = hilfe
		# Schritt 2: Vereinigen und anhaengen.
		schluessel.append(text_a + "|" + text_b)
	return schluessel


func test_vier_gleiche_steine_ergeben_sechs_paare() -> void:
	# Abnahmekriterium T17: Vier freie Steine derselben Art ergeben
	# genau 6 Paare. Rechenweg: Aus 4 Steinen waehlt man 2 =
	# (4 * 3) / 2 = 6 Kombinationen.
	# Die vier Steine liegen weit genug auseinander (Abstand 10 statt 2),
	# damit KEINER von ihnen seitlich blockiert ist und alle frei sind
	# (Regel aus T14). Blockaden werden separat unten getestet.
	var plan: Array = [
		[Vector3i(0, 0, 0), &"bamboo_1"],
		[Vector3i(10, 0, 0), &"bamboo_1"],
		[Vector3i(20, 0, 0), &"bamboo_1"],
		[Vector3i(30, 0, 0), &"bamboo_1"],
	]
	var board: Board = _brett_mit(plan)
	var paare: Array[Array] = HintFinder.find_all_pairs(board)
	assert_eq(paare.size(), 6, "Vier gleiche freie Steine ergeben 6 Paare")
	# Zusatzpruefung: Jedes gefundene Paar besteht aus zwei verschiedenen
	# Steinen, die laut Match-Regel (T10) wirklich zusammenpassen.
	for paar in paare:
		assert_eq(paar.size(), 2, "Jedes Paar hat genau zwei Steine")
		assert_true(paar[0] != paar[1], "Ein Paar besteht aus zwei verschiedenen Steinen")
		assert_true(MatchRules.tiles_match(paar[0], paar[1]), "Jedes Paar passt laut Match-Regel")
	# Zusatzpruefung: Kein Paar darf doppelt da sein (jede Kombination
	# nur einmal, nicht auch in umgekehrter Reihenfolge).
	var schluessel: Array[String] = _paare_als_schluessel(paare)
	var eindeutige_schluessel: Dictionary = {}
	for eintrag in schluessel:
		eindeutige_schluessel[eintrag] = true
	assert_eq(eindeutige_schluessel.size(), paare.size(), "Jedes Paar kommt nur einmal vor")


func test_blockierte_steine_zaehlen_nicht() -> void:
	# Nur FREIE Steine duerfen ein Paar bilden. Drei gleiche Steine in
	# einer Reihe: Der mittlere hat links und rechts einen Nachbarn und
	# ist blockiert. Nur die beiden aeusseren sind frei => genau 1 Paar.
	var plan: Array = [
		[Vector3i(0, 0, 0), &"bamboo_1"],
		[Vector3i(2, 0, 0), &"bamboo_1"],
		[Vector3i(4, 0, 0), &"bamboo_1"],
	]
	var board: Board = _brett_mit(plan)
	var paare: Array[Array] = HintFinder.find_all_pairs(board)
	assert_eq(paare.size(), 1, "Nur die beiden aeusseren freien Steine bilden ein Paar")


func test_verdeckte_steine_zaehlen_nicht() -> void:
	# Ein Stein unter einem anderen Stein ist bedeckt und damit nicht
	# frei. Zwei gleiche Steine, einer verdeckt den anderen => kein Paar.
	var plan: Array = [
		[Vector3i(4, 4, 0), &"bamboo_1"],
		[Vector3i(4, 4, 1), &"bamboo_1"],
	]
	var board: Board = _brett_mit(plan)
	var paare: Array[Array] = HintFinder.find_all_pairs(board)
	assert_eq(paare.size(), 0, "Ein bedeckter Stein darf kein Paar bilden")
	assert_true(not HintFinder.has_move(board), "Ohne freies Paar gibt es keinen Zug")
func test_entfernte_steine_zaehlen_nicht() -> void:
	# Abgeraeumte Steine sind nicht mehr am Spiel beteiligt: Von zwei
	# gleichen Steinen ist einer entfernt => kein Paar mehr.
	var plan: Array = [
		[Vector3i(0, 0, 0), &"bamboo_1"],
		[Vector3i(10, 0, 0), &"bamboo_1"],
	]
	var board: Board = _brett_mit(plan)
	var links: Tile = board.get_tile_at(0, 0, 0)
	var rechts: Tile = board.get_tile_at(10, 0, 0)
	board.remove_pair(links, rechts)
	var paare: Array[Array] = HintFinder.find_all_pairs(board)
	assert_eq(paare.size(), 0, "Entfernte Steine koennen kein Paar bilden")


func test_blumen_passen_untereinander() -> void:
	# Abnahmekriterium T17: Blumen werden untereinander gefunden, auch
	# wenn es verschiedene Blumen sind (alle Blumen sind eine Gruppe).
	var plan: Array = [
		[Vector3i(0, 0, 0), &"flower_1"],
		[Vector3i(10, 0, 0), &"flower_3"],
	]
	var board: Board = _brett_mit(plan)
	var paare: Array[Array] = HintFinder.find_all_pairs(board)
	assert_eq(paare.size(), 1, "Zwei verschiedene Blumen bilden ein Paar")
	assert_true(HintFinder.has_move(board), "Blumen-Paar zaehlt als moeglicher Zug")


func test_blume_und_jahreszeit_sind_kein_paar() -> void:
	# Blume und Jahreszeit sind verschiedene Match-Gruppen (Regel aus
	# T10): Sie duerfen kein Paar bilden, auch wenn beide frei sind.
	var plan: Array = [
		[Vector3i(0, 0, 0), &"flower_1"],
		[Vector3i(10, 0, 0), &"season_1"],
	]
	var board: Board = _brett_mit(plan)
	var paare: Array[Array] = HintFinder.find_all_pairs(board)
	assert_eq(paare.size(), 0, "Blume und Jahreszeit sind kein Paar")
	assert_true(not HintFinder.has_move(board), "Kein freies Paar => has_move ist false")


func test_jahreszeiten_passen_untereinander() -> void:
	# Wie bei den Blumen: Alle Jahreszeiten sind eine Gruppe und duerfen
	# sich frei untereinander paaren.
	var plan: Array = [
		[Vector3i(0, 0, 0), &"season_2"],
		[Vector3i(10, 0, 0), &"season_4"],
	]
	var board: Board = _brett_mit(plan)
	var paare: Array[Array] = HintFinder.find_all_pairs(board)
	assert_eq(paare.size(), 1, "Zwei verschiedene Jahreszeiten bilden ein Paar")


func test_ohne_paar_ist_die_liste_leer() -> void:
	# Abnahmekriterium T17: Gibt es kein Paar, liefert find_all_pairs
	# eine leere Liste und has_move ist false.
	var plan: Array = [
		[Vector3i(0, 0, 0), &"bamboo_1"],
		[Vector3i(10, 0, 0), &"bamboo_2"],
		[Vector3i(20, 0, 0), &"circle_3"],
	]
	var board: Board = _brett_mit(plan)
	var paare: Array[Array] = HintFinder.find_all_pairs(board)
	assert_eq(paare.size(), 0, "Drei verschiedene Arten ergeben kein Paar")
	assert_true(not HintFinder.has_move(board), "Ohne Paar gibt es keinen Zug")


func test_find_hint_liefert_ein_gueltiges_paar() -> void:
	# find_hint waehlt ein Paar zufaellig aus allen moeglichen Paaren
	# aus. Pruefung: Der Hinweis ist ein Paar aus find_all_pairs, beide
	# Steine passen zusammen und sind frei. Mit festem Seed ist das
	# Ergebnis reproduzierbar (der Test muss immer gleich laufen).
	var plan: Array = [
		[Vector3i(0, 0, 0), &"bamboo_1"],
		[Vector3i(2, 0, 0), &"bamboo_1"],
		[Vector3i(10, 0, 0), &"flower_2"],
		[Vector3i(12, 0, 0), &"flower_4"],
	]
	var board: Board = _brett_mit(plan)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	var aller_paare: Array[Array] = HintFinder.find_all_pairs(board)
	assert_eq(aller_paare.size(), 2, "Zwei Gruppen mit je zwei Steinen => zwei Paare")
	var hinweis: Array = HintFinder.find_hint(board, rng)
	assert_eq(hinweis.size(), 2, "Der Hinweis besteht aus zwei Steinen")
	assert_true(MatchRules.tiles_match(hinweis[0], hinweis[1]), "Die Hinweis-Steine passen zusammen")
	assert_true(board.is_tile_free(hinweis[0]), "Hinweis-Stein a ist frei")
	assert_true(board.is_tile_free(hinweis[1]), "Hinweis-Stein b ist frei")
	# Der Hinweis muss EIN der gefundenen Paare sein.
	var schluessel_liste: Array[String] = _paare_als_schluessel(aller_paare)
	var hinweis_schluessel: Array[String] = _paare_als_schluessel([hinweis])
	assert_true(schluessel_liste.has(hinweis_schluessel[0]), "Der Hinweis ist eines der gefundenen Paare")


func test_find_hint_ist_reproduzierbar() -> void:
	# Abnahmekriterium T17: "Test stellt sicher, dass der Hinweis bei
	# gleichem Seed reproduzierbar ist."
	# Zwei getrennte Brett-Kopien, zwei getrennte RNGs, derselbe Seed:
	# Der Hinweis muss in beiden Faellen DASSELBE Paar sein.
	var plan: Array = [
		[Vector3i(0, 0, 0), &"bamboo_1"],
		[Vector3i(10, 0, 0), &"bamboo_1"],
		[Vector3i(20, 0, 0), &"bamboo_2"],
		[Vector3i(30, 0, 0), &"bamboo_2"],
		[Vector3i(40, 0, 0), &"bamboo_3"],
		[Vector3i(50, 0, 0), &"bamboo_3"],
	]
	var board_a: Board = _brett_mit(plan)
	var board_b: Board = _brett_mit(plan)

	# Zwei separate RNGs mit demselben Seed.
	var rng_a := RandomNumberGenerator.new()
	rng_a.seed = 777
	var rng_b := RandomNumberGenerator.new()
	rng_b.seed = 777

	var hinweis_a: Array = HintFinder.find_hint(board_a, rng_a)
	var hinweis_b: Array = HintFinder.find_hint(board_b, rng_b)

	assert_eq(hinweis_a.size(), 2, "Der Hinweis besteht aus zwei Steinen")
	# Beide Steine des Hinweises muessen an denselben Positionen liegen.
	var pos_a1: Vector3i = hinweis_a[0].position_key()
	var pos_a2: Vector3i = hinweis_a[1].position_key()
	var pos_b1: Vector3i = hinweis_b[0].position_key()
	var pos_b2: Vector3i = hinweis_b[1].position_key()
	assert_eq(pos_a1, pos_b1, "Der erste Hinweis-Stein ist bei gleichem Seed derselbe")
	assert_eq(pos_a2, pos_b2, "Der zweite Hinweis-Stein ist bei gleichem Seed derselbe")


func test_find_hint_ohne_moeglichkeit_liefert_leeren_array() -> void:
	# Sonderfall: Es gibt kein freies Paar. Dann darf find_hint nicht
	# abstuerzen oder einen leeren Stein zurueckgeben, sondern liefert
	# ein leeres Array.
	var plan: Array = [
		[Vector3i(0, 0, 0), &"bamboo_1"],
		[Vector3i(10, 0, 0), &"circle_2"],
	]
	var board: Board = _brett_mit(plan)
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var hinweis: Array = HintFinder.find_hint(board, rng)
	assert_eq(hinweis.size(), 0, "Ohne Moeglichkeit ist der Hinweis leer")