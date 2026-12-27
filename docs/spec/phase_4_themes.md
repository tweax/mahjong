# Phase 4 – Theme-System
Gilt für alle Aufgaben: AK-STD. Regeln zu Pfaden und Groß-/Kleinschreibung siehe `01` und `04`.

### T29 – Generator für das Standard-Theme
- **Ziel:** 42 Platzhalter-PNGs im Ordner `Themes/Standard/`.
- **Abhängigkeiten:** T09
- **Dateien:** `tools/bitmap_font.gd`, `tools/generate_standard_theme.gd`, `Themes/Standard/*.png`, `Themes/Standard/theme.json`
- **Schnittstelle:** `BitmapFont5x7` (Konstante mit Pixelmustern für Ziffern 0-9 und Buchstaben C, B, O, E, S, W, N, R, G, D, F). Generator (`extends SceneTree`) zeichnet mit `Image` (256x352, RGBA8, abgerundete Ecken, elfenbeinfarbener Stein mit Rand): Zeichen = rote Ziffer + "C", Bambus = grüne Ziffer + "B", Kreise = blaue Ziffer + "O", Winde = Buchstabe E/S/W/N, Drachen rot/grün = gefüllte Raute, weiß = leerer Rahmen, Blumen = rosa Kreis + Ziffer, Jahreszeiten = orange Dreieck + Ziffer. Speichert `<kind_id>.png`. Keine Schriftzeichen außer Ziffern und lateinischen Buchstaben.
- **Schritte:** 1. Bitmap-Font. 2. Zeichenfunktionen. 3. Generator ausführen. 4. `theme.json` mit `display_name`.
- **Akzeptanzkriterien:** 42 Dateien, jede 256x352, Ecken transparent, alle Steine unterscheidbar. AK-STD.
- **Teststrategie:** Manuell (Bilder ansehen), automatisch: Anzahl und Größe.
- **Status:** `[x]`

### T30 – ThemeScanner
- **Ziel:** Theme-Ordner finden und prüfen.
- **Abhängigkeiten:** T29
- **Dateien:** `scripts/themes/theme_info.gd`, `scripts/themes/theme_scanner.gd`, `tests/test_theme_scanner.gd`
- **Schnittstelle:** `ThemeInfo`: `id: String` (Ordnername), `display_name: String`, `path: String`, `is_valid: bool`, `problems: Array[String]`. `ThemeScanner`: `static func get_themes_root() -> String` (Exe-Ordner/Themes wenn vorhanden, sonst globalisierter `res://Themes`), `static func scan(root: String) -> Array[ThemeInfo]` (alphabetisch), `static func check_theme(path: String) -> Array[String]` (Probleme, Vergleich gegen `DirAccess.get_files()`).
- **Schritte:** 1. Tests mit temporären Ordnern unter `user://test_themes/`. 2. Umsetzung.
- **Akzeptanzkriterien:** Vollständiges Theme gültig. Fehlende Datei: ungültig mit Dateiname im Problem. Datei `Circle_1.png` (falsche Schreibweise) wird als Problem erkannt, auch unter Windows. Leere und fremde Dateien stören nicht. AK-STD.
- **Teststrategie:** Automatisch.
- **Status:** `[x]` – erledigt. Notiz: `ThemeScanner` in `scripts/themes/theme_scanner.gd` umgesetzt (`get_themes_root()`, `scan()`, `check_theme()`); die Prüfung vergleicht die ECHTE Dateiliste (`DirAccess.get_files()`) gegen die 42 erwarteten Namen aus `TileKinds.all_kinds()`, damit falsch geschriebene Dateien (z. B. `Circle_1.png`) auch unter Windows erkannt werden. Tests in `tests/test_theme_scanner.gd` nutzen eigene Ordner unter `user://test_themes/`. Kompletter Testlauf und Secret-Scan BESTANDEN. Handbuch: neuer Abschnitt in `docs/handbuch/04_phase_4_themes.md`; Glossar- und Änderungsleitfaden-Einträge ergänzt. Nachtrag: Der Editor legt neben den Theme-PNGs `.import`-Dateien an; wenn diese existieren, leitet `Image.load_from_file()` den Weg über den ResourceLoader ein und endet headless mit Warnung und Crash. `tests/test_standard_theme.gd` dekodiert die PNGs deshalb über `FileAccess.get_file_as_bytes()` + `Image.load_png_from_buffer()` – diese Lademethode gilt auch für T31 (ThemeLoader). Die `.import`-Dateien sind im Repo eingecheckt.

