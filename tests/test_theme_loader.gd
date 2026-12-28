## test_theme_loader.gd
##
## Zweck: Prueft den ThemeLoader (Aufgabe T31): Das Standard-Theme liefert
##        42 Texturen in der erwarteten Groesse; ein defektes oder fehlendes
##        Bild fuehrt zu einem LEEREN Ergebnis (plus Warnung, kein Absturz);
##        ein abweichendes Seitenverhaeltnis ist nur eine Warnung und laedt
##        die Texturen trotzdem.
##        Warum eigene Test-Ordner unter user://: Das echte Themes/Standard
##        soll von Tests nicht veraendert werden; user:// ist das
##        beschreibbare Benutzerverzeichnis ausserhalb des Projekts.
## Zusammenspiel: Der Loader liest TileKinds (T09) fuer die 42 erwarteten
##        Dateinamen und vergleicht das Seitenverhaeltnis mit
##        GameConfig.TILE_SIZE. Der Runner tests/run_tests.gd findet diese
##        Datei automatisch.
## Wo ändere ich was?:
##   - Neue Lade-Regel (z. B. weitere Pruefung pro Bild): zuerst hier eine
##     test_-Funktion schreiben, dann scripts/themes/theme_loader.gd
##     anpassen.
## Lernhinweise:
##   - Image.load_png_from_buffer() dekodiert PNG-Bytes; ein Unrat-Puffer
##     liefert einen Fehlercode zurueck, statt zu crashen.
##   - FileAccess.get_file_as_bytes(pfad) liest eine Datei komplett als
##     PackedByteArray (siehe auch die Notiz in docs/spec/04, T30).
extends TestBase

## Wurzel fuer die Test-Themes dieses Tests (beschreibbar, ausserhalb des
## Projekts; wird vor und nach jedem Test geleert).
const TEST_WURZEL := "user://test_themes/loader/"

## Pfad zum echten Standard-Theme im Projekt (Ersatzquelle fuer die Kopien).
const STANDARD_PFAD := "res://Themes/Standard/"


func test_standard_theme_liefert_42_texturen() -> void:
	var info := _info_fuer("Standard", STANDARD_PFAD)

	var texturen := ThemeLoader.load_textures(info)

	assert_eq(texturen.size(), 42, \
			"Standard-Theme muss genau 42 Texturen liefern")
	for art: StringName in TileKinds.all_kinds():
		assert_true(texturen.has(art), \
				"Textur fehlt fuer Steinart: " + str(art))
		if not texturen.has(art):
			continue
		var textur: Variant = texturen[art]
		assert_true(textur is Texture2D, \
				"Wert ist keine Texture2D: " + str(art))
		if textur is Texture2D:
			# get_size() liefert Vector2 (Fluss), nicht Vector2i.
			assert_eq((textur as Texture2D).get_size(), Vector2(256, 352), \
					"Falsche Bildgroesse fuer " + str(art))


func test_defektes_bild_liefert_leeres_ergebnis() -> void:
	_verzeichnis_leeren()
	var pfad := _theme_kopieren("Defekt")

	# Ein Bild in der MITTE der Liste durch Unrat ersetzen: Der Loader darf
	# nicht schon am ersten oder letzten Bild scheitern, sondern muss den
	# Dekodierfehler an dieser Stelle bemerken und alles verwerfen.
	var art := String(TileKinds.all_kinds()[20])
	_schreibe_rohdatei(pfad.path_join(art + ".png"), \
			"Das ist kein PNG, nur Text zum Thueringen.")

	var texturen := ThemeLoader.load_textures(_info_fuer("Defekt", pfad))
	assert_true(texturen.is_empty(), \
			"Defektes Bild => leeres Dictionary (erwartet leer)")

	_verzeichnis_leeren()


func test_fehlendes_bild_liefert_leeres_ergebnis() -> void:
	_verzeichnis_leeren()
	var pfad := _theme_kopieren("Lochig")

	var art := String(TileKinds.all_kinds()[0])
	assert_eq(DirAccess.remove_absolute(pfad.path_join(art + ".png")), \
			OK, "Testbild laesst sich nicht loeschen")

	var texturen := ThemeLoader.load_textures(_info_fuer("Lochig", pfad))
	assert_true(texturen.is_empty(), \
			"Fehlendes Bild => leeres Dictionary (erwartet leer)")

	_verzeichnis_leeren()


