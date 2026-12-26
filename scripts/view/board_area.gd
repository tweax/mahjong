## board_area.gd
##
## Zweck: Die Fläche für das Spielbrett im Spielbereich (GameFrame).
##        Das Control liegt seit K25 als rechte Hälfte des HBoxContainer
##        "Inhalt" im GameFrame (links daneben steht die HUD-Spalte),
##        enthält die BoardView (alle Steine) und passt das Brett bei
##        jeder Größenänderung neu an: skalieren (nie verzerrt) und
##        zentrieren, siehe BoardFit.
##        Wichtig: Gemessen wird immer die EIGENE Größe (= der Platz rechts
##        neben dem HUD im GameFrame), nie die Fenstergröße. Dadurch bleibt
##        das Brett in breiteren Fenstern (21:9, 32:9) gleich groß und an
##        derselben Stelle; breitere Fenster zeigen nur mehr Hintergrund.
##        Seit K20 rechnet BoardArea außerdem Mauspositionen (Klick und
##        Hover) mit Skala/Versatz in Brettkoordinaten zurück, findet den
##        Stein mit TilePicker.pick und meldet ihn über die Signale
##        tile_clicked bzw. tile_hovered.
## Zusammenspiel: Liegt ab T25 in der Game-Szene; seit K25 als Kind des
##        HBoxContainer "Inhalt" im GameFrame (rechts neben dem HUD).
##        Enthält eine BoardView (T22, scripts/view/board_view.gd) und
##        rechnet mit BoardFit (scripts/view/board_fit.gd). Die Klick-
##        erkennung nutzt TilePicker (T24, scripts/view/tile_picker.gd);
##        ab T25 verbindet der GameController die Signale tile_clicked/
##        tile_hovered mit der Spiel-Logik und ruft set_board() auf.
## Wo ändere ich was?:
##   - Die Einpass-Rechnung: scripts/view/board_fit.gd (zuerst den Test
##     tests/test_board_fit.gd ändern!).
##   - Die Umrechnung Maus->Brett (K20): die statische Funktion
##     zu_brettkoordinaten() unten in dieser Datei (zuerst den Test
##     tests/test_board_area.gd ändern!).
##   - Welcher Stein unter einem Punkt liegt: scripts/view/tile_picker.gd.
##   - Wie viel Prozent des Bereichs das Brett füllen darf:
##     GameConfig.BOARD_FILL_RATIO in scripts/config/game_config.gd.
##   - Der Aufbau der Steine selbst: scripts/view/board_view.gd.
## Lernhinweise:
##   - Das Signal "resized" eines Control wird ausgelöst, wenn sich seine
##     Größe ändert. BoardArea lauscht auf das resized-Signal SEINER
##     SELBST: Der HBoxContainer "Inhalt" verwaltet die eigene Größe (der
##     Platz rechts neben dem HUD); bei jeder Fenstergrößenänderung ändert
##     sie sich und das Brett wird neu eingepasst.
##   - `scale` (von CanvasItem) skaliert einen Node2D um seinen eigenen
##     Ursprung; zusammen mit `position` (dem Versatz) ergibt das die
##     eingepasste Platzierung der BoardView.
class_name BoardArea
extends Control

## Wird gesendet, wenn der Spieler mit der linken Maustaste auf einen Stein
## geklickt hat (K20). Liefert genau den getroffenen Stein; bei überlap-
## penden Steinen den obersten (höhere Ebene). Klicks ins Leere senden
## kein Signal.
signal tile_clicked(tile: Tile)

## Wird gesendet, während die Maus über einen Stein fährt (K20). Verhält
## sich wie tile_clicked, aber ohne Klick. Sendet nur bei Wechsel auf
## einen anderen Stein (nicht bei jeder Mausbewegung).
signal tile_hovered(tile: Tile)

## Die Ansicht aller Steine. Wird in _ready() erzeugt und ist das
## einzige Kind dieser Fläche.
var _board_view: BoardView

## Das Brett der Partie (die Logik-Daten, scripts/logic/board.gd). Wird
## per set_board() gesetzt und für die Klick-Erkennung (TilePicker.pick)
## gebraucht; null, bis ein Brett gesetzt wurde.
var _board: Board = null

