## tile_view.gd
##
## Zweck: Die Darstellung eines EINZELNEN Spielsteins (Szene
##        scenes/tile_view.tscn). Die View kennt vier Zustände:
##        FREE (normal), BLOCKED (abgedunkelt), SELECTED (heller Rahmen,
##        leicht größer), HINT (pulsierend).
## Zusammenspiel: BoardView (T22) legt die Views an und positioniert sie
##        mit BoardGeometry (scripts/view/board_geometry.gd). Die Zahlen-
##        werte (Steingröße etc.) stehen in scripts/config/game_config.gd.
##        Die manuelle Testszene für die Zustände ist
##        scenes/debug/tile_view_test.tscn (Tasten 1 bis 4).
## Wo ändere ich was?:
##   - Farben und Größen der Zustände: die Konstanten FARB_* und SKALA_*
##     oben in dieser Datei.
##   - Wie schnell der Hinweis pulsiert: DAUER_HINWEIS_PULS.
##   - Kräftigung der Platzhalterfarben: PLATZHALTER_SAETTIGUNG und
##     PLATZHALTER_HELLHEIT.
##   - Wann die Platzhalterfarbe sichtbar ist: nur die Funktion
##     _update_placeholder_visibility() (K33).
##   - Der Aufbau (Kinder, Rahmen-Optik): scenes/tile_view.tscn.
## Lernhinweise:
##   - Ein enum ist eine Liste benannter Zahlenwerte (hier: die vier
##     Zustände). Man schreibt VisualState.FREE statt der Zahl 0, das
##     ist lesbarer und unverwechselbarer.
##   - Ein Tween ist eine Animation: Er ändert eine Eigenschaft über die
##     Zeit. create_tween().set_loops() wiederholt die Animation endlos,
##     bis kill() sie stoppt.
##   - mouse_filter = MOUSE_FILTER_IGNORE: Diese View fängt keine
##     Mausklicks ab. Die Klick-Erkennung kommt später (T24) über das
##     Brett selbst, damit immer der oberste Stein unter dem Zeiger
##     getroffen wird.
class_name TileView
extends Control

# Die vier Zustände eines Steins in der Darstellung.
enum VisualState { FREE, BLOCKED, SELECTED, HINT }

# --- Die einstellbaren Werte der Darstellung ---

# Dunkelfarbe für BLOCKED: Der Stein wird abgedunkelt (modulate), damit
# man sieht, dass ihn der Spieler gerade nicht anklicken darf.
const FARB_BLOCKIERT: Color = Color(0.45, 0.45, 0.50)

# Neutrale Platzhalterfarbe, solange der Stein keine Art hat.
const FARB_NEUTRAL: Color = Color(0.93, 0.91, 0.86)

# Platzhalter-Farben der Steinarten (HSV-Modell): Sättigung und
# Helligkeit sind für alle Arten gleich; nur der Farbton richtet
# sich nach der Art (siehe _placeholder_color()).
# Wirkung bei Änderung: Höhere Sättigung = kräftigere Farben,
# niedrigere Helligkeit = dunklere Farben.
const PLATZHALTER_SAETTIGUNG: float = 0.45
const PLATZHALTER_HELLHEIT: float = 0.92

# SELECTED: Der Stein wird leicht größer (Skala) und bekommt den hellen
# Rahmen aus der Szene (Node "Rahmen").
const SKALA_GEWAHLT: float = 1.06

# HINT: Der Stein pulsiert zwischen dieser kleinen und dieser großen Skala.
const SKALA_HINWEIS_KLEIN: float = 1.0
const SKALA_HINWEIS_GROSS: float = 1.10

# Wie lange EIN Puls-Schritt (klein -> groß bzw. groß -> klein) dauert.
const DAUER_HINWEIS_PULS: float = 0.5

# HINT im Stil "outline" (T34): Die Farbe des statischen Rahmens um den
# Hinweis-Stein, wenn GameConfig.HINT_STYLE auf "outline" steht.
# Kräftiges Gelb-Orange, damit es sich von der blassen Auswahl-
# Markierung (SELECTED) deutlich unterscheidet.
const FARB_HINWEIS: Color = Color(1.0, 0.72, 0.1)

# Die Ecken des Platzhalter-Hintergrunds leicht abrunden.
const ECKEN_RADIUS: float = 8.0

# Der Stein, dieser View zugeordnet. Wird von setup() gesetzt und kann von
# BoardView (T22) gelesen werden, um einen View über seinen Stein zu finden.
var tile: Tile

# Der aktuell eingestellte Zustand (Start: FREE).
var _state: VisualState = VisualState.FREE

# Die laufende Puls-Animation des HINT-Zustands (null, wenn keiner läuft).
var _hint_tween: Tween = null

# Der Rahmen-Stil aus der Szene, der beim ersten Hinweis im Stil
# "outline" vertauscht wurde. Wird in _reset_to_base() zurückgelegt,
# damit SELECTED danach wieder den hellen Rahmen zeigt.
# null = nichts vertauscht.
var _rahmen_stil_original: StyleBox = null

