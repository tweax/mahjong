## test_settings_store.gd
##
## Zweck: Prueft den SettingsStore (Aufgabe T39): Ein frischer Store kennt
##        nur die Standardwerte (aus docs/spec/04); gespeicherte Werte
##        ueberleben einen Neustart (Roundtrip); eine fehlende oder defeekte
##        Datei fuehrt zu Standardwerten; ein Eintrag mit falschem Typ in
##        der Datei faellt fuer diesen Schluessel auf den Standardwert
##        zurueck, die uebrigen Werte bleiben erhalten.
##        Warum eigene Test-Datei unter user://: Die echten Einstellungen
##        (user://settings.cfg) sollen von Tests nicht veraendert werden;
##        user:// ist das beschreibbare Benutzerverzeichnis ausserhalb des
##        Projekts.
## Zusammenspiel: Der Store selbst ist reine Logik (RefCounted, keine Nodes,
##        keine Autoloads). Der Runner tests/run_tests.gd findet diese Datei
##        automatisch. Das spaetere Gegenstueck ist der Autoload
##        autoload/settings_manager.gd, der diesen Store benutzt.
## Wo änderst du was?:
##   - Neue Einstellung im Store: zuerst hier eine test_-Funktion schreiben,
##     dann scripts/logic/settings_store.gd (_standard_werte()) anpassen.
##   - Pruefregeln beim Laden aendern (z. B. Bereich fuer Lautstaerke):
##     Test anpassen, dann load_from() im Store.
## Lernhinweise:
##   - ConfigFile liest und schreibt INI-Dateien ([abschnitt] + schluessel=wert).
##     Ein Text wie master="Laut" (in ANFUEHRUNGSZEICHEN!) wird als String
##     gelesen; der zugehoerige Storewert hat vom Typ her eine float erwartet
##     und faellt deshalb auf den Standardwert zurueck. Ohne Anfuehrungs-
##     zeichen waere master=Laut syntaktisch ungueltig und die GESAMTE
##     Datei beim Laden ein Fehler (ConfigFile.load() => ERR_PARSE_ERROR).
##   - FileAccess.open(pfad, FileAccess.WRITE) oeffnet eine Datei zum
##     Schreiben; store_string() schreibt Text, close() schliesst wieder.
extends TestBase

## Pfad der Test-Datei (beschreibbar, ausserhalb des Projekts).
const TEST_PFAD := "user://test_settings/store_test.cfg"


func test_standardwerte_von_frischem_store() -> void:
	# Ein frischer Store kennt noch keine Datei: Er muss ALLE Einstellungen
	# mit den Standardwerten aus docs/spec/04 fuellen. Wichtigste Pruefung:
	# dim_blocked_tiles ist standardmaessig true (Vorgabe aus T39).
	var store := SettingsStore.new()

	assert_true(store.get_value("game", "dim_blocked_tiles") == true, \
		"dim_blocked_tiles muss Standard true sein")
	assert_eq(store.get_value("ui", "language"), "de", \
		"Sprach-Standard muss 'de' sein")
	assert_eq(store.get_value("game", "hint_style"), "pulse", \
		"Hinweis-Stil-Standard muss 'pulse' sein")
	assert_eq(store.get_value("audio", "master"), 1.0, \
		"Master-Lautstaerke-Standard muss 1.0 sein")
	assert_eq(store.get_value("display", "fullscreen"), false, \
		"Vollbild-Standard muss false sein")


func test_roundtrip_werte_ueberleben_speichern_und_laden() -> void:
	# Akzeptanzkriterium T39: "Werte ueberleben einen Neustart". Gespielt:
	# Aendere mehrere Werte, speichere, lade in einen NEUEN Store (das
	# simuliert den Neustart) und vergleiche.
	var store := SettingsStore.new()
	store.set_value("audio", "master", 0.5)
	store.set_value("display", "width", 1600)
	store.set_value("display", "height", 900)
	store.set_value("game", "dim_blocked_tiles", false)
	store.set_value("ui", "language", "en")
	store.save_to(TEST_PFAD)

	var neu_geladen := SettingsStore.new()
	neu_geladen.load_from(TEST_PFAD)

	assert_eq(neu_geladen.get_value("audio", "master"), 0.5, \
		"Master-Lautstaerke muss ueberleben")
	assert_eq(neu_geladen.get_value("display", "width"), 1600, \
		"Fensterbreite muss ueberleben")
	assert_eq(neu_geladen.get_value("display", "height"), 900, \
		"Fensterhoehe muss ueberleben")
	assert_true(neu_geladen.get_value("game", "dim_blocked_tiles") == false, \
		"dim_blocked_tiles=false muss ueberleben")
	assert_eq(neu_geladen.get_value("ui", "language"), "en", \
		"Sprache 'en' muss ueberleben")

	_test_datei_loeschen()


