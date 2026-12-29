## generate_placeholder_sounds.gd
##
## Zweck: Erzeugt Platzhalter-WAV-Dateien fuer alle 9 Effekt-Sounds des Spiels.
##        Die Dateien werden mit reinem Godot-GDScript geschrieben (kein externes Tool).
##        Jeder Sound ist ein einfacher Ton (Sinus, Rechteck oder Sweep) mit
##        Ein-/Ausblendung gegen Knacken. Die echten Sounds koennen spaeter
##        durch Austausch der WAV-Dateien ersetzt werden (gleiche Namen).
## Zusammenspiel: Laeuft einmalig als Tool-Skript:
##                godot --headless --path . -s res://tools/generate_placeholder_sounds.gd
##        Schreibt nach assets/audio/sfx/*.wav. Die Dateien werden vom AudioManager
##        (autoload/audio_manager.gd) ueber SoundNames (scripts/audio/sound_names.gd)
##        geladen und abgespielt.
## Wo aendere ich was?:
##   - Tonhoehe oder Dauer aendern: Konstanten am Anfang der jeweiligen Funktion.
##   - Neuen Sound ergaenzen: Neue Funktion nach dem Muster schreiben, in der
##     main()-Funktion aufrufen, und in sound_names.gd die Konstante ergaenzen.
## Lernhinweise:
##   - FileAccess.store_buffer() schreibt binaere Daten (PackedByteArray) in eine Datei.
##   - Ein WAV-Header besteht aus festen Byte-Feldern (Format, Kanaele, Sample-Rate).
##   - Sinus-Ton: sample = sin(2 * PI * frequenz * zeit) * amplitude.
##   - Sweep: Frequenz aendert sich linear von start zu ende ueber die Zeit.
extends SceneTree

# --- WAV-Parameter (global, laut T41-Spezifikation) ---
const SAMPLE_RATE: int = 44100
const BIT_DEPTH: int = 16
const NUM_CHANNELS: int = 1
const MAX_AMPLITUDE: float = 0.4
const FADE_IN_DURATION: float = 0.005
const FADE_OUT_DURATION: float = 0.005

# --- Pfad zum Ausgabe-Ordner ---
const OUTPUT_DIR: String = "res://assets/audio/sfx/"


func _init() -> void:
	print("Generiere Platzhalter-Sounds...")
	
	# Sicherstellen, dass der Ausgabe-Ordner existiert
	var dir_error: Error = DirAccess.make_dir_recursive_absolute(OUTPUT_DIR)
	if dir_error != OK and dir_error != ERR_ALREADY_EXISTS:
		push_error("Fehler beim Erstellen des Ordners: " + OUTPUT_DIR)
		quit(1)
		return
	
	# Alle 9 Sounds generieren
	_generate_sfx_select()
	_generate_sfx_match()
	_generate_sfx_invalid()
	_generate_sfx_hint()
	_generate_sfx_shuffle()
	_generate_sfx_undo()
	_generate_sfx_win()
	_generate_sfx_lose()
	_generate_sfx_click()
	
	print("Fertig! 9 WAV-Dateien geschrieben nach " + OUTPUT_DIR)
	quit(0)


## Erzeugt einen Sinus-Ton mit gegebener Frequenz und Dauer.
func _generate_tone(frequency: float, duration: float) -> PackedByteArray:
	var samples: PackedFloat32Array = []
	var num_samples: int = int(duration * SAMPLE_RATE)
	
	for i in range(num_samples):
		var time: float = float(i) / SAMPLE_RATE
		var sample: float = sin(2.0 * PI * frequency * time) * MAX_AMPLITUDE
		
		# Ein-/Ausblendung gegen Knacken
		if time < FADE_IN_DURATION:
			sample *= time / FADE_IN_DURATION
		elif time > duration - FADE_OUT_DURATION:
			var fade_progress: float = (duration - time) / FADE_OUT_DURATION
			sample *= fade_progress
		
		samples.append(sample)
	
	return _samples_to_wav(samples)


## Erzeugt einen Rechteck-Ton (fuer sfx_invalid).
func _generate_square_tone(frequency: float, duration: float) -> PackedByteArray:
	var samples: PackedFloat32Array = []
	var num_samples: int = int(duration * SAMPLE_RATE)
	
	for i in range(num_samples):
		var time: float = float(i) / SAMPLE_RATE
		var phase: float = fmod(frequency * time, 1.0)
		var sample: float = MAX_AMPLITUDE if phase < 0.5 else -MAX_AMPLITUDE
		
		# Ein-/Ausblendung
		if time < FADE_IN_DURATION:
			sample *= time / FADE_IN_DURATION
		elif time > duration - FADE_OUT_DURATION:
			var fade_progress: float = (duration - time) / FADE_OUT_DURATION
			sample *= fade_progress
		
		samples.append(sample)
	
	return _samples_to_wav(samples)
