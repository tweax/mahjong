## test_tile_kinds.gd
##
## Zweck: Tests für die Steinarten (Aufgabe T09). Geprüft wird die Klasse
##        TileKinds (Liste aller 42 Steinarten, Exemplar-Zahl je Art,
##        Match-Gruppe, Gültigkeits-Prüfung) und die Datenklasse Tile
##        (Felder und position_key).
## Zusammenspiel: Der Test-Runner (tests/run_tests.gd) findet diese Datei
##        über den Namen "test_*.gd" und ruft alle test_-Methoden auf.
##        Getestet werden scripts/logic/tile_kinds.gd und
##        scripts/logic/tile.gd.
## Wo ändere ich was?:
##   - Neue Steinart ergänzen: zuerst hier einen Test ergänzen (die Art
##     muss dann auch in scripts/logic/tile_kinds.gd eingetragen werden).
##   - Erwartete Exemplar-Zahl ändern: ebenfalls hier und in
##     scripts/config/game_config.gd (COPIES_OF_NORMAL_KIND /
##     COPIES_OF_SINGLE_KIND).
## Lernhinweise:
##   - Ein StringName ist ein schneller, einzigartiger Text. Mit &"text"
##     schreibt man ihn direkt. Zwei StringNames mit gleichem Inhalt sind
##     gleich, auch wenn man sie getrennt erzeugt hat.
##   - Ein Vector3i ist ein Punkt aus drei ganzen Zahlen (x, y, z). Er
##     dient hier als einfacher Schlüssel für eine Steinposition.
extends TestBase

## Prüft die Grundregel: Es gibt genau 42 Steinarten und keine doppelt.
## 34 normale Arten (Zeichen, Bambus, Kreise, Winde, Drachen: 9+9+9+4+3)
## plus 4 Blumen plus 4 Jahreszeiten = 42.
func test_genau_42_eindeutige_arten() -> void:
	var alle_arten: Array[StringName] = TileKinds.all_kinds()
	assert_eq(alle_arten.size(), 42, "Es muessen genau 42 Steinarten sein")
	# Schritt 1: Alle Arten in eine Dictionary stecken. Dictionary-Schluessel
	# sind einzigartig: kommt eine Art doppelt vor, wird die Liste kleiner.
	var nur_einmal_da: Dictionary = {}
	for art: StringName in alle_arten:
		nur_einmal_da[art] = true
	assert_eq(nur_einmal_da.size(), 42, "Es darf keine doppelte Steinart geben")

## Prüft, dass alle Arten aus der Spezifikation (04_datenmodelle.md)
## tatsächlich in der Liste vorkommen.
func test_alle_erwarteten_arten_darin() -> void:
	var alle_arten: Array[StringName] = TileKinds.all_kinds()
	var erwartete_arten: Array[StringName] = [
		&"character_1", &"character_9",
		&"bamboo_1", &"bamboo_9",
		&"circle_1", &"circle_9",
		&"wind_east", &"wind_south", &"wind_west", &"wind_north",
		&"dragon_red", &"dragon_green", &"dragon_white",
		&"flower_1", &"flower_4",
		&"season_1", &"season_4",
	]
	for art: StringName in erwartete_arten:
		assert_true(alle_arten.has(art), "Die Art " + str(art) + " fehlt in der Liste")

## Prüft die Exemplar-Zahl je Art: normale Arten gibt es 4-mal, Blumen und
## Jahreszeiten je 1-mal. Zusammen ergeben sie 144 Steine (34x4 + 4 + 4),
## also genau ein komplettes Mahjong-Set.
func test_exemplare_pro_art() -> void:
	assert_eq(TileKinds.copies_of(&"bamboo_3"), 4, "Jede Bambus-Art gibt es 4-mal")
	assert_eq(TileKinds.copies_of(&"character_1"), 4, "Jede Zeichen-Art gibt es 4-mal")
	assert_eq(TileKinds.copies_of(&"wind_east"), 4, "Jeder Wind gibt es 4-mal")
	assert_eq(TileKinds.copies_of(&"dragon_red"), 4, "Jeder Drache gibt es 4-mal")
	assert_eq(TileKinds.copies_of(&"flower_1"), 1, "Jede Blume gibt es nur 1-mal")
	assert_eq(TileKinds.copies_of(&"season_4"), 1, "Jede Jahreszeit gibt es nur 1-mal")
	# Schritt 2: Summe ueber alle Arten muss 144 sein.
	var alle_arten: Array[StringName] = TileKinds.all_kinds()
	var gesamt: int = 0
	for art: StringName in alle_arten:
		gesamt += TileKinds.copies_of(art)
	assert_eq(gesamt, 144, "Ein komplettes Set hat genau 144 Steine")

