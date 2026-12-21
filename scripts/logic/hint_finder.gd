## hint_finder.gd
##
## Zweck: Die Hinweis-Logik des Spiels. Sie beantwortet zwei Fragen:
##        1. Welche Paare koennten gerade gelegt werden? (alle moeglichen
##           Paare unter den freien Steinen)
##        2. Gibt esueberhaupt noch einen Zug? (fuer die Erkennung, ob
##           das Spiel festgefahren ist)
## Zusammenspiel: Wird spaeter von der Spiel-Session (T19/T20) aufgerufen,
##        die den Hinweis anzeige (T34) und das Spielende erkennt (T20).
##        Benutzt das Brett (Board, T14) fuer die frei-Regel und
##        TileKinds/MatchRules (T09/T10) fuer die Match-Gruppe.
##        Enthält keine Nodes und keine Autoloads, nur reine Logik.
## Wo änderst du was?:
##   - Der Regel "welche Steine frei sind": scripts/logic/board.gd
##     (is_tile_free). Diese Datei vertraut der Antwort des Bretts.
##   - Der Paarungs-Regel: scripts/logic/match_rules.gd. Diese Datei
##     holt die Antwort dort nur ein (TileKinds.match_group).
##   - Der Auswahl des Zufalls-Paares: unten in find_hint().
## Lernhinweise:
##   - Ein Dictionary kann auch Listen als Werte speichern. Hier:
##     Match-Gruppe (StringName) -> Liste der freien Steine (Array[Tile]).
##     Achtung Godot-Eigenschaft: Verschachtelte TYPISierte Sammlungen
##     wie Dictionary[StringName, Array[Tile]] sind nicht erlaubt -
##     deshalb ist das Dictionary hier ohne Typangaben.
##   - "static func" ist eine Funktions-Klasse ohne Objekt: Man ruft sie
##     direkt auf (HintFinder.find_all_pairs(board)), ohne .new() zu
##     erzeugen. Gut fuer Regeln, die keinen Zustand besitzen.
class_name HintFinder
extends RefCounted


## Findet ALLE Paare, die der Spieler gerade legen koennte.
## Vorgehen in drei Schritten:
##   1. vom Brett alle freien (anklickbaren) Steine holen,
##   2. diese Steine nach Match-Gruppe gruppieren (bamboo_1 fuer sich,
##      alle Blumen zusammen, alle Jahreszeiten zusammen),
##   3. in jeder Gruppe alle Kombinationen von zwei Steinen bilden.
## Ein Paar kommt dabei nur einmal vor (nicht auch in umgekehrter
## Reihenfolge). Steine ohne Art (nur vorbereitete Positionen) und
## blockierte oder entfernte Steine werden nicht beruecksichtigt.
## [param board] Das Brett mit den aktuellen Steinen.
## Rueckgabe: Liste von Paaren, jedes Paar ist [Stein a, Stein b].
##            Leere Liste, wenn es kein moegliches Paar gibt.
static func find_all_pairs(board: Board) -> Array[Array]:
	# Schritt 1: Nur freie Steine sind Kandidaten (Regel aus T14).
	var freie_steine: Array[Tile] = board.get_free_tiles()
	# Schritt 2: Nach Match-Gruppe gruppieren, z. B. "flower" -> [Blume 1, Blume 3].
	var gruppen: Dictionary = _gruppe_nach_matchgruppe(freie_steine)
	# Schritt 3: In jeder Gruppe alle Zweier-Kombinationen bilden.
	var paare: Array[Array] = []
	for gruppen_name in gruppen:
		var gruppe: Array[Tile] = gruppen[gruppen_name]
		var kombinationen: Array[Array] = _alle_kombinationen(gruppe)
		paare.append_array(kombinationen)
	return paare


