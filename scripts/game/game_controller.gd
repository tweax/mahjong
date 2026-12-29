## game_controller.gd
##
## Zweck: Der Steuermann der Spiel-Szene (Aufgabe T25). Er verbindet die
##        Spiel-Logik (GameSession, T19/T20) mit der Darstellung
##        (BoardArea/BoardView, T22-T24): Beim Start wird das Turtle-
##        Layout geladen und ein neues Spiel mit einem Zufalls-Seed
##        gestartet. Jeder Klick auf dem Brett geht an die Session, und
##        jedes Signal der Session wird in der Darstellung umgesetzt
##        (Auswahl hervorheben, Paar mit kurzem Verblassen entfernen,
##        Frei/Blockiert-Zustände aktualisieren).
## Zusammenspiel: Liegt an der Wurzel der Szene scenes/game.tscn.
##        Benutzt GameSession (scripts/logic/game_session.gd) für die
##        Regeln, LayoutLoader (scripts/logic/layout_loader.gd) für das
##        Layout, BoardArea (scripts/view/board_area.gd) für Brett und
##        Klicks sowie die Autoloads GameEvents (Spielereignisse für
##        spätere Erweiterungen wie Statistik/Steam) und GameLog.
## Wo ändere ich was?:
##   - Das Start-Layout: die Konstante LAYOUT_PFAD oben in dieser Datei.
##   - Wie lange ein Paar beim Entfernen sichtbar verblassen darf:
##     GameConfig.ANIMATION_DURATION in scripts/config/game_config.gd.
##   - Was bei einem Spielereignis passiert: die _on_...-Handler unten.
##   - Die Klick-Regeln selbst: scripts/logic/game_session.gd (nicht hier).
##   - Das Pause-Overlay (T37): scenes/pause_overlay.tscn für Knöpfe und
##     Texte, _on_zustand_geaendert() und _notification() unten für das
##     Ein-/Ausblenden und die automatische Pause bei Fokusverlust.
##   - Die Farben für "alle Paare zeigen" (T35): die Konstante
##     FARB_PALETTE_ALLE_PAARE oben in dieser Datei.
##   - Der Spielende-Dialog (T38): scenes/end_dialog.tscn für Knöpfe
##     und Texte; _on_zustand_geaendert() und _on_spiel_beendet() unten
##     für das Einblenden bei Sieg und Festfahren.
## Lernhinweise:
##   - Ein Tween ist eine Animation über die Zeit. Hier wird er für den
##     Fade-Effekt genutzt: modulate.a (die Deckkraft) eines Stein-Views
##     wird innerhalb von GameConfig.ANIMATION_DURATION auf 0 gesenkt.
##   - _process(delta) ruft Godot in jedem Bild auf; delta sind die
##     seit dem letzten Bild vergangenen Sekunden. Die Spielzeit zählt
##     nur, solange die Session den Zustand PLAYING hat (T20).
##   - Loses Verdrahten über Signale: Die Session kennt die Darstellung
##     nicht. Sie sendet nur Signale; hier wird ihnen zugehört und in
##     Darstellungsschritte übersetzt.
class_name GameController
extends Control

## Der Pfad zum Start-Layout. Stufe 1 hat nur das Turtle-Layout; weitere
## Layouts kommen später als JSON-Datei nach data/layouts/ (T45).
const LAYOUT_PFAD: String = "res://data/layouts/turtle.json"

## Die Id des Themes für die Spielereignisse. Solange kein ThemeManager
## existiert (ab Phase 4, T32), bleibt sie leer - genau wie theme_id in
## der GameSession.
const THEME_ID: String = ""

## Die Partie selbst: Regeln, Auswahl, Zähler, Zeit (T19/T20).
var _session: GameSession = GameSession.new()

## Die Brett-Fläche der Szene: zeigt die Steine und meldet Klicks (K20).
## @onready: wird gesetzt, sobald die Szene fertig geladen ist.
@onready var _brett_flaeche: BoardArea = $GameFrame/Inhalt/BoardArea