## Prüft die Match-Gruppe der Blumen: alle flower_* gehören zur Gruppe
## "flower" und duerfen damit gegen beliebige andere Blumen gematcht werden.
func test_matchgruppe_blumen() -> void:
	assert_eq(TileKinds.match_group(&"flower_3"), &"flower", "flower_3 hoert zur Gruppe flower")
	assert_eq(TileKinds.match_group(&"flower_1"), &"flower", "flower_1 hoert zur Gruppe flower")
	assert_eq(TileKinds.match_group(&"flower_4"), &"flower", "flower_4 hoert zur Gruppe flower")

## Prüft die Match-Gruppe der Jahreszeiten analog zu den Blumen.
func test_matchgruppe_jahreszeiten() -> void:
	assert_eq(TileKinds.match_group(&"season_2"), &"season", "season_2 hoert zur Gruppe season")
	assert_eq(TileKinds.match_group(&"season_1"), &"season", "season_1 hoert zur Gruppe season")
	# Blumen und Jahreszeiten sind VERSCHIEDENE Gruppen: Ein Paar passt nie.
	assert_true(TileKinds.match_group(&"season_2") != TileKinds.match_group(&"flower_2"),
		"Jahreszeit und Blume duerfen kein Paar sein")
## Prüft, dass normale Arten ihre eigene Match-Gruppe behalten.
func test_matchgruppe_normale_arten() -> void:
	assert_eq(TileKinds.match_group(&"bamboo_3"), &"bamboo_3", "bamboo_3 bleibt bamboo_3")
	assert_eq(TileKinds.match_group(&"character_1"), &"character_1", "character_1 bleibt character_1")
	assert_eq(TileKinds.match_group(&"wind_east"), &"wind_east", "wind_east bleibt wind_east")
	assert_eq(TileKinds.match_group(&"dragon_red"), &"dragon_red", "dragon_red bleibt dragon_red")

## Prüft die Gültigkeits-Abfrage: alle 42 echten Arten sind gültig, alle
## erfundenen oder kaputten Namen sind es nicht. So fällt ein Tippfehler
## im Theme oder in einem Layout sofort auf.
func test_is_valid_kind() -> void:
	var alle_arten: Array[StringName] = TileKinds.all_kinds()
	for art: StringName in alle_arten:
		assert_true(TileKinds.is_valid_kind(art), "Gueltige Art " + str(art) + " muss akzeptiert werden")
	var ungueltige_arten: Array[StringName] = [
		&"",
		&"flower", &"season",
		&"flower_5", &"season_0",
		&"bamboo_10", &"character_0",
		&"Bamboo_3",
		&"wind_sued",
		&"bamboo_3 ",
	]
	for art: StringName in ungueltige_arten:
		assert_true(not TileKinds.is_valid_kind(art), "Ungueltige Art " + str(art) + " muss abgelehnt werden")

## Prüft die Datenklasse Tile: position_key liefert die Koordinaten als
## Vector3i, mit dem später das Brett-Dictionary arbeitet.
func test_tile_position_key() -> void:
	var stein: Tile = Tile.new(&"bamboo_3", 4, 2, 1)
	var positional_schluessel: Vector3i = stein.position_key()
	assert_eq(positional_schluessel, Vector3i(4, 2, 1), "position_key muss x, y, z zurueckgeben")

## Prüft die Startwerte eines neuen Steins: ohne Parameter ist der Stein
## noch ohne Art (leerer StringName) und nicht entfernt.
func test_tile_standardwerte() -> void:
	var stein: Tile = Tile.new()
	assert_eq(stein.kind, &"", "Ohne Parameter ist der Stein ohne Art")
	assert_eq(stein.x, 0, "x startet bei 0")
	assert_eq(stein.y, 0, "y startet bei 0")
	assert_eq(stein.z, 0, "z startet bei 0")
	assert_eq(stein.removed, false, "Ein frischer Stein ist nicht entfernt")

## Prüft, dass alle Werte beim Anlegen gespeichert werden.
func test_tile_werte_gesetzt() -> void:
	var stein: Tile = Tile.new(&"dragon_green", 10, 6, 3)
	assert_eq(stein.kind, &"dragon_green", "Die Art muss gespeichert werden")
	assert_eq(stein.x, 10, "x muss gespeichert werden")
	assert_eq(stein.y, 6, "y muss gespeichert werden")
	assert_eq(stein.z, 3, "z muss gespeichert werden")
	assert_eq(stein.removed, false, "Beim Anlegen ist der Stein nie entfernt")