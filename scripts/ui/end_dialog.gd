## end_dialog.gd
##
## Zweck: Der Spielende-Dialog (Aufgabe T38). Er hat zwei Gesichter:
##        Bei Sieg (show_win) zeigt er Zeit, Hinweise und Undos sowie
##        die Knöpfe "Neues Spiel" und "Hauptmenü". Bei Festfahren
##        (show_stuck) bietet er die drei Wege zurück ins Spiel:
##        "Mischen", "Zug zurück" und "Neues Spiel".
##        Selbst weiß der Dialog nichts über das Spiel - er sendet nur
##        Signale, wenn ein Knopf geklickt wird.
## Zusammenspiel: Liegt als Kind des GameFrame in scenes/game.tscn
##        (Szene: scenes/end_dialog.tscn). Der GameController
##        (scripts/game/game_controller.gd) blendet ihn ein: bei Sieg
##        aus dem Signal game_finished (dort steht das Ergebnis-
##        Dictionary), bei Festfahren aus dem Zustand STUCK.
## Wo ändere ich was?:
##   - Knöpfe, Texte oder Anordnung: scenes/end_dialog.tscn.
##   - Die festen Knopf-Texte sind Übersetzungsschlüssel ("ENDE_...").
##     Es gibt noch keine Übersetzungen (die kommen mit T42), deshalb
##     erscheinen bis dahin die Schlüssel.
##   - Was bei einem Signal passiert: scripts/game/game_controller.gd.
## Lernhinweise:
##   - Ein Control wird ein- und ausgeblendet über die Eigenschaft
##     visible (wahr = sichtbar, falsch = unsichtbar). Der Dialog
##     startet in der Szene unsichtbar und wird nur bei Spielende
##     eingeblendet.
##   - Das Dictionary "result" ist das Ergebnis-Paket aus Dokument 04:
##     { won, seconds, hints, undos, shuffles, layout_id, theme_id }.
class_name EndDialog
extends Control

## Die Signale des Dialogs, je eines pro Knopf. Der GameController
## entscheidet, was bei einem Signal passiert.
signal new_game_pressed
signal menu_pressed
signal shuffle_pressed
signal undo_pressed

@onready var _titel_label: Label = $Mitte/Inhalt/TitelLabel
@onready var _ergebnis_box: VBoxContainer = $Mitte/Inhalt/Ergebnis
@onready var _zeit_wert: Label = $Mitte/Inhalt/Ergebnis/ZeitZeile/ZeitWert
@onready var _hinweise_wert: Label = $Mitte/Inhalt/Ergebnis/HinweiseZeile/HinweiseWert
@onready var _undos_wert: Label = $Mitte/Inhalt/Ergebnis/UndosZeile/UndosWert
@onready var _mischen_button: Button = $Mitte/Inhalt/MischenButton
@onready var _zurueck_button: Button = $Mitte/Inhalt/ZugZurueckButton
@onready var _neu_button: Button = $Mitte/Inhalt/NeuButton
@onready var _menu_button: Button = $Mitte/Inhalt/MenuButton


## Zeigt den Sieg-Dialog mit den Ergebnis-Werten der Partie.
## [param result] Das Ergebnis-Dictionary aus Dokument 04
##        ({ won, seconds, hints, undos, shuffles, ... }).
func show_win(result: Dictionary) -> void:
	_titel_label.text = tr("ENDE_SIEG_TITEL")
	# Schritt 1: Die drei Ergebnis-Werte eintragen. Die Zeit wird als
	# "MM:SS" angezeigt (Beispiel: 125 Sekunden -> "02:05").
	_zeit_wert.text = _formatiere_zeit(int(result["seconds"]))
	_hinweise_wert.text = str(int(result["hints"]))
	_undos_wert.text = str(int(result["undos"]))
	# Schritt 2: Sieg-Ansicht: Ergebnis-Werte sehen, Knöpfe "Neues Spiel"
	# und "Hauptmenü"; die Festfahren-Knöpfe bleiben versteckt.
	_ergebnis_box.visible = true
	_mischen_button.visible = false
	_zurueck_button.visible = false
	_menu_button.visible = true
	visible = true


## Zeigt den Festfahren-Dialog (STUCK): keine Ergebnis-Werte, dafür die
## drei Wege zurück ins Spiel (Mischen, Zug zurück, Neues Spiel).
func show_stuck() -> void:
	_titel_label.text = tr("ENDE_FEST_TITEL")
	# Festfahren-Ansicht: ohne Ergebnis-Box, dafür die drei Rettungs-
	# Knöpfe; "Hauptmenü" gibt es hier nicht (die Partie läuft weiter).
	_ergebnis_box.visible = false
	_mischen_button.visible = true
	_zurueck_button.visible = true
	_menu_button.visible = false
	visible = true


## Rechnet Sekunden in die Anzeige "MM:SS" um (Beispiel: 125 -> "02:05").
## [param sekunden] Die gespielten Sekunden als ganze Zahl.
func _formatiere_zeit(sekunden: int) -> String:
	# Schritt 1: Ganze Minuten und Rest-Sekunden berechnen.
	var minuten: int = sekunden / 60
	var rest_sekunden: int = sekunden % 60
	# Schritt 2: Als Text mit führender Null zusammensetzen ("02:05").
	return "%02d:%02d" % [minuten, rest_sekunden]


## Handler: Der Knopf "Neues Spiel" wurde geklickt; das Signal geht weiter.
func _on_neu_button_pressed() -> void:
	new_game_pressed.emit()


## Handler: Der Knopf "Hauptmenü" wurde geklickt; das Signal geht weiter.
func _on_menu_button_pressed() -> void:
	menu_pressed.emit()


## Handler: Der Knopf "Mischen" wurde geklickt; das Signal geht weiter.
func _on_mischen_button_pressed() -> void:
	shuffle_pressed.emit()


## Handler: Der Knopf "Zug zurück" wurde geklickt; das Signal geht weiter.
func _on_zurueck_button_pressed() -> void:
	undo_pressed.emit()