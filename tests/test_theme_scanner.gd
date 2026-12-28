## test_theme_scanner.gd
##
## Zweck: Prueft den ThemeScanner (Aufgabe T30) mit temporären Ordnern
##        unter user://test_themes/: Ein vollstaendiges Theme ist gueltig,
##        eine fehlende Datei wird mit Dateinamen gemeldet, eine falsch
##        geschriebene Datei (Circle_1.png) wird auch unter Windows erkannt
##        und leere oder fremde Dateien stören nicht.
##        Warum eigene Ordner: Das echte Themes/Standard soll von Tests
##        nicht veraendert oder geloescht werden; user:// ist das
##        beschreibbare Benutzerverzeichnis des Betriebssystems und liegt
##        ausserhalb des Projekts.
## Zusammenspiel: Der Scanner liest TileKinds (T09) fuer die 42 erwarteten
##        Dateinamen; dieser Test leitet sie genauso ab, damit das
##        Hinzukommen einer Steinart keine Seite bricht. Der Runner
##        tests/run_tests.gd findet diese Datei automatisch.
## Wo ändere ich was?:
##   - Neue Pruef-Regel: zuerst hier eine test_-Funktion schreiben, dann
##     scripts/themes/theme_scanner.gd anpassen.
##   - Problemtexte ändern: Asserts unten und Scanner gemeinsam anpassen.
## Lernhinweise:
##   - user:// zeigt ins OS-Benutzerverzeichnis (bei Windows z. B. in
##     %APPDATA%\Godot\...), nie ins Projekt oder Repository.
##   - DirAccess.make_dir_recursive_absolute(pfad) legt einen Ordner samt
##     aller Eltern-Ordner an und gibt OK zurueck, wenn es geklappt hat.
##   - FileAccess.open(pfad, FileAccess.WRITE) + store_string() + close()
##     erzeugt eine Datei. Der Scanner prueft nur Namen, deshalb reichen
##     leere Dateien – das beweist zugleich "leere Dateien stoeren nicht".
extends TestBase

## Wurzel fuer alle Test-Themes (beschreibbar, ausserhalb des Projekts).
const TEST_WURZEL := "user://test_themes/"


func test_vollstaendiges_theme_ist_gueltig() -> void:
	_test_wurzel_leeren()
	var pfad := _theme_anlegen("Komplett", "Mein Theme")

	var infos := ThemeScanner.scan(TEST_WURZEL)
	assert_eq(infos.size(), 1, "Genau ein Theme-Ordner unter der Test-Wurzel erwartet")
	if infos.is_empty():
		return
	var info := infos[0]
	assert_eq(info.id, "Komplett", "id ist der Ordner-Name")
	assert_eq(info.display_name, "Mein Theme", "display_name kommt aus theme.json")
	assert_eq(info.path, TEST_WURZEL + "Komplett/", "path endet auf einen Schraegstrich")
	assert_true(info.problems.is_empty(), \
			"Keine Probleme erwartet, gefunden: " + str(info.problems))
	assert_true(info.is_valid, "Vollstaendiges Theme ist gueltig")

	# check_theme direkt am Ordner: gleiches Ergebnis wie ueber scan().
	var probleme := ThemeScanner.check_theme(pfad)
	assert_eq(probleme.size(), 0, "check_theme: keine Probleme fuer ein volles Theme")


func test_scan_listet_alle_ordner_alphabetisch() -> void:
	_test_wurzel_leeren()
	_theme_anlegen("Zeta")
	_theme_anlegen("Mitte")
	_theme_anlegen("alpha")

	var infos := ThemeScanner.scan(TEST_WURZEL)
	assert_eq(infos.size(), 3, "Drei Theme-Ordner erwartet")
	var ids: Array[String] = []
	for info in infos:
		ids.append(info.id)
	# Alphabetisch, Gross-/Kleinschreibung egal (naturalnocasecmp_to).
	assert_eq(ids, ["alpha", "Mitte", "Zeta"], "Falsche Sortierung: " + str(ids))


