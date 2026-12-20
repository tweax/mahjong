## test_secret_scanner.gd
##
## Zweck: Prueft den Secret-Scanner (tools/secret_scanner.gd). Jeder Test
##        zeigt ein Muster aus docs/spec/06_git_und_sicherheit.md: Ein
##        Treffer-Beispiel muss gefunden, ein harmloser Text nicht.
## Zusammenspiel: Der Test-Runner (tests/run_tests.gd) findet diese Datei
##        ueber den Namen "test_*.gd" und ruft alle test_-Methoden auf.
##        ACHTUNG: Diese Datei enthaelt absichtlich erzeugte Beispiel-Treffer
##        als Pruefmaterial. Darum steht sie in der Allowlist
##        tools/check_secrets_allowlist.txt (mit Begruendung).
## Wo ändere ich was?:
##   - Neue Suchmuster: Tests hier ergaenzen UND das Muster in
##     tools/secret_scanner.gd eintragen (Konstante MUUSTER_* und in
##     _erstelle_muster_liste()).
## Lernhinweise:
##   - "extends TestBase": Diese Datei erbt von unserer Test-Hilfsklasse,
##     dadurch stehen assert_true(), assert_eq() und "failures" zur Verfuegung.
##   - char(92) erzeugt das Zeichen fuer einen Umgekehrten Schragstrich,
##     mit dem man in Texten Windows-Pfade bauen kann.
extends TestBase

## Prueft Zuweisungen: Ein Schluesselwort (z. B. ein Wort fuer Passwort)
## gefolgt von "=" oder ":" und einem Wert muss als Treffer gemeldet werden.
## Darum: Solche Zeilen gehoeren niemals ins Repository.
func test_geheimnis_zuweisungen() -> void:
	var text: String = "only_config_line\npassword=abc123\napi_key: xyz789\n"
	var probleme: Array[String] = SecretScanner.find_problems_in_text("beispiel.txt", text)
	# Nur die zwei Zeilen mit Wert-Zuweisung sind Treffer, die erste nicht.
	assert_eq(probleme.size(), 2, "Zwei Zuweisungen muessen zwei Treffer ergeben")
	# Die Meldung muss die Zeilennummer nennen, damit man sie findet.
	assert_true(probleme[0].contains("Zeile 2"), "Die Meldung sollte Zeile 2 nennen")


## Prueft die Maskierung: Der gefundene Wert darf NIE im Klartext
## ausgegeben werden. Nur Dateiname, Zeilennummer und Muster-Name.
func test_treffer_sind_maskiert() -> void:
	var text: String = "password=supergeheim123\n"
	var probleme: Array[String] = SecretScanner.find_problems_in_text("beispiel.txt", text)
	assert_eq(probleme.size(), 1, "Ein Treffer muss gemeldet werden")
	var meldung_zaehler: int = 0
	for meldung: String in probleme:
		if meldung.contains("supergeheim"):
			meldung_zaehler += 1
	assert_eq(meldung_zaehler, 0, "Der Wert darf nirgends im Klartext stehen")


## Prueft die Kopfzeile einer privaten Schluessel-Datei (z. B. RSA).
## Solche Dateien gehoeren niemals ins Repository.
func test_privater_schluessel() -> void:
	var text: String = "-----BEGIN RSA PRIVATE KEY-----\n"
	var probleme: Array[String] = SecretScanner.find_problems_in_text("schluessel.txt", text)
	assert_eq(probleme.size(), 1, "Ein Schluessel-Kopf muss als Treffer gemeldet werden")


## Prueft die bekannten Token-Praefixe: ghp_, github_pat_, ctx7sk-,
## AKIA und sk-. Ein blosses Praefix ohne Zeichen dahinter ist harmlos.
func test_token_praefixe() -> void:
	var text: String = ""
	text += "ghp_AbCdEf1234567890AbCdEf\n"
	text += "github_pat_AbCdEf1234567890\n"
	text += "ctx7sk-AbCdEf123456\n"
	text += "AKIAIOSFODNN7EXAMPLE\n"
	text += "sk-AbCdEf12345678901234\n"
	var probleme: Array[String] = SecretScanner.find_problems_in_text("token.txt", text)
	assert_eq(probleme.size(), 5, "Fuenf Praefixe muessen fuenf Treffer ergeben")


