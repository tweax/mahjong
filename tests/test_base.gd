## test_base.gd
##
## Zweck: Hilfsklasse für alle Tests. Stellt die Prüf-Funktionen
##        (assert_true, assert_eq) und den Fehlerspeicher "failures" bereit.
## Zusammenspiel: Jede Testdatei tests/test_*.gd erbt von TestBase.
##        Der Runner tests/run_tests.gd liest nach jedem Test die Liste
##        "failures" aus und entscheidet über PASS oder FAIL.
##        Diese Datei ist selbst KEIN Test und wird vom Runner übersprungen.
## Wo ändere ich was?:
##   - Neue Prüf-Funktion (z. B. assert_not_null): hier ergänzen und in den
##     Tests dann wie assert_true verwenden.
## Lernhinweise:
##   - "class_name TestBase" macht die Klasse im ganzen Projekt unter diesem
##     Namen verfügbar, ohne dass man sie irgendwo importieren muss.
##   - "Variant" ist ein Platzhalter für jeden Datentyp (Zahl, Text, Liste ...).
##   - "extends RefCounted": Ein Objekt ohne Bild und ohne Szene, das die
##     Engine automatisch verwaltet (Referierungszähler).
class_name TestBase
extends RefCounted

## Alle Fehlermeldungen dieses Tests. Der Runner prüft diese Liste nach
## jedem Testaufruf: ist sie gewachsen, hat der Test einen Fehler gemeldet.
var failures: Array[String] = []


## Prüft, ob eine Bedingung wahr (true) ist.
## Wenn die Bedingung falsch ist, wird die Meldung in die Liste "failures"
## geschrieben. Der Test läuft trotzdem weiter, damit mehrere Prüfungen
## in einem Test gleichzeitig aufschlagen können.
## [param condition] Die zu prüfende Bedingung (wahr oder falsch).
## [param message] Meldung, die bei einem Fehler angezeigt wird.
func assert_true(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


## Prüft, ob zwei Werte gleich sind.
## Bei einem Fehler wird die Meldung mit erwartet/erhalten ergänzt,
## damit man sofort sieht, was schiefgegangen ist.
## [param actual] Der tatsächlich errechnete Wert.
## [param expected] Der erwartete Wert.
## [param message] Meldung, die bei einem Fehler angezeigt wird.
func assert_eq(actual: Variant, expected: Variant, message: String) -> void:
	if actual != expected:
		var full_message: String = message
		full_message += " (erwartet: " + str(expected)
		full_message += ", erhalten: " + str(actual) + ")"
		failures.append(full_message)