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
## Lernhinweise:
##   - change_scene_to_file() ersetzt die aktuell laufende Szene durch die
##     Szene aus der angegebenen Datei. Der alte Szeneninhalt ist danach weg.
##   - Ein Autoload ist aus allen Szenen heraus unter seinem Namen erreichbar,
##     hier also immer als "SceneRouter" verfügbar.
extends Node

## Die Pfade zu den drei Szenen des Spiels. Aktuell sind es alles
## Platzhalterszenen (siehe Aufgabe T07). Spätere Aufgaben ersetzen den
## Inhalt der Szenen, die Pfade bleiben aber gleich.
const SCENE_PATH_MAIN_MENU: String = "res://scenes/main_menu.tscn"
const SCENE_PATH_GAME: String = "res://scenes/game.tscn"
const SCENE_PATH_SETTINGS: String = "res://scenes/settings_menu.tscn"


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