## Das HUD der Szene (T26): Zeit, Rest-Steine und die sieben Knöpfe.
## Der Controller schickt ihm die Werte und führt seine Signale aus.
@onready var _hud: Hud = $GameFrame/Inhalt/Hud

## Das Pause-Overlay (T37): liegt über dem ganzen GameFrame, wird im
## Zustand PAUSED eingeblendet. Die drei Knöpfe sind hier verdrahtet.
@onready var _pause_overlay: PauseOverlay = $GameFrame/PauseOverlay

## Der Spielende-Dialog (T38): liegt über dem ganzen GameFrame und wird
## bei Sieg (aus game_finished) oder Festfahren (Zustand STUCK)
## eingeblendet. Die vier Knöpfe sind hier verdrahtet.
@onready var _end_dialog: EndDialog = $GameFrame/EndDialog

## Der Zufalls-Generator für den Start-Seed. Time.get_unix_time_from_system()
## liefert zu jedem Startzeitpunkt eine andere Zahl - so bekommt jede
## Partie ein neues, aber nachstellbares Brett (die Seed-Nummer wird in
## die Konsole geschrieben).
var _zufalls_generator := RandomNumberGenerator.new()

## Der Stein, der gerade als gewählt hervorgehoben ist. Die Session
## merkt sich die Auswahl selbst; hier wird nur gemerkt, WELCHE View
## zurückgesetzt werden muss, wenn ein neuer Stein gewählt wird.
var _gewaehlter_stein: Tile = null

## Die beiden Steine, die gerade als Hinweis markiert sind (T34).
## Leer, wenn kein Hinweis aktiv ist.
var _hinweis_steine: Array[Tile] = []

## Der Einmal-Timer, der einen aktiven Hinweis nach GameConfig.HINT_DURATION
## Sekunden automatisch beendet (T34). null, bis er beim ersten Hinweis
## in _on_hinweis_gezeigt() angelegt wird.
var _hinweis_timer: Timer = null

## Die Farben für "alle Paare zeigen" (T35): Jedes gefundene Paar bekommt
## eine dieser sechs Farben; der Index wiederholt sich im Zyklus (Paar 1
## -> Farbe 1, Paar 7 -> wieder Farbe 1). Helle Töne, damit die
## Platzhalter-Farbe der Steine durchscheint und alles lesbar bleibt.
## Wirkung bei Änderung: Die Paare werden in anderen Farben eingefärbt.
const FARB_PALETTE_ALLE_PAARE: Array[Color] = [
	Color(1.00, 0.45, 0.45),  # Rot
	Color(1.00, 0.70, 0.40),  # Orange
	Color(1.00, 0.95, 0.45),  # Gelb
	Color(0.50, 1.00, 0.50),  # Grün
	Color(0.50, 0.75, 1.00),  # Blau
	Color(0.85, 0.55, 1.00),  # Violett
]

## Die Steine, die gerade eine Paar-Farbe tragen (T35). Leer, solange
## keine Paare eingefärbt sind. Beim Beenden werden alle wieder auf
## Weiß zurückgesetzt.
var _gefaerbte_steine: Array[Tile] = []
## Laufende Fade-Tweens entfernter Paare (T36): Stein -> Tween.
var _fade_tweens: Dictionary[Tile, Tween] = {}


