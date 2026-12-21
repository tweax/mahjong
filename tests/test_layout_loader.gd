## test_layout_loader.gd
##
## Zweck: Tests für das Laden und Validieren von Layout-Dateien
##        (Aufgabe T12). Geprüft werden die Klassen LayoutData und
##        LayoutLoader: gueltiges Layout, kaputtes JSON, falsche
##        Version, ungerade Steinanzahl, Ueberlappung, schwebende
##        Steine, Werte ausserhalb des Rasters und Lesen aus einer
##        Datei.
## Zusammenspiel: Der Test-Runner (tests/run_tests.gd) findet diese
##        Datei ueber den Namen "test_*.gd". Getestet wird
##        scripts/logic/layout_loader.gd, das auf scripts/logic/
##        layout_data.gd (die Daten eines Layouts) aufbaut. Die
##        Regeln kommen aus docs/spec/04_datenmodelle.md (Abschnitt
##        "Layout-Datei").
## Wo aendere ich was?:
##   - Neue Validierungsregel: zuerst hier einen Test mit passendem
##     Inline-JSON ergaenzen, dann die Regel in
##     scripts/logic/layout_loader.gd (Funktion validate oder eine
##     der _check_-Hilfsfunktionen).
##   - Test-Layouts andern: die JSON-Konstanten unten anpassen.
## Lernhinweise:
##   - """ ... """ schreibt einen Text ueber mehrere Zeilen am Stueck.
##     Layout-Dateien sind JSON-Text, deshalb passen Inline-JSON-
##     strings perfekt fuer Tests: jedes Test-Layout steht direkt im
##     Test und muss nicht als Datei angelegt werden.
##   - JSON.stringify() rechnet ein Dictionary in JSON-Text um. Hier
##     wird es nur fuer Sonderfaelle benutzt, bei denen sich Text
##     zusammenklicken leichter lesbar ist.
extends TestBase

# --- Die Test-Layouts als Inline-JSON-Texte -------------------------------

# Ein gueltiges Mini-Layout mit 6 Steinen:
#   Ebene 0: (0,0), (2,0), (0,2), (2,2)
#   Ebene 1: (0,0,1) liegt auf (0,0,0), (2,0,1) liegt auf (2,0,0)
# 6 Steine ist gerade, alles liegt im Raster 6 x 4, nichts ueberlappt.
const JSON_OK: String = """{
  "format_version": 1,
  "id": "test_mini",
  "name": "Mini Test",
  "grid": { "cols": 6, "rows": 4 },
  "tiles": [ [0, 0, 0], [2, 0, 0], [0, 2, 0], [2, 2, 0], [0, 0, 1], [2, 0, 1] ]
}"""

# Falsche Version: unterstuetzt ist nur Version 1 (siehe docs/spec/04).
const JSON_FALSCHE_VERSION: String = """{ "format_version": 2, "id": "x", "name": "X", "grid": { "cols": 4, "rows": 4 }, "tiles": [ [0, 0, 0], [2, 0, 0] ] }"""

# Ungerade Steinanzahl (3 Steine): ein Brett kann so nie komplett
# abgeraeumt werden, weil Steine immer paarweise verschwinden.
const JSON_UNGERADE: String = """{ "format_version": 1, "id": "ungerade", "name": "Ungerade", "grid": { "cols": 8, "rows": 4 }, "tiles": [ [0, 0, 0], [2, 0, 0], [4, 0, 0] ] }"""

# Zwei Steine ueberlappen sich: (0,0,0) und (1,0,0) liegen auf derselben
# Ebene zu nah beieinander (Abstand x = 1, erlaubt ist nur 2 oder mehr).
const JSON_UEBERLAPPUNG: String = """{ "format_version": 1, "id": "ueberlappung", "name": "Ueberlappung", "grid": { "cols": 8, "rows": 4 }, "tiles": [ [0, 0, 0], [1, 0, 0], [4, 0, 0], [6, 0, 0] ] }"""

# Schwebender Stein: (4,0,1) hat auf Ebene 0 keinen Stein unter sich
# (es gibt nur Steine bei x = 0, 2 und (2,2)).
const JSON_SCHWEBEND: String = """{ "format_version": 1, "id": "schwebend", "name": "Schwebend", "grid": { "cols": 8, "rows": 4 }, "tiles": [ [0, 0, 0], [2, 0, 0], [2, 2, 0], [4, 0, 1] ] }"""