func test_abweichendes_seitenverhaeltnis_liefert_trotzdem_texturen() -> void:
	_verzeichnis_leeren()
	var pfad := TEST_WURZEL.path_join("FalschesVerhaeltnis")
	assert_eq(DirAccess.make_dir_recursive_absolute(pfad), OK, \
			"Ordner laesst sich nicht anlegen: " + pfad)

	# 42 Bilder mit falschem Seitenverhaeltnis (128x256 statt 8:11 wie
	# GameConfig.TILE_SIZE). Das ist NUR eine Warnung: Die Texturen müssen
	# trotzdem geladen werden, damit das Spiel lauffaehig bleibt.
	for art: StringName in TileKinds.all_kinds():
		var bild := Image.create(128, 256, false, Image.FORMAT_RGBA8)
		bild.fill(Color(0.8, 0.7, 0.5))
		assert_eq(bild.save_png(pfad.path_join(String(art) + ".png")), OK, \
				"Testbild laesst sich nicht speichern: " + str(art))

	var texturen := ThemeLoader.load_textures(_info_fuer("FalschesVerhaeltnis", pfad))
	assert_eq(texturen.size(), 42, \
			"Abweichendes Seitenverhaeltnis ist nur eine Warnung")
	for art: StringName in TileKinds.all_kinds():
		if not texturen.has(art):
			continue
		var textur: Variant = texturen[art]
		if textur is Texture2D:
			# get_size() liefert Vector2 (Fluss), nicht Vector2i.
			assert_eq((textur as Texture2D).get_size(), Vector2(128, 256), \
					"Textur muss das gespeicherte Bild sein: " + str(art))

	_verzeichnis_leeren()


func test_load_background_liefert_textur_fuer_vorhandenes_bild() -> void:
	# Geprueft: Ein echtes background.png ergibt eine Texture2D in der
	# gespeicherten Bildgroesse. Warum: Das ist der Erfolgsfall von K31 –
	# die Spaetere Anzeige (Teil 2) braucht eine nutzbare Textur.
	_verzeichnis_leeren()
	var pfad := TEST_WURZEL.path_join("MitHintergrund")
	assert_eq(DirAccess.make_dir_recursive_absolute(pfad), OK, \
			"Ordner laesst sich nicht anlegen: " + pfad)
	var bild := Image.create(64, 32, false, Image.FORMAT_RGBA8)
	bild.fill(Color(0.2, 0.4, 0.1))
	assert_eq(bild.save_png(pfad.path_join("background.png")), OK, \
			"Testbild laesst sich nicht speichern")

	var textur := ThemeLoader.load_background(_info_fuer("MitHintergrund", pfad))
	assert_true(textur is Texture2D, "Vorhandenes Bild => Textur (war null)")
	if textur is Texture2D:
		# get_size() liefert Vector2 (Fluss), nicht Vector2i.
		assert_eq((textur as Texture2D).get_size(), Vector2(64, 32), \
				"Textur muss das gespeicherte Bild sein")

	_verzeichnis_leeren()


func test_load_background_liefert_null_fuer_fehlendes_bild() -> void:
	# Geprueft: Ohne background.png gibt load_background() null zurueck –
	# ohne Absturz. Warum: Das Feld ist OPTIONAL (AK K31); Teil 2 faellt
	# dann auf Farbe oder Standardverlauf zurueck.
	_verzeichnis_leeren()
	var pfad := TEST_WURZEL.path_join("OhneBild")
	assert_eq(DirAccess.make_dir_recursive_absolute(pfad), OK, \
			"Ordner laesst sich nicht anlegen: " + pfad)

	var textur := ThemeLoader.load_background(_info_fuer("OhneBild", pfad))
	assert_true(textur == null, \
			"Fehlendes background.png => null (erwartet null)")

	_verzeichnis_leeren()


func test_load_background_liefert_null_fuer_defektes_bild() -> void:
	# Geprueft: Ein defektes background.png (kein PNG) ergibt null plus
	# Warnung, statt zu crashen. Warum: Ein kaputtes Bild darf das Spiel
	# nicht mitreiszen; der Hinweis per push_warning ist der Debug-Weg.
	_verzeichnis_leeren()
	var pfad := TEST_WURZEL.path_join("DefektesBild")
	assert_eq(DirAccess.make_dir_recursive_absolute(pfad), OK, \
			"Ordner laesst sich nicht anlegen: " + pfad)
	_schreibe_rohdatei(pfad.path_join("background.png"), \
			"Das ist kein PNG, nur Text zum Thueringen.")

	var textur := ThemeLoader.load_background(_info_fuer("DefektesBild", pfad))
	assert_true(textur == null, \
			"Defektes background.png => null (erwartet null)")

	_verzeichnis_leeren()