## Wird einmal beim Start aufgerufen: Brett-Fläche und Session mit-
##einander verbinden und das erste Spiel starten.
func _ready() -> void:
	# Schritt 1: Auf Klicks der Brett-Fläche lauschen. Zuerst werden ein
	# aktiver Hinweis und eine laufende Paar-Färbung beendet (T34/T35),
	# DANN geht der Klick an die Session. Die Reihenfolge ist wichtig:
	# Godot führt mehrere Empfänger eines Signals in Verbindungs-
	# Reihenfolge aus, sonst würde der Klick erst verarbeitet und die
	# Markierung danach gelöscht. Die Regeln selbst (frei/blockiert,
	# Paare) stehen in GameSession.on_tile_clicked().
	_brett_flaeche.tile_clicked.connect(_hinweis_beenden)
	_brett_flaeche.tile_clicked.connect(_alle_paare_beenden)
	_brett_flaeche.tile_clicked.connect(_session.on_tile_clicked)

	# Schritt 2: Auf alle Signale der Session lauschen, die die
	# Darstellung betreffen (Handler stehen unten in dieser Datei).
	_session.tile_selected.connect(_on_stein_gewaehlt)
	_session.tile_deselected.connect(_on_stein_abgewaehlt)
	_session.invalid_selection.connect(_on_auswahl_ungueltig)
	_session.pair_removed.connect(_on_paar_entfernt)
	_session.undo_done.connect(_on_undo_zurueck)
	_session.board_shuffled.connect(_on_brett_gemischt)
	_session.game_finished.connect(_on_spiel_beendet)
	# T34: Hinweis-Markierung und "kein Zug mehr möglich"-Meldung.
	_session.hint_shown.connect(_on_hinweis_gezeigt)
	_session.no_move_available.connect(_on_kein_zug_moeglich)
	# T35: Alle Paare auf einmal einfärben (Signal hints_shown der Session).
	_session.hints_shown.connect(_on_alle_paare_gezeigt)
	# T37: Wechselt der Spielzustand (z. B. PLAYING -> PAUSED), blendet
	# _on_zustand_geaendert das Pause-Overlay ein oder aus.
	_session.state_changed.connect(_on_zustand_geaendert)

	# Schritt 3: Die sieben Knöpfe des HUDs mit den echten Aktionen
	# verbinden (T26, Alle-Paare-Knopf T35). Das HUD weiß nichts über
	# das Spiel; hier steht die ganze Verdrahtung. Pause ist ein
	# Umschalter (siehe Handler).
	_hud.menu_pressed.connect(SceneRouter.go_to_main_menu)
	_hud.new_game_pressed.connect(_starte_neues_spiel)
	_hud.hint_pressed.connect(_session.request_hint)
	_hud.all_pairs_pressed.connect(_session.request_all_pairs)
	_hud.undo_pressed.connect(_session.undo)
	_hud.shuffle_pressed.connect(_session.shuffle)
	_hud.pause_pressed.connect(_on_pause_gedrueckt)

	# Schritt 3b: Die drei Knöpfe des Pause-Overlays (T37) verbinden.
	# - Fortsetzen: die Session fortsetzen (State PAUSED -> PLAYING).
	# - Neues Spiel: einfach eine neue Partie starten; der Zustandswechsel
	#   auf PLAYING blendet das Overlay über _on_zustand_geaendert wieder aus.
	# - Hauptmenü: zur SceneRouter-Seite "Hauptmenü" wechseln.
	_pause_overlay.resume_pressed.connect(_session.resume)
	_pause_overlay.new_game_pressed.connect(_starte_neues_spiel)
	_pause_overlay.menu_pressed.connect(SceneRouter.go_to_main_menu)

	# Schritt 3c: Die vier Knöpfe des Spielende-Dialogs (T38) verbinden.
	# - Mischen / Zug zurück: nur im Festfahren-Dialog sichtbar; beide
	#   führt die Session aus STUCK wieder nach PLAYING zurück.
	# - Neues Spiel: eine frische Partie starten.
	# - Hauptmenü: nur im Sieg-Dialog sichtbar.
	_end_dialog.shuffle_pressed.connect(_session.shuffle)
	_end_dialog.undo_pressed.connect(_session.undo)
	_end_dialog.new_game_pressed.connect(_starte_neues_spiel)
	_end_dialog.menu_pressed.connect(SceneRouter.go_to_main_menu)

	# Schritt 4: Das erste Spiel starten.
	_starte_neues_spiel()


