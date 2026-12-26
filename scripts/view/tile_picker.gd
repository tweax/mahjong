## tile_picker.gd
##
## Zweck: Findet den Spielstein unter einem Punkt in Brettkoordinaten
##        (TilePicker.pick, Aufgabe T24). Reine Rechnung ohne Nodes und
##        ohne Eingabe: Die Umrechnung der Mausposition (Skala/Versatz) in
##        Brettkoordinaten ist Aufgabe K20 - hier kommt der Punkt bereits
##        in Brett-Pixeln an.
## Zusammenspiel: Nutzt Board.tiles (die Steine des Bretts); die
##        Treffer-Rechtecke kommen aus BoardGeometry.tile_position() mit
##        Größe GameConfig.TILE_SIZE. Die Rechenregel wird in
##        tests/test_tile_picker.gd getestet (Zahlenbeispiel im Spec).
## Wo ändere ich was?:
##   - Die Treffer-Regel selbst: nur die Funktion pick unten.
##     Achtung: zuerst den Test in tests/test_tile_picker.gd ändern!
##   - Steingröße der Treffer-Rechtecke: GameConfig.TILE_SIZE in
##     scripts/config/game_config.gd.
## Lernhinweise:
##   - `static func` ist eine Funktion ohne Objekt: Man ruft sie als
##     TilePicker.pick(...) auf (gleiches Muster wie BoardGeometry).
##   - Rect2.has_point(): Die linke/obere Kante gehört zum Rechteck, die
##     rechte/untere Kante nicht (Godot-Konvention). Genau das macht die
##     Trefferfläche eindeutig: Aneinandergrenzende Rechtecke überlappen
##     sich nicht doppelt.
class_name TilePicker
extends RefCounted


## Sucht den Stein unter einem Punkt in Brettkoordinaten.
## Regel: Ein Stein ist getroffen, wenn der Punkt in sein Treffer-Rechteck
##        fällt (oben links aus BoardGeometry.tile_position(), Größe
##        GameConfig.TILE_SIZE). Entfernte Steine zählen nie mit.
##        Überlappen sich mehrere Treffer-Rechtecke (Stapel), gewinnt der
##        Stein mit der höheren Ebene z - das ist der optisch vorderste
##        Stein. Bei gleicher Ebene bleibt der zuerst gefundene Stein.
## [param board] Das Brett, auf dem gesucht wird.
## [param board_point] Der Punkt in Brettkoordinaten (Brett-Pixel).
## Rückgabe: Der getroffene Stein, oder null wenn kein Stein getroffen wurde.
static func pick(board: Board, board_point: Vector2) -> Tile:
	# Der beste Treffer bisher; null heißt "noch ist nichts getroffen".
	var treffer: Tile = null

	# Alle Steine des Bretts durchgehen und den höchsten Treffer merken.
	# (Entfernte Steine werden übersprungen - das Ergebnis ist dasselbe,
	# als würde man nur von der höchsten Ebene abwärts prüfen.)
	for stein: Tile in board.tiles:
		# Entfernte Steine sind weg und können nie getroffen werden.
		if stein.removed:
			continue

		# Das Treffer-Rechteck des Steins: Position oben links plus
		# Steingröße (128x176 px aus GameConfig).
		var rechteck := Rect2(BoardGeometry.tile_position(stein), GameConfig.TILE_SIZE)

		# Hat das Rechteck den Punkt? Linke/obere Kante zählt, rechte/
		# untere Kante nicht (Godot-Konvention von has_point).
		if not rechteck.has_point(board_point):
			continue

		# Höherer Stein gewinnt; bei Gleichstand bleibt der erste.
		if treffer == null or stein.z > treffer.z:
			treffer = stein

	return treffer