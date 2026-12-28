## theme_scanner.gd
##
## Zweck: Findet alle Theme-Ordner und prueft jedes Theme (Aufgabe T30):
##        Sind alle 42 Stein-PNGs vorhanden? Was fehlt, was ist falsch
##        benannt? Das Ergebnis ist eine Liste von ThemeInfo-Objekten
##        (siehe scripts/themes/theme_info.gd), alphabetisch nach id sortiert.
## Zusammenspiel: Der Scanner braucht keine Nodes und keine Autoloads, nur
##        TileKinds (T09) fuer die 42 erwarteten Dateinamen. Sptere Aufgaben
##        (ThemeLoader T31, ThemeManager T32, Optionsmenue) rufen scan() auf,
##        um die Theme-Liste zu bekommen. Der Test
##        tests/test_theme_scanner.gd prueft den Scanner mit eigenen,
##        temporären Ordnern unter user://test_themes/.
## Wo ändere ich was?:
##   - Neue Pruef-Regel (z. B. Bildgroesse): zuerst eine test_-Funktion in
##     tests/test_theme_scanner.gd schreiben, dann als _pruefe_-Funktion
##     unten ergaenzen und in check_theme() aufrufen.
##   - Weitere Theme-Wurzel (z. B. user://themes/): scan() einfach mit
##     dieser Wurzel aufrufen; an diesem Skript ändert sich nichts.
## Lernhinweise:
##   - static func: gehört zur Klasse, wird ohne Objekt aufgerufen:
##     ThemeScanner.scan(...).
##   - DirAccess.open(pfad) oeffnet einen Ordner; get_files() liefert die
##     ECHTEN Dateinamen (ohne Unterordner), sortiert alphabetisch.
##   - WICHTIG unter Windows: file_exists() ist dort NICHT
##     Gross-/Kleinschreibung-sensitiv ("Circle_1.png" findet auch
##     "circle_1.png"). Darum vergleicht dieser Scanner die ECHTE
##     Dateiliste gegen die erwarteten Namen (siehe
##     docs/spec/04_datenmodelle.md, "Theme-Namensschema").
class_name ThemeScanner
extends RefCounted

## Der Theme-Ordner im Projekt (res:// = Projekt-Wurzel). Das ist der
## Ersatzpfad fuer get_themes_root(), wenn neben der Executable kein
## Themes-Ordner liegt.
const THEME_ROOT := "res://Themes/"


## Liefert den Pfad zum Theme-Wurzel-Ordner (Aufgabe T30).
## Regel: Liegt neben der Spiel-Executable ein Ordner "Themes", gewinnt
## er; sonst wird der Theme-Ordner des Projekts (res://Themes/) benutzt.
## Warum: In der exportierten Version ist res:// ins Paket eingebaut;
## ein Themes-Ordner neben dem Spiel kann ausgetauscht werden, ohne das
## Spiel neu zu bauen.
static func get_themes_root() -> String:
	# Schritt 1: Den Ordner neben der Executable versuchen.
	var exe_ordner := OS.get_executable_path().get_base_dir()
	if exe_ordner != "":
		var exe_themes := exe_ordner.path_join("Themes")
		if DirAccess.dir_exists_absolute(exe_themes):
			return _mit_schraegstrich(exe_themes)
	# Schritt 2: Ersatzpfad aus dem Projekt.
	return THEME_ROOT


