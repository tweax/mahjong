## board_fit.gd
##
## Zweck: Rechnet, wie das Brett in den Spielbereich (GameFrame, 16:9)
##        eingepasst wird: einheitliche Skalierung (nie verzerrt) und
##        zentrierter Versatz. Das Ergebnis hängt NUR von der GameFrame-
##        Größe ab, nicht von der Fenstergröße: In einem breiteren Fenster
##        (21:9, 32:9) ist der GameFrame gleich groß, das Ergebnis bleibt
##        also identisch – breitere Fenster zeigen nur mehr Hintergrund.
## Zusammenspiel: Wird von BoardArea (scripts/view/board_area.gd) bei
##        jeder Größenänderung aufgerufen. Die Brettgröße kommt aus
##        BoardView.get_board_size(). Die Rechenregel wird in
##        tests/test_board_fit.gd getestet. Enthält keine Nodes, nur
##        reine Berechnung.
## Wo ändere ich was?:
##   - Die Einpass-Regel selbst: nur die Funktionen unten.
##     Achtung: zuerst den Test in tests/test_board_fit.gd ändern!
##   - Wie viel Prozent des Spielbereichs das Brett füllen darf:
##     GameConfig.BOARD_FILL_RATIO in scripts/config/game_config.gd.
## Lernhinweise:
##   - `static func` ist eine Funktion ohne Objekt: man ruft sie als
##     BoardFit.compute(...) auf, ohne dass vorher ein BoardFit erzeugt
##     werden muss. Dadurch ist sie leicht testbar.
##   - Ein Dictionary kann mehrere Werte zurückgeben, hier zwei:
##     {"scale": Skalierung als Zahl, "offset": Versatz als Vector2}.
class_name BoardFit
extends RefCounted


## Rechnet die einheitliche Skalierung und den zentrierten Versatz für
## das Einpassen des Bretts in den Spielbereich aus.
## Die Regel in Worten: Vom Spielbereich darf das Brett höchstens
## fill_ratio (Standard: GameConfig.BOARD_FILL_RATIO, also 95 Prozent)
## ausfüllen. Davon werden Breite und Höhe gegeneinander geprüft; die
## KLEINERE der beiden Skalen gewinnt. So passt das Brett in beide
## Richtungen hinein und bleibt unverzerrt (nur eine Skala für x und y).
## Der Versatz halbiert den Rest: links/rechts und oben/unten bleibt
## gleich viel Luft, das Brett steht mittig.
## [param board_size] Die Größe des Bretts in Pixeln (Breite, Höhe).
## [param frame_size] Die Größe des GameFrames in Pixeln. WICHTIG: immer
##        die GameFrame-Größe, nie die Fenstergröße.
## [param fill_ratio] Wie viel vom Spielbereich das Brett füllen darf
##        (0 bis 1, Standard: GameConfig.BOARD_FILL_RATIO).
## Rückgabe: Dictionary {"scale": float, "offset": Vector2}. Bei
##        ungültigen Größen (0 oder negativ) sicher {"scale": 0.0,
##        "offset": (0, 0)}, damit nie durch 0 geteilt wird.
static func compute(board_size: Vector2, frame_size: Vector2, fill_ratio: float = GameConfig.BOARD_FILL_RATIO) -> Dictionary:
	# Sonderfall (Guard Clause): Ohne gültige Größe gibt es nichts
	# einzupassen -> sichere 0 statt Division durch 0.
	if not _sind_groessen_gueltig(board_size) or not _sind_groessen_gueltig(frame_size):
		return {"scale": 0.0, "offset": Vector2.ZERO}

	# Schritt 1: Die einheitliche Skalierung bestimmen (der engeren Achse
	# folgen gelassen: die kleinere der beiden Skalen gewinnt).
	var skalierung: float = _einheitliche_skalierung(board_size, frame_size, fill_ratio)

	# Schritt 2: Den Versatz berechnen, damit das skalierte Brett mittig
	# steht. Beispiel: Spielbereich 1920 breit, skaliertes Brett 1600
	# breit -> Versatz x = (1920 - 1600) / 2 = 160 px.
	var versatz: Vector2 = _zentrierter_versatz(board_size, frame_size, skalierung)

	return {"scale": skalierung, "offset": versatz}


## Prüft, ob eine Größe (Breite, Höhe) zum Rechnen taugt: beide Werte
## müssen größer als 0 sein.
## [param groesse] Die zu prüfende Größe in Pixeln.
## Rückgabe: true, wenn Breite und Höhe beide größer als 0 sind.
static func _sind_groessen_gueltig(groesse: Vector2) -> bool:
	return groesse.x > 0.0 and groesse.y > 0.0


## Rechnet die einheitliche Skalierung: Wie groß darf das Brett pro
## Achse höchstens sein (Spielbereich mal fill_ratio), und welche der
## beiden nötigen Skalen (Breite, Höhe) ist die kleinere?
## Beispiel: Brett 1920x1496, Spielbereich 1920x1080, fill_ratio 0.95:
##   Skala Breite = (1920 * 0.95) / 1920 = 0.95
##   Skala Höhe   = (1080 * 0.95) / 1496 ≈ 0.69  <- die kleinere gewinnt
## [param board_size] Die Brettgröße in Pixeln.
## [param frame_size] Die GameFrame-Größe in Pixeln.
## [param fill_ratio] Der erlaubte Füll-Anteil des Spielbereichs (0 bis 1).
## Rückgabe: Die eine Skalierung für beide Achsen (nie verzerrt).
static func _einheitliche_skalierung(board_size: Vector2, frame_size: Vector2, fill_ratio: float) -> float:
	# Schritt 1: Die höchstens erlaubte Brettgröße auf jeder Achse.
	var max_brett_breite: float = frame_size.x * fill_ratio
	var max_brett_hoehe: float = frame_size.y * fill_ratio

	# Schritt 2: Die Skalierung, die jede Achse höchstens bräuchte.
	var skala_fuer_breite: float = max_brett_breite / board_size.x
	var skala_fuer_hoehe: float = max_brett_hoehe / board_size.y

	# Schritt 3: Die kleinere gewinnt: so passt das Brett in beide Richtungen.
	return min(skala_fuer_breite, skala_fuer_hoehe)


## Rechnet den Versatz, damit das skalierte Brett im Spielbereich mittig
## steht: Der Rest (Spielbereich minus skaliertes Brett) wird halbiert.
## [param board_size] Die Brettgröße in Pixeln (vor der Skalierung).
## [param frame_size] Die GameFrame-Größe in Pixeln.
## [param skalierung] Die einheitliche Skalierung (wie _einheitliche_skalierung).
## Rückgabe: Die Position (x, y) für das eingepasste Brett.
static func _zentrierter_versatz(board_size: Vector2, frame_size: Vector2, skalierung: float) -> Vector2:
	# Schritt 1: Die Größe des Bretts NACH der Skalierung.
	var skalierte_brett_groesse: Vector2 = board_size * skalierung

	# Schritt 2: Den übrigen Platz halbieren (links/rechts, oben/unten).
	return (frame_size - skalierte_brett_groesse) / 2.0