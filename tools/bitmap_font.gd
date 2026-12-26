## bitmap_font.gd
##
## Zweck: Eine winzige Bitmap-Font (5 Spalten breit, 7 Zeilen hoch) fuer
##        das Standard-Theme (Aufgabe T29). Sie kennt Pixelmuster fuer die
##        Ziffern 0-9 und die Buchstaben C, B, O, E, S, W, N, R, G, D, F –
##        alles Zeichen, die die 42 Steinarten braucht (Projektrexel: keine
##        chinesischen Zeichen, nur Ziffern und lateinische Buchstaben).
##        Ausserdem kann sie Text Pixel fuer Pixel in ein Image malen.
## Zusammenspiel: tools/generate_standard_theme.gd benutzt diese Font, um
##        die Stein-PNGs zu zeichnen. Geprüft wird sie durch
##        tests/test_bitmap_font.gd. Es gibt keine Nodes und keine
##        Autoloads – nur Daten und reine Rechen-/Malfunktionen.
## Aufruf: Wird nicht direkt gestartet, sondern als Klasse benutzt:
##        BitmapFont5x7.zeichne_text(bild, position, "3", Color.RED, 20)
## Wo ändere ich was?:
##   - Ein Buchstabe/eine Ziffer soll anders aussehen: das Zeichen in
##     MUSTER unten anpassen (erst im Test tests/test_bitmap_font.gd als
##     Beispiel ändern, dann hier). "#" = gemalter Pixel, "." = durchsichtig.
##   - Die Größe der Schrift auf dem Stein ändert sich NICHT hier, sondern
##     über den Skalierungs-Wert beim Zeichnen im Generator.
## Lernhinweise:
##   - Ein Dictionary ordnet Werten Namen zu: MUSTER["3"] liefert das
##     siebzeilige Muster der Ziffer 3.
##   - "static func" wird ohne Objekt aufgerufen (BitmapFont5x7.xyz()).
##   - Image.set_pixel(x, y, farbe) setzt einen einzelnen Pixel; ein
##     skalierter Pixel wird als kleiner Block aus Teilpixeln gemalt.
class_name BitmapFont5x7
extends RefCounted