## Startet eine neue Partie: Layout laden, Zufalls-Seed ziehen, Session
## starten, Brett aufbauen und das Spielereignis game_started senden.
func _starte_neues_spiel() -> void:
	# Schritt 0: Einen alten Hinweis und eine alte Paar-Färbung (falls
	# noch laufen), damit Timer und Markierungen nicht auf die neue
	# Partie durchschlagen.
	_hinweis_beenden()
	_alle_paare_beenden()
	# T36: set_board() wirft die alten Views weg; deren laufende Fade-
	# Tweens sind gegenstandslos. Die Merke leeren, damit kein alter
	# Tween mehr nachgeschaut wird.
	_fade_tweens.clear()

	# Schritt 1: Das Layout aus der JSON-Datei laden. Bei einem Fehler
	# (Datei fehlt/kaputt) wird gemeldet und abgebrochen - ein Spiel
	# ohne Layout ist nicht möglich.
	var layout: LayoutData = LayoutLoader.load_from_file(LAYOUT_PFAD)
	if layout == null:
		GameLog.error("Layout konnte nicht geladen werden: " + LayoutLoader.last_error)
		return

	# Schritt 2: Einen Zufalls-Seed ziehen und in die Konsole schreiben.
	# So lässt sich jede Partie später mit derselben Nummer nachstellen
	# (Projekt-Kernregel: gleicher Seed -> gleiches Brett).
	_zufalls_generator.randomize()
	var start_seed: int = _zufalls_generator.randi()
	GameLog.info("Neue Partie: Layout \"%s\", Seed %d" % [layout.id, start_seed])

	# Schritt 3: Die Session starten (erzeugt das Brett, setzt Zähler
	# und Zustand zurück) und die Steine in der Brett-Fläche aufbauen.
	_session.start(layout, start_seed)
	_brett_flaeche.set_board(_session.board)
	_gewaehlter_stein = null

	# Schritt 4: Das Spielereignis senden. Empfänger (Statistik, später
	# Steam) haben damit nichts am Spielcode zu ändern.
	GameEvents.game_started.emit(_session.layout_id, THEME_ID)


## Godot-Handler: Wird in jedem Bild aufgerufen; delta sind die seit dem
## letzten Bild vergangenen Sekunden. Die Session zählt die Spielzeit
## nur im Zustand PLAYING (Pause stoppt sie automatisch). Danach werden
## die HUD-Werte (Zeit und restliche Steine) neu gesetzt (T26).
func _process(delta: float) -> void:
	_session.tick(delta)
	_hud.update_time(_session.zaehler.elapsed_seconds)
	if _session.board != null:
		_hud.update_remaining(_session.board.remaining_count())
		# Undo-/Misch-Knöpfe je nach Spielstand sperren oder freigeben (T36).
		_aktualisiere_knoepfe()


## Sperrt oder gibt die Knöpfe Undo und Mischen frei, wenn sich der
## Spielstand ändert (T36, Schritt 2). Wird jeden Frame von _process()
## aufgerufen; das Setzen ist billig, weil Godot nur etwas ändert, wenn
## es sich unterscheidet.
## Regeln (passend zur Session, T19/T20):
##   - Undo: nur möglich, solange der Zug-Verlauf der Session nicht leer
##     ist (sonst gäbe es nichts zurückzudrehen).
##   - Mischen: erst möglich, wenn mehr als 2 Steine liegen; bei 2 oder
##     weniger Steinen wäre das Mischen sinnlos.
func _aktualisiere_knoepfe() -> void:
	_hud.set_button_enabled(&"undo", not _session.verlauf.is_empty())
	_hud.set_button_enabled(&"shuffle", _session.board.remaining_count() > 2)


## Handler der Session: Ein freier Stein wurde gewählt und soll als
## gewählt hervorgehoben werden. War vorher ein anderer Stein gewählt,
## wird dessen Hervorhebung zuerst zurückgesetzt.
## [param stein] Der neu gewählte Stein.
func _on_stein_gewaehlt(stein: Tile) -> void:
	AudioManager.play_sfx(SoundNames.SFX_SELECT)  # T40: Klick-Geraeusch.
	# Den alten gewählten Stein (falls einer) wieder auf FREE setzen.
	if _gewaehlter_stein != null:
		var alte_view: TileView = _view_von(_gewaehlter_stein)
		if alte_view != null:
			alte_view.set_visual_state(TileView.VisualState.FREE)
	_gewaehlter_stein = stein
	_view_von(stein).set_visual_state(TileView.VisualState.SELECTED)


