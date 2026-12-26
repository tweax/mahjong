## test_frame_calculator.gd
##
## Zweck: Test für die Rechenklasse FrameCalculator (Aufgabe T08). Der
##        FrameCalculator berechnet den Spielbereich (GameFrame): das
##        größte 16:9-Rechteck, optional verkleinert um fill_ratio (Korrektur K26),
##        das ins Fenster passt und zentriert wird.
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

## Prüft (K26): Mit fill_ratio 1.0 bleibt alles wie bisher: Das größte
## 16:9-Rechteck füllt das 16:9-Fenster 1920x1080 komplett aus.
## Warum: Der Standardwert 1.0 darf das bisherige Verhalten nicht ändern.
func test_fill_ratio_1_0_volle_groesse() -> void:
	var spielfeld: Rect2 = FrameCalculator.compute_frame_rect(Vector2(1920, 1080), Vector2(1920, 1080), 1.0)
	assert_true(spielfeld.is_equal_approx(Rect2(0, 0, 1920, 1080)), "Ratio 1.0 bei 1920x1080 muss Rect(0, 0, 1920, 1080) ergeben")

## Prüft (K26): Ratio 0.85 verkleinert im 16:9-Fenster 1920x1080 auf
## 1920*0.85 = 1632 breit und 1080*0.85 = 918 hoch, zentriert bei
## x=(1920-1632)/2=144 und y=(1080-918)/2=81.
## Warum: Der Entwickler will im Vollbild/großem Fenster etwas kleiner
## spielen, mit dem Hintergrund rundherum sichtbar.
func test_fill_ratio_0_85_in_16_9() -> void:
	var spielfeld: Rect2 = FrameCalculator.compute_frame_rect(Vector2(1920, 1080), Vector2(1920, 1080), 0.85)
	assert_true(spielfeld.is_equal_approx(Rect2(144, 81, 1632, 918)), "Ratio 0.85 bei 1920x1080 muss Rect(144, 81, 1632, 918) ergeben")

## Prüft (K26): Im 21:9-Fenster (2520x1080) ist der Spielbereich mit
## Ratio 0.85 genauso groß wie im 16:9-Fall (1632x918), nur der Versatz
## ist größer: x=(2520-1632)/2=444, y=(1080-918)/2=81.
## Warum: Breitere Fenster sollen nur mehr Hintergrund zeigen; die
## Spielbereichsgröße bleibt unabhängig vom Seitenverhältnis des Fensters.
func test_fill_ratio_0_85_in_21_9_gleiche_groesse_wie_16_9() -> void:
	var spielfeld_21_9: Rect2 = FrameCalculator.compute_frame_rect(Vector2(2520, 1080), Vector2(1920, 1080), 0.85)
	assert_true(spielfeld_21_9.is_equal_approx(Rect2(444, 81, 1632, 918)), "Ratio 0.85 bei 2520x1080 muss Rect(444, 81, 1632, 918) ergeben")
	var spielfeld_16_9: Rect2 = FrameCalculator.compute_frame_rect(Vector2(1920, 1080), Vector2(1920, 1080), 0.85)
	assert_true(spielfeld_21_9.size.is_equal_approx(spielfeld_16_9.size), "Die Größe muss in 21:9 identisch zu 16:9 sein (nur der Hintergrund wird breiter)")

## Prüft (K26): Im höheren Fenster 16:10 (1920x1200) mit Ratio 0.85:
## Das größte Rechteck ist 1920x1080, verkleinert 1632x918, zentriert bei
## x=(1920-1632)/2=144 und y=(1200-918)/2=141.
## Warum: Auch bei anderen Fensterseitenverhältnissen wird korrekt
## verkleinert und zentriert.
func test_fill_ratio_0_85_in_16_10() -> void:
	var spielfeld: Rect2 = FrameCalculator.compute_frame_rect(Vector2(1920, 1200), Vector2(1920, 1080), 0.85)
	assert_true(spielfeld.is_equal_approx(Rect2(144, 141, 1632, 918)), "Ratio 0.85 bei 1920x1200 muss Rect(144, 141, 1632, 918) ergeben")

## Prüft (K26): Ungültige fill_ratio-Werte werden begrenzt: 0.2 wird wie
## 0.5 behandelt (960x540, zentriert bei x=480, y=270), 1.5 wird wie 1.0
## behandelt (volles Fenster).
## Warum: Ein Tippfehler in GameConfig.FRAME_FILL_RATIO darf den
## Spielbereich nicht winzig oder größer als das größte Rechteck machen.
func test_fill_ratio_wird_begrenzt() -> void:
	var klein: Rect2 = FrameCalculator.compute_frame_rect(Vector2(1920, 1080), Vector2(1920, 1080), 0.2)
	var grenze_unten: Rect2 = FrameCalculator.compute_frame_rect(Vector2(1920, 1080), Vector2(1920, 1080), 0.5)
	assert_true(klein.is_equal_approx(grenze_unten), "Ratio 0.2 muss auf 0.5 begrenzt werden")
	assert_true(klein.is_equal_approx(Rect2(480, 270, 960, 540)), "Begrenzte Ratio 0.5 bei 1920x1080 muss Rect(480, 270, 960, 540) ergeben")
	var gross: Rect2 = FrameCalculator.compute_frame_rect(Vector2(1920, 1080), Vector2(1920, 1080), 1.5)
	assert_true(gross.is_equal_approx(Rect2(0, 0, 1920, 1080)), "Ratio 1.5 muss auf 1.0 begrenzt werden (volles Fenster)")