func test_fehlende_datei_wird_mit_dateinamen_gemeldet() -> void:
	_test_wurzel_leeren()
	_theme_anlegen("Lochig")

	# Ein Bild entfernen: Der Problemtext muss genau diese Datei nennen.
	var erstes_art := String(TileKinds.all_kinds()[0])
	var ordner_pfad := TEST_WURZEL.path_join("Lochig")
	# remove_absolute braucht den VOLLSTAENDIGEN Pfad (user://...), deshalb
	# bauen wir ihn hier selbst, statt ihn aus dem Ordner zu erfragen.
	assert_eq(DirAccess.remove_absolute(ordner_pfad.path_join(erstes_art + ".png")), \
			OK, "Datei laesst sich nicht loeschen")

	var infos := ThemeScanner.scan(TEST_WURZEL)
	assert_eq(infos.size(), 1, "Ein Theme-Ordner erwartet")
	if infos.is_empty():
		return
	var info := infos[0]
	assert_true(not info.is_valid, "Theme mit fehlender Datei ist ungueltig")
	var gefunden := false
	for problem in info.problems:
		if problem.contains(erstes_art + ".png"):
			gefunden = true
	assert_true(gefunden, \
			"Problem nennt die fehlende Datei: " + str(info.problems))


func test_falsch_geschriebene_datei_wird_erkannt() -> void:
	_test_wurzel_leeren()
	var pfad := _theme_anlegen("FalscheSchreibweise")

	# circle_1.png durch Circle_1.png ersetzen. Unter Windows wuerde
	# file_exists() die Datei so noch finden – der Scanner darf es nicht
	# benutzen, sondern vergleicht die ECHTE Dateiliste (AK T30).
	assert_eq(DirAccess.remove_absolute(pfad.path_join("circle_1.png")), \
			OK, "circle_1.png laesst sich nicht loeschen")
	_schreibe_datei(pfad.path_join("Circle_1.png"), "")

	var probleme := ThemeScanner.check_theme(pfad)
	assert_eq(probleme.size(), 1, "Genau ein Problem erwartet: " + str(probleme))
	if probleme.is_empty():
		return
	assert_true(probleme[0].contains("circle_1.png"), \
			"Problem nennt den erwarteten Namen: " + probleme[0])
	assert_true(probleme[0].contains("Circle_1.png"), \
			"Problem nennt die gefundene Datei: " + probleme[0])


func test_fremde_und_leere_dateien_stoeren_nicht() -> void:
	_test_wurzel_leeren()
	var pfad := _theme_anlegen("Fremd")

	# Fremde Dateien und ein Unterordner duerfen ein volles Theme nicht
	# ungueltig machen. (Die 42 leeren Stein-PNGs aus _theme_anlegen
	# beweisen schon: auch leere Dateien stören nicht.)
	_schreibe_datei(pfad.path_join("notiz.txt"), "hallo")
	_schreibe_datei(pfad.path_join("vorschau.png"), "")
	assert_eq(DirAccess.make_dir_recursive_absolute(pfad.path_join("ordner")), \
			OK, "Unterordner laesst sich nicht anlegen")

	var infos := ThemeScanner.scan(TEST_WURZEL)
	assert_eq(infos.size(), 1, "Ein Theme-Ordner erwartet")
	if infos.is_empty():
		return
	assert_true(infos[0].is_valid, \
			"Fremde Dateien machen ein volles Theme nicht ungueltig")
	assert_true(infos[0].problems.is_empty(), \
			"Keine Probleme erwartet: " + str(infos[0].problems))


func test_get_themes_root_zeigt_auf_themes_ordner() -> void:
	# Im Projekt gibt es res://Themes/; neben der Test-Executable liegt
	# kein Themes-Ordner, also muss der Ersatzpfad kommen.
	var wurzel := ThemeScanner.get_themes_root()
	assert_true(wurzel.ends_with("Themes/"), \
			"Wurzelpfad endet auf 'Themes/': " + wurzel)


