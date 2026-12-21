## run_tests.gd
##
## Zweck: Der Test-Runner. Findet alle Dateien tests/test_*.gd, führt jede
##        als Test aus und meldt am Ende PASS oder FAIL mit Exit-Code.
## Zusammenspiel: Ruft die Test-Dateien auf, liest nach jedem Test die Liste
##        "failures" (aus TestBase) aus und wertet sie aus. Beendet Godot
##        mit Exit-Code 0 (alles ok) oder 1 (mindestens ein Fehler),
##        damit das Terminal / die CI das Ergebnis erkennt.
## Aufruf:  godot --headless --path . -s res://tests/run_tests.gd
## Wo ändere ich was?:
##   - Neue Testdatei einfach als tests/test_XXX.gd anlegen; der Runner
##     findet sie automatisch, es ist nichts hier anzupassen.
## Lernhinweise:
##   - "extends SceneTree": Dieses Skript wird mit "-s" gestartet und ist
##     dann der eigene Programm-Loop (kein Spiel). In "_init()" startet die
##     Ausführung, danach beenden wir mit "quit(Exit-Code)".
extends SceneTree

## Verzeichnis, in dem nach Testdateien gesucht wird.
const TEST_DIR := "res://tests/"

## Startpunkt des Runners: wird von Godot automatisch aufgerufen.
func _init() -> void:
	var test_files: Array[String] = find_test_files()
	if test_files.is_empty():
		print("Keine Testdateien in ", TEST_DIR, " gefunden.")
		quit(1)
		return

	print("Gefunden: ", test_files.size(), " Testdatei(en)")
	print("------------------------------------------------------------")

	var failed_tests: int = 0
	for file_name: String in test_files:
		var test_fehler_count: int = run_single_test(file_name)
		if test_fehler_count > 0:
			failed_tests += 1

	print("------------------------------------------------------------")
	if failed_tests == 0:
		print("PASS - alle Tests ok")
		quit(0)
	else:
		print("Ergebnis: %d von %d Tests fehlerhaft." % [failed_tests, test_files.size()])
		print("FAIL - mindestens ein Test hat Fehler")
		quit(1)

## Sucht alle Testdateien im Prüf-Verzeichnis.
## Liefert die Dateinamen (z. B. "test_sanity.gd") alphabetisch sortiert.
## [return] Liste der gefundenen Testdatei-Namen (leer, wenn keine da sind).
func find_test_files() -> Array[String]:
	var result: Array[String] = []
	var dir := DirAccess.open(TEST_DIR)
	if dir == null:
		push_error("Verzeichnis nicht gefunden: " + TEST_DIR)
		return result
	# list_dir_begin/get_next/list_dir_end: Verzeichnis für die Durchquerung
	# öffnen, jeden Eintrag einzeln lesen und am Ende wieder schließen.
	dir.list_dir_begin()
	var file_name: String = dir.get_next()
	while file_name != "":
		# test_base.gd passt zwar auf das Muster, ist aber die Hilfsklasse
		# und kein Test - deshalb hier ausdrücklich übersprungen.
		if not dir.current_is_dir() and file_name != "test_base.gd" and file_name.begins_with("test_") and file_name.ends_with(".gd"):
			result.append(file_name)
		file_name = dir.get_next()
	dir.list_dir_end()
	result.sort()
	return result

## Führt EINE Testdatei aus und wertet sie aus.
## Ruft in der Datei alle Methoden mit Präfix "test_" einzeln auf.
## [param file_name] Der Name der Datei, z. B. "test_sanity.gd".
## [return] Anzahl der fehlerhaften Methoden (0 = Test erfolgreich).
func run_single_test(file_name: String) -> int:
	var script := load(TEST_DIR + file_name)
	if script == null:
		push_error("Testdatei nicht geladen: " + file_name)
		return 1
	if not (script is GDScript):
		push_error("Kein gültiges GD-Skript: " + file_name)
		return 1
	# WICHTIG: Ein Skript mit Übersetzungs-Fehler (z. B. ein unbekannter
	# Name im Code) wird von load() trotzdem als GDScript geliefert, ist
	# aber nicht erstellbar. can_instantiate() prüft das vorher. Ohne diese
	# Prüfung würde script.new() stillschweigend fehlschlagen und der Runner
	# fälschlich "PASS" melden, obwohl die Testdatei nie gestartet ist.
	if not script.can_instantiate():
		push_error("Testdatei hat Uebersetzungs-Fehler: " + file_name)
		return 1
	# Jede Testdatei erbt von TestBase, daher erzeugt "script.new()"
	# direkt eine Instanz mit "failures" und den Prüf-Funktionen.
	var test_instance: RefCounted = script.new()
	if test_instance == null:
		push_error("Testdatei konnte nicht erzeugt werden: " + file_name)
		return 1
	if not (test_instance is TestBase):
		push_error("Testdatei erbt nicht von TestBase: " + file_name)
		return 1
	# "as" macht aus der allgemeinen Variable eine TestBase-Variable,
	# damit der Prüfer die Funktionen und die Liste "failures" kennt.
	var test: TestBase = test_instance as TestBase

	# Alle Methoden der Instanz einsammeln, die mit "test_" anfangen.
	# "get_method_list()" liefert eine Liste mit infos zu jeder Methode.
	var method_names: Array[String] = []
	for method_info: Dictionary in test.get_method_list():
		var method_name: String = method_info["name"]
		if method_name.begins_with("test_"):
			method_names.append(method_name)
	method_names.sort()

	var fehler_methods: int = 0
	for method_name: String in method_names:
		var fehler_vorher: int = test.failures.size()
		test.call(method_name)
		# Alle neuen Einträge seit dem Aufruf gehören zu dieser Methode.
		var neue_fehler: int = test.failures.size() - fehler_vorher
		var status: String = "PASS"
		if neue_fehler > 0:
			status = "FAIL"
			fehler_methods += 1
		print("%s %s.%s" % [status, file_name, method_name])
		for meldung: String in test.failures.slice(fehler_vorher):
			print("    -> ", meldung)
	return fehler_methods
