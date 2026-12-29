## audio_manager.gd
##
## Zweck: Der zentrale Sound-Manager des Spiels (Aufgabe T40, Teil C). Er
##        spielt Effekt-Sounds und Musik ab und uebertraegt die
##        Lautstaerke-Einstellungen aus dem SettingsManager auf die
##        Audio-Busse. Die Player-Pool-Logik liegt in scripts/audio/
##        sound_pool.gd (Klasse SoundPool), damit jede Datei nur eine
##        Verantwortung hat.
## Zusammenspiel: Laeuft als Autoload "AudioManager" (siehe project.godot).
##        Die Sound-Namen kommen aus scripts/audio/sound_names.gd, z. B.:
##            AudioManager.play_sfx(SoundNames.SFX_MATCH)
##        Die Lautstaerke steht im SettingsManager (Schluessel "master",
##        "music", "sfx"); aendert sich ein Wert, sendet er
##        setting_changed, und dieser Manager passt die Busse an.
##        Die Sound-Dateien liegen unter assets/audio/sfx/<name>.wav
##        (erzeugt mit T41; fehlen sie, bleibt das Spiel einfach still).
## Wo aendere ich was?:
##   - Neuen Sound: Konstante in scripts/audio/sound_names.gd + WAV-Datei.
##   - Neue Busse: default_bus_layout.tres im Projektstamm (und hier in
##     _anwenden() den Bus-Namen mitdenken).
## Lernhinweise:
##   - Ein Autoload ist ein Node, das Godot beim Start automatisch in
##     jede Szene laedt und von ueberall per Name erreichbar ist.
##   - ResourceLoader.exists() prueft, ob eine Ressourcendatei existiert,
##     ohne sie zu laden - so kann fehlender Sound abgefangen werden.
extends Node

## Pfad-Muster der Effekt-Dateien (%s = Name aus SoundNames).
const SFX_PFAD_MUSTER := "res://assets/audio/sfx/%s.wav"

## Pfad der Musik-Datei (fehlt sie, bleibt das Spiel still - gewollt,
## Musik ist optionale Zier und kommt mit einer spaeteren Aufgabe).
const MUSIK_PFAD := "res://assets/audio/music/musik_main.ogg"

## Der Pool fuer Effekt-Sounds (Klasse aus scripts/audio/sound_pool.gd).
var _pool: SoundPool

## Der (einzige) Musik-Player, am Bus "Music".
var _musik_player: AudioStreamPlayer

## Merkt sich, fuer welche Sound-Namen die Datei schon gewarnt wurde,
## damit eine fehlende Datei nur EINMAL meldet und nicht bei jedem Zug.
var _gewarnte_namen: Dictionary = {}

## Merkt bereits geladene Streams (Pfad -> Stream), damit jede Datei
## nur einmal vom Speicher eingelesen wird.
var _streams: Dictionary = {}


## Beim Start: Pool und Musik-Player anlegen und die gespeicherten
## Lautstaerken sofort auf die Busse anwenden.
func _ready() -> void:
	_pool = SoundPool.new()
	add_child(_pool)

	_musik_player = AudioStreamPlayer.new()
	_musik_player.bus = &"Music"
	add_child(_musik_player)

	# Auf den SettingsManager hoeren: Sobald sich eine Lautstaerke
	# aendert, wird hier der passende Bus neu gesetzt.
	SettingsManager.setting_changed.connect(_einstellung_geaendert)

	_anwenden()


## Spielt einen Effekt-Sound. [param sound_name] ist eine Konstante aus
## SoundNames, z. B. SoundNames.SFX_MATCH. Fehlt die WAV-Datei, kommt
## genau EINE Warnung in die Konsole und das Spiel laeuft weiter still.
func play_sfx(sound_name: StringName) -> void:
	var pfad := SFX_PFAD_MUSTER % String(sound_name)

	# Pruefen, ob die Datei ueberhaupt existiert. Fehlt sie, hoert man
	# nur beim ersten Mal eine Warnung - danach bleibt es still (AK T40).
	if not ResourceLoader.exists(pfad):
		_warn_einmalig(sound_name, "Sound-Datei fehlt (bleibt still): " + pfad)
		return

	# Bereits geladene Streams werden gemerkt: jedes erneute Laden
	# wuerde die Datei sonst von neu einlesen.
	var stream := _streams.get(pfad) as AudioStream
	if stream == null:
		stream = load(pfad) as AudioStream
		if stream == null:
			_warn_einmalig(sound_name, "Sound-Datei nicht ladbar: " + pfad)
			return
		_streams[pfad] = stream

	_pool.play(stream)


## Startet die Hintergrundmusik und laesst sie looped laufen. Fehlt die
## Datei, passiert einfach nichts - keine Fehler, wie bei T40 gefordert.
func play_music() -> void:
	if not ResourceLoader.exists(MUSIK_PFAD):
		return  # Still, ohne Warnung: Musik ist optionale Zier.
	var stream := load(MUSIK_PFAD) as AudioStream
	if stream == null:
		return
	# Endlosschleife, damit die Musik waehrend des Spielens laeuft.
	if stream is AudioStreamOggVorbis:
		stream.loop = true
	elif stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	_musik_player.stream = stream
	_musik_player.play()


## Setzt die Lautstaerke eines Busses. [param bus] ist der Bus-Name
## ("Master", "Music" oder "SFX"), [param linear] eine lineare Zahl
## zwischen 0.0 (stumm) und 1.0 (voll). Unbekannte Bus-Namen werden
## mit einer Warnung verworfen.
func set_bus_volume(bus: StringName, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus)
	if idx == -1:
		push_warning("Unbekannter Audio-Bus: " + String(bus))
		return
	AudioServer.set_bus_volume_linear(idx, clampf(linear, 0.0, 1.0))


## Gibt [param sound_name] nur dann eine Warnung aus, wenn fuer diesen
## Namen noch nie gewarnt wurde (fehlende Dateien sollen nicht spammen).
func _warn_einmalig(sound_name: StringName, text: String) -> void:
	if not _gewarnte_namen.has(sound_name):
		_gewarnte_namen[sound_name] = true
		push_warning(text)


## Liest alle drei Lautstaerken aus dem SettingsManager und setzt sie
## auf die Busse. Wird beim Start und bei jeder Aenderung aufgerufen.
func _anwenden() -> void:
	set_bus_volume(&"Master", SettingsManager.get_master_volume())
	set_bus_volume(&"Music", SettingsManager.get_music_volume())
	set_bus_volume(&"SFX", SettingsManager.get_sfx_volume())


## Reagiert auf SettingsManager.setting_changed(schluessel, wert).
## Nur die Schluessel "master", "music" und "sfx" betreffen den Ton;
## alles andere (Fenster, Theme, ...) wird in Ruhe gelassen.
func _einstellung_geaendert(schluessel: StringName, _wert: Variant) -> void:
	match schluessel:
		&"master", &"music", &"sfx":
			_anwenden()
		_:
			pass  # Andere Einstellungen: fuer den Ton uninteressant.