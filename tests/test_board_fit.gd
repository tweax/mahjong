## test_board_fit.gd
##
## Zweck: Prüft die Einpass-Rechnung des Bretts in den Spielbereich
##        (BoardFit.compute, Aufgabe T23). Die wichtigsten Regeln:
##        1. In jedem BREITEREN Fenster (21:9, 32:9) bleibt der
##           GameFrame gleich groß (1920x1080) und das Ergebnis von
##           compute ist in allen breiten Fenstern IDENTISCH.
##        2. Das Brett passt immer komplett in den GameFrame.
##        3. Das Brett ist im GameFrame zentriert.
##        4. Die Skalierung ist einheitlich (x gleich y, nie verzerrt).
##        5. Ein leeres Brett oder ein ungültiger Spielbereich (0 oder
##           negativ) ergeben eine sichere 0, statt wirrer Zahlen.
## Zusammenspiel: Testet scripts/view/board_fit.gd und nutzt
##        FrameCalculator (scripts/view/frame_calculator.gd), um aus
##        einer Fenstergröße die GameFrame-Größe zu rechnen – genau wie
##        es später das Spiel tut. Der Test-Runner
##        tests/run_tests.gd findet diese Datei automatisch.
## Wo ändere ich was?:
##   - Die Einpass-Regel: erst DENEN hier im Test anpassen, dann den Code
##     in scripts/view/board_fit.gd.
##   - Wie viel Prozent des Spielbereichs das Brett füllen darf:
##     GameConfig.BOARD_FILL_RATIO in scripts/config/game_config.gd.
extends TestBase

## Eine typische Brettgröße in Pixeln (Turtle-Layout, wie sie
## BoardView.get_board_size() liefert: 1920 breit, 1496 hoch).
const BRETT_GROESSE: Vector2 = Vector2(1920, 1496)

## Die Fenstergrößen, die laut Akzeptanzkriterien geprüft werden.
## 2520x1080 ist 21:9, 3840x1080 ist 32:9, 1920x1200 ist 16:10.
const FENSTER_BREIT: Array[Vector2i] = [
	Vector2i(1920, 1080), Vector2i(2520, 1080), Vector2i(3840, 1080)
]
const FENSTER_ANDERE: Array[Vector2i] = [
	Vector2i(1280, 720), Vector2i(1920, 1200)
]


## Rechnet aus einer Fenstergröße die Größe des GameFrames, genau wie
## im Spiel: FrameCalculator liefert das größte 16:9-Rechteck im Fenster.
## [param fenster_groesse] Die Fenstergröße in Pixeln.
## Rückgabe: Die GameFrame-Größe (nur die Größe, ohne Position).
func _spielbereichs_groesse(fenster_groesse: Vector2i) -> Vector2:
	var spielbereich: Rect2 = FrameCalculator.compute_frame_rect(
		Vector2(fenster_groesse), GameConfig.REFERENCE_SIZE)
	return spielbereich.size


## Akzeptanzkriterium 1: In jedem BREITEREN Fenster bleibt der GameFrame
## gleich groß (1920x1080) und compute liefert in allen drei Fenstern
## genau dieselben Werte. Deshalb ist das Spielfeld in 21:9 und 32:9
## gleich groß wie in 16:9 – nur der Hintergrund ist breiter.
func test_breite_fenster_liefern_identisches_ergebnis() -> void:
	var erstes_ergebnis: Dictionary = {}

	for fenster in FENSTER_BREIT:
		var spielfeld_groesse: Vector2 = _spielbereichs_groesse(fenster)

		# Der GameFrame muss in allen Fenstern genau 1920x1080 sein.
		assert_eq(spielfeld_groesse, Vector2(1920, 1080),
			"GameFrame muss in Fenster " + str(fenster) + " die Größe 1920x1080 haben")

		var ergebnis: Dictionary = BoardFit.compute(BRETT_GROESSE, spielfeld_groesse)

		if erstes_ergebnis.is_empty():
			erstes_ergebnis = ergebnis
			continue

		# Identische Eingabe (gleicher GameFrame) muss identisches Ergebnis liefern.
		assert_eq(ergebnis["scale"], erstes_ergebnis["scale"],
			"Die Skalierung muss in allen breiten Fenstern gleich sein")
		assert_eq(ergebnis["offset"], erstes_ergebnis["offset"],
			"Der Versatz muss in allen breiten Fenstern gleich sein")


