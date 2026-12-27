## game_config.gd
##
## Zweck: Zentrale Stelle für alle einstellbaren Werte des Spiels.
##        Wer zum ersten Mal etwas am Spiel ändern will (Steingröße,
##        Hinweisdauer, Fenstergröße), schaut zuerst in diese Datei.
## Zusammenspiel: Wird von fast allen Skripten benutzt, z. B. von der
##        Stein-Darstellung, dem Brett und dem Hinweis-Code. Die Datei
##        selbst tut nichts, sie gibt nur Zahlen und Vektoren weiter.
##        `project.godot` enthält die Fenster-Grundwerte (1920x1080);
##        REFERENCE_SIZE unten muss dazu passen.
## Wo ändere ich was?:
##   - Steingröße: TILE_SIZE und CELL_SIZE (beide zusammen anpassen!)
##   - Wie lange ein Hinweis leuchtet: HINT_DURATION
##   - Fenster- und Spielfeldgröße: REFERENCE_SIZE (und project.godot)
##   - Größe des Spielbereichs im Fenster: FRAME_FILL_RATIO (0.5 bis 1.0)
##   - Dauer der Animationen: ANIMATION_DURATION
##   - Mindest-Fenstergröße: MIN_WINDOW_SIZE
##   - Höhe der HUD-Leiste im Spielbild: HUD_BAR_HEIGHT
## Lernhinweise:
##   - `const` ist eine Konstante: Ein fester Wert, den das Spiel zur
##     Laufzeit nicht ändern kann. Änderungen macht man hier im Code.
##   - Ein `Vector2` ist ein Wert mit zwei Zahlen (x und y), oft als
##     Größe in Pixeln. Ein `Vector2i` ist dasselbe, aber nur mit
##     ganzen Zahlen (i wie "integer").
class_name GameConfig
extends RefCounted

# --- Fenster und Spielbereich ---

# Die Referenzgröße des Spielfelds in Pixeln (16:9, hier 1920 breit und
# 1080 hoch). Alle Inhalte des Spiels rechnen mit dieser Größe.
# Wirkung bei Änderung: Das gesamte Spielfeld wird größer oder kleiner;
# project.godot (Fenstergröße) sollte im selben Zug angepasst werden.
const REFERENCE_SIZE: Vector2 = Vector2(1920, 1080)

# Anteil des größten möglichen 16:9-Rechtecks, den der Spielbereich nutzt.
# 1.0 = volle Größe, kleiner = Hintergrund bleibt rundherum sichtbar.
# Gültiger Bereich 0.5 bis 1.0; ungültige Werte werden auf diesen Bereich
# begrenzt (siehe FrameCalculator.compute_frame_rect).
# Wirkung bei Änderung: Der ganze Spielbereich (Brett, HUD, Menüs) wird
# größer oder kleiner im Fenster; der Hintergrund bleibt rundherum sichtbar.
const FRAME_FILL_RATIO := 0.85

# Die kleinstmögliche Fenstergröße in Pixeln, ganze Zahlen (Vector2i).
# Wirkung bei Änderung: Das Fenster kann später nicht kleiner werden als
# dieser Wert. Größer einstellen = mehr Schutz vor winzigen Fenstern.
const MIN_WINDOW_SIZE: Vector2i = Vector2i(1280, 720)

# --- Steine und Raster ---

# Die Größe eines kompletten Spielsteins in Pixeln. Ein Stein ist genau
# 2 Rasterzellen breit und 2 hoch (128x176 px).
# Wirkung bei Änderung: Alle Steine werden größer oder kleiner.
# Wichtig: CELL_SIZE muss im selben Zug auf die Hälfte angepasst werden.
const TILE_SIZE: Vector2 = Vector2(128, 176)

