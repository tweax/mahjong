## move_history.gd
##
## Zweck: Die Zug-Historie: Sie merkt sich,
##        welche Steinpaare der Spieler bereits abgeraeumt hat, damit
##        das Spiel jeden Zug wieder zurueckdrehen (Undo) kann.
## Zusammenspiel: Wird spaeter von GameSession (T19/T20) benutzt: Nach
##        Board.remove_pair(a, b) kommt verlauf.push(a, b); bei Undo holt
##        verlauf.pop() das letzte Paar und Board.restore_pair(a, b) setzt
##        es zurueck. Enthält keine Nodes und keine Autoloads, nur Daten.
## Wo ändere ich was?:
##   - Wie viele Züge gemerkt werden sollen: aktuell UNBEGRENZT (die
##     Liste waechst nur, so lange Zuege kommen). Ein Limit als eigene
##     Konstante ist hier zu ergaenzen - vorher die Tests anpassen.
##   - Was bei einem Zug gespeichert wird: push() unten (aktuell genau
##     die zwei Steine des Paares).
## Lernhinweise:
##   - Ein Array kann als STAPEL benutzt werden: push() haengt ganz
##     oben dran, pop_back() nimmt das oberste Element wieder weg
##     ("last in, first out"). So merkt sich die Liste automatisch die
##     Zug-Reihenfolge zurueck.
class_name MoveHistory
extends RefCounted

## Alle Zuege des Spiels, oldest first (aelterester Zug zuerst).
## Jeder Eintrag ist ein Array [stein_a, stein_b] mit zwei Tile-Objekten.
var _zuege: Array = []


## Merkt einen Zug (ein abgeraeumtes Paar) in der Historie.
## Der Zug wird HINTERGHANGT, damit pop() spaeter zuerst den zuletzt
## gemerkten Zug zurueckgibt (Stapel-Prinzip fuer Undo).
## [param stein_a] Der erste Stein des abgeraeumten Paares.
## [param stein_b] Der zweite Stein des abgeraeumten Paares.
func push(stein_a: Tile, stein_b: Tile) -> void:
	_zuege.append([stein_a, stein_b])


## Holt den zuletzt gemerkten Zug aus der Historie und entfernt ihn.
## Warum remove und nicht nur lesen: Ein Zug soll nur EINMAL zurueck-
## gedreht werden. Sonst koennte man denselben Zug doppelt zurueckholen
## und das Brett endinge in einem Zustand, den es nie gab.
## Rueckgabe: Das Paar als Array [stein_a, stein_b], oder ein LEERES
##          Array, wenn die Historie leer ist (kein Absturz, kein null).
func pop() -> Array:
	# Sonderfall zuerst (Guard Clause): leer ist leer.
	if _zuege.is_empty():
		return []
	# pop_back() entfernt das letzte Element und gibt es zurueck.
	return _zuege.pop_back()


## Ist die Historie leer (es gibt noch keinen Zug zum Zurueckdrehen)?
## Rueckgabe: true, wenn kein Zug gemerkt ist.
func is_empty() -> bool:
	return _zuege.is_empty()


## Wie viele Zuege sind gemerkt?
## Rueckgabe: Die Anzahl der Zuege in der Historie.
func size() -> int:
	return _zuege.size()


## Leert die komplette Historie (alle Zuege sind weg).
## Wann benutzt: z. B. wenn ein neues Spiel startet - der alte Spiel-
## stand darf nicht mit zurueckgedreht werden.
func clear() -> void:
	_zuege.clear()