## pause_overlay.gd
##
## Zweck: Das Pause-Overlay (Aufgabe T37). Es liegt als flächiges Control
##        über dem gesamten Spielbereich (GameFrame), verdeckt das Brett
##        und zeigt drei Knöpfe: Fortsetzen, Neues Spiel und Hauptmenü.
##        Selbst weiß das Overlay nichts über das Spiel - es sendet nur
##        Signale, wenn ein Knopf geklickt wird.
## Zusammenspiel: Liegt als Kind des GameFrame in scenes/game.tscn
##        (Szene: scenes/pause_overlay.tscn). Der GameController
##        (scripts/game/game_controller.gd) blendet das Overlay ein, wenn
##        die Session den Zustand PAUSED erreicht (Knopf Pause im HUD oder
##        automatisches Pause bei Fensterfokus-Verlust), und verbindet die
##        drei Signale mit den echten Aktionen.
## Wo ändere ich was?:
##   - Knöpfe, Texte oder Anordnung: scenes/pause_overlay.tscn.
##   - Die Knopf-Texte sind Übersetzungsschlüssel ("PAUSE_..."). Es gibt
##     noch keine Übersetzungen (die kommen mit T42), deshalb erscheinen
##     bis dahin die Schlüssel.
##   - Was bei einem Signal passiert: scripts/game/game_controller.gd.
## Lernhinweise:
##   - Ein Control kann mit Ankern die ganze Fläche seines Eltern-
##     Knotens füllen: anchor_right/anchor_bottom = 1.0 heißt "bis an den
##     rechten/unten Rand". So passt das Overlay jede Fenstergröße an,
##     ohne dass eine einzige Pixelzahl im Skript steht.
##   - mouse_filter bestimmt, ob ein Control Mausklicks "sieht". Der
##     dunkle Hintergrund hat STOP (Default): Klicks gehen nicht mehr
##     zum Brett darunter. Das ist gewollt - in der Pause darf nichts
##     angeklickt werden.
class_name PauseOverlay
extends Control

## Die Signale des Overlays, je eines pro Knopf. Der GameController
## entscheidet, was bei einem Signal passiert.
signal resume_pressed
signal menu_pressed
signal new_game_pressed

@onready var _fortsetzen_button: Button = $Mitte/Inhalt/FortsetzenButton
@onready var _neu_button: Button = $Mitte/Inhalt/NeuButton
@onready var _menu_button: Button = $Mitte/Inhalt/MenuButton


## Handler: Der Knopf "Fortsetzen" wurde geklickt; das Signal geht weiter.
func _on_fortsetzen_button_pressed() -> void:
	resume_pressed.emit()


## Handler: Der Knopf "Neues Spiel" wurde geklickt; das Signal geht weiter.
func _on_neu_button_pressed() -> void:
	new_game_pressed.emit()


## Handler: Der Knopf "Hauptmenü" wurde geklickt; das Signal geht weiter.
func _on_menu_button_pressed() -> void:
	menu_pressed.emit()