## Prueft die steamcmd-Anmeldung "+login <name>". Sie darf nie im Repo
## stehen, weil sie den Steam-Benutzernamen enthaelt.
func test_steamcmd_anmeldung() -> void:
	var text: String = "steamcmd +login meinname\n"
	var probleme: Array[String] = SecretScanner.find_problems_in_text("ablauf.txt", text)
	assert_eq(probleme.size(), 1, "Die Anmeldung muss als Treffer gemeldet werden")
	# Ein Beispiel wie in der Doku ("+login ...") ist KEIN Treffer.
	var harmlos: Array[String] = SecretScanner.find_problems_in_text("ablauf.txt", "+login ...")
	assert_eq(harmlos.size(), 0, "Ohne echten Namen ist es harmlos")
## Prueft absolute Benutzerpfade (Windows, Linux, macOS). Diese Pfade
## enthalten den Namen des Benutzers und duerfen nicht veroeffentlicht werden.
func test_benutzerpfade() -> void:
	var text: String = "C:/Users/beispiel/docs\n"
	text += "/home/beispiel/spiel\n"
	var probleme: Array[String] = SecretScanner.find_problems_in_text("pfad.txt", text)
	assert_eq(probleme.size(), 2, "Zwei Benutzerpfade muessen zwei Treffer ergeben")


## Prueft, dass ein voellig harmloser Text KEINE Treffer liefert.
## Ein Scanner, der alles meldet, nuetzt niemandem.
func test_harmloser_text() -> void:
	var text: String = ""
	text += "Der Stein ist frei, wenn links oder rechts nichts daneben liegt.\n"
	text += "1 + 1 = 2\n"
	text += "Siehe game_config.gd und turtle.json.\n"
	var probleme: Array[String] = SecretScanner.find_problems_in_text("anleitung.txt", text)
	assert_eq(probleme.size(), 0, "Harmloser Text darf keine Treffer liefern")


## Prueft die verbotenen Dateinamen aus docs/spec/06_git_und_sicherheit.md.
## Diese Namen duerfen im Repository nicht vorkommen, egal welcher Inhalt.
func test_verbotene_dateinamen() -> void:
	var verboten: Array[String] = [
		".env",
		".env.local",
		"server.key",
		"zertifikat.pem",
		"daten.p12",
		"sicherung.pfx",
		"ssfn823438",
		"config.vdf",
		"cline_mcp_settings.json",
		"mcp_settings.json",
		"export_credentials.cfg",
		"steam/mahjong.local.vdf",
		"secrets.txt",
	]
	for datei_name: String in verboten:
		var ist_verboten: bool = SecretScanner.is_forbidden_file_name(datei_name)
		assert_true(ist_verboten, "Dieser Dateiname sollte verboten sein: " + datei_name)

	var erlaubt: Array[String] = [
		"game_config.gd",
		"turtle.json",
		"run_tests.gd",
		".gitignore",
		"README.md",
	]
	for datei_name: String in erlaubt:
		var ist_verboten: bool = SecretScanner.is_forbidden_file_name(datei_name)
		assert_true(not ist_verboten, "Dieser Dateiname ist normal: " + datei_name)


## Prueft, dass die Gross-/Kleinschreibung keine Rolle spielt.
## Ein "PASSWORD" ist genauso verboten wie ein "password".
func test_gross_klein_schreibung() -> void:
	var probleme: Array[String] = SecretScanner.find_problems_in_text("x.txt", "PASSWORD = geheim\n")
	assert_eq(probleme.size(), 1, "Auch gross geschrieben muss der Treffer gemeldet werden")
	var ist_verboten: bool = SecretScanner.is_forbidden_file_name("SECRETS.TXT")
	assert_true(ist_verboten, "Auch gross geschrieben ist der Name verboten")