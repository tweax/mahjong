## layout_loader.gd
##
## Zweck: Layout-Dateien (JSON, siehe docs/spec/04_datenmodelle.md)
##        einlesen und pruefen (Aufgabe T12). Zwei Aufgaben:
##        1. parse / load_from_file: Text wird zu LayoutData oder
##           null plus Fehlermeldung in last_error.
##        2. validate: prueft die Spielregeln (gerade Steinanzahl,
##           keine Ueberlappung, keine schwebenden Steine, alles im
##           Raster, ID nur aus a-z, 0-9 und _).
## Zusammenspiel: Das Turtle-Layout data/layouts/turtle.json (T13)
##        wurde mit tools/generate_turtle_layout.gd erzeugt und wird
##        hier geladen. Der Test tests/test_layout_loader.gd
##        prueft jede Regel einzeln. Board-Aufbau kommt in T16 mit
##        scripts/board/board.gd.
## Wo aendere ich was?:
##   - Neue Validierungsregel: Regel als _check_-Funktion unten
##     ergaenzen und in validate() aufrufen; zuerst einen Test in
##     tests/test_layout_loader.gd schreiben.
##   - Naechste JSON-Version unterstuetzen: SUPPORTED_FORMAT_VERSION
##     und parse() anpassen; auch docs/spec/04 aktualisieren.
## Lernhinweise:
##   - static func: Funktionen, die zu einer Klasse gehoeren, aber
##     ohne Objekt aufgerufen werden: LayoutLoader.parse(text).
##   - static var last_error: ein merkspeicher, auf den alle
##     Aufrufer derselben Klasse zugreifen; deshalb wird es bei
##     jedem parse-Aufruf zuerst zurueckgesetzt.
##   - JSON.new().parse(text) wandelt Text in Godot-Daten um;
##     json.get_error_line() und get_error_message() erklaeren,
##     warum es nicht geklappt hat.
class_name LayoutLoader
extends RefCounted

# Die einzige Layout-Datei-Version, die dieser Loader versteht.
# Aendert sich das Format, kommt hier eine neue Zahl dazu und
# parse() akzeptiert beide (siehe docs/spec/04_datenmodelle.md).
const SUPPORTED_FORMAT_VERSION: int = 1

## Erklaerung, warum der letzte Ladeversuch scheiterte. Bei Erfolg
## ist der Text leer. Fehlermeldungen sind fuer Menschen geschrieben.
static var last_error: String = ""

## Parst einen Layout-Text und gibt LayoutData zurueck. Bei jedem
## Problem: null und last_error erzaehlt, was falsch war.
static func parse(json_text: String) -> LayoutData:
	# Schritt 0: alten Fehler loeschen, damit last_error immer zum
	# letzten Aufruf passt.
	last_error = ""
	# Schritt 1: JSON-Text in Godot-Daten umwandeln.
	var json := JSON.new()
	var parse_result: Error = json.parse(json_text)
	if parse_result != OK:
		last_error = "Kaputtes JSON in Zeile %d: %s" % [json.get_error_line(), json.get_error_message()]
		return null
	var root: Variant = json.data
	if not (root is Dictionary):
		last_error = "Die Layout-Datei muss ein JSON-Objekt { ... } sein."
		return null
	# Schritt 2: format_version pruefen (ganze Zahl, erwartet 1).
	var version_value: Variant = root.get("format_version")
	if not _ist_ganze_zahl(version_value) or int(version_value) != SUPPORTED_FORMAT_VERSION:
		last_error = "Unbekannte format_version (unterstuetzt ist %d), gefunden: %s" % [SUPPORTED_FORMAT_VERSION, str(version_value)]
		return null
	# Schritt 3: id und name auslesen (beides Text-Felder).
	var layout_id: String = _hole_text(root, "id")
	var layout_name: String = _hole_text(root, "name")
	if last_error != "":
		return null
	# Schritt 4: Rastergroesse aus "grid" holen (cols und rows).
	var grid: Variant = root.get("grid")
	if not (grid is Dictionary):
		last_error = "Feld \"grid\" fehlt oder ist keine Tabelle { cols, rows }."
		return null
	var cols: int = _hole_rasterwert(grid, "cols")
	var rows: int = _hole_rasterwert(grid, "rows")
	if last_error != "":
		return null
	# Schritt 5: alle Steinpositionen aus der Liste "tiles" einlesen.
	var positions: Array[Vector3i] = []
	if not _lese_positionen(root, positions):
		return null
	return LayoutData.new(layout_id, layout_name, cols, rows, positions)

