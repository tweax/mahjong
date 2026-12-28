## board_view.gd
##
## Zweck: Zeigt ALLE Steine eines Bretts (Board) als Ansichten (TileView)
##        an: Views anlegen, mit BoardGeometry positionieren, die Ebenen
##        richtig übereinanderzeichnen (z_index) und die Zustände
##        FREE/BLOCKED setzen. Die Grafik pro Stein kommt aus dem aktiven
##        Theme (Autoload ThemeManager, T32); wechselt das Theme, bekommt
##        jeder Stein die neuen Texturen.
## Zusammenspiel: Board (Logik, scripts/logic/board.gd) liefert die Steine.
##        TileView (T21, scenes/tile_view.tscn) ist der einzelne Stein.
##        BoardGeometry rechnet die Pixelposition. Später bindet der
##        GameController (T25) hierher an: remove_tile_view beim Entfernen
##        eines Paares, restore_tile_view bei Undo, refresh_free_states
##        nach jedem Zug und refresh_textures nach dem Mischen (K30).
## Wo ändere ich was?:
##   - Wie ein einzelner Stein aussieht: scripts/view/tile_view.gd.
##   - Wo ein Stein liegt: scripts/view/board_geometry.gd und
##     scripts/config/game_config.gd (TILE_SIZE, CELL_SIZE, LAYER_OFFSET).
##   - Wie die Brettgröße für das Einpassen (T23) gerechnet wird:
##     die Funktion get_board_size() unten in dieser Datei.
## Lernhinweise:
##   - Node2D ist ein einfacher 2D-Knoten ohne Oberfläche. Er kann Kinder
##     aufnehmen (add_child / remove_child) und selbst verschoben werden.
##     Die Stein-Views (TileView, ein Control) sind seine Kinder.
##   - z_index ist die Zeichen-Reihenfolge: Ein Kind mit höherem z_index
##     wird VOR den anderen gezeichnet. Hier: z_index = Steinebene, damit
##     höhere Stapel-Ebenen immer oben liegen.
##   - Ein Dictionary kann Objekte als Schlüssel speichern. Hier:
##     Stein -> seine View. So findet man zu jedem Stein schnell die
##     richtige Ansicht zurück (get_view).
class_name BoardView
extends Node2D

# Die Szene eines einzelnen Steins. preload lädt sie schon beim Start des
# Skripts, damit build() sie jederzeit sofort erzeugen kann (instantiate).
const TILE_VIEW_SZENE: PackedScene = preload("res://scenes/tile_view.tscn")

# Das Brett, dessen Steine angezeigt werden (null, bis build() lief).
var _brett: Board = null

# Alle Views des Bretts: Stein -> View. ACHTUNG: Auch Views ausgehängter
# Steine bleiben hier drin (nur aus dem Raum gehängt), damit
# restore_tile_view() bei Undo dieselbe View wiederfinden kann.
var _views: Dictionary[Tile, TileView] = {}


## Wird einmal aufgerufen, wenn die View in den Spielbaum hängt: Auf
## Theme-Wechsel lauschen (T32). Der ThemeManager schickt dann das Signal
## theme_changed, und alle Steine bekommen die neuen Texturen.
func _ready() -> void:
	var manager: Node = _theme_manager()
	if manager != null and manager.has_signal("theme_changed"):
		manager.theme_changed.connect(_theme_gewaechselt)


## Liefert den ThemeManager (Autoload, T32) als Node - oder null.
## Bewusst NICHT über den direkten Bezeichner ("ThemeManager.get_..."),
## sondern über die Suche im Spielbaum ("/root/ThemeManager"): Der
## Test-Runner kompiliert diese Datei per "-s" auch außerhalb eines
## normalen Spielstarts, und in diesem Modus sind Autoload-Namen als
## Bezeichner nicht verfügbar. Im normalen Spielstart hängt der
## ThemeManager immer am Wurzelknoten (Autoloads werden zuerst geladen).
## [return] Der ThemeManager-Knoten oder null (z. B. im Test-Modus).
func _theme_manager() -> Node:
	return get_node_or_null("/root/ThemeManager")


