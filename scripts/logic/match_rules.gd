## match_rules.gd
##
## Zweck: Die Paarungs-Regel des Spiels: Wann dürfen zwei Steine
##        zusammen als Paar abgeräumt werden? Kurzfassung: Zwei Steine
##        passen zusammen, wenn ihre Match-Gruppen gleich sind.
## Zusammenspiel: Wird spaeter von der Spiel-Session (T19) und vom
##        Hinweis-Code (T17, HintFinder) aufgerufen. Die Regel baut auf
##        TileKinds.match_group() auf und kennt keine Nodes und keine
##        Autoloads, nur reine Logik.
## Wo ändere ich was?:
##   - Die Paarungs-Regel selbst: unten in tiles_match().
##   - Welche Arten zusammengehören (z. B. Blumen-Gruppe): das steht in
##     scripts/logic/tile_kinds.gd (match_group). Diese Datei fragt die
##     Antwort dort nur ab, sie entscheidet nichts selbst.
##   - Neue Sonderregeln (z. B. "Drachen passen auch untereinander"):
##     hier in tiles_match() als zusätzliche Bedingung einbauen und
##     zuerst den Test in tests/test_match_rules.gd anpassen.
## Lernhinweise:
##   - In GDScript vergleicht "==" zwei Objekte (wie Tile) über ihre
##     Identität: true nur, wenn es WIRKLICH dasselbe Objekt ist.
##     Genau das brauchen wir für die Regel "ein Stein ist nie sein
##     eigenes Paar".
class_name MatchRules
extends RefCounted


## Prüft, ob zwei Steine ein Paar bilden.
## Regel in einfachem Deutsch:
##   1. Es müssen zwei VERSCHIEDENE Steine sein. Ein und derselbe Stein
##      kann kein Paar mit sich selbst bilden.
##   2. Beide Steine müssen eine Art haben (kein leerer Stein).
##   3. Ihre Match-Gruppen müssen gleich sein. Das bedeutet:
##      - Normale Arten (z. B. bamboo_3) passen nur gegen die SELBE Art.
##      - Alle Blumen (flower_1 bis flower_4) passen gegen JEDE Blume.
##      - Alle Jahreszeiten (season_1 bis season_4) passen gegen JEDE
##        Jahreszeit.
##      - Blume und Jahreszeit sind verschiedene Gruppen: nie ein Paar.
## [param a] Der erste Stein.
## [param b] Der zweite Stein.
## Rückgabe: true, wenn die beiden Steine ein Paar bilden.
static func tiles_match(a: Tile, b: Tile) -> bool:
	# Schritt 1: Ist es ein und derselbe Stein? Dann kein Paar.
	# Beispiel: Der Spieler klickt denselben Stein zweimal an. Das ist
	# keine Paar-Bildung, sondern nur Auswahl und wieder Abwahl.
	if a == b:
		return false

	# Schritt 2: Fehlt einem Stein die Art, kann kein Paar entstehen.
	# Steine ohne Art sind nur vorbereitete Positionen (siehe tile.gd);
	# zwei leere Steine duerfen sich nicht versehentlich "matchen".
	var hat_art_a: bool = a.kind != &""
	var hat_art_b: bool = b.kind != &""
	var fehlt_eine_art: bool = not hat_art_a or not hat_art_b
	if fehlt_eine_art:
		return false

	# Schritt 3: Die Match-Gruppe entscheidet. TileKinds.match_group()
	# liefert bei Blumen immer &"flower", bei Jahreszeiten immer
	# &"season", bei allen anderen Arten die Art selbst.
	# Beispiel: flower_1 und flower_4 -> beide Gruppe "flower" -> Paar.
	# Beispiel: character_3 und character_4 -> unterschiedliche Gruppen.
	var gruppe_a: StringName = TileKinds.match_group(a.kind)
	var gruppe_b: StringName = TileKinds.match_group(b.kind)
	var sind_gleiche_gruppen: bool = gruppe_a == gruppe_b
	return sind_gleiche_gruppen