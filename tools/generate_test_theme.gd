## generate_test_theme.gd
##
## Zweck: Erzeugt das Test-Theme "Herbst" (Aufgabe T33): eine zweite Theme-
##        Ordnerstruktur unter Themes/Herbst/, die NICHT von Hand gemalt
##        wurde, sondern aus dem Standard-Theme (T29) entsteht. Fuer jede
##        der 42 Steinarten wird das Standard-PNG geladen, jeder sichtbare
##        Pixel bekommt einen neuen Farbton aus dem Herbst-Bereich
##        (rot-orange bis gelb-braun), Saettigung und Helligkeit bleiben
##        erhalten. Dazu eine theme.json mit dem Anzeigenamen "Herbst" und
##        der Rueckfall-Farbe, sowie das Hintergrund-Bild background.png
##        (K32): 3840x1620 Pixel, senkrechter Verlauf von Dunkelbraun nach
##        Orangebraun mit leichter Abdunklung zu den Raendern.
##        Damit laesst sich der Theme-Wechsel (T32) ueber die Debug-Taste T
##        probar, ohne dass jemand 42 Bilder malt.
## Zusammenspiel: Laeuft mit "godot --headless --path . -s
##        res://tools/generate_test_theme.gd" und schreibt nach
##        Themes/Herbst/. Die Liste der 42 Steinarten kommt aus TileKinds
##        (T09); die Quelldateien sind die PNGs aus Themes/Standard/ (T29).
##        Gelesen wird wie im ThemeLoader (T31) ueber Bytes plus
##        Image.load_png_from_buffer, damit .import-Dateien keine Rolle
##        spielen. Das Ergebnis findet der ThemeScanner (T30) wie jedes
##        andere Theme; geladen wird es ueber ThemeLoader (T31).
## Aufruf: godot --headless --path . -s res://tools/generate_test_theme.gd
## Wo aendere ich was?:
##   - Den Herbst-Farbton-Bereich anpassen: die Konstanten HERBST_TON_UNTEN
##     und HERBST_TON_OBEN (Werte 0.0 bis 1.0, 0.0 = Rot, 0.33 = Gruen) und
##     das Skript erneut laufen lassen (ueberschreibt die PNGs).
##   - Eine Steinart kommt dazu: zuerst TileKinds und docs anpassen; der
##     Generator erzeugt automatisch eine Datei fuer JEDE Art.
## Lernhinweise:
##   - "extends SceneTree": Dieses Skript wird mit "-s" gestartet und ist
##     dann das eigene Programm. Die Arbeit startet in "_init()".
##   - Eine Farbe hat keinen eingebauten "Ton/Saettigung"-Zugriff in Godot 4
##     (to_hsv() gab es nur in Godot 3). Deshalb rechnet die Funktion
##     _rgb_zu_hsv() den Ton selbst aus: aus Rot/Gruen/Blau wird Hue,
##     Saturation und Value (jeweils 0.0 bis 1.0). Color.from_hsv() setzt
##     daraus wieder eine Farbe zusammen. Nur den Ton zu tauschen faerbt
##     ein Bild um, ohne Struktur oder Hell/Dunkel zu veraendern.
extends SceneTree

## Quellordner: das von generate_standard_theme.gd erzeugte Standard-Theme.
const QUELLE_ORDNER := "res://Themes/Standard/"

## Zielordner des Test-Themes (relativ zum Projekt-Root, wie immer res://).
const ZIEL_ORDNER := "res://Themes/Herbst/"

## Der Herbst-Farbbereich fuer den neuen Farbton. Alle Original-Toene werden
## verhaeltnis-getreu in diese schmale Spanne gemappt: 0.03 ist Rot-Orange,
## 0.11 ist Gelb-Braun. Saeettigung und Helligkeit bleiben wie im Original,
## dadurch wirken dunkle Farbtene braun und helle goldig - wie Laub.
const HERBST_TON_UNTEN := 0.03
const HERBST_TON_OBEN := 0.11

## Groesse und Farben des Hintergrund-Bildes background.png (K32).
const HINTERGRUND_BREITE := 3840
const HINTERGRUND_HOEHE := 1620
## Dunkelbraun oben (gleich der Rueckfall-Farbe in theme.json) bis
## Orangebraun unten.
const HINTERGRUND_OBEN := Color8(59, 36, 18)
const HINTERGRUND_UNTEN := Color8(158, 92, 40)


