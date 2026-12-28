## generate_standard_theme.gd
##
## Zweck: Erzeugt das Standard-Theme (Aufgabe T29): 42 Platzhalter-Stein-
##        Bilder (je Steinart eine PNG, 256x352 Pixel, abgerundete Ecken,
##        transparenter Hintergrund) plus theme.json mit dem Anzeigenamen und
##        den Hintergrundfarben des Spieltisch-Gruens (K32).
##        Die Bilder sind bewusst einfach: elfenbeinfarbige Platte mit
##        Rahmen, dazu ein Gruppensymbol (Ziffer + Buchstabe, Wind-Buchstabe,
##        Raute, Kreis oder Dreieck). Sie dienen nur als Platzhalter, bis
##        echte Theme-Dateien vorliegen.
## Zusammenspiel: Laeuft mit "godot --headless --path . -s
##        res://tools/generate_standard_theme.gd" und schreibt nach
##        Themes/Standard/. Die Liste der 42 Steinarten kommt aus TileKinds
##        (T09); die Buchstaben/Ziffern aus tools/bitmap_font.gd (T29).
##        Geprueft wird das Ergebnis durch tests/test_standard_theme.gd.
## Aufruf: godot --headless --path . -s res://tools/generate_standard_theme.gd
## Wo aendere ich was?:
##   - Farben/Groessen der Platzhalter: die Konstanten UNTEREN anpassen und
##     das Skript erneut laufen lassen (ueberschreibt die PNGs).
##   - Eine Steinart kommt dazu: zuerst TileKinds und docs anpassen; der
##     Generator zeichnet automatisch eine Datei fuer JEDE Art.
## Lernhinweise:
##   - "extends SceneTree": Dieses Skript wird mit "-s" gestartet und ist
##     dann das eigene Programm. Die Arbeit startet in "_init()".
##   - Image.create(...) erzeugt ein leeres (transparentes) Bild; alle
##     Zeichen happen mit Image.set_pixel / fill_rect; Image.save_png
##     schreibt es als PNG-Datei.
extends SceneTree

## Ausgabeordner des Generators (relativ zum Projekt-Root).
const AUSGABE_ORDNER := "res://Themes/Standard/"

## Einstein-Groesse aus docs/spec/phase_4_themes.md (T29): 256x352 Pixel.
const BILD_BREITE := 256
const BILD_HOEHE := 352

## Radius der abgerundeten Ecken und Breite des Rahmens (in Pixeln).
const ECKEN_RADIUS := 36
const RAHMEN_BREITE := 8

## Farben der Platzhalter-Grafik (bewusst bunt und einfach, damit man die
## Gruppen auf einen Blick unterscheidet).
const FARB_ELIVENBEIN := Color8(245, 238, 220, 255)   # Steinplatte
const FARB_RAHMEN := Color8(190, 170, 130, 255)       # Rahmen um die Platte
const FARB_ZEICHEN_ROT := Color8(190, 30, 40, 255)    # Ziffern Characters
const FARB_BAMBUS_GRUEN := Color8(30, 120, 50, 255)   # Ziffern Bamboo
const FARB_KREISE_BLAU := Color8(40, 80, 170, 255)    # Ziffern Circles
const FARB_SUFFIX_GRAU := Color8(80, 75, 70, 255)     # Buchstabe C/B/O unten
const FARB_WIND_DUNKEL := Color8(40, 45, 90, 255)     # Wind-Buchstaben
const FARB_DRACHE_WEISS := Color8(60, 70, 120, 255)   # Rahmen der_weiss-Raute
const FARB_BLUME_ROSA := Color8(230, 120, 160, 255)   # Kreis der Blumen
const FARB_JAHRESZEIT_ORANGE := Color8(240, 150, 50, 255)  # Dreieck Jahreszeiten
const FARB_WEISS := Color8(255, 255, 255, 255)        # Ziffer auf Blume/Dreieck

## Skalierung der Bitmap-Font: jeder Font-Pixel wird zu diesem vielen
## echten Pixeln gestreckt. Die Zahlen passen zu 256x352:
## Ziffer: 5*20=100 breit, 7*20=140 hoch; Suffix: 40x56; Wind: 120x168.
const SKALA_ZIFFER := 20
const SKALA_SUFFIX := 8
const SKALA_WIND := 24
const SKALA_KLEIN := 12


