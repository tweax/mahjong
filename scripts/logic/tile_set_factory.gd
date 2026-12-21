## tile_set_factory.gd
##
## Zweck: Erzeugt das komplette Mahjong-Steinsatz (144 Steine) und baut
##        dessen 72 Paare vorab zusammen. Die Paar-Liste wird später vom
##        Brett-Generator (Aufgabe T15) benutzt, um Steine so auf das
##        Brett zu legen, dass das Brett immer lösbar ist: Ein Paar, das
##        auf gedeckte Felder gelegt wird, kann nie schief gehen.
## Zusammenspiel: Benutzt TileKinds (T09) für die Liste aller 42
##        Steinarten und deren Exemplar-Zahlen. Das Ergebnis wird vom
##        Brett-Generator (T15) und von tests/test_tile_set_factory.gd
##        (T11) verbraucht. Enthält keine Nodes und keine Autoloads,
##        nur reine Logik auf Basis von RefCounted.
## Wo ändere ich was?:
##   - Welche Arten es gibt und wie viele Exemplare: das steht in
##     scripts/logic/tile_kinds.gd und scripts/config/game_config.gd.
##     Diese Datei fragt sie nur ab und bleibt davon unberührt.
##   - Wie Blumen und Jahreszeiten gemischt werden: _erzeuge_gemischte_paare().
## Lernhinweise:
##   - RandomNumberGenerator ist ein eigenständiger Zufallszahlen-Generator.
##     Setzt man .seed auf eine feste Zahl, erzeugt er IMMER dieselbe
##     Zufallsfolge - genau das brauchen wir für wiederverwendbare,
##     testbare Bretter ("gleicher Seed gleiches Brett").
##   - rng.randi_range(von, bis) zieht eine Zufallszahl aus DIESEM
##     Generator. Mit _mische_mit_rng() bauen daraus einen eigenen
##     Mischschritt (Fisher-Yates): Array.shuffle() benutzt nämlich
##     den globalen Zufalls-Seed und wäre damit nicht reproduzierbar.
class_name TileSetFactory
extends RefCounted

## Anzahl der Steine pro Paar: Ein Paar besteht immer aus genau zwei
## Steinen. Beim Paar-Bauen der 4 Blumen (oder 4 Jahreszeiten) gehen
## wir die Liste deshalb immer um zwei Schritte weiter.
const ANZAHL_STEINE_PRO_PAAR: int = 2


## Erstellt die Liste aller 144 Steine eines kompletten Sets.
## Warum: Der Brett-Generator (T15) braucht eine Liste von Steinarten,
##        aus der er die Paare für das Brett ziehen kann. Blumen und
##        Jahreszeiten kommen jeweils nur 1-mal vor (copies_of = 1),
##        alle anderen Arten 4-mal - das liefert TileKinds.copies_of().
## Rückgabe: Liste mit 144 Steinarten (StringName), normale Reihenfolge.
static func create_kind_list() -> Array[StringName]:
	var steine: Array[StringName] = []
	# Pro Art so viele Exemplare anhängen, wie das Standard-Set vorsieht.
	for art: StringName in TileKinds.all_kinds():
		var anzahl: int = TileKinds.copies_of(art)
		for _exemplar: int in range(anzahl):
			steine.append(art)
	return steine


## Erstellt aus der Einsatzliste die 72 Paare und mischt Blumen und
## Jahreszeiten untereinander zufällig.
## Warum: Blumen passen mit jedem anderen Stein ihrer Gruppe zusammen,
##        Jahreszeiten ebenso. Welche der 4 Blumen zu einem Paar
##        gehören, ist im Spiel egal - aber die Reihenfolge soll bei
##        jedem neuen Spiel anders sein, damit die Bretter
##        tabellarisch nicht immer gleich aussehen.
## Vorgehen: 1. Normale Arten: je Art die 4 Exemplare zu 2 gleichen
##              Paaren zusammenfassen (2 Paare pro Art).
##           2. Blumen: Liste mischen, dann Schritt 2-für-2 paarweise
##              verbinden. Genauso die 4 Jahreszeiten.
##           3. Gesamt-Liste der Paare noch einmal mischen, damit die
##              Paare beim Aufstellen nicht immer in derselben
##              Reihenfolge kommen.
## [param rng] Seeded Zufallszahlen-Generator. Mit einem festen Seed
##        ([code]rng.seed = 42[/code]) ist das Ergebnis immer gleich -
##        wichtig für Tests und für wiederverwendbare Bretter.
## Rückgabe: Array von 72 Paaren; jedes Paar ist [art_a, art_b] mit
##        derselben Match-Gruppe (siehe TileKinds.match_group).
static func create_pairs(rng: RandomNumberGenerator) -> Array:
	var steine: Array[StringName] = create_kind_list()
	var alle_paare: Array = []

	# Schritt 1 + 2: Paare bauen - entweder paarweise über die Liste
	# (Blumen/Jahreszeiten, je 1 Exemplar) oder je Art 4 gleiche.
	# Wir gehen die Steinliste der Reihe nach und merken uns offene
	# Steinarten, die noch auf ein zweites Exemplar warten.
	var offene_arten: Dictionary = {}
	for art: StringName in steine:
		# Blumen und Jahreszeiten erkennen wir am Namens-Praefix: Sie
		# haben nur 1 Exemplar und pairen sich frei innerhalb ihrer
		# Gruppe. Deshalb hier ueberspringen und später gesondert
		# mischen (_erzeuge_gemischte_paare unten).
		var art_text: String = String(art)
		if art_text.begins_with(TileKinds.BLUMEN_PREFIX) or art_text.begins_with(TileKinds.JAHRESZEITEN_PREFIX):
			continue
		if offene_arten.has(art):
			# Zweites Exemplar dieser Art gefunden -> gleiches Paar.
			alle_paare.append([art, art])
			offene_arten.erase(art)
		else:
			# Erstes Exemplar: auf das zweite warten.
			offene_arten[art] = true

	# Blumen und Jahreszeiten: je 4 Stück, zufällig gemischt und dann
	# Schritt 2-für-2 zu Paaren verbinden (siehe Datenmodell T09).
	alle_paare.append_array(_erzeuge_gemischte_paare(TileKinds.MATCH_GROUP_BLUMEN, rng))
	alle_paare.append_array(_erzeuge_gemischte_paare(TileKinds.MATCH_GROUP_JAHRESZEITEN, rng))

	# Schritt 3: Die Reihenfolge aller 72 Paare nochmal mischen. Der
	# Brett-Generator zieht die Paare der Reihe nach vom Stapel; mit
	# diesem Mischschritt entstehen unterschiedliche Bretter.
	_mische_mit_rng(alle_paare, rng)
	return alle_paare