## Liest eine JSON-Datei von der Festplatte und parst sie. Fehlt die
## Datei oder ist sie kaputt: null und last_error erklaeren warum.
static func load_from_file(path: String) -> LayoutData:
	# Schritt 1: gibt es die Datei ueberhaupt? (FileAccess.open
	# würde sonst einen lauten Engine-Fehler in der Konsole zeigen.)
	last_error = ""
	if not FileAccess.file_exists(path):
		last_error = "Layout-Datei nicht gefunden: " + path
		return null
	# Schritt 2: Datei oeffnen und als Text einlesen.
	var datei := FileAccess.open(path, FileAccess.READ)
	if datei == null:
		last_error = "Layout-Datei konnte nicht geoeffnet werden: " + path
		return null
	var text: String = datei.get_as_text()
	datei.close()
	# Schritt 3: Text ist normaler JSON-Text -> gleiche Logik wie parse().
	return parse(text)

# --- Lese-Hilfsfunktionen (Schritt fuer Schritt, jede mit Fehlermeldung) ---

## Holt ein Text-Feld aus einer JSON-Tabelle; fehlt es oder ist es
## keine Zeichenkette, wird last_error gefuellt und "" zurueckgegeben.
static func _hole_text(data: Dictionary, feld_name: String) -> String:
	var wert: Variant = data.get(feld_name)
	if wert == null:
		last_error = "Feld \"" + feld_name + "\" fehlt in der Layout-Datei."
		return ""
	if not (wert is String):
		last_error = "Feld \"" + feld_name + "\" muss Text sein."
		return ""
	return wert

## Holt eine ganze Zahl aus dem "grid"-Feld (cols oder rows).
static func _hole_rasterwert(grid: Dictionary, feld_name: String) -> int:
	var wert: Variant = grid.get(feld_name)
	if not _ist_ganze_zahl(wert):
		last_error = "Feld \"grid." + feld_name + "\" fehlt oder ist keine ganze Zahl."
		return 0
	return int(wert)

## True, wenn der Wert eine ganze Zahl ist. Godots JSON liefert
## Glattzahlen je nach Einlesen als int oder float; beides zaehlt,
## aber 1.5 ist immer verboten.
static func _ist_ganze_zahl(wert: Variant) -> bool:
	if wert is int:
		return true
	if wert is float:
		return wert == floor(wert)
	return false

## Liest die Liste "tiles" ein und fuellt positions. Gibt false
## zurueck, wenn ein Eintrag kaputt ist (last_error ist dann gesetzt).
static func _lese_positionen(data: Dictionary, positions: Array[Vector3i]) -> bool:
	var tiles_wert: Variant = data.get("tiles")
	if tiles_wert == null:
		last_error = "Feld \"tiles\" fehlt in der Layout-Datei."
		return false
	if not (tiles_wert is Array):
		last_error = "Feld \"tiles\" muss eine Liste [ ... ] sein."
		return false
	for index in range(tiles_wert.size()):
		var eintrag: Variant = tiles_wert[index]
		if not (eintrag is Array) or eintrag.size() != 3:
			last_error = "Eintrag " + str(index) + " in \"tiles\" muss [x, y, z] sein (genau 3 ganze Zahlen)."
			return false
		for koordinate: Variant in eintrag:
			if not _ist_ganze_zahl(koordinate):
				last_error = "Eintrag " + str(index) + ": Koordinaten muessen ganze Zahlen sein."
				return false
		positions.append(Vector3i(int(eintrag[0]), int(eintrag[1]), int(eintrag[2])))
	return true

# --- Validierung: prueft die Spielregeln (Regeln in docs/spec/04) -----------

## Prueft ein Layout gegen die Spielregeln und gibt eine Liste mit
## Fehlermeldungen zurueck (leer = alles gut). Ein Layout mit
## Fehlern ist lesbar, fuer ein Spiel unusable.
static func validate(layout: LayoutData) -> Array[String]:
	var errors: Array[String] = []
	# Regel 1: ueberhaupt Steine vorhanden?
	if layout.positions.is_empty():
		errors.append("Layout \"" + layout.id + "\" hat keine Steine.")
	# Regel 2: ID nur aus a-z, 0-9 und Unterstrich (RegEx-Test).
	var id_regel := RegEx.create_from_string("^[a-z0-9_]+$")
	if not id_regel.search(layout.id):
		errors.append("Ungueltige id \"" + layout.id + "\": erlaubt sind nur Kleinbuchstaben, Ziffern und Unterstriche.")
	# Regel 3: jede Position fuer sich (negativ, ausserhalb, doppelt).
	_pruefe_einzelne_positionen(layout, errors)
	# Regel 4: doppelte Positionen auf derselben Ebene (Ueberlappung).
	_pruefe_ueberlappung(layout, errors)
	# Regel 5: jeder Stein ab Ebene 1 braucht Auflage darunter.
	_pruefe_schwebende_steine(layout, errors)
	# Regel 6: gerade Steinanzahl, damit das Brett abraeumbar bleibt.
	if layout.positions.size() % 2 != 0:
		errors.append("Die Anzahl Steine ist ungerade (" + str(layout.positions.size()) + "): Steine verschwinden paarweise, ein ungerades Brett liesse sich nie voll abraeumen.")
	return errors