## Der Stein, über dem die Maus zuletzt war (K20). Dient nur dafür, dass
## tile_hovered nicht bei jeder Mausbewegung, sondern nur beim Wechsel
## auf einen anderen Stein gesendet wird. null = keine Hover-Info.
var _hover_stein: Tile = null


## Wird einmal beim Start aufgerufen: Die Fläche über Anker über den
## ganzen Spielbereich (GameFrame) spannen, die BoardView anlegen, auf
## eigene Größenänderungen lauschen und einmal sofort einpassen.
func _ready() -> void:
	# Schritt 1: Die BoardArea liegt in einem HBoxContainer im GameFrame
	# (rechts neben der HUD-Spalte). Größe und Position bestimmt der
	# Container; size() ist damit der Platz rechts neben dem HUD.

	# Schritt 2: Die BoardView als Kind anlegen. (Ein BoardView ohne
	# Brett zeigt nichts; das Brett kommt später per set_board().)
	_board_view = BoardView.new()
	add_child(_board_view)

	# Schritt 3: Auf jede Größenänderung der eigenen Fläche reagieren.
	resized.connect(_on_selbst_resized)

	# Schritt 4: Einmal sofort einpassen. Beim Start ist resized nämlich
	# noch nicht ausgelöst, das Brett müsste sonst falsch stehen.
	_brett_einpassen()


## Setzt das Brett der Partie und baut die Stein-Ansichten neu auf
## (neue Partie). Danach wird sofort eingepasst. Das Brett wird zusätzlich
## hier gemerkt, damit die Klick-Erkennung (TilePicker.pick) damit
## rechnen kann (K20).
## [param new_board] Das Brett, das angezeigt werden soll.
func set_board(new_board: Board) -> void:
	_board = new_board
	# Beim neuen Partie-Anfang gibt es keine Hover-Info mehr; die nächste
	# Mausbewegung setzt sie frisch.
	_hover_stein = null
	_board_view.build(new_board)
	_brett_einpassen()


## Liefert die BoardView (die Stein-Ansichten), z. B. für die
## Klick-Erkennung ab T24.
## Rückgabe: Die BoardView dieser Fläche.
func get_board_view() -> BoardView:
	return _board_view


## Handler: Die eigene Fläche wurde größer oder kleiner (sich ändernde
## Fenster- oder Container-Größe, z. B. durch ein neues Fenster).
func _on_selbst_resized() -> void:
	_brett_einpassen()


## Rechnet die Einpassung neu: Brettgröße von der BoardView holen,
## BoardFit damit und der eigenen Größe (Platz rechts neben dem HUD)
## rechnen und das Ergebnis als Position und Skalierung auf die BoardView setzen.
func _brett_einpassen() -> void:
	# Schritt 1: Brettgröße und verfügbare Fläche (eigene Größe) einsammeln.
	var brett_groesse: Vector2 = _board_view.get_board_size()
	var spielfeld_groesse: Vector2 = size

	# Schritt 2: Einpassen lassen: eine Skalierung für beide Achsen und
	# der zentrierte Versatz (Rechenregel in scripts/view/board_fit.gd).
	var ergebnis: Dictionary = BoardFit.compute(brett_groesse, spielfeld_groesse)
	var skalierung: float = ergebnis["scale"]
	var versatz: Vector2 = ergebnis["offset"]

	# Schritt 3: Auf die BoardView anwenden. Aus DER einen Skalierung
	# wird ein Vector2 mit demselben Wert für x und y gebaut – so bleibt
	# das Brett unverzerrt (Skala x gleich Skala y).
	_board_view.position = versatz
	_board_view.scale = Vector2(skalierung, skalierung)


## Godot-Handler: Diese Fläche bekommt eine Maus-Eingabe (K20).
## event.position ist dabei schon relativ zum eigenen Ursprung (die
## BoardArea liegt seit K25 als eigene Spalte neben dem HUD - nichts
## überdeckt sie -, die Stein-Views sind Mausklick-ignoriert,
## MOUSE_FILTER_IGNORE - deshalb kommt der Klick hierher).
## [param event] Das Maus-Ereignis (Klick oder Bewegung).
func _gui_input(event: InputEvent) -> void:
	# Linksklick (Taste runter): den getroffenen Stein melden.
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_klick_verarbeiten(event.position)

	# Mausbewegung über die Fläche: den Stein unter der Maus melden.
	if event is InputEventMouseMotion:
		_hover_verarbeiten(event.position)