## Baut aus den 4 Steinen einer Sonder-Gruppe (Blumen oder Jahreszeiten)
## zwei zufällig geordnete Paare.
## Warum: Diese 4 Steine passen nach den Regeln frei innerhalb ihrer
##        Gruppe zusammen (jede Blume zu jeder Blume). Wir mischen die
##        Liste mit dem SEEDED Generator und verbinden sie dann
##        Schritt 2-für-2: Stein 1 + Stein 2, Stein 3 + Stein 4. Mit
##        demselben Seed entsteht dabei immer dieselbe Paarung - und
##        mit wechselndem Seed eine neue, zufällige.
## [param gruppe] Die Match-Gruppe der Sonder-Arten:
##        TileKinds.MATCH_GROUP_BLUMEN oder
##        TileKinds.MATCH_GROUP_JAHRESZEITEN.
## [param rng] Seeded Zufallszahlen-Generator (siehe create_pairs).
## Rückgabe: 2 Paare als Array von Paaren: [[art_a, art_b], [art_c, art_d]].
static func _erzeuge_gemischte_paare(gruppe: StringName, rng: RandomNumberGenerator) -> Array:
	# Schritt 1: Alle Arten der Gruppe einsammeln (genau 4 Stück).
	var artsliste: Array = []
	for art: StringName in TileKinds.all_kinds():
		if TileKinds.match_group(art) == gruppe:
			artsliste.append(art)

	# Schritt 2: Liste mischen. _mische_mit_rng() benutzt NUR diesen
	# Generator - dadurch bleibt das Ergebnis bei gleichem Seed gleich.
	_mische_mit_rng(artsliste, rng)

	# Schritt 3: Immer zwei Schritte weit gehen und die beiden
	# gefundenen Steine zu einem Paar verbinden. Bei 4 Einträgen
	# gibt es zwei Durchläufe (Index 0 und Index 2) und damit
	# genau zwei Paare.
	var paare: Array = []
	for index: int in range(0, artsliste.size(), ANZAHL_STEINE_PRO_PAAR):
		paare.append([artsliste[index], artsliste[index + 1]])
	return paare


## Mischts eine Liste um: Fisher-Yates-Verfahren, angetrieben vom
## uebergebenen Generator (seeded, also reproduzierbar).
## Warum existiert das? Godot 4.8 hat fuer RandomNumberGenerator keine
## eingebaute Misch-Funktion. Array.shuffle() mischt zwar, benutzt
## aber den GLOBALEN Zufalls-Seed - mit demselben Spielstand liesse
## sich ein Brett damit nicht reproduzierbar erzeugen. Darum machen
## wir das Mischen hier selbst: Ein Generator, eine Methode.
## Vorgehen (Fisher-Yates): Die Liste wird von hinten nach vorne
## durchlaufen. Das Element an Position index wird mit einem
## zufaellig gewaehlten Element aus den noch nicht gemischten Positionen
## 0..index vertauscht. So entsteht jede Reihenfolge mit gleicher
## Wahrscheinlichkeit - in O(n) Schritten.
## [param liste] Die zu mischende Liste (wird direkt veraendert).
## [param rng] Seeded Zufallszahlen-Generator (siehe create_pairs).
static func _mische_mit_rng(liste: Array, rng: RandomNumberGenerator) -> void:
	# range(..., -1, -1): zaehlt von liste.size()-1 bis 1 nach unten.
	# Position 0 muss nicht mehr gemischt werden: wenn alles andere
	# fertig ist, steht dort automatisch das letzte Element.
	for index: int in range(liste.size() - 1, 0, -1):
		# Zufallszahl zwischen 0 und index (beide Grenzen zaehlen).
		var ziel_index: int = rng.randi_range(0, index)
		# Tausch ueber eine Hilfe-Variable: erst die Position
		# merken, dann die beiden Eintraisse vertauschen.
		var hilfe: Variant = liste[index]
		liste[index] = liste[ziel_index]
		liste[ziel_index] = hilfe