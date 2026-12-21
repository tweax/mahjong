# Handbuch – Phase 2: Spiellogik

Dieses Handbuch erklärt, was in Phase 2 gebaut wurde und wie man es ändert.
Einfache Sprache, mit Dateinamen und Funktionsnamen. Alle Regeln aus dieser
Phase sind **reine Logik**: keine Nodes, keine Grafik, keine Autoloads. Jede
Regel hat einen automatischen Test in `tests/`.

## T09 – Steinarten (TileKinds) und Tile

### Was wurde gebaut
- `scripts/logic/tile_kinds.gd`: die Klasse `TileKinds`. Sie kennt alle
  **42 Steinarten** des Spiels und kann drei Fragen beantworten:
  - `TileKinds.all_kinds()`: die Liste aller 42 Steinarten.
  - `TileKinds.copies_of(kind)`: wie viele Exemplare es von einer Art gibt
    (4 bei normalen Arten, 1 bei Blumen und Jahreszeiten).
  - `TileKinds.match_group(kind)`: zu welcher Match-Gruppe eine Art gehört.
  - `TileKinds.is_valid_kind(kind)`: ist die Art eine der 42 bekannten?
- `scripts/logic/tile.gd`: die Klasse `Tile`, ein einzelner Spielstein.
  Sie hat die Felder `kind` (die Art), `x`, `y`, `z` (die Position) und
  `removed` (schon abgeräumt?). `position_key()` liefert die Position als
  `Vector3i`-Schlüssel für das spätere Brett-Dictionary.
- `tests/test_tile_kinds.gd`: 10 automatische Tests dafür.
- `scripts/config/game_config.gd`: zwei neue Zahlenwerte
  `COPIES_OF_NORMAL_KIND` (4) und `COPIES_OF_SINGLE_KIND` (1).

### So funktioniert es (Schritt für Schritt)
1. Es gibt 42 Steinarten, aufgeteilt in drei Gruppen:
   - **Zahlen-Gruppen:** `character_1` bis `character_9` (Zeichen),
     `bamboo_1` bis `bamboo_9` (Bambus), `circle_1` bis `circle_9`
     (Kreise). Zusammen 27 Arten.
   - **Winde und Drachen:** `wind_east`, `wind_south`, `wind_west`,
     `wind_north`, `dragon_red`, `dragon_green`, `dragon_white`.
     Zusammen 7 Arten.
   - **Blumen und Jahreszeiten:** `flower_1` bis `flower_4` und
     `season_1` bis `season_4`. Zusammen 8 Arten.
   27 + 7 + 8 = 42.
2. Von den 34 "normalen" Arten gibt es je **4 Exemplare** (genau 2 Paare).
   Blumen und Jahreszeiten gibt es je nur **1 Exemplar** – dafür passen
   alle Blumen untereinander und alle Jahreszeiten untereinander.
   34 x 4 + 8 x 1 = **144 Steine**, also ein komplettes Set.
3. Die **Match-Gruppe** entscheidet, wann zwei Steine ein Paar sind:
   normale Art = ihre eigene Gruppe (`bamboo_3` nur gegen `bamboo_3`),
   aber alle Blumen = Gruppe `"flower"` und alle Jahreszeiten =
   Gruppe `"season"`. Die Paarungs-Regel selbst kommt in Aufgabe T10.
4. Ein `Tile`-Objekt speichert nur Daten: Art, Position (x = rechts,
   y = unten, z = Stapel-Ebene) und den Zustand "entfernt". Es kann
   nichts anzeigen und nichts rechnen.

### Wo ändere ich was?
- **Neue oder geänderte Steinart:** `scripts/logic/tile_kinds.gd`,
  die Konstanten oben (`NUMBERED_GROUPS`, `WIND_KINDS`,
  `DRAGON_KINDS`, `ANZAHL_BLUMEN`, `ANZAHL_JAHRESZEITEN`).
  Zuerst den Test in `tests/test_tile_kinds.gd` anpassen!
- **Anzahl der Exemplare pro Art:** `scripts/config/game_config.gd`,
  `COPIES_OF_NORMAL_KIND` und `COPIES_OF_SINGLE_KIND`.
  Achtung: Der Brett-Generator (T15) rechnet mit 144 Steinen.
- **Felder am Stein:** `scripts/logic/tile.gd` (und Tests anpassen).

### Typische Änderungen
- **Ich möchte eine neue Drachen-Farbe:** `WIND_KINDS`-Muster in
  `tile_kinds.gd` ansehen und die neue Art zu `DRAGON_KINDS` hinzufügen,
  dann Tests ergänzen. Achte auf die Gesamtzahl: sie ändert sich damit.
