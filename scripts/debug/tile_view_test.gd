## tile_view_test.gd
##
## Zweck: Manuelle Testszene für die Stein-Views (Szene
##        scenes/debug/tile_view_test.tscn). Zeigt vier Steine in einer
##        Reihe und schaltet mit den Tasten 1 bis 4 den Zustand des
##        MARKIERTEN Steins um:
##          1 = FREE (normal), 2 = BLOCKED (abgedunkelt),
##          3 = SELECTED (heller Rahmen), 4 = HINT (pulsierend).
##        Mit den Pfeiltasten links/rechts wird der markierte Stein
##        gewechselt. Markiert ist er am dünnen weißen Rahmen.
## Zusammenspiel: Benutzt scripts/view/tile_view.gd und
##        scripts/config/game_config.gd. Ersetzt später durch die
##        Viewtests der Engine; für Menschen ist diese Szene schneller.
## Wo ändere ich was?:
##   - Neue Zustände: auch in tile_view.gd anpassen (enum + Match).
##   - Anordnung der Teststeine: _baue_steine_unten.
## Lernhinweise:
##   - _unhandled_input feuert, wenn kein anderes Node das Eingabe-Ereignis
##     aufgefangen hat. input_keycode liefert den gedrückten Tasten-Code.
class_name TileViewTestScene
extends Control

# Alle vier Steine dieser Szene (Reihenfolge = Anordnung von links).
var _steine: Array[TileView] = []

# Der Stein, auf den sich die Tasten 1 bis 4 auswirken (Index in _steine).
var _ausgewaehlt: int = 0

@onready var _container: HBoxContainer = $SteinContainer


## Wird einmal aufgerufen, wenn die Szene fertig geladen ist.
func _ready() -> void:
	# Schritt 1: Vier Teststeine mit verschiedenen Arten anlegen.
	_baue_steine_unten()

	# Schritt 2: Den ersten Stein anwählen und als Beispiel markieren.
	_waehle_stein(0)
	_steine[0].set_visual_state(TileView.VisualState.SELECTED)


## Reagiert auf Tastendrücke, die kein anderes Node abgefangen hat.
## [param event] Das Tasten-Ereignis von Godot.
func _unhandled_input(event: InputEvent) -> void:
	# Schritt 1: Pfeiltasten links/rechts wechseln den markierten Stein.
	if event.is_action_pressed("ui_left"):
		_waehle_stein(wrapi(_ausgewaehlt - 1, _steine.size()))
		return
	if event.is_action_pressed("ui_right"):
		_waehle_stein(wrapi(_ausgewaehlt + 1, _steine.size()))
		return

	# Schritt 2: Tasten 1 bis 4 stellen den Zustand des markierten Steins ein.
	var zustand: TileView.VisualState
	match event.keycode:
		KEY_1:
			zustand = TileView.VisualState.FREE
		KEY_2:
			zustand = TileView.VisualState.BLOCKED
		KEY_3:
			zustand = TileView.VisualState.SELECTED
		KEY_4:
			zustand = TileView.VisualState.HINT
		_:
			return
	_steine[_ausgewaehlt].set_visual_state(zustand)


## Legt vier Teststeine nebeneinander in den Container.
func _baue_steine_unten() -> void:
	# Verschiedene Arten, damit man die Platzhalterfarben unterscheiden kann.
	var arten: Array[StringName] = [&"bamboo_3", &"circle_5", &"character_9", &"dragon_red"]

	for index: int in arten.size():
		var view: TileView = preload("res://scenes/tile_view.tscn").instantiate()
		# Schritt 1: Den Stein dahinter anlegen und der View geben.
		var stein: Tile = Tile.new(arten[index], index, 0, 0)
		view.setup(stein)
		_container.add_child(view)
		_steine.append(view)


## Markiert einen Stein (dünner weißer Rahmen) und merkt sich die Auswahl.
## Warum eigener Rahmen-Node: So bleibt tile_view.gd sauber - die Testszene
## hängt ihre Markierung einfach als eigenes Node an den Stein.
## [param index] Der Index des Steins in der Liste _steine.
func _waehle_stein(index: int) -> void:
	_ausgewaehlt = index
	for view: TileView in _steine:
		var markierung: Panel = view.get_node("Markierung")
		markierung.visible = view == _steine[_ausgewaehlt]


## Legt vier Teststeine nebeneinander in den Container und hängt an jeden
## eine Markierung (unsichtbarer weißer Rahmen) für die Tasten-Auswahl an.
func _baue_steine_unten() -> void:
	# Verschiedene Arten, damit man die Platzhalterfarben unterscheiden kann.
	var arten: Array[StringName] = [&"bamboo_3", &"circle_5", &"character_9", &"dragon_red"]

	# Der Stil der Markierung: innen transparent, heller weißer Rand.
	var stil := StyleBoxFlat.new()
	stil.bg_color = Color(0, 0, 0, 0)
	stil.border_color = Color.WHITE
	stil.set_border_width_all(4)
	stil.set_corner_radius_all(TileView.ECKEN_RADIUS)

	for index: int in arten.size():
		var view: TileView = preload("res://scenes/tile_view.tscn").instantiate()
		# Schritt 1: Den Stein dahinter anlegen und der View geben.
		var stein: Tile = Tile.new(arten[index], index, 0, 0)
		view.setup(stein)
		# Schritt 2: Den Markierungs-Rahmen als eigenes Kind anhängen.
		# mouse_filter = IGNORE: Der Rahmen fängt keine Mausklicks ab.
		var markierung := Panel.new()
		markierung.name = "Markierung"
		markierung.visible = false
		markierung.mouse_filter = Control.MOUSE_FILTER_IGNORE
		markierung.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		markierung.add_theme_stylebox_override("panel", stil)
		view.add_child(markierung)
		_container.add_child(view)
		_steine.append(view)