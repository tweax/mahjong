## shuffler.gd
##
## Zweck: Verteilt die VERBLEIBENDEN Steine eines lauwarmen bis
##        festgefahrenen Spielstands neu, damit das Brett wieder
##        loesbar ist. Der Kniff: Es wird nicht einfach wild gemischt,
##        sondern das Rueckwaerts-Verfahren aus BoardGenerator (T15)
##        wird nur auf die verbleibenden Positionen angewendet - dadurch
##        ist die Loesbarkeit danach GARANTIERT.
## Zusammenspiel: Benutzt BoardGenerator.assign_kinds() (T15) fuer die
##        garantierte Verteilung, TileKinds.match_group() (T09) fuer die
##        Paar-Bildung (zwei gleiche Steine, zwei Blumen oder zwei
##        Jahreszeiten bilden ein Paar, siehe MatchRules T10) und
##        Board (T14) fuer die Steine selbst. Keine Nodes, keine
##        Autoloads, nur reine Logik.
## Wo änderst du was?:
##   - Wie Paare aus den verbleibenden Steinen gebildet werden:
##     _paare_bilden() unten. ZUERST die Tests in
##     tests/test_shuffler.gd anpassen!
##   - Wie oft versucht wird: GameConfig.GENERATOR_MAX_ATTEMPTS in
##     scripts/config/game_config.gd (diese Datei kennt die Zahl nicht
##     selbst).
## Lernhinweise:
##   - Warum ueberhaupt ein "Mini-Brett"? assign_kinds() arbeitet auf
##     einem VOLLEN Brett: Es prueft am Anfang die Steinanzahl und
##     setzt am Ende ALLE removed-Marken zurueck. Bereits entfernte
##     Steine duerfen beim Mischen aber nicht beruehrt werden. Deshalb
##     wird fuer die Verteilung ein Brett nur aus den verbleibenden
##     Positionen gebaut und das Ergebnis erst danach zurueckkopiert.
##   - Fisher-Yates-Mischen (_mische_mit_rng): Array.shuffle() in
##     Godot 4.8 benutzt den GLOBALEN Zufalls-Seed und ist damit nicht
##     reproduzierbar. Ein selbst gemischter Fisher-Yates-Schritt, der
##     nur den uebergebenen seeded Generator nutzt, ist es dagegen.
class_name Shuffler
extends RefCounted


## Mischt die verbleibenden Steine des Bretts neu, sodass das Restbrett
## danach garantiert komplett abgeraeumt werden kann. Die bereits
## entfernten Steine bleiben UNVERAENDERT (weder Art noch removed-Marke).
## Ablauf:
##   1. Die liegenden (nicht entfernten) Steine sammeln.
##   2. Davon nach Match-Gruppe Paare bilden (gleiche Art ODER zwei
##      Blumen ODER zwei Jahreszeiten - genau die Regel aus T10).
##   3. Auf einem Mini-Brett mit nur den verbleibenden Positionen
##      verteilt BoardGenerator.assign_kinds() (T15) diese Paare
##      garantiert loesbar. Scheitert der seltene Rueckwaerts-Bau,
##      wird mit neu gemischten Paaren wiederholt (hoechstens
##      GameConfig.GENERATOR_MAX_ATTEMPTS Mal).
##   4. Erst bei Erfolg werden Arten und Loesung zurueck auf die
##      echten Steine kopiert. BoardGenerator.last_solution verweist
##      danach auf die ECHTEN Steine und loest das Restbrett vollstaendig.
## [param board] Das laufende Spielbrett (T14).
## [param rng] Seeded Zufallszahlen-Generator fuer die Zufallsauswahl;
##        derselbe Seed ergibt immer dasselbe gemischte Brett.
## Rueckgabe: false, wenn weniger als zwei Steine uebrig sind, wenn die
##        liegenden Steine nicht komplett zu Paaren gebildet werden
##        koennen (z. B. eine Gruppe mit ungerader Anzahl), oder wenn
##        alle Verteilungsversuche scheitern. In allen Fehlerfaellen
##        bleibt das Brett UNVERAENDERT.
static func shuffle(board: Board, rng: RandomNumberGenerator) -> bool:
	# Schritt 0: Die liegenden Steine sammeln. Entfernte Steine bleiben
	# hier aussen vor und werden spaeter auch nie angefasst.
	var liegende_steine: Array[Tile] = []
	for tile in board.tiles:
		if not tile.removed:
			liegende_steine.append(tile)

	# Schritt 1: Spec: false, wenn weniger als zwei Steine uebrig sind.
	# Es wurde noch nichts am Brett geaendert, also ist nichts
	# zurueckzusetzen.
	if liegende_steine.size() < 2:
		return false

	# Schritt 2: Paare nach Match-Gruppe bilden. Klappt das nicht (z. B.
	# eine Gruppe mit ungerader Anzahl), ist Mischen unmöglich: false,
	# Brett bleibt unveraendert.
	var paare: Array = _paare_bilden(liegende_steine)
	if paare.is_empty():
		return false

	# Schritt 3: Das Mini-Brett: dasselbe Raster, aber nur die Positionen
	# der liegenden Steine. Die frei-Regel (T14) rechnet live aus den
	# Positionen, deshalb verhaelt sich das Mini-Brett beim Rueckwaerts-
	# Bau exakt wie das Restbrett.
	var positionen: Array[Vector3i] = []
	for tile in liegende_steine:
		positionen.append(tile.position_key())
	var mini_brett := Board.new()
	mini_brett.setup(positionen)

	# Schritt 4: Paare verteilen. Der Rueckwaerts-Bau kann auch bei
	# gueltigen Restbaettern selten festfahren (es bleiben weniger als
	# zwei freie Steine uebrig), deshalb wiederholen: Jedes Mal neu
	# mischen und neu versuchen. Derselbe rng fuer alle Versuche -
	# dadurch bleibt das Ergebnis bei gleichem Seed reproduzierbar.
	for versuch in range(GameConfig.GENERATOR_MAX_ATTEMPTS):
		_mische_mit_rng(paare, rng)
		if BoardGenerator.assign_kinds(mini_brett, paare, rng):
			# Schritt 5: Erfolg! Arten und Loesung vom Mini-Brett auf
			# die echten Steine zurueckkopieren und melden.
			_uebernehmen(board, mini_brett, BoardGenerator.last_solution)
			return true

	# Alle Versuche scheiterten: Das echte Brett ist unveraendert, denn
	# die Arten wurden erst bei Erfolg kopiert und assign_kinds hat nur
	# das Mini-Brett beruehrt. (Der Inhalt von last_solution ist nach
	# einem Fehlschlag nicht definiert - genau wie bei BoardGenerator.)
	return false


