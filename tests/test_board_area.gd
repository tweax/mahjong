## test_board_area.gd
##
## Zweck: Prüft die Umrechnung von Maus- in Brett-Koordinaten (Aufgabe K20):
##        BoardArea.zu_brettkoordinaten() rechnet einen Bildschirm-Punkt
##        ( relativ zur BoardArea) mit Versatz und Skalierung aus dem
##        BoardFit-Ergebnis in einen Punkt in Brettkoordinaten zurück:
##          brett_punkt = (maus_position - versatz) / skalierung
##        Die Zahlen unten sind bewusst aus dem Spec hardcoded nachgerechnet
##        (Zahlenbeispiel in docs/spec/korrekturen.md, K20), damit der Test
##        die Regel unabhängig prüft. Der Klick-Teil (_gui_input und die
##        Signale tile_clicked/tile_hovered) bleibt manuell getestet.
## Zusammenspiel: Testet die statische Funktion in scripts/view/board_area.gd;
##        nutzt dieselben Werte wie BoardFit.compute() (Skala/Versatz), die
##        BoardArea auf die BoardView anwend. Der Test-Runner
##        tests/run_tests.gd findet diese Datei automatisch (Muster test_*.gd).
## Wo ändere ich was?:
##   - Die Umrechnungs-Regel: ZUERST hier im Test anpassen, dann der Code in
##     scripts/view/board_area.gd (Funktion zu_brettkoordinaten).
##   - Skala/Versatz selbst: scripts/view/board_fit.gd (Test dort!).
extends TestBase


## Fall 1 aus dem Zahlenbeispiel: Skalierung 1.0, Versatz (0, 0) - dann ist
## Bildschirm-Punkt gleich Brett-Punkt (das Brett steht unskaliert am
## eigenen Ursprung).
func test_umrechnung_ohne_versatz_und_skalierung() -> void:
	var brett_punkt := BoardArea.zu_brettkoordinaten(Vector2(300, 250), Vector2(0, 0), 1.0)
	assert_eq(brett_punkt, Vector2(300, 250), "Skala 1.0 und Versatz (0, 0): Bildschirm (300, 250) muss Brett (300, 250) ergeben")


## Fall 2 aus dem Zahlenbeispiel (K20): Skalierung 0.5, Versatz (160, 90).
## Die BoardView steht halb groß bei (160, 90). Maus auf (310, 215) rechnet
## sich zurück auf ((310 - 160) / 0.5, (215 - 90) / 0.5) = (300, 250).
func test_zahlenbeispiel_aus_dem_spec() -> void:
	var brett_punkt := BoardArea.zu_brettkoordinaten(Vector2(310, 215), Vector2(160, 90), 0.5)
	assert_eq(brett_punkt, Vector2(300, 250), "Skala 0.5 und Versatz (160, 90): Bildschirm (310, 215) muss Brett (300, 250) ergeben")


## Klick DANEben (zweites Zahlenbeispiel in K20): Maus auf (50, 50) rechnet
## sich auf ((50 - 160) / 0.5, (50 - 90) / 0.5) = (-220, -80) zurück - ein
## Punkt außerhalb aller Steine, für den TilePicker.pick dann null liefert.
func test_klick_daneben_liefert_punkt_ausserhalb() -> void:
	var brett_punkt := BoardArea.zu_brettkoordinaten(Vector2(50, 50), Vector2(160, 90), 0.5)
	assert_eq(brett_punkt, Vector2(-220, -80), "Bildschirm (50, 50) muss Brett (-220, -80) ergeben - außerhalb aller Steine")


## Schutz vor Division durch 0: Ein leeres Brett liefert laut BoardFit die
## Skalierung 0.0. Die Umrechnung darf dann nicht abstürzen/teilbar werden,
## sondern gibt sicher Vector2.ZERO zurück (pick findet auf einem leeren
## Brett ohnehin nie einen Stein).
func test_skalierung_null_liefert_sicher_null_vektor() -> void:
	var brett_punkt := BoardArea.zu_brettkoordinaten(Vector2(310, 215), Vector2(0, 0), 0.0)
	assert_eq(brett_punkt, Vector2.ZERO, "Skalierung 0.0 darf nicht dividieren - erwartet Vector2.ZERO")