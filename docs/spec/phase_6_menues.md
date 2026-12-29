# Phase 6 – Menüs, Einstellungen, Speichern, Lokalisierung, Audio
Gilt für alle Aufgaben: AK-STD. Menüs: große Buttons, wenig Ebenen, zentrierte Spalte mit maximaler Breite (wirkt auch bei 21:9), Fokus-Navigation per Tastatur und Gamepad. Alle Menüs und Dialoge liegen im GameFrame (16:9-Spielbereich), der Hintergrund füllt das ganze Fenster. Abdunkelnde Overlays (z. B. Pause) bedecken das ganze Fenster, ihr Inhalt liegt im GameFrame. Teststrategie bei UI mit 1920x1080 und 3440x1440.

### T39 – SettingsStore und SettingsManager
- **Ziel:** Einstellungen laden, speichern, anwenden.
- **Abhängigkeiten:** T06
- **Dateien:** `scripts/logic/settings_store.gd`, `autoload/settings_manager.gd`, `tests/test_settings_store.gd`
- **Schnittstelle:** `SettingsStore` (RefCounted): `load_from(path: String) -> void`, `save_to(path: String) -> void`, `get_value(section: String, key: String)`, `set_value(section, key, value)`, Standardwerte laut `04` (u. a. `[game] dim_blocked_tiles = true`). `SettingsManager`: `signal setting_changed(key: StringName, value: Variant)` (auch `setting_changed(&"dim_blocked_tiles", wert)`), Getter/Setter je Einstellung, `apply_display() -> void` (Vollbild, Fenstermodus, Größe, `min_size` 1280x720).
- **Schritte:** 1. Test (Roundtrip, fehlende Datei, Standardwerte; inkl. Test für Standardwert und Speichern von `dim_blocked_tiles`). 2. Store. 3. Manager.
- **Akzeptanzkriterien:** Werte überleben einen Neustart. Defekte Datei führt zu Standardwerten. AK-STD.
- **Teststrategie:** Automatisch für den Store, manuell für Anzeige.
- **Status:** `[x]`

### T40 – AudioManager und Busse
- **Ziel:** Sounds abspielen, Lautstärke steuern.
- **Abhängigkeiten:** T39
- **Dateien:** `default_bus_layout.tres`, `scripts/audio/sound_names.gd`, `autoload/audio_manager.gd`
- **Schnittstelle:** Busse `Master`, `Music`, `SFX`. `SoundNames` (Konstanten laut Sound-Liste in `04`). `AudioManager`: `play_sfx(name: StringName) -> void` (lädt `res://assets/audio/sfx/<name>.wav`, Pool von 8 Playern, fehlende Datei: einmalige Warnung, still), `play_music() -> void`, `set_bus_volume(bus: StringName, linear: float) -> void`. Reagiert auf `setting_changed`.
- **Schritte:** 1. Busse. 2. Manager. 3. Aufrufe in Controller (select, match, invalid, hint, shuffle, undo, win, lose) und Menü-Buttons (click).
- **Akzeptanzkriterien:** Ohne Sounddateien keine Fehler. Mit Dateien hört man die Effekte, Lautstärkeregler wirken. AK-STD.
- **Teststrategie:** Manuell.
- **Umsetzung:** In drei Teile geteilt (Teilauftrag zu groß für einen Durchlauf):
  Teil A = `default_bus_layout.tres` + `scripts/audio/sound_names.gd`,
  Teil B = `scripts/audio/sound_pool.gd` (Klasse `SoundPool`, Pool von 8 Playern),
  Teil C = `autoload/audio_manager.gd` (Autoload, nutzt `SoundPool`).
- **Status:** `[x]`

