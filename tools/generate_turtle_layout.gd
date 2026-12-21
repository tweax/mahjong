## generate_turtle_layout.gd
##
## Zweck: Erzeugt das Turtle-Layout (data/layouts/turtle.json) mit 144
##        Steinen. Die Positionen kommen 1:1 aus der Tabelle im Abschnitt
##        "Turtle-Layout (144 Steine)" von docs/spec/04_datenmodelle.md.
## Zusammenspiel: Die fertige Datei wird von LayoutLoader
##        (scripts/logic/layout_loader.gd) gelesen und in tests/test_turtle_layout.gd
##        geprueft. Das Ueberlappungs-Wissen (Regel 4/5 aus docs/spec/04)
##        steckt in LayoutData.ueberlappend(); das Generator-Skript
##        nutzt LayoutLoader.validate() als Selbsttest, bevor es schreibt.
## Aufruf:
##   godot --headless --path . -s res://tools/generate_turtle_layout.gd
## Wo aendere ich was?:
##   - Neues Layout (nicht Turtle): lieber ein EIGENES Generator-Skript
##     anlegen; dieses Skript bleibt die dokumentierte Quelle von turtle.json.
##   - Turtle-Tabelle aendert sich in docs/spec/04: Zeilen/Tupfel in den
##     Konstanten unten anpassen, Skript neu ausfuehren, Tests laufen lassen.
## Lernhinweise:
##   - "extends SceneTree": Dieses Skript wird mit "-s" gestartet und ist
##     dann das eigene Programm (kein Spiel). Die Arbeit startet in
##     "_init()", danach beendet "quit(0)" (alles ok) oder "quit(1)"
##     (Fehler) das Programm mit dem entsprechenden Exit-Code.
##   - range(von, bis, schritt) zaehlt bis "bis" NICHT mit: range(2, 25, 2)
##     ergibt 2, 4, ..., 24. Die Turtle-Tabelle nennt x-Werte "von-bis"
##     mitzuehlen, deshalb steht ueberall "bis + 1".
extends SceneTree

## Ziel-Datei (res:// = Projekt-Root; der Ordner data/layouts ist im Repo).
const AUSGABE_PFAD := "res://data/layouts/turtle.json"

## Kopf-Daten des Layouts (Feldnamen wie in docs/spec/04, "Layout-Datei").
const FORMAT_VERSION := 1
const LAYOUT_ID := "turtle"
const ANZEIGENAME := "Turtle"
const SPALTEN := 30  # breiter Stein-Paar reicht bis x = 28, plus 2 Felder
const ZEILEN := 16   # tiefste Reihe ist y = 14, plus 2 Felder

## Ebene 0, Zeilen-Tabelle aus docs/spec/04: jede Zeile = [y, x_von, x_bis]
## (x-Werte in 2er-Schritten, von und bis mitgezählt).
## 12+8+10+12+12+10+8+12 = 84 Steine, dazu 3 Seiten-Steine = 87.
const EBENE_0_ZEILEN := [
	[0, 2, 24],
	[2, 6, 20],
	[4, 4, 22],
	[6, 2, 24],
	[8, 2, 24],
	[10, 4, 22],
	[12, 6, 20],
	[14, 2, 24],
]

## Die 3 Seiten-Steine auf Ebene 0 (einer links, zwei rechts).
const EBENE_0_SEITEN := [Vector3i(0, 7, 0), Vector3i(26, 7, 0), Vector3i(28, 7, 0)]

## Ebene 1: x = 8..18, y = 2..12 (je 2er-Schritte) = 6 x 6 = 36 Steine.
const EBENE_1 := {"x_von": 8, "x_bis": 18, "y_von": 2, "y_bis": 12}
## Ebene 2: x = 10..16, y = 4..10 = 4 x 4 = 16 Steine.
const EBENE_2 := {"x_von": 10, "x_bis": 16, "y_von": 4, "y_bis": 10}
## Ebene 3: die 4 Steine (12,6), (14,6), (12,8), (14,8).
const EBENE_3 := [Vector3i(12, 6, 3), Vector3i(14, 6, 3), Vector3i(12, 8, 3), Vector3i(14, 8, 3)]
## Ebene 4: der einzelne Deckstein (13,7,4) auf dem letzten Paar.
const EBENE_4 := [Vector3i(13, 7, 4)]


