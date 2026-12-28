## settings_store.gd
##
## Zweck: Verwaltet die Spieleinstellungen (Aufgabe T39) als reine Daten:
##        Standardwerte bereitstellen, aus einer Datei laden und in eine
##        Datei speichern. Die Datei-Form ist INI (ConfigFile), festgelegt
##        in docs/spec/04_datenmodelle.md:
##          [audio]   master, music, sfx      (Zahlen 0.0 bis 1.0)
##          [display] fullscreen, window_mode, width, height
##          [game]    theme_id, hint_style, last_layout_id, dim_blocked_tiles
##          [ui]      language                ("de" oder "en")
##        Regeln beim Laden: Eine fehlende oder defeite Datei fuehrt zu
##        Standardwerten. Fehlt ein einzelner Wert oder hat er einen
##        falschen Typ (z. B. Text statt Zahl), faellt NUR dieser Wert auf
##        den Standard zurueck.
## Zusammenspiel: Wird vom Autoload autoload/settings_manager.gd benutzt
##        (der die Werte an das Spiel verteilt). Selbst ist der Store
##        keine Node und kennt keine Autoloads - dadurch bleibt er einfach
##        automatisch testbar (tests/test_settings_store.gd).
## Wo änderst du was?:
##   - Eine Einstellung hinzufügen oder den Standardwert ändern:
##     _standard_werte() unten in dieser Datei (und zuerst der Test!).
##   - Die Regeln beim Laden ändern (z. B. Typ-Pruefung): load_from().
##   - Der Speicherort der echten Datei: Konstante EINSTELLUNGS_PFAD im
##     SettingsManager (autoload/settings_manager.gd), nicht hier.
## Lernhinweise:
##   - Ein Dictionary kann andere Dictionaries enthalten. Hier: pro
##     Abschnitt (String wie "audio") ein kleines Dictionary mit den
##     Schluessel-Wert-Paaren des Abschnitts.
##   - typeof(wert) liefert den Typ eines Wertes als Konstante (zum
##     Beispiel TYPE_INT, TYPE_STRING). Damit wird geprueft, ob ein Wert
##     aus der Datei denselben Typ hat wie der Standardwert.
class_name SettingsStore
extends RefCounted

## Alle Werte des Stores (intern): Abschnitt -> Schluessel -> Wert.
## Nach _init() oder load_from() immer vollstaendig: jeder bekannte
## Schluessel ist enthalten.
var _werte: Dictionary = {}


## Erzeugt einen frischen Store, der nur die Standardwerte kennt.
func _init() -> void:
	_zurueck_auf_standard()


## Alle Werte dieses Stores zuruecksetzen (nur die Standardwerte bleiben).
func _zurueck_auf_standard() -> void:
	_werte = _standard_werte()


## Die Standardwerte laut docs/spec/04_datenmodelle.md. Diese Liste ist
## die einzige Quelle fuer "welche Einstellungen es gibt" und "was gilt,
## wenn nichts gespeichert ist".
## [return] Verschachteltes Dictionary: Abschnitt -> Schluessel -> Wert.
func _standard_werte() -> Dictionary:
	return {
		# Lautstaerke als Zahlen zwischen 0.0 (aus) und 1.0 (voll).
		"audio": {
			"master": 1.0,
			"music": 1.0,
			"sfx": 1.0,
		},
		# Fenster: fullscreen ist der Hauptschalter; window_mode verfeinert
		# den Fenstermodus ("windowed" oder "borderless"), wenn kein
		# Vollbild gewaehlt ist. width/height sind ganze Zahlen in Pixeln
		# (Startwert wie project.godot: 1920x1080).
		"display": {
			"fullscreen": false,
			"window_mode": "windowed",
			"width": 1920,
			"height": 1080,
		},
		# Spiel: theme_id ist der Ordnername des Themes ("Standard" =
		# das mitgelieferte Theme, siehe ThemeManager). hint_style ist
		# "pulse" oder "outline". last_layout_id bleibt leer, bis das
		# erste Spiel gestartet wurde (Auswahl kommt mit T45).
		# dim_blocked_tiles: "Einfacher Modus" - blockierte Steine
		# abdunkeln; Standard true (Vorgabe aus T39).
		"game": {
			"theme_id": "Standard",
			"hint_style": "pulse",
			"last_layout_id": "",
			"dim_blocked_tiles": true,
		},
		# Oberflaeche: Sprache des Texts, "de" (Deutsch) oder "en" (Englisch).
		"ui": {
			"language": "de",
		},
	}


