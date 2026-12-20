## check_secrets.gd
##
## Zweck: Der Secret-Scan-Befehl. Laeuft VOR jedem Commit (siehe
##        docs/spec/06_git_und_sicherheit.md) und prueft, ob sensible Daten
##        oder verbotene Dateinamen im Repository stehen.
## Zusammenspiel: Benutzt SecretScanner (tools/secret_scanner.gd) fuer die
##        eigentliche Text-Pruefung. Bekannte harmlose Treffer (Doku und
##        Testmaterial) werden ueber tools/check_secrets_allowlist.txt
##        uebersprungen. Aufruf:
##          godot --headless --path . -s res://tools/check_secrets.gd
##        Optional zusaetzlich der gesamte Git-Verlauf ("git log --all -p"):
##          godot --headless --path . -s res://tools/check_secrets.gd -- --history
## Wo ändere ich was?:
##   - Neue Allowlist-Eintraege: NUR mit Zustimmung des Auftraggebers und
##     mit Begruendung in tools/check_secrets_allowlist.txt eintragen.
##   - Die Suchmuster selbst aendert man in tools/secret_scanner.gd.
## Lernhinweise:
##   - "extends SceneTree": Dieses Skript wird mit "-s" gestartet und ist
##     dann das eigene Programm (kein Spiel). Die Arbeit startet in
##     "_init()", danach beendet "quit(0)" (alles ok) oder "quit(1)"
##     (Funde oder Fehler) das Programm mit dem entsprechenden Exit-Code.
##   - OS.execute("git", [...], output) startet einen Befehl und wartet auf
##     das Ende; die Ausgabe liegt danach in "output".
extends SceneTree

## Pfad der Allowlist-Datei (bekannte harmlose Treffer mit Begruendung).
const ALLOWLIST_PFAD := "res://tools/check_secrets_allowlist.txt"


## Startpunkt des Scans: wird von Godot automatisch aufgerufen.
func _init() -> void:
	# Schritt 1: Allowlist laden und herausfinden, ob --history gewuenscht ist.
	var allowlist: Array[String] = _lad_allowlist()
	var pruefe_history: bool = _history_gewuenscht()

	# Schritt 2: Alle versionierbaren Dateien listening (git ls-files).
	var dateien: Array[String] = _hole_versionierte_dateien()
	if dateien.is_empty():
		print("FEHLER: Keine Dateien gefunden. Laeuft Git? Liegt das Projekt-Verzeichnis?")
		quit(1)
		return

	# Schritt 3: Jede Datei pruefen (Name + Inhalt).
	var probleme: Array[String] = []
	for datei: String in dateien:
		probleme.append_array(_pruefe_datei(datei, allowlist))

	# Schritt 4: Optional zusaetzlich den gesamten Git-Verlauf pruefen.
	if pruefe_history:
		probleme.append_array(_pruefe_git_verlauf(allowlist))

	# Schritt 5: Ergebnis ausgeben und mit Exit-Code beenden.
	if probleme.is_empty():
		print("Secret-Scan BESTANDEN: keine sensiblen Daten gefunden.")
		quit(0)
	else:
		print("Secret-Scan FEHLGESCHLAGEN: %d Meldung(en):" % probleme.size())
		for meldung: String in probleme:
			print("  - ", meldung)
		print("Werte werden absichtlich NICHT im Klartext angezeigt.")
		quit(1)


## Prüft EINE Datei: erst der Name, dann (falls erlaubt) der Inhalt.
## [param datei] Pfad der Datei relativ zum Projektordner.
## [param allowlist] Liste der erlaubten Dateipfade.
## [return] Meldungsliste (leer = keine Probleme).
func _pruefe_datei(datei: String, allowlist: Array[String]) -> Array[String]:
	var meldungen: Array[String] = []
	# Ein verbotener Dateiname ist immer ein Problem - die Allowlist gilt
	# nur fuer Inhalte bekannter harmloser Treffer, nie fuer Dateinamen.
	if SecretScanner.is_forbidden_file_name(datei):
		meldungen.append("%s: VERBOTENER DATEIENAME" % datei)
		return meldungen
	if allowlist.has(datei):
		return meldungen
	var text: String = _lese_datei_text(datei)
	if text == "":
		# Leere oder binäre Dateien (z. B. Bilder) werden übersprungen.
		return meldungen
	meldungen.append_array(SecretScanner.find_problems_in_text(datei, text))
	return meldungen


## Liest eine Datei als Text. Binärdateien (mit Null-Byte am Anfang) und
## nicht lesbare Dateien liefern einen leeren Text zurueck.
func _lese_datei_text(datei: String) -> String:
	var datei_objekt := FileAccess.open(datei, FileAccess.READ)
	if datei_objekt == null:
		return ""
	var kopf: PackedByteArray = datei_objekt.get_buffer(64)
	for byte: int in kopf:
		if byte == 0:
			datei_objekt.close()
			return ""
	var text: String = datei_objekt.get_as_text()
	datei_objekt.close()
	return text


## Holt alle versionierbaren Dateinamen per Git (begleitete + unbegleitete
## Dateien, ohne die in .gitignore genannten).
func _hole_versionierte_dateien() -> Array[String]:
	var ausgabe: Array = []
	var exit_code: int = OS.execute("git", ["ls-files", "-co", "--exclude-standard"], ausgabe)
	if exit_code != 0:
		print("FEHLER: 'git ls-files' fehlgeschlagen (Exit-Code %d)." % exit_code)
		return []
	return _parse_dateiliste(ausgabe)