func test_hintergrundfarben_werden_gelesen() -> void:
	# Geprueft: Gueltige Hex-Werte aus theme.json (K31) landen als Color in
	# der ThemeInfo. Warum: Der Spaeteren Anzeige (Teil 2) muss die Farbe
	# exakt vorliegen; "2d4a2b" als Color ist der Kern der Farbkopplung.
	_test_wurzel_leeren()
	_theme_anlegen("Farben", "", {"background_color": "#2d4a2b", \
			"background_color_bottom": "#1a2e18"})

	var infos := ThemeScanner.scan(TEST_WURZEL)
	assert_eq(infos.size(), 1, "Ein Theme-Ordner erwartet")
	if infos.is_empty():
		return
	var info := infos[0]
	assert_true(info.has_background_color, \
			"Gültiger Hex-Wert => has_background_color true")
	assert_eq(info.background_color, Color("#2d4a2b"), \
			"Obere Farbe muss dem Hex-Wert entsprechen")
	assert_eq(info.background_color_bottom, Color("#1a2e18"), \
			"Untere Farbe muss dem Hex-Wert entsprechen (zwei Farben = Verlauf)")


func test_hintergrundfarbe_ohne_untere_farbe_faellt_auf_einfarbig_zurueck() -> void:
	# Geprueft: Fehlt "background_color_bottom", gilt die obere Farbe auch
	# unten. Warum: Nur eine Farbe ergibt einen einfarbigen Hintergrund;
	# der Verlauf-Fall (zwei Farben) ist oben abgedeckt.
	_test_wurzel_leeren()
	_theme_anlegen("Einfarbig", "", {"background_color": "#2d4a2b"})

	var infos := ThemeScanner.scan(TEST_WURZEL)
	assert_eq(infos.size(), 1, "Ein Theme-Ordner erwartet")
	if infos.is_empty():
		return
	var info := infos[0]
	assert_true(info.has_background_color, "Eine gueltige Farbe reicht fuer das Flag")
	assert_eq(info.background_color_bottom, info.background_color, \
			"Ohne zweite Farbe gilt unten dieselbe Farbe (einfarbig)")


func test_ungueltige_hex_farbe_wird_ignoriert() -> void:
	# Geprueft: Ein ungueltiger Wert ("gruen") ergibt "keine Farbe" plus
	# Warnung, macht das Theme aber NICHT ungueltig. Warum: theme.json ist
	# optional und darf kaputte Zusatzfelder verzeihen (AK K31).
	_test_wurzel_leeren()
	_theme_anlegen("Schrott", "", {"background_color": "gruen"})

	var infos := ThemeScanner.scan(TEST_WURZEL)
	assert_eq(infos.size(), 1, "Ein Theme-Ordner erwartet")
	if infos.is_empty():
		return
	var info := infos[0]
	assert_true(not info.has_background_color, \
			"Ungueltiger Hex-Wert => has_background_color false (keine Farbe)")
	assert_true(info.is_valid, \
			"Ungueltige Farbe macht das Theme nicht ungueltig")
	assert_true(info.problems.is_empty(), \
			"Keine Probleme erwartet: " + str(info.problems))


func test_theme_ohne_hintergrund_angaben_bleibt_gueltig() -> void:
	# Geprueft: Ein Theme ohne background.png und ohne Farbfelder bleibt
	# vollwertig gueltig und alle Hintergrund-Flags sind false. Warum: Die
	# Angaben sind OPTIONAL (AK K31); das Standard-Theme aendert sich nicht.
	_test_wurzel_leeren()
	_theme_anlegen("OhneHintergrund", "Normal")

	var infos := ThemeScanner.scan(TEST_WURZEL)
	assert_eq(infos.size(), 1, "Ein Theme-Ordner erwartet")
	if infos.is_empty():
		return
	var info := infos[0]
	assert_true(info.is_valid, "Theme ohne Hintergrund-Angaben bleibt gueltig")
	assert_true(not info.has_background_color, "Kein Farbfeld => Flag false")
	assert_true(not info.has_background_image, "Kein background.png => Flag false")


