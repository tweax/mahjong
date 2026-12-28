## background_view.gd
##
## Zweck: Der Hintergrund des Spiels. Er füllt IMMER das ganze Fenster
##        (auch bei 21:9 und 32:9), damit nie schwarze Balken entstehen.
##        Seit K32 folgt er dem aktiven Theme: dessen Bild, sonst die
##        Farbe(n) aus theme.json, sonst – als letzte Rückfallebene vor
##        dem Standardverlauf – die Datei
##        res://assets/backgrounds/background.png.
## Zusammenspiel: Der SceneRouter (autoload/scene_router.gd) erzeugt eine
##        Instanz dieses Skripts auf einer eigenen CanvasLayer mit kleiner
##        Ebenen-Nummer (-1), sodass der Hintergrund hinter allen Szenen
##        liegt und Szenenwechsel (Menü <-> Spiel) übersteht. Das Control
##        deckt sich immer über das ganze Fenster (Anker-Vollbild); Bild
##        oder Verlauf werden im Modus "Cover" skaliert: das kürzere füllt
##        die Seite, das längere wird abgeschnitten. Die Hintergrund-Daten
##        liefert der ThemeManager (autoload/theme_manager.gd); beim
##        Theme-Wechsel meldet das Signal theme_changed der View Bescheid.
## Wo ändere ich was?:
##   - Hintergrund eines Themes ändern: Datei background.png im Theme-Ordner
##     oder "background_color"/"background_color_bottom" in der theme.json.
##     Hier ist nichts zu ändern.
##   - Standardverlauf (wenn ein Theme keine Hintergrund-Angaben hat):
##     die Methode _standard_verlauf_erzeugen() unten.
## Lernhinweise:
##   - "Cover" heißt: Das Bild wird so groß skaliert, dass es die Fläche
##     komplett ausfüllt;überstehende Ränder werden abgeschnitten
##     (Godot: TextureRect.STRETCH_KEEP_ASPECT_COVERED).
##   - ResourceLoader.exists() prüft, ob eine Datei am angegebenen Pfad
##     tatsächlich existiert, ohne sie zu laden.
class_name BackgroundView
extends Control

## Der bisherige optionale Pfad zum eigenen Hintergrund-Bild (vor K32).
## Comes nur noch zum Zug, wenn das aktive Theme weder Bild noch Farben
## liefert (letzte Rückfallebene vor dem Standardverlauf).
const HINTERGRUND_BILD_PFAD: String = "res://assets/backgrounds/background.png"

## Das Kind-Node (TextureRect), das die aktuelle Hintergrund-Textur zeigt.
var _bild: TextureRect


## Wird beim Start aufgerufen: füllt das ganze Fenster, legt das Bild-Kind
## an, verbindet sich mit dem Theme und wendet den aktuellen Stand an.
func _ready() -> void:
	# Schritt 1: immer über das ganze Fenster gehen (Vollbild-Anker).
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Schritt 2: Das TextureRect anlegen, das das Bild zeigt.
	_bild = TextureRect.new()
	_bild.name = "HintergrundBild"
	# Auch das Bild selbst soll das ganze Control ausfüllen.
	_bild.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# "Cover": kürzere Seite füllt, längere Seite wird abgeschnitten.
	# So füllt das Bild immer die ganze Fensterfläche, ohne Verzerrung.
	_bild.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	# Das Bild darf keine Maus-Klicks abfangen (es ist nur Deko).
	_bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bild)

	# Schritt 3: Mit dem Theme verbinden und den aktuellen Stand anzeigen
	# (K32). Hinweis: Der SceneRouter wird VOR dem ThemeManager geladen,
	# deshalb gibt es hier meistens noch kein Theme; bis das erste
	# theme_changed kommt, zeigt _hintergrund_aktualisieren() dann den
	# Standardverlauf.
	ThemeManager.theme_changed.connect(_theme_gewaechselt)
	_hintergrund_aktualisieren()


## Handler für ThemeManager.theme_changed (K32): malt den Hintergrund mit
## den Daten des neuen Themes. Der Parameter (Theme-ID) wird nicht gebraucht.
func _theme_gewaechselt(_theme_id: String) -> void:
	_hintergrund_aktualisieren()


