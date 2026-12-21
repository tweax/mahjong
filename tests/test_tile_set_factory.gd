## test_tile_set_factory.gd
##
## Zweck: Tests für die Steinsatz-Fabrik (Aufgabe T11). Geprüft wird die
##        Klasse TileSetFactory: die Liste aller 144 Steine eines
##        kompletten Sets (create_kind_list) und die vorgebauten 72 Paare
##        (create_pairs) mit zufälliger Paarung von Blumen und
##        Jahreszeiten untereinander.
## Zusammenspiel: Der Test-Runner (tests/run_tests.gd) findet diese Datei
##        über den Namen "test_*.gd" und ruft alle test_-Methoden auf.
##        Getestet wird scripts/logic/tile_set_factory.gd, das auf
##        scripts/logic/tile_kinds.gd (T09) aufbaut.
## Wo ändere ich was?:
##   - Soll die Fabrik neue Regeln liefern (z. B. andere Exemplar-Zahlen):
##     hier die passenden Tests anpassen und dann tile_set_factory.gd.
##   - Die Basisregeln (42 Arten, Exemplar-Zahlen) kommen aus T09 und
##     werden hier nur mitgenommen, nicht neu definiert.
## Lernhinweise:
##   - Ein RandomNumberGenerator mit festem Seed (.seed = 42) erzeugt immer
##     dieselbe Zufallsfolge. Daran prüfen wir, dass die Fabrik
##     reproduzierbar arbeitet: gleicher Seed gleiches Ergebnis.
##   - Diese Testdatei zählt Steinarten in einem Dictionary: Schlüssel =
##     Art, Wert = wie oft die Art vorkommt. So prüft man schnell, ob
##     "jede Art genau 4-mal" (oder 1-mal) wirklich erfüllt ist.
extends TestBase

## Hilfsfunktion: zählt, wie oft jede Steinart in einer Liste vorkommt.
## Warum: Mehrere Tests brauchen dieselbe Zählung ("jede Art genau 4-mal").
## [param art_liste] Die Liste mit Steinarten (StringName-Einträge).
## Rückgabe: Dictionary mit Art -> Anzahl (fehlende Arten fehlen im Dictionary).
func _zaehle_arten(art_liste: Array) -> Dictionary:
	var zaehlung: Dictionary = {}
	for art: StringName in art_liste:
		# get(art, 0): lies den bisherigen Zählstand, wenn die Art noch
		# nicht drin ist, startet der Zähler bei 0.
		zaehlung[art] = zaehlung.get(art, 0) + 1
	return zaehlung


## Hilfsfunktion: erzeugt einen Zufallszahlen-Generator mit festem Seed.
## Warum: Ein fester Seed macht die Zufallsfolge wiederholbar, damit die
##        Tests immer dasselbe Ergebnis bekommen.
## [param seed_wert] Der feste Startwert des Generators.
## Rückgabe: Der fertige Generator (gesetzt, bereit zur Benutzung).
func _erzeuge_seed_generator(seed_wert: int) -> RandomNumberGenerator:
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = seed_wert
	return generator


## Prüft die Grundregel der Steinliste: Ein komplettes Set hat genau
## 144 Einträge. Diese Zahl steht auch in docs/spec/04_datenmodelle.md.
func test_steinsatzliste_hat_144_eintraege() -> void:
	var steinsatzliste: Array[StringName] = TileSetFactory.create_kind_list()
	assert_eq(steinsatzliste.size(), 144, "Ein komplettes Set hat genau 144 Steine")


