## secret_scanner.gd
##
## Zweck: Prueft Text auf Spuren sensibler Daten (Wert-Zuweisungen mit
##        Passwort-/Token-Woertern, private Schluessel, steamcmd-Anmeldung,
##        Benutzerpfade) und auf verbotene Dateinamen.
## Zusammenspiel: Wird von tools/check_secrets.gd benutzt (Secret-Scan vor
##        jedem Commit) und von tests/test_secret_scanner.gd getestet.
##        Enthaelt keine Szenen und keine Nodes, nur Text-Pruefung.
## Wo ändere ich was?:
##   - Neue Suchmuster: Konstante MUUSTER_* ergaenzen und in
##     _erstelle_muster_liste() eintragen.
##   - Neuer verbotener Dateiname: VERBOTENE_DATEINAME_MUTER ergaenzen.
##   - Die Liste der Verbote steht auch in docs/spec/06_git_und_sicherheit.md.
## Lernhinweise:
##   - "static func" gehoert zur Klasse selbst und nicht zu einem Objekt:
##     man ruft sie auf wie SecretScanner.find_problems_in_text(...).
##   - Ein RegEx (regulaerer Ausdruck) ist ein Text-Muster. Die Methode
##     search() sucht das Muster in einer Zeile und liefert null, wenn
##     nichts gefunden wurde.
##   - Hinweis fuer Godot 4.8: Diese Klasse wurde mit dem Context7-Tool
##     geprueft (RegEx.create_from_string, PackedStringArray.split,
##     String.matchn, String.substr, Dictionary-Zugriff).
class_name SecretScanner
extends RefCounted

# --- Suchmuster als reguläre Ausdrücke (siehe docs/spec/06) ---
# Hinweis: Diese Konstanten beschreiben nur die Muster selbst und enthalten
# deshalb keine echten Geheimnisse.

# Zuweisung: Schluesselwort, dann "=" oder ":" und direkt danach ein Wert.
const MUUSTER_ZUWEISUNG: String = "(?i)(password|passwd|secret|api_key|apikey|token|auth)\\s*[=:]\\s*\\S+"

# Kopfzeile einer privaten Schluessel-Datei, zum Beispiel ein RSA-Schluessel.
const MUUSTER_SCHLUESSELKOPF: String = "-----BEGIN [A-Z ]*PRIVATE KEY-----"

# Bekannte Token-Präfixe. Dahinter müssen mindestens wenige Zeichen folgen,
# damit ein blosses Erklaerwort in der Doku kein Treffer ist.
const MUUSTER_TOKENS: Array[String] = [
	"ghp_[A-Za-z0-9]{10,}",
	"github_pat_[A-Za-z0-9_]{10,}",
	"ctx7sk-[A-Za-z0-9]{8,}",
	"AKIA[A-Za-z0-9]{16}",
	"sk-[A-Za-z0-9]{20}",
]

# steamcmd-Anmeldung mit Benutzernamen. Der Name muss mit einem Buchstaben
# oder einer Zahl beginnen, damit "+login ..." (Doku-Beispiel) harmlos bleibt.
const MUUSTER_STEAMCMD: String = "\\+login\\s+[A-Za-z0-9][A-Za-z0-9_.-]*"

# Absolute Pfade mit Benutzernamen: Windows (Laufwerk C, Users-Ordner),
# Linux (home-Ordner) und macOS (Users-Ordner). Die genauen Ausdruecke
# stehen gleich unten; in Text-Dateien sollen echte Pfade nie vorkommen.
const MUUSTER_BENUTZERPFADE: Array[String] = [
	"(?i)C:[/\\\\]Users[/\\\\]",
	"[/\\\\]home[/\\\\][A-Za-z0-9_.-]+[/\\\\]",
	"[/\\\\]Users[/\\\\][A-Za-z0-9_.-]+[/\\\\]",
]

