## test_tile_view_platzhalter.gd
##
## Zweck: Prüft die Sichtbarkeit der Platzhalterfarbe (K33): Sie ist nur
##        sichtbar, solange KEIN gültiges Steinbild gesetzt ist. Mit einer
##        Textur wird sie ausgeblendet, mit null wieder eingeblendet. Die
##        Zustands-Effekte (Abdunkeln, Rahmen) bleiben unberührt.
## Zusammenspiel: Erzeugt die Szene scenes/tile_view.tscn OHNE den Spielbaum
##        zu betreten. Der Test-Runner startet die Tests in _init(), bevor
##        der Baum läuft - _ready() und damit @onready feuern dann nicht.
##        Die Kinder der Szene existieren nach instantiate() aber schon;
##        _erzeuge_view() unten setzt die @onready-Variablen deshalb per
##        Hand, genau wie es @onready beim Betreten des Baums täte.
## Aufruf: läuft automatisch über tests/run_tests.gd.
## Wo ändere ich was?:
##   - Neue Prüfungen zur Platzhalter-Sichtbarkeit: hier ergänzen.
##   - Namen der Szenen-Kinder (Hintergrund/Bild/Rahmen): scenes/tile_view.tscn.
## Lernhinweise:
##   - Nodes sind in Godot 4 RefCounted: Eine Instanz, die nie in den Baum
##     hängt, wird automatisch freigegeben, sobald keine Referenz mehr auf
##     sie zeigt. queue_free() würde ohne Baum nie wirken und fehlt hier
##     deshalb bewusst.
##   - Die Kinder werden absichtlich über ihre Namen geholt: Der Test prüft
##     genau diese Knoten ("Hintergrund" = die Platzhalterfläche).
extends TestBase

## Die Steinszene unter ihrem Pfad; wird pro Prüfung neu erzeugt.
const TILE_VIEW_SZENE := preload("res://scenes/tile_view.tscn")


## Erzeugt eine frische TileView OHNE den Baum zu betreten und setzt die
## @onready-Variablen per Hand (Begründung siehe Kopfkommentar).
## [return] Die View oder null, falls die Szene nicht Instantiierung werden
##          konnte oder ein Kind fehlt.
func _erzeuge_view() -> TileView:
	var view: TileView = TILE_VIEW_SZENE.instantiate()
	if view == null:
		return null
	# get_node_or_null statt get_node: Fehlt ein Kind, wird null geliefert
	# und die Prüfung unten meldet es sauber, statt mit einem Fehler abzustürzen.
	view._background = view.get_node_or_null("Hintergrund") as Panel
	view._image = view.get_node_or_null("Bild") as TextureRect
	view._frame = view.get_node_or_null("Rahmen") as Panel
	if view._background == null or view._image == null or view._frame == null:
		return null
	return view


## Erzeugt ein kleines, gültiges Testbild (2x2 Pixel, rot).
## [return] Die ImageTexture als standhaftes Steinbild.
func _erzeuge_test_textur() -> ImageTexture:
	var bild := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	bild.fill(Color.RED)
	return ImageTexture.create_from_image(bild)


## Ohne gesetztes Bild ist die Platzhalterfarbe sichtbar (Ausgangszustand).
func test_ohne_textur_sichtbar() -> void:
	var view: TileView = _erzeuge_view()
	if view == null:
		assert_true(false, "TileView-Szene nicht instantiierbar oder Kinder fehlen")
		return
	view.setup(Tile.new(&"bamboo_3"))
	assert_eq(view._image.texture, null, "Ohne set_texture darf kein Bild gesetzt sein")
	assert_eq(view._background.visible, true, "Ohne Textur muss die Platzhalterfarbe sichtbar sein")
	# Die instantiierte Szene wieder freigeben, sonst meldet Godot am Ende
	# geleakte CanvasItem-RIDs (der Baum läuft ja nicht, free() ist sicher).
	view.free()


## Eine gültige Textur blendet die Platzhalterfarbe aus.
func test_textur_blendet_aus() -> void:
	var view: TileView = _erzeuge_view()
	if view == null:
		assert_true(false, "TileView-Szene nicht instantiierbar oder Kinder fehlen")
		return
	view.setup(Tile.new(&"bamboo_3"))
	view.set_texture(_erzeuge_test_textur())
	assert_true(view._image.texture != null, "Das Testbild muss am Bild-Knoten haengen")
	assert_eq(view._background.visible, false, "Mit Textur muss die Platzhalterfarbe ausgeblendet sein")
	view.free()


## null blendet die Platzhalterfarbe wieder ein (z. B Theme ohne das Bild).
func test_null_blendet_ein() -> void:
	var view: TileView = _erzeuge_view()
	if view == null:
		assert_true(false, "TileView-Szene nicht instantiierbar oder Kinder fehlen")
		return
	view.setup(Tile.new(&"circle_5"))
	view.set_texture(_erzeuge_test_textur())
	view.set_texture(null)
	assert_eq(view._image.texture, null, "Nach set_texture(null) darf kein Bild gesetzt sein")
	assert_eq(view._background.visible, true, "Nach set_texture(null) muss die Platzhalterfarbe wieder sichtbar sein")
	view.free()


## Die Zustands-Effekte dürfen sich durch das Ausblenden NICHT ändern:
## BLOCKED dunkelt weiter ab, SELECTED zeigt den Rahmen (K33).
func test_zustaende_unangetastet() -> void:
	var view: TileView = _erzeuge_view()
	if view == null:
		assert_true(false, "TileView-Szene nicht instantiierbar oder Kinder fehlen")
		return
	view.setup(Tile.new(&"bamboo_3"))
	view.set_texture(_erzeuge_test_textur())
	view.set_visual_state(TileView.VisualState.BLOCKED)
	assert_eq(view.modulate, TileView.FARB_BLOCKIERT, "BLOCKED muss weiter abdunkeln")
	assert_eq(view._background.visible, false, "Die Platzhalterfarbe bleibt mit Textur ausgeblendet")
	view.set_visual_state(TileView.VisualState.SELECTED)
	assert_eq(view._frame.visible, true, "SELECTED muss den Rahmen zeigen")
	assert_eq(view._background.visible, false, "Auch SELECTED darf die Platzhalterfarbe nicht einblenden")
	view.free()