## Handler der Session: Der gewählte Stein wurde abgewählt (Klick auf
## denselben Stein). Die Hervorhebung verschwindet.
## [param stein] Der abgewählte Stein.
func _on_stein_abgewaehlt(stein: Tile) -> void:
	_gewaehlter_stein = null
	var view: TileView = _view_von(stein)
	if view != null:
		view.set_visual_state(TileView.VisualState.FREE)


## Handler der Session: Zwei gewählte Steine passen nicht zusammen.
## Die Session hat den neuen Stein schon als gewählt übernommen; hier
## wird nur die alte Markierung zurückgesetzt, damit nicht zwei Steine
## gleichzeitig hervorgehoben sind.
## [param alter_stein] Der zuerst gewählte Stein.
## [param neuer_stein] Der neu geklickte Stein (jetzt gewählt).
func _on_auswahl_ungueltig(alter_stein: Tile, neuer_stein: Tile) -> void:
	AudioManager.play_sfx(SoundNames.SFX_INVALID)  # T40: Fehler-Geraeusch.
	var alte_view: TileView = _view_von(alter_stein)
	if alte_view != null:
		alte_view.set_visual_state(TileView.VisualState.FREE)
	# Der neue Stein ist jetzt gewählt; das Signal tile_selected der
	# Session folgt direkt danach und hebt ihn proper hervor.


## Handler der Session: Ein passendes Paar wurde entfernt. Beide Views
## verblassen kurz (Fade per Tween, GameConfig.ANIMATION_DURATION),
## danach werden die Frei/Blockiert-Zustände aller übrigen Steine
## aktualisiert (durch das Entfernen haben sich Nachbarn geändert).
## [param stein_a] Der erste Stein des Paares.
## [param stein_b] Der zweite Stein des Paares.
func _on_paar_entfernt(stein_a: Tile, stein_b: Tile) -> void:
	AudioManager.play_sfx(SoundNames.SFX_MATCH)  # T40: Erfolgs-Geraeusch.
	_gewaehlter_stein = null
	_fade_starten(stein_a)
	_fade_starten(stein_b)


## Handler der Session (Undo): Ein Paar ist zurück auf das Brett. Die
## Views hängen wieder ein; restore_tile_view() aktualisiert die
## Frei/Blockiert-Zustände aller Steine selbst.
## T36: Läuft für einen der Steine noch ein Fade-out-Tween (das Paar war
## gerade beim Verblassen), wird der Tween zuerst abgebrochen - sonst
## würde der fertige Tween die View gleich wieder aushängen und der
## Rückgängig-Schritt wäre ungeschehen.
## [param stein_a] Der erste zurückgekommene Stein.
## [param stein_b] Der zweite zurückgekommene Stein.
func _on_undo_zurueck(stein_a: Tile, stein_b: Tile) -> void:
	AudioManager.play_sfx(SoundNames.SFX_UNDO)  # T40: Undo-Geraeusch.
	_gewaehlter_stein = null
	_fade_abbrechen(stein_a)
	_fade_abbrechen(stein_b)
	var brett_ansicht: BoardView = _brett_flaeche.get_board_view()
	brett_ansicht.restore_tile_view(stein_a)
	brett_ansicht.restore_tile_view(stein_b)


## Bricht einen laufenden Fade-out-Tween für den Stein ab (T36). Ist kein
## Tween gemerkt (der Stein wurde nie entfernt oder der Fade ist schon
## durch), passiert nichts. [param Stein] Der betroffene Stein.
func _fade_abbrechen(Stein: Tile) -> void:
	# Sonderfall zuerst (Guard Clause): Kein laufender Fade -> nichts zu tun.
	if not _fade_tweens.has(Stein):
		return
	var tween: Tween = _fade_tweens[Stein]
	# kill() stoppt den Tween SOFORT, ohne das finished-Signal; damit kann
	# _nach_fade_beenden() nicht mehr hinterherlaufen.
	tween.kill()
	_fade_tweens.erase(Stein)


