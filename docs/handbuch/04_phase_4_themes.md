# Handbuch – Phase 4: Themes

Diese Seite beschreibt, wie das Spiel mit Themes umgeht: Welche Ordner
ein Theme sind, wie sie gefunden und geprüft werden und wie spätere
Aufgaben (ThemeLoader T31, ThemeManager T32) darauf aufbauen.

## T30 – ThemeScanner: Theme-Ordner finden und prüfen

### Was wurde gebaut

- `scripts/themes/theme_info.gd`: Die Klasse `ThemeInfo` – ein Datenobjekt
  mit fünf Feldern (`id`, `path`, `display_name`, `problems`, `is_valid`).
  Sie speichert nur Werte und kann nichts tun.
- `scripts/themes/theme_scanner.gd`: Die Klasse `ThemeScanner`. Sie hat
  drei Funktionen: `get_themes_root()` (wo liegen die Themes?),
  `scan(root_pfad)` (alle Theme-Ordner durchsuchen) und `check_theme()`
  (einen Ordner auf Vollständigkeit prüfen).
- `tests/test_theme_scanner.gd`: Automatische Tests. Sie legen eigene,
  temporäre Theme-Ordner unter `user://test_themes/` an, damit das echte
  `Themes/Standard` nie angetastet wird.

### So funktioniert es (Schritt für Schritt)

1. **Theme-Wurzel wählen (`get_themes_root()`):** Liegt neben der
   Spiel-Executable ein Ordner `Themes`, gewinnt dieser Pfad – so kann
   man in der exportierten Version Grafiken austauschen, ohne das Spiel
   neu zu bauen. Sonst wird der Ersatzpfad `res://Themes/` (der
   Theme-Ordner im Projekt) benutzt.
2. **Scannen (`scan(root_pfad)`):** Der Scanner öffnet den Wurzel-Ordner
   und sammelt alle Unterordner (Dateien auf der Wurzel-Ebene sind keine
   Themes). Zu jedem Ordnernamen baut er eine `ThemeInfo`: `id` ist der
   Ordnername, `path` zeigt auf den Ordner, `display_name` kommt aus der
   `theme.json` des Themes (fehlt die Datei oder ist der Name leer, gilt
   der Ordnername). Am Ende wird alphabetisch sortiert
   (`naturalnocasecmp_to`), damit das Optionsmenü immer dieselbe
   Reihenfolge zeigt.