## Erzeugt einen Sweep-Ton (Frequenz aendert sich linear).
func _generate_sweep_tone(start_frequency: float, end_frequency: float, duration: float) -> PackedByteArray:
	var samples: PackedFloat32Array = []
	var num_samples: int = int(duration * SAMPLE_RATE)
	
	for i in range(num_samples):
		var time: float = float(i) / SAMPLE_RATE
		var progress: float = time / duration
		
		# Lineare Interpolation der Frequenz
		var current_frequency: float = start_frequency + (end_frequency - start_frequency) * progress
		var sample: float = sin(2.0 * PI * current_frequency * time) * MAX_AMPLITUDE
		
		# Ein-/Ausblendung
		if time < FADE_IN_DURATION:
			sample *= time / FADE_IN_DURATION
		elif time > duration - FADE_OUT_DURATION:
			var fade_progress: float = (duration - time) / FADE_OUT_DURATION
			sample *= fade_progress
		
		samples.append(sample)
	
	return _samples_to_wav(samples)


## Erzeugt einen Arpeggio-Ton (mehrere Toene nacheinander).
func _generate_arpeggio(frequencies: Array[float], note_duration: float) -> PackedByteArray:
	var samples: PackedFloat32Array = []
	
	# Fuer jeden Ton im Arpeggio
	for frequency in frequencies:
		var num_samples: int = int(note_duration * SAMPLE_RATE)
		
		for i in range(num_samples):
			var time: float = float(i) / SAMPLE_RATE
			var sample: float = sin(2.0 * PI * frequency * time) * MAX_AMPLITUDE
			
			# Ein-/Ausblendung pro Ton
			if time < FADE_IN_DURATION:
				sample *= time / FADE_IN_DURATION
			elif time > note_duration - FADE_OUT_DURATION:
				var fade_progress: float = (note_duration - time) / FADE_OUT_DURATION
				sample *= fade_progress
			
			samples.append(sample)
	
	return _samples_to_wav(samples)


## Konvertiert ein Array von Float-Samples in ein WAV-Byte-Array.
func _samples_to_wav(samples: PackedFloat32Array) -> PackedByteArray:
	var num_samples: int = samples.size()
	var data_size: int = num_samples * NUM_CHANNELS * (BIT_DEPTH / 8)
	var file_size: int = 36 + data_size
	
	# WAV-Header aufbauen (44 Bytes)
	var header: PackedByteArray = []
	
	# "RIFF" Chunk
	header.append_array("RIFF".to_ascii_buffer())
	_append_int32(header, file_size - 8)
	header.append_array("WAVE".to_ascii_buffer())
	
	# "fmt " Sub-Chunk
	header.append_array("fmt ".to_ascii_buffer())
	_append_int32(header, 16)  # Chunk-Groesse (16 fuer PCM)
	_append_int16(header, 1)   # Audio-Format (1 = PCM)
	_append_int16(header, NUM_CHANNELS)
	_append_int32(header, SAMPLE_RATE)
	_append_int32(header, SAMPLE_RATE * NUM_CHANNELS * (BIT_DEPTH / 8))
	_append_int16(header, NUM_CHANNELS * (BIT_DEPTH / 8))
	_append_int16(header, BIT_DEPTH)
	
	# "data" Sub-Chunk
	header.append_array("data".to_ascii_buffer())
	_append_int32(header, data_size)
	
	# Audio-Daten (16-Bit PCM, little-endian)
	var audio_data: PackedByteArray = []
	for sample in samples:
		var int_sample: int = int(clamp(sample, -1.0, 1.0) * 32767.0)
		_append_int16(audio_data, int_sample)
	
	var wav_data: PackedByteArray = header
	wav_data.append_array(audio_data)
	
	return wav_data


## Haengt einen 32-Bit-Integer (little-endian) an ein Byte-Array an.
func _append_int32(buffer: PackedByteArray, value: int) -> void:
	buffer.append(value & 0xFF)
	buffer.append((value >> 8) & 0xFF)
	buffer.append((value >> 16) & 0xFF)
	buffer.append((value >> 24) & 0xFF)


## Haengt einen 16-Bit-Integer (little-endian) an ein Byte-Array an.
func _append_int16(buffer: PackedByteArray, value: int) -> void:
	buffer.append(value & 0xFF)
	buffer.append((value >> 8) & 0xFF)


## Schreibt die Samples in eine WAV-Datei.
func _write_wav(filename: String, data: PackedByteArray) -> void:
	var path: String = OUTPUT_DIR + filename
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	
	if file == null:
		push_error("Fehler beim Oeffnen der Datei: " + path)
		return
	
	file.store_buffer(data)
	file.close()
# --- Die 9 Sound-Generatoren (Namen und Toene laut docs/spec/04_datenmodelle.md) ---

func _generate_sfx_select() -> void:
	# 660 Hz, 0.08 s
	var data: PackedByteArray = _generate_tone(660.0, 0.08)
	_write_wav("sfx_select.wav", data)