@onready var _background: Panel = $Hintergrund
@onready var _image: TextureRect = $Bild
@onready var _frame: Panel = $Rahmen


## Wird einmal aufgerufen, wenn die Szene fertig geladen ist.
func _ready() -> void:
	# Schritt 1: Größe auf die Steingröße aus GameConfig setzen. Die Szene
	# enthält denselben Wert nur als Startwert; maßgeblich ist hier.
	# custom_minimum_size zusätzlich, damit Container (z. B. im Testbild
	#schirm) den Steinen genug Platz geben.
	custom_minimum_size = GameConfig.TILE_SIZE
	size = GameConfig.TILE_SIZE

	# Schritt 2: Den Drehpunkt (pivot_offset) in die Mitte legen. So wächst
	# der Stein bei SELECTED und HINT von der Mitte aus, nicht an der
	# oberen linken Ecke.
	pivot_offset = size / 2.0

	# Schritt 3: Den Grundzustand FREE anwenden (setzt alles zurück).
	set_visual_state(_state)


## Richtet die View auf einen Stein ein: merkt sich den Stein und setzt
## die Platzhalterfarbe als Hintergrund, solange kein Theme-Bild da ist.
## [param new_tile] Der Stein, diesen die View anzeigen soll.
func setup(new_tile: Tile) -> void:
	tile = new_tile
	_apply_placeholder_background()


## Setzt das Steinbild (z. B. aus einem Theme). Mit dem Bild schaltet die
## View auch die Platzhalterfarbe um (K33), siehe
## _update_placeholder_visibility().
## [param texture] Das Bild des Steins oder null für nur Platzhalterfarbe.
func set_texture(texture: Texture2D) -> void:
	_image.texture = texture
	_update_placeholder_visibility()


## Einzige Stelle, die über die Sichtbarkeit der Platzhalterfarbe ent-
## scheidet (K33): Sie ist nur sichtbar, solange KEIN gültiges Bild
## gesetzt ist. Mit einer Textur wird sie ausgeblendet, mit null (oder
## fehlendem Bild) wieder eingeblendet. Die Zustands-Effekte (Abdunkeln,
## Rahmen, Pulsieren) bleiben unberührt: umgeschaltet wird nur die
## Fläche "Hintergrund".
func _update_placeholder_visibility() -> void:
	if _background == null:
		return
	_background.visible = _image == null or _image.texture == null


## Schaltet den Zustand der View um: FREE, BLOCKED, SELECTED oder HINT.
## Jeder Zustand baut zuerst auf den zurückgesetzten Grundzustand auf,
## damit keine Effekte eines alten Zustands übrig bleiben.
## [param new_state] Der neue Zustand.
func set_visual_state(new_state: VisualState) -> void:
	_state = new_state
	_reset_to_base()

	match new_state:
		VisualState.FREE:
			# Nichts Besonderes: normaler Stein ohne Effekte.
			pass
		VisualState.BLOCKED:
			# Abgedunkelt: modulate färbt die ganze View inklusive Kinder.
			modulate = FARB_BLOCKIERT
		VisualState.SELECTED:
			# Heller Rahmen aus der Szene und leicht größer.
			_frame.visible = true
			_set_scale(SKALA_GEWAHLT)
		VisualState.HINT:
			# Zwei Stile, einstellbar über GameConfig.HINT_STYLE (T34):
			# "pulse" = der Stein pulsiert; "outline" = ein statischer,
			# farbiger Rahmen um den Stein.
			if GameConfig.HINT_STYLE == "outline":
				_zeige_hint_rahmen()
			else:
				_start_hint_pulse()


## Setzt alle Zustands-Effekte zurück: keine Dunkelfärbung, keine Skala,
## kein Rahmen, kein laufender Tween.
func _reset_to_base() -> void:
	_stop_hint_tween()
	modulate = Color.WHITE
	_set_scale(1.0)
	_frame.visible = false
	# War der Hinweis-Rahmen (Stil "outline") aktiv, wird der Original-
	# Stil aus der Szene zurückgelegt. Sonst behiele der nächste Zustand
	# (z. B. SELECTED) die Hinweis-Farbe.
	if _rahmen_stil_original != null:
		_frame.add_theme_stylebox_override("panel", _rahmen_stil_original)
		_rahmen_stil_original = null


## Skaliert die View gleichmäßig in alle Richtungen.
## [param value] Der Skala-Faktor (1.0 = normale Größe).
func _set_scale(value: float) -> void:
	scale = Vector2(value, value)


