## test_input_actions.gd
##
## Zurückgestellt mit T27, wird mit T27 neu geschrieben und zurück nach tests/ verschoben.
##
## Zweck: Prüft, dass project.godot (Aufgabe T56) die vier neuen
##        Eingabe-Aktionen enthält und jede Aktion mindestens eine
##        Tastatur- UND eine Gamepad-Taste hat:
##          - undo:     STRG+Z bzw. Gamepad-Button "Select"
##          - hint:     H bzw. Gamepad-Button "Back"
##          - pause:    Leertaste bzw. Gamepad-Start
##          - menu:     ESC bzw. Gamepad-Button "B"
##        Der Test liest die Projekt-Einstellungen direkt aus der Datei
##        (res://project.godot), damit er die EINTRÄGE prüft und nicht
##        nur die Engine-Liste (die könnte auch ohne unsere Einträge
##        leer sein). Die Code-Seite (BoardArea leitet die Aktionen an
##        die Signale weiter) wird manuell in der Spiel-Szene getestet.
## Zusammenspiel: Prüft den [input]-Abschnitt von project.godot; der
##        Test-Runner tests/run_tests.gd findet diese Datei automatisch
##        (Muster test_*.gd).
## Wo ändere ich was?:
##   - Neue Aktion oder andere Taste: ZUERST hier anpassen (Aktion,
##     erlaubte Tasten/Buttons), dann den [input]-Abschnitt in
##     project.godot und die Weiterleitung in scripts/view/board_area.gd.
extends TestBase

## Die vier neuen Aktionen aus docs/spec/phase_3_brett.md (T56) in der
## Reihenfolge der Spezifikation.
const AKTIONEN: Array[String] = ["undo", "hint", "pause", "menu"]

## Erlaubte Tastatur-Tasten je Aktion (Godot-Key-Namen, wie sie in
## project.godot stehen). Bewusst als MEHRERE Alternativen, damit der
## Test nicht an einer einzigen Taste festhängt.
const ERLAUBTE_TASTEN: Dictionary = {
	"undo": ["ctrl+z"],
	"hint": ["h"],
	"pause": ["space"],
	"menu": ["escape"],
}

## Erlaubte Gamepad-Buttons je Aktion (Godot-Joypad-Namen).
const ERLAUBTE_BUTTONS: Dictionary = {
	"undo": ["joypad_button_5", "joypad_button_6"],
	"hint": ["joypad_button_4", "joypad_button_6"],
	"pause": ["joypad_start"],
	"menu": ["joypad_button_2", "joypad_button_1"],
}


## Liest die Aktion-Namen aus dem [input]-Abschnitt von project.godot.
## Godot schreibt jede Aktion als Abschnitt "[input<Name>]" in die Datei.
## Rückgabe: Liste der gefundenen Aktions-Namen (leer, wenn keine da sind).
func _aktion_namen_aus_projekt_datei() -> Array[String]:
	var datei := FileAccess.open("res://project.godot", FileAccess.READ)
	assert_true(datei != null, "project.godot muss lesbar sein")
	if datei == null:
		return []

	var namen: Array[String] = []
	while datei.get_position() < datei.get_length():
		var zeile: String = datei.get_line().strip_edges()
		if zeile.begins_with("[input") and zeile.ends_with("]"):
			# Aus "[inputundo]" wird der Name "undo".
			namen.append(zeile.trim_prefix("[input").trim_suffix("]"))
	datei.close()
	return namen


## Jede der vier Aktionen muss in project.godot als eigene Aktion stehen.
func test_alle_aktionen_sind_in_project_godot_eingetragen() -> void:
	var namen: Array[String] = _aktion_namen_aus_projekt_datei()
	for aktion: String in AKTIONEN:
		assert_true(namen.has(aktion), "Die Aktion '" + aktion + "' fehlt in project.godot (kein [input" + aktion + "]-Eintrag)")


## Prüft eine Aktion: Sie muss in der Engine-InputMap existieren, pro
## Gerät (Tastatur, Gamepad) mindestens einen erlaubten Eintrag haben.
## [param aktion] Der Name der Aktion.
## [param erlaubte_tasten] Liste der erlaubten Godot-Key-Namen.
## [param erlaubte_buttons] Liste der erlaubten Godot-Joypad-Namen.
func _pruefe_aktion_mit_geraeten(aktion: String, erlaubte_tasten: Array, erlaubte_buttons: Array) -> void:
	# 1) Die Aktion muss in der InputMap der Engine registration sein.
	if not InputMap.has_action(aktion):
		failures.append("Die Aktion '" + aktion + "' ist nicht in der InputMap registriert")
		return

	var tasten_gefunden: int = 0
	var buttons_gefunden: int = 0
	for event: InputEvent in InputMap.action_get_events(aktion):
		if event is InputEventKey:
			if (event as InputEventKey).keycode in erlaubte_tasten:
				tasten_gefunden += 1
		elif event is InputEventJoypadButton:
			if (event as InputEventJoypadButton).button_index in erlaubte_buttons:
				buttons_gefunden += 1

	assert_true(tasten_gefunden > 0, "Die Aktion '" + aktion + "' hat keine erlaubte Tastatur-Taste")
	assert_true(buttons_gefunden > 0, "Die Aktion '" + aktion + "' hat keinen erlaubten Gamepad-Button")


## STRG+Z (Tastatur) und ein Gamepad-Button (Select) lösen undo aus.
func test_undo_hat_tastatur_und_gamepad() -> void:
	_pruefe_aktion_mit_geraeten("undo", ERLAUBTE_TASTEN["undo"], ERLAUBTE_BUTTONS["undo"])


## H (Tastatur) und ein Gamepad-Button (Back) lösen hint aus.
func test_hint_hat_tastatur_und_gamepad() -> void:
	_pruefe_aktion_mit_geraeten("hint", ERLAUBTE_TASTEN["hint"], ERLAUBTE_BUTTONS["hint"])


## Leertaste (Tastatur) und Gamepad-Start lösen pause aus.
func test_pause_hat_tastatur_und_gamepad() -> void:
	_pruefe_aktion_mit_geraeten("pause", ERLAUBTE_TASTEN["pause"], ERLAUBTE_BUTTONS["pause"])


## ESC (Tastatur) und ein Gamepad-Button (B) lösen menu aus.
func test_menu_hat_tastatur_und_gamepad() -> void:
	_pruefe_aktion_mit_geraeten("menu", ERLAUBTE_TASTEN["menu"], ERLAUBTE_BUTTONS["menu"])