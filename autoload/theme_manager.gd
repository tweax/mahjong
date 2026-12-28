## theme_manager.gd
##
## Zweck: Verwaltet alle Themes zur Laufzeit (Aufgabe T32): beim Spielstart
##        wird der Theme-Ordner gescannt, das aktuelle Theme geladen und auf
##        Wunsch umgeschaltet. Die Debug-Taste T wechselt zu Laufzeit durch
##        alle gueltigen Themes.
## Zusammenspiel: Als Autoload ist es im ganzen Spiel unter dem Namen
##        "ThemeManager" verfuegbar. Es benutzt den ThemeScanner (T30) zum
##        Finden und Pruefen der Themes und den ThemeLoader (T31), um die
##        PNGs in Texturen zu verwandeln. Die BoardView hoert auf das Signal
##        theme_changed und zeichnet alle Steine mit den neuen Texturen.
## Wo änderst du was?:
##   - Debug-Taste ändern: Konstante DEBUG_THEME_KEY oben in dieser Datei.
##   - Ein Theme hinzufügen/entfernen: nur den Ordner unter Themes/ anlegen
##     oder löschen (siehe Handbuch Phase 4); an diesem Skript ändert sich
##     nichts, der nächste Scan findet es automatisch.
##   - Hintergrund eines Themes ändern: Datei background.png im Theme-Ordner
##     oder "background_color"/"background_color_bottom" in der theme.json
##     (K32); auch hier ist an diesem Skript nichts zu ändern.
## Lernhinweise:
##   - Autoload-Skripte erben von Node und werden VOR allen Szenen an die
##     Spiel-Wurzel gehängt. Darum läuft _ready() hier, bevor die game.tscn
##     ueberhaupt existiert – das Board kann also sofort darauf zugreifen.
##   - Ein Signal mit Wert wird mit .emit(wert) ausgeschickt; wer sich mit
##     ThemeManager.theme_changed.connect(meine_funktion) angemeldet hat,
##     bekommt die neue Theme-ID als Parameter.
extends Node

## Wird ausgeschickt, wenn das aktive Theme wirklich gewechselt hat (neue
## Texturen geladen). Wert: id des neuen Themes (Ordnername, z. B. "Standard").
signal theme_changed(theme_id: String)

## Das Ersatz-Theme: Ist ein angefordertes Theme unbekannt oder defekt,
## wechselt das Spiel darauf (Schnittstellen-Vorgabe aus T32).
const STANDARD_ID := "Standard"

## Debug-Taste fuer den Theme-Wechsel zur Laufzeit (Akzeptanzkriterium T32).
## Es zaehlt der PHYSISCHE Tastencode, damit der Wechsel auf jedem
## Tastaturlayout gleich funktioniert.
const DEBUG_THEME_KEY := KEY_T

## Alle gefundenen Themes (gueltige und ungueltige), alphabetisch nach id.
var _infos: Array[ThemeInfo] = []

## Texturen des aktiven Themes: StringName Steinart -> Texture2D.
## Leer, solange kein Theme erfolgreich geladen wurde.
var _texturen: Dictionary = {}

## Hintergrund-Bild des aktiven Themes (K32); null, wenn das Theme kein
## background.png hat oder es nicht geladen werden konnte.
var _hintergrund_textur: Texture2D = null

## Hintergrund-Farben des aktiven Themes (K32): leer, eine Farbe (einfarbige
## Flaeche) oder zwei Farben (senkrechter Verlauf von oben nach unten).
## Relevant nur, wenn es kein Hintergrund-Bild gibt.
var _hintergrund_farben: Array[Color] = []

## id des aktiven Themes; "" bedeutet "bisher nichts geladen".
var _aktuelle_id: String = ""


func _ready() -> void:
	# Beim Spielstart: Ordner scannen und das Standard-Theme laden.
	refresh_themes()


## Scannt den Theme-Ordner neu und stellt sicher, dass ein gueltiges Theme
## aktiv ist. Erster Aufruf (Spielstart): laedt "Standard". Spaetere Aufrufe
## (z. B. aus dem Optionsmenue): Das aktuelle Theme bleibt, solange es noch
## existiert und gueltig ist; sonst wird auf "Standard" gewechselt. Fuer das
## aktuelle Theme werden die Texturen nicht neu geladen – das passiert nur
## beim echten Wechsel.
func refresh_themes() -> void:
	_infos = ThemeScanner.scan(ThemeScanner.get_themes_root())

	# Aktuelles Theme noch bekannt und gueltig? Dann ist nichts zu tun.
	if _hat_gueltiges_info(_aktuelle_id):
		return
	set_current_theme(STANDARD_ID)


## Liefert true, wenn es ein Theme mit dieser id gibt und es vollstaendig ist.
func _hat_gueltiges_info(theme_id: String) -> bool:
	if theme_id == "":
		return false
	var info := _suche_info(theme_id)
	return info != null and info.is_valid


## Sucht eine ThemeInfo per id (exakter Vergleich mit dem Ordnernamen).
## Gibt null zurueck, wenn die id nicht gefunden wurde.
func _suche_info(theme_id: String) -> ThemeInfo:
	for info in _infos:
		if info.id == theme_id:
			return info
	return null


## Liste aller gefundenen Themes, alphabetisch nach id sortiert. Zurueck
## wird eine KOPIE, damit Aufrufer die Liste des Managers nicht versehentlich
## veraendern koennen.
func get_theme_infos() -> Array[ThemeInfo]:
	return _infos.duplicate()


