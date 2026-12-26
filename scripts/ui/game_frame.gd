## game_frame.gd
##
## Zweck: Der Spielbereich (GameFrame) des Spiels. Das Control setzt bei
##        jeder Größenänderung des Fensters seine Position und Größe auf
##        den Wert, den FrameCalculator berechnet: das größte 16:9-
##        Rechteck im Fenster, verkleinert um GameConfig.FRAME_FILL_RATIO und zentriert. Alle Spielinhalte (Brett, HUD,
##        Menüs) liegen als Kinder dieses Control und sind damit
##        unabhängig vom Seitenverhältnis des Fensters.
## Zusammenspiel: Liegt in jeder Szene als Kind der Wurzel (einem
##        Vollbild-Control). Rechnet mit FrameCalculator
##        (scripts/view/frame_calculator.gd) und GameConfig
##        (REFERENCE_SIZE). Der Hintergrund dahinter kommt von
##        BackgroundView, das der SceneRouter verwaltet.
## Wo ändere ich was?:
##   - Die Rechenregel: scripts/view/frame_calculator.gd (und dort zuerst
##     den Test tests/test_frame_calculator.gd).
##   - Die Referenzgröße: GameConfig.REFERENCE_SIZE in
##     scripts/config/game_config.gd.
##   - Wie groß der Spielbereich im Fenster ist: GameConfig.FRAME_FILL_RATIO
##     (gleiche Datei, gültig 0.5 bis 1.0).
##   - Wie Kinder im Spielbereich angeordnet werden: in der jeweiligen
##     Szene, nicht in diesem Skript.
## Lernhinweise:
##   - `position` und `size` sind Eigenschaften von Control: wo das
##     Control liegt und wie groß es ist.
##   - Das Signal "resized" eines Control wird immer dann ausgelöst, wenn
##     sich seine Größe ändert. Hier lauscht GameFrame auf das resized-
##     Signal seines Elternknotens (der Wurzel der Szene).
class_name GameFrame
extends Control


## Wird einmal beim Start aufgerufen, nachdem die Szene komplett ongeladen
## ist. Hier wird das Lauschen gestartet und die erste Position gesetzt.
func _ready() -> void:
	# Schritt 1: Den Elternknoten (die Szenen-Wurzel) als Control holen.
	# Ohne Elternknoten kann GameFrame keine Größenänderungen beobachten.
	var eltern_knoten: Control = get_parent() as Control
	if eltern_knoten == null:
		push_warning("GameFrame hat keinen Control-Elternknoten und kann sich nicht selbst positionieren.")
		return

	# Schritt 2: Auf jede Größenänderung des Elternknotens reagieren und
	# dann die neue Position/Größe berechnen.
	eltern_knoten.resized.connect(_on_eltern_resized)

	# Schritt 3: Einmal sofort rechnen. Beim Start ist resized nämlich
	# noch nicht ausgelöst, das Spielfeld müsste sonst an der falschen
	# Stelle stehen, bis sich das Fenster zum ersten Mal ändert.
	_spielfeld_aktualisieren()


## Handler: Der Elternknoten (die Szenen-Wurzel) wurde neu/größer/gekleiner.
func _on_eltern_resized() -> void:
	_spielfeld_aktualisieren()


## Rechnet das Spielfeld neu: Holt die aktuelle Fenstergröße vom Eltern-
## knoten, lässt FrameCalculator das zentrierte 16:9-Rechteck berechnen
## und setzt es als eigene Position und Größe.
func _spielfeld_aktualisieren() -> void:
	var eltern_knoten: Control = get_parent() as Control
	if eltern_knoten == null:
		return
	# Die Größe des Elternknotens ist die sichtbare Fenstergröße.
	var spielfeld: Rect2 = FrameCalculator.compute_frame_rect(eltern_knoten.size, GameConfig.REFERENCE_SIZE, GameConfig.FRAME_FILL_RATIO)
	position = spielfeld.position
	size = spielfeld.size