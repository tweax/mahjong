## theme_loader.gd
##
## Zweck: Laedt fuer ein Theme (ThemeInfo, T30) die 42 Stein-Gesamt-Bilder
##        als Texturen und liefert sie in einem Dictionary zurueck
##        (Aufgabe T31). Ein einziges fehlendes oder defektes Bild macht das
##        Ergebnis LEER – halbe Themes sollen spaeter nicht zu wirren
##        Stein-Grafiken im Spiel fuehren.
## Zusammenspiel: Bekommt seine ThemeInfos vom ThemeScanner (T30) und kennt
##        die 42 erwarteten Dateinamen ueber TileKinds (T09). Der Test
##        tests/test_theme_loader.gd prüft das Lade-Verhalten.
## Wo änderst du was?:
##   - Neue Regel pro Bild (z. B. Mindestgroesse): zuerst eine test_-Funktion
##     in tests/test_theme_loader.gd schreiben, dann in load_textures()
##     ergaenzen.
##   - Weitere Bildformate unterstuetzen: in _lade_bild() einen weiteren
##     Dekodier-Zweig ergaenzen (z. B. load_jpg_from_buffer).
## Lernhinweise:
##   - WICHTIG (Notiz aus T30, docs/spec/04): Image.load_from_file() ist in
##     Godot 4.8 veraltet und wirft eine Warnung. Darum liest dieser Loader
##     die PNG-Bytes selbst (FileAccess.get_file_as_bytes) und dekodiert sie
##     mit Image.load_png_from_buffer().
##   - generate_mipmaps() erzeugt die verkleinerten Stufen, die die GPU fuer
##     weit entfernte / kleine Steine braucht (Aufgabe T49: Mipmaps aktiv).
class_name ThemeLoader
extends RefCounted

## Toleranz fuer das Seitenverhaeltnis: Bilder koennen leicht abrunden
## (z. B. 256x352 statt exakt 8:11); mehr als 1 % Abweichung ist eine
## Warnung, aber kein Lade-Fehler.
const SEITENVERHAELTNIS_TOLERANZ := 0.01

## Groesse der Verlaufs-Textur aus create_gradient_texture() (K31): 2 px breit
## genuegt (der Verlauf ist horizontal konstant), 256 px hoch fuer einen weichen
## Uebergang samt Mipmaps.
const VERLAUF_BREITE := 2
const VERLAUF_HOEHE := 256


## Laedt alle 42 Stein-Bilder des Themes und liefert sie als Dictionary:
## Schluessel = Steinart (StringName, z. B. "bamboo_1"), Wert = Texture2D.
## Bei FEHLENDEN oder DEFEKTEN Bildern: Warnung + LEERES Dictionary. Ein
## abweichendes Seitenverhaeltnis ist nur eine Warnung; die Texturen werden
## trotzdem geliefert.
static func load_textures(info: ThemeInfo) -> Dictionary:
	var texturen: Dictionary = {}

	# Schritt 1: Jedes der 42 erwarteten Bilder laden und pruefen.
	for art: StringName in TileKinds.all_kinds():
		var datei_pfad: String = info.path.path_join(String(art) + ".png")
		var bild := _lade_bild(datei_pfad)
		if bild == null:
			# Ein einziges kaputtes Bild verwirft das GESAMTE Theme.
			push_warning("Theme '" + info.id + "': Bild fehlgeschlagen: " \
					+ datei_pfad + " – Theme wird nicht geladen.")
			return {}

		_pruefe_seitenverhaeltnis(bild, art)

		# Schritt 2: Bild fuer die GPU vorbereiten:
		# - RGBA8 ist das Einheitsformat der Engine (keine Formate-Mischung),
		# - Mipmaps werden fuer kleine/distanzierte Steine benoetigt (T49).
		bild.convert(Image.FORMAT_RGBA8)
		bild.generate_mipmaps()
		texturen[art] = ImageTexture.create_from_image(bild)

	return texturen