func test_dim_blocked_tiles_aus_gespeichert_und_gelesen() -> void:
	# Explizite Forderung aus T39: Der Standardwert true und das Speichern
	# von dim_blocked_tiles=false werden geprueft (eigener Test, damit die
	# Forderung gut sichtbar bleibt).
	var store := SettingsStore.new()
	assert_true(store.get_value("game", "dim_blocked_tiles") == true, \
		"Vor dem Aendern: Standard muss true sein")

	store.set_value("game", "dim_blocked_tiles", false)
	store.save_to(TEST_PFAD)

	var neu_geladen := SettingsStore.new()
	neu_geladen.load_from(TEST_PFAD)
	assert_true(neu_geladen.get_value("game", "dim_blocked_tiles") == false, \
		"Nach Speichern muss false gelesen werden")

	_test_datei_loeschen()


func test_fehlende_datei_liefert_standardwerte() -> void:
	# Akzeptanzkriterium T39: Eine nicht vorhandene Datei darf keinen
	# Fehler werfen; der Store bleibt bei den Standardwerten.
	var store := SettingsStore.new()
	store.load_from("user://test_settings/gibt_es_nicht.cfg")

	assert_true(store.get_value("game", "dim_blocked_tiles") == true, \
		"Fehlende Datei => dim_blocked_tiles bleibt Standard true")
	assert_eq(store.get_value("audio", "master"), 1.0, \
		"Fehlende Datei => master bleibt Standard 1.0")


func test_defekte_datei_liefert_standardwerte() -> void:
	# Akzeptanzkriterium T39: Eine defeekte (hier: muellige) Datei fuehrt zu
	# Standardwerten statt zu einem Absturz.
	_schreibe_test_datei("Das ist keine gueltige Einstellung.\n" \
		+ "!!!!\n[unbekannter_abschnitt]\nirgendwas=3\n")

	var store := SettingsStore.new()
	store.load_from(TEST_PFAD)

	assert_true(store.get_value("game", "dim_blocked_tiles") == true, \
		"Defekte Datei => dim_blocked_tiles bleibt Standard true")
	assert_eq(store.get_value("ui", "language"), "de", \
		"Defekte Datei => Sprache bleibt Standard 'de'")

	_test_datei_loeschen()


func test_falscher_typ_faellt_auf_standard_zurueck() -> void:
	# Eine handbearbeitete Datei kann Werte mit falschem Typ enthalten
	# (master="Laut" als String statt Zahl). Nur der betroffene Schluessel
	# faellt auf den Standard zurueck; uebrige gueltige Werte bleiben
	# erhalten. WICHTIG: Der Wert muss in ANFUEHRUNGSZEICHEN stehen, sonst
	# gilt die ganze Datei als syntaktisch defekt und ConfigFile.load()
	# lehnt sie komplett ab (das faellt unter "defekte Datei", siehe
	# test_defekte_datei_liefert_standardwerte).
	_schreibe_test_datei("[audio]\nmaster=\"Laut\"\nmusic=0.25\n")

	var store := SettingsStore.new()
	store.load_from(TEST_PFAD)

	assert_eq(store.get_value("audio", "master"), 1.0, \
		"master='Laut' (falscher Typ) => Standard 1.0")
	assert_eq(store.get_value("audio", "music"), 0.25, \
		"music=0.25 (gueltig) muss erhalten bleiben")
	# Der Abschnitt [game] fehlt in der Datei komplett: Alle game-Werte
	# muessen dann die Standardwerte sein.
	assert_true(store.get_value("game", "dim_blocked_tiles") == true, \
		"Fehlender Abschnitt => dim_blocked_tiles bleibt Standard true")

	_test_datei_loeschen()


## Schreibt den Text "inhalt" in die Test-Datei (Ordner wird angelegt).
## [param inhalt] Der rohe Text, der in die Datei soll.
func _schreibe_test_datei(inhalt: String) -> void:
	DirAccess.make_dir_recursive_absolute("user://test_settings")
	var datei := FileAccess.open(TEST_PFAD, FileAccess.WRITE)
	assert_true(datei != null, "Test-Datei laesst sich nicht oeffnen")
	if datei == null:
		return
	datei.store_string(inhalt)
	datei.close()


## Loescht die Test-Datei wieder, damit jeder Test clean startet.
func _test_datei_loeschen() -> void:
	DirAccess.remove_absolute(TEST_PFAD)