## Baut das gesamte Brett neu auf: für jeden Stein des Bretts wird eine
## TileView erzeugt, positioniert und eingezeichnet. Ein zweiter Aufruf
## wirft die alten Views weg und startet von vorn (z. B. neue Partie).
## [param new_board] Das Brett, dessen Steine angezeigt werden sollen.
func build(new_board: Board) -> void:
	# Schritt 1: Alte Views aufräumen und das neue Brett merken.
	_alte_views_entfernen()
	_brett = new_board

	# Sonderfall (Guard Clause): Ohne Brett gibt es nichts zu zeigen.
	if _brett == null:
		return

	# Schritt 2: Steine sortieren: niedrigere Ebenen zuerst. So liegen die
	# Views der unteren Ebenen zuerst im Raum (zusätzlich zum z_index).
	for Stein in _steine_nach_ebene_sortiert():
		_view_fuer_stein_erzeugen(Stein)

	# Schritt 3: Direkt am Anfang alle Zustände setzen (frei/blockiert),
	# damit der Spieler sofort sieht, was er anklicken darf.
	refresh_free_states()


## Setzt für jeden nicht entfernten Stein den Zustand FREE oder BLOCKED,
## je nachdem ob die Brett-Logik (Board.is_tile_free) den Stein als frei
## meldet. Wird nach jedem Zug erneut aufgerufen.
func refresh_free_states() -> void:
	# Sonderfall: Ohne Brett ist nichts zu aktualisieren.
	if _brett == null:
		return

	# Für jeden gemerkten Eintrag (Stein und seine View) prüfen ...
	for Stein: Tile in _views.keys():
		# ... die View holen. (Es ist immer eine da: build() legt sie an.)
		var view: TileView = _views[Stein]

		# Entfernte Steine haben keine Ansicht mehr im Raum; überspringen.
		if Stein.removed:
			continue

		# Die frei-Regel steht in scripts/logic/board.gd (T14).
		if _brett.is_tile_free(Stein):
			view.set_visual_state(TileView.VisualState.FREE)
		else:
			view.set_visual_state(TileView.VisualState.BLOCKED)


## Setzt die Textur jedes nicht entfernten Steins neu (K30): Der Shuffler
## (T18) ändert beim Mischen nur die Steinarten, nie die Positionen. Die
## bestehenden Views können also bleiben; es wird nur das Bild der neuen
## Steinart aufgeladen. Am Ende werden die Frei/Blockiert-Zustände wie
## nach jedem Zug neu gesetzt.
func refresh_textures() -> void:
	# Sonderfall (Guard Clause): Ohne Brett oder ohne ThemeManager gibt es
	# keine Texturen, die wir setzen könnten (Test-Modus ohne Autoloads).
	var manager: Node = _theme_manager()
	if _brett == null or manager == null:
		return

	# Für jeden gemerkten Eintrag (Stein und seine View) prüfen ...
	for tile: Tile in _views.keys():
		# ... die View holen. (Es ist immer eine da: build() legt sie an.)
		var view: TileView = _views[tile]

		# Entfernte Steine haben keine Ansicht mehr im Raum; überspringen.
		if tile.removed:
			continue

		# Dieselbe Textur-Quelle wie beim Erzeugen der View (siehe
		# _view_fuer_stein_erzeugen). Das Setzen ist bewusst bedingungslos
		# (K33): Liefert der Manager für die neue Steinart kein Bild,
		# blendet set_texture(null) die Platzhalterfarbe wieder ein.
		var textur: Texture2D = manager.get_texture(tile.kind)
		view.set_texture(textur)

	# Frei/Blockiert-Zustände neu setzen: Durch das Entfernen vor dem
	# Mischen können sich die Nachbarn der Steine geändert haben.
	refresh_free_states()


## Liefert die Ansicht (TileView) eines Steins, oder null, wenn es keine
## View für diesen Stein gibt (z. B. vor build()).
## [param Stein] Der Stein, dessen Ansicht gesucht wird.
func get_view(Stein: Tile) -> TileView:
	return _views.get(Stein)


