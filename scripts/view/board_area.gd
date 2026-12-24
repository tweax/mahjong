## board_area.gd
##
## Zweck: Die Fläche für das Spielbrett im Spielbereich (GameFrame).
##        Das Control füllt den GameFrame, enthält die BoardView (alle
##        Steine) und passt das Brett bei jeder Größenänderung neu an:
##        skalieren (nie verzerrt) und zentrieren, siehe BoardFit.
##        Wichtig: Gemessen wird immer die EIGENE Größe (= die Größe des
##        GameFrames), nie die Fenstergröße. Dadurch bleibt das Brett in
##        breiteren Fenstern (21:9, 32:9) gleich groß und an derselben
##        Stelle; breitere Fenster zeigen nur mehr Hintergrund.
## Zusammenspiel: Liegt ab T25 in der Game-Szene als Kind des GameFrame.
##        Enthält eine BoardView (T22, scripts/view/board_view.gd) und
##        rechnet mit BoardFit (scripts/view/board_fit.gd). Ab T24 meldet
##        das BoardArea Klicks weiter; ab T25 ruft der GameController
##        set_board() auf.
## Wo ändere ich was?:
##   - Die Einpass-Rechnung: scripts/view/board_fit.gd (zuerst den Test
##     tests/test_board_fit.gd ändern!).
##   - Wie viel Prozent des Bereichs das Brett füllen darf:
##     GameConfig.BOARD_FILL_RATIO in scripts/config/game_config.gd.
##   - Der Aufbau der Steine selbst: scripts/view/board_view.gd.
## Lernhinweise:
##   - Das Signal "resized" eines Control wird ausgelöst, wenn sich seine
##     Größe ändert. BoardArea lauscht auf das resized-Signal SEINER
##     SELBST: Da es den GameFrame per Anker komplett ausfüllt, ist die
##     eigene Größe immer die GameFrame-Größe.
##   - `scale` (von CanvasItem) skaliert einen Node2D um seinen eigenen
##     Ursprung; zusammen mit `position` (dem Versatz) ergibt das die
##     eingepasste Platzierung der BoardView.
class_name BoardArea
extends Control

## Die Ansicht aller Steine. Wird in _ready() erzeugt und ist das
## einzige Kind dieser Fläche.
var _board_view: BoardView


## Wird einmal beim Start aufgerufen: Die Fläche über Anker über den
## ganzen Spielbereich (GameFrame) spannen, die BoardView anlegen, auf
## eigene Größenänderungen lauschen und einmal sofort einpassen.
func _ready() -> void:
	# Schritt 1: Anker auf "vollständig": Die Fläche füllt immer genau
	# den GameFrame. Damit ist size() immer die GameFrame-Größe.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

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
## (neue Partie). Danach wird sofort eingepasst.
## [param new_board] Das Brett, das angezeigt werden soll.
func set_board(new_board: Board) -> void:
	_board_view.build(new_board)
	_brett_einpassen()


## Liefert die BoardView (die Stein-Ansichten), z. B. für die
## Klick-Erkennung ab T24.
## Rückgabe: Die BoardView dieser Fläche.
func get_board_view() -> BoardView:
	return _board_view


## Handler: Die eigene Fläche wurde größer oder kleiner (der GameFrame
## hat sich verändert, z. B. durch ein neues Fenster).
func _on_selbst_resized() -> void:
	_brett_einpassen()


## Rechnet die Einpassung neu: Brettgröße von der BoardView holen,
## BoardFit damit und der eigenen Größe (GameFrame-Größe) rechnen und
## das Ergebnis als Position und Skalierung auf die BoardView setzen.
func _brett_einpassen() -> void:
	# Schritt 1: Brettgröße und GameFrame-Größe (eigene Größe) einsammeln.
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