## Startet den pulsierenden Hinweis: Der Stein wächst weich von klein nach
## groß und wieder zurück, endlos (Tween mit set_loops()).
func _start_hint_pulse() -> void:
	# Schritt 1: Einen alten Puls-Tween niemals einfach überschreiben,
	# sondern erst stoppen. Sonst würden zwei Puls-Animationen laufen.
	_stop_hint_tween()

	# Schritt 2: Den Tween endlos schleifen lassen.
	_hint_tween = create_tween()
	_hint_tween.set_loops()

	# Schritt 3: Zwei weiche Schritte: klein -> groß und groß -> klein.
	# EASE_IN_OUT und TRANS_SINE sorgen für eine ruhige Atmung.
	# Wichtig: tween_property liefert ein PropertyTweener-Objekt, kein Tween.
	# Deshalb ist der Typ hier PropertyTweener (in Godot 4.8 erbt
	# PropertyTweener nicht mehr von Tween, sondern von Tweener).
	var grow_step: PropertyTweener = _hint_tween.tween_property(self, "scale", Vector2(SKALA_HINWEIS_GROSS, SKALA_HINWEIS_GROSS), DAUER_HINWEIS_PULS)
	grow_step.set_ease(Tween.EASE_IN_OUT)
	grow_step.set_trans(Tween.TRANS_SINE)
	var shrink_step: PropertyTweener = _hint_tween.tween_property(self, "scale", Vector2(SKALA_HINWEIS_KLEIN, SKALA_HINWEIS_KLEIN), DAUER_HINWEIS_PULS)
	shrink_step.set_ease(Tween.EASE_IN_OUT)
	shrink_step.set_trans(Tween.TRANS_SINE)


## Stoppt den laufenden Puls-Tween (falls einer läuft) und vergisst ihn.
func _stop_hint_tween() -> void:
	if _hint_tween != null:
		_hint_tween.kill()
		_hint_tween = null


## Zeigt den statischen Hinweis-Rahmen im Stil "outline" (T34): Ein
## farbiger Rahmen um den Stein, ohne Bewegung. Der Stil wird als
## eigene Instanz angelegt (wie der Platzhalter-Hintergrund), damit
## nicht alle Steine einen gemeinsamen, geteilten Stil nutzen. Der
## bisherige Stil aus der Szene wird gemerkt und in _reset_to_base()
## zurückgelegt, damit SELECTED seinen hellen Rahmen behält.
func _zeige_hint_rahmen() -> void:
	# Schritt 1: Den bisherigen Stil (aus der Szene) einmalig merken.
	if _rahmen_stil_original == null:
		_rahmen_stil_original = _frame.get_theme_stylebox("panel")

	# Schritt 2: Eigenen, farbigen Stil anlegen: transparenter Innen-
	# grund, dicker farbiger Rand, leicht abgerundete Ecken.
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = Color(0, 0, 0, 0)
	stil.border_color = FARB_HINWEIS
	stil.set_border_width_all(6)
	stil.set_corner_radius_all(8)

	# Schritt 3: Auf DIESEN Stein anwenden und den Rahmen sichtbar
	# schalten (im Grundzustand ist er ausgeblendet).
	_frame.add_theme_stylebox_override("panel", stil)
	_frame.visible = true


## Erstellt den Platzhalter-Hintergrund in der Farbe der Steinart.
## Warum: Solange kein Theme geladen ist (T29-T33), soll jeder Stein
## trotzdem eine eigene, erkennbare Farbe haben.
func _apply_placeholder_background() -> void:
	# Schritt 1: Einen frischen Stil anlegen. Wichtig: NICHT den Stil aus
	# der Szene wiederverwenden, denn der wäre mit allen anderen Steinen
	# geteilt und jede Farbänderung würde alle Steine färben.
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = _placeholder_color(tile.kind)
	style.set_corner_radius_all(ECKEN_RADIUS)
	_background.add_theme_stylebox_override("panel", style)


## Liefert eine feste Farbe, die zur Steinart passt (Platzhalter ohne Theme).
## Regel: Aus den Buchstaben der Art wird eine Zahl gebildet (Summe der
## Buchstabenwerte) und daraus ein Farbton. Immer dieselbe Art ergibt
## immer dieselbe Farbe. ABER: Verschiedene Arten bekommen nicht
## automatisch verschiedene Töne - zwei Arten mit derselben
## Buchstabensumme würden denselben Ton bekommen.
## [param kind] Die Art des Steins, z. B. &"bamboo_3" (leer = neutral).
## Rückgabe: Die Platzhalterfarbe.
func _placeholder_color(kind: StringName) -> Color:
	# Schritt 1: Ohne Art gibt es nichts einzufärben -> neutrale Farbe.
	if kind == &"":
		return FARB_NEUTRAL

	# Schritt 2: Alle Buchstabenwerte der Art zusammenzählen.
	# Beispiel: "bamboo_3" -> Summe der Unicode-Werte aller Zeichen.
	var kind_text: String = String(kind)
	var char_sum: int = 0
	for index: int in kind_text.length():
		char_sum += kind_text.unicode_at(index)

	# Schritt 3: Die Summe auf einen Farbton zwischen 0.0 und 1.0 abbilden.
	# fmod nimmt den Rest der Division durch 360 (wie ein Farbkreis).
	var hue_value: float = fmod(float(char_sum), 360.0) / 360.0
	return Color.from_hsv(hue_value, PLATZHALTER_SAETTIGUNG, PLATZHALTER_HELLHEIT)


## Wird aufgerufen, wenn die View aus dem Raum entfernt wird. Der Puls-
## Tween muss gestoppt werden, damit keine Animation mehr läuft.
func _exit_tree() -> void:
	_stop_hint_tween()