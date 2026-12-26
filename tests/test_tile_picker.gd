## test_tile_picker.gd
##
## Zweck: Prüft die Treffer-Erkennung des TilePickers (Aufgabe T24):
##        TilePicker.pick() soll den Stein unter einem Punkt in
##        Brettkoordinaten finden. Die wichtigsten Regeln:
##        1. Trefferfläche ist das Rechteck aus BoardGeometry.tile_position()
##           mit Größe GameConfig.TILE_SIZE; bei Überlappung gewinnt der
##           Stein mit der höheren Ebene (z).
##        2. Entfernte Steine werden nie gefunden.
##        3. Punkte außerhalb aller Steine ergeben null.
##        4. Die Rechteckgrenzen sind eindeutig: linke/obere Kante gehört
##           zum Rechteck, rechte/untere Kante nicht (Konvention von
##           Rect2.has_point). So überlappen sich aneinandergrenzende
##           Trefferflächen nie doppelt.
##        5. Leeres Brett oder nur entfernte Steine ergeben null.
##        Die Zahlen unten sind bewusst aus dem Spec hardcoded nachgerechnet
##        (nicht mit BoardGeometry berechnet), damit der Test die Regel
##        unabhängig prüft - siehe Zahlenbeispiel in docs/spec/phase_3_brett.md.
## Zusammenspiel: Testet scripts/view/tile_picker.gd; nutzt Board als
##        Datengrundlage und GameConfig/BoardGeometry als rechnerische
##        Grundlage der Rechtecke. Der Test-Runner tests/run_tests.gd
##        findet diese Datei automatisch (Muster test_*.gd).
## Wo ändere ich was?:
##   - Die Treffer-Regel: ZUERST hier im Test anpassen, dann der Code in
##     scripts/view/tile_picker.gd.
##   - Steingröße/Rasterweite der Rechtecke: GameConfig in
##     scripts/config/game_config.gd - danach auch die hardcoded Zahlen
##     in diesem Test nachrechnen.
extends TestBase


## Baut das Beispiel-Brett aus docs/spec/phase_3_brett.md (T24):
## Stein A (4, 2, Ebene 0), Stein B (4, 2, Ebene 1, liegt über A) und
## Stein C (4, 2, Ebene 2), der bereits entfernt ist und ignoriert werden muss.
func _beispiel_brett() -> Board:
	var brett := Board.new()
	brett.setup([Vector3i(4, 2, 0), Vector3i(4, 2, 1), Vector3i(4, 2, 2)])
	# Stein C ist bereits entfernt (removed = true) und darf nie gefunden werden.
	var stein_c := brett.get_tile_at(4, 2, 2)
	stein_c.removed = true
	return brett


## Zahlenbeispiel aus dem Spec: (300, 250) liegt in den Rechtecken von A und B
## (und im entfernten C). Gewinnen muss B - die höhere Ebene.
func test_zahlenbeispiel_findet_den_stein_der_hoeheren_ebene() -> void:
	var brett := _beispiel_brett()
	var stein_a := brett.get_tile_at(4, 2, 0)
	var stein_b := brett.get_tile_at(4, 2, 1)
	var stein_c := brett.get_tile_at(4, 2, 2)

	# Rechtecke (hardcoded nachgerechnet, CELL_SIZE = 64x88, LAYER_OFFSET = -8,-8):
	#   A: Ebene 0 -> oben links (4*64, 2*88) = (256, 176), bis (384, 352).
	#   B: Ebene 1 -> (256-8, 176-8) = (248, 168), bis (376, 344).
	#   C: Ebene 2 -> (256-16, 176-16) = (240, 160), bis (368, 336), aber entfernt.
	# Punkt (300, 250) liegt in A und B; C wäre auch getroffen, ist aber entfernt.
	var picked := TilePicker.pick(brett, Vector2(300, 250))
	assert_true(picked != null, "Punkt (300, 250) liegt in Stein B - ein Stein muss gefunden werden")
	if picked == null:
		return
	assert_eq(picked, stein_b, "Bei überlappenden Steinen gewinnt die höhere Ebene: (300, 250) muss Stein B liefern")
	assert_true(picked != stein_a, "Stein A (Ebene 0) darf nicht gewonnen haben - B (Ebene 1) liegt darüber")
	assert_true(picked != stein_c, "Der entfernte Stein C darf nie gefunden werden")


## Entfernte Steine werden nie gefunden: Auf einem Brett, das nur aus einem
## entfernten Stein besteht, ist jeder Punkt frei (null).
func test_entfernter_stein_wird_nie_gefunden() -> void:
	var brett := Board.new()
	brett.setup([Vector3i(4, 2, 0)])
	var stein := brett.get_tile_at(4, 2, 0)
	stein.removed = true
	# (320, 264) ist die Mitte des Stein-Rechtecks (256, 176) bis (384, 352).
	var picked := TilePicker.pick(brett, Vector2(320, 264))
	assert_eq(picked, null, "Ein entfernter Stein in der Treffermitte muss null ergeben")