## Startpunkt: wird von Godot automatisch aufgerufen (siehe Kopfkommentar).
func _init() -> void:
	# Schritt 1: Ausgabeordner anlegen (darf schon existieren).
	var ordner_fehler: Error = _sichere_ordner()
	if ordner_fehler != OK:
		print("FEHLER: Theme-Ordner liesse sich nicht anlegen: " + AUSGABE_ORDNER)
		quit(1)
		return

	# Schritt 2: Fuer JEDE Steinart ein Bild zeichnen und als PNG speichern.
	var fehler_anzahl: int = 0
	for art: StringName in TileKinds.all_kinds():
		var bild: Image = _zeichne_stein(art)
		var pfad: String = AUSGABE_ORDNER + String(art) + ".png"
		var speicher_fehler: Error = bild.save_png(pfad)
		if speicher_fehler != OK:
			print("FEHLER: " + pfad + " liess sich nicht speichern (Fehler " + str(speicher_fehler) + ")")
			fehler_anzahl += 1

	# Schritt 3: theme.json mit Anzeigename und Hintergrundfarben schreiben.
	var json_fehler: Error = _schreibe_theme_json()
	if json_fehler != OK:
		print("FEHLER: theme.json liesse sich nicht schreiben (Fehler " + str(json_fehler) + ")")
		fehler_anzahl += 1

	# Schritt 4: Ergebnis melden und mit passendem Exit-Code beenden.
	var anzahl: int = TileKinds.all_kinds().size()
	if fehler_anzahl > 0:
		print("FERTIG MIT FEHLERN: " + str(fehler_anzahl) + " von " + str(anzahl) + " Schritten fehlgeschlagen")
		quit(1)
		return
	print("Standard-Theme erzeugt: " + str(anzahl) + " Steinbilder + theme.json in " + AUSGABE_ORDNER)
	quit(0)


## Legt den Ausgabeordner an. Rueckgabe: OK, wenn da (oder neu angelegt).
func _sichere_ordner() -> Error:
	# Der Relative Pfad ist relativ zum Projekt-Root (res://).
	var root := DirAccess.open("res://")
	if root == null:
		return ERR_CANT_OPEN
	# make_dir_recursive gibt OK zurueck, wenn der Ordner (schon) existiert.
	return root.make_dir_recursive(AUSGABE_ORDNER.trim_prefix("res://"))


## Schreibt Themes/Standard/theme.json mit Anzeigename und den
## Hintergrundfarben des Spieltisch-Gruens (K32): senkrechter Verlauf von
## "#1f4d2e" (oben) nach "#0f2a19" (unten).
func _schreibe_theme_json() -> Error:
	var inhalt: Dictionary = {
		"display_name": "Standard",
		"background_color": "#1f4d2e",
		"background_color_bottom": "#0f2a19",
	}
	var datei := FileAccess.open(AUSGABE_ORDNER + "theme.json", FileAccess.WRITE)
	if datei == null:
		return FileAccess.get_open_error()
	datei.store_string(JSON.stringify(inhalt, "\t"))
	datei.close()
	return OK


## Erzeugt das komplette Bild einer Steinart: Grundplatte plus Gruppensymbol.
## [param art] Der Name der Steinart, z. B. "character_3" oder "wind_east".
func _zeichne_stein(art: StringName) -> Image:
	# Schritt 1: Leeres (transparentes) Bild in der Zielgroesse anlegen.
	var bild: Image = Image.create(BILD_BREITE, BILD_HOEHE, false, Image.FORMAT_RGBA8)

	# Schritt 2: Elfenbein-Platte mit Rahmen zeichnen (alle Steine gleich).
	_zeichne_grundplatte(bild)

	# Schritt 3: Den Namen der Art in Teile zerlegen: "character_3" ->
	# Gruppe "character", Nummer "3". Winde und Drachen haben keine Nummer.
	var text: String = String(art)
	var teile: PackedStringArray = text.split("_")
	var gruppe: String = teile[0]

	# Schritt 4: Je nach Gruppe das passende Symbol zeichnen.
	match gruppe:
		"character":
			_zeichne_nummern_stein(bild, teile[1], "C", FARB_ZEICHEN_ROT)
		"bamboo":
			_zeichne_nummern_stein(bild, teile[1], "B", FARB_BAMBUS_GRUEN)
		"circle":
			_zeichne_nummern_stein(bild, teile[1], "O", FARB_KREISE_BLAU)
		"wind":
			_zeichne_wind_stein(bild, teile[1])
		"dragon":
			_zeichne_drache_stein(bild, teile[1])
		"flower":
			_zeichne_blume_stein(bild, teile[1])
		"season":
			_zeichne_jahreszeit_stein(bild, teile[1])
		_:
			# Unbekannte Gruppe: nur die Grundplatte bleibt uebrig. Das
			# meldet der Test test_standard_theme.gd (Bild ist dann leer).
			push_warning("Unbekannte Steinart im Generator: " + text)
	return bild