# Die Größe einer einzelnen Rasterzelle in Pixeln. Eine Rasterzelle ist
# genau die Hälfte eines Steins (64x88 px), weil Steine 2x2 Zellen
# belegen. Das Raster bestimmt, wo Steine liegen dürfen.
# Wirkung bei Änderung: Der Abstand und die Ausrichtung aller Steine
# ändert sich. Muss immer TILE_SIZE / 2 sein.
const CELL_SIZE: Vector2 = Vector2(64, 88)

# Der Pixel-Versatz, den jeder Stein pro Ebene (Stack-Layer) bekommt.
# Negative Werte bedeuten: die Ebene liegt ein bisschen nach oben und
# links versetzt, damit man Stapel optisch unterscheiden kann.
# Wirkung bei Änderung: Der 3D-Look des Stapels wird stärker oder
# schwächer. Beträgt der Wert 0, liegen alle Ebenen exakt übereinander.
const LAYER_OFFSET: Vector2 = Vector2(-8, -8)

# --- Brett und Ablauf ---

# Wie viel Prozent des Spielbereichs das Brett füllen darf, als Wert
# zwischen 0 und 1 (0.95 bedeutet 95 Prozent).
# Wirkung bei Änderung: Höherer Wert = größeres (näher an den Rand
# gerücktes) Brett, kleinerer Wert = mehr Luft am Rand.
const BOARD_FILL_RATIO: float = 0.95

# Die feste Höhe der HUD-Leiste am oberen Rand des GameFrames in Pixeln.
# Wirkung bei Änderung: Die Leiste über dem Brett wird höher oder
# niedriger; die BoardArea darunter bekommt den restlichen Platz.
const HUD_BAR_HEIGHT: float = 96.0

# Wie viele Sekunden ein Hinweis (markierte Paare) sichtbar bleibt.
# Wirkung bei Änderung: Längerer Wert = Hinweis bleibt länger stehen.
const HINT_DURATION: float = 3.0

# Der Stil der Hinweis-Markierung (T34): "pulse" = die beiden Steine
# pulsieren, "outline" = ein statischer farbiger Rahmen um die Steine.
# Später kann diese Einstellung aus dem Einstellungs-Menü kommen (T39).
# Wirkung bei Änderung: Der Hinweis sieht anders aus; TileView wertet
# den Wert beim Markieren aus (scripts/view/tile_view.gd).
const HINT_STYLE: String = "pulse"

# Wie oft der Brett-Generator versucht, ein lösbares Brett zu verteilen.
# Bei jedem Versuch wird geprüft, ob das Brett wirklich vollständig
# leerzuräumen ist. Nach dieser Zahl Versuchen gibt das Programm auf.
# Wirkung bei Änderung: Mehr Versuche = bessere Bretter, aber die
# Verteilung kann beim Start etwas länger dauern.
const GENERATOR_MAX_ATTEMPTS: int = 50

# Die Dauer einer typischen Spiel-Animation (z. B. Stein wird
# abgehoben oder entfernt) in Sekunden.
# Wirkung bei Änderung: Längerer Wert = Animationen wirken langsamer.
const ANIMATION_DURATION: float = 0.2

# --- Steinarten (Mahjong-Regeln, siehe docs/spec/04_datenmodelle.md) ---

# Wie viele Exemplare es von einer NORMALEN Steinart gibt (Zeichen,
# Bambus, Kreise, Winde, Drachen). 4 Exemplare = genau 2 Paare.
# Wirkung bei Änderung: Die Gesamtzahl der Steine im Spiel ändert sich
# (der Brett-Generator rechnet mit 144 Steinen; bitte erst abstimmen).
const COPIES_OF_NORMAL_KIND: int = 4

# Wie viele Exemplare es von einer EINZELNART gibt (Blumen und
# Jahreszeiten: je Art nur 1 Exemplar, sie passen gegen jede andere
# Art ihrer Gruppe).
# Wirkung bei Änderung: Selten sinnvoll; ändert die Gesamtzahl der Steine.
const COPIES_OF_SINGLE_KIND: int = 1
