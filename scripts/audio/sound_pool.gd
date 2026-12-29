## sound_pool.gd
##
## Zweck: Ein Pool aus AudioStreamPlayern fuer Effekt-Sounds (Aufgabe T40,
##        Teil B). Er hat eine feste Anzahl Player; beim Abspielen wird
##        ein freier Player ausgewaehlt, damit sich kurze Effekte
##        ueberlagern und sich nicht gegenseitig abbrachen.
## Zusammenspiel: Der AudioManager (autoload/audio_manager.gd) legt den
##        Pool in _ready() an und ruft play(stream) auf, wenn ein Sound
##        abgespielt werden soll. Die Player haengen am Audio-Bus "SFX"
##        (Busse in default_bus_layout.tres).
## Wo aendere ich was?:
##   - Mehr gleichzeitige Effekte: POOL_GROESSE hier aendern.
##   - Anderer Audio-Bus: BUS_NAME hier anpassen.
## Lernhinweise:
##   - Ein Node kann Kinder zurueckgeben (get_children()); der Pool
##     speichert seine Player in einem typisierten Array, damit der Typ
##     zur Laufzeit geprueft wird.
##   - AudioStreamPlayer.playing ist true, waehrend ein Ton laeuft -
##     daran erkennt der Pool, welcher Player frei ist.
class_name SoundPool
extends Node

## Wie viele Effekt-Player gleichzeitig laufen duerfen (Pool-Groesse).
const POOL_GROESSE := 8

## Der Audio-Bus, an dem alle Pool-Player haengen.
const BUS_NAME := &"SFX"

## Die Player des Pools (wird in _ready() gefuellt).
var _player: Array[AudioStreamPlayer] = []


## Beim Start: POOL_GROESSE viele Player anlegen, am Bus "SFX" aufhaengen.
## Player muessen im Knotenbaum haengen, damit sie ueberhaupt klingen.
func _ready() -> void:
	for i in POOL_GROESSE:
		var player := AudioStreamPlayer.new()
		player.bus = BUS_NAME
		add_child(player)
		_player.append(player)


## Spielt [param stream] auf einem freien Player. Ist keiner frei, wird
## der Player mit dem weitesten Fortschritt uebernommen - so bricht immer
## der am laengsten laufende Ton ab, nie ein ganz frischer.
func play(stream: AudioStream) -> void:
	var player := _player[0]
	var frei_gefunden := false
	for kandidat in _player:
		if not kandidat.playing:
			player = kandidat
			frei_gefunden = true
			break
	if not frei_gefunden:
		# Niemand frei: den Player mit dem groessten Fortschritt nehmen.
		var weitester := -1.0
		for kandidat in _player:
			var pos := kandidat.get_playback_position()
			if pos > weitester:
				weitester = pos
				player = kandidat
	player.stream = stream
	player.play()