# Dateinamen, die niemals im Repository stehen duerfen. "*" bedeutet
# "beliebig viele beliebige Zeichen". Der Vergleich ignoriert die Gross-/
# Kleinschreibung (matchn = match, not case-sensitive).
const VERBOTENE_DATEINAME_MUTER: Array[String] = [
	".env",
	".env.*",
	"*.pem",
	"*.key",
	"*.p12",
	"*.pfx",
	"ssfn*",
	"config.vdf",
	"cline_mcp_settings.json",
	"mcp_settings.json",
	"export_credentials.cfg",
	"*.local.vdf",
	"secrets*",
]
## Prüft einen kompletten Text Zeile für Zeile auf sensible Daten.
## Wichtig: Die gefundenen Werte werden NIE in die Meldung geschrieben
## (Maskierung). Gemeldet wird nur Dateiname, Zeilennummer und Muster-Name.
## [param file_name] Name der Datei fuer die Meldung, z. B. "data/x.json".
## [param text] Der Inhalt der Datei als Text.
## [return] Liste von Meldungen; leere Liste bedeutet: keine Treffer.
static func find_problems_in_text(file_name: String, text: String) -> Array[String]:
	# Schritt 1: Alle Muster einmal pro Datei vorbereiten (nicht pro Zeile).
	var muster_liste: Array[Dictionary] = _erstelle_muster_liste()

	# Schritt 2: Jede Zeile pruefen. split("\n") teilt den Text in Zeilen.
	var probleme: Array[String] = []
	var zeilen: PackedStringArray = text.split("\n")
	for zeilen_index: int in zeilen.size():
		var zeile: String = zeilen[zeilen_index]
		var fund_beschreibung: String = _finde_muster_in_zeile(zeile, muster_liste)
		if fund_beschreibung != "":
			# Die Zeilennummer startet bei 1, der Index bei 0. Deshalb +1.
			var meldung: String = "%s, Zeile %d: %s" % [file_name, zeilen_index + 1, fund_beschreibung]
			probleme.append(meldung)
	return probleme


## Prüft, ob ein Dateiname verboten ist (zum Beispiel ".env" oder "server.key").
## [param file_name] Pfad oder Dateiname, zum Beispiel "steam/spiel.local.vdf".
## [return] true, wenn der Dateiname verboten ist.
static func is_forbidden_file_name(file_name: String) -> bool:
	# Schritt 1: Es zaehlt nur der reine Dateiname, nicht der Ordner davor.
	# Beispiel: Aus "steam/spiel.local.vdf" wird nur "spiel.local.vdf".
	# rfind sucht das letzte Zeichen und liefert -1, wenn es nicht da ist.
	var letzter_schragstrich: int = maxi(file_name.rfind("/"), file_name.rfind("\\"))
	var nur_datei_name: String = file_name.substr(letzter_schragstrich + 1)

	# Schritt 2: Mit allen Mustern vergleichen. matchn ist eine Platzhalter-
	# Pruefung, bei der "*" fuer beliebige Zeichen steht und die Gross-/
	# Kleinschreibung ignoriert wird.
	for muster: String in VERBOTENE_DATEINAME_MUTER:
		if nur_datei_name.matchn(muster):
			return true
	return false


## Prüft eine einzelne Zeile gegen alle Muster und liefert die Beschreibung
## des ersten Treffers. Leerer Text bedeutet: in dieser Zeile ist nichts.
static func _finde_muster_in_zeile(zeile: String, muster_liste: Array[Dictionary]) -> String:
	for muster in muster_liste:
		var regex: RegEx = muster["regex"]
		var fund: RegExMatch = regex.search(zeile)
		if fund != null:
			return muster["beschreibung"]
	return ""


## Stellt die Liste aller Suchmuster zusammen: jedes Muster mit einer
## menschenlesbaren Beschreibung in einfacher Sprache.
static func _erstelle_muster_liste() -> Array[Dictionary]:
	var liste: Array[Dictionary] = []
	liste.append(_mache_muster(MUUSTER_ZUWEISUNG, "Zuweisung sensibler Daten (Passwort, Token oder Schluessel)"))
	liste.append(_mache_muster(MUUSTER_SCHLUESSELKOPF, "Datei mit privatem Schluessel (Schluessel-Kopfzeile)"))
	for token_muster: String in MUUSTER_TOKENS:
		liste.append(_mache_muster(token_muster, "Bekanntes Token-Praefix"))
	liste.append(_mache_muster(MUUSTER_STEAMCMD, "steamcmd-Anmeldung (+login)"))
	for pfad_muster: String in MUUSTER_BENUTZERPFADE:
		liste.append(_mache_muster(pfad_muster, "Absoluter Benutzerpfad"))
	return liste


## Erzeugt einen Listeneintrag: kompiliert das Suchmuster und haengt die
## Beschreibung daran.
static func _mache_muster(muster_text: String, beschreibung: String) -> Dictionary:
	var daten: Dictionary = {}
	daten["regex"] = RegEx.create_from_string(muster_text)
	daten["beschreibung"] = beschreibung
	return daten