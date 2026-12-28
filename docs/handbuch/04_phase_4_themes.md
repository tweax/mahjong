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

## T32 – ThemeManager: Autoload mit aktivem Theme

### Was wurde gebaut

- `autoload/theme_manager.gd`: Der Autoload `ThemeManager`. Er verwaltet,
  welches Theme gerade aktiv ist, liefert die Texturen der Steinarten und
  informiert alle Interessierten über einen Wechsel.
- `project.godot`: Der Autoload wurde in den Abschnitt `[autoload]`
  eingetragen (`ThemeManager="*res://autoload/theme_manager.gd"`).
- `scripts/view/board_view.gd`: Jeder erzeugte Stein bekommt jetzt die
  Textur aus dem aktiven Theme (`TileView.set_texture()`). Beim Signal
  `theme_changed` werden alle sichtbaren Steine umgefärbt. Seit K33 wird
  die Textur bedingungslos gesetzt: Liefert ein Theme für eine Steinart
  kein Bild, blendet die Platzhalterfarbe wieder durch.

### So funktioniert es (Schritt für Schritt)

1. **Start (`_ready()`):** Der ThemeManager ruft `refresh_themes()` auf:
   `ThemeScanner.scan()` durchsucht den Theme-Ordner, und
   `set_current_theme("Standard")` lädt das Standard-Theme. Klappt auch das
   nicht, bleibt das aktive Dictionary leer – die Steine behalten dann ihre
   Platzhalterfarbe.
2. **Wechsel (`set_current_theme(id)`):** erst wird das Theme per id in der
   gefundenen Liste gesucht. Ist die id unbekannt oder das Theme ungültig
   (Fehler in `info.problems`), gibt es eine Warnung und stattdessen wird
   „Standard" geladen (Vorgabe aus T32). Dann lädt `ThemeLoader.load_textures()`
   die 42 Texturen. Klappt das Laden nicht (leeres Dictionary), bleibt der
   bisherige Zustand stehen, damit das Spiel nicht ohne Grafiken dasteht.
3. **Signal:** Nach einem erfolgreichen Wechsel wird
   `theme_changed(theme_id)` gesendet. Der BoardView lauscht in `_ready()`
   darauf und setzt alle TileViews per `set_texture()` neu.
4. **Debug-Taste T (Akzeptanzkriterium):** `_unhandled_input()` wartet auf
   die Taste T (`DEBUG_THEME_KEY`, physischer Tastencode) und wechselt mit
   `_wechse_zum_naechsten_theme()` alphabetisch durch alle gültigen Themes –
   am Ende von vorn von neu.
5. **Zugriff auf den State:** `get_texture(kind)` liefert die Textur einer
   Steinart oder null, `get_current_id()` die id des aktiven Themes und
   `get_theme_infos()` eine KOPIE der Liste aller gefundenen Themes.

### Wo ändere ich was?

- **Wechselregeln ändern** (z. B. anderes Theme bevorzugen): zuerst eine
  Test-Funktion überlegen, dann `_ready()` bzw. `set_current_theme()` in
  `autoload/theme_manager.gd` anpassen.
- **Reaktion auf den Wechsel** (z. B. auch Hintergrund umfärben): das
  Signal `theme_changed` in der betroffenen View verbinden – wie es
  `scripts/view/board_view.gd` in `_ready()` macht.

### Typische Fehler und wie man sie findet

- **„Theme ... nicht gefunden oder ungueltig" im Log:** Der Ordnername in
  `activate_theme()` stimmt nicht mit dem Ordnernamen unter `Themes/`
  überein. Die Liste zeigt `ThemeScanner.scan()`.
- **Steine bleiben farbig:** Entweder ist kein Theme aktiv
  (`get_current_id()` dann leer) oder die Textur für die Steinart fehlt im
  aktiven Dictionary (`get_texture(kind)` dann null).
- **Autoload nicht gefunden:** In `project.godot` muss der Eintrag unter
  `[autoload]` stehen: `ThemeManager="*res://autoload/theme_manager.gd"`.

### Begriffe

- **Autoload:** Ein Node, dem Godot beim Spielstart automatisch und genau
  einmal einfügt – hier an den Wurzelknoten (`/root/ThemeManager`). Im
  gesamten Projekt über den Namen `ThemeManager` erreichbar.
- **ThemeManager:** Der Autoload aus T32. Er kennt alle Themes
  (`ThemeScanner.scan()`), lädt die Texturen (`ThemeLoader.load_textures()`)
  und verwaltet das aktive Theme samt Signal `theme_changed`.

## K31 – Theme-Hintergrund: Daten und Loader (Teil 1 von 2)

### Was wurde gebaut

