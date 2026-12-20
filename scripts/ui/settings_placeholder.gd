## settings_placeholder.gd
##
## Zweck: Skript der Platzhalter-Einstellungen-Szene. Das echte
##        Einstellungsmenü entsteht erst in Aufgabe T44. Bis dahin zeigt die
##        Szene nur einen Hinweis und einen Button zurück zum Hauptmenü.
## Zusammenspiel: Liegt an der Wurzel der Szene scenes/settings_menu.tscn.
##        Nutzt den Autoload SceneRouter für den Szenenwechsel und GameLog
##        für eine Startmeldung (hilfreich beim Testen).
## Wo ändere ich was?:
##   - Button-Text oder Anordnung: scenes/settings_menu.tscn, nicht dieses Skript.
##   - Das echte Menü: kommt in Aufgabe T44, die Einstellungen selbst in
##     scripts/ (SettingsStore/SettingsManager, siehe Spezifikation).
## Lernhinweise:
##   - Funktionen mit Präfix _on_... sind im Projekt Standard für
##     Signal-Handler (siehe auch main_menu.gd).
extends Control


## Meldet beim Start, dass die Einstellungs-Szene geladen wurde.
func _ready() -> void:
	GameLog.info("Einstellungs-Szene geladen (Platzhalter)")


## Handler: Der Button "Zurück zum Hauptmenü" wurde geklickt.
func _on_back_button_pressed() -> void:
	SceneRouter.go_to_main_menu()