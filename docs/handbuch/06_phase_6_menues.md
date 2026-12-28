# Handbuch – Phase 6: Menüs und Einstellungen

Diese Seite beschreibt die Menüs und Einstellungen des Spiels. Phase 6
macht das, wofür die Logik aus den früheren Phasen vorbereitet ist:
Einstellungen speichern und laden (T39), das Theme-Auswahlmenü (T43)
und das eigentliche Einstellungsmenü (T44).

## T39 – SettingsStore und SettingsManager

### Was wurde gebaut

- `scripts/logic/settings_store.gd`: Der **SettingsStore** ist die reine
  Daten-Logik (keine Nodes, keine Godot-Signale). Er hält alle
  Einstellungen in einer Dictionary `_werte`, kennt die Standardwerte
  (`_standard_werte()`) und kann sie als INI-Datei speichern (`save_to()`)
  und laden (`load_from()`). Fehlt die Datei oder ist ein Eintrag
  defekt/falschen Typs, gilt automatisch der Standardwert – das Spiel
  stürzt nie ab.
- `autoload/settings_manager.gd`: Der Autoload **SettingsManager** ist
  die einzige Stelle, über die das Spiel Einstellungen liest und ändert.
  Er lädt beim Start `user://settings.cfg`, stellt jeden Wert als
  `get_xxx()`-Funktion bereit, prüft und speichert bei `set_xxx()` sofort
  in die Datei und sendet dazu das Signal `setting_changed`.
  `apply_display()` wendet Fenstermodus und Fenstergroße über
  `DisplayServer` an.
- `project.godot`: Der Autoload `SettingsManager` ist registriert
  (nach `ThemeManager`).
- `tests/test_settings_store.gd`: Sechs Tests für den Store
  (Standardwerte, Roundtrip, defekte Datei, fehlende Datei, falscher
  Typ, `dim_blocked_tiles`).

### So funktioniert es (Schritt für Schritt)

1. **Start:** Godot erzeugt den Autoload. `_ready()` in
   `settings_manager.gd` ruft `_store.load_from("user://settings.cfg")`
   auf. Existiert die Datei nicht (erster Start), bleiben einfach die
   Standardwerte stehen.
2. **Abfragen:** Jedes Spiel liest eine Einstellung nur über den
   Manager, z. B. `SettingsManager.get_dim_blocked_tiles()` oder
   `get_master_volume()`. Der Manager fragt den Store mit
   `get_value(abschnitt, schluessel)` ab; fehlt der Schlüssel, kommt
   der Standardwert zurück.
3. **Ändern:** Eine `set_xxx()`-Funktion (z. B. `set_fullscreen(true)`)
   prüft den Wert (Lautstärke wird auf 0.0–1.0 begrenzt, Text-Werte
   wie `"windowed"`/`"pulse"` gegen eine Liste geprüft), ruft dann den
   gemeinsamen Kern `_setze()` auf.
4. **`_setze()`:** Ist der Wert gleich alt, passiert nichts (kein
   Signal, kein Speichern). Sonst: Wert in den Store schreiben, sofort
   `save_to()` in die Datei, dann `setting_changed(Schlüsselname, Wert)`
   senden. Empänger (später die Menüs T44) vergleichen nur den Namen.
5. **Fenster:** `set_fullscreen()`, `set_window_mode()`,
   `set_window_breite()` und `set_window_hoehe()` rufen zusätzlich
   `apply_display()` auf, das Fenstermodus, Größe und Mindestgröße
   (aus `GameConfig.MIN_WINDOW_SIZE`) über `DisplayServer` setzt.
6. **Dateiformat:** Die Datei ist eine normale INI-Datei
   (`[audio]`, `[display]`, `[game]`, `[ui]` mit `schlüssel=wert`).
   Textwerte stehen in Anführungszeichen. Die genaue Liste der
   Schlüssel steht in `docs/spec/04_datenmodelle.md`.

### Wo ändere ich was?

- **Standardwert einer Einstellung ändern:** `_standard_werte()` in
  `scripts/logic/settings_store.gd` (zuerst Tests in
  `tests/test_settings_store.gd` anpassen!).
- **Neue Einstellung ergänzen:** Zuerst den Test, dann
  `_standard_werte()` im Store und im Manager eine `get_`-/`set_`-Funktion
  nach dem gleichen Muster.
- **Dateipfad der Einstellungen:** Konstante `EINSTELLUNGS_PFAD` in
  `autoload/settings_manager.gd` (Standard `user://settings.cfg`).
- **Fensterverhalten (Modi, Größen):** `apply_display()` und die
  `set_window_*`-Funktionen im Manager.
- **Welche Schlüssel existieren (Doku):** `docs/spec/04_datenmodelle.md`.

### Typische Änderungen

- **Neuen Wert für eine bestehende Kategorie ergänzen:** Nur den Store
  erweitern (`_standard_werte()`), der Manager bekommt die neue
  `get_`-/`set_`-Funktion nach dem Muster von `set_hint_style()`.
- **Prüfung verschärfen (z. B. neuer erlaubter Text-Wert):** Die
  Prüfung sitzt in der `set_`-Funktion des Managers, nicht im Store –
  der Store bleibt bewusst type-los und robust.

### Begriffe

- **SettingsStore:** Die reine Daten-Logik für Einstellungen
  (Dictionary + Standardwerte + Laden/Speichern). Testbar ohne Fenster.
- **SettingsManager:** Der Autoload drumherum: get_/set_-Funktionen,
  Prüfung, sofortiges Speichern, Signal `setting_changed`,
  Fenster-Anwendung.
- **user://:** Das beschreibbare Verzeichnis des Spielers (bei Windows
  `%APPDATA%\Godot\app_userdata\<Projekt>`). Nie ins Projekt schreiben.
- **INI-Datei:** Einfaches Textformat `[abschnitt]` + `schlüssel=wert`.
