## scene_router.gd
##
## Zweck: Wechselt zwischen den Szenen des Spiels: Hauptmenü, Spiel und
##        Einstellungen. Der Rest des Spiels ruft nur auf, zum Beispiel
##        "SceneRouter.go_to_game()", und kennt die Szenenpfade nicht selbst.
## Zusammenspiel: Ist ein Autoload ("SceneRouter", eingetragen in project.godot).
##        Nutzt die Godot-Funktion get_tree().change_scene_to_file() und das
##        Log-Skript GameLog. Die Szenen selbst liegen im Ordner scenes/.
## Wo ändere ich was?:
##   - Szenenpfad einer Szene ändern: die passende Konstante SCENE_PATH_...
##     hier oben (und die Datei in scenes/ entsprechend umbenennen).
##   - Eine neue Szene ergänzen: hier eine neue Konstante und eine neue
##     go_to_...-Funktion nach dem Muster der vorhandenen anlegen.
##   - Den Hintergrund: scripts/ui/background_view.gd.
## Lernhinweise:
##   - change_scene_to_file() ersetzt die aktuell laufende Szene durch die
##     Szene aus der angegebenen Datei. Der alte Szeneninhalt ist danach weg.
##   - Ein Autoload ist aus allen Szenen heraus unter seinem Namen erreichbar,
##     hier also immer als "SceneRouter" verfügbar.
##   - CanvasLayer ist eine Zeichenebene. Kleineren Ebenen-Nummern liegen
##     weiter hinten. Der Hintergrund liegt hier auf Ebene -1, damit er
##     hinter allen Szenen (Ebene 0 und höher) bleibt und jeden
##     Szenenwechsel überlebt.
extends Node

## Die Pfade zu den drei Szenen des Spiels. Aktuell sind es alles
## Platzhalterszenen (siehe Aufgabe T07). Spätere Aufgaben ersetzen den
## Inhalt der Szenen, die Pfade bleiben aber gleich.
const SCENE_PATH_MAIN_MENU: String = "res://scenes/main_menu.tscn"
const SCENE_PATH_GAME: String = "res://scenes/game.tscn"
const SCENE_PATH_SETTINGS: String = "res://scenes/settings_menu.tscn"

## Die Ebenen-Nummer für den Hintergrund. Muss kleiner sein als die
## Ebenen der Szenen, damit der Hintergrund immer hinten liegt.
const HINTERGRUND_EBENE: int = -1

## Der Hintergrund-Knoten. Als Variable gespeichert, damit andere Skripte
## ihn später finden oder austauschen können (z. B. für Aufgaben ab T10).
var hintergrund: BackgroundView


## Wird einmal beim Spielstart aufgerufen, weil SceneRouter ein Autoload
## ist. Hier entsteht der Hintergrund, der dann für alle Szenen stehen
## bleibt.
func _ready() -> void:
	# Schritt 1: Eine eigene CanvasLayer für den Hintergrund anlegen.
	# Eigenen Layer, damit der Hintergrund unabhängig von den Szenen
	# gezeichnet wird und ein Szenenwechsel ihn nicht entfernt.
	var hintergrund_ebene: CanvasLayer = CanvasLayer.new()
	hintergrund_ebene.name = "HintergrundEbene"
	hintergrund_ebene.layer = HINTERGRUND_EBENE
	add_child(hintergrund_ebene)

	# Schritt 2: Den Hintergrund auf diese Ebene setzen. BackgroundView
	# füllt sich über Vollbild-Anker selbst über das ganze Fenster.
	hintergrund = BackgroundView.new()
	hintergrund.name = "Hintergrund"
	hintergrund_ebene.add_child(hintergrund)


## Wechselt zum Hauptmenü. Zum Beispiel vom Spiel oder aus den Einstellungen.
func go_to_main_menu() -> void:
	# call_deferred: Der Wechsel wird erst am Ende des aktuellen Bildes
	# ausgeführt. Das ist wichtig, weil ein Szenenwechsel mitten im Aufbau
	# einer Szene (zum Beispiel direkt in _ready) von Godot mit einem
	# Fehler abgelehnt wird. So ist der Wechsel immer sicher.
	_change_to_scene.call_deferred(SCENE_PATH_MAIN_MENU)


## Wechselt zum Spiel. Zum Beispiel vom Hauptmenü über "Spiel starten".
func go_to_game() -> void:
	_change_to_scene.call_deferred(SCENE_PATH_GAME)


## Wechselt zu den Einstellungen. Zum Beispiel vom Hauptmenü.
func go_to_settings() -> void:
	_change_to_scene.call_deferred(SCENE_PATH_SETTINGS)


## Führt den eigentlichen Szenenwechsel aus und prüft das Ergebnis.
## Alle go_to_...-Funktionen oben nutzen diese Funktion, damit die
## Fehlermeldung nur an einer Stelle steht.
## [param scene_path] Der Dateipfad der Szene, zu der gewechselt werden soll.
func _change_to_scene(scene_path: String) -> void:
	# Schritt 1: Godot lädt die Datei und macht sie zur aktuellen Szene.
	# Das Ergebnis ist ein Fehlercode: OK (0) bedeutet Erfolg.
	var error_code: Error = get_tree().change_scene_to_file(scene_path)

	# Schritt 2: Das Ergebnis melden, damit Fehler in der Konsole sichtbar
	# bleiben und nicht still verschwinden.
	if error_code != OK:
		GameLog.error("Szenenwechsel fehlgeschlagen: " + scene_path)
		return
	GameLog.info("Szenenwechsel: " + scene_path)