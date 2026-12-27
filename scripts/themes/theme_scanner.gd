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
	# Anzeigename aus theme.json; fehlt die Datei oder ist der Name leer,
	# gilt der Ordner-Name als Anzeigename.
	info.display_name = _lese_display_name(info.path, theme_id)
	info.problems = check_theme(info.path)
	info.is_valid = info.problems.is_empty()
	return info


## Liest "display_name" aus der theme.json des Themes. Gibt fallback
## zurueck, wenn die Datei fehlt, das JSON kaputt ist oder der Name leer ist.
static func _lese_display_name(theme_pfad: String, fallback: String) -> String:
	var datei := FileAccess.open(theme_pfad.path_join("theme.json"), FileAccess.READ)
	if datei == null:
		return fallback
	var roh_text := datei.get_as_text()
	datei.close()

	var parsed: Variant = JSON.parse_string(roh_text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return fallback

	var display_name: Variant = (parsed as Dictionary).get("display_name", "")
	if typeof(display_name) != TYPE_STRING \
			or String(display_name).strip_edges().is_empty():
		return fallback
	return String(display_name)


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