## Handler der Session: Das Brett wurde neu gemischt. Der Shuffler (T18)
## ändert nur die Steinarten, nie die Positionen - deshalb bleiben die
## bestehenden Views stehen und bekommen über refresh_textures() (K30)
## einfach ihre neuen Texturen.
func _on_brett_gemischt() -> void:
	AudioManager.play_sfx(SoundNames.SFX_SHUFFLE)  # T40: Misch-Geraeusch.
	_gewaehlter_stein = null
	# Ein aktiver Hinweis und eine alte Färbung dürfen die gemischte
	# Partie nicht mehr betreffen.
	_hinweis_beenden()
	_alle_paare_beenden()
	# K30: Die laufenden Fade-Tweens bleiben stehen. build() wirft die
	# Views hier nicht mehr weg; ein Stein, der gerade beim Verblassen
	# ist, darf seinen Fade zu Ende laufen (_nach_fade_beenden hängt
	# seine View dann ganz normal aus).
	var brett_ansicht: BoardView = _brett_flaeche.get_board_view()
	brett_ansicht.refresh_textures()
	# T36 (Schritt 3): Kurze Animation - das neu aufgebaute Brett blendet
	# sich über GameConfig.ANIMATION_DURATION Sekunden ein, damit der
	# Spieler sofort sieht: frisch gemischt.
	brett_ansicht.modulate.a = 0.0
	var misch_fade: Tween = brett_ansicht.create_tween()
	misch_fade.tween_property(brett_ansicht, "modulate:a", 1.0, GameConfig.ANIMATION_DURATION)


## Handler des HUD-Knopfs Pause (T26): Ein Umschalter. Läuft die Partie,
## wird sie pausiert; ist sie pausiert, wird sie fortgesetzt. In allen
## anderen Zuständen (Sieg, Festfahren vor dem Aufgeben) passiert nichts.
## Seit T37 blendet der Zustandswechsel das Pause-Overlay ein; "Fortsetzen"
## läuft deshalb meist über den Knopf im Overlay, nicht über diesen hier.
func _on_pause_gedrueckt() -> void:
	if _session.zustand == GameSession.State.PLAYING:
		_session.pause()
	elif _session.zustand == GameSession.State.PAUSED:
		_session.resume()


## Handler des Session-Signals state_changed (T37): Reagiert auf jeden
## Zustandswechsel. Im Zustand PAUSED wird das Pause-Overlay über das
## ganze GameFrame geblendet UND das Brett ausgeblendet (Akzeptanzkriterium:
## die Steine dürfen in der Pause nicht erkennbar sein). In allen anderen
## Zuständen verschwindet das Overlay und das Brett ist wieder sichtbar.
## Der Zustand selbst wird hier NICHT geändert - die Session bleibt die
## einzige Wahrheitsquelle; "Fortsetzen" im Overlay ruft session.resume().
## [param neuer_zustand] Ein Wert aus dem State-Enum der Session.
func _on_zustand_geaendert(neuer_zustand: int) -> void:
	if neuer_zustand == GameSession.State.PAUSED:
		_pause_overlay.visible = true
		_brett_flaeche.visible = false
	else:
		_pause_overlay.visible = false
		_brett_flaeche.visible = true
	# T38: Spielende-Dialoge. Bei STUCK erscheint sofort der
	# Festfahren-Dialog (Mischen, Zug zurück, Neues Spiel). Beim Sieg
	# passiert hier nichts: Der Sieg-Dialog kommt aus _on_spiel_beendet,
	# weil dort das Ergebnis-Dictionary (Zeit, Hinweise, Undos) ankommt.
	# In allen anderen Zuständen (z. B. zurück nach PLAYING per Undo)
	# verschwindet der Dialog.
	if neuer_zustand == GameSession.State.STUCK:
		_end_dialog.show_stuck()
	elif neuer_zustand != GameSession.State.WON:
		_end_dialog.visible = false


## Godot-Handler: Benachrichtigungen des Knotens (T37). Godot schickt hier
## viele Meldungen hinein; interessiert uns nur die Fenster-Fokus-Meldung:
## Verliert das Anwendungsfenster den Fokus (z. B. Alt-Tab, anderer
## Fenster davor), wird das Spiel automatisch pausiert. session.pause()
## wirkt nur im Zustand PLAYING - in allen anderen passiert nichts.
## [param was] Die Godot-Benachrichtigungs-Nummer (Node-Konstante).
func _notification(was: int) -> void:
	if was == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_session.pause()


