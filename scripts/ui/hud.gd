## hud.gd
##
## Zweck: Das HUD (Informations- und Knopfleiste) der Spiel-Szene. Als
##        Leiste am oberen Rand des GameFrames zeigt es links die Laufzeit
##        und die Anzahl der restlichen Steine, rechts stehen die sieben
##        Knöpfe Menü, Neu, Hinweis, Alle Paare, Undo, Mischen und Pause
##        nebeneinander.
## Zusammenspiel: Das HUD liegt seit K29 als obere Leiste im
##        VBoxContainer "Inhalt" des GameFrames der Szene scenes/game.tscn
##        (Szene: scenes/hud.tscn); unter der Leiste liegt die BoardArea,
##        das HUD überdeckt das Brett nicht. Der GameController
##        (scripts/game/game_controller.gd) verbindet die sieben Signale mit
##        den echten Aktionen und versorgt die Anzeige mit update_time() und
##        update_remaining(). Das HUD selbst weiß nichts über das Spiel.
## Wo ändere ich was?:
##   - Knöpfe, Texte oder Anordnung: scenes/hud.tscn.
##   - Die Höhe der HUD-Leiste: GameConfig.HUD_BAR_HEIGHT in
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

## Die Signale des HUDs, je eines pro Knopf. Der GameController
## entscheidet, was bei einem Signal passiert.
signal menu_pressed
signal new_game_pressed
signal hint_pressed
signal all_pairs_pressed
signal undo_pressed
signal shuffle_pressed
signal pause_pressed

@onready var _zeit_label: Label = $ZeitLabel
@onready var _steine_label: Label = $SteineLabel
@onready var _meldung_label: Label = $MeldungLabel
@onready var _menu_button: Button = $KnopfLeiste/MenuButton
@onready var _neu_button: Button = $KnopfLeiste/NeuButton
@onready var _hinweis_button: Button = $KnopfLeiste/HinweisButton
@onready var _alle_paare_button: Button = $KnopfLeiste/AllePaareButton
@onready var _undo_button: Button = $KnopfLeiste/UndoButton
@onready var _misch_button: Button = $KnopfLeiste/MischButton
@onready var _pause_button: Button = $KnopfLeiste/PauseButton

## Der Einmal-Timer, der eine gezeigte Meldung nach GameConfig.HINT_DURATION
## Sekunden wieder ausblendet (T34). null, bis er in _ready() angelegt wird.
var _meldung_timer: Timer = null


## Godot-Handler: Die Szene wurde geladen. Setzt die Mindesthöhe der
## HUD-Leiste aus GameConfig (K29), damit der VBoxContainer in
## scenes/game.tscn der Leiste oben genug Platz lässt und das Brett
## darunter den restlichen Raum bekommt. Legt außerdem den Timer für
## die vorübergehende Meldung an (T34).
func _ready() -> void:
	custom_minimum_size.y = GameConfig.HUD_BAR_HEIGHT
	_meldung_timer = Timer.new()
	_meldung_timer.one_shot = true
	_meldung_timer.wait_time = GameConfig.HINT_DURATION
	_meldung_timer.timeout.connect(_meldung_ausblenden)
	add_child(_meldung_timer)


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


## Zeigt eine vorübergehende Meldung (z. B. "Kein Zug mehr möglich", T34)
## in der HUD-Leiste und blendet sie nach GameConfig.HINT_DURATION
## Sekunden wieder aus. Eine ältere Meldung wird dabei ersetzt.
## [param text] Der anzuzeigende Text.
func show_message(text: String) -> void:
	_meldung_label.text = text
	_meldung_label.visible = true
	# Den Timer (neu) starten. Läuft er schon, beginnt die Anzeigedauer
	# von vorn, damit die Meldung nicht früher verschwindet als erwartet.
	_meldung_timer.start()


## Handler: Die Anzeigedauer der Meldung ist abgelaufen; sie wird
## ausgeblendet (T34).
func _meldung_ausblenden() -> void:
	_meldung_label.visible = false


## Aktiviert (enabled = true) oder deaktiviert einen Knopf bei seinem Namen.
## Bekannte Namen: "menu", "new_game", "hint", "all_pairs", "undo",
## "shuffle", "pause".
func set_button_enabled(name: StringName, enabled: bool) -> void:
	match name:
		&"menu":
			_menu_button.disabled = not enabled
		&"new_game":
			_neu_button.disabled = not enabled
		&"hint":
			_hinweis_button.disabled = not enabled
		&"all_pairs":
			_alle_paare_button.disabled = not enabled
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


func _on_alle_paare_button_pressed() -> void:
	all_pairs_pressed.emit()


func _on_undo_button_pressed() -> void:
	undo_pressed.emit()


func _on_misch_button_pressed() -> void:
	shuffle_pressed.emit()


func _on_pause_button_pressed() -> void:
	pause_pressed.emit()
