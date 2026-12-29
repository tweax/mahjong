## sound_names.gd
##
## Zweck: Die Namen aller Sounds des Spiels als Konstanten (Aufgabe T40).
##        Wer einen Sound abspielen will, schreibt hier den Namen nur ein
##        einmal richtig - Tippfehler werden so unmöglich, und man sieht
##        auf einen Blick, welche Sounds es gibt.
## Zusammenspiel: Wird vom AudioManager (autoload/audio_manager.gd) und von
##        allen Aufrufern benutzt, z. B. dem GameController
##        (scripts/game/game_controller.gd):
##        AudioManager.play_sfx(SoundNames.SFX_MATCH).
##        Die Namen passen zu den Dateien assets/audio/sfx/<name>.wav
##        (Liste in docs/spec/04_datenmodelle.md, Dateien kommen mit T41).
## Wo ändere ich was?:
##   - Einen neuen Sound ergänzen: hier eine neue Konstante nach dem Muster
##     anlegen UND die passende WAV-Datei in assets/audio/sfx/ ablegen.
##   - Die Liste der Sounds und ihre Töne (Doku):
##     docs/spec/04_datenmodelle.md, Abschnitt "Sound-Liste".
## Lernhinweise:
##   - Ein StringName ist wie ein Text, aber intern einmal gespeichert und
##     danach sehr schnell zu vergleichen. Godot benutzt StringName für
##     Signale und Buss-Namen (hier: &"sfx_match").
class_name SoundNames
extends RefCounted

# --- Effekt-Sounds (Dateien: assets/audio/sfx/<name>.wav) ---

## Ein Stein wurde gewählt.
const SFX_SELECT: StringName = &"sfx_select"

## Ein passendes Paar wurde entfernt.
const SFX_MATCH: StringName = &"sfx_match"

## Ungültiger Zug (Steine passen nicht zusammen).
const SFX_INVALID: StringName = &"sfx_invalid"

## Ein Hinweis wurde gezeigt.
const SFX_HINT: StringName = &"sfx_hint"

## Das Brett wurde gemischt.
const SFX_SHUFFLE: StringName = &"sfx_shuffle"

## Ein Zug wurde zurückgenommen (Undo).
const SFX_UNDO: StringName = &"sfx_undo"

## Sieg: alle Steine vom Brett geräumt.
const SFX_WIN: StringName = &"sfx_win"

## Festfahren: keine Züge mehr möglich.
const SFX_LOSE: StringName = &"sfx_lose"

## Klick auf einen Knopf in einem Menü (Aufrufer kommen mit T43/T44).
const SFX_CLICK: StringName = &"sfx_click"