## Hängt die View eines Steins aus dem Raum (er verschwindet vom Brett),
## MERKT SIE ABER: Der Eintrag bleibt im Dictionary, damit
## restore_tile_view() bei Undo dieselbe View wieder einhängen kann.
## [param Stein] Der Stein, dessen View ausgeblendet werden soll.
func remove_tile_view(Stein: Tile) -> void:
	var view: TileView = get_view(Stein)

	# Sonderfall: Ohne View für diesen Stein gibt es nichts zu tun.
	if view == null:
		return

	# remove_child hängt die View aus dem Raum aus, ohne sie freizugeben.
	# (Ein Stein kann immer nur auf einem BoardView liegen.)
	view.get_parent().remove_child(view)


## Hängt die View eines Steins wieder ein (Undo: der Stein kommt zurück).
## Danach werden alle Zustände neu gesetzt, denn durch das Zurückkommen
## haben sich die Frei/Blockiert-Informationen der anderen Steine geändert.
## [param Stein] Der Stein, dessen View wieder sichtbar werden soll.
func restore_tile_view(Stein: Tile) -> void:
	var view: TileView = get_view(Stein)

	# Sonderfall: Ohne gemerkte View kann nichts wiederhergestellt werden.
	if view == null:
		return

	# Nur wieder einhängen, wenn die View wirklich draußen ist.
	if not view.is_inside_tree():
		add_child(view)

	# T36 (Undo): Der Stein kann mitten im Fade-out zurückgekommen sein –
	# der Controller bricht den Tween ab, damit er nicht hinterherläuft.
	# Hier wird die Transparenz (und eine alte Paar-Färbung aus T35)
	# zurückgesetzt, damit der Stein wieder voll sichtbar ist.
	view.modulate = Color.WHITE

	refresh_free_states()


## Liefert die Größe des kompletten Bretts in Pixeln (Breite, Höhe).
## Rechnung: Der Stein mit der größten Rasterposition bestimmt die Größe.
## Ein Stein ist 2x2 Rasterzellen groß, also wird die größte Rasterposition
## um 2 Zellen erweitert und mit CELL_SIZE multipliziert.
## Beispiel: größter Stein bei Raster (28, 15) ->
##   Breite  = (28 + 2) * 64 = 1920 px
##   Höhe    = (15 + 2) * 88 = 1496 px
## Hinweis: Der kleine Stapel-Versatz (GameConfig.LAYER_OFFSET, nur ein
## paar Zehner-Pixel nach oben/links) wird hier bewusst NICHT mitgezählt;
## BoardFit (T23) zentriert das Brett mit etwas Luft (BOARD_FILL_RATIO).
## Rückgabe: Die Brettgröße in Pixeln (Vector2.ZERO, wenn kein Brett).
func get_board_size() -> Vector2:
	# Sonderfall: Ohne Brett (oder ohne Steine) gibt es keine Größe.
	if _brett == null or _brett.tiles.is_empty():
		return Vector2.ZERO

	# Schritt 1: Die größte Rasterposition in x und y suchen.
	var max_x: int = 0
	var max_y: int = 0
	for Stein in _brett.tiles:
		if Stein.x > max_x:
			max_x = Stein.x
		if Stein.y > max_y:
			max_y = Stein.y

	# Schritt 2: Um die Steingröße (2x2 Zellen) erweitern und in Pixel
	# umrechnen (siehe Rechenbeispiel im Funktionskommentar).
	var breite: float = float(max_x + 2) * GameConfig.CELL_SIZE.x
	var hoehe: float = float(max_y + 2) * GameConfig.CELL_SIZE.y
	return Vector2(breite, hoehe)