## Startpunkt: wird von Godot automatisch aufgerufen.
func _init() -> void:
	# Schritt 1: Alle 144 Positionen aus der Tabelle in docs/spec/04 sammeln.
	var positionen: Array[Vector3i] = _baue_positionen()
	print("Positionen gesammelt: ", positionen.size(), " (erwartet: 144)")
	if positionen.size() != 144:
		print("FEHLER: Falsche Steinanzahl - Tabelle im Skript pruefen!")
		quit(1)
		return

	# Schritt 2: Selbsttest mit der gleichen Validierung, die auch das
	# Spiel spaeter anwendet: LayoutData anlegen und validate() ausfuehren.
	# Nur wenn wirklich alles sauber ist, wird ueberhaupt geschrieben.
	var layout := LayoutData.new(LAYOUT_ID, ANZEIGENAME, SPALTEN, ZEILEN, positionen)
	var fehler: Array[String] = LayoutLoader.validate(layout)
	if not fehler.is_empty():
		print("FEHLER: Layout ist ungueltig, Datei wird NICHT geschrieben:")
		for meldung: String in fehler:
			print("  - ", meldung)
		quit(1)
		return

	# Schritt 3: Als JSON-Datei speichern (tiles = Liste von [x, y, z]-Listen).
	var daten := {
		"format_version": FORMAT_VERSION,
		"id": LAYOUT_ID,
		"name": ANZEIGENAME,
		"grid": {"cols": SPALTEN, "rows": ZEILEN},
		"tiles": positionen.map(func(position: Vector3i) -> Array: return [position.x, position.y, position.z]),
	}
	var datei := FileAccess.open(AUSGABE_PFAD, FileAccess.WRITE)
	if datei == null:
		print("FEHLER: ", AUSGABE_PFAD, " laesst sich nicht schreiben (", FileAccess.get_open_error(), ")")
		quit(1)
		return
	datei.store_string(JSON.stringify(daten, "\t"))
	datei.close()
	print("OK: ", AUSGABE_PFAD, " geschrieben (144 Steine, Ebenen 87/36/16/4/1).")
	quit(0)


## Sammelt die Positionen streng nach der Tabelle aus docs/spec/04
## ("Turtle-Layout (144 Steine)"), Ebene fuer Ebene.
func _baue_positionen() -> Array[Vector3i]:
	var positionen: Array[Vector3i] = []

	# Ebene 0: die 8 Zeilen-Reihen (x in 2er-Schritten, von/bis mitgezaehlt).
	for zeile: Array in EBENE_0_ZEILEN:
		for x in range(zeile[1], zeile[2] + 1, 2):
			positionen.append(Vector3i(x, zeile[0], 0))
	# Ebene 0: die 3 Seiten-Steine (links einer, rechts zwei).
	for seiten_stein: Vector3i in EBENE_0_SEITEN:
		positionen.append(seiten_stein)

	# Ebene 1: gefuelltes Rechteck x = 8..18, y = 2..12.
	positionen.append_array(_rechteck(EBENE_1, 1))
	# Ebene 2: gefuelltes Rechteck x = 10..16, y = 4..10.
	positionen.append_array(_rechteck(EBENE_2, 2))

	# Ebene 3 und 4: feste Einzelpositionen aus den Konstanten.
	for stein: Vector3i in EBENE_3:
		positionen.append(stein)
	for stein: Vector3i in EBENE_4:
		positionen.append(stein)

	return positionen


## Baut das gefuellte Rechteck aus docs/spec/04-Tabelle (x_von..x_bis und
## y_von..y_bis, jeweils in 2er-Schritten mitgezählt) auf Ebene "ebene".
func _rechteck(feld: Dictionary, ebene: int) -> Array[Vector3i]:
	var positionen: Array[Vector3i] = []
	for y in range(feld["y_von"], feld["y_bis"] + 1, 2):
		for x in range(feld["x_von"], feld["x_bis"] + 1, 2):
			positionen.append(Vector3i(x, y, ebene))
	return positionen