## Bildet aus den liegenden Steinen eine Paar-Liste, genau wie sie
## BoardGenerator.assign_kinds() erwartet: jedes Element ist
## [art_a, art_b]. Zwei Steine passen zusammen (Regel T10), wenn ihre
## Match-Gruppe (T09) gleich ist - das trifft zu auf gleiche Arten, auf
## zwei Blumen und auf zwei Jahreszeiten.
## Rueckgabe: Leere Liste, wenn IRGENDEINE Gruppe eine ungerade Anzahl
##        hat - dann laesst sich nicht alles zu Paaren bilden und das
##        Mischen ist unmöglich.
static func _paare_bilden(liegende_steine: Array[Tile]) -> Array:
	# Pro Match-Gruppe sammeln wir, was schon gepaart wartet.
	var wartend_pro_gruppe: Dictionary = {}
	var paare: Array = []
	for tile in liegende_steine:
		var gruppe: StringName = TileKinds.match_group(tile.kind)
		if not wartend_pro_gruppe.has(gruppe):
			wartend_pro_gruppe[gruppe] = []
		var wartend: Array = wartend_pro_gruppe[gruppe]
		wartend.append(tile)
		# Zwei Steine derselben Gruppe = ein gueltiges Paar. Die Arten
		# werden gespeichert (nicht die Steine), weil assign_kinds()
		# Arten auf die Mini-Brett-Steine verteilt.
		if wartend.size() == 2:
			var stein_a: Tile = wartend.pop_front()
			var stein_b: Tile = wartend.pop_front()
			paare.append([stein_a.kind, stein_b.kind])
	# Nach aller Steine: Hat eine Gruppe noch Ueberbleibsel, war ihre
	# Anzahl ungerade - komplett paaren ist unmöglich.
	for gruppe in wartend_pro_gruppe:
		var rest: Array = wartend_pro_gruppe[gruppe]
		if not rest.is_empty():
			return []
	return paare


## Kopiert das Verteilungs-Ergebnis vom Mini-Brett zurueck auf das
## echte Brett:
##   1. Arten: Mini-Brett und echtes Brett haben dieselben Positionen;
##      jeder Art wird der echte Stein an derselben Position zugewiesen.
##   2. Loesung: Die Paar-Eintraege verweisen bisher auf die
##      Mini-Brett-Steine. Sie werden auf die echten Steine umbogen,
##      damit BoardGenerator.last_solution das ECHTE Restbrett loest.
## Die removed-Marken des echten Bretts bleiben unangetastet - das
## Mini-Brett hatte nur die liegenden Positionen.
static func _uebernehmen(board: Board, mini_brett: Board, loesung: Array) -> void:
	for mini_tile in mini_brett.tiles:
		var echter_stein: Tile = board.get_tile_at(mini_tile.x, mini_tile.y, mini_tile.z)
		echter_stein.kind = mini_tile.kind
	var zugeordnete_loesung: Array = []
	for paar in loesung:
		var echt_a: Tile = board.get_tile_at(paar[0].x, paar[0].y, paar[0].z)
		var echt_b: Tile = board.get_tile_at(paar[1].x, paar[1].y, paar[1].z)
		zugeordnete_loesung.append([echt_a, echt_b])
	BoardGenerator.last_solution = zugeordnete_loesung


## Mischt die Paar-Liste mit Fisher-Yates (jedes Element wird einmal
## von hinten nach vorne an eine zufaellige fruehere Position getauscht).
## Treibende Kraft ist NUR der uebergebene seeded Generator - deshalb
## ist das Mischen bei gleichem Seed reproduzierbar (Array.shuffle()
## aus Godot wuerde den globalen, nicht setzbaren Zufalls-Seed
## verwenden).
static func _mische_mit_rng(paare: Array, rng: RandomNumberGenerator) -> void:
	for index in range(paare.size() - 1, 0, -1):
		var tausche_index: int = rng.randi_range(0, index)
		var hilfe: Array = paare[index]
		paare[index] = paare[tausche_index]
		paare[tausche_index] = hilfe