## Liest die Einstellungen aus der Datei "path" (INI-Form, ConfigFile).
## Fehlende, unlesbare oder defeite Dateien fuehren zu Standardwerten
## (Akzeptanzkriterium T39). Gueltige Einzelwerte werden uebernommen,
## Werte mit falschem Typ fallen einzeln auf den Standard zurueck.
## [param path] Pfad der Datei, zum Beispiel "user://settings.cfg".
func load_from(path: String) -> void:
	# Schritt 1: Grundzustand ist immer die Standardliste.
	_zurueck_auf_standard()

	# Schritt 2: Datei lesen. Schlaegt das Lesen fehl (Datei fehlt, kaputt),
	# bleibt es beim Ergebnis aus Schritt 1 - das sind die Standardwerte.
	var config := ConfigFile.new()
	var fehler := config.load(path)
	if fehler != OK:
		return

	# Schritt 3: Jeden bekannten Wert einzeln pruefen und UEBERNEHMEN,
	# wenn die Datei ihn mit passendem Typ enthaelt. Unbekannte Abschnitte
	# oder Schluessel in der Datei werden ignoriert (sie stehen nicht in
	# _standard_werte() und werden daher nie abgefragt).
	for abschnitt: String in _standard_werte():
		for schluessel: String in _standard_werte()[abschnitt]:
			if not config.has_section_key(abschnitt, schluessel):
				continue  # Wert fehlt in der Datei: Standard bleibt.
			var datei_wert: Variant = config.get_value(abschnitt, schluessel)
			var standard_wert: Variant = _standard_werte()[abschnitt][schluessel]
			# Typ-Vergleich: "master=Laut" (Text) statt Zahl => Standard.
			if typeof(datei_wert) == typeof(standard_wert):
				_werte[abschnitt][schluessel] = datei_wert


## Speichert alle aktuellen Werte in die Datei "path" (ueberschreibt sie).
## Ein Fehler beim Schreiben (z. B. kein Schreibzugriff) wird als Warnung
## in der Konsole gemeldet, aber nicht zum Absturz.
## [param path] Pfad der Datei, zum Beispiel "user://settings.cfg".
func save_to(path: String) -> void:
	# Schritt 1: Alle Werte in ein leeres ConfigFile schreiben.
	var config := ConfigFile.new()
	for abschnitt: String in _werte:
		var werte_des_abschnitts: Dictionary = _werte[abschnitt]
		for schluessel: String in werte_des_abschnitts:
			config.set_value(abschnitt, schluessel, werte_des_abschnitts[schluessel])

	# Schritt 2: Als INI-Datei speichern; Fehler nur melden.
	var fehler := config.save(path)
	if fehler != OK:
		push_error("Einstellungen konnten nicht gespeichert werden: " + path)


## Liefert den Wert fuer Abschnitt und Schluessel.
## [param abschnitt] Zum Beispiel "audio", "display", "game" oder "ui".
## [param schluessel] Zum Beispiel "master" oder "dim_blocked_tiles".
## [return] Der gespeicherte Wert; null, wenn es diesen Wert nicht gibt
##        (nach load_from()/Standard-Initialisierung gibt es das nie).
func get_value(abschnitt: String, schluessel: String) -> Variant:
	if not _werte.has(abschnitt):
		return null
	var werte_des_abschnitts: Dictionary = _werte[abschnitt]
	if not werte_des_abschnitts.has(schluessel):
		return null
	return werte_des_abschnitts[schluessel]


## Setzt den Wert fuer Abschnitt und Schluessel. Unbekannte Abschnitte
## oder Schluessel werden ignoriert (mit Warnung), damit Tippfehler im
## aufsteigenden Code nicht stillschweigend Werte verlieren.
## [param abschnitt] Zum Beispiel "audio".
## [param schluessel] Zum Beispiel "master".
## [param wert] Der neue Wert; muss zum Standardwert passen (Typ).
func set_value(abschnitt: String, schluessel: String, wert: Variant) -> void:
	if not _werte.has(abschnitt):
		push_warning("Unbekannter Abschnitt in den Einstellungen: " + abschnitt)
		return
	var werte_des_abschnitts: Dictionary = _werte[abschnitt]
	if not werte_des_abschnitts.has(schluessel):
		push_warning("Unbekannter Schluessel in den Einstellungen: " \
			+ abschnitt + "/" + schluessel)
		return
	werte_des_abschnitts[schluessel] = wert


## Liefert eine KOPIE aller Werte (Abschnitt -> Werte). Fuer den
## SettingsManager und fuer Tests, die alles auf einmal pruefen wollen.
## [return] Dictionary mit allen Abschnitten und ihren Werten.
func get_alle_werte() -> Dictionary:
	return _werte.duplicate(true)