## Liest EIN PNG von der Festplatte und dekodiert es zu einem Image.
## Gibt null zurueck, wenn die Datei fehlt oder die Bytes kein gueltiges PNG
## sind (bewusst ohne push_error: die Warnung kommt aus load_textures()).
static func _lade_bild(datei_pfad: String) -> Image:
	var datei := FileAccess.open(datei_pfad, FileAccess.READ)
	if datei == null:
		return null  # Datei fehlt.

	# Bytes lesen und Datei sofort wieder schliessen; erst danach dekodieren.
	var daten: PackedByteArray = datei.get_buffer(datei.get_length())
	datei.close()

	var bild := Image.new()
	if bild.load_png_from_buffer(daten) != OK:
		return null  # Kein gueltiges PNG (defekt oder leer).
	return bild


## Warnt (muss nicht), wenn das Seitenverhaeltnis des Bildes vom expected
## Ratio von GameConfig.TILE_SIZE abweicht. Stein-Flaechen im Spiel werden
## auf TILE_SIZE gezogen; ein falsches Quotient-Bild wurde dann verzogen.
static func _pruefe_seitenverhaeltnis(bild: Image, art: StringName) -> void:
	if bild.get_height() == 0:
		return  # Kann bei gueltigen PNGs nicht vorkommen; Absicherung.
	var erwartet: float = GameConfig.TILE_SIZE.x / float(GameConfig.TILE_SIZE.y)
	var ist: float = float(bild.get_width()) / float(bild.get_height())
	if absf(ist - erwartet) > SEITENVERHAELTNIS_TOLERANZ:
		push_warning("Theme-Bild '" + String(art) + "' hat abweichendes " \
				+ "Seitenverhaeltnis (" + str(bild.get_width()) + "x" \
				+ str(bild.get_height()) + "); erwartet ~8:11 wie TILE_SIZE.")


## Laedt das optionale Hintergrundbild "background.png" eines Themes (K31).
## Liefert die Textur fuer den Spielfeld-Hintergrund; bei FEHLENDDEM oder
## DEFEKTEM Bild: Warnung + null, ohne Absturz. Die Auswahl-Reihenfolge
## (Bild -> Farbe/Verlauf -> Standardverlauf) wertet erst Teil 2 (Anzeige)
## ueber die Flags der ThemeInfo aus. PNG-Bytes werden wie in _lade_bild()
## dekodiert, weil Image.load_from_file() in Godot 4.8 veraltet ist (T30-Notiz).
static func load_background(info: ThemeInfo) -> Texture2D:
	var datei_pfad: String = info.path.path_join("background.png")
	var bild := _lade_bild(datei_pfad)
	if bild == null:
		push_warning("Theme '" + info.id + "': Hintergrundbild nicht geladen: " \
				+ datei_pfad)
		return null
	bild.convert(Image.FORMAT_RGBA8)
	bild.generate_mipmaps()
	return ImageTexture.create_from_image(bild)


## Erzeugt aus zwei Farben eine senkrechte Verlaufs-Textur (K31): Das oberste
## Pixel hat die obere Farbe, das untere die untere Farbe, dazwischen linear.
## Wird von Teil 2 (Anzeige) fuer "zwei Farben in theme.json" benutzt; die
## Standard-Verlaufsfarbe folgt spaeter ebenfalls diesem Weg.
static func create_gradient_texture(color_top: Color, color_bottom: Color) -> Texture2D:
	var bild := Image.create(VERLAUF_BREITE, VERLAUF_HOEHE, false, \
			Image.FORMAT_RGBA8)
	for y in VERLAUF_HOEHE:
		var farbe := color_top.lerp(color_bottom, float(y) / float(VERLAUF_HOEHE - 1))
		for x in VERLAUF_BREITE:
			bild.set_pixel(x, y, farbe)
	bild.generate_mipmaps()
	return ImageTexture.create_from_image(bild)