# Dasselbe wie JSON_SCHWEBEND, aber (0,0,1) hat jetzt Auflage durch
# (0,0,0): dieses Layout ist gueltig. Der Gegencheck zum Test oben.
const JSON_SCHWEBEND_MIT_AUFLAGE: String = """{ "format_version": 1, "id": "auflage", "name": "Auflage", "grid": { "cols": 8, "rows": 4 }, "tiles": [ [0, 0, 0], [2, 0, 0], [2, 2, 0], [0, 0, 1], [4, 2, 0], [6, 2, 0] ] }"""
# (T13) Halbversetzter Stein: (1,1,1) steht NICHT auf exakt einem Stein,
# sondern halb versetzt auf vier Steinen der Ebene darunter ((0,0), (2,0),
# (0,2), (2,2)). Das ist erlaubt: als Auflage zaehlt jede Ueberlappung
# (abs(dx) < 2 und abs(dy) < 2), genau wie das obere Stein-Paar des
# Turtles (13,7,4). Siehe Regel 5 in docs/spec/04_datenmodelle.md.
const JSON_HALBVERSATZ: String = """{ "format_version": 1, "id": "halbversatz", "name": "Halbversatz", "grid": { "cols": 8, "rows": 4 }, "tiles": [ [0, 0, 0], [2, 0, 0], [0, 2, 0], [2, 2, 0], [4, 0, 0], [1, 1, 1] ] }"""

# (T13) Nur Kantenkontakt: (2,0,1) liegt neben (0,0,0) mit genau
# 2 Halbfeldern Abstand. Das ist KEINE Ueberlappung (noetig ist
# abs(dx) < 2), der Stein schwebt also und muss abgelehnt werden.
const JSON_KANTE: String = """{ "format_version": 1, "id": "kante", "name": "Kante", "grid": { "cols": 8, "rows": 4 }, "tiles": [ [0, 0, 0], [2, 0, 1] ] }"""

# Ein Stein liegt ausserhalb des Rasters: (3,0,0) mit cols = 4 waere
# bis (5,...) gross, aber das Raster endet bei Spalte 3.
const JSON_AUSERHALB: String = """{ "format_version": 1, "id": "auserhalb", "name": "Ausserhalb", "grid": { "cols": 4, "rows": 4 }, "tiles": [ [0, 0, 0], [3, 0, 0] ] }"""

# Ein Stein hat eine negative Koordinate: Positionen hinter dem
# Rand sind nicht erlaubt.
const JSON_NEGATIV: String = """{ "format_version": 1, "id": "negativ", "name": "Negativ", "grid": { "cols": 8, "rows": 4 }, "tiles": [ [-2, 0, 0], [0, 0, 0] ] }"""

# Koordinaten mit Nachkommateil (0.5): erlaubt sind nur ganze Zahlen.
const JSON_NICHT_GANZ: String = """{ "format_version": 1, "id": "nichtganz", "name": "Nicht Ganz", "grid": { "cols": 8, "rows": 4 }, "tiles": [ [0.5, 0, 0], [2, 0, 0] ] }"""

# Grossbuchstabe in der id: erlaubt sind nur a-z, 0-9 und Unterstrich.
const JSON_ID_GROSS: String = """{ "format_version": 1, "id": "Test_Mini", "name": "Test", "grid": { "cols": 8, "rows": 4 }, "tiles": [ [0, 0, 0], [2, 0, 0] ] }"""

# "tiles" ist keine Liste, sondern eine Tabelle: strukturell kaputt.
const JSON_TILES_KEINE_LISTE: String = """{ "format_version": 1, "id": "kaputt", "name": "Kaputt", "grid": { "cols": 8, "rows": 4 }, "tiles": { "x": 0 } }"""

# Das Feld "tiles" fehlt komplett.
const JSON_OHNE_TILES: String = """{ "format_version": 1, "id": "x", "name": "X", "grid": { "cols": 4, "rows": 4 } }"""

# --- Hilfsfunktionen ------------------------------------------------------