### T41 – Platzhalter-Sounds erzeugen
- **Ziel:** 9 WAV-Dateien per Skript.
- **Abhängigkeiten:** T40
- **Dateien:** `tools/generate_placeholder_sounds.gd`, `assets/audio/sfx/*.wav`
- **Schnittstelle:** Generator (`extends SceneTree`) schreibt WAV (44100 Hz, 16 Bit, mono) mit eigenem WAV-Header über `FileAccess`, Töne laut Tabelle in `04`, mit kurzer Ein-/Ausblendung gegen Knacken, Amplitude maximal 0.4.
- **Schritte:** 1. Generator. 2. Ausführen. 3. In Godot anhören.
- **Akzeptanzkriterien:** 9 Dateien mit den Namen aus `04`, spielen im Spiel ab, kein Knacken. Austausch durch echte Dateien gleichen Namens funktioniert ohne Codeänderung. AK-STD.
- **Teststrategie:** Manuell.
- **Status:** `[ ]`

### T42 – Lokalisierung DE/EN
- **Ziel:** Alle sichtbaren Texte über `tr()`.
- **Abhängigkeiten:** T39, T26
- **Dateien:** `data/translations/ui.csv`, `project.godot` (Übersetzungen), Skripte mit UI-Texten (ändern)
- **Schnittstelle:** CSV mit Spalten `keys,de,en`. Schlüsselschema `BEREICH_NAME` (z. B. `HUD_HINT`, `MENU_NEW_GAME`, `SETTINGS_VOLUME`, `DIALOG_WIN_TITLE`, `ACH_FIRST_WIN_NAME`, `ACH_FIRST_WIN_DESC`). Standard Deutsch, Fallback Englisch. Sprachwechsel über `TranslationServer.set_locale()` aus `SettingsManager`.
- **Schritte:** 1. Alle bisherigen Texte sammeln. 2. CSV. 3. Sprachwechsel testen.
- **Akzeptanzkriterien:** Keine Schlüssel mehr sichtbar. Sprachwechsel wirkt sofort oder nach Szenenwechsel. Umlaute korrekt (UTF-8). AK-STD.
- **Teststrategie:** Manuell in DE und EN.
- **Status:** `[ ]`

### T43 – Hauptmenü
- **Ziel:** Einfaches Hauptmenü.
- **Abhängigkeiten:** T07, T42
- **Dateien:** `scenes/main_menu.tscn`, `scripts/ui/main_menu.gd`
- **Schnittstelle:** Buttons Fortsetzen (nur sichtbar, wenn Spielstand existiert), Neues Spiel, Einstellungen, Beenden. Zentrierte Spalte mit maximaler Breite. Erster Button hat Fokus.
- **Schritte:** 1. Szene. 2. Verdrahten mit `SceneRouter`.
- **Akzeptanzkriterien:** Bedienbar mit Maus, Tastatur und Gamepad. Bei 21:9 mittig und nicht gestreckt. AK-STD.
- **Teststrategie:** Manuell.
- **Status:** `[ ]`

### T44 – Einstellungsmenü
- **Ziel:** Alle Einstellungen bedienbar.
- **Abhängigkeiten:** T39, T40, T32, T42
- **Dateien:** `scenes/settings_menu.tscn`, `scripts/ui/settings_menu.gd`
- **Schnittstelle:** Regler Master/Musik/Effekte, Theme-Auswahl (aus `ThemeManager`), Vollbild, Fenstermodus und Auflösung (nur Größen, die auf den Bildschirm passen), Hinweisstil, Schalter „Einfacher Modus: blockierte Steine abdunkeln“ (`dim_blocked_tiles`, wirkt sofort und wird gespeichert), Sprache, Zurück. Änderungen wirken sofort und werden gespeichert.
- **Schritte:** 1. Szene. 2. Verdrahten.
- **Akzeptanzkriterien:** Jede Einstellung wirkt und bleibt nach Neustart erhalten. AK-STD.
- **Teststrategie:** Manuell, inkl. Neustart.
- **Status:** `[ ]`