## id des aktuell aktiven Themes; "" solange noch kein Theme geladen wurde.
func get_current_id() -> String:
	return _aktuelle_id


## Textur fuer eine Steinart im aktiven Theme; null, wenn die Art nicht
## enthalten ist (z. B. weil ueberhaupt kein Theme geladen werden konnte).
func get_texture(art: StringName) -> Texture2D:
	if not _texturen.has(art):
		return null
	return _texturen[art] as Texture2D


## Hintergrund-Bild des aktiven Themes (K32); null, wenn das Theme kein
## background.png hat oder es nicht geladen werden konnte. Erst danach
## kommen die Farben aus get_background_colors() zum Zug.
func get_background_texture() -> Texture2D:
	return _hintergrund_textur


## Hintergrund-Farben des aktiven Themes (K32): leer, eine Farbe (einfarbige
## Flaeche) oder zwei Farben (senkrechter Verlauf von oben nach unten).
## Relevant nur, wenn get_background_texture() null ist. Wird eine KOPIE
## zurueckgegeben, damit Aufrufer die Liste des Managers nicht veraendern.
func get_background_colors() -> Array[Color]:
	return _hintergrund_farben.duplicate()


## Wechselt auf das Theme mit der uebergebenen id. Unbekannte oder defekte
## Themes fuehren zu einer Warnung; statt ihnen wird "Standard" geladen
## (Vorgabe aus T32). Koennte auch "Standard" nicht geladen werden, bleibt
## der bisherige Zustand stehen, damit das Spiel nicht stillschweigend ohne
## Grafiken dasteht.
func set_current_theme(theme_id: String) -> void:
	# Schon aktiv? Dann eruebrigt ein erneutes Laden (und erneutes Signal)
	# nichts – frueher Abbruch spart z. B. im Optionsmenue Arbeit.
	if theme_id == _aktuelle_id and not _texturen.is_empty():
		return

	var info := _suche_info(theme_id)
	if info == null or not info.is_valid:
		GameLog.warn("Theme '" + theme_id + "' ist nicht verfuegbar - " \
				+ "Es wird auf Standard gewechselt.")
		info = _suche_info(STANDARD_ID)
		if info == null or not info.is_valid:
			# Auch Standard fehlt oder ist defekt (nur bei kaputtem Spiel
			# moeglich): Alten Zustand behalten statt nichts anzuzeigen.
			GameLog.error("Kein Theme ladbar - Der bisherige Zustand bleibt.")
			return

	# Texturen laden; ein LEERES Ergebnis heisst: das Theme ist auf der
	# Festplatte defekt (einzelnes kaputtes Bild, siehe ThemeLoader T31).
	var texturen := ThemeLoader.load_textures(info)
	if texturen.is_empty():
		GameLog.warn("Theme '" + info.id + "' konnte nicht geladen werden - " \
				+ "Das bisherige Theme bleibt aktiv.")
		return

	# Alles gut: neuen Stand uebernehmen und die Welt darueber informieren.
	_aktuelle_id = info.id
	_texturen = texturen

	# Hintergrund-Daten (K32): werden bei jedem echten Wechsel neu bestimmt;
	# beim Fallback auf "Standard" steht info schon auf Standard, dann gilt
	# dessen Hintergrund. Das Bild wird nur geladen, wenn das Theme ueber-
	# haupt eines hat – sonst wuerde ThemeLoader.load_background() über
	# eine fehlende (aber erlaubte) Datei warnen.
	_hintergrund_textur = null
	_hintergrund_farben = []
	if info.has_background_image:
		_hintergrund_textur = ThemeLoader.load_background(info)
	if info.has_background_color:
		if info.background_color_bottom == info.background_color:
			# Nur eine gueltige Farbe: einfaechrige Flaeche.
			_hintergrund_farben = [info.background_color]
		else:
			# Zwei Farben: senkrechter Verlauf von oben nach unten.
			_hintergrund_farben = [info.background_color, info.background_color_bottom]

	GameLog.info("Theme gewechselt: " + info.display_name)
	theme_changed.emit(_aktuelle_id)


## Debug-Taste T (Akzeptanzkriterium T32): wechselt durch alle gueltigen
## Themes. Laeuft ueber _unhandled_input, damit der Wechsel nur ausloest,
## wenn kein Menue oder Knopf den Tastendruck schon verbraucht hat.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo \
			and event.physical_keycode == DEBUG_THEME_KEY:
		_wechse_zum_naechsten_theme()


## Wechselt zum naechsten gueltigen Theme (alphabetische Reihenfolge, am
## Ende von vorn von neu an). Ohne gueltige Themes passiert nichts.
func _wechse_zum_naechsten_theme() -> void:
	var gueltige_ids: Array[String] = []
	for info in _infos:
		if info.is_valid:
			gueltige_ids.append(info.id)
	if gueltige_ids.is_empty():
		return  # Nichts zum Wechseln da.

	# Index des aktuellen Themes; -1 heisst "unbekannt" -> dann beginnt die
	# Runde beim ersten Eintrag. % (Modulo) fuehrt am Ende wieder zu Anfang.
	var index := gueltige_ids.find(_aktuelle_id)
	var naechste_index := (index + 1) % gueltige_ids.size()
	set_current_theme(gueltige_ids[naechste_index])