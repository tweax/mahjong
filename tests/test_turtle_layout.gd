## test_turtle_layout.gd
##
## Zweck: Test-T13 - Das Turtle-Layout (data/layouts/turtle.json) muss
##        die Specs erfuellen: 144 Steine, verteilt auf 5 Ebenen mit
##        87/36/16/4/1 (docs/spec/04), Raster 30x16, interne id "turtle",
##        LayoutLoader.validate() meldet KEINE Fehler und die
##        Sonderpositionen (Seiten-Steine und Deckstein) sind da.
## Zusammenspiel: Der Test-Runner (tests/run_tests.gd) findet diese
##        Datei ueber den Namen "test_*.gd". Die getestete Datei wurde
##        vom Generator tools/generate_turtle_layout.gd erzeugt.
## Wo aendere ich was?:
##   - Turtle-Positionen aendern: tools/generate_turtle_layout.gd
##     anpassen, Skript neu ausfuehren, hier die Erwartungen uebernehmen.
##   - Neue Pruefung am Layout: hier einen Test ergaenzen.
## Lernhinweise:
##   - Der Runner hat KEIN "before"-Hook: jeder Test laedt das Layout
##     deshalb ueber _hole_layout() selbst (das Layout wird nur einmal
##     wirklich gelesen und dann in der Variable "_layout" gemerkt).
extends TestBase

## Pfad der erzeugten Layout-Datei (res:// = Projekt-Root).
const TURTLE_PFAD: String = "res://data/layouts/turtle.json"

## Das Layout, das die Tests gemeinsam benutzen; wird beim ersten
## Bedarf per _hole_layout() geladen.
var _layout: LayoutData = null


## Laedt das Turtle-Layout (einmalig) und merkt es in "_layout".
func _hole_layout() -> void:
	if _layout == null:
		_layout = LayoutLoader.load_from_file(TURTLE_PFAD)


## Die Datei muss ueberhaupt laden und die Kopf-Daten richtig enthalten.
func test_datei_laedt_mit_kopfdaten() -> void:
	_hole_layout()
	assert_true(_layout != null, "turtle.json muss laden (Fehler: " + LayoutLoader.last_error + ")")
	if _layout == null:
		return
	assert_eq(_layout.id, "turtle", "Die interne id ist 'turtle'.")
	assert_eq(_layout.display_name, "Turtle", "Der Anzeigename ist 'Turtle'.")
	assert_eq(_layout.cols, 30, "Das Raster hat 30 Spalten (docs/spec/04).")
	assert_eq(_layout.rows, 16, "Das Raster hat 16 Zeilen (docs/spec/04).")


## Ein komplettes Spielset hat genau 144 Steine.
func test_genau_144_steine() -> void:
	_hole_layout()
	if _layout == null:
		failures.append("turtle.json laedt nicht (Fehler: " + LayoutLoader.last_error + ") - siehe test_datei_laedt_mit_kopfdaten")
		return
	assert_eq(_layout.positions.size(), 144, "Das Turtle-Layout hat 144 Stein-Positionen.")


## Die Ebenen-Verteilung muss 87/36/16/4/1 sein (Tabelle in docs/spec/04).
## Diese Zahlen sind das Herzstueck der Akzeptanzkriterien von T13.
func test_ebenen_verteilung_87_36_16_4_1() -> void:
	_hole_layout()
	if _layout == null:
		failures.append("turtle.json laedt nicht (Fehler: " + LayoutLoader.last_error + ") - siehe test_datei_laedt_mit_kopfdaten")
		return
	# Zaehler fuer jede Ebene zusammenstellen.
	var zaehler_pro_ebene: Dictionary = {}
	for position in _layout.positions:
		if not zaehler_pro_ebene.has(position.z):
			zaehler_pro_ebene[position.z] = 0
		zaehler_pro_ebene[position.z] += 1
	assert_eq(zaehler_pro_ebene.get(0, 0), 87, "Ebene 0 hat 87 Steine (inkl. 3 Seiten-Steine).")
	assert_eq(zaehler_pro_ebene.get(1, 0), 36, "Ebene 1 hat 36 Steine (6x6).")
	assert_eq(zaehler_pro_ebene.get(2, 0), 16, "Ebene 2 hat 16 Steine (4x4).")
	assert_eq(zaehler_pro_ebene.get(3, 0), 4, "Ebene 3 hat 4 Steine (2x2).")
	assert_eq(zaehler_pro_ebene.get(4, 0), 1, "Ebene 4 hat 1 Stein (das obere Einzel-Paar).")


## Die wichtigsten Akzeptanzkriterien: validate() findet keine Fehler.
func test_validate_findet_keine_fehler() -> void:
	_hole_layout()
	if _layout == null:
		failures.append("turtle.json laedt nicht (Fehler: " + LayoutLoader.last_error + ") - siehe test_datei_laedt_mit_kopfdaten")
		return
	var errors: Array[String] = LayoutLoader.validate(_layout)
	assert_eq(errors.size(), 0, "validate() fuer turtle.json muss leer sein: " + str(errors))


## Drei Sonderpositionen muessen vorhanden sein: die zwei Seiten-Steine
## links (0,7,0) und rechts (26,7,0) sowie der weit rechte
## Seiten-Stein (28,7,0) und der Deckstein (13,7,4) auf Ebene 4.
func test_sonderpositionen_inkl_deckstein() -> void:
	_hole_layout()
	if _layout == null:
		failures.append("turtle.json laedt nicht (Fehler: " + LayoutLoader.last_error + ") - siehe test_datei_laedt_mit_kopfdaten")
		return
	assert_true(_layout.positions.has(Vector3i(0, 7, 0)), "Linker Seiten-Stein (0,7,0) fehlt.")
	assert_true(_layout.positions.has(Vector3i(26, 7, 0)), "Rechter Seiten-Stein (26,7,0) fehlt.")
	assert_true(_layout.positions.has(Vector3i(28, 7, 0)), "Ausserster Seiten-Stein (28,7,0) fehlt.")
	assert_true(_layout.positions.has(Vector3i(13, 7, 4)), "Deckstein (13,7,4) fehlt.")