## Erzeugt für einen Stein eine TileView, richtet sie ein, positioniert
## sie mit BoardGeometry und legt sie mit z_index = Ebene ins Brett.
## [param Stein] Der Stein, für den eine Ansicht erzeugt wird.
func _view_fuer_stein_erzeugen(Stein: Tile) -> void:
	# Schritt 1: Die View aus der vorgeladenen Szene erzeugen.
	var view: TileView = TILE_VIEW_SZENE.instantiate()

	# Schritt 2: Position und Zeichen-Reihenfolge VOR dem Einkleinen
	# setzen: z_index = Steinebene. Höhere Ebenen werden dadurch immer
	# vor (über) den niedrigeren gezeichnet.
	view.position = BoardGeometry.tile_position(Stein)
	view.z_index = Stein.z

	# Schritt 3: Erst in den Raum hängen, DANN setup() aufrufen. Wichtig:
	# setup() braucht die Kinder der Szene (@onready-Variablen), die erst
	# beim Hereinkommen in den Baum gesetzt werden (siehe auch T21-Test-
	# szene scripts/debug/tile_view_test.gd).
	_views[Stein] = view
	add_child(view)

	# Schritt 4: Den Stein eintragen; das setzt auch die Platzhalterfarbe.
	view.setup(Stein)

	# Schritt 5: Die Grafik aus dem aktiven Theme auflegen (T32). Gibt es
	# keinen ThemeManager (Test-Modus ohne Autoloads), bleibt die
	# Platzhalterfarbe aus setup() stehen. Liefert der Manager für die
	# Steinart kein Bild, blendet set_texture(null) sie wieder ein (K33);
	# über die Sichtbarkeit entscheidet allein TileView.
	var manager: Node = _theme_manager()
	if manager != null:
		var textur: Texture2D = manager.get_texture(Stein.kind)
		view.set_texture(textur)


## Liefert die Steine des Bretts sortiert nach Ebene (niedrig zuerst).
## Rückgabe: Neue, sortierte Liste; das Brett selbst bleibt unverändert.
func _steine_nach_ebene_sortiert() -> Array[Tile]:
	# assign kopiert die Liste, damit die Reihenfolge im Brett (die auch
	# von der Logik benutzt wird) nicht verändert wird.
	var sortiert: Array[Tile] = []
	sortiert.assign(_brett.tiles)

	# Die Vergleichs-Funktion ist eine benannte Funktion (Projekt-Regel:
	# keine verschachtelten Ausdrücke oder Lambdas).
	sortiert.sort_custom(_ist_niedere_ebene_erst)
	return sortiert


## Vergleichs-Funktion für sort_custom: true, wenn Stein a eine niedrigere
## Ebene hat als Stein b (bei gleicher Ebene bleibt die alte Reihenfolge).
## [param a] Der erste Stein beim Vergleichen.
## [param b] Der zweite Stein beim Vergleichen.
func _ist_niedere_ebene_erst(a: Tile, b: Tile) -> bool:
	return a.z < b.z


## Handler des ThemeManager-Signals theme_changed (T32): Das Theme hat
## wirklich neue Texturen. Jeder gemerkte View wird die Textur seiner
## Steinart neu zugeordnet. Der Parameter bleibt unbenutzt: Die aktuellen
## Texturen holt sich die View direkt beim Manager ab.
## [param _theme_id] Die Id des neuen Themes (z. B. "Standard").
func _theme_gewaechselt(_theme_id: String) -> void:
	var manager: Node = _theme_manager()
	if manager == null:
		return
	for Stein: Tile in _views.keys():
		var view: TileView = _views[Stein]
		# Bedingungslos setzen (K33): Fehlt dem neuen Theme ein Bild für
		# die Steinart, blendet set_texture(null) die Platzhalterfarbe
		# wieder ein, statt das alte Bild stehen zu lassen.
		var textur: Texture2D = manager.get_texture(Stein.kind)
		view.set_texture(textur)


## Wirft ALLE Views weg und vergisst das Brett. Wird am Anfang von build()
## aufgerufen (neue Partie) und bündelt das Aufräumen an einer Stelle.
func _alte_views_entfernen() -> void:
	# Schritt 1: Jede View aus dem Raum hängen und freigeben.
	for view in _views.values():
		view.get_parent().remove_child(view)
		view.queue_free()

	# Schritt 2: Tabelle leeren und Brett vergessen.
	_views.clear()
	_brett = null