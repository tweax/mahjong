## game_log.gd
##
## Zweck: Einheitliche Ausgabe von Meldungen waehrend des Spiels (Loggen).
##        Alle Meldungen laufen ueber diese Datei, damit sie immer gleich
##        aussehen ([INFO], [WARN], [ERROR]) und spaeter an einem Ort
##        geaendert werden koennen.
## Zusammenspiel: Ist ein Autoload und steht im ganzen Spiel unter dem Namen
##        "GameLog" zur Verfuegung, zum Beispiel: GameLog.info("Spiel gestartet").
##        Nutzt keine anderen Projekt-Dateien und braucht keine Szene.
## Wo aendere ich was?:
##   - Text-Präfixe der Meldungen ändern: Konstanten PREFIX_INFO, PREFIX_WARN
##     und PREFIX_ERROR oben in dieser Datei.
##   - Eine neue Stufe (z. B. DEBUG) ergänzen: hier eine neue Konstante und
##     eine neue Funktion nach dem Muster der vorhandenen anlegen.
## Lernhinweise:
##   - Ein Autoload ist ein Skript, das beim Spielstart einmalig geladen wird
##     und im ganzen Spiel unter seinem Namen verfügbar ist (hier: "GameLog").
##   - "extends Node": Autoload-Skripte müssen von Node erben. Godot erzeugt
##     aus dem Skript automatisch einen Node und hängt ihn an das Spiel.
extends Node

## Die Präfixe stehen vor jeder Meldung, damit man in der Konsole sofort
## sieht, wie wichtig die Meldung ist. Änderung hier wirkt überall.
const PREFIX_INFO: String = "[INFO] "
const PREFIX_WARN: String = "[WARN] "
const PREFIX_ERROR: String = "[ERROR] "


## Gibt eine normale Info-Meldung in die Konsole aus.
## Info-Meldungen sind harmlose Hinweise, z. B. "Runde gestartet".
## [param message] Der Meldungs-Text (ohne Präfix, der wird automatisch davor gesetzt).
func info(message: String) -> void:
	print(PREFIX_INFO + message)


## Gibt eine Warnung aus (erscheint als WARNUNG in der Konsole).
## Warnungen sind mögliche Probleme, die das Spiel aber nicht stoppen,
## z. B. "Theme-Datei fehlend, Standard-theme wird benutzt".
## [param message] Der Meldungs-Text (ohne Präfix).
func warn(message: String) -> void:
	push_warning(PREFIX_WARN + message)


## Gibt eine Fehlermeldung aus (erscheint als FEHLER in der Konsole).
## Fehler sind echte Störungen, z. B. "Layout-Datei konnte nicht geladen
## werden". Der Fehler stoppt das Spiel NICHT automatisch, er wird nur
## deutlich gemeldet.
## [param message] Der Meldungs-Text (ohne Präfix).
func error(message: String) -> void:
	push_error(PREFIX_ERROR + message)