## Prueft den gesamten Git-Verlauf: alle Aenderungen aller Branches.
## So faellt auch auf, wenn ein Geheimnis frueher einmal eingecheckt und
## spaeter wieder geloescht wurde.
func _pruefe_git_verlauf(allowlist: Array[String]) -> Array[String]:
	var ausgabe: Array = []
	var exit_code: int = OS.execute("git", ["log", "--all", "-p"], ausgabe)
	if exit_code != 0:
		print("FEHLER: 'git log --all -p' fehlgeschlagen (Exit-Code %d)." % exit_code)
		return ["Der Git-Verlauf konnte nicht gelesen werden"]
	return _pruefe_verlauf_text(_verbinde_ausgabe(ausgabe), allowlist)


## Wertet die Ausgabe von "git log --all -p" aus. Der Verlauf besteht aus
## Diff-Text; die Zeile "diff --git a/... b/..." nennt die Datei. Wir
## sammeln pro Datei alle Diff-Zeilen und pruefen sie als einen Block.
func _pruefe_verlauf_text(verlauf_text: String, allowlist: Array[String]) -> Array[String]:
	var meldungen: Array[String] = []
	var aktueller_pfad: String = "(unbekannt)"
	var block_zeilen: PackedStringArray = []
	for zeile: String in verlauf_text.split("\n"):
		if zeile.begins_with("diff --git "):
			# Datei wechseln: den alten Block erst pruefen, dann zuruecksetzen.
			meldungen.append_array(_pruefe_verlauf_block(aktueller_pfad, block_zeilen, allowlist))
			# Aus "diff --git a/pfad b/pfad" den Teil hinter " b/" nehmen.
			var teile: PackedStringArray = zeile.split(" b/")
			if teile.size() > 1:
				aktueller_pfad = teile[1]
			else:
				aktueller_pfad = "(unbekannt)"
			block_zeilen = []
		else:
			block_zeilen.append(zeile)
	# Den letzten Block nicht vergessen.
	meldungen.append_array(_pruefe_verlauf_block(aktueller_pfad, block_zeilen, allowlist))
	return meldungen


## Prueft einen einzelnen Diff-Block (alle Zeilen zu EINER Datei).
func _pruefe_verlauf_block(datei_pfad: String, block_zeilen: PackedStringArray, allowlist: Array[String]) -> Array[String]:
	if block_zeilen.is_empty():
		return []
	# Erlaubte Dateien (Doku/Testmaterial) sind auch im Verlauf frei.
	# Verbotene Dateinamen bleiben auch im Verlauf ein Problem.
	if SecretScanner.is_forbidden_file_name(datei_pfad):
		return ["Verlauf: " + datei_pfad + ": VERBOTENER DATEIENAME"]
	if allowlist.has(datei_pfad):
		return []
	var text: String = "\n".join(block_zeilen)
	var meldung_pfad: String = "Verlauf: " + datei_pfad
	return SecretScanner.find_problems_in_text(meldung_pfad, text)


## Laedt die Allowlist. Format: eine Zeile pro Eintrag, "pfad | Begruendung".
## Zeilen mit "#" sind Kommentare. Geliefert wird nur die Pfad-Spalte.
func _lad_allowlist() -> Array[String]:
	var texte: Array[String] = []
	var datei_objekt := FileAccess.open(ALLOWLIST_PFAD, FileAccess.READ)
	if datei_objekt == null:
		# Ohne Allowlist-Datei gilt: nichts erlaubt. Das ist die sichere
		# Variante - zumutbar, solange es keine harmlosen Treffer gibt.
		print("Hinweis: Keine Allowlist-Datei gefunden: ", ALLOWLIST_PFAD)
		return texte
	while not datei_objekt.eof_reached():
		var zeile: String = datei_objekt.get_line().strip_edges()
		if zeile.is_empty() or zeile.begins_with("#"):
			continue
		var teile: PackedStringArray = zeile.split("|")
		texte.append(teile[0].strip_edges())
	datei_objekt.close()
	return texte


## Untersucht, ob "--history" als Option uebergeben wurde. Godot liefert
## Nutzer-Argumente hinter "--" bzw. direkt an das Skript uebergeben
## werden; wir pruefen
## beide Wege, damit der Befehl auf Windows und Linux gleich funktioniert.
func _history_gewuenscht() -> bool:
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--history":
			return true
	for arg: String in OS.get_cmdline_args():
		if arg == "--history":
			return true
	return false


## Verbindet die Git-Ausgabe (ein Element pro Zeile) zu einem Text.
func _verbinde_ausgabe(ausgabe: Array) -> String:
	var zeilen: PackedStringArray = []
	for element in ausgabe:
		zeilen.append(str(element))
	return "\n".join(zeilen)


## Wandelt die Git-Ausgabe in eine Liste von Dateinamen um. Wichtig: Je nach
## Plattform liefert OS.execute die Ausgabe pro Zeile oder am Stueck als EIN
## Element - deshalb wird zusaetzlich nach Zeilenumbruechen aufgeteilt.
## Leerzeilen fallen weg, Windows-Schragstriche werden zu "/".
func _parse_dateiliste(ausgabe: Array) -> Array[String]:
	var dateien: Array[String] = []
	for element in ausgabe:
		for zeile in str(element).split("\n"):
			var bereinigt: String = zeile.replace("\r", "").strip_edges()
			if not bereinigt.is_empty():
				dateien.append(bereinigt.replace("\\", "/"))
	return dateien