## Prueft, ob mindestens eine Fehlermeldung das Wort "suchtext" enthaelt.
## So koennen Tests gezielt eine bestimmte Regel pruefen, ohne die
## exakte Wortstellung der Fehlermeldung festzuschreiben.
func _hat_fehler_mit(errors: Array[String], suchtext: String, testname: String) -> void:
	var gefunden: bool = false
	for meldung: String in errors:
		if meldung.find(suchtext) != -1:
			gefunden = true
	if not gefunden:
		failures.append(testname + ": keine Fehlermeldung mit \"" + suchtext + "\" (alle: " + str(errors) + ")")

# --- Tests: gueltiges Layout ----------------------------------------------

## Ein komplett gueltiges Layout wird gelesen und darf keine
## Validierungs-Fehler haben.
func test_gueltiges_layout() -> void:
	# Schritt 1: JSON-Text parsen.
	var layout: LayoutData = LayoutLoader.parse(JSON_OK)
	assert_true(layout != null, "Ein gueltiges Layout muss geladen werden (Fehler: " + LayoutLoader.last_error + ")")
	if layout == null:
		return
	# Schritt 2: Alle Werte muessen aus dem JSON uebernommen sein.
	assert_eq(LayoutLoader.last_error, "", "Bei Erfolg darf kein Fehler gespeichert sein")
	assert_eq(layout.id, "test_mini", "id muss aus dem JSON kommen")
	assert_eq(layout.display_name, "Mini Test", "Anzeigename muss aus dem JSON kommen")
	assert_eq(layout.cols, 6, "Rasterbreite muss aus dem JSON kommen")
	assert_eq(layout.rows, 4, "Rasterhoehe muss aus dem JSON kommen")
	assert_eq(layout.positions.size(), 6, "Alle 6 Steinpositionen muessen uebernommen werden")
	var erster_stein: Vector3i = layout.positions[0]
	assert_eq(erster_stein, Vector3i(0, 0, 0), "Der erste Stein muss an (0,0,0) stehen")
	# Schritt 3: Validierung findet keine Fehler.
	var errors: Array[String] = LayoutLoader.validate(layout)
	assert_eq(errors.size(), 0, "Gueltiges Layout darf keine Validierungs-Fehler haben: " + str(errors))

## (T13) Ein halbversetzter Stein ist gueltig: (1,1,1) ueberlappt
## vier Steine der Ebene darunter, auch wenn kein Stein direkt unter
## ihm steht. So liegt z. B. das obere Stein-Paar des Turtles.
func test_halbversetzter_stein_ist_gueltig() -> void:
	var layout: LayoutData = LayoutLoader.parse(JSON_HALBVERSATZ)
	assert_true(layout != null, "Halbversatz-Layout muss geladen werden (Fehler: " + LayoutLoader.last_error + ")")
	if layout == null:
		return
	var errors: Array[String] = LayoutLoader.validate(layout)
	assert_eq(errors.size(), 0, "Halbversetzter Stein mit vier Auflage-Steinen ist gueltig: " + str(errors))

## (T13) Kantenkontakt ist keine Auflage: (2,0,1) liegt mit genau
## 2 Halbfeldern Abstand an (0,0,0) vorbei. Das ist keine
## Ueberlappung, der Stein schwebt und wird abgelehnt.
func test_stein_nur_an_kante_wird_abgelehnt() -> void:
	var layout: LayoutData = LayoutLoader.parse(JSON_KANTE)
	assert_true(layout != null, "Kanten-Layout ist strukturell lesbar (Fehler: " + LayoutLoader.last_error + ")")
	if layout == null:
		return
	var errors: Array[String] = LayoutLoader.validate(layout)
	_hat_fehler_mit(errors, "schwebt", "test_stein_nur_an_kante_wird_abgelehnt")

## Ein Stein auf Ebene 1 mit Auflage darunter ist erlaubt.
func test_stein_mit_auflage_ist_gueltig() -> void:
	# (0,0,1) liegt auf (0,0,0): das ist kein Schweben.
	var layout: LayoutData = LayoutLoader.parse(JSON_SCHWEBEND_MIT_AUFLAGE)
	assert_true(layout != null, "Layout mit Auflage muss geladen werden (Fehler: " + LayoutLoader.last_error + ")")
	if layout == null:
		return
	var errors: Array[String] = LayoutLoader.validate(layout)
	assert_eq(errors.size(), 0, "Stein mit Auflage ist gueltig: " + str(errors))

