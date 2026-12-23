## session_counters.gd
##
## Zweck: T20 - Die Zaehler einer laufenden Partie, sauber
##        ausgelagert aus GameSession: Hinweise, Undos, Misch-
##        durchgaenge, gespielte Zeit (in Sekunden) und die Zahl
##        der entfernten Paare. Sie fliessen spaeter ins Ergebnis-
##        Dictionary (Dokument 04) und in die Statistik.
## Zusammenspiel: GameSession (scripts/logic/game_session.gd)
##        besitzt genau eine SessionCounters-Instanz ("zaehler")
##        und erhoeht sie an den richtigen Stellen (Pair entfernt,
##        Hinweis, Undo, Mischen, tick() in Zustand PLAYING).
##        Die Zaehler sind reiner Zaehlkram: keine Nodes, keine
##        Autoloads, kein Godot-Engine-Zustand -> extends RefCounted
##        (Projekt-Konvention fuer die Schicht "Logik", Dokument 05).
## Wo aendere ich was?:
##   - Neuer Zaehler (z. B. fuer eine Auszeichnung): hier eine
##     Variable + Reset-Eintrag ergaenzen und in GameSession hoch-
##     zaehlen; das Ergebnis-Dictionary in Dokument 04 anpassen.
##   - Zeitrechnung anders (z. B. ganze Sekunden): hier in tick()
##     und/oder in SessionCounters.elapsed_seconds anpassen.
## Lernhinweise:
##   - "extends RefCounted": Diese Klasse ist ein leve Objekt
##     ohne Szene. RefCounted-Objekte werden automatisch freige-
##     geben, sobald keine Variable mehr darauf zeigt (Referenz-
##     zaehlung) - daher kein queue_free() wie bei Nodes.
##   - reset(): Setzt alle Zaehler auf den Startwert zurueck.
##     GameSession ruft es in start() auf, damit die naechste
##     Partie bei 0 steht.
class_name SessionCounters
extends RefCounted

## Anzahl angeforderter Hinweise. "Alle Paare zeigen" zaehlt
## als EIN Hinweis (Akzeptanzkriterium T20).
var hints: int = 0

## Anzahl zurueckgenommener Zuege (Undo).
var undos: int = 0

## Anzahl ausgefuehrter Mischvorgaenge.
var shuffles: int = 0

## Gespielte Zeit in Sekunden; nur im Zustand PLAYING hochgezaehlt
## (siehe: von GameSession.tick(delta) hochgezaehlt).
var elapsed_seconds: float = 0.0

## Anzahl der vom Brett verschwundenen Paare.
var pairs_removed: int = 0


## Setzt alle Zaehler auf 0 zurueck (Partie-Start).
func reset() -> void:
	hints = 0
	undos = 0
	shuffles = 0
	elapsed_seconds = 0.0
	pairs_removed = 0