## Faellt einen Zufalls-Hinweis: ein zufaellig ausgewaehltes moegliches Paar.
## Diese Funktion benutzt spaeter der Hinweis-Button (T34), um dem Spieler
## EIN Paar zu zeigen. Mit einem uebergebenen RandomNumberGenerator bleibt
## das Ergebnis bei gleichem Seed reproduzierbar (wichtig fuer Tests).
## [param board] Das Brett mit den aktuellen Steinen.
## [param rng] Der Zufalls-Generator fuer die Auswahl.
## Rueckgabe: [Stein a, Stein b] oder ein leeres Array, wenn es kein
##            moegliches Paar gibt.
static func find_hint(board: Board, rng: RandomNumberGenerator) -> Array:
	# Schritt 1: Alle moeglichen Paare sammeln.
	var paare: Array[Array] = find_all_pairs(board)
	# Sonderfall frueh behandeln (Guard Clause): kein Paar = kein Hinweis.
	if paare.is_empty():
		return []
	# Schritt 2: Zufaellig EIN Paar auswaehlen. randi_range liefert eine
	# ganze Zahl zwischen 0 und (Anzahl - 1), also einen gueltigen
	# Listen-Index.
	var zufalls_index: int = rng.randi_range(0, paare.size() - 1)
	return paare[zufalls_index]


## Prueft, ob ueberhaupt noch ein Zug moeglich ist (irgendein freies Paar).
## Diese Funktion benutzt spaeter die Session (T20), um "festgefahren"
## (STUCK) vom "gewonnen" (WON) zu unterscheiden.
## [param board] Das Brett mit den aktuellen Steinen.
## Rueckgabe: true, wenn mindestens ein Paar gelegt werden kann.
static func has_move(board: Board) -> bool:
	var paare: Array[Array] = find_all_pairs(board)
	return not paare.is_empty()


## Sortiert die uebergebenen Steine in eine Liste pro Match-Gruppe.
## Beispiel: [bamboo_1, flower_2, bamboo_2, flower_4] wird zu
## {"bamboo_1": [bamboo_1, bamboo_2], "flower": [flower_2, flower_4]}.
## Hinweis: Blumen haben alle die Gruppe "flower", Jahreszeiten alle
## "season" (Regel aus TileKinds.match_group). Steine OHNE Art werden
## uebersprungen: Das sind nur vorbereitete Positionen, keine echten
## Spielsteine - zwei leere Steine duerfen sich nicht "matchen"
## (siehe auch MatchRules.tiles_match).
## [param steine] Die Steine, die einsortiert werden sollen.
## Rueckgabe: Dictionary von Gruppen-Name -> Liste der Steine.
static func _gruppe_nach_matchgruppe(steine: Array[Tile]) -> Dictionary:
	var gruppen: Dictionary = {}
	for tile in steine:
		# Sonderfall frueh behandeln: Ohne Art kann kein Paar entstehen.
		if tile.kind == &"":
			continue
		var gruppen_name: StringName = TileKinds.match_group(tile.kind)
		# Schritt 1: Fuer eine neue Gruppe zuerst eine leere Liste anlegen.
		if not gruppen.has(gruppen_name):
			var neue_liste: Array[Tile] = []
			gruppen[gruppen_name] = neue_liste
		# Schritt 2: Den Stein an seine Gruppe anhaengen.
		var gruppe: Array[Tile] = gruppen[gruppen_name]
		gruppe.append(tile)
	return gruppen


## Bildet aus einer Gruppe von Steinen alle Zweier-Kombinationen,
## jedes Paar nur einmal und nicht in umgekehrter Reihenfolge.
## Beispiel: 4 gleiche Steine ergeben (4 * 3) / 2 = 6 Paare.
## Die doppelte Schleife startet die innere Schleife immer um eins hinter
## der aeusseren: So vergleicht jeder Stein nur mit den Steinen NACH ihm.
## [param gruppe] Die Steine einer Match-Gruppe (mindestens einer).
## Rueckgabe: Liste von Paaren, jedes Paar ist [Stein a, Stein b].
static func _alle_kombinationen(gruppe: Array[Tile]) -> Array[Array]:
	var kombinationen: Array[Array] = []
	for index_a in range(gruppe.size()):
		for index_b in range(index_a + 1, gruppe.size()):
			var paar: Array = [gruppe[index_a], gruppe[index_b]]
			kombinationen.append(paar)
	return kombinationen