- **Ein Theme verwendet eine unbekannte Stein-ID:** Das fällt über
  `TileKinds.is_valid_kind()` auf. Prüfe die Schreibweise: IDs sind
  immer klein geschrieben, mit Unterstrich (`bamboo_3`, nicht `Bamboo_3`).

### Begriffe
- **Steinart (Kind):** Die Fläche auf einem Stein, intern als ID wie
  `bamboo_3`. Es gibt genau 42 davon.
- **Exemplar:** Ein physischer Stein dieser Art im Spiel.
- **Match-Gruppe:** Die Regel, welche Steine zusammen ein Paar bilden.
- **StringName:** Godot-Text, der nur einmal im Speicher liegt
  (`&"bamboo_3"`). Schneller zu vergleichen als normaler Text.
- **position_key:** Die Position eines Steins als `Vector3i(x, y, z)`,
  benutzt als Dictionary-Schlüssel im Brett.

## T10 – Paarungsregel tiles_match

### Was wurde gebaut
- `scripts/logic/match_rules.gd`: die Klasse `MatchRules` mit der
  Paarungs-Regel `MatchRules.tiles_match(a, b)`. Sie entscheidet:
  Bilden diese zwei Steine ein Paar?
- `tests/test_match_rules.gd`: 4 automatische Tests dafür, darunter
  eine große Tabelle mit 14 Paar-Fällen (inkl. Rückwärts-Prüfung).

### So funktioniert es (Schritt für Schritt)
1. `tiles_match(a, b)` prüft in drei Schritten:
   - **Schritt 1:** Ist `a` und `b` dasselbe Objekt? Dann `false`.
     Ein Stein kann nie sein eigenes Paar sein (im Spiel wäre das
     nur doppeltes Anklicken).
   - **Schritt 2:** Fehlt einem Stein die Art (`kind == &""`)? Dann
     `false`. Leere Steine sind nur vorbereitete Positionen.
   - **Schritt 3:** Die Match-Gruppen werden verglichen:
     `TileKinds.match_group(a.kind) == TileKinds.match_group(b.kind)`.
2. Die Gruppen-Logik kommt komplett aus T09 (`tile_kinds.gd`):
   - normale Art = ihre eigene Gruppe (`bamboo_3` nur gegen `bamboo_3`),
   - alle Blumen = Gruppe `flower` (Blume passt gegen JEDE Blume),
   - alle Jahreszeiten = Gruppe `season` (analog).
3. Die Regel ist **richtungsunabhängig**: `tiles_match(a, b)` und
   `tiles_match(b, a)` liefern immer dasselbe Ergebnis. Das prüft
   die Tabelle in `test_match_rules.gd` automatisch.

### Wo ändere ich was?
- **Die Paarungs-Regel selbst:** `scripts/logic/match_rules.gd`,
  Funktion `tiles_match()`. Zuerst den Test anpassen!
- **Welche Arten zusammengehören:** `scripts/logic/tile_kinds.gd`,
  Funktion `match_group()` (siehe T09). Diese Datei hier fragt die
  Antwort nur ab.
- **Eine neue Sonderregel** (z. B. "alle Winde passen untereinander"):
  in `tiles_match()` als zusätzliche Bedingung einbauen, mit
  Kommentaren in einfachem Deutsch.

### Typische Änderungen
- **Ich möchte, dass zwei neue Steinarten zusammenpassen:** Die Regel
  läuft über Match-Gruppen. Lege die neuen Arten in
  `tile_kinds.gd` in dieselbe Gruppe (Muster: Blumen) und ergänze
  Zeilen in der Test-Tabelle in `test_match_rules.gd`.
- **Ein Paar wird im Spiel nicht anerkannt, sollte aber passen:**
  Prüfe die Test-Tabelle in `test_match_rules.gd`: ist der Fall dort
  abgedeckt? Wenn ja und er besteht, liegt das Problem woanders
  (z. B. bei der Klick-Logik der Session, T19).

### Begriffe
- **Paarungsregel (tiles_match):** Die Funktion, die ja oder nein
  sagt, ob zwei Steine zusammen ein Paar bilden.
- **Richtungsunabhängig:** Die Reihenfolge der Steine spielt keine
  Rolle: A zu B passt genau wie B zu A.

## T11 – Steinsatz-Fabrik