## Akzeptanzkriterium 2: Das Brett passt komplett in den GameFrame.
## Geprüft für 1280x720 (kleines 16:9-Fenster) und 1920x1200 (16:10,
## etwas höher als 16:9). Der skalierte Brettabstand (Brettgröße mal
## Skalierung) darf die GameFrame-Größe nie überschreiten.
func test_brett_passt_komplett_in_den_spielfeldbereich() -> void:
	for fenster in FENSTER_ANDERE:
		var spielfeld_groesse: Vector2 = _spielbereichs_groesse(fenster)
		var ergebnis: Dictionary = BoardFit.compute(BRETT_GROESSE, spielfeld_groesse)
		var skalierung: float = ergebnis["scale"]

		# Eine echte Skalierung muss gebraucht werden (0 hätte nichts gezeigt).
		assert_true(skalierung > 0.0,
			"Die Skalierung muss größer als 0 sein (Fenster " + str(fenster) + ")")

		var skalierte_brett_breite: float = BRETT_GROESSE.x * skalierung
		var skalierte_brett_hoehe: float = BRETT_GROESSE.y * skalierung

		assert_true(skalierte_brett_breite <= spielfeld_groesse.x,
			"Das skalierte Brett darf nicht breiter als der GameFrame sein (Fenster " + str(fenster) + ")")
		assert_true(skalierte_brett_hoehe <= spielfeld_groesse.y,
			"Das skalierte Brett darf nicht höher als der GameFrame sein (Fenster " + str(fenster) + ")")


## Akzeptanzkriterium 3: Das skalierte Brett ist im GameFrame ZENTRIERT.
## Prüfregel: Der linke/obere Rand (Versatz) und der rechte/untere Rest
## (GameFrame minus skaliertes Brett) müssen auf jeder Achse gleich sein.
## Beispiel: GameFrame 1920 breit, skaliertes Brett 1600 breit,
## dann muss der Versatz x = (1920 - 1600) / 2 = 160 sein.
func test_brett_ist_zentriert() -> void:
	for fenster in FENSTER_ANDERE:
		var spielfeld_groesse: Vector2 = _spielbereichs_groesse(fenster)
		var ergebnis: Dictionary = BoardFit.compute(BRETT_GROESSE, spielfeld_groesse)
		var skalierung: float = ergebnis["scale"]
		var versatz: Vector2 = ergebnis["offset"]

		var rest_x: float = spielfeld_groesse.x - BRETT_GROESSE.x * skalierung
		var rest_y: float = spielfeld_groesse.y - BRETT_GROESSE.y * skalierung

		# links gleich rechts bzw. oben gleich unten (is_equal_approx fängt Rundung ab).
		assert_true(is_equal_approx(versatz.x, rest_x / 2.0),
			"Der horizontale Versatz muss die Hälfte des Rests sein (Fenster " + str(fenster) + ")")
		assert_true(is_equal_approx(versatz.y, rest_y / 2.0),
			"Der vertikale Versatz muss die Hälfte des Rests sein (Fenster " + str(fenster) + ")")


