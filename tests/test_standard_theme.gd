## test_standard_theme.gd
##
## Zweck: Prüft das fertige Standard-Theme (Aufgabe T29) auf der Festplatte:
##        1. Es gibt genau 42 PNG-Dateien in Themes/Standard/, eine je
##           Steinart, mit exakt dem Namen der Steinart (klein geschrieben).
##        2. Jedes Bild ist genau 256x352 Pixel groß.
##        3. Die vier Ecken jedes Bildes sind transparent (abgerundete Ecken).
##        4. theme.json existiert und enthält den Anzeigename "Standard".
##        Warum Datei-Prüfung im automatischen Test: Die Akzeptanzkriterien
##        von T29 nennen "Anzahl und Größe" ausdrücklich als Automatik-Teil.
##        Die Bilder werden HIER nur gelesen, nichts wird geschrieben.
## Zusammenspiel: Die Dateien erzeugt tools/generate_standard_theme.gd.
##        Die Liste der 42 Steinarten kommt aus TileKinds (T09). Der
##        Test-Runner tests/run_tests.gd findet diese Datei automatisch.
##        Spätere Aufgaben (T30 ThemeScanner, T31 ThemeLoader) prüfen
##        dieselben Dateien noch einmal aus ihrer eigenen Perspektive.
## Wo ändere ich was?:
##   - Steinart kommt dazu/verschwindet: TileKinds anpassen; der Test
##     rechnet die erwartete Dateiliste automatisch nach.
##   - Bildgröße soll sich ändern: zuerst hier (und in phase_4_themes.md),
##     dann die Konstanten im Generator.
extends TestBase

## Der Theme-Ordner (res:// = Projekt-Root; Themes/Standard ist im Repo).
const THEME_ORDNER := "res://Themes/Standard/"

## Erwartete Bildgröße aus docs/spec/phase_4_themes.md (T29).
const ERWARTETE_BREITE := 256
const ERWARTETE_HOEHE := 352


## Akzeptanz: Genau 42 PNG-Dateien, eine je Steinart, Namen exakt gleich
## (klein geschrieben), keine Extrodateien und keine Tippfehler.
func test_42_stein_dateien_existieren() -> void:
	var erwartete_dateien: Array[String] = []
	for art: StringName in TileKinds.all_kinds():
		erwartete_dateien.append(THEME_ORDNER + String(art) + ".png")

	# Was tatsächlich im Ordner liegt (nur .png-Dateien, ohne Unterverzeichnisse).
	var gefundene_dateien: Array[String] = []
	var ordner := DirAccess.open(THEME_ORDNER)
	assert_true(ordner != null, "Theme-Ordner fehlt: " + THEME_ORDNER)
	if ordner == null:
		return
	ordner.list_dir_begin()
	var dateiname: String = ordner.get_next()
	while dateiname != "":
		if not ordner.current_is_dir() and dateiname.ends_with(".png"):
			gefundene_dateien.append(THEME_ORDNER + dateiname)
		dateiname = ordner.get_next()
	ordner.list_dir_end()

	assert_eq(gefundene_dateien.size(), 42,
		"Themes/Standard muss genau 42 PNG-Dateien enthalten")

	# Jede erwartete Datei muss vorhanden sein (fängt Tippfehler wie
	# "Circle_1.png" oder fehlende Arten).
	for datei: String in erwartete_dateien:
		assert_true(gefundene_dateien.has(datei),
			"Stein-Datei fehlt: " + datei)

	# Und umgekehrt: Jede gefundene Datei muss erwartet sein (fängt
	# Extrodateien wie "test.png").
	for datei: String in gefundene_dateien:
		assert_true(erwartete_dateien.has(datei),
			"Unerwartete Datei im Theme-Ordner: " + datei)


## Akzeptanz: Jedes der 42 Bilder ist genau 256x352 Pixel und hat
## transparenten Hintergrund in den Ecken (abgerundete Ecken).
func test_bilder_haben_richtige_groesse_und_transparente_ecken() -> void:
	for art: StringName in TileKinds.all_kinds():
		var pfad: String = THEME_ORDNER + String(art) + ".png"
		if not FileAccess.file_exists(pfad):
			# Der Datei-Test oben meldet das schon; hier überspringen.
			continue

		# Laden ueber Byte-Puffer statt Image.load_from_file(): Liegen neben
		# den PNG-Dateien .import-Dateien (der Editor erzeugt sie automatisch),
		# leitet load_from_file() den Weg ueber den ResourceLoader ein, was in
		# headless-Betrieb mit einer Warnung und einem Absturz endet. Bytes
		# lesen + aus Puffer dekodieren funktioniert dagegen ueberall: im
		# Editor, in den Tests und im spaeteren exportierten Spiel.
		var bild := Image.new()
		var fehler: int = bild.load_png_from_buffer(FileAccess.get_file_as_bytes(pfad))
		assert_eq(fehler, OK, "Bild konnte nicht dekodiert werden: " + pfad)
		if fehler != OK:
			continue

		assert_eq(bild.get_width(), ERWARTETE_BREITE,
			"Breite falsch bei " + pfad)
		assert_eq(bild.get_height(), ERWARTETE_HOEHE,
			"Höhe falsch bei " + pfad)

		# Alle vier Ecken müssen transparent sein (Alpha 0). Sonst wären
		# die Ecken nicht abgerundet und die Steine hätten eckige Schatten.
		var ecken: Array[Vector2i] = [
			Vector2i(0, 0),
			Vector2i(ERWARTETE_BREITE - 1, 0),
			Vector2i(0, ERWARTETE_HOEHE - 1),
			Vector2i(ERWARTETE_BREITE - 1, ERWARTETE_HOEHE - 1),
		]
		for ecke: Vector2i in ecken:
			var farbe: Color = bild.get_pixel(ecke.x, ecke.y)
			assert_eq(farbe.a, 0.0,
				"Ecke nicht transparent bei " + pfad + " bei " + str(ecke))


## Akzeptanz: theme.json mit dem Anzeigename "Standard" (Schema aus
## docs/spec/04_datenmodelle.md, "Theme-Namensschema": display_name).
func test_theme_json_hat_anzeigename() -> void:
	var pfad: String = THEME_ORDNER + "theme.json"
	assert_true(FileAccess.file_exists(pfad), "theme.json fehlt im Theme-Ordner")
	if not FileAccess.file_exists(pfad):
		return

	var datei := FileAccess.open(pfad, FileAccess.READ)
	assert_true(datei != null, "theme.json kann nicht gelesen werden")
	if datei == null:
		return
	var inhalt: Dictionary = JSON.parse_string(datei.get_as_text())
	datei.close()

	assert_true(inhalt is Dictionary, "theme.json ist kein gültiges JSON-Objekt")
	if not (inhalt is Dictionary):
		return
	assert_eq(inhalt.get("display_name"), "Standard",
		"theme.json muss display_name 'Standard' enthalten")