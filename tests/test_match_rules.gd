## test_match_rules.gd
##
## Zweck: Tests für die Paarungsregel (Aufgabe T10). Geprüft wird die
##        Klasse MatchRules: Wann bilden zwei Steine ein Paar? Die Regel
##        lautet: Zwei Steine passen zusammen, wenn ihre Match-Gruppen
##        gleich sind (Blumen passen gegen jede Blume, Jahreszeiten gegen
##        jede Jahreszeit, alles andere nur gegen die eigene Art).
## Zusammenspiel: Der Test-Runner (tests/run_tests.gd) findet diese Datei
##        über den Namen "test_*.gd" und ruft alle test_-Methoden auf.
##        Getestet wird scripts/logic/match_rules.gd, das auf
##        scripts/logic/tile_kinds.gd (Match-Gruppen) und
##        scripts/logic/tile.gd (die Steine) aufbaut.
## Wo ändere ich was?:
##   - Die Paarungs-Regel ändern: zuerst hier in der Tabelle
##     test_tabelle_paarungsregel die Zeilen anpassen, dann den Code in
##     scripts/logic/match_rules.gd.
##   - Neue Steinarten mit Sonderregeln: neue Zeilen in der Tabelle
##     ergänzen (Art, Art, erwartet).
## Lernhinweise:
##   - Eine Tabelle aus Tabellen: Diese Datei legt eine Liste an, in der
##     jede Zeile aus [Art, Art, erwartet] besteht. So prüft man viele
##     Fälle mit nur einer Schleife, statt oft denselben Code zu
##     wiederholen.
##   - assert_true prüft eine Bedingung (wahr/falsch), assert_eq zwei
##     Werte auf Gleichheit. Beide schreiben ihre Meldung in die Liste
##     "failures", statt sofort abzubrechen - so kann ein Test mehrere
##     Fehler auf einmal zeigen.
extends TestBase

## Erzeugt einen einfachen Stein nur mit einer Art (Position egal).
## Warum: Die Paarungsregel schaut nur auf die Art, nicht auf die
##        Position. Ein Helfer hält die Tests kurz und lesbar.
## [param kind] Die Art des Steins, z. B. &"bamboo_3".
## Rückgabe: Der fertige Stein.
func _make_tile(kind: StringName) -> Tile:
	return Tile.new(kind, 0, 0, 0)

## Prüft die Paarungs-Regel als Tabelle. Jede Zeile ist ein Fall:
##   [Steinart A, Steinart B, erwartetes Ergebnis].
## Die Fälle kommen direkt aus den Akzeptanzkriterien von T10 und aus
## den Mahjong-Regeln (siehe docs/spec/04_datenmodelle.md).
func test_tabelle_paarungsregel() -> void:
	var tabelle: Array[Array] = [
		# Gleiche Art: das ist das einfachste Paar.
		[&"bamboo_3", &"bamboo_3", true],
		[&"character_1", &"character_1", true],
		[&"wind_east", &"wind_east", true],
		[&"dragon_white", &"dragon_white", true],
		# Gleiche Gruppe, andere Zahl: passt NICHT.
		[&"character_3", &"character_4", false],
		[&"bamboo_1", &"bamboo_9", false],
		# Zwei verschiedene Drachen oder Winde: passt NICHT.
		[&"dragon_red", &"dragon_green", false],
		[&"wind_north", &"wind_south", false],
		# Blumen passen gegen JEDE andere Blume (Sonderregel).
		[&"flower_1", &"flower_4", true],
		[&"flower_2", &"flower_3", true],
		# Jahreszeiten passen gegen JEDE andere Jahreszeit.
		[&"season_1", &"season_3", true],
		# Blume und Jahreszeit sind UNTERSCHIEDLICHE Gruppen: nie ein Paar.
		[&"season_2", &"flower_2", false],
		# Normale Art gegen Blume oder Jahreszeit: nie ein Paar.
		[&"bamboo_3", &"flower_1", false],
		[&"circle_5", &"season_4", false],
	]
	for fall: Array in tabelle:
		var art_a: StringName = fall[0]
		var art_b: StringName = fall[1]
		var erwartet: bool = fall[2]
		var stein_a: Tile = _make_tile(art_a)
		var stein_b: Tile = _make_tile(art_b)
		var ergebnis: bool = MatchRules.tiles_match(stein_a, stein_b)
		# Ein Paar muss in BEIDE Richtungen passen (die Regel ist
		# richtungsunabhängig: A gegen B ist wie B gegen A).
		var ergebnis_andersherum: bool = MatchRules.tiles_match(stein_b, stein_a)
		assert_eq(ergebnis, erwartet,
			"Paarungsregel fuer " + str(art_a) + " und " + str(art_b))
		assert_eq(ergebnis_andersherum, erwartet,
			"Paarungsregel muss richtungsunabhaengig sein: " + str(art_a) + " / " + str(art_b))

## Prüft: Ein und derselbe Stein bildet niemals ein Paar mit sich selbst.
## Warum: Im Spiel darf man einen Stein nicht zweimal "anklicken" und
##        dann ein Paar bestätigen. Zwei VERSCHIEDENE Steine derselben
##        Art sind dagegen ein gültiges Paar (das prüft die Tabelle oben).
func test_derselbe_stein_mit_sich_selbst() -> void:
	var stein: Tile = Tile.new(&"bamboo_3", 2, 4, 0)
	assert_true(not MatchRules.tiles_match(stein, stein),
		"Ein Stein kann kein Paar mit sich selbst bilden")
	# Zwei verschiedene Steine mit derselben Art sind dagegen ein Paar.
	var anderer_stein: Tile = Tile.new(&"bamboo_3", 8, 1, 2)
	assert_true(MatchRules.tiles_match(stein, anderer_stein),
		"Zwei verschiedene bamboo_3-Steine muessen ein Paar sein")

## Prüft: Die Position ist der Paarungs-Regel egal. Zwei gleiche Steine
## an totally verschiedenen Stellen des Bretts passen trotzdem zusammen.
func test_position_spielt_keine_rolle() -> void:
	var stein_links: Tile = Tile.new(&"circle_7", 0, 0, 0)
	var stein_rechts: Tile = Tile.new(&"circle_7", 28, 14, 3)
	assert_true(MatchRules.tiles_match(stein_links, stein_rechts),
		"Gleiche Art passt ueberall auf dem Brett zusammen")

## Prüft: Steine OHNE Art bilden kein Paar. Ein Stein ohne Art ist ein
## Fehlerzustand (die Art wird erst spaeter verteilt). Zwei solche Steine
## duerfen nicht versehentlich als Paar durchgehen.
func test_steine_ohne_art_sind_kein_paar() -> void:
	var stein_ohne_art_eins: Tile = Tile.new()
	var stein_ohne_art_zwei: Tile = Tile.new()
	assert_true(not MatchRules.tiles_match(stein_ohne_art_eins, stein_ohne_art_zwei),
		"Zwei Steine ohne Art sind kein Paar")
	# Ein Stein mit Art gegen einen Stein ohne Art: ebenfalls kein Paar.
	var stein_mit_art: Tile = Tile.new(&"flower_1", 0, 0, 0)
	assert_true(not MatchRules.tiles_match(stein_mit_art, stein_ohne_art_eins),
		"Eine Blume gegen einen Stein ohne Art ist kein Paar")