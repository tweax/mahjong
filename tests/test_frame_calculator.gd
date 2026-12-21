## test_frame_calculator.gd
##
## Zweck: Test für die Rechenklasse FrameCalculator (Aufgabe T08). Der
##        FrameCalculator berechnet den Spielbereich (GameFrame): das
##        größte 16:9-Rechteck, das ins Fenster passt und zentriert wird.
##        Diese Tests prüfen genau diese Regel mit Beispielen aus der
##        Spezifikation und mit Grenzen (ungültige Größen).
## Zusammenspiel: Der Test-Runner (tests/run_tests.gd) findet diese Datei
##        über den Namen "test_*.gd" und ruft alle test_-Methoden auf.
##        Getestet wird scripts/view/frame_calculator.gd.
## Wo ändere ich was?:
##   - Neue Testauflösung prüfen: eine neue test_-Methode nach dem Muster
##     anlegen (Fenstergröße und erwartetes Rechteck einsetzen).
## Lernhinweise:
##   - Ein Rect2 ist ein Rechteck: Position (x, y) plus Größe (Breite,
##     Höhe). Verglichen wird mit is_equal_approx(), weil gerechnete
##     Fließkommazahlen kleine Rundungsunterschiede haben können.
extends TestBase

## Prüft den Spezialfall: Das Fenster hat genau die Referenzgröße 16:9.
## Dann füllt das Spielfeld das ganze Fenster aus, ohne Versatz.
func test_fenster_genau_16_9() -> void:
	var spielfeld: Rect2 = FrameCalculator.compute_frame_rect(Vector2(1920, 1080), Vector2(1920, 1080))
	assert_true(spielfeld.is_equal_approx(Rect2(0, 0, 1920, 1080)), "Bei 1920x1080 muss das Spielfeld das ganze Fenster sein")

## Prüft ein 21:9-Fenster (2560x1080), wie im Beispiel der Spezifikation.
## Das Spielfeld bleibt 1920x1080 und wird seitlich zentriert:
## (2560 - 1920) / 2 = 320 Pixel links und rechts daneben (Hintergrund).
func test_breites_fenster_21_9() -> void:
	var spielfeld: Rect2 = FrameCalculator.compute_frame_rect(Vector2(2560, 1080), Vector2(1920, 1080))
	assert_true(spielfeld.is_equal_approx(Rect2(320, 0, 1920, 1080)), "Bei 2560x1080 muss das Spielfeld bei x=320 zentriert liegen")

## Prüft ein 32:9-Super-Ultrawide-Fenster (3840x1080).
## Wieder bleibt die Höhe 1080 maßgeblich; x = (3840 - 1920) / 2 = 960.
func test_sehr_breites_fenster_32_9() -> void:
	var spielfeld: Rect2 = FrameCalculator.compute_frame_rect(Vector2(3840, 1080), Vector2(1920, 1080))
	assert_true(spielfeld.is_equal_approx(Rect2(960, 0, 1920, 1080)), "Bei 3840x1080 muss das Spielfeld bei x=960 zentriert liegen")

## Prüft ein höheres Fenster (16:10, 1920x1200), wie in der Spezifikation.
## Jetzt begrenzt die Breite: Höhe = 1920 / (1920/1080) = 1080.
## Der Versatz liegt oben und unten: y = (1200 - 1080) / 2 = 60.
func test_hoeheres_fenster_16_10() -> void:
	var spielfeld: Rect2 = FrameCalculator.compute_frame_rect(Vector2(1920, 1200), Vector2(1920, 1080))
	assert_true(spielfeld.is_equal_approx(Rect2(0, 60, 1920, 1080)), "Bei 1920x1200 muss das Spielfeld bei y=60 zentriert liegen")

## Prüft ein schmales, hohes Fenster (1280x1080).
## Breite begrenzt: Höhe = 1280 / (1920/1080) = 720; y = (1080 - 720) / 2 = 180.
func test_schmales_fenster() -> void:
	var spielfeld: Rect2 = FrameCalculator.compute_frame_rect(Vector2(1280, 1080), Vector2(1920, 1080))
	assert_true(spielfeld.is_equal_approx(Rect2(0, 180, 1280, 720)), "Bei 1280x1080 muss das Spielfeld bei y=180 zentriert liegen")