## Zeichnet eine Platte mit Rahmen und abgerundeten Ecken.
func _zeichne_grundplatte(bild: Image) -> void:
	# Aussen: Rahmenfarbe, ganzes Bild. Innen: Elfenbein, um die Rahmen-
	# breite verkleinert. So entsteht ein gleichmaessiger Rand.
	var aussen := Rect2i(0, 0, BILD_BREITE, BILD_HOEHE)
	_fuelle_abgerundetes_rechteck(bild, aussen, ECKEN_RADIUS, FARB_RAHMEN)
	var innen := Rect2i(RAHMEN_BREITE, RAHMEN_BREITE, BILD_BREITE - 2 * RAHMEN_BREITE, BILD_HOEHE - 2 * RAHMEN_BREITE)
	_fuelle_abgerundetes_rechteck(bild, innen, ECKEN_RADIUS - RAHMEN_BREITE, FARB_ELIVENBEIN)


## Zeichnet einen nummerierten Stein: grosse Ziffer oben, Gruppen-Buchstabe
## (C, B oder O) darunter. Beispiel: character_3 -> rote "3" plus graues "C".
## [param ziffer] Die Nummer als Text, z. B. "3".
## [param brief] Der Buchstabe der Gruppe, z. B. "C".
## [param ziffer_farbe] Die Farbe der grossen Ziffer (gruppenfarbig).
func _zeichne_nummern_stein(bild: Image, ziffer: String, brief: String, ziffer_farbe: Color) -> void:
	# Schritt 1: Ziffer mittig oben platzieren. Breite berechnen, damit die
	# Zentrierung fuer kuenftige mehrstellige Nummern (z. B. "10") stimmt.
	var ziffer_breite: int = BitmapFont5x7.text_breite(ziffer.length(), 1, SKALA_ZIFFER)
	var ziffer_x: int = (BILD_BREITE - ziffer_breite) / 2
	var ziffer_y: int = 70
	BitmapFont5x7.zeichne_text(bild, Vector2i(ziffer_x, ziffer_y), ziffer, ziffer_farbe, SKALA_ZIFFER)

	# Schritt 2: Den Gruppen-Buchstaben kleiner und grau unter die Ziffer.
	var brief_breite: int = BitmapFont5x7.text_breite(1, 1, SKALA_SUFFIX)
	var brief_x: int = (BILD_BREITE - brief_breite) / 2
	var brief_y: int = ziffer_y + BitmapFont5x7.GLYPH_HOEHE * SKALA_ZIFFER + 26
	BitmapFont5x7.zeichne_text(bild, Vector2i(brief_x, brief_y), brief, FARB_SUFFIX_GRAU, SKALA_SUFFIX)


## Zeichnet einen Wind-Stein: ein grosser dunkler Buchstabe mittig.
## [param richtung] "east", "south", "west" oder "north".
func _zeichne_wind_stein(bild: Image, richtung: String) -> void:
	# Ersten Buchstaben der Richtung nehmen: east -> E, south -> S usw.
	var buchstabe: String = richtung.substr(0, 1).to_upper()
	var text_breite: int = BitmapFont5x7.text_breite(1, 1, SKALA_WIND)
	var text_x: int = (BILD_BREITE - text_breite) / 2
	var text_y: int = (BILD_HOEHE - BitmapFont5x7.GLYPH_HOEHE * SKALA_WIND) / 2
	BitmapFont5x7.zeichne_text(bild, Vector2i(text_x, text_y), buchstabe, FARB_WIND_DUNKEL, SKALA_WIND)


## Zeichnet einen Drachen-Stein als Raute (Diamant) in der Bildmitte.
## rot/gruen: gefuellte Raute; weiss: nur der Rahmen (leere Raute).
## [param farbe_name] "red", "green" oder "white".
func _zeichne_drache_stein(bild: Image, farbe_name: String) -> void:
	var mitte := Vector2(BILD_BREITE / 2.0, BILD_HOEHE / 2.0)
	var halbrechte: float = 85.0   # halbe Breite der Raute
	var halbhohe: float = 115.0    # halbe Hoehe der Raute

	# Farbe je nach Drache waehlen.
	var farbe: Color = FARB_ZEICHEN_ROT
	if farbe_name == "green":
		farbe = FARB_BAMBUS_GRUEN
	elif farbe_name == "white":
		farbe = FARB_DRACHE_WEISS

	# Raute-Guenenueberpruefung: |dx|/halbrechte + |dy|/halbhohe <= 1.
	# Fuer "weiss" wird nur der Rand (Wert zwischen 0.78 und 1) gefuellt,
	# damit die Raute leer aussieht.
	for y: int in range(BILD_HOEHE):
		for x: int in range(BILD_BREITE):
			var dx: float = abs(float(x) - mitte.x) / halbrechte
			var dy: float = abs(float(y) - mitte.y) / halbhohe
			var wert: float = dx + dy
			if farbe_name == "white":
				if wert >= 0.78 and wert <= 1.0:
					bild.set_pixel(x, y, farbe)
			elif wert <= 1.0:
				bild.set_pixel(x, y, farbe)


