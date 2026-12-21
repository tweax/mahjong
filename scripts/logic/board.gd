class_name Board
extends RefCounted
## Das Spielbrett: alle Steine eines laufenden Spiels an einem Ort.
##
## Die "frei"-Regel steht in docs/spec/04_datenmodelle.md
## (Abschnitt "Regel: frei"):
## - Bedeckt: Es gibt einen NICHT entfernten Stein auf Ebene z+1 an
##   (x + dx, y + dy) mit dx und dy aus {-1, 0, 1}.
##   (Steine sind doppelt so breit/hoch wie ein Rasterfeld, deshalb
##   reichen die Versaetze -1..1 fuer jede Ueberlappung.)
## - Links blockiert: Ein NICHT entfernter Stein auf gleicher Ebene z an
##   (x - 2, y + dy) mit dy aus {-1, 0, 1}.
## - Rechts blockiert: Analog zu links, nur mit x + 2.
## - Ein Stein ist FREI, wenn er nicht bedeckt ist und NICHTS auf beiden
##   Seiten blockiert (also links ODER rechts frei ist).
##
## Abgrenzung: Die Steine haben hier noch keine Art (kind == &""). Das
## Verteilen der Paare auf die Positionen ist Aufgabe T15
## (scripts/logic/board_generator.gd), das Abhaengen und
## Ruegaengig-Machen ist Aufgabe T16.

## x-Abstand eines direkten Seiten-Nachbarn, gemessen in Rasterfeldern.
## (Steine sind doppelt so breit wie ein Rasterfeld => 2 Felder Abstand.)
const SEITEN_ABSTAND := 2


## Alle Steine des Bretts, in der Reihenfolge ihrer Positionen.
var tiles: Array[Tile] = []

## Dictionary von position_key() -> Stein, damit get_tile_at() in O(1) findet.
var _tile_by_position: Dictionary[Vector3i, Tile] = {}


## Legt fuer jede Position einen neuen Stein an (ohne Art).
## Ein zweiter Aufruf leert das Brett zuerst.
func setup(positionen: Array[Vector3i]) -> void:
	tiles.clear()
	_tile_by_position.clear()
	for position in positionen:
		var tile := Tile.new(&"", position.x, position.y, position.z)
		tiles.append(tile)
		_tile_by_position[position] = tile


## Der Stein an der Position (x, y, z), oder null wenn dort keiner steht.
func get_tile_at(x: int, y: int, z: int) -> Tile:
	return _tile_by_position.get(Vector3i(x, y, z))


## Ist der Stein frei (also anklickbar)? Entfernte Steine sind es nie.
func is_tile_free(tile: Tile) -> bool:
	# Entfernte Steine kann man nicht anklicken.
	if tile.removed:
		return false
	# Ein Stein unter einem anderen Stein ist nie frei.
	if _ist_bedeckt(tile):
		return false
	# Blockiert ist ein Stein nur, wenn BEIDE Seiten besetzt sind.
	var links_blockiert: bool = _ist_seitlich_blockiert(tile, -SEITEN_ABSTAND)
	var rechts_blockiert: bool = _ist_seitlich_blockiert(tile, SEITEN_ABSTAND)
	return not (links_blockiert and rechts_blockiert)


## Alle Steine, die man gerade anklicken kann (nicht entfernt und frei).
func get_free_tiles() -> Array[Tile]:
	var ergebnis: Array[Tile] = []
	for tile in tiles:
		if is_tile_free(tile):
			ergebnis.append(tile)
	return ergebnis


## Wie viele Steine sind noch auf dem Brett (nicht entfernt)?
func remaining_count() -> int:
	var anzahl: int = 0
	for tile in tiles:
		if not tile.removed:
			anzahl += 1
	return anzahl


## Liegt auf dem Stein ein nicht entfernter Stein der naechsten Ebene
## darueber (Versatz -1..1 in x und y, Ebene z+1)?
func _ist_bedeckt(tile: Tile) -> bool:
	for offset_x in range(-1, 2):
		for offset_y in range(-1, 2):
			var drueber: Tile = get_tile_at(tile.x + offset_x, tile.y + offset_y, tile.z + 1)
			if drueber != null and not drueber.removed:
				return true
	return false


## Steht auf gleicher Ebene links (x_offset = -2) oder rechts (+2) ein
## nicht entfernter Stein daneben (y-Versatz -1..1)?
func _ist_seitlich_blockiert(tile: Tile, x_offset: int) -> bool:
	for offset_y in range(-1, 2):
		var nachbar: Tile = get_tile_at(tile.x + x_offset, tile.y + offset_y, tile.z)
		if nachbar != null and not nachbar.removed:
			return true
	return false