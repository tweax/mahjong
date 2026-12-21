## tile.gd
##
## Zweck: Die Datenklasse für EINEN Spielstein. Ein Stein hat eine Art
##        (welches Bild, z. B. "bamboo_3"), eine Position auf dem Brett
##        (x, y, z) und die Information, ob er schon abgeräumt ist.
## Zusammenspiel: Wird spaeter vom Brett (Board, T14), von der Session
##        (T19) und von der Darstellung (T21) benutzt. Enthält keine
##        Nodes und keine Grafik, nur Daten.
## Wo ändere ich was?:
##   - Neue Felder am Stein (z. B. eine Markierung): hier ergänzen und
##     die Tests in tests/test_tile_kinds.gd anpassen.
## Lernhinweise:
##   - "_init" ist der Konstruktor: Er läuft automatisch, wenn man
##     Tile.new(...) aufruft, und legt die Startwerte fest.
##   - Ein Vector3i ist ein Punkt aus drei ganzen Zahlen. Er wird hier
##     als kompakter Schlüssel für das Brett-Dictionary genutzt.
class_name Tile
extends RefCounted

# Die Art des Steins als StringName, z. B. &"bamboo_3".
# Leerer StringName (&"") bedeutet: Art noch nicht gesetzt.
var kind: StringName = &""

# Die Position auf dem Halbfeld-Raster (siehe docs/spec/04_datenmodelle.md):
# x nach rechts, y nach unten, z = Ebene (0 liegt auf dem Tisch).
var x: int = 0
var y: int = 0
var z: int = 0

# true, wenn der Stein schon abgeräumt (vom Brett entfernt) wurde.
var removed: bool = false


## Erzeugt einen neuen Stein. Alle Parameter haben Startwerte, damit man
## auch Tile.new() ohne Argumente aufrufen kann (z. B. zum Vorbereiten
## von Positionen, deren Art erst später verteilt wird).
## [param initial_kind] Die Art des Steins (Standard: keine Art).
## [param initial_x] Die Spalte auf dem Raster.
## [param initial_y] Die Zeile auf dem Raster.
## [param initial_z] Die Ebene (Stapelhöhe).
func _init(
	initial_kind: StringName = &"",
	initial_x: int = 0,
	initial_y: int = 0,
	initial_z: int = 0,
) -> void:
	kind = initial_kind
	x = initial_x
	y = initial_y
	z = initial_z


## Liefert die Position des Steins als Vector3i-Schlüssel.
## Warum: Das Brett speichert seine Steine in einem Dictionary mit
## Position als Schlüssel (siehe 04_datenmodelle.md). Ein Vector3i ist
## dafür ideal, weil ganze Zahlen exakt verglichen werden können.
## Beispiel: Stein bei (4, 2, Ebene 1) ergibt den Schlüssel Vector3i(4, 2, 1).
## Rückgabe: Der Positionsschlüssel des Steins.
func position_key() -> Vector3i:
	return Vector3i(x, y, z)