func test_verlaufs_textur_zwei_farben_erzeugen_verlauf() -> void:
	# Geprueft: create_gradient_texture() erzeugt aus zwei Farben einen
	# senkrechten Verlauf: oben Farbe A, unten Farbe B. Warum: Zwei
	# Hex-Farben in theme.json sollen genau diesen Verlauf ergeben (AK K31).
	var textur := ThemeLoader.create_gradient_texture(Color.RED, Color.BLUE)
	assert_true(textur is Texture2D, "Verlaufs-Textur ist keine Texture2D")
	if not textur is Texture2D:
		return
	var bild := (textur as Texture2D).get_image()
	# Image.get_size() liefert Vector2i (nicht Vector2 wie Texture2D).
	assert_eq(bild.get_size(), Vector2i(ThemeLoader.VERLAUF_BREITE, \
			ThemeLoader.VERLAUF_HOEHE), "Falsche Verlaufs-Groesse")
	# Oberste und unterste Pixelzeile muessen den Randfarben entsprechen.
	var oben: Color = bild.get_pixel(0, 0)
	var unten: Color = bild.get_pixel(0, bild.get_height() - 1)
	assert_true(oben.is_equal_approx(Color.RED), \
			"Oberste Zeile ist die obere Farbe: " + str(oben))
	assert_true(unten.is_equal_approx(Color.BLUE), \
			"Unterste Zeile ist die untere Farbe: " + str(unten))

## ---------- Helfer (keine Tests) ----------


## Baut eine ThemeInfo fuer einen gegebenen Ordnerpfad. Der Loader braucht
## nur den Pfad; id und display_name sind fuer diesen Test egal.
func _info_fuer(theme_id: String, theme_pfad: String) -> ThemeInfo:
	var info := ThemeInfo.new()
	info.id = theme_id
	info.path = theme_pfad
	if not info.path.ends_with("/"):
		info.path += "/"
	return info


## Kopiert alle 42 Stein-PNGs (und theme.json) aus dem echten Standard-Theme
## in einen frischen Test-Ordner unter user://. Liefert den Ordnerpfad mit
## abschliessendem Slash zurueck.
func _theme_kopieren(ordner_name: String) -> String:
	var pfad := TEST_WURZEL.path_join(ordner_name)
	assert_eq(DirAccess.make_dir_recursive_absolute(pfad), OK, \
			"Ordner laesst sich nicht anlegen: " + pfad)

	for art: StringName in TileKinds.all_kinds():
		var dateiname := String(art) + ".png"
		var daten := FileAccess.get_file_as_bytes(STANDARD_PFAD.path_join(dateiname))
		assert_true(not daten.is_empty(), \
				"Standard-Bild konnte nicht gelesen werden: " + dateiname)
		if daten.is_empty():
			continue
		var ziel := FileAccess.open(pfad.path_join(dateiname), FileAccess.WRITE)
		assert_true(ziel != null, "Zieldatei laesst sich nicht anlegen: " + dateiname)
		if ziel != null:
			ziel.store_buffer(daten)
			ziel.close()

	var json_daten := FileAccess.get_file_as_bytes(STANDARD_PFAD.path_join("theme.json"))
	if not json_daten.is_empty():
		var ziel := FileAccess.open(pfad.path_join("theme.json"), FileAccess.WRITE)
		if ziel != null:
			ziel.store_buffer(json_daten)
			ziel.close()

	return pfad + "/"


## Schreibt eine Datei mit rohem Text-Inhalt (fuer Thuermereien).
func _schreibe_rohdatei(pfad: String, inhalt: String) -> void:
	var datei := FileAccess.open(pfad, FileAccess.WRITE)
	assert_true(datei != null, "Datei laesst sich nicht anlegen: " + pfad)
	if datei == null:
		return
	datei.store_string(inhalt)
	datei.close()


## Loescht die ganze Test-Wurzel, damit jeder Test bei einem sauberen
## Zustand startet.
func _verzeichnis_leeren() -> void:
	_ordner_rekursiv_leeren(TEST_WURZEL)


## Loescht einen Ordner samt Inhalt rekursiv (Dateien zuerst, dann
## Unterordner). Godot hat keine eingebaute rekursive Loeschfunktion.
func _ordner_rekursiv_leeren(pfad: String) -> void:
	var ordner := DirAccess.open(pfad)
	if ordner == null:
		return  # Existiert nicht: nichts zu loeschen.

	# Alle Eintraege erst sammeln – beim Laufen lassen wuerden geloeschte
	# Eintraege andere verschieben und uebersprungen werden.
	var dateien: Array[String] = []
	var unterordner: Array[String] = []
	ordner.list_dir_begin()
	var eintrag := ordner.get_next()
	while eintrag != "":
		if eintrag != "." and eintrag != "..":
			if ordner.current_is_dir():
				unterordner.append(eintrag)
			else:
				dateien.append(eintrag)
		eintrag = ordner.get_next()
	ordner.list_dir_end()

	for datei_name in dateien:
		DirAccess.remove_absolute(pfad.path_join(datei_name))
	for unter_name in unterordner:
		_ordner_rekursiv_leeren(pfad.path_join(unter_name))
		DirAccess.remove_absolute(pfad.path_join(unter_name))