## Prüft die Exemplar-Zahlen in der Liste: jede normale Art kommt genau
## 4-mal vor (4 Exemplare = 2 gleiche Paare), Blumen und Jahreszeiten
## je nur 1-mal (sie pairen sich untereinander, siehe create_pairs).
func test_steinsatzliste_exemplar_zahlen() -> void:
	var steinsatzliste: Array[StringName] = TileSetFactory.create_kind_list()
	var zaehlung: Dictionary = _zaehle_arten(steinsatzliste)

	# Schritt 1: Jede der 42 bekannten Arten muss in der Liste vorkommen.
	for art: StringName in TileKinds.all_kinds():
		assert_true(zaehlung.has(art), "Die Art " + str(art) + " fehlt in der Liste")

	# Schritt 2: Die Anzahl muss zu TileKinds.copies_of() passen
	# (4 für normale Arten, 1 für Blumen und Jahreszeiten).
	for art: StringName in TileKinds.all_kinds():
		var erwartete_anzahl: int = TileKinds.copies_of(art)
		var gefundene_anzahl: int = zaehlung.get(art, 0)
		assert_eq(gefundene_anzahl, erwartete_anzahl,
			"Art " + str(art) + " hat die falsche Anzahl in der Liste")


## Prüft die Paar-Liste: Sie besteht aus genau 72 Paaren. Aus 144
## Steinen zu zweit ergeben sich rechnerisch 72 Paare.
func test_paare_liste_hat_72_eintraege() -> void:
	var rng: RandomNumberGenerator = _erzeuge_seed_generator(42)
	var paare: Array = TileSetFactory.create_pairs(rng)
	assert_eq(paare.size(), 72, "Aus 144 Steinen ergeben sich genau 72 Paare")


## Prüft die wichtigste Regel der Paar-Liste: In JEDEM Paar haben beide
## Steine dieselbe Match-Gruppe (sonst könnte man das Paar im Spiel nie
## abräumen) und beide Arten sind gültige Steinarten.
func test_jedes_paar_hat_gleiche_matchgruppe() -> void:
	var rng: RandomNumberGenerator = _erzeuge_seed_generator(7)
	var paare: Array = TileSetFactory.create_pairs(rng)
	for paar: Array in paare:
		var art_a: StringName = paar[0]
		var art_b: StringName = paar[1]
		assert_true(TileKinds.is_valid_kind(art_a), "Paar-Stein A ist keine gueltige Art: " + str(art_a))
		assert_true(TileKinds.is_valid_kind(art_b), "Paar-Stein B ist keine gueltige Art: " + str(art_b))
		var gruppe_a: StringName = TileKinds.match_group(art_a)
		var gruppe_b: StringName = TileKinds.match_group(art_b)
		assert_eq(gruppe_a, gruppe_b,
			"Paar " + str(art_a) + "/" + str(art_b) + " hat verschiedene Match-Gruppen")


## Prüft, dass die Paar-Liste jeden Stein des Sets genau einmal
## verwendet: summiert man alle Paar-Arten auf, muss das exakt der
## Einsatzliste (144 Steine mit den richtigen Anzahlen) entsprechen.
func test_paare_verbrauchen_jeden_stein_genau_einmal() -> void:
	var rng: RandomNumberGenerator = _erzeuge_seed_generator(123)
	var paare: Array = TileSetFactory.create_pairs(rng)

	# Schritt 1: Alle Arten aus den Paaren in einer Zählung sammeln.
	var paar_arten_liste: Array = []
	for paar: Array in paare:
		paar_arten_liste.append(paar[0])
		paar_arten_liste.append(paar[1])
	var zaehlung_der_paare: Dictionary = _zaehle_arten(paar_arten_liste)

	# Schritt 2: Die Zählung muss der Einsatzliste Stein für Stein
	# entsprechen (normale Arten 4-mal, Blumen/Jahreszeiten 1-mal).
	var steinsatzliste: Array[StringName] = TileSetFactory.create_kind_list()
	var zaehlung_der_steine: Dictionary = _zaehle_arten(steinsatzliste)
	assert_eq(zaehlung_der_paare, zaehlung_der_steine,
		"Die Paare muessen jeden Stein des Sets genau einmal enthalten")