func _generate_sfx_match() -> void:
	# 523 Hz dann 784 Hz, 0.25 s (zwei Toene nacheinander)
	var samples: PackedFloat32Array = []
	
	# Erster Ton: 523 Hz fuer 0.125 s
	var tone1_samples: int = int(0.125 * SAMPLE_RATE)
	for i in range(tone1_samples):
		var time: float = float(i) / SAMPLE_RATE
		var sample: float = sin(2.0 * PI * 523.0 * time) * MAX_AMPLITUDE
		
		if time < FADE_IN_DURATION:
			sample *= time / FADE_IN_DURATION
		elif time > 0.125 - FADE_OUT_DURATION:
			var fade_progress: float = (0.125 - time) / FADE_OUT_DURATION
			sample *= fade_progress
		
		samples.append(sample)
	
	# Zweiter Ton: 784 Hz fuer 0.125 s
	var tone2_samples: int = int(0.125 * SAMPLE_RATE)
	for i in range(tone2_samples):
		var time: float = float(i) / SAMPLE_RATE
		var sample: float = sin(2.0 * PI * 784.0 * time) * MAX_AMPLITUDE
		
		if time < FADE_IN_DURATION:
			sample *= time / FADE_IN_DURATION
		elif time > 0.125 - FADE_OUT_DURATION:
			var fade_progress: float = (0.125 - time) / FADE_OUT_DURATION
			sample *= fade_progress
		
		samples.append(sample)
	
	var data: PackedByteArray = _samples_to_wav(samples)
	_write_wav("sfx_match.wav", data)


func _generate_sfx_invalid() -> void:
	# 180 Hz Rechteck, 0.2 s
	var data: PackedByteArray = _generate_square_tone(180.0, 0.2)
	_write_wav("sfx_invalid.wav", data)


func _generate_sfx_hint() -> void:
	# 880 Hz, 2x 0.12 s (zwei kurze Toene mit Pause dazwischen)
	var samples: PackedFloat32Array = []
	
	# Erster Ton: 880 Hz fuer 0.12 s
	var tone_samples: int = int(0.12 * SAMPLE_RATE)
	for i in range(tone_samples):
		var time: float = float(i) / SAMPLE_RATE
		var sample: float = sin(2.0 * PI * 880.0 * time) * MAX_AMPLITUDE
		
		if time < FADE_IN_DURATION:
			sample *= time / FADE_IN_DURATION
		elif time > 0.12 - FADE_OUT_DURATION:
			var fade_progress: float = (0.12 - time) / FADE_OUT_DURATION
			sample *= fade_progress
		
		samples.append(sample)
	
	# Kurze Pause (0.03 s Stille)
	for i in range(int(0.03 * SAMPLE_RATE)):
		samples.append(0.0)
	
	# Zweiter Ton: 880 Hz fuer 0.12 s
	for i in range(tone_samples):
		var time: float = float(i) / SAMPLE_RATE
		var sample: float = sin(2.0 * PI * 880.0 * time) * MAX_AMPLITUDE
		
		if time < FADE_IN_DURATION:
			sample *= time / FADE_IN_DURATION
		elif time > 0.12 - FADE_OUT_DURATION:
			var fade_progress: float = (0.12 - time) / FADE_OUT_DURATION
			sample *= fade_progress
		
		samples.append(sample)
	
	var data: PackedByteArray = _samples_to_wav(samples)
	_write_wav("sfx_hint.wav", data)


func _generate_sfx_shuffle() -> void:
	# Sweep 300 auf 600 Hz, 0.4 s
	var data: PackedByteArray = _generate_sweep_tone(300.0, 600.0, 0.4)
	_write_wav("sfx_shuffle.wav", data)


func _generate_sfx_undo() -> void:
	# Sweep 600 auf 400 Hz, 0.2 s
	var data: PackedByteArray = _generate_sweep_tone(600.0, 400.0, 0.2)
	_write_wav("sfx_undo.wav", data)


func _generate_sfx_win() -> void:
	# Arpeggio C-E-G-C (C5=523 Hz, E5=659 Hz, G5=784 Hz, C6=1047 Hz), 0.8 s
	var frequencies: Array[float] = [523.0, 659.0, 784.0, 1047.0]
	var note_duration: float = 0.2  # 4 Toene * 0.2 s = 0.8 s
	var data: PackedByteArray = _generate_arpeggio(frequencies, note_duration)
	_write_wav("sfx_win.wav", data)


func _generate_sfx_lose() -> void:
	# Sweep 400 auf 200 Hz, 0.6 s
	var data: PackedByteArray = _generate_sweep_tone(400.0, 200.0, 0.6)
	_write_wav("sfx_lose.wav", data)


func _generate_sfx_click() -> void:
	# 1000 Hz, 0.03 s
	var data: PackedByteArray = _generate_tone(1000.0, 0.03)
	_write_wav("sfx_click.wav", data)