## Startpunkt: wird von Godot automatisch aufgerufen (siehe Kopfkommentar).
func _init() -> void:
	# Schritt 1: Zielordner anlegen (darf schon existieren).
	var root := DirAccess.open("res://")
	if root == null:
		print("FEHLER: Projekt-Root liesse sich nicht oeffnen")
		quit(1)
		return
	var ordner_fehler: Error = root.make_dir_recursive(ZIEL_ORDNER.trim_prefix("res://"))
	if ordner_fehler != OK:
		print("FEHLER: Theme-Ordner liesse sich nicht anlegen: " + ZIEL_ORDNER)
		quit(1)
		return

	# Schritt 2: Fuer JEDE Steinart das Standard-PNG laden, die Farben
	# verschieben und als neue PNG speichern.
	var fehler_anzahl: int = 0
	for art: StringName in TileKinds.all_kinds():
		var fehler: Error = _erzeuge_herbst_bild(art)
		if fehler != OK:
			print("FEHLER: " + String(art) + " fehlgeschlagen (Fehler " + str(fehler) + ")")
			fehler_anzahl += 1

	# Schritt 3: Das Hintergrund-Bild background.png erzeugen (K32).
	var bg_fehler: Error = _erzeuge_hintergrund_bild()
	if bg_fehler != OK:
		print("FEHLER: background.png liesse sich nicht erzeugen (Fehler " + str(bg_fehler) + ")")
		fehler_anzahl += 1

	# Schritt 4: theme.json mit Anzeigename und Rueckfall-Farbe schreiben.
	var json_fehler: Error = _schreibe_theme_json()
	if json_fehler != OK:
		print("FEHLER: theme.json liesse sich nicht schreiben (Fehler " + str(json_fehler) + ")")
		fehler_anzahl += 1

	# Schritt 5: Ergebnis melden und mit passendem Exit-Code beenden.
	var anzahl: int = TileKinds.all_kinds().size()
	if fehler_anzahl > 0:
		print("FERTIG MIT FEHLERN: " + str(fehler_anzahl) + " von " + str(anzahl + 2) + " Schritten fehlgeschlagen")
		quit(1)
		return
	print("Test-Theme Herbst erzeugt: " + str(anzahl) + " Steinbilder + background.png + theme.json in " + ZIEL_ORDNER)
	quit(0)


## Erzeugt das Herbst-Bild einer Steinart aus dem Standard-PNG.
## Rueckgabe: OK, wenn Bild geladen, umgefaerbt und gespeichert wurde.
## [param art] Der Name der Steinart, z. B. "character_3".
func _erzeuge_herbst_bild(art: StringName) -> Error:
	# Schritt 1: Quelldatei als Bytes lesen (wie ThemeLoader T31: ueber
	# Bytes dekodieren, damit .import-Dateien keine Rolle spielen).
	var pfad_quelle: String = QUELLE_ORDNER + String(art) + ".png"
	var daten: PackedByteArray = FileAccess.get_file_as_bytes(pfad_quelle)
	if daten.is_empty():
		return ERR_FILE_NOT_FOUND

	# Schritt 2: PNG dekodieren und sicherheitshalber nach RGBA8 wandeln.
	var bild := Image.new()
	var dekodieren: Error = bild.load_png_from_buffer(daten)
	if dekodieren != OK:
		return dekodieren
	bild.convert(Image.FORMAT_RGBA8)

	# Schritt 3: Alle sichtbaren Pixel in den Herbst-Farbbereich legen.
	_verschiebe_farben_ins_herbst(bild)

	# Schritt 4: Als PNG im Zielordner speichern (ueberschreibt alt).
	return bild.save_png(ZIEL_ORDNER + String(art) + ".png")


## Faerbt ein Bild um: Jeder Pixel mit deckendem Alpha bekommt einen neuen
## Ton aus dem Herbst-Bereich; Saeettigung, Helligkeit und Alpha bleiben.
## Transparente Pixel (Alpha 0) bleiben unveraendert transparent.
## [param bild] Das Image, das umgefaerbt wird (wird direkt veraendert).
func _verschiebe_farben_ins_herbst(bild: Image) -> void:
	for y: int in range(bild.get_height()):
		for x: int in range(bild.get_width()):
			var farbe: Color = bild.get_pixel(x, y)
			if farbe.a <= 0.0:
				continue  # Transparenter Hintergrund: nichts zu tun.
			var hsv: Vector3 = _rgb_zu_hsv(farbe)
			# Neuen Ton: den Original-Ton verhaeltnis-getreu auf die
			# schmale Herbst-Spanne [HERBST_TON_UNTEN, HERBST_TON_OBEN] abbilden.
			var fortschritt: float = hsv.x  # Original-Ton liegt zwischen 0 und 1.
			var neuer_ton: float = HERBST_TON_UNTEN + fortschritt * (HERBST_TON_OBEN - HERBST_TON_UNTEN)
			bild.set_pixel(x, y, Color.from_hsv(neuer_ton, hsv.y, hsv.z, farbe.a))


