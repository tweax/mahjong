## test_sanity.gd
##
## Zweck: Ein kleiner Beispieltest ("Sanity Check"), der zeigt, wie ein
##        Test aufgebaut ist, und den Test-Runner überhaupt erst prüft.
## Zusammenspiel: Der Runner (tests/run_tests.gd) findet diese Datei über
##        den Namenstest "test_*.gd" und ruft HIER alle Methoden auf, die
##        mit "test_" anfangen - einzeln, eine nach der anderen.
## Wo ändere ich was?:
##   - Neuen Testfall ergänzen: eine neue Methode "func test_XXX() -> void:"
##     mit Prüfungen anlegen; der Runner findet sie automatisch.
##   - Zum Üben: in test_rechenarten "2 + 2 == 3" einkommentieren; der Test
##     muss dann FAIL werden und der Runner Exit-Code 1 liefern.
## Lernhinweise:
##   - "extends TestBase": Diese Datei erbt von unserer Test-Hilfsklasse.
##     Dadurch stehen assert_true(), assert_eq() und die Liste "failures"
##     zur Verfügung.
##   - Der Runner erkennt einen Testfall am Namens-Präfix "test_".
extends TestBase

## Prüft die Grundrechenarten.
func test_rechenarten() -> void:
	# Die Grundrechenarten funktionieren.
	assert_true(2 + 2 == 4, "2 + 2 muss 4 ergeben")
	# Vergleich mit assert_eq: linker Wert, rechter Sollwert, Meldung.
	assert_eq(3 * 3, 9, "3 * 3 muss 9 ergeben")

## Prüft Text-Verarbeitung.
func test_texte() -> void:
	# Texte lassen sich verbinden und vergleichen.
	assert_eq("mah" + "jong", "mahjong", "Textverknüpfung muss 'mahjong' ergeben")

## Prüft den Umgang mit Listen.
func test_listen() -> void:
	# Listen (Arrays) enthalten die erwarteten Einträge.
	var steine: Array[String] = ["Pin", "Ban", "Char"]
	assert_true(steine.has("Pin"), "Die Liste sollte 'Pin' enthalten")
	assert_eq(steine.size(), 3, "Die Liste sollte 3 Einträge haben")