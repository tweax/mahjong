## frame_calculator.gd
##
## Zweck: Rechnet den Spielbereich (GameFrame) aus. Der Spielbereich ist
##        das größte Rechteck mit dem Seitenverhältnis der Referenzgröße
##        (16:9), das ins Fenster passt, und wird im Fenster zentriert.
##        So bleibt das Spielfeld in jedem Fenster gleich groß – breitere
##        Fenster zeigen nur mehr Hintergrund links und rechts.
## Zusammenspiel: Wird von scripts/ui/game_frame.gd aufgerufen (dort setzt
##        ein Control bei jeder Größenänderung seine Position/Größe hierher).
##        Die Tests liegen in tests/test_frame_calculator.gd.
## Wo ändere ich was?:
##   - Die Rechenregel selbst: nur die Funktion compute_frame_rect unten.
##     Achtung: zuerst den Test in tests/test_frame_calculator.gd ändern!
##   - Die Referenzgröße (1920x1080): scripts/config/game_config.gd.
## Lernhinweise:
##   - Ein Rect2 ist ein Rechteck: Position (x, y) plus Größe (Breite, Höhe).
##   - `static func` ist eine Funktion ohne Objekt: manruft man sie als
##     "FrameCalculator.compute_frame_rect(...)" auf, ohne dass vorher ein
##     FrameCalculator erzeugt werden muss. Gut testbar, nichts zu verwalten.
class_name FrameCalculator
extends RefCounted

## Rechnet den zentrierten Spielbereich für ein Fenster aus.
## [param window_size] Die Größe des Fensters in Pixeln (Breite, Höhe).
## [param reference_size] Die Referenzgröße mit dem gewünschten
##        Seitenverhältnis (z. B. 1920x1080 für 16:9).
## [return] Das größte Rechteck mit dem Seitenverhältnis von reference_size,
##        das ins Fenster passt und mittig liegt. Bei ungültigen Größen
##        (0 oder negativ) ein leeres Rechteck Rect2(), damit kein wirrer
##        Wert entstehen kann.
## Die Regel in Worten: Passt das Fenster "breite" als die Referenz
## (mehr Seitenverhältnis), wird die Höhe übernommen und die Breite daraus
## gerechnet. Passt es "höher", wird die Breite übernommen und die Höhe
## daraus. Danach wird das Rechteck mittig gesetzt (halber Rest
## links/oben).
static func compute_frame_rect(window_size: Vector2, reference_size: Vector2) -> Rect2:
	# Schritt 1: Ungültige Größen abfangen. Fenster oder Referenz mit
	# Breite/Höhe 0 (oder negativ) ergeben keinen Sinn -> leeres Rechteck.
	if window_size.x <= 0.0 or window_size.y <= 0.0:
		return Rect2()
	if reference_size.x <= 0.0 or reference_size.y <= 0.0:
		return Rect2()

	# Schritt 2: Das Seitenverhältnis der Referenz berechnen, z. B.
	# 1920 / 1080 = 1.777... für 16:9.
	var reference_ratio: float = reference_size.x / reference_size.y

	# Schritt 3: Das größte Rechteck mit diesem Seitenverhältnis wählen,
	# das ins Fenster passt. Es wird an der engeren Achse ausgerichtet:
	# Das Fenster ist im Verhältnis breiter als die Referenz, dann
	# bestimmt die Höhe die Größe (volle Höhe, Breite dafür gerechnet).
	# Ist das Fenster im Verhältnis höher, bestimmt die Breite die Größe.
	var frame_size: Vector2
	if window_size.x / window_size.y > reference_ratio:
		# Fenster ist relativ breiter: Höhe begrenzt.
		frame_size = Vector2(window_size.y * reference_ratio, window_size.y)
	else:
		# Fenster ist relativ höher (oder gleich): Breite begrenzt.
		frame_size = Vector2(window_size.x, window_size.x / reference_ratio)

	# Schritt 4: Das Rechteck mittig im Fenster positionieren. Der Rest
	# wird halbiert: links/rechts bzw. oben/unten daneben sieht man den
	# Hintergrund (BackgroundView), keine schwarzen Balken.
	var position: Vector2 = (window_size - frame_size) / 2.0
	return Rect2(position, frame_size)