### T31 – ThemeLoader (Bilder zur Laufzeit)
- **Ziel:** Texturen aus einem Theme-Ordner laden.
- **Abhängigkeiten:** T30
- **Dateien:** `scripts/themes/theme_loader.gd`, `tests/test_theme_loader.gd`
- **Schnittstelle:** `static func load_textures(info: ThemeInfo) -> Dictionary` (Schlüssel `StringName` Steinart, Wert `Texture2D`; leer bei Fehler). Je Bild: `Image.load_from_file`, in RGBA8 wandeln, `generate_mipmaps()`, `ImageTexture.create_from_image`. Warnung bei abweichendem Seitenverhältnis.
- **Schritte:** 1. Test mit Standard-Theme. 2. Umsetzung.
- **Akzeptanzkriterien:** 42 Texturen für "Standard". Defektes Bild führt zu leerem Ergebnis plus Warnung, kein Absturz. AK-STD.
- **Teststrategie:** Automatisch.
- **Status:** `[x]` – erledigt. Notiz: `ThemeLoader` in `scripts/themes/theme_loader.gd` umgesetzt (`load_textures(info)`: Dictionary `StringName` → `Texture2D`, leer bei Fehler). Bilder werden wie in T30 festgelegt über `FileAccess.get_file_as_bytes()` + `Image.load_png_from_buffer()` dekodiert (RGBA8, `generate_mipmaps()`, `ImageTexture.create_from_image`), weil `Image.load_from_file()` mit den `.import`-Dateien headless crasht. Warnung bei >5 % abweichendem Seitenverhältnis (Laden läuft trotzdem). Tests in `tests/test_theme_loader.gd`: Standard-Theme vollständig, defektes/fehlendes Bild => leer + Warnung ohne Absturz, falsches Seitenverhältnis => nur Warnung. Kompletter Testlauf und Secret-Scan BESTANDEN. Handbuch: Abschnitt T31 in `docs/handbuch/04_phase_4_themes.md`; Glossar- und Änderungsleitfaden-Einträge ergänzt.

### T32 – ThemeManager (Autoload)
- **Ziel:** Themes beim Start einbinden und umschalten.
- **Abhängigkeiten:** T31, T25
- **Dateien:** `autoload/theme_manager.gd`, `scripts/view/board_view.gd` (ändern), `scripts/view/tile_view.gd` (ändern)
- **Schnittstelle:** `signal theme_changed(theme_id: String)`, `func refresh_themes() -> void`, `func get_theme_infos() -> Array[ThemeInfo]`, `func set_current_theme(id: String) -> void` (ungültig: Warnung und "Standard"), `func get_current_id() -> String`, `func get_texture(kind: StringName) -> Texture2D`. `BoardView` hört auf `theme_changed`.
- **Schritte:** 1. Autoload beim Start scannen. 2. BoardView anbinden.
- **Akzeptanzkriterien:** Das Spiel zeigt die Standard-Grafiken. Debug-Taste T wechselt durch alle gültigen Themes zur Laufzeit. AK-STD.
- **Teststrategie:** Manuell.
- **Status:** `[x]` – erledigt. Notiz: `ThemeManager` als Autoload in `autoload/theme_manager.gd` umgesetzt (`refresh_themes()`, `set_current_theme(id)` mit Warnung + Fallback auf "Standard" bei ungültiger id, `get_texture(kind)`, `get_current_id()`, `get_theme_infos()`, Signal `theme_changed(theme_id)`); in `project.godot` registriert. `BoardView` lauscht in `_ready()` auf `theme_changed` und setzt alle TileViews per `set_texture()` neu; beim Aufbau holt er die Texturen direkt vom Manager. Der Zugriff läuft über `/root/ThemeManager`, weil der Test-Runner Dateien per `-s` außerhalb eines normalen Spielstarts kompiliert (Autoload-Bezeichner dann nicht verfügbar). Debug-Taste T (`DEBUG_THEME_KEY`, physischer Tastencode via `_unhandled_input`) wechselt alphabetisch durch alle gültigen Themes. Manuelle Prüfung: kompletter Testlauf und Secret-Scan BESTANDEN; `main_menu.tscn` headless gestartet ohne ERROR/WARNING, ThemeManager lädt "Standard".

### T33 – Test-Theme "Herbst" und Groß-/Kleinschreibung
- **Ziel:** Zweites Theme zur Prüfung der automatischen Einbindung.
- **Abhängigkeiten:** T32
- **Dateien:** `tools/generate_test_theme.gd`, `Themes/Herbst/*.png`
- **Schnittstelle:** Generator kopiert Standard und verschiebt Farben ins Orange/Braune (Farbton per Pixelmanipulation).
- **Schritte:** 1. Generator. 2. Ausführen. 3. Manuell eine Datei falsch benennen (`Circle_1.png`).
- **Akzeptanzkriterien:** "Herbst" taucht ohne Codeänderung auf und ist spielbar. Mit falsch benannter Datei: Warnung im Log, Theme ungültig, Fallback auf "Standard". Danach Datei zurückbenennen. AK-STD.
- **Teststrategie:** Manuell unter Windows und Linux.
- **Status:** `[x]` – erledigt. Generator `tools/generate_test_theme.gd` kopiert jeden Stein aus `Themes/Standard` (Bytes via `FileAccess` + `load_png_from_buffer`, wie in T30/T31 festgelegt), verschiebt die Farben pro Pixel per HSV-Drehung Richtung Orange/Braune und schreibt `theme.json` mit `display_name` „Herbst". „Herbst" taucht ohne Codeänderung in `ThemeScanner.scan()` auf, `ThemeManager.set_current_theme("Herbst")` lädt es, Debug-Taste T wechselt alphabetisch durch beide Themes. Negativtest: `circle_1.png` → `Circle_1.png` umbenannt – Scanner meldet „Falsch benannte Datei: Circle_1.png (erwartet: circle_1.png)", Theme ungültig, ThemeManager fällt mit Warnung auf „Standard" zurück; Datei danach zurückbenannt. Kompletter Testlauf und Secret-Scan BESTANDEN.