## Rechnet eine Farbe in Ton/Saettigung/Wert (HSV) um, jeweils 0.0 bis 1.0.
## Godot 4 hat keinen to_hsv()-Zugriff mehr (der gab es nur in Godot 3),
## deshalb steht die klassische Umrechnung hier einmal selbst drin:
##   Wert    = der groesste der drei Farbanteile.
##   Saettigung = wie weit der kleinste Anteil unter dem groessten liegt.
##   Ton     = welche Farbphase dominiert (Rot -> Gruen -> Blau -> ...),
##             als Bruch zwischen 0.0 und 1.0.
## [param farbe] Die Farbe, deren HSV-Werte gebraucht werden.
func _rgb_zu_hsv(farbe: Color) -> Vector3:
	var max_kanal: float = maxf(farbe.r, maxf(farbe.g, farbe.b))
	var min_kanal: float = minf(farbe.r, minf(farbe.g, farbe.b))
	var differenz: float = max_kanal - min_kanal

	# Wert ist einfach der groesste Kanal.
	var wert: float = max_kanal

	# Saettigung: 0 bei realem Grau (max == min), sonst der relative Abstand.
	var saettigung: float = 0.0
	if max_kanal > 0.0:
		saettigung = differenz / max_kanal

	# Ton: je nachdem, welcher Kanal am groessten ist, gehoert die Farbe in
	# einen anderen Abschnitt des Farbkreises (Rot, Gruen, Blau, ...).
	var ton: float = 0.0
	if differenz > 0.0:
		if max_kanal == farbe.r:
			ton = fmod((farbe.g - farbe.b) / differenz, 6.0)
		elif max_kanal == farbe.g:
			ton = (farbe.b - farbe.r) / differenz + 2.0
		else:
			ton = (farbe.r - farbe.g) / differenz + 4.0
		ton /= 6.0
		if ton < 0.0:
			ton += 1.0  # Negative Werte (bei Rot-Dominanz) auf den Kreis ziehen.

	return Vector3(ton, saettigung, wert)


## Erzeugt das Hintergrund-Bild des Herbst-Themes (K32): 3840x1620 Pixel,
## senkrechter Verlauf von Dunkelbraun (oben) nach Orangebraun (unten), mit
## leichter Abdunklung zu den Raendern (Vignette, maximal 25 %).
## Rueckgabe: OK, wenn das Bild gespeichert wurde.
func _erzeuge_hintergrund_bild() -> Error:
	var bild := Image.create(HINTERGRUND_BREITE, HINTERGRUND_HOEHE, false, Image.FORMAT_RGBA8)
	# Ueber die Rohdaten-Bytes arbeiten: 3840x1620 Pixel sind zu viel fuer
	# sehr viele einzelne set_pixel-Aufrufe.
	var daten: PackedByteArray = bild.get_data()
	var mitte_x: float = HINTERGRUND_BREITE / 2.0
	var mitte_y: float = HINTERGRUND_HOEHE / 2.0
	# Maximale Distanz (Ecke zum Mittelpunkt) normiert die Vignette.
	var max_abstand: float = sqrt(mitte_x * mitte_x + mitte_y * mitte_y)
	for y: int in range(HINTERGRUND_HOEHE):
		# Basisfarbe dieser Zeile: linear von oben nach unten.
		var fortschritt: float = float(y) / float(HINTERGRUND_HOEHE - 1)
		var basis: Color = HINTERGRUND_OBEN.lerp(HINTERGRUND_UNTEN, fortschritt)
		for x: int in range(HINTERGRUND_BREITE):
			# Vignette: je weiter vom Mittelpunkt entfernt, desto dunkler.
			var dx: float = x - mitte_x
			var dy: float = y - mitte_y
			var distanz: float = sqrt(dx * dx + dy * dy) / max_abstand
			var absenkung: float = lerpf(1.0, 0.75, distanz)
			var index: int = (y * HINTERGRUND_BREITE + x) * 4
			daten[index] = int(basis.r * absenkung * 255.0)
			daten[index + 1] = int(basis.g * absenkung * 255.0)
			daten[index + 2] = int(basis.b * absenkung * 255.0)
			daten[index + 3] = 255
	bild.set_data(HINTERGRUND_BREITE, HINTERGRUND_HOEHE, false, Image.FORMAT_RGBA8, daten)
	return bild.save_png(ZIEL_ORDNER + "background.png")


## Schreibt Themes/Herbst/theme.json mit Anzeigename und Rueckfall-Farbe.
## Der Hintergrund selbst kommt aus background.png (K32); die Farbe greift
## nur, falls das Bild fehlt oder nicht geladen werden kann.
func _schreibe_theme_json() -> Error:
	var inhalt: Dictionary = {
		"display_name": "Herbst",
		"background_color": "#3b2412",
	}
	var datei := FileAccess.open(ZIEL_ORDNER + "theme.json", FileAccess.WRITE)
	if datei == null:
		return FileAccess.get_open_error()
	datei.store_string(JSON.stringify(inhalt, "\t"))
	datei.close()
	return OK