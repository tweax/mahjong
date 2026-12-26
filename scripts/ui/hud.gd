## hud.gd
##
## Zweck: Das HUD (Informations- und Knopfleiste) der Spiel-Szene. Oben in
##        der Spalte zeigt es die Laufzeit und die Anzahl der restlichen
##        Steine, darunter stehen die sechs Knöpfe Menü, Neu, Hinweis, Undo,
##        Mischen und Pause untereinander.
## Zusammenspiel: Das HUD liegt seit K25 als linke Spalte im
##        HBoxContainer "Inhalt" des GameFrames der Szene scenes/game.tscn
##        (Szene: scenes/hud.tscn); rechts daneben liegt die BoardArea, das
##        HUD überdeckt das Brett nicht. Der GameController
##        (scripts/game/game_controller.gd) verbindet die sechs Signale mit
##        den echten Aktionen und versorgt die Anzeige mit update_time() und
##        update_remaining(). Das HUD selbst weiß nichts über das Spiel.
## Wo ändere ich was?:
##   - Knöpfe, Texte oder Anordnung: scenes/hud.tscn.
##   - Die Breite der HUD-Spalte: GameConfig.HUD_SPALTE_BREITE in
##     scripts/config/game_config.gd.
##   - Die Knopf-Texte sind Übersetzungsschlüssel ("HUD_..."). Es gibt noch
##     keine Übersetzungen (die kommen mit T42), deshalb erscheinen bis dahin
##     die Schlüssel.
##   - Was passiert, wenn ein Signal kommt: scripts/game/game_controller.gd.
## Lernhinweise:
##   - Ein Signal ist eine Meldung, die dieses Skript an andere weitergibt,
##     ohne zu wissen, wer reagiert. Beispiel: menu_pressed.emit() heißt
##     "jemand hat den Menü-Knopf geklickt".
##   - tr("SCHLUESSEL") sucht den Text für den Schlüssel in der
##     Übersetzungsdatei. Gibt es keine, kommt der Schlüssel unverändert
##     zurück.
class_name Hud
extends Control

## Die sechs Signale des HUDs, je eines pro Knopf. Der GameController
## entscheidet, was bei einem Signal passiert.
signal menu_pressed
signal new_game_pressed
signal hint_pressed
signal undo_pressed
signal shuffle_pressed
signal pause_pressed

@onready var _zeit_label: Label = $Rand/Spalte/InfoLeiste/ZeitLabel
@onready var _steine_label: Label = $Rand/Spalte/InfoLeiste/SteineLabel
@onready var _menu_button: Button = $Rand/Spalte/KnopfLeiste/MenuButton
@onready var _neu_button: Button = $Rand/Spalte/KnopfLeiste/NeuButton
@onready var _hinweis_button: Button = $Rand/Spalte/KnopfLeiste/HinweisButton
@onready var _undo_button: Button = $Rand/Spalte/KnopfLeiste/UndoButton
@onready var _misch_button: Button = $Rand/Spalte/KnopfLeiste/MischButton
@onready var _pause_button: Button = $Rand/Spalte/KnopfLeiste/PauseButton


## Godot-Handler: Die Szene wurde geladen. Setzt die Mindestbreite der
## HUD-Spalte aus GameConfig (K25), damit der HBoxContainer in scenes/game.tscn
## der Spalte genug Platz neben dem Brett lässt.
func _ready() -> void:
	custom_minimum_size.x = GameConfig.HUD_SPALTE_BREITE


## Zeigt die vergangene Zeit als Minuten:Sekunden (mm:ss). Ruft der
## GameController jeden Frame auf.
func update_time(seconds: float) -> void:
	var ganze_sekunden: int = int(seconds)
	var minuten: int = ganze_sekunden / 60
	var rest_sekunden: int = ganze_sekunden % 60
	_zeit_label.text = tr("HUD_ZEIT") + " " + "%02d:%02d" % [minuten, rest_sekunden]


## Zeigt die Anzahl der noch liegenden Steine. Ruft der GameController
## jeden Frame auf.
func update_remaining(count: int) -> void:
	_steine_label.text = tr("HUD_STEINE") + ": " + str(count)


## Aktiviert (enabled = true) oder deaktiviert einen Knopf bei seinem Namen.
## Bekannte Namen: "menu", "new_game", "hint", "undo", "shuffle", "pause".
func set_button_enabled(name: StringName, enabled: bool) -> void:
	match name:
		&"menu":
			_menu_button.disabled = not enabled
		&"new_game":
			_neu_button.disabled = not enabled
		&"hint":
			_hinweis_button.disabled = not enabled
		&"undo":
			_undo_button.disabled = not enabled
		&"shuffle":
			_misch_button.disabled = not enabled
		&"pause":
			_pause_button.disabled = not enabled
		_:
			GameLog.warn("Hud: Unbekannter Knopf-Name in set_button_enabled: " + str(name))


## Die Knopf-Handler: Jeder gibt sein Signal einfach nur weiter.

func _on_menu_button_pressed() -> void:
	menu_pressed.emit()


func _on_neu_button_pressed() -> void:
	new_game_pressed.emit()


func _on_hinweis_button_pressed() -> void:
	hint_pressed.emit()


func _on_undo_button_pressed() -> void:
	undo_pressed.emit()


func _on_misch_button_pressed() -> void:
	shuffle_pressed.emit()


func _on_pause_button_pressed() -> void:
	pause_pressed.emit()