## Breite eines Glyphen in Spalten (die "5" in "5x7-Font").
const GLYPH_BREITE: int = 5
## Hoehe eines Glyphen in Zeilen (die "7" in "5x7-Font").
const GLYPH_HOEHE: int = 7
## Alle Pixelmuster. Jeder Schluessel ist ein einzelner Buchstabe bzw. eine
## Ziffer; der Wert sind genau GLYPH_HOEHE Zeilen mit je GLYPH_BREITE
## Zeichen. "#" steht fuer einen gemalten Pixel, "." fuer einen
## durchsichtigen Pixel. Die Muster sind bewusst einfach (Platzhalter-
## Grafik), aber fuer jede Ziffer eindeutig lesbar.
const MUSTER: Dictionary = {
	"0": [".###.", "#...#", "#..##", "#.#.#", "##..#", "#...#", ".###."],
	"1": ["..#..", ".##..", "..#..", "..#..", "..#..", "..#..", ".###."],
	"2": [".###.", "#...#", "....#", "...#.", "..#..", ".#...", "#####"],
	"3": [".###.", "#...#", "....#", "..##.", "....#", "#...#", ".###."],
	"4": ["...#.", "..##.", ".#.#.", "#..#.", "#####", "...#.", "...#."],
	"5": ["#####", "#....", "####.", "....#", "....#", "#...#", ".###."],
	"6": ["..##.", ".#...", "#....", "####.", "#...#", "#...#", ".###."],
	"7": ["#####", "....#", "...#.", "..#..", ".#...", ".#...", ".#..."],
	"8": [".###.", "#...#", "#...#", ".###.", "#...#", "#...#", ".###."],
	"9": [".###.", "#...#", "#...#", ".####", "....#", "...#.", ".##.."],
	"C": [".###.", "#...#", "#....", "#....", "#....", "#...#", ".###."],
	"B": ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
	"O": [".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
	"E": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
	"S": [".####", "#....", "#....", ".###.", "....#", "....#", "####."],
	"W": ["#...#", "#...#", "#...#", "#.#.#", "#.#.#", "##.##", ".#.#."],
	"N": ["#...#", "##..#", "#.#.#", "#..##", "#...#", "#...#", "#...#"],
	"R": ["####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#"],
	"G": [".###.", "#...#", "#....", "#.###", "#...#", "#...#", ".###."],
	"D": ["####.", "#...#", "#...#", "#...#", "#...#", "#...#", "####."],
	"F": ["#####", "#....", "#....", "####.", "#....", "#....", "#...."],
}


## Liefert das Pixelmuster eines Zeichens.
## [param zeichen] Ein einzelner Buchstabe oder eine Ziffer, z. B. "3".
## Rueckgabe: Array aus GLYPH_HOEHE Zeilen (je GLYPH_BREITE Zeichen) - oder
## ein LEERES Array, wenn das Zeichen nicht in MUSTER vorkommt. Der Generator
## ueberspringt unbekannte Zeichen einfach, statt abzubrechen.
static func muster_von(zeichen: String) -> Array[String]:
	# Schritt 1: Kennen wir das Zeichen ueberhaupt?
	if not MUSTER.has(zeichen):
		return []

	# Schritt 2: Kopie zurueckgeben (nicht das const-Original), damit der
	# Aufrufer am Muster nichts versehentlich veraendern kann.
	var muster_roh: Array = MUSTER[zeichen]
	var ergebnis: Array[String] = []
	for zeile: Variant in muster_roh:
		ergebnis.append(str(zeile))
	return ergebnis


## Rechnet, wie breit eine Zeichenkette beim Zeichnen wird.
## Formel: jedes Glyph braucht GLYPH_BREITE * Skalierung Spalten; zwischen
## zwei Glyphen steht ein Abstand von ABSTAND_PIXEL * Skalierung.
## Beispiel: 2 Glyphen, Abstand 1, Skalierung 3 -> 2*15 + 1*3 = 33 Pixel.
## [param zeichen_anzahl] Wie viele Zeichen gezeichnet werden.
## [param abstand_pixel] Luft zwischen zwei Glyphen (in "Glyph-Spalten").
## [param skalierung] Jeder Font-Pixel wird zu einem Skalierungs x Skalierungs
##        Pixel-Block gestreckt.
## Rueckgabe: Die Gesamtbreite in Bildefpixeln (0 fuer kein Zeichen).
static func text_breite(zeichen_anzahl: int, abstand_pixel: int, skalierung: int) -> int:
	if zeichen_anzahl <= 0:
		return 0
	var glyph_breite_pixel: int = GLYPH_BREITE * skalierung
	var abstand_in_pixel: int = abstand_pixel * skalierung
	return zeichen_anzahl * glyph_breite_pixel + (zeichen_anzahl - 1) * abstand_in_pixel


## malt einen Text Zeile fuer Zeile in ein Image.
## Jeder Font-Pixel wird zu einem Block aus SKALIERUNG x SKALIERUNG echten
## Pixeln. Unbekannte Zeichen werden uebersprungen (kein Fehler). Pixel
## ausserhalb des Bildes werden verworfen, damit nichts abstuerzt.
## [param bild] Das Ziel-Image (z. B. ein Stein mit 256x352 Pixeln).
## [param position] Die linke obere Ecke des Textes im Bild.
## [param text] Der zu malende Text, z. B. "3" oder "E".
## [param farbe] Die Farbe aller gemalten Pixel (inkl. Deckkraft).
## [param skalierung] Blockgroesse eines Font-Pixels in Bildefpixeln.
## [param abstand_pixel] Luft zwischen zwei Glyphen (in "Glyph-Spalten").
static func zeichne_text(bild: Image, position: Vector2i, text: String, farbe: Color, skalierung: int, abstand_pixel: int = 1) -> void:
	# Schritt 1: Wie viel Platz braucht ein Glyph inklusive Abstand?
	var schritt_breite: int = (GLYPH_BREITE + abstand_pixel) * skalierung

	# Schritt 2: Jedes Zeichen einzeln nehmen und sein Muster zeichnen.
	for zeichen_index: int in range(text.length()):
		var zeichen: String = text[zeichen_index]
		var muster: Array[String] = muster_von(zeichen)
		if muster.is_empty():
			# Unbekanntes Zeichen (z. B. ein chinesisches Schriftzeichen -
			# im Projekt verboten): einfach ueberspringen.
			continue

		var x_start: int = position.x + zeichen_index * schritt_breite
		for zeilen_index: int in range(GLYPH_HOEHE):
			var zeile: String = muster[zeilen_index]
			for spalten_index: int in range(GLYPH_BREITE):
				if zeile[spalten_index] == "#":
					var x: int = x_start + spalten_index * skalierung
					var y: int = position.y + zeilen_index * skalierung
					_male_block(bild, x, y, skalierung, farbe)


## malt einen skalierung x skalierung grossen Pixel-Block an der Stelle
## (x, y). Pixel ausserhalb des Bildes werden einzeln uebersprungen.
static func _male_block(bild: Image, x: int, y: int, skalierung: int, farbe: Color) -> void:
	var bild_breite: int = bild.get_width()
	var bild_hoehe: int = bild.get_height()
	for dy: int in range(skalierung):
		for dx: int in range(skalierung):
			var ziel_x: int = x + dx
			var ziel_y: int = y + dy
			if ziel_x < 0 or ziel_y < 0 or ziel_x >= bild_breite or ziel_y >= bild_hoehe:
				# Ausserhalb des Bildes: verwerfen statt crashen.
				continue
			bild.set_pixel(ziel_x, ziel_y, farbe)
