## main_menu.gd
##
## Zweck: Skript der Platzhalter-Hauptmenü-Szene. Es verbindet die Buttons
##        der Szene mit dem SceneRouter, damit Klicks zum Szenenwechsel führen.
## Zusammenspiel: Liegt an der Wurzel der Szene scenes/main_menu.tscn.
##        Nutzt den Autoload SceneRouter für den Szenenwechsel und GameLog
##        für eine Startmeldung (hilfreich beim Testen).
## Wo ändere ich was?:
##   - Button-Texte oder Anordnung: scenes/main_menu.tscn, nicht dieses Skript.
##   - Wohin ein Button führt: die passende _on_...-Funktion hier unten.
## Lernhinweise:
##   - Funktionen mit Präfix _on_... sind im Projekt Standard für
##     Signal-Handler. In der Szene (.tscn) ist der Button so mit dieser
##     Funktion verbunden: geklickt => Funktion wird aufgerufen.
extends Control


## Meldet beim Start, dass das Hauptmenü geladen wurde. Diese Meldung zeigt
## beim Testen in der Konsole, dass die Szene tatsächlich gestartet ist.
func _ready() -> void:
	GameLog.info("Hauptmenü geladen (Platzhalter)")


## Handler: Der Button "Spiel starten" wurde geklickt.
func _on_start_game_button_pressed() -> void:
	AudioManager.play_sfx(SoundNames.SFX_CLICK)  # T40: Menue-Klick-Geraeusch.
	SceneRouter.go_to_game()


## Handler: Der Button "Einstellungen" wurde geklickt.
func _on_settings_button_pressed() -> void:
	AudioManager.play_sfx(SoundNames.SFX_CLICK)  # T40: Menue-Klick-Geraeusch.
	SceneRouter.go_to_settings()