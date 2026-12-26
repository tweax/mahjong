## test_bitmap_font.gd
##
## Zweck: Prüft die Bitmap-Font des Standard-Themes (Aufgabe T29).
##        Die Font ist eine reine Pixel-Vorlage: jede Ziffer 0-9 und jeder
##        Buchstabe C, B, O, E, S, W, N, R, G, D, F hat ein Muster aus
##        GLYPH_HOEHE (7) Zeilen mit je GLYPH_BREITE (5) Zeichen – also
##        5 Spalten breit und 7 Zeilen hoch ("5x7-Font"). Wichtigste Regeln:
##        1. Alle geforderten Zeichen haben ein Muster.
##        2. Jedes Muster hat genau die richtige Größe und enthält nur
##           die Zeichen "#" (gemalt) und "." (durchsichtig).
##        3. Die Breiten-Rechnung für Text stimmt (für die Zentrierung).
##        4. Unbekannte Zeichen zeichnen nichts, statt zu crashen.
## Zusammenspiel: Testet tools/bitmap_font.gd (BitmapFont5x7). Der Generator
##        tools/generate_standard_theme.gd benutzt dieselben Muster, um die
##        42 Stein-PNGs zu zeichnen. Der Test-Runner tests/run_tests.gd
##        findet diese Datei automatisch.
## Wo ändere ich was?:
##   - Ein Buchstabe oder eine Ziffer soll anders aussehen: zuerst das
##     Muster hier im Test anpassen (als Beispiel), dann das Muster in
##     tools/bitmap_font.gd.
extends TestBase

## Alle Zeichen, die der Generator für die 42 Steinarten braucht:
## Ziffern 0-9 (für Zahlen-, Blumen- und Jahreszeiten-Steine) und die
## Buchstaben C (Characters), B (Bamboo), O (circles), E/S/W/N (Winde),
## R/G/D (Dragons rot/gruen/weiss – falls spaeter beschriftet).
const GEFORDERTE_ZEICHEN: Array[String] = [
	"0", "1", "2", "3", "4", "5", "6", "7", "8", "9",
	"C", "B", "O", "E", "S", "W", "N", "R", "G", "D", "F",
]


## Akzeptanz: Jedes geforderte Zeichen hat ueberhaupt ein Muster.
func test_alle_geforderten_zeichen_existieren() -> void:
	for zeichen: String in GEFORDERTE_ZEICHEN:
		var muster: Array[String] = BitmapFont5x7.muster_von(zeichen)
		assert_true(not muster.is_empty(),
			"Zeichen '" + zeichen + "' hat kein Muster in BitmapFont5x7")


## Akzeptanz: Jedes Muster besteht aus genau GLYPH_HOEHE Zeilen mit je
## GLYPH_BREITE Zeichen, und es gibt nur "#" (gemalt) oder "." (leer).
func test_muster_haben_richtige_groesse_und_zeichen() -> void:
	for zeichen: String in GEFORDERTE_ZEICHEN:
		var muster: Array[String] = BitmapFont5x7.muster_von(zeichen)
		assert_eq(muster.size(), BitmapFont5x7.GLYPH_HOEHE,
			"Muster '" + zeichen + "' hat die falsche Zeilenanzahl")
		for zeile: String in muster:
			assert_eq(zeile.length(), BitmapFont5x7.GLYPH_BREITE,
				"Zeile von '" + zeichen + "' hat die falsche Laenge: " + zeile)
			for zeichen_in_zeile: String in zeile:
				assert_true(zeichen_in_zeile == "#" or zeichen_in_zeile == ".",
					"Zeichen '" + zeichen + "' enthaelt ungültiges Zeichen: "
					+ zeichen_in_zeile)


## Beispiel-Prüfung, dass die Muster wirklich lesbar geformt sind:
## Die "0" ist oben und unten abgeschlossen, die "1" hat unten eine Linie.
func test_muster_sind_lesbar_geformt() -> void:
	var muster_null: Array[String] = BitmapFont5x7.muster_von("0")
	assert_eq(muster_null[0], ".###.", "Die 0 muss oben abgeschlossen sein")
	assert_eq(muster_null[6], ".###.", "Die 0 muss unten abgeschlossen sein")

	var muster_eins: Array[String] = BitmapFont5x7.muster_von("1")
	assert_eq(muster_eins[6], ".###.", "Die 1 muss eine Fusslinie haben")


## Die Breiten-Rechnung wird fuer die Zentrierung auf dem Stein gebraucht.
## Formel: jedes Glyph zeichen braucht GLYPH_BREITE * Skalierung Spalten,
## zwischen zwei Glyphen steht ein Abstand von ABSTAND * Skalierung.
## Beispiel: 2 Glyphen, Abstand 1, Skalierung 3:
##   2 * (5 * 3) + 1 * (1 * 3) = 30 + 3 = 33 Pixel breit.
func test_text_breite_rechnet_korrekt() -> void:
	var breite_zwei: int = BitmapFont5x7.text_breite(2, 1, 3)
	assert_eq(breite_zwei, 33, "Zwei Glyphen mit Abstand 1 und Skala 3 = 33 px")

	var breite_eins: int = BitmapFont5x7.text_breite(1, 1, 3)
	assert_eq(breite_eins, 15, "Ein Glyph mit Skala 3 ist 5 * 3 = 15 px breit")

	var breite_null: int = BitmapFont5x7.text_breite(0, 1, 3)
	assert_eq(breite_null, 0, "Kein Glyph ergibt Breite 0")


## Ein unbekanntes Zeichen (z. B. ein chinesischer Buchstabe – im Projekt
## verboten) darf nichts zeichnen und keinen Fehler werfen.
func test_unbekanntes_zeichen_zeichnet_nichts() -> void:
	var muster: Array[String] = BitmapFont5x7.muster_von("X")
	assert_true(muster.is_empty(), "Unbekanntes Zeichen muss ein leeres Muster liefern")

	# Ein kleines Bild zeichnen und pruefen, dass wirklich alles leer bleibt.
	var bild: Image = Image.create(20, 20, false, Image.FORMAT_RGBA8)
	BitmapFont5x7.zeichne_text(bild, Vector2i.ZERO, "X", Color.RED, 2)
	var gemalte_pixel: int = 0
	for y: int in range(20):
		for x: int in range(20):
			if bild.get_pixel(x, y).a > 0.0:
				gemalte_pixel += 1
	assert_eq(gemalte_pixel, 0, "Unbekanntes Zeichen darf keine Pixel malen")


## Ein bekanntes Zeichen muss tatsaechlich Pixel in der gewuenschten Farbe
## malen – sonst waere die Font zwar vorhanden, aber unsichtbar.
func test_bekanntes_zeichen_malt_pixel() -> void:
	var bild: Image = Image.create(40, 40, false, Image.FORMAT_RGBA8)
	var zeichen_farbe: Color = Color(0.2, 0.4, 0.8, 1.0)
	BitmapFont5x7.zeichne_text(bild, Vector2i.ZERO, "3", zeichen_farbe, 4)

	var gemalte_pixel: int = 0
	for y: int in range(40):
		for x: int in range(40):
			if bild.get_pixel(x, y).a > 0.0:
				gemalte_pixel += 1
	assert_true(gemalte_pixel > 0, "Die Ziffer 3 muss mindestens einen Pixel malen")