## Akzeptanzkriterium 4: Die Skalierung ist EINHEITLICH, das Brett wird
## also nie verzerrt. Diese Prüfung leitet die skalierte Brettgröße
## UNABHÄNGIG vom gelieferten "scale"-Wert her: Ein zentriertes Brett
## hat auf jeder Achse links und rechts (oben und unten) dieselbe Luft,
## also ist "Spielbereich minus 2 mal Versatz" genau die skalierte
## Brettgröße. Nur wenn deren Seitenverhältnis dem der Original-Brett-
## größe entspricht, war die Skalierung einheitlich. Eine verzerrte
## Implementierung (andere Skala für x als für y) hätte hier ein
## abweichendes Verhältnis, und der Test würde fehlschlagen.
## Beispiel: Spielbereich 1920x1080, Versatz (160, 0)
##   -> abgeleitete Brettgröße (1920 - 320, 1080 - 0) = 1600x1080.
func test_skalierung_verzerrt_nicht() -> void:
	var spielfeld_groesse: Vector2 = Vector2(1920, 1080)
	var ergebnis: Dictionary = BoardFit.compute(BRETT_GROESSE, spielfeld_groesse)
	var skalierung: float = ergebnis["scale"]
	var versatz: Vector2 = ergebnis["offset"]

	# Schritt 1: Erst prüfen, dass überhaupt skaliert wurde (0 hätte nichts gezeigt).
	assert_true(skalierung > 0.0,
		"Die Skalierung muss für den Verzerrungs-Test größer als 0 sein")

	# Schritt 2: Die skalierte Brettgröße NUR aus Versatz und Spielbereich
	# herleiten (nicht aus "scale"), damit die Prüfung echte Ergebniswerte
	# vergleicht und nicht sich selbst bestätigt.
	var abgeleitete_brett_breite: float = spielfeld_groesse.x - 2.0 * versatz.x
	var abgeleitete_brett_hoehe: float = spielfeld_groesse.y - 2.0 * versatz.y

	# Schritt 3: Seitenverhältnis der abgeleiteten Größe gegen das Original.
	var ursprungs_verhaeltnis: float = BRETT_GROESSE.x / BRETT_GROESSE.y
	var abgeleitetes_verhaeltnis: float = abgeleitete_brett_breite / abgeleitete_brett_hoehe

	assert_true(is_equal_approx(ursprungs_verhaeltnis, abgeleitetes_verhaeltnis),
		"Das Seitenverhältnis der aus dem Versatz abgeleiteten Brettgröße muss dem Original entsprechen")


## Sonderfall: Ein leeres Brett (Größe 0) ergibt eine sichere 0 und
## keinen wirren Versatz, statt durch Division durch 0 einen Fehler.
func test_leeres_brett_ist_sicher() -> void:
	var ergebnis: Dictionary = BoardFit.compute(Vector2.ZERO, Vector2(1920, 1080))

	assert_eq(ergebnis["scale"], 0.0, "Ein leeres Brett muss die Skalierung 0 ergeben")
	assert_eq(ergebnis["offset"], Vector2.ZERO, "Ein leeres Brett muss den Versatz (0, 0) ergeben")


## Grenzfall: Ein ungültiger Spielbereich (GameFrame) ergibt ebenfalls
## sichere 0 statt wirrer Zahlen. Der Guard in BoardFit.compute() prüft
## beide Größen, hier wird der Teil für den GameFrame geprüft: Größe 0
## und eine negative Komponente müssen beide {"scale": 0.0, "offset": (0, 0)}
## liefern – wie test_leeres_brett_ist_sicher das für das Brett prüft.
func test_ungueltiger_spielfeldbereich_ist_sicher() -> void:
	# Fall 1: GameFrame-Größe 0 – es gibt keinen Platz zum Einpassen.
	var ergebnis_leer: Dictionary = BoardFit.compute(BRETT_GROESSE, Vector2.ZERO)
	assert_eq(ergebnis_leer["scale"], 0.0,
		"Ein GameFrame mit Größe 0 muss die Skalierung 0 ergeben")
	assert_eq(ergebnis_leer["offset"], Vector2.ZERO,
		"Ein GameFrame mit Größe 0 muss den Versatz (0, 0) ergeben")

	# Fall 2: GameFrame mit negativer Breite – ebenfalls ungültig, muss sichere 0 liefern.
	var ergebnis_negativ: Dictionary = BoardFit.compute(BRETT_GROESSE, Vector2(-1920.0, 1080.0))
	assert_eq(ergebnis_negativ["scale"], 0.0,
		"Ein GameFrame mit negativer Größe muss die Skalierung 0 ergeben")
	assert_eq(ergebnis_negativ["offset"], Vector2.ZERO,
		"Ein GameFrame mit negativer Größe muss den Versatz (0, 0) ergeben")