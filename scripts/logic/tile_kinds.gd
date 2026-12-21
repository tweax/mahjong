## tile_kinds.gd
##
## Zweck: Kennt alle 42 Steinarten des Spiels (Zeichen, Bambus, Kreise,
##        Winde, Drachen, Blumen, Jahreszeiten) und beantwortet drei
##        Fragen: Welche Arten gibt es? Wie viele Exemplare gibt es von
##        einer Art? Zu welcher Match-Gruppe gehoert eine Art?
## Zusammenspiel: Wird spaeter von TileSetFactory (T11), MatchRules (T10)
##        und dem Theme-Lader benutzt. Enthält keine Nodes und keine
##        Autoloads, nur reine Daten und Rechenregeln.
## Wo ändere ich was?:
##   - Eine Steinart ergänzen oder ändern: die Listen oben in dieser Datei
##     (NUMBERED_GROUPS, WIND_KINDS, DRAGON_KINDS, ANZAHL_... ).
##   - Wie viele Exemplare es von einer Art gibt:
##     scripts/config/game_config.gd (COPIES_OF_NORMAL_KIND,
##     COPIES_OF_SINGLE_KIND).
## Lernhinweise:
##   - "static func": Eine Funktion, die ohne Objekt aufgerufen wird,
##     z. B. TileKinds.all_kinds(). Sie hat kein "self" und keinen
##     Zugriff auf Instanz-Variablen, nur auf Konstanten.
##   - Ein StringName (&"bamboo_3") ist ein Text, den Godot nur einmal
##     im Speicher legt. Vergleiche sind dadurch sehr schnell.
##   - Array[StringName] ist ein typisierter Array: Er nimmt nur
##     StringNames auf und meldet einen Fehler, wenn etwas anderes
##     hineingeschrieben werden soll.
class_name TileKinds
extends RefCounted

# --- Die Steinarten (Stand: docs/spec/04_datenmodelle.md) ---

# Die drei Zahlen-Gruppen: je 9 Arten von 1 bis 9 (z. B. bamboo_3).
const NUMBERED_GROUPS: Array[String] = ["character", "bamboo", "circle"]

# Wie viele Zahlenstufen es in jeder Zahlen-Gruppe gibt (1 bis 9).
const NUMBERED_STEPS_PER_GROUP: int = 9

# Die vier Winde: Osten, Sueden, Westen, Norden.
const WIND_KINDS: Array[StringName] = [
	&"wind_east", &"wind_south", &"wind_west", &"wind_north",
]

# Die drei Drachen: rot, gruen, weiss.
const DRAGON_KINDS: Array[StringName] = [
	&"dragon_red", &"dragon_green", &"dragon_white",
]

# Blumen und Jahreszeiten: je 4 verschiedene, aber nur 1 Exemplar je Art.
const ANZAHL_BLUMEN: int = 4
const ANZAHL_JAHRESZEITEN: int = 4

# Die Praefixe fuer Blumen und Jahreszeiten. Diese beiden Gruppen sind
# specials: Ihre Mitglieder passen gegeneinander (siehe match_group).
const BLUMEN_PREFIX: String = "flower_"
const JAHRESZEITEN_PREFIX: String = "season_"

# Die Namen der gemeinsamen Match-Gruppen.
const MATCH_GROUP_BLUMEN: StringName = &"flower"
const MATCH_GROUP_JAHRESZEITEN: StringName = &"season"


