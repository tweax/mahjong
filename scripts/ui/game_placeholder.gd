## game_placeholder.gd
##
## Zweck: Skript der Platzhalter-Spiel-Szene. Das echte Spiel entsteht erst
##        in späteren Aufgaben (Phase 2 und 3). Bis dahin zeigt die Szene nur
##        einen Hinweis und einen Button zurück zum Hauptmenü.
## Zusammenspiel: Liegt an der Wurzel der Szene scenes/game.tscn.
##        Nutzt den Autoload SceneRouter für den Szenenwechsel und GameLog
##        für eine Startmeldung (hilfreich beim Testen).
## Wo ändere ich was?:
##   - Button-Text oder Anordnung: scenes/game.tscn, nicht dieses Skript.
##   - Das echte Spiel: kommt in späteren Aufgaben hierher (Ordner scripts/game/).
## Lernhinweise:
##   - Funktionen mit Präfix _on_... sind im Projekt Standard für
##     Signal-Handler (siehe auch main_menu.gd).
extends Control


## Meldet beim Start, dass die Spiel-Szene geladen wurde.
func _ready() -> void:
	GameLog.info("Spiel-Szene geladen (Platzhalter)")


## Handler: Der Button "Zurück zum Hauptmenü" wurde geklickt.
func _on_back_button_pressed() -> void:
	SceneRouter.go_to_main_menu()