# --- Tests: kaputtes oder falsches JSON ------------------------------------

## Kaputter JSON-Text und leerer Text: parse liefert null und haelt
## eine Fehlermeldung bereit.
func test_kaputtes_json() -> void:
	var layout: LayoutData = LayoutLoader.parse("{ das ist kaputt")
	assert_true(layout == null, "Kaputtes JSON muss null liefern")
	assert_true(LayoutLoader.last_error != "", "Kaputtes JSON muss eine Fehlermeldung hinterlassen")
	var leeres_layout: LayoutData = LayoutLoader.parse("")
	assert_true(leeres_layout == null, "Leerer Text muss null liefern")
	assert_true(LayoutLoader.last_error != "", "Leerer Text muss eine Fehlermeldung hinterlassen")

## Eine unbekannte format_version wird abgelehnt (unterstuetzt ist 1).
func test_falsche_format_version() -> void:
	var layout: LayoutData = LayoutLoader.parse(JSON_FALSCHE_VERSION)
	assert_true(layout == null, "Version 2 wird nicht unterstuetzt: parse muss null liefern")
	assert_true(LayoutLoader.last_error.find("format_version") != -1, "Fehlermeldung muss das Feld \"format_version\" erwaehnen")

## Das Feld "tiles" fehlt: parse lehnt ab.
func test_fehlendes_feld_tiles() -> void:
	var layout: LayoutData = LayoutLoader.parse(JSON_OHNE_TILES)
	assert_true(layout == null, "Ohne \"tiles\" muss parse null liefern")
	assert_true(LayoutLoader.last_error.find("tiles") != -1, "Fehlermeldung muss das fehlende Feld \"tiles\" nennen")

## "tiles" ist keine Liste: parse lehnt ab.
func test_tiles_keine_liste() -> void:
	var layout: LayoutData = LayoutLoader.parse(JSON_TILES_KEINE_LISTE)
	assert_true(layout == null, "\"tiles\" als Tabelle muss parse null liefern")
	assert_true(LayoutLoader.last_error != "", "Auch das muss eine Fehlermeldung geben")

## Koordinaten mit Nachkommateil (0.5) sind keine ganzen Zahlen.
func test_koordinaten_muss_ganz_sein() -> void:
	var layout: LayoutData = LayoutLoader.parse(JSON_NICHT_GANZ)
	assert_true(layout == null, "0.5 ist keine ganze Zahl: parse muss null liefern")
	assert_true(LayoutLoader.last_error != "", "Auch das muss eine Fehlermeldung geben")

# --- Tests: Spielregeln der Validierung ------------------------------------

## 3 Steine: ungerade Anzahl, das Brett liesse sich nie abraeumen.
func test_ungerade_steinanzahl() -> void:
	var layout: LayoutData = LayoutLoader.parse(JSON_UNGERADE)
	assert_true(layout != null, "3 Steine sind strukturell ein lesbares Layout")
	if layout == null:
		return
	var errors: Array[String] = LayoutLoader.validate(layout)
	_hat_fehler_mit(errors, "ungerade", "test_ungerade_steinanzahl")

## Zwei Steine auf derselben Ebene zu nah beieinander: Ueberlappung.
func test_ueberlappung() -> void:
	var layout: LayoutData = LayoutLoader.parse(JSON_UEBERLAPPUNG)
	assert_true(layout != null, "Ueberlappung ist strukturell lesbar (Fehler: " + LayoutLoader.last_error + ")")
	if layout == null:
		return
	var errors: Array[String] = LayoutLoader.validate(layout)
	_hat_fehler_mit(errors, "ueberlappen", "test_ueberlappung")