## Handler des Session-Signals game_finished: Das Spielereignis für den
## Rest des Spiels (Statistik, später Steam) weiterleiten. T38: Bei Sieg
## erscheint zusätzlich der Spielende-Dialog mit den Ergebnis-Werten;
## das Dictionary kommt hierher, weil die Session erst NACH dem
## Zustandswechsel WON das Signal game_finished sendet.
## [param ergebnis] Das Ergebnis-Dictionary aus Dokument 04.
func _on_spiel_beendet(ergebnis: Dictionary) -> void:
	GameEvents.game_finished.emit(ergebnis)
	if bool(ergebnis["won"]):
		AudioManager.play_sfx(SoundNames.SFX_WIN)  # T40: Sieg-Geraeusch.
		_end_dialog.show_win(ergebnis)


## Lässt die View eines Steins kurz verblassen und hängt sie danach aus.
## So sieht der Spieler, dass das Paar wirklich weg ist, statt es
## schlagartig verschwinden zu lassen.
## [param stein] Der Stein, dessen View verblassen soll.
func _fade_starten(stein: Tile) -> void:
	var view: TileView = _view_von(stein)
	if view == null:
		return

	# Ein Tween pro View: Die Deckkraft (modulate.a) sinkt innerhalb von
	# GameConfig.ANIMATION_DURATION Sekunden auf 0.
	var fade: Tween = view.create_tween()
	fade.tween_property(view, "modulate:a", 0.0, GameConfig.ANIMATION_DURATION)

	# Nach dem Verblassen die View aushängen und die Zustände der
	# übrigen Steine aktualisieren. Das Signal finished des Tweens
	# liefert den fertigen Wert; hier wird er bewusst ignoriert (das
	# Lambda-Verbot der Projektregeln gilt nicht für Godot-Signale,
	# deshalb stattdessen eine benannte Funktion mit Callable.bind).
	fade.finished.connect(_nach_fade_beenden.bind(stein))
	# Merken (T36), damit Undo genau diesen Tween abbrechen kann.
	_fade_tweens[stein] = fade


## Handler: Der Fade eines Steins ist zu Ende. Die View wird ausgehängt
## (nicht freigegeben - Undo kann sie weiter benutzen) und die
## Frei/Blockiert-Zustände der übrigen Steine werden aktualisiert.
## [param stein] Der Stein, dessen Fade vorbei ist.
func _nach_fade_beenden(stein: Tile) -> void:
	# Der Tween ist durchgelaufen; die Merke dafür ist nicht mehr nötig.
	_fade_tweens.erase(stein)
	var brett_ansicht: BoardView = _brett_flaeche.get_board_view()
	brett_ansicht.remove_tile_view(stein)
	brett_ansicht.refresh_free_states()


## Liefert die View eines Steins über die Brett-Fläche.
## [param stein] Der Stein, dessen View gesucht wird.
func _view_von(stein: Tile) -> TileView:
	return _brett_flaeche.get_board_view().get_view(stein)


## Handler des Session-Signals hint_shown (T34): Die Session hat zwei
## freie, passende Steine gefunden. Beide Views gehen in den Zustand
## HINT (Stil je nach GameConfig.HINT_STYLE: pulsierend oder Rahmen),
## und ein Einmal-Timer beendet die Markierung nach HINT_DURATION
## Sekunden automatisch.
## [param stein_a] Der erste Hinweis-Stein.
## [param stein_b] Der zweite Hinweis-Stein.
func _on_hinweis_gezeigt(stein_a: Tile, stein_b: Tile) -> void:
	AudioManager.play_sfx(SoundNames.SFX_HINT)  # T40: Hinweis-Geraeusch.
	# Erst einen alten Hinweis verwerfen (Timer + Markierung), dann die
	# neuen Steine markieren.
	_hinweis_beenden()

	var paar: Array[Tile] = [stein_a, stein_b]
	for stein: Tile in paar:
		var view: TileView = _view_von(stein)
		if view != null:
			view.set_visual_state(TileView.VisualState.HINT)
	_hinweis_steine = paar

	# Den Einmal-Timer anlegen (nur beim ersten Hinweis) und starten.
	if _hinweis_timer == null:
		_hinweis_timer = Timer.new()
		_hinweis_timer.one_shot = true
		_hinweis_timer.wait_time = GameConfig.HINT_DURATION
		_hinweis_timer.timeout.connect(_hinweis_abgelaufen)
		add_child(_hinweis_timer)
	_hinweis_timer.start()