## Prüft 4K (3840x2160): ebenfalls exakt 16:9, also volles Fenster.
func test_fenster_4k() -> void:
	var spielfeld: Rect2 = FrameCalculator.compute_frame_rect(Vector2(3840, 2160), Vector2(1920, 1080))
	assert_true(spielfeld.is_equal_approx(Rect2(0, 0, 3840, 2160)), "Bei 3840x2160 muss das Spielfeld das ganze Fenster sein")
## Prüft eine andere Referenzgröße (4:3 statt 16:9).
## Fenster 1600x1200 passt exakt; Fenster 1600x900 ist zu hoch für 4:3:
## Höhe = 900, Breite = 900 * 4/3 = 1200, x = (1600 - 1200) / 2 = 200.
func test_andere_referenzgroesse_4_3() -> void:
	var referenz_4_3: Vector2 = Vector2(800, 600)
	var volles_fenster: Rect2 = FrameCalculator.compute_frame_rect(Vector2(1600, 1200), referenz_4_3)
	assert_true(volles_fenster.is_equal_approx(Rect2(0, 0, 1600, 1200)), "1600x1200 passt exakt ins 4:3-Spielfeld")
	var schmales_fenster: Rect2 = FrameCalculator.compute_frame_rect(Vector2(1600, 900), referenz_4_3)
	assert_true(schmales_fenster.is_equal_approx(Rect2(200, 0, 1200, 900)), "1600x900 muss das 4:3-Spielfeld bei x=200 zentrieren")

## Prüft die Grenzen: Ungültige Größen (0 oder negativ) liefern ein
## leeres Rechteck statt wirrer Zahlen. So kann kein Absturz entstehen.
func test_ungueltige_groessen() -> void:
	var leeres_rechteck: Rect2 = Rect2()
	assert_true(FrameCalculator.compute_frame_rect(Vector2(0, 0), Vector2(1920, 1080)).is_equal_approx(leeres_rechteck), "Fenster 0x0 muss ein leeres Rechteck ergeben")
	assert_true(FrameCalculator.compute_frame_rect(Vector2(1920, 0), Vector2(1920, 1080)).is_equal_approx(leeres_rechteck), "Fensterhoehe 0 muss ein leeres Rechteck ergeben")
	assert_true(FrameCalculator.compute_frame_rect(Vector2(-100, 500), Vector2(1920, 1080)).is_equal_approx(leeres_rechteck), "Negative Fensterbreite muss ein leeres Rechteck ergeben")
	assert_true(FrameCalculator.compute_frame_rect(Vector2(1920, 1080), Vector2(0, 1080)).is_equal_approx(leeres_rechteck), "Referenzbreite 0 muss ein leeres Rechteck ergeben")

## Prüft die Grundregel für viele Fenstergrößen gleichzeitig:
## 1. Das Spielfeld behält immer das Seitenverhältnis der Referenz.
## 2. Das Spielfeld liegt immer mittig im Fenster.
## 3. Das Spielfeld ist nie größer als das Fenster.
func test_grundregel_viele_groessen() -> void:
	var referenz: Vector2 = Vector2(1920, 1080)
	var referenz_verhaeltnis: float = referenz.x / referenz.y
	var fenster_groessen: Array[Vector2] = [
		Vector2(1280, 720), Vector2(1366, 768), Vector2(1920, 1200),
		Vector2(2560, 1080), Vector2(3440, 1440), Vector2(3840, 2160),
		Vector2(800, 600), Vector2(1024, 768),
	]
	for fenster_groesse: Vector2 in fenster_groessen:
		var spielfeld: Rect2 = FrameCalculator.compute_frame_rect(fenster_groesse, referenz)
		var spielfeld_verhaeltnis: float = spielfeld.size.x / spielfeld.size.y
		assert_true(is_equal_approx(spielfeld_verhaeltnis, referenz_verhaeltnis), "Seitenverhaeltnis muss erhalten bleiben bei " + str(fenster_groesse))
		var ist_zentriert_x: bool = is_equal_approx(spielfeld.position.x, (fenster_groesse.x - spielfeld.size.x) / 2.0)
		var ist_zentriert_y: bool = is_equal_approx(spielfeld.position.y, (fenster_groesse.y - spielfeld.size.y) / 2.0)
		assert_true(ist_zentriert_x and ist_zentriert_y, "Spielfeld muss mittig liegen bei " + str(fenster_groesse))
		var passt_ins_fenster: bool = spielfeld.size.x <= fenster_groesse.x + 0.01 and spielfeld.size.y <= fenster_groesse.y + 0.01
		assert_true(passt_ins_fenster, "Spielfeld darf nicht groesser als das Fenster sein bei " + str(fenster_groesse))