## Klicks neben dem Brett (außerhalb aller Rechtecke) ergeben null.
func test_punkt_ausserhalb_aller_steine_liefert_null() -> void:
	var brett := _beispiel_brett()
	# (400, 250): rechts neben A (A endet bei x = 384) und neben B (endet bei 376).
	var picked_rechts := TilePicker.pick(brett, Vector2(400, 250))
	assert_eq(picked_rechts, null, "Punkt (400, 250) liegt rechts neben allen Steinen - erwartet null")
	# (-10, 100): links/oberhalb aller Rechtecke (alle starten bei x >= 240, y >= 160).
	var picked_links := TilePicker.pick(brett, Vector2(-10, 100))
	assert_eq(picked_links, null, "Punkt (-10, 100) liegt außerhalb des Bretts - erwartet null")


## Akzeptanzkriterium Skalierung: Derselbe sichtbare Klickpunkt muss bei
## unterschiedlicher Skalierung/Versatz (Umrechnung durch den Aufrufer, K20)
## denselben Stein liefern. Beispiel aus dem Spec:
##   Skala 1.0, Versatz (0, 0):    Bildschirm (300, 250) -> Brett (300, 250).
##   Skala 0.5, Versatz (160, 90): Bildschirm (310, 215) -> Brett ((310-160)/0.5, (215-90)/0.5) = (300, 250).
func test_skalierung_und_versatz_liefern_denselben_stein() -> void:
	var brett := _beispiel_brett()

	# Fall 1: Skalierung 1.0, Versatz (0, 0) - Bildschirm = Brett-Koordinaten.
	var brett_punkt_1 := (Vector2(300, 250) - Vector2(0, 0)) / Vector2(1.0, 1.0)
	assert_eq(brett_punkt_1, Vector2(300, 250), "Umrechnung Fall 1: Bildschirm (300, 250) muss Brett (300, 250) ergeben")

	# Fall 2: Skalierung 0.5, Versatz (160, 90).
	var brett_punkt_2 := (Vector2(310, 215) - Vector2(160, 90)) / Vector2(0.5, 0.5)
	assert_eq(brett_punkt_2, Vector2(300, 250), "Umrechnung Fall 2: Bildschirm (310, 215) muss Brett (300, 250) ergeben")

	# Beide Brett-Punkte sind identisch - pick muss in beiden Fällen Stein B liefern.
	var picked_1 := TilePicker.pick(brett, brett_punkt_1)
	var picked_2 := TilePicker.pick(brett, brett_punkt_2)
	assert_eq(picked_1, picked_2, "Gleicher Brett-Punkt bei verschiedener Skalierung muss denselben Stein liefern")
	assert_true(picked_1 != null and picked_2 != null, "Beide Klickpunkte müssen einen Stein treffen")
	if picked_1 == null or picked_2 == null:
		return
	assert_eq(picked_1, brett.get_tile_at(4, 2, 1), "Beide Klickpunkte müssen Stein B (Ebene 1) liefern")


## Die Rechteckgrenzen sind eindeutig (Godot-Konvention von Rect2.has_point):
## linke und obere Kante gehören zum Rechteck, rechte und untere Kante nicht.
## Dadurch überlappen sich aneinandergrenzende Trefferflächen nie doppelt.
func test_rechteckgrenzen_sind_eindeutig() -> void:
	var brett := _beispiel_brett()
	var stein_a := brett.get_tile_at(4, 2, 0)
	var stein_b := brett.get_tile_at(4, 2, 1)

	# (248, 168) ist die obere linke Ecke von B: gehört zu B (Kanten links/oben).
	var picked_ecke := TilePicker.pick(brett, Vector2(248, 168))
	assert_eq(picked_ecke, stein_b, "Die obere linke Ecke (248, 168) gehört zu Stein B")

	# (376, 250) liegt auf der RECHTEN Kante von B (B endet bei x = 376, exklusiv),
	# aber noch in A (A reicht bis x = 384). Erwartung: A, nicht B.
	var picked_rechte_kante := TilePicker.pick(brett, Vector2(376, 250))
	assert_eq(picked_rechte_kante, stein_a, "Die rechte Kante (x = 376) gehört nicht mehr zu B, sondern trifft A")

	# (300, 344) liegt auf der UNTEREN Kante von B (B endet bei y = 344, exklusiv),
	# aber noch in A (A reicht bis y = 352). Erwartung: A.
	var picked_untere_kante := TilePicker.pick(brett, Vector2(300, 344))
	assert_eq(picked_untere_kante, stein_a, "Die untere Kante (y = 344) gehört nicht mehr zu B, sondern trifft A")


## Ein leeres Brett hat keine Steine - jeder Punkt ergibt null.
func test_leeres_brett_liefert_null() -> void:
	var brett := Board.new()
	var picked := TilePicker.pick(brett, Vector2(300, 250))
	assert_eq(picked, null, "Auf einem leeren Brett darf pick nie einen Stein liefern")