### Was wurde gebaut
- `scripts/logic/tile_set_factory.gd`: die Klasse `TileSetFactory` mit
  zwei Funktionen:
  - `TileSetFactory.create_kind_list()`: die Liste aller **144 Steine**
    eines kompletten Sets (jede normale Art 4-mal, Blumen und
    Jahreszeiten je 1-mal).
  - `TileSetFactory.create_pairs(rng)`: die Liste der **72 Paare**.
    Jedes Paar ist `[art_a, art_b]`. Blumen werden zufällig unter
    einander gepaart, Jahreszeiten ebenso. Die Reihenfolge aller Paare
    wird am Ende noch gemischt. `rng` ist ein seeded
    Zufallszahlen-Generator (`RandomNumberGenerator`): gleicher Seed
    = gleiches Ergebnis.
- `tests/test_tile_set_factory.gd`: 7 automatische Tests dafür.
- `tests/run_tests.gd`: Der Test-Runner prüft jetzt zusätzlich, dass
  jede Testdatei auch wirklich erzeugt werden kann (Details unten).

### So funktioniert es (Schritt für Schritt)
1. `create_kind_list()` geht alle 42 Steinarten aus `TileKinds.all_kinds()`
   (T09) durch und hängt jede Art-so oft an, wie
   `TileKinds.copies_of(kind)` sagt: 34 normale Arten × 4 Exemplare +
   8 Einzel-Arten × 1 Exemplar = **144 Steine**.
2. `create_pairs()` arbeitet in drei Schritten:
   - **Schritt 1 – normale Arten:** Jede der 34 normalen Arten bringt
     ihre eigenen zwei Paare mit (`[bamboo_3, bamboo_3]` zweimal).
     34 × 2 = 68 Paare.
   - **Schritt 2 – Blumen und Jahreszeiten:** Die 4 Blumen werden
     untereinander gemischt und zu 2 Paaren zusammengesetzt, die
     4 Jahreszeiten genauso (4 + 4 Einzel-Steine = 4 weitere Paare).
     Zusammen also 68 + 4 = **72 Paare**.
   - **Schritt 3 – mischen:** Die Reihenfolge aller 72 Paare wird
     noch einmal gemischt, damit aufeinanderfolgende Spiele
     unterschiedlich starten.
3. Das Mischen macht die Helfer-Funktion `_mische_mit_rng()` nach dem
   **Fisher-Yates-Verfahren**: Die Liste wird von hinten nach vorne
   durchlaufen, und jedes Element wird mit einem zufällig gewählten
   Platz aus den noch nicht gemischten vertauscht. Die Zufallszahlen
   kommen NUR aus dem übergebenen Generator – dadurch ist das
   Ergebnis bei gleichem Seed immer gleich. Nicht benutzt wird
   `Array.shuffle()`: Das nutzt den globalen Zufalls-Seed des Spiels
   und wäre damit nicht reproduzierbar.

### Wo ändere ich was?
- **Wie die Paare zusammengesetzt werden:**
  `scripts/logic/tile_set_factory.gd`, Funktion `create_pairs()`.
  Zuerst den Test in `tests/test_tile_set_factory.gd` anpassen!
- **Welche Arten es gibt und wie oft:** `scripts/logic/tile_kinds.gd`
  (T09) und `scripts/config/game_config.gd`
  (`COPIES_OF_NORMAL_KIND`, `COPIES_OF_SINGLE_KIND`). Die Fabrik
  fragt diese Zahlen nur ab und kennt sie nicht selbst.
- **Das Mischen selbst:** `_mische_mit_rng()` in
  `tile_set_factory.gd`.

### Typische Änderungen
- **Ich brauche ein wiederholbares Brett (z. B. für eine
  Tageausforderung):** Den Seed irgendwo speichern (z. B. im
  Savegame) und bei Bedarf einen neuen `RandomNumberGenerator` mit
  demselben `seed`-Wert anlegen. `create_pairs()` liefert dann immer
  dieselben 72 Paare in derselben Reihenfolge.
- **Der Test-Runner meldet "Testdatei hat Uebersetzungs-Fehler":**
  Die Testdatei hat einen Tipp- oder Syntax-Fehler. Seit T11 meldet
  der Runner das ausdrücklich, statt stillschweigend "PASS" zu
  zeigen (vorher wäre ein kaputter Test unbemerkt durchgerutscht).
  Die Fehlermeldung im Terminal zeigt die Stelle.

### Begriffe
- **Steinsatz (Tile Set):** Alle 144 Steine eines Spiels, als Liste
  aus `TileSetFactory.create_kind_list()`.
- **Paar-Liste:** Die 72 `[art_a, art_b]`-Einträge, die der spätere
  Brett-Generator (T15) auf dem Brett verteilt.
- **Seed:** Der Startwert eines Zufallszahlen-Generators. Gleicher
  Seed = gleiche Zahlenfolge = gleiches Mischen.
- **Fisher-Yates:** Einfaches Misch-Verfahren (siehe oben bei Schritt 3).