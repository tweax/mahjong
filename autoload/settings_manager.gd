## settings_manager.gd
##
## Zweck: Der Autoload "SettingsManager" (Aufgabe T39) ist die einzige
##        Stelle, ueber die das Spiel Einstellungen liest und aendert.
##        Er laedt beim Start user://settings.cfg (ueber SettingsStore,
##        mit Standardwerten als Rueckfall), stellt jeden Wert als
##        get_xxx()-Funktion bereit, prueft und speichert bei set_xxx()
##        sofort in die Datei und sendet dazu das Signal setting_changed.
##        Ausserdem wendet apply_display() Fenstermodus und Fenstergroesse
##        ueber DisplayServer an.
## Zusammenspiel: Benutzt SettingsStore (scripts/logic/settings_store.gd)
##        fuer Laden/Speichern und GameConfig (scripts/config/game_config.gd)
##        fuer die Mindest-Fenstergroesse. Registriert in project.godot als
##        Autoload "SettingsManager". Die Menues (T44) und der Theme-Wechsel
##        (T43) werden spaeter hierauf zugreifen; der Uebergabe-Code an
##        tile_view.gd (dim_blocked_tiles) kommt mit T45.
## Wo änderst du was?:
##   - Eine neue Einstellung: erst tests/test_settings_store.gd, dann
##     scripts/logic/settings_store.gd (_standard_werte()) und hier eine
##     get_-/set_-Funktion nach dem gleichen Muster.
##   - Der Dateipfad der Einstellungen: Konstante EINSTELLUNGS_PFAD.
##   - Fensterverhalten (Modi, Groessen): apply_display() und set_window_*.
## Lernhinweise:
##   - Ein Autoload ist eine Node, die Godot beim Start automatisch erzeugt
##     und unter dem Namen aus project.godot im gesamten Spiel verfuegbar
##     macht (wie hier schon GameLog, GameEvents, SceneRouter, ThemeManager).
##   - DisplayServer ist die Godot-Schnittstelle zum Fensterbetrieb:
##     window_set_mode() waehlt Fenster/Vollbild, window_set_flag() schaltet
##     zusaetzlich z. B. den randlosen Modus (borderless),
##     window_set_size()/window_set_min_size() setzen die Groesse in Pixel.
##   - Das Signal setting_changed traegt den Schluesselnamen als StringName
##     mit, damit Empfaenger (z. B. kuenftige Menues) nur einen Namen
##     vergleichen muessen.
extends Node

## Wird gesendet, wenn sich eine Einstellung geaendert hat (und
## gespeichert wurde). [param schluessel] Der Schluesselname, z. B.
## "master" oder "dim_blocked_tiles". [param wert] Der neue Wert.
signal setting_changed(schluessel: StringName, wert: Variant)

## Pfad der Einstellungsdatei im Benutzerverzeichnis (user:// zeigt auf
## das beschreibbare Verzeichnis des Spielers, nie ins Projekt).
const EINSTELLUNGS_PFAD := "user://settings.cfg"

## Der eigentliche Daten-Speicher (reine Logik, hier nur gekapselt).
var _store := SettingsStore.new()


## ----------------------------------------------------------------------
## Lebenszyklus und Anzeige
## ----------------------------------------------------------------------

## Beim Start: Einstellungen aus der Datei laden (fehlt die Datei, greifen
## automatisch die Standardwerte) und das Fenster danach ausrichten.
func _ready() -> void:
	_store.load_from(EINSTELLUNGS_PFAD)
	apply_display()


## Wendet die gespeicherten Fenster-Einstellungen an: Vollbild oder
## Fenstermodus, Fenstergroesse und Mindestgroesse. Wird beim Start und
## nach jeder passenden set_-Funktion aufgerufen.
func apply_display() -> void:
	var ist_vollbild: bool = _store.get_value("display", "fullscreen")
	if ist_vollbild:
		# Echter Vollbildmodus. Achtung: Godot schaltet beim Vollbild das
		# randlos-Flag erzwungen an, deshalb hier ausdruecklich wieder aus.
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
	else:
		var fenster_modus: String = _store.get_value("display", "window_mode")
		if fenster_modus == "borderless":
			# Randloser Vollbildmodus: gleiche Groesse wie der Bildschirm,
			# aber mit Fensterrahmen-Verhalten (laesst sich verschieben).
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
		else:
			# Gewoehnliches Fenster ("windowed" ist auch der Rueckfall fuer
			# unbekannte Werte).
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
	# Groesse in Pixeln setzen; die Mindestgroesse kommt aus GameConfig
	# (dieselben Werte wie in project.godot, damit alles an einer Stelle steht).
	var breite: int = _store.get_value("display", "width")
	var hoehe: int = _store.get_value("display", "height")
	DisplayServer.window_set_size(Vector2i(breite, hoehe))
	DisplayServer.window_set_min_size(GameConfig.MIN_WINDOW_SIZE)


## ----------------------------------------------------------------------
## Abfragen (get_)
## ----------------------------------------------------------------------

## [return] Master-Lautstaerke als Zahl zwischen 0.0 und 1.0.
func get_master_volume() -> float: return _store.get_value("audio", "master")

## [return] Musik-Lautstaerke als Zahl zwischen 0.0 und 1.0.
func get_music_volume() -> float: return _store.get_value("audio", "music")

## [return] Effekt-Lautstaerke als Zahl zwischen 0.0 und 1.0.
func get_sfx_volume() -> float: return _store.get_value("audio", "sfx")

