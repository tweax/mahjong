## game_events.gd
##
## Zweck: Ein sogenannter "Signal-Bus". Hier stehen nur Signale (Benachrichtigungen)
##        über wichtige Spielereignisse. Andere Teile des Spiels können sich
##        an diesen Ereignissen "anmelden" und reagieren, ohne dass das Spiel
##        sie persönlich kennt. Spätere Erweiterungen (Statistik, Steam) müssen
##        deshalb nichts am Spielcode ändern: sie hören einfach auf diese Signale.
## Zusammenspiel: Ist ein Autoload und steht im ganzen Spiel unter dem Namen
##        "GameEvents" zur Verfügung. Wer senden will, schreibt
##        "GameEvents.game_started.emit(...)". Wer reagieren will, verbindet
##        eine Funktion, zum Beispiel "GameEvents.game_finished.connect(meine_funktion)".
##        Diese Datei enthält absichtlich KEINE Logik, nur die Signal-Deklaration.
## Wo ändere ich was?:
##   - Neues Spielereignis ergänzen (z. B. "Hinweis benutzt"): unten ein neues
##     "signal ..." nach dem Muster der vorhandenen Zeilen anlegen.
##   - Sender oder Empfänger suchen: im Projekt nach dem Signal-Namen suchen.
## Lernhinweise:
##   - Ein Signal ist eine Godot-Benachrichtigung: "Etwas ist passiert!".
##     Empfänger melden ihre Funktion an und werden aufgerufen, wenn das
##     Signal ausgelöst wird (emit). So bleiben Programme lose verbunden.
##   - "signal name(parameter: Typ)" deklariert ein Signal mit festen
##     Parametern. Wer verbunden ist, muss eine Funktion mit diesen
##     Parametern haben.
extends Node

## Dieses Signal wird ausgelöst, wenn ein neues Spiel beginnt.
## [param layout_id] Die ID des Layouts, z. B. "turtle".
## [param theme_id] Die ID des Themes, z. B. "Standard".
signal game_started(layout_id: String, theme_id: String)

## Dieses Signal wird ausgelöst, wenn ein Spiel endet (gewonnen oder verloren).
## [param result] Die Spielergebnis-Daten als Dictionary (Tabelle aus
##        Schlüssel und Wert), z. B. {"won": true, "duration_seconds": 120}.
##        Welche Schlüssel enthalten sind, legt die Spielende-Logik fest.
signal game_finished(result: Dictionary)