## Zeichnet einen Blumen-Stein: rosa Kreis mit weisser Ziffer darin.
## [param ziffer] Die Nummer "1" bis "4" als Text.
func _zeichne_blume_stein(bild: Image, ziffer: String) -> void:
	var mitte := Vector2i(BILD_BREITE / 2, BILD_HOEHE / 2)
	var radius: int = 95
	# Kreis zeichnen: Alle Pixel, deren Abstand vom Mittelpunkt <= Radius ist.
	for y: int in range(BILD_HOEHE):
		for x: int in range(BILD_BREITE):
			var abstand: float = Vector2(x - mitte.x, y - mitte.y).length()
			if abstand <= float(radius):
				bild.set_pixel(x, y, FARB_BLUME_ROSA)
	# Weisse Ziffer mittig auf den Kreis.
	var ziffer_breite: int = BitmapFont5x7.text_breite(ziffer.length(), 1, SKALA_KLEIN)
	var ziffer_x: int = (BILD_BREITE - ziffer_breite) / 2
	var ziffer_y: int = mitte.y - (BitmapFont5x7.GLYPH_HOEHE * SKALA_KLEIN) / 2
	BitmapFont5x7.zeichne_text(bild, Vector2i(ziffer_x, ziffer_y), ziffer, FARB_WEISS, SKALA_KLEIN)


## Zeichnet einen Jahreszeiten-Stein: orange Dreieck mit weisser Ziffer.
## [param ziffer] Die Nummer "1" bis "4" als Text.
func _zeichne_jahreszeit_stein(bild: Image, ziffer: String) -> void:
	# Eckpunkte des Dreiecks: Spitze oben mittig, Basis unten links/rechts.
	var spitze := Vector2i(BILD_BREITE / 2, 56)
	var basis_y: int = 300
	var basis_links := Vector2i(33, basis_y)
	var basis_rechts := Vector2i(223, basis_y)
	# Fuellung per Zeilen-Scan: In jeder Zeile laeuft die Breite der Linie
	# links-spitze-basis_links von der Spitze zur Basis zusammen.
	for y: int in range(spitze.y, basis_y):
		var fortschritt: float = float(y - spitze.y) / float(basis_y - spitze.y)
		var x_links: int = int(lerp(float(spitze.x), float(basis_links.x), fortschritt))
		var x_rechts: int = int(lerp(float(spitze.x), float(basis_rechts.x), fortschritt))
		bild.fill_rect(Rect2i(x_links, y, x_rechts - x_links + 1, 1), FARB_JAHRESZEIT_ORANGE)
	# Weisse Ziffer im unteren Drittel des Dreiecks.
	var ziffer_breite: int = BitmapFont5x7.text_breite(ziffer.length(), 1, SKALA_KLEIN)
	var ziffer_x: int = (BILD_BREITE - ziffer_breite) / 2
	var ziffer_y: int = 170
	BitmapFont5x7.zeichne_text(bild, Vector2i(ziffer_x, ziffer_y), ziffer, FARB_WEISS, SKALA_KLEIN)


## Fuellt ein Rechteck mit abgerundeten Ecken, Zeile fuer Zeile.
## Die Ecken bleiben transparent (Hintergrund), damit der Test pruefen kann,
## dass die Ecken abgerundet sind. Formel: Nahe einer waagerechten Kante
## (Abstand dy unter Radius) rueckt die Zeile um "Einrueckung" Pixel ein;
## Einrueckung = Radius - Wurzel(Radius^2 - (Radius-dy)^2).
## [param bild] Das Ziel-Image.
## [param rechteck] Das zu fuellende Rechteck (Position/ Groesse in Pixeln).
## [param radius] Radius der Ecken; 0 oder kleiner = scharfe Ecken.
## [param farbe] Fuellfarbe.
func _fuelle_abgerundetes_rechteck(bild: Image, rechteck: Rect2i, radius: int, farbe: Color) -> void:
	for y: int in range(rechteck.position.y, rechteck.end.y):
		# Schritt 1: Wie weit ist diese Zeile von der naechsten Kante entfernt?
		var dy: int = mini(y - rechteck.position.y, rechteck.end.y - 1 - y)

		# Schritt 2: Einrueckung fuer diese Zeile berechnen (0 ausser halb).
		var einrueckung: int = 0
		if radius > 0 and dy < radius:
			var rest: int = radius - dy
			var quadrat: float = float(radius * radius - rest * rest)
			einrueckung = radius - int(sqrt(quadrat))

		# Schritt 3: Die Zeile von x_von bis x_bis (exklusiv) fuellen.
		var x_von: int = rechteck.position.x + einrueckung
		var x_bis: int = rechteck.end.x - einrueckung
		if x_bis > x_von:
			bild.fill_rect(Rect2i(x_von, y, x_bis - x_von, 1), farbe)