## [return] true, wenn das Spiel im Vollbild laeuft.
func get_fullscreen() -> bool: return _store.get_value("display", "fullscreen")

## [return] Fenstermodus als Text: "windowed" oder "borderless".
func get_window_mode() -> String: return _store.get_value("display", "window_mode")

## [return] Gewuenschte Fensterbreite in Pixeln.
func get_window_breite() -> int: return _store.get_value("display", "width")

## [return] Gewuenschte Fensterhoehe in Pixeln.
func get_window_hoehe() -> int: return _store.get_value("display", "height")

## [return] Ordnername des aktiven Themes ("Standard" = mitgeliefert).
func get_theme_id() -> String: return _store.get_value("game", "theme_id")

## [return] Stil des Hinweises: "pulse" oder "outline".
func get_hint_style() -> String: return _store.get_value("game", "hint_style")

## [return] ID des zuletzt gespielten Layouts; leer, wenn nie gespielt.
func get_last_layout_id() -> String: return _store.get_value("game", "last_layout_id")

## [return] true = blockierte Steine dimmen ("Einfacher Modus").
func get_dim_blocked_tiles() -> bool: return _store.get_value("game", "dim_blocked_tiles")

## [return] Sprache des Texts: "de" oder "en".
func get_language() -> String: return _store.get_value("ui", "language")


## ----------------------------------------------------------------------
## Aenderungen (set_): pruefen, speichern, Signal senden
## ----------------------------------------------------------------------

## [param wert] Neue Master-Lautstaerke; wird auf 0.0 bis 1.0 begrenzt.
func set_master_volume(wert: float) -> void:
	_setze("audio", "master", clampf(wert, 0.0, 1.0))


## [param wert] Neue Musik-Lautstaerke; wird auf 0.0 bis 1.0 begrenzt.
func set_music_volume(wert: float) -> void:
	_setze("audio", "music", clampf(wert, 0.0, 1.0))


## [param wert] Neue Effekt-Lautstaerke; wird auf 0.0 bis 1.0 begrenzt.
func set_sfx_volume(wert: float) -> void:
	_setze("audio", "sfx", clampf(wert, 0.0, 1.0))


## [param wert] true = Vollbild an, false = aus. Wirkt sofort aufs Fenster.
func set_fullscreen(wert: bool) -> void:
	_setze("display", "fullscreen", wert)
	apply_display()


## [param wert] Neuer Fenstermodus; erlaubt sind nur "windowed" und
## "borderless". Andere Werte werden mit Warnung verworfen.
func set_window_mode(wert: String) -> void:
	if wert != "windowed" and wert != "borderless":
		push_warning("Unbekannter Fenstermodus (erlaubt: windowed, borderless): " + wert)
		return
	_setze("display", "window_mode", wert)
	apply_display()


## [param wert] Neue Fensterbreite in Pixeln; untere Grenze ist die
## Mindestbreite aus GameConfig. Wirkt sofort aufs Fenster.
func set_window_breite(wert: int) -> void:
	_setze("display", "width", maxi(wert, GameConfig.MIN_WINDOW_SIZE.x))
	apply_display()


## [param wert] Neue Fensterhoehe in Pixeln; untere Grenze ist die
## Mindesthoehe aus GameConfig. Wirkt sofort aufs Fenster.
func set_window_hoehe(wert: int) -> void:
	_setze("display", "height", maxi(wert, GameConfig.MIN_WINDOW_SIZE.y))
	apply_display()


## [param wert] Ordnername des neuen Themes; leeren Wert lehnt der
## ThemeManager selbst ab (Rueckfall auf "Standard").
func set_theme_id(wert: String) -> void:
	_setze("game", "theme_id", wert)


## [param wert] Neuer Hinweis-Stil; erlaubt sind nur "pulse" und "outline".
func set_hint_style(wert: String) -> void:
	if wert != "pulse" and wert != "outline":
		push_warning("Unbekannter Hinweis-Stil (erlaubt: pulse, outline): " + wert)
		return
	_setze("game", "hint_style", wert)


## [param wert] ID des zuletzt gespielten Layouts (wird von T45 gesetzt).
func set_last_layout_id(wert: String) -> void:
	_setze("game", "last_layout_id", wert)


## [param wert] true = blockierte Steine dimmen ("Einfacher Modus").
func set_dim_blocked_tiles(wert: bool) -> void:
	_setze("game", "dim_blocked_tiles", wert)


## [param wert] Neue Sprache; erlaubt sind nur "de" und "en". Der eigentliche
## Uebergabe-Code an TranslationServer kommt mit T42.
func set_language(wert: String) -> void:
	if wert != "de" and wert != "en":
		push_warning("Unbekannte Sprache (erlaubt: de, en): " + wert)
		return
	_setze("ui", "language", wert)


## Gemeinsamer Kern aller set_-Funktionen: Wert nur uebernehmen, wenn er
## sich wirklich aendert, dann sofort speichern und das Signal senden.
## [param abschnitt] Abschnitt im Store, z. B. "audio".
## [param schluessel] Schluessel im Abschnitt, z. B. "master".
## [param wert] Der neue (bereits gepruefte) Wert.
func _setze(abschnitt: String, schluessel: String, wert: Variant) -> void:
	var alter_wert: Variant = _store.get_value(abschnitt, schluessel)
	if alter_wert == wert:
		return  # Nichts geaendert: kein Signal, kein Speichern.
	_store.set_value(abschnitt, schluessel, wert)
	_store.save_to(EINSTELLUNGS_PFAD)
	setting_changed.emit(StringName(schluessel), wert)