## Prueft fuer jeden Stein allein: nicht negativ, innerhalb des
## Rasters und nicht doppelt. (Doppelte Pruefung auf derselben
## Ebene macht _pruefe_ueberlappung.)
static func _pruefe_einzelne_positionen(layout: LayoutData, errors: Array[String]) -> void:
	var schon_gesehen: Dictionary = {}
	for position: Vector3i in layout.positions:
		# Negative Koordinaten liegen hinter dem Rand -> verboten.
		if position.x < 0 or position.y < 0 or position.z < 0:
			errors.append("Stein an " + str(position) + ": negative Koordinaten sind nicht erlaubt.")
		# Jeder Stein ist 2 x 2 Halbfelder gross: x + 2 darf das
		# Raster nicht ueberschreiten (siehe docs/spec/04, Raster).
		elif position.x + 2 > layout.cols or position.y + 2 > layout.rows:
			errors.append("Stein an " + str(position) + ": liegt ausserhalb des Rasters (" + str(layout.cols) + " x " + str(layout.rows) + ").")
		# Dieselbe Position doppelt: der Stein koennte nicht
		# zweimal gleichzeitig existieren.
		elif schon_gesehen.has(position):
			errors.append("Stein an " + str(position) + ": Position kommt doppelt vor.")
		else:
			schon_gesehen[position] = true

## Zwei Steine derselben Ebene ueberlappen sich, wenn sie in x UND
## y naeher als 2 Halbfelder auseinanderliegen (jeder Stein ist
## 2 x 2 gross, also muss mind. eine Richtung 2 oder mehr sein).
## Die Rechnung selbst sitzt in LayoutData.ueberlappend() (T13):
## dort ist diese Regel nur EIN MAL implementiert, damit sich Loader,
## Generator und spaetere Brett-Logik nicht auseinanderlaufen.
static func _pruefe_ueberlappung(layout: LayoutData, errors: Array[String]) -> void:
	# Alle Paare vergleichen: bei ueblichen Layouts mit etwa
	# 144 Steinen sind das rund 10.000 Vergleiche, schnell genug
	# fuer den Ladevorgang.
	for index_a in range(layout.positions.size()):
		for index_b in range(index_a + 1, layout.positions.size()):
			var a: Vector3i = layout.positions[index_a]
			var b: Vector3i = layout.positions[index_b]
			if a.z != b.z:
				continue  # Unterschiedliche Ebenen koennen nicht ueberlappen.
			if LayoutData.ueberlappend(a, b):
				errors.append("Steine " + str(index_a) + " " + str(a) + " und " + str(index_b) + " " + str(b) + " ueberlappen sich auf Ebene " + str(a.z) + ".")

## Ein Stein auf Ebene 1 oder hoeher braucht Auflage: auf der Ebene
## darunter muss mindestens EIN Stein liegen, mit dem er ueberlappt
## (T13, Regel 5 in docs/spec/04_datenmodelle.md). Halbversetzt ist
## erlaubt: der Stein muss nicht exakt auf einem einzigen Stein
## sitzen. Nur wenn gar kein Stein der unteren Ebene ueberlappt,
## schwebt er.
static func _pruefe_schwebende_steine(layout: LayoutData, errors: Array[String]) -> void:
	# Schneller Zugriff: welche Positionen existieren auf Ebene z?
	var ebenen: Dictionary = {}  # z -> Liste der Positionen auf dieser Ebene
	for position: Vector3i in layout.positions:
		if not ebenen.has(position.z):
			ebenen[position.z] = []
		ebenen[position.z].append(position)
	for position: Vector3i in layout.positions:
		if position.z == 0:
			continue  # Ebene 0 liegt auf dem Tisch, kann nicht schweben.
		var unter_ebene: Array = ebenen.get(position.z - 1, [])
		# Auflage gesucht: IRGENDEIN Stein der unteren Ebene, mit dem
		# der Stein ueberlappt (z. B. (1,1,1) auf (0,0,0): Abstand
		# 1 in x und y -> ueberlappt, also erlaubt).
		var hat_auflage: bool = false
		for kandidat: Vector3i in unter_ebene:
			if LayoutData.ueberlappend(position, kandidat):
				hat_auflage = true
				break
		if not hat_auflage:
			errors.append("Stein an " + str(position) + " schwebt: auf Ebene " + str(position.z - 1) + " liegt kein Stein, mit dem er ueberlappt.")