## Liefert alle 42 Steinarten als Liste (Reihenfolge wie in der Spezifikation:
## Zeichen, Bambus, Kreise, Winde, Drachen, Blumen, Jahreszeiten).
## Rückgabe: Array mit 42 einzigartigen StringName-Einträgen.
static func all_kinds() -> Array[StringName]:
	var result: Array[StringName] = []

	# Schritt 1: Die drei Zahlen-Gruppen (character_1 bis circle_9).
	# Beispiel: Gruppe "bamboo", Stufe 3 ergibt den Namen "bamboo_3".
	for group_name: String in NUMBERED_GROUPS:
		for step: int in range(1, NUMBERED_STEPS_PER_GROUP + 1):
			var kind_name: String = group_name + "_" + str(step)
			result.append(kind_name)

	# Schritt 2: Winde und Drachen (feste Namen, ohne Zahl).
	for wind_kind: StringName in WIND_KINDS:
		result.append(wind_kind)
	for dragon_kind: StringName in DRAGON_KINDS:
		result.append(dragon_kind)

	# Schritt 3: Blumen und Jahreszeiten (flower_1 bis flower_4,
	# season_1 bis season_4).
	for number: int in range(1, ANZAHL_BLUMEN + 1):
		var blumen_name: String = BLUMEN_PREFIX + str(number)
		result.append(blumen_name)
	for number: int in range(1, ANZAHL_JAHRESZEITEN + 1):
		var jahreszeit_name: String = JAHRESZEITEN_PREFIX + str(number)
		result.append(jahreszeit_name)

	return result


## Liefert die Anzahl der Exemplare, die es von einer Art im Spiel gibt.
## Regel: Blumen und Jahreszeiten gibt es je nur 1-mal (sie passen gegen
## beliebige andere Blumen bzw. Jahreszeiten). Alle anderen Arten gibt es
## 4-mal, damit sie genau 2 Paare bilden.
## [param kind] Die zu prüfende Art, z. B. &"bamboo_3".
## Rückgabe: 1 oder 4 (die Zahlen stehen in GameConfig).
static func copies_of(kind: StringName) -> int:
	# Schritt 1: Ist es eine Blume oder eine Jahreszeit? Dann nur 1 Exemplar.
	var kind_text: String = String(kind)
	var is_flower: bool = kind_text.begins_with(BLUMEN_PREFIX)
	var is_season: bool = kind_text.begins_with(JAHRESZEITEN_PREFIX)
	if is_flower or is_season:
		return GameConfig.COPIES_OF_SINGLE_KIND

	# Schritt 2: Alles andere ist eine normale Art mit 4 Exemplaren.
	return GameConfig.COPIES_OF_NORMAL_KIND


## Liefert die Match-Gruppe einer Art. Zwei Steine bilden ein Paar, wenn
## ihre Match-Gruppen gleich sind.
## Regel: Alle Blumen (flower_1 bis flower_4) gehören zur Gruppe "flower",
## alle Jahreszeiten (season_1 bis season_4) zur Gruppe "season". Eine
## Blume passt also gegen JEDE andere Blume. Alle anderen Arten sind ihre
## eigene Gruppe: bamboo_3 passt nur gegen bamboo_3.
## [param kind] Die Art, deren Gruppe gesucht wird, z. B. &"flower_3".
## Rückgabe: Die Gruppen-ID, z. B. &"flower" oder &"bamboo_3".
static func match_group(kind: StringName) -> StringName:
	# Schritt 1: Sonderfälle Blumen und Jahreszeiten prüfen.
	var kind_text: String = String(kind)
	if kind_text.begins_with(BLUMEN_PREFIX):
		return MATCH_GROUP_BLUMEN
	if kind_text.begins_with(JAHRESZEITEN_PREFIX):
		return MATCH_GROUP_JAHRESZEITEN

	# Schritt 2: Alle anderen Arten sind ihre eigene Gruppe.
	return kind


## Prüft, ob eine Art bekannt ist (in der Liste von all_kinds()).
## Warum: Theme-Dateien und Layouts sollen ihre IDs prüfen können, damit
## Tippfehler wie "Bamboo_3" (falsche Großschreibung) sofort auffallen.
## [param kind] Die zu prüfende Art.
## Rückgabe: true, wenn die Art zu den 42 bekannten gehört.
static func is_valid_kind(kind: StringName) -> bool:
	return all_kinds().has(kind)