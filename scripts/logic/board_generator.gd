## board_generator.gd
##
## Zweck: Verteilt die Steinarten so auf das Spielbrett, dass das Brett
##        GARANTIERT komplett abgeraeumt werden kann ("loesbare
##        Verteilung"). Der Trick: Wir bauen das Brett rueckwaerts auf.
## Zusammenspiel: Benutzt Board (T14) fuer die "frei"-Regel und
##        TileSetFactory (T11) fuer die 72 Paare; MatchRules (T10) wird
##        nur in den Tests zum Pruefen der Loesung herangezogen.
##        Enthält keine Nodes und keine Autoloads, nur reine Logik.
## Wo ändere ich was?:
##   - Wie die Paare auf die freien Positionen verteilt werden:
##     assign_kinds() unten. ZUERST die Tests in
##     tests/test_board_generator.gd anpassen!
##   - Wie oft versucht wird: GameConfig.GENERATOR_MAX_ATTEMPTS in
##     scripts/config/game_config.gd (diese Datei kennt die Zahl nicht
##     selbst).
##   - Wie die 72 Paare zusammengesetzt werden:
##     scripts/logic/tile_set_factory.gd (T11).
## Lernhinweise:
##   - Das Rueckwaerts-Verfahren erklaert assign_kinds() unten. Kurzfassung:
##     Man stellt sich vor, man raeumt ein VOLLES Brett ab und filmt das.
##     Dreht man den Film zurueck, sieht man, wie Steinpaare auf ein
##     leeres Brett zuwachsen. Dieses Zurueck-Denken ist der Algorithmus.
##   - "static var last_solution": Eine gemeinsame Variable, die zur
##     Klasse gehoert (nicht zu einem einzelnen Objekt). Nach jedem
##     erfolgreichen Aufruf steht dort die Loesung des letzten Bretts.
class_name BoardGenerator
extends RefCounted

## Die Loesung des letzten Versuchs: alle Paare in Abraeum-Reihenfolge.
## Jedes Paar ist [stein_a, stein_b] mit Tile-Objekten. Wer die Paare
## in GENAU dieser Reihenfolge abraeumt, gewinnt das Spiel. Nach einem
## Fehlschlag (false) ist der Inhalt nicht definiert und wird beim
## naechsten Aufruf wieder neu aufgebaut.
static var last_solution: Array = []