## Prüft die Sonderregel für Blumen und Jahreszeiten: Blumen werden nur
## mit Blumen und Jahreszeiten nur mit Jahreszeiten gepaart (nie eine
## Blume mit einer Jahreszeit). Zudem werden die 4 Blumen pro Seed
## zufällig unterschiedlich gepaart: über viele Seeds hinweg müssen
## mindestens zwei verschiedene Paarungs-Ordnungen vorkommen.
func test_blumen_und_jahreszeiten_untereinander_gepaart() -> void:
	var bekannte_paarungen: Dictionary = {}
	for seed_wert: int in range(1, 31):
		var rng: RandomNumberGenerator = _erzeuge_seed_generator(seed_wert)
		var paare: Array = TileSetFactory.create_pairs(rng)

		# Die beiden Blumen-Paare und die beiden Jahreszeit-Paare
		# heraussuchen (erkannt am Namens-Praefix der Art).
		var blumen_paare: Array = []
		var jahreszeit_paare: Array = []
		for paar: Array in paare:
			var art_a_text: String = String(paar[0])
			if art_a_text.begins_with(TileKinds.BLUMEN_PREFIX):
				blumen_paare.append(paar)
			if art_a_text.begins_with(TileKinds.JAHRESZEITEN_PREFIX):
				jahreszeit_paare.append(paar)

		# Regel-Prüfung: 2 Blumen-Paare und 2 Jahreszeit-Paare, jedes
		# Paar mit zwei Mitgliedern aus derselben Gruppe.
		assert_eq(blumen_paare.size(), 2, "Es muss genau 2 Blumen-Paare geben")
		assert_eq(jahreszeit_paare.size(), 2, "Es muss genau 2 Jahreszeit-Paare geben")
		for paar: Array in blumen_paare:
			assert_eq(TileKinds.match_group(paar[0]), TileKinds.match_group(paar[1]),
				"Blumen-Paar hat keine zwei Blumen")
		for paar: Array in jahreszeit_paare:
			assert_eq(TileKinds.match_group(paar[0]), TileKinds.match_group(paar[1]),
				"Jahreszeit-Paar hat keine zwei Jahreszeiten")

		# Zufalls-Prüfung: die Blumen-Paarung als Vergleichstext merken.
		var paarung_text: String = str(blumen_paare)
		bekannte_paarungen[paarung_text] = true
	assert_true(bekannte_paarungen.size() >= 2,
		"Die Blumen-Paarung sollte bei 30 Seeds nicht immer gleich sein (Zufall?)")


## Prüft die Reproduzierbarkeit: Zwei Generatoren mit demselben Seed
## müssen exakt dieselbe Paar-Liste liefern. Das ist die Grundlage für
## das spätere "Gleicher Seed gleiches Brett" im Brett-Generator (T15).
func test_gleicher_seed_gleiches_ergebnis() -> void:
	var rng_eins: RandomNumberGenerator = _erzeuge_seed_generator(2024)
	var rng_zwei: RandomNumberGenerator = _erzeuge_seed_generator(2024)
	var paare_eins: Array = TileSetFactory.create_pairs(rng_eins)
	var paare_zwei: Array = TileSetFactory.create_pairs(rng_zwei)
	assert_eq(paare_eins, paare_zwei, "Gleicher Seed muss gleiches Ergebnis liefern")


## Prüft, dass auch die Reihenfolge der Paare gemischt wird: Über viele
## verschiedene Seeds hinweg darf nicht immer dasselbe Paar an Position
## 0 stehen (sonst wäre die Reihenfolge nicht zufällig).
func test_paare_reihenfolge_ist_gemischt() -> void:
	var erste_paare: Dictionary = {}
	for seed_wert: int in range(100, 130):
		var rng: RandomNumberGenerator = _erzeuge_seed_generator(seed_wert)
		var paare: Array = TileSetFactory.create_pairs(rng)
		erste_paare[str(paare[0])] = true
	assert_true(erste_paare.size() >= 2,
		"Die Paar-Reihenfolge sollte bei 30 Seeds nicht immer gleich sein (Zufall?)")