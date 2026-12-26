## resolution_tester.gd
##
## Zweck: Entwicklungshilfe. Mit den Tasten F1 bis F7 wird die
##        Fenstergröße auf sieben gängige Auflösungen umgestellt, um den
##        GameFrame (zentriertes 16:9-Rechteck) bei verschiedenen
##        Seitenverhältnissen zu testen. Funktioniert nur in der
##        Debug-Version des Spiels, damit Spieler damit nichts kaputt
##        machen können.
## Zusammenspiel: Liegt als Kind in der Testszene scenes/debug/
##        scale_test.tscn und seit T28 auch an der Spiel-Szene
##        scenes/game.tscn. Ändert die Größe über get_window().size der
##        Haupt-Fenster-Root.
## Wo ändere ich was?:
##   - Auflösungen oder Tasten: das Array TEST_GROESSEN unten.
## Lernhinweise:
##   - OS.is_debug_build() ist true, wenn das Spiel aus dem Editor oder
##     als Debug-Export läuft (nicht im echten Release-Spiel).
##   - _unhandled_input(event) bekommt alle Eingaben, die kein anderes
##     Control schon abgefangen hat.
class_name ResolutionTester
extends Node

## Die sieben Test-Auflösungen, je eine pro Taste F1 bis F7 (Reihenfolge
## wie in der Spezifikation, Aufgabe T08): 16:9 klein, 16:9 Referenz,
## 16:10, 21:9, 21:9 groß (3440x1440), 4K und 32:9.
const TEST_GROESSEN: Array[Vector2i] = [
	Vector2i(1280, 720),    # F1: 16:9 klein
	Vector2i(1920, 1080),   # F2: 16:9 (Referenzgröße des Spiels)
	Vector2i(1920, 1200),   # F3: 16:10 (etwas höher)
	Vector2i(2560, 1080),   # F4: 21:9
	Vector2i(3440, 1440),   # F5: 21:9 groß
	Vector2i(3840, 2160),   # F6: 4K (16:9)
	Vector2i(3840, 1080),   # F7: 32:9 (sehr Breitbild)
]


## Reagiert auf Tastendruck: F1 bis F7 setzen die Fenstergröße.
## [param event] Das Eingabe-Ereignis von Godot.
func _unhandled_input(event: InputEvent) -> void:
	# Nur in der Debug-Version erlaubt (siehe Kopfkommentar).
	if not OS.is_debug_build():
		return

	# Nur auf echtes Drücken reagieren, nicht auf Loslassen.
	if not (event is InputEventKey) or not event.pressed:
		return

	var taste: Key = (event as InputEventKey).keycode

	# Welche F-Taste war es? F1 ist Key::KEY_F1; die Reihenfolge der
	# Test-Größen entspricht F1, F2, ... F7 (Index 0 bis 6).
	if taste >= KEY_F1 and taste <= KEY_F7:
		var index: int = taste - KEY_F1
		var groesse: Vector2i = TEST_GROESSEN[index]
		# Die Fenstergröße umstellen. get_window() ist das echte
		# Fenster; .size ist die Größe in Pixeln (ganze Zahlen).
		get_window().size = groesse