## Handler: Der Hinweis-Timer ist abgelaufen; die Markierung verschwindet.
func _hinweis_abgelaufen() -> void:
	_hinweis_beenden()


## Beendet einen aktiven Hinweis (T34): Timer stoppen und beide Views
## wieder auf FREE setzen. Aufruf beim nächsten Brett-Klick, nach
## HINT_DURATION Sekunden sowie bei neuer Partie und Mischen.
func _hinweis_beenden() -> void:
	if _hinweis_timer != null:
		_hinweis_timer.stop()
	for stein: Tile in _hinweis_steine:
		# Der gewählte Stein behält seine SELECTED-Markierung, denn die
		# Session kennt die Auswahl weiterhin.
		if stein == _gewaehlter_stein:
			continue
		var view: TileView = _view_von(stein)
		if view != null:
			view.set_visual_state(TileView.VisualState.FREE)
	_hinweis_steine = []


## Handler des Session-Signals no_move_available (T34): Es liegen noch
## Steine auf dem Brett, aber kein freies Paar passt mehr zusammen. Das
## HUD zeigt eine vorübergehende Meldung; Undo oder Mischen lösen die
## Lage. Der Text ist ein Übersetzungsschlüssel ("HUD_KEIN_ZUG"); bis
## die Übersetzungen kommen (T42), erscheint der Schlüssel selbst -
## genau wie bei allen anderen HUD-Texten auch.
func _on_kein_zug_moeglich() -> void:
	AudioManager.play_sfx(SoundNames.SFX_LOSE)  # T40: Festfahr-Geraeusch.
	_hud.show_message(tr("HUD_KEIN_ZUG"))


## Handler des Session-Signals hints_shown (T35): Die Session hat ALLE
## freien, passenden Paare gefunden. Jedes Paar wird mit einer Farbe aus
## FARB_PALETTE_ALLE_PAARE eingefärbt (Index im Zyklus), damit der
## Spieler auf einen Blick sieht, welche Steine zusammengehören. Ein
## einzelner Hinweis (T34) wird vorher beendet, damit sich die
## Markierungen nicht beißen.
## [param paare] Liste von Paaren; jedes Paar ist ein Array aus zwei Tiles.
func _on_alle_paare_gezeigt(paare: Array) -> void:
	# Erst einen einzelnen Hinweis verwerfen, dann alle Paare einfärben.
	_hinweis_beenden()

	var anzahl_farben: int = FARB_PALETTE_ALLE_PAARE.size()
	for index in range(paare.size()):
		var farbe: Color = FARB_PALETTE_ALLE_PAARE[index % anzahl_farben]
		var paar: Array = paare[index]
		for stein in paar:
			var view: TileView = _view_von(stein)
			if view != null:
				view.modulate = farbe
				_gefaerbte_steine.append(stein)


## Beendet die Paar-Färbung (T35): Alle eingefärbten Steine werden wieder
## auf Weiß gesetzt. Aufruf beim nächsten Brett-Klick sowie bei neuer
## Partie und Mischen. Die Auswahl-Markierung (SELECTED) bleibt erhalten,
## denn sie hängt am Rahmen, nicht an der Farbe.
func _alle_paare_beenden() -> void:
	for stein: Tile in _gefaerbte_steine:
		var view: TileView = _view_von(stein)
		if view != null:
			view.modulate = Color.WHITE
	_gefaerbte_steine = []