## Durchsucht root_pfad nach Theme-Ordnern und liefert fuer JEDE Unter-
## datei eine ThemeInfo (auch unvollstaendige Themes, damit das Options-
## menue spaeter erklaeren kann, was fehlt). Alphabetisch nach id sortiert.
static func scan(root_pfad: String) -> Array[ThemeInfo]:
	var infos: Array[ThemeInfo] = []

	# Schritt 1: Alle Ordnernamen in der Wurzel sammeln. Dateien auf der
	# Wurzel-Ebene sind keine Themes und werden uebersprungen.
	var ordner := DirAccess.open(_mit_schraegstrich(root_pfad))
	if ordner == null:
		# Die Wurzel existiert nicht (z. B. leerer Export): keine Themes.
		return infos

	var ordnernamen: Array[String] = []
	ordner.list_dir_begin()
	var eintrag := ordner.get_next()
	while eintrag != "":
		# "." und ".." sind Selbst-Verweise, keine zu pruefenden Ordner.
		if eintrag != "." and eintrag != ".." and ordner.current_is_dir():
			ordnernamen.append(eintrag)
		eintrag = ordner.get_next()
	ordner.list_dir_end()

	# Schritt 2: Zu jedem Ordnernamen eine ThemeInfo bauen.
	for theme_id in ordnernamen:
		infos.append(_erzeuge_info(root_pfad.path_join(theme_id), theme_id))

	# Schritt 3: Alphabetisch sortieren, damit das Optionsmenue immer die
	# gleiche Reihenfolge zeigt (naturalnocasecmp_to ignoriert Gross-/
	# Kleinschreibung und sortiert Zahlen natuerlich).
	infos.sort_custom(_nach_id_sortiert)
	return infos

## Prueft EINEN Theme-Ordner und liefert die Liste seiner Probleme
## (leere Liste = Theme ist vollstaendig). Ein Theme ist nur gueltig, wenn
## alle 42 Stein-PNGs exakt so vorliegen wie in docs/spec/04_datenmodelle.md
## vorgeschrieben (Kleinbuchstaben). Unerwartete Dateien (z. B. Vorschaubilder)
## und leere Dateien stören nicht: Der Scanner prueft Namen, keine Bilddaten.
static func check_theme(theme_pfad: String) -> Array[String]:
	var probleme: Array[String] = []

	# Schritt 1: Die ECHTE Dateiliste des Ordners lesen. Das ist die
	# Grundlage fuer den Vergleich – get_files() liefert die Namen so, wie
	# sie auf der Festplatte tatsaechlich gespeichert sind.
	var echte_dateien := _echte_dateinamen(theme_pfad)

	# Schritt 2: Jede erwartete Stein-Datei muss exakt vorkommen.
	for art: StringName in TileKinds.all_kinds():
		var erwartet: String = String(art) + ".png"
		if echte_dateien.has(erwartet):
			continue
		# Nicht exakt gefunden. Moeglich ist auch eine falsche Schreib-
		# weise: Dann nennt der Problemtext beide Namen, damit man den
		# Fehler schnell findet (AK: "Circle_1.png" statt "circle_1.png").
		var falsch_benannt := ""
		for datei: String in echte_dateien:
			if datei.to_lower() == erwartet:
				falsch_benannt = datei
				break
		if falsch_benannt != "":
			probleme.append("Falsch benannte Datei: " + falsch_benannt \
					+ " (erwartet: " + erwartet + ")")
		else:
			probleme.append("Fehlende Datei: " + erwartet)

	return probleme


## Baut aus einem Ordnerpfad und -namen eine vollstaendige ThemeInfo.
static func _erzeuge_info(theme_pfad: String, theme_id: String) -> ThemeInfo:
	var info := ThemeInfo.new()
	info.id = theme_id
	# Pfad mit abschliessendem Slash, damit path_join ueberall funktioniert.
	info.path = _mit_schraegstrich(theme_pfad)
	# theme.json nur EINMAL lesen: Anzeigename und Hintergrund (K31) kommen
	# aus derselben geparsten Datei.
	var parsed := _parse_theme_json(info.path)
	info.display_name = _read_display_name(parsed, theme_id)
	_apply_background_data(info, parsed)
	info.problems = check_theme(info.path)
	info.is_valid = info.problems.is_empty()
	return info