func test_background_png_wird_nicht_beanstandet() -> void:
	# Geprueft: Eine zusaetzliche Datei background.png wird vom Scanner
	# weder als Problem gemeldet noch macht sie das Theme ungueltig; das
	# Flag has_background_image wird true. Warum: Das Bild ist ein
	# fester Teil des Theme-Formats (AK K31), keine "fremde" Datei.
	_test_wurzel_leeren()
	var pfad := _theme_anlegen("MitBild")
	_schreibe_datei(pfad.path_join("background.png"), "")

	var infos := ThemeScanner.scan(TEST_WURZEL)
	assert_eq(infos.size(), 1, "Ein Theme-Ordner erwartet")
	if infos.is_empty():
		return
	var info := infos[0]
	assert_true(info.has_background_image, \
			"background.png => has_background_image true")
	assert_true(info.is_valid, \
			"background.png macht das Theme nicht ungueltig")
	assert_true(info.problems.is_empty(), \
			"background.png wird nicht beanstandet: " + str(info.problems))


## ---------- Helfer (keine Tests) ----------


## Loescht die ganze Test-Wurzel, damit jeder Test bei einem sauberen
## Zustand startet.
func _test_wurzel_leeren() -> void:
	_verzeichnis_loeschen(TEST_WURZEL)


## Legt einen vollstaendigen Theme-Ordner an: 42 leere Stein-Bilder plus
## theme.json mit display_name (wenn nicht leer) und optionalen Zusatz-
## feldern wie background_color (K31). Liefert den Ordnerpfad mit
## abschliessendem Slash zurueck.
func _theme_anlegen(ordner_name: String, display_name := "", \
		zusatz_json: Dictionary = {}) -> String:
	var pfad := TEST_WURZEL.path_join(ordner_name)
	assert_eq(DirAccess.make_dir_recursive_absolute(pfad), OK, \
			"Ordner laesst sich nicht anlegen: " + pfad)

	# 42 leere Stein-Bilder; die Namen kommen aus TileKinds, genau wie
	# beim Scanner.
	for art: StringName in TileKinds.all_kinds():
		_schreibe_datei(pfad.path_join(String(art) + ".png"), "")

	var inhalt_dict := zusatz_json.duplicate()
	if display_name != "":
		inhalt_dict["display_name"] = display_name
	if not inhalt_dict.is_empty():
		var inhalt := JSON.stringify(inhalt_dict)
		_schreibe_datei(pfad.path_join("theme.json"), inhalt)

	return pfad + "/"


## Schreibt eine Datei mit dem uebergebenen Inhalt ("" = leere Datei).
func _schreibe_datei(pfad: String, inhalt: String) -> void:
	var datei := FileAccess.open(pfad, FileAccess.WRITE)
	assert_true(datei != null, "Datei laesst sich nicht anlegen: " + pfad)
	if datei == null:
		return
	datei.store_string(inhalt)
	datei.close()


## Loescht einen Ordner samt Inhalt (Dateien zuerst, dann Unterordner
## rekursiv). Godot hat keine eingebaute rekursive Loeschfunktion.
func _verzeichnis_loeschen(pfad: String) -> void:
	var ordner := DirAccess.open(pfad)
	if ordner == null:
		return  # Existiert nicht: nichts zu loeschen.

	# Schritt 1: Alle Eintraege erst sammeln – beim Laufen lassen wuerden
	# geloeschte Eintraege andere verschieben und uebersprungen werden.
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

	# Schritt 2: Dateien loeschen, dann jeden Unterordner rekursiv leeren
	# und zuletzt den Ordner selbst entfernen.
	for datei_name in dateien:
		DirAccess.remove_absolute(pfad.path_join(datei_name))
	for unter_name in unterordner:
		_verzeichnis_loeschen(pfad.path_join(unter_name))
		DirAccess.remove_absolute(pfad.path_join(unter_name))