## Verteilt die Paare auf die Steine des Bretts, sodass das Brett
## garantiert losbar ist. Das Brett muss vorher mit Board.setup()
## gefuellt worden sein (alle Steine mit removed = false).
## Ablauf (Rueckwaerts-Verfahren, Schritt fuer Schritt):
##   1. Wir schauen, welche Steine frei sind (Board.get_free_tiles, T14).
##   2. Wir ziehen ZUFALLIG zwei verschiedene freie Steine.
##   3. Diesen zwei Steinen geben wir das naechste Paar aus "pairs".
##   4. Beide Steine markieren wir VORUEBERGAENDIG als entfernt
##      (removed = true) und merken das Paar in last_solution.
##   5. Wiederhole 1-4, bis kein Stein mehr uebrig ist.
## Warum das ausreicht: Jeder in Schritt 4 gemerkte Schritt war in dem
## momentanen Brettzustand mit beiden Steinen FREI. Die gemerkte
## Reihenfolge ist deshalb schon die legale Abraeum-Reihenfolge: Beim
## echten Abraeumen steht vor jedem Paar genau der Brettzustand, in dem
## es zuvor ausgewaehlt wurde.
## Scheitern tut das Verfahren nur, wenn es weniger als zwei freie
## Steine gibt (z. B. ein 2er-Stapel: der untere ist bedeckt). Dann
## setzen wir alles zurueck und liefern false - generate() wiederholt
## dann mit einem abgeleiteten Seed.
## [param board] Das Brett mit allen Steinen (ohne Arten).
## [param pairs] Die Paar-Liste aus TileSetFactory.create_pairs() (T11);
##        genau so viele Paare wie Steine geteilt durch zwei.
## [param rng] Seeded Zufallszahlen-Generator fuer die Zufallsauswahl.
## Rueckgabe: true wenn erfolgreich verteilt, sonst false (das Brett
##        bleibt unveraendert: keine Arten, nichts entfernt).
static func assign_kinds(board: Board, pairs: Array, rng: RandomNumberGenerator) -> bool:
	# Schritt 0: Vorpruefung. Pro Paar werden genau zwei Steine benoetigt.
	# Passt die Anzahl nicht, ist das ein Eingabefehler: sofort abbrechen,
	# ohne am Brett etwas zu veraendern.
	if pairs.size() * 2 != board.tiles.size():
		return false
	# Frische Loesung beginnen (alte Reste aus einem Vorversuch loeschen).
	last_solution = []

	# Schritte 1-4: Solange Steine auf dem Brett sind, ein Paar verteilen.
	while board.remaining_count() > 0:
		var freie_steine: Array[Tile] = board.get_free_tiles()
		# Ohne zwei freie Steine geht kein Schritt: Fehlschlag.
		# Alles wieder zuruecksetzen, damit das Brett unveraendert ist.
		if freie_steine.size() < 2:
			_alles_zuruecksetzen(board)
			return false
		# Zwei VERSCHIEDENE freie Steine ziehen: erst der erste Index aus
		# 0..(anzahl-1), dann der zweite aus den uebrigen Indizes. Der
		# zweite Zug waehlt 0..(anzahl-2); liegt er ab dem ersten Index,
		# wird er um eine Position nach oben geschoben - so wird der erste
		# Index nie zweimal gezogen.
		var index_a: int = rng.randi_range(0, freie_steine.size() - 1)
		var stein_a: Tile = freie_steine[index_a]
		var index_b: int = rng.randi_range(0, freie_steine.size() - 2)
		if index_b >= index_a:
			index_b += 1
		var stein_b: Tile = freie_steine[index_b]
		# Das naechste Paar vom Stapel ziehen (die Paare wurden in
		# TileSetFactory bereits gemischt).
		var paar: Array = pairs[last_solution.size()]
		stein_a.kind = paar[0]
		stein_b.kind = paar[1]
		# Voruebergehend als entfernt markieren: Damit die "frei"-Regel
		# beim naechsten Durchlauf so tut, als waeren diese Steine beim
		# Abraeumen schon weg.
		stein_a.removed = true
		stein_b.removed = true
		last_solution.append([stein_a, stein_b])

	# Schritt 5: Erfolg! Die voruebergehend entfernten Steine wieder
	# zuruecksetzen - das Spiel soll ja bei einem vollen Brett starten.
	for tile in board.tiles:
		tile.removed = false
	return true


## Erzeugt aus einem Layout ein garantiert loesbares Spielbrett.
## Das Rueckwaerts-Verfahren in assign_kinds() scheitert nur bei
## unguenstigen Geometrien (z. B. vielen 2er-Stapeln). Deshalb: Bei
## einem Fehlschlag mit einem ABGELEITETEM Seed neu versuchen, hoechstens
## GameConfig.GENERATOR_MAX_ATTEMPTS oft. Der abgeleitete Seed ist der
## Original-Seed plus der Versuchs-Nummer: Bei gleichem seed_value
## entsteht so IMMER dasselbe Brett (Test: test_board_generator.gd).
## [param layout] Das geladene Layout mit allen Steinpositionen (T12/T13).
## [param seed_value] Fester Startwert fuer die Wiederholbarkeit.
## Rueckgabe: Das fertige Brett, oder null wenn alle Versuche scheiterten.
static func generate(layout: LayoutData, seed_value: int) -> Board:
	for versuch in range(GameConfig.GENERATOR_MAX_ATTEMPTS):
		# Eigenen, seeded Generator anlegen - nie den globalen Zufall.
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value + versuch
		# Die 72 Paare holen (T11) und auf ein frisches Brett verteilen.
		var paare: Array = TileSetFactory.create_pairs(rng)
		var board := Board.new()
		board.setup(layout.positions)
		if assign_kinds(board, paare, rng):
			return board
		# Sonst: naechster Versuch mit abgeleitetem Seed.
	# Nach allen Versuchen: ehrlich scheitern statt ein kaputtes Brett
	# zurueckgeben.
	return null


## Setzt ein Brett nach einem Fehlschlag wieder in den Ausgangszustand:
## alle Steine sind nicht mehr entfernt. Arten werden nicht geleert:
## Beim Abbruch im ersten Schritt wurden nie welche verteilt, und in
## spaeteren Schritten verwirft generate() das halbe Brett einfach.
static func _alles_zuruecksetzen(board: Board) -> void:
	for tile in board.tiles:
		tile.removed = false