## Liest den aktuellen Hintergrund-Stand vom ThemeManager und zeigt ihn.
## Auswahl-Reihenfolge (K31/K32): 1. Bild des Themes, 2. Farbe(n) aus der
## theme.json, 3. der bisherige Pfad res://assets/backgrounds/background.png,
## 4. der Standardverlauf.
func _hintergrund_aktualisieren() -> void:
	_bild.texture = _hintergrund_textur_waehlen()


## Wählt die Hintergrund-Textur gemäß der Reihenfolge in
## _hintergrund_aktualisieren().
## [return] Die Textur für das TextureRect (nie null).
func _hintergrund_textur_waehlen() -> Texture2D:
	# 1. Hintergrund-Bild des aktiven Themes (ThemeLoader.load_background, K31).
	var theme_textur := ThemeManager.get_background_texture()
	if theme_textur != null:
		return theme_textur

	# 2. Farbe(n) aus der theme.json: eine Farbe = einfarbige Fläche,
	#    zwei Farben = senkrechter Verlauf von oben nach unten.
	var farben: Array[Color] = ThemeManager.get_background_colors()
	if farben.size() == 1:
		return _einfarbig_textur_erzeugen(farben[0])
	if farben.size() >= 2:
		return _verlauf_erzeugen(farben[0], farben[1])

	# 3. Letzte Rückfallebene vor K32: das bisherige eigene Bild, falls
	#    irgendwo hinterlegt (Normalfall im aktuellen Projekt: fehlt es).
	if ResourceLoader.exists(HINTERGRUND_BILD_PFAD):
		return load(HINTERGRUND_BILD_PFAD)

	# 4. Standardverlauf (wenn das Theme überhaupt keine Angaben hat).
	return _standard_verlauf_erzeugen()


## Erzeugt aus einer einzelnen Farbe eine einfarbige Textur (kleines Bild;
## für eine Fläche ist der Cover-Modus egal, sie füllt immer alles).
## [param farbe] Die Fuellfarbe.
## [return] Eine 2x2-ImageTexture in der gegebenen Farbe.
func _einfarbig_textur_erzeugen(farbe: Color) -> Texture2D:
	var bild := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	bild.fill(farbe)
	return ImageTexture.create_from_image(bild)


## Erzeugt aus zwei Farben eine senkrechte Verlaufs-Textur (oben nach
## unten). Bewusst dezent: Der Hintergrund darf nicht mit dem Spielinhalt
## konkurrieren.
## [param color_top] Farbe der oberen Kante.
## [param color_bottom] Farbe der unteren Kante.
## [return] Eine GradientTexture2D mit senkrechtem Verlauf.
func _verlauf_erzeugen(color_top: Color, color_bottom: Color) -> GradientTexture2D:
	# Der Farbverlauf selbst: zwei Farben von oben nach unten.
	var verlauf := Gradient.new()
	verlauf.offsets = PackedFloat32Array([0.0, 1.0])
	verlauf.colors = PackedColorArray([color_top, color_bottom])

	# Die Textur, die den Verlauf in Pixel umrechnet.
	var textur := GradientTexture2D.new()
	textur.gradient = verlauf
	# Lineare Füllung von oben (0.5, 0.0) nach unten (0.5, 1.0).
	textur.fill = GradientTexture2D.FILL_LINEAR
	textur.fill_from = Vector2(0.5, 0.0)
	textur.fill_to = Vector2(0.5, 1.0)
	# Kleine Abmessung genügt: Der Verlauf wird beim Anzeigen weich
	# skaliert, muss also nicht in voller Fenstergröße erzeugt werden.
	textur.width = 8
	textur.height = 256
	return textur


## Erzeugt den Standardverlauf (dunkel unten, etwas heller oben): kommt nur
## zum Zug, wenn das aktive Theme weder Bild noch Farben mitbringt.
## [return] Eine GradientTexture2D mit vertikalem Verlauf.
func _standard_verlauf_erzeugen() -> GradientTexture2D:
	return _verlauf_erzeugen(Color(0.16, 0.24, 0.32), Color(0.05, 0.08, 0.12))