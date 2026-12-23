## test_board_geometry.gd
##
## Zweck: Prüft die Umrechnung von der Rasterposition eines Steins in
##        seine Bildschirmsposition (BoardGeometry.tile_position, Aufgabe T21).
## Zusammenspiel: Testet scripts/view/board_geometry.gd. Der Test-Runner
##        tests/run_tests.gd findet diese Datei automatisch.
## Wo ändere ich was?:
##   - Die Rechenregel: erst DENEN hier im Test anpassen, dann den Code in
##     scripts/view/board_geometry.gd.
##   - Steingröße, Raster oder Stapel-Versatz:
##     scripts/config/game_config.gd.
extends TestBase


## Stein auf Ebene 0: Ohne Ebenen-Versatz ist die Position einfach
## Rasterposition mal Zellgröße.
## Beispiel: (4, 2) -> x = 4 * 64 = 256 px, y = 2 * 88 = 176 px.
func test_position_auf_ebene_0() -> void:
	var stein: Tile = Tile.new(&"bamboo_3", 4, 2, 0)
	assert_eq(BoardGeometry.tile_position(stein), Vector2(256, 176), "Ebene 0: Raster (4, 2) muss die Pixelposition (256, 176) ergeben")


## Stein mit Stapel-Ebene: Jeder Ebenen-Schritt verschiebt den Stein um
## LAYER_OFFSET (hier (-8, -8)), damit man Stapel optisch unterscheiden kann.
## Beispiel: (1, 1, Ebene 2) -> x = 1 * 64 + 2 * (-8) = 48,
##                                 y = 1 * 88 + 2 * (-8) = 72.
func test_position_mit_ebene() -> void:
	var stein: Tile = Tile.new(&"circle_5", 1, 1, 2)
	assert_eq(BoardGeometry.tile_position(stein), Vector2(48, 72), "Ebene 2: Der Versatz von 2 * (-8, -8) muss addiert werden")


## Der Stein in der linken oberen Ecke (0, 0, Ebene 0) liegt bei Pixel (0, 0).
## Warum diese Prüfung: Sie stellen sicher, dass keine unerwarteten Versätze
## oder Rundungsfehler die Basisposition verfälschen.
func test_position_in_der_ecke() -> void:
	var stein: Tile = Tile.new(&"", 0, 0, 0)
	assert_eq(BoardGeometry.tile_position(stein), Vector2(0, 0), "Die Ecke (0, 0, Ebene 0) muss die Pixelposition (0, 0) ergeben")