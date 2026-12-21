## background_view.gd
##
## Zweck: Der Hintergrund des Spiels. Er füllt IMMER das ganze Fenster
##        (auch bei 21:9 und 32:9), damit nie schwarze Balken entstehen.
##        Zeigt einen Farbverlauf (GradientTexture2D, im Code erzeugt)
##        oder – falls vorhanden – das Bild
##        res://assets/backgrounds/background.png.
## Zusammenspiel: Der SceneRouter (autoload/scene_router.gd) erzeugt eine
##        Instanz dieses Skripts auf einer eigenen CanvasLayer mit kleiner
##        Ebenen-Nummer (-1), sodass der Hintergrund hinter allen Szenen
##        liegt. Das Control deckt sich immer über das ganze Fenster
##        (Anker-Vollbild), das Bild wird im Modus "Cover" skaliert:
##        das kürzere Füllt die Seite, das längere wird abgeschnitten.
## Wo ändere ich was?:
##   - Farben des Verlaufs: die Methode _verlauf_erzeugen() unten.
##   - Ein eigenes Hintergrund-Bild verwenden: Datei als
##     res://assets/backgrounds/background.png ablegen. Nichts zu ändern.
## Lernhinweise:
##   - "Cover" heißt: Das Bild wird so groß skaliert, dass es die Fläche
##     komplett ausfüllt;überstehende Ränder werden abgeschnitten
##     (Godot: TextureRect.STRETCH_KEEP_ASPECT_COVERED).
##   - ResourceLoader.exists() prüft, ob eine Datei am angegebenen Pfad
##     tatsächlich existiert, ohne sie zu laden.
class_name BackgroundView
extends Control

## Der optionale Pfad zum eigenen Hintergrund-Bild. Existiert die Datei
## nicht (Normalfall im aktuellen Projekt), wird der Farbverlauf genutzt.
const HINTERGRUND_BILD_PFAD: String = "res://assets/backgrounds/background.png"


## Wird beim Start aufgerufen: füllt das ganze Fenster und legt das Bild
## (Verlauf oder PNG-Datei) als Kindknoten an.
func _ready() -> void:
	# Schritt 1: immer über das ganze Fenster gehen (Vollbild-Anker).
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Schritt 2: Das TextureRect anlegen, das das Bild zeigt.
	# Die Textur kommt aus _hintergrund_textur_erzeugen().
	var bild := TextureRect.new()
	bild.name = "HintergrundBild"
	# Auch das Bild selbst soll das ganze Control ausfüllen.
	bild.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bild.texture = _hintergrund_textur_erzeugen()
	# "Cover": kürzere Seite füllt, längere Seite wird abgeschnitten.
	# So füllt das Bild immer die ganze Fensterfläche, ohne Verzerrung.
	bild.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	# Das Bild darf keine Maus-Klicks abfangen (es ist nur Deko).
	bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bild)


## Erzeugt die Hintergrund-Textur: das PNG-Bild, falls die Datei existiert,
## sonst den Farbverlauf.
## [return] Die Textur für das TextureRect (nie null).
func _hintergrund_textur_erzeugen() -> Texture2D:
	# Falls ein eigenes Bild hinterlegt wurde, dieses nehmen.
	if ResourceLoader.exists(HINTERGRUND_BILD_PFAD):
		return load(HINTERGRUND_BILD_PFAD)
	# Sonst: den Farbverlauf im Code erzeugen.
	return _verlauf_erzeugen()


## Erzeugt einen einfachen, vertikalen Farbverlauf (dunkel unten, etwas
## heller oben) als Textur. Bewusst dezent: Der Hintergrund darf nicht
## mit dem Spielinhalt konkurrieren.
## [return] Eine GradientTexture2D mit vertikalem Verlauf.
func _verlauf_erzeugen() -> GradientTexture2D:
	# Der Farbverlauf selbst: zwei Farben von oben nach unten.
	var verlauf := Gradient.new()
	verlauf.offsets = PackedFloat32Array([0.0, 1.0])
	verlauf.colors = PackedColorArray([Color(0.16, 0.24, 0.32), Color(0.05, 0.08, 0.12)])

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