3. **Prüfen (`check_theme(theme_pfad)`):** Ein Theme ist nur gültig, wenn
   alle 42 Stein-PNGs exakt mit den Namen aus `TileKinds.all_kinds()`
   (`scripts/logic/tile_kinds.gd`) übereinstimmen, also klein geschrieben.
   Wichtig unter Windows: `file_exists()` ist dort nicht
   Groß-/Kleinschreibung-sensitiv. Darum vergleicht der Scanner die ECHTE
   Dateiliste (`DirAccess.get_files()`) mit den erwarteten Namen. Fehlt
   eine Datei, heißt das Problem „Fehlende Datei: circle_1.png"; ist sie
   nur falsch geschrieben („Circle_1.png"), nennt das Problem beide Namen.
4. **Was stört nicht:** Unerwartete Dateien (z. B. Vorschaubilder),
   leere Dateien und Unterordner machen ein volles Theme nicht ungültig –
   der Scanner prüft Namen, keine Bilddaten.

### Wo ändere ich was?

- **Neue Prüfregel** (z. B. Mindest-Bildgröße): zuerst eine `test_`-Funktion
  in `tests/test_theme_scanner.gd` schreiben, dann als `_pruefe_`-Funktion
  in `scripts/themes/theme_scanner.gd` ergänzen und in `check_theme()`
  aufrufen.
- **Welche Steinarten es gibt:** nie hier, sondern in
  `scripts/logic/tile_kinds.gd` – Scanner und Test leiten die erwarteten
  Namen automatisch daraus ab.
- **Weitere Theme-Wurzel** (z. B. `user://themes/`): `scan()` einfach mit
  diesem Pfad aufrufen; am Skript ändert sich nichts.

### Typische Fehler und wie man sie findet

- **„Fehlende Datei: ..." im Problemtext:** Das Bild fehlt im Theme-Ordner.
  Mit dem Generator neu erzeugen:
  `& $env:GODOT_BIN --headless --path . -s res://tools/generate_standard_theme.gd`
- **Ein Theme taucht nicht auf:** Der Ordner liegt nicht direkt unter der
  Theme-Wurzel, oder `get_themes_root()` zeigt auf einen anderen Ort
  (Ordner neben der Executable hat Vorrang).
- **Groß-/Kleinschreibung:** Unter Windows findet `file_exists()` fast
  alles; Tests laufen auf Linux strenger. Der Scanner umgeht das durch
  Vergleich der echten Dateiliste – wer das ändert, sollte
  `test_falsch_geschriebene_datei_wird_erkannt` beachten.
- **Warnung und Crash beim Laden von Theme-PNGs:** `Image.load_from_file()`
  leitet den Weg über den ResourceLoader ein, sobald der Editor `.import`-Dateien
  neben den PNGs angelegt hat; im headless-Betrieb endet das mit einer Warnung
  („Loaded resource as image file ...\") und einem Crash. Bilder deshalb immer
  über `FileAccess.get_file_as_bytes()` + `Image.load_png_from_buffer()` laden –
  so wie es `tests/test_standard_theme.gd` macht. Gilt auch für T31 (ThemeLoader).

### Begriffe

- **ThemeInfo:** Datenobjekt (nur Felder) mit dem Ergebnis zu einem
  Theme: `id` (Ordnername), `path`, `display_name`, `problems` (Liste
  der gefundenen Probleme), `is_valid` (keine Probleme = gültig).
- **ThemeScanner:** Statische Klasse ohne Zustand, die Theme-Ordner
  findet (`scan()`) und prüft (`check_theme()`). Ohne Nodes, ohne
  Autoloads – nur `TileKinds` für die 42 erwarteten Dateinamen.

## T31 – ThemeLoader: Bilder zur Laufzeit laden

### Was wurde gebaut

- `scripts/themes/theme_loader.gd`: Die Klasse `ThemeLoader` mit einer
  öffentlichen Funktion: `load_textures(info)` liest alle 42 Stein-Bilder
  aus einem Theme-Ordner und liefert sie als Dictionary zurück
  (`StringName` der Steinart → `Texture2D`).
- `tests/test_theme_loader.gd`: Automatische Tests. Sie laden das echte
  Standard-Theme und legen für die Fehlerfälle eigene, temporäre Ordner
  unter `user://test_themes/` an.

### So funktioniert es (Schritt für Schritt)

1. **Rezept:** `load_textures(info)` geht die 42 Steinarten aus
   `TileKinds.all_kinds()` der Reihe nach ab und dekodiert pro Art das
   Bild `<art>.png` aus `info.path`.
2. **Dekodieren (`_lade_bild()`):** Gelesen wird über
   `FileAccess.get_file_as_bytes()` + `Image.load_png_from_buffer()` –
   NICHT über `Image.load_from_file()`, weil der sonst den Weg über den
   ResourceLoader einleitet und die `.import`-Dateien des Editors zum
   Problem werden (siehe T30-Hinweis oben). Das Bild wird auf RGBA8
   gebracht (`convert`), Mipmaps erzeugt (`generate_mipmaps()`) und mit
   `ImageTexture.create_from_image()` in eine Textur verwandelt.
3. **Seitenverhältnis prüfen (`_pruefe_seitenverhaeltnis()`):** Weicht das
   Bild-Seitenverhältnis mehr als 5 % vom Verhältnis von
   `GameConfig.TILE_SIZE` ab, gibt es eine Warnung mit dem Ist-Verhältnis.
   Geladen wird trotzdem – die Warnung ist Hinweis, kein Abbruch.
4. **Fehlerfall:** Klappt ein Bild nicht (Datei fehlt, defekt, leeres
   Verzeichnis), verwirft `load_textures()` das HALBE Dictionary und gibt
   ein LEERES Dictionary plus Warnung zurück. So bekommt der Aufrufer
   (später der ThemeManager T32) nie eine halbe Grafik-Ausstattung,
   sondern nur „ganzes Theme" oder „nichts".

### Wo ändere ich was?

- **Laderegel ändern** (z. B. andere Bildprüfung): zuerst eine `test_`-Funktion
  in `tests/test_theme_loader.gd` schreiben, dann `_lade_bild()` bzw.
  `load_textures()` in `scripts/themes/theme_loader.gd` anpassen.
- **Welche Steinarten es gibt:** nie hier, sondern in
  `scripts/logic/tile_kinds.gd` – der Loader leitet die 42 Namen
  automatisch daraus ab.

### Typische Fehler und wie man sie findet

- **„Theme ... unvollständig oder unlesbar" im Log:** Ein Bild fehlt oder
  ist defekt. Mit dem Generator neu erzeugen (siehe T30-Abschnitt).
- **Warnung „abweichendes Seitenverhältnis":** Das Bild hat ein anderes
  Format als `GameConfig.TILE_SIZE` (256x352) und könnte verzerrt wirken.
  Im Test `test_abweichendes_seitenverhaeltnis_...` ist das bewusst so.
- **Größen-Vergleich im Test:** `Texture2D.get_size()` liefert `Vector2`
  (Fluss), nicht `Vector2i` – Vergleiche deshalb mit `Vector2(...)`
  schreiben, sonst gibt es „Invalid operands" im Log.

### Begriffe

- **ThemeLoader:** Statische Klasse ohne Zustand, die aus den PNGs eines
  Theme-Ordners Texturen macht (`load_textures()`). Ohne Nodes, ohne
  Autoloads – nur `TileKinds` für die 42 Steinnamen und `GameConfig`
  für das Soll-Seitenverhältnis.