- `scripts/themes/theme_info.gd`: `ThemeInfo` hat jetzt die Felder
  `background_color`, `background_color_bottom` (beide `Color`) und die
  Flags `has_background_color` / `has_background_image`.
- `scripts/themes/theme_scanner.gd`: Liest die optionalen Felder
  `"background_color"` und `"background_color_bottom"` aus `theme.json`
  (Hex-Text wie `"#2d4a2b"`) und setzt `has_background_image`, wenn der
  Ordner eine kleingeschriebene `background.png` enthält. Ungültige
  Hex-Werte: Warnung, das Theme bleibt gültig.
- `scripts/themes/theme_loader.gd`: Neu `load_background(info)` (liefert
  die Textur von `background.png` oder `null` plus Warnung – nie ein
  Absturz) und `create_gradient_texture(color_top, color_bottom)`
  (senkrechter Verlauf aus zwei Farben).
- `tests/test_theme_scanner.gd` / `tests/test_theme_loader.gd`: Tests für
  Farbfelder, ungültige Hex-Werte, optionales `background.png` und die
  Fehlerfälle des Ladens.

### Wichtig zu wissen

- Alles ist **optional**: Ein Theme ohne `background.png` und ohne die
  Farbfelder bleibt gültig; `background.png` wird vom Scanner nicht als
  fremde Datei beanstandet.
- Spätere Auswahl-Reihenfolge (Teil 2, Anzeige): Bild, sonst Farbe oder
  Verlauf aus zwei Farben, sonst Standardverlauf.
- Bildempfehlung: **3840x1620 px**, Motiv in die Bildmitte (das HUD liegt
  links bzw. oben), Dateiname komplett kleingeschrieben.
- `load_background()` dekodiert wie `load_textures()` über Bytes +
  `load_png_from_buffer()` (nicht `Image.load_from_file()`, siehe T30).

## K32 – Theme-Hintergrund: Anzeige und Beispiel-Themes (Teil 2 von 2)

### Was wurde gebaut

- `autoload/theme_manager.gd`: Neu `get_background_texture() -> Texture2D`
  (kann `null` sein) und `get_background_colors() -> Array[Color]` (leer,
  eine oder zwei Farben). Bei jedem echten Wechsel in
  `set_current_theme()` werden die Hintergrund-Daten neu bestimmt: das Bild
  nur, wenn das Theme eines hat (`has_background_image`), damit der Loader
  nicht über fehlende Dateien warnt; sonst die `ThemeInfo`-Farben. Danach
  kommt wie bisher `theme_changed`. Beim Fallback auf „Standard“ gilt der
  Hintergrund von „Standard“.
- `scripts/ui/background_view.gd`: Hört auf `theme_changed` und wendet beim
  Start den aktuellen Stand an. Auswahl-Reihenfolge: Theme-Textur, sonst
  Farben (eine Farbe = Fläche, zwei Farben = senkrechter Verlauf per
  `GradientTexture2D`), sonst der bisherige Pfad
  `res://assets/backgrounds/background.png`, sonst der Standardverlauf.
  Das Bild füllt das ganze Fenster im Modus Cover. Da die `BackgroundView`
  auf einer eigenen CanvasLayer im `SceneRouter` liegt, ändert sich der
  Hintergrund in Menüs und im Spiel und übersteht Szenenwechsel.
- `tools/generate_standard_theme.gd`: Schreibt
  `"background_color": "#1f4d2e"` und `"background_color_bottom": "#0f2a19"`
  (Spieltisch-Grün) in `Themes/Standard/theme.json`.
- `tools/generate_test_theme.gd`: Erzeugt für „Herbst“
  `Themes/Herbst/background.png` (3840x1620, senkrechter Verlauf von
  Dunkelbraun nach Orangebraun mit leichter Abdunklung zu den Rändern) und
  schreibt `"background_color": "#3b2412"` in `theme.json` als Rückfall.

### Hintergrund eines Themes ändern

- **Bild:** Datei `background.png` (komplett kleingeschrieben) in den
  Theme-Ordner legen; empfohlen 3840x1620 px, Motiv in die Bildmitte.
- **Farben:** `"background_color"` (und optional
  `"background_color_bottom"`) in der `theme.json` als Hex-Text setzen, z. B.
  `"#3b2412"`. Eine Farbe ergibt eine Fläche, zwei Farben einen senkrechten
  Verlauf.
- Das Bild geht vor den Farben; ein Theme ohne beides fällt auf den alten
  Pfad bzw. den Standardverlauf zurück.

### Wichtig zu wissen

- Die Generatoren schreiben die Stein-PNGs deterministisch mit identischem
  Inhalt – bestehende Steingrafiken verändern sich nicht (über git
  bestätigt).