## Liest die theme.json eines Themes ein und liefert ihr Dictionary.
## Leeres Dictionary, wenn die Datei fehlt oder das JSON kaputt ist; beides
## ist erlaubt, denn theme.json ist optional (T30, K31).
static func _parse_theme_json(theme_pfad: String) -> Dictionary:
	var datei := FileAccess.open(theme_pfad.path_join("theme.json"), FileAccess.READ)
	if datei == null:
		return {}
	var roh_text := datei.get_as_text()
	datei.close()
	var parsed: Variant = JSON.parse_string(roh_text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed as Dictionary


## Liefert den Anzeigennamen aus der geparsten theme.json. Gibt fallback
## zurueck, wenn der Name fehlt oder leer ist (dann gilt der Ordner-Name).
static func _read_display_name(parsed: Dictionary, fallback: String) -> String:
	var display_name: Variant = parsed.get("display_name", "")
	if typeof(display_name) != TYPE_STRING \
			or String(display_name).strip_edges().is_empty():
		return fallback
	return String(display_name)


## Trägt die optionalen Hintergrund-Angaben in die ThemeInfo ein (K31).
## Beides ist OPTIONAL: Ein Theme ohne background.png und ohne die
## Farbfelder bleibt vollwertig gueltig. background.png wird bewusst nie
## als fremde oder fehlerhafte Datei beanstandet.
static func _apply_background_data(info: ThemeInfo, parsed: Dictionary) -> void:
	# Schritt 1: Bild-Flag aus der ECHTEN Dateiliste (wie bei den Stein-
	# PNGs): Nur der kleingeschriebene Name "background.png" zaehlt.
	info.has_background_image = _echte_dateinamen(info.path).has("background.png")

	# Schritt 2: Obere Farbe lesen. Fehlt das Feld oder ist der Wert
	# ungueltig, gibt es gar keine Hintergrundfarbe (Warnung kommt aus
	# _read_hex_color); das Theme bleibt dadurch gültig.
	var oben: Dictionary = {"ok": false, "color": Color.BLACK}
	if parsed.has("background_color"):
		oben = _read_hex_color(parsed["background_color"], "background_color", info.id)
	info.has_background_color = oben["ok"]
	if not oben["ok"]:
		return

	# Schritt 3: Untere Farbe. Fehlt sie oder ist sie ungueltig, faellt
	# der spaetere Verlauf auf die obere Farbe zurueck (einfarbig).
	info.background_color = oben["color"]
	info.background_color_bottom = info.background_color
	if parsed.has("background_color_bottom"):
		var unten: Dictionary = _read_hex_color( \
				parsed["background_color_bottom"], "background_color_bottom", info.id)
		if unten["ok"]:
			info.background_color_bottom = unten["color"]


## Liest einen optionalem Hex-Farbwert aus der theme.json (z. B. "#2d4a2b").
## Liefert {"ok": true, "color": ...} fuer einen gueltigen Wert, sonst
## {"ok": false, "color": Color.BLACK} plus Warnung. Ein ungueltiger Wert
## macht ein Theme NIE ungueltig – er wird nur ignoriert (K31).
static func _read_hex_color(wert: Variant, feld_name: String, theme_id: String) -> Dictionary:
	if typeof(wert) != TYPE_STRING or not Color.html_is_valid(String(wert)):
		push_warning("Theme '" + theme_id + "': '" + feld_name \
				+ "' ist keine gueltige Hex-Farbe (z. B. '#2d4a2b') und wird ignoriert.")
		return {"ok": false, "color": Color.BLACK}
	return {"ok": true, "color": Color.from_string(String(wert), Color.BLACK)}


## Liefert die ECHTEN Namen aller Dateien (ohne Unterordner) in einem Ordner.
static func _echte_dateinamen(theme_pfad: String) -> Array[String]:
	var dateien: Array[String] = []
	var ordner := DirAccess.open(_mit_schraegstrich(theme_pfad))
	if ordner == null:
		return dateien
	for datei_name: String in ordner.get_files():
		dateien.append(datei_name)
	return dateien


## Sortier-Vergleich fuer scan(): vergleicht zwei ThemeInfos nach ihrer id.
static func _nach_id_sortiert(a: ThemeInfo, b: ThemeInfo) -> bool:
	return a.id.naturalnocasecmp_to(b.id) < 0


## Haelt einen Pfad so fest, dass er genau mit einem Slash endet
## (Godots path_join erwartet das).
static func _mit_schraegstrich(pfad: String) -> String:
	if pfad.ends_with("/"):
		return pfad
	return pfad + "/"
