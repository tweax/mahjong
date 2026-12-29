## test_audio_manager.gd
##
## Prueft, dass alle 9 Effekt-Sounds (WAV-Dateien) im Projekt existieren
## und die SoundNames-Konstanten korrekt definiert sind.
extends TestBase

const SoundNames = preload("res://scripts/audio/sound_names.gd")


func test_sound_names_konstanten_sind_definiert() -> void:
	# Pruefe, dass alle 9 Sound-Konstanten in SoundNames definiert sind
	assert_eq(SoundNames.SFX_SELECT, "sfx_select", "SFX_SELECT Konstante")
	assert_eq(SoundNames.SFX_MATCH, "sfx_match", "SFX_MATCH Konstante")
	assert_eq(SoundNames.SFX_INVALID, "sfx_invalid", "SFX_INVALID Konstante")
	assert_eq(SoundNames.SFX_HINT, "sfx_hint", "SFX_HINT Konstante")
	assert_eq(SoundNames.SFX_SHUFFLE, "sfx_shuffle", "SFX_SHUFFLE Konstante")
	assert_eq(SoundNames.SFX_UNDO, "sfx_undo", "SFX_UNDO Konstante")
	assert_eq(SoundNames.SFX_WIN, "sfx_win", "SFX_WIN Konstante")
	assert_eq(SoundNames.SFX_LOSE, "sfx_lose", "SFX_LOSE Konstante")
	assert_eq(SoundNames.SFX_CLICK, "sfx_click", "SFX_CLICK Konstante")


func test_alle_nine_sound_dateien_existieren() -> void:
	# Pruefe, dass alle 9 WAV-Dateien im Projekt existieren
	var sound_names: Array[String] = [
		SoundNames.SFX_SELECT,
		SoundNames.SFX_MATCH,
		SoundNames.SFX_INVALID,
		SoundNames.SFX_HINT,
		SoundNames.SFX_SHUFFLE,
		SoundNames.SFX_UNDO,
		SoundNames.SFX_WIN,
		SoundNames.SFX_LOSE,
		SoundNames.SFX_CLICK,
	]
	
	for sound_name in sound_names:
		var path: String = "res://assets/audio/sfx/" + sound_name + ".wav"
		assert_true(FileAccess.file_exists(path), "Sound-Datei fehlt: " + path)


func test_sound_dateien_sind_nicht_leer() -> void:
	# Pruefe, dass die WAV-Dateien eine groesse > 0 haben
	var sound_names: Array[String] = [
		SoundNames.SFX_SELECT,
		SoundNames.SFX_MATCH,
		SoundNames.SFX_INVALID,
		SoundNames.SFX_HINT,
		SoundNames.SFX_SHUFFLE,
		SoundNames.SFX_UNDO,
		SoundNames.SFX_WIN,
		SoundNames.SFX_LOSE,
		SoundNames.SFX_CLICK,
	]
	
	for sound_name in sound_names:
		var path: String = "res://assets/audio/sfx/" + sound_name + ".wav"
		var file := FileAccess.open(path, FileAccess.READ)
		assert_true(file != null, "Datei konnte nicht geoeffnet werden: " + path)
		
		if file:
			var size: int = file.get_length()
			assert_true(size > 0, "Datei ist leer: " + path)
			file.close()