## board_geometry.gd
##
## Zweck: Rechnet die Bildschirmsposition (Pixel, oben links) eines Steins
##        aus seiner Rasterposition (x, y, z) auf dem Brett.
##        Beispiel: Stein (4, 2, Ebene 0) liegt bei x = 4 * 64 = 256 px,
##        y = 2 * 88 = 176 px.
## Zusammenspiel: Wird von TileView (T21) und BoardView (T22) benutzt, um
##        die Stein-Views zu positionieren. Die Zahlenwerte (TILE_SIZE,
##        CELL_SIZE, LAYER_OFFSET) stehen in scripts/config/game_config.gd.
##        Die Rechenregel wird in tests/test_board_geometry.gd getestet.
##        Enthält keine Nodes, nur reine Berechnung.
## Wo ändere ich was?:
##   - Steingröße oder Rasterweite: GameConfig.TILE_SIZE und CELL_SIZE.
##   - Stapel-Look (Versatz pro Ebene): GameConfig.LAYER_OFFSET.
##   - Die Rechenregel selbst: nur die Funktion tile_position unten.
##     Achtung: zuerst den Test in tests/test_board_geometry.gd ändern!
## Lernhinweise:
##   - `static func` ist eine Funktion ohne Objekt: Man ruft sie als
##     BoardGeometry.tile_position(...) auf, ohne dass vorher ein
##     BoardGeometry erzeugt werden muss. Dadurch ist sie leicht testbar.
class_name BoardGeometry
extends RefCounted


## Liefert die Pixelposition (oben links) eines Steins auf dem Brett.
## Regel: Jede Rasterzelle ist eine halbe Steingröße groß
##        (GameConfig.CELL_SIZE = 64x88 px), weil ein Stein 2x2 Zellen
##        belegt. Jeder Schritt einer Stapel-Ebene verschiebt den Stein
##        zusätzlich um GameConfig.LAYER_OFFSET (negativ: ein bisschen
##        nach oben und links, damit man Stapel optisch unterscheiden kann).
## Beispiel: Stein (4, 2, Ebene 0):
##           x = 4 * 64 = 256 px, y = 2 * 88 = 176 px.
## [param tile] Der Stein, dessen Position gesucht wird.
## Rückgabe: Die Position oben links des Steins in Brett-Pixeln.
static func tile_position(tile: Tile) -> Vector2:
	# Schritt 1: Die Rasterposition (ganze Zahlen) in Pixel umrechnen.
	var pixel_x: float = float(tile.x) * GameConfig.CELL_SIZE.x
	var pixel_y: float = float(tile.y) * GameConfig.CELL_SIZE.y

	# Schritt 2: Den Versatz der Stapel-Ebene dazuaddieren.
	# Beispiel: Ebene 2 bedeutet 2 * (-8, -8) = (-16, -16) px Versatz.
	var layer_offset: Vector2 = GameConfig.LAYER_OFFSET * float(tile.z)

	return Vector2(pixel_x + layer_offset.x, pixel_y + layer_offset.y)