## Verarbeitet einen Linksklick: Stein unter dem Klickpunkt suchen und
## bei Treffer das Signal tile_clicked senden (K20). Klicks ins Leere
## (pick liefert null) senden kein Signal.
## [param maus_position] Der Klickpunkt in Koordinaten der BoardArea.
func _klick_verarbeiten(maus_position: Vector2) -> void:
	var stein: Tile = _stein_unter_punkt(maus_position)
	if stein == null:
		return
	tile_clicked.emit(stein)


## Verarbeitet eine Mausbewegung: Stein unter dem Mauszeiger suchen.
## Gesendet wird tile_hovered nur, wenn sich der Stein unter der Maus
## geändert hat (auch auf "kein Stein"), damit nicht bei jeder
## Mausbewegung ein Signal folgt (K20).
## [param maus_position] Der Mauspunkt in Koordinaten der BoardArea.
func _hover_verarbeiten(maus_position: Vector2) -> void:
	var stein: Tile = _stein_unter_punkt(maus_position)
	# Kein Wechsel (gleicher Stein oder beide Male "kein Stein"): nichts tun.
	if stein == _hover_stein:
		return
	_hover_stein = stein
	# Nur melden, wenn wirklich ein Stein unter der Maus ist.
	if stein != null:
		tile_hovered.emit(stein)


## Rechnet einen Bildschirm-Punkt (Koordinaten der BoardArea) in
## Brettkoordinaten um und sucht dort den Stein (K20).
## [param maus_position] Der Punkt in Koordinaten der BoardArea.
## Rückgabe: Der getroffene Stein oder null (kein Brett, kein Treffer).
func _stein_unter_punkt(maus_position: Vector2) -> Tile:
	# Sonderfall: Ohne Brett gibt es keine Steine zum Finden.
	if _board == null:
		return null

	# Umrechnung mit genau dem Skala/Versatz, das BoardFit auf die
	# BoardView gerechnet hat (das steht direkt auf der BoardView).
	var brett_punkt: Vector2 = zu_brettkoordinaten(maus_position, _board_view.position, _board_view.scale.x)

	# Die Treffer-Regel selbst steht in scripts/view/tile_picker.gd (T24).
	return TilePicker.pick(_board, brett_punkt)


## Rechnet einen Bildschirm-Punkt (Koordinaten der BoardArea) mit Versatz
## und Skalierung aus dem BoardFit-Ergebnis in Brettkoordinaten zurück
## (K20). Reine Funktion ohne Nodes - deshalb hier als statische Funktion
## und automatisch getestet in tests/test_board_area.gd.
## Formel: brett_punkt = (maus_position - versatz) / skalierung
## Beispiel aus dem Spec: Skala 0.5, Versatz (160, 90), Maus (310, 215)
##   -> ((310 - 160) / 0.5, (215 - 90) / 0.5) = (300, 250).
## [param maus_position] Der Punkt in Koordinaten der BoardArea.
## [param versatz] Die Position der BoardView (BoardFit-Ergebnis "offset").
## [param skalierung] Die Skalierung der BoardView (BoardFit "scale"; x und y sind gleich).
## Rückgabe: Der Punkt in Brettkoordinaten; Vector2.ZERO bei Skalierung 0
##   (Schutz vor Division durch 0, z. B. leeres Brett).
static func zu_brettkoordinaten(maus_position: Vector2, versatz: Vector2, skalierung: float) -> Vector2:
	# Schutz vor Division durch 0: ohne gültige Skalierung ist keine
	# Umrechnung möglich; ein sicherer Rückgabewert ist der Nullpunkt.
	if skalierung == 0.0:
		return Vector2.ZERO

	# Erst den Versatz abziehen (die BoardView steht nicht im Ursprung),
	# dann durch die Skalierung teilen (die BoardView ist skaliert).
	return (maus_position - versatz) / skalierung