### T45 – Layout-Registry und Neues-Spiel-Auswahl
- **Ziel:** Layouts automatisch finden und auswählen.
- **Abhängigkeiten:** T13, T32, T43
- **Dateien:** `scripts/logic/layout_registry.gd`, `scenes/new_game_dialog.tscn`, `scripts/ui/new_game_dialog.gd`, `tests/test_layout_registry.gd`
- **Schnittstelle:** `LayoutRegistry`: `static func scan(paths: Array[String]) -> Array[LayoutData]` (nur gültige, sortiert nach Name, ungültige mit `push_warning`). Pfade: `res://data/layouts` und `<Exe-Ordner>/Layouts`. Dialog: Layout-Liste, Theme-Liste, Start. Auswahl wird gespeichert (`last_layout_id`, `theme_id`).
- **Schritte:** 1. Test mit temporärem Ordner. 2. Registry. 3. Dialog.
- **Akzeptanzkriterien:** Eine zusätzliche gültige JSON im Ordner erscheint ohne Codeänderung, eine ungültige wird ignoriert. Bei nur einem Layout ist es vorausgewählt. AK-STD.
- **Teststrategie:** Automatisch für `scan`, manuell für den Dialog.
- **Status:** `[ ]`

### T46 – Spielstand speichern und fortsetzen
- **Ziel:** Laufende Partie sichern.
- **Abhängigkeiten:** T20, T43
- **Dateien:** `scripts/logic/savegame_codec.gd`, `autoload/save_manager.gd`, `scripts/logic/game_session.gd` (ändern: `restore(...)`), `tests/test_savegame_codec.gd`
- **Schnittstelle:** `SavegameCodec`: `static func to_dict(session: GameSession, layout_id: String, theme_id: String, seed_value: int) -> Dictionary`, `static func from_dict(data: Dictionary) -> Dictionary` (leer bei Fehler). `SaveManager`: `save_current(...)`, `has_savegame() -> bool`, `load_savegame() -> Dictionary`, `delete_savegame() -> void` (Datei `user://savegame.json`). Speichern bei Pause, Menü und Fensterschließen (`NOTIFICATION_WM_CLOSE_REQUEST`). Löschen bei Sieg und bei aufgegebener Partie.
- **Schritte:** 1. Test (Roundtrip mit Arten, entfernten Steinen, Verlauf, Zählern). 2. Codec. 3. Manager. 4. Wiederherstellung in der Session.
- **Akzeptanzkriterien:** Nach Neustart geht es exakt weiter, auch Undo funktioniert über den gespeicherten Verlauf. Defekte Datei wird ignoriert. AK-STD.
- **Teststrategie:** Automatisch für Codec, manuell für den Ablauf.
- **Notiz (K30):** BoardView.build muss für bereits entfernte Steine losgelöste Views anlegen (nicht im Baum), damit Undo nach dem Fortsetzen funktioniert.
- **Status:** `[ ]`

### T47 – StatsStore und StatsManager
- **Ziel:** Statistik für Achievements.
- **Abhängigkeiten:** T39
- **Dateien:** `scripts/logic/stats_store.gd`, `autoload/stats_manager.gd`, `tests/test_stats_store.gd`
- **Schnittstelle:** `StatsStore`: `record_game_started(theme_id: String) -> void`, `record_result(result: Dictionary) -> void`, Getter `wins`, `best_time_seconds`, `themes_played`, `layouts_won`, `to_dict()`, `from_dict()`. `StatsManager`: lädt und speichert `user://stats.json`.
- **Schritte:** 1. Test. 2. Store. 3. Manager. 4. `StatsManager` verbindet sich in `_ready()` mit `GameEvents.game_started` und `GameEvents.game_finished` (kein direkter Aufruf aus dem GameController).
- **Akzeptanzkriterien:** Siege, Bestzeit und Mengen werden korrekt geführt und überleben einen Neustart. AK-STD.
- **Teststrategie:** Automatisch.
- **Status:** `[ ]`