## Ein Stein ohne Auflage darunter schwebt und wird gemeldet.
## (T13-Hinweis: "ohne Auflage" heisst jetzt "ohne Ueberlappung mit
## einem Stein der Ebene darunter". Hier liegt unter (4,0,1) nur
## (2,0,0) mit genau 2 Halbfeldern Abstand daneben: keine
## Ueberlappung, also schwebt der Stein weiter.)
func test_schwebender_stein() -> void:
	var layout: LayoutData = LayoutLoader.parse(JSON_SCHWEBEND)
	assert_true(layout != null, "Schweben ist strukturell lesbar (Fehler: " + LayoutLoader.last_error + ")")
	if layout == null:
		return
	var errors: Array[String] = LayoutLoader.validate(layout)
	_hat_fehler_mit(errors, "schwebt", "test_schwebender_stein")

## Ein Stein ausserhalb des Rasters und ein Stein mit negativer
## Position werden beide gemeldet.
func test_position_ausserhalb_oder_negativ() -> void:
	var ausserhalb: LayoutData = LayoutLoader.parse(JSON_AUSERHALB)
	assert_true(ausserhalb != null, "Ausserhalb-Layout ist strukturell lesbar")
	if ausserhalb != null:
		var errors: Array[String] = LayoutLoader.validate(ausserhalb)
		_hat_fehler_mit(errors, "ausserhalb", "test_position_ausserhalb_oder_negativ")
	var negativ: LayoutData = LayoutLoader.parse(JSON_NEGATIV)
	assert_true(negativ != null, "Negativ-Layout ist strukturell lesbar")
	if negativ != null:
		var errors_negativ: Array[String] = LayoutLoader.validate(negativ)
		_hat_fehler_mit(errors_negativ, "negativ", "test_position_ausserhalb_oder_negativ")

## Die id darf nur Kleinbuchstaben, Ziffern und Unterstriche haben.
func test_id_muss_klein_geschrieben_sein() -> void:
	var layout: LayoutData = LayoutLoader.parse(JSON_ID_GROSS)
	assert_true(layout != null, "id mit Grossbuchstaben ist strukturell lesbar")
	if layout == null:
		return
	var errors: Array[String] = LayoutLoader.validate(layout)
	_hat_fehler_mit(errors, "id", "test_id_muss_klein_geschrieben_sein")

## Ein Layout ganz ohne Steine: lesen geht, aber validate meldet es.
func test_leere_steinliste() -> void:
	var json_leer: String = """{ "format_version": 1, "id": "leer", "name": "Leer", "grid": { "cols": 4, "rows": 4 }, "tiles": [] }"""
	var layout: LayoutData = LayoutLoader.parse(json_leer)
	assert_true(layout != null, "Leere Steinliste ist lesbar (Fehler: " + LayoutLoader.last_error + ")")
	if layout == null:
		return
	var errors: Array[String] = LayoutLoader.validate(layout)
	_hat_fehler_mit(errors, "keine Steine", "test_leere_steinliste")

# --- Test: Laden aus einer Datei -------------------------------------------

## load_from_file liest eine JSON-Datei vom Speicher und parst sie.
## Eine fehlende Datei liefert null plus Fehlermeldung.
func test_load_from_file() -> void:
	# Schritt 1: Eine Test-Datei unter user:// anlegen (Write-Ordner
	# der Engine, wird nicht mit ins Repository genommen).
	var datei_pfad: String = "user://test_layout_loader_tmp.json"
	var datei := FileAccess.open(datei_pfad, FileAccess.WRITE)
	assert_true(datei != null, "Test-Datei laesst sich anlegen")
	if datei == null:
		return
	datei.store_string(JSON_OK)
	datei.close()
	# Schritt 2: Ueber den Datei-Pfad laden muss dasselbe herauskommen.
	var layout: LayoutData = LayoutLoader.load_from_file(datei_pfad)
	assert_true(layout != null, "load_from_file muss die Datei lesen (Fehler: " + LayoutLoader.last_error + ")")
	if layout != null:
		assert_eq(layout.id, "test_mini", "Die Datei muss dieselben Daten wie JSON_OK ergeben")
	# Schritt 3: Aufraeumen und pruefen, dass eine fehlende Datei null liefert.
	DirAccess.remove_absolute(datei_pfad)
	var fehlt: LayoutData = LayoutLoader.load_from_file("user://gibt_es_nicht.json")
	assert_true(fehlt == null, "Eine fehlende Datei muss null liefern")
	assert_true(LayoutLoader.last_error != "", "Auch das muss eine Fehlermeldung geben")

