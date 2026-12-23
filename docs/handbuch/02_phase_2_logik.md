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

## T12 – Layout laden und validieren

### Was wurde gebaut
- `scripts/logic/layout_data.gd`: die Klasse `LayoutData`, die reinen
  Daten eines Layouts: `id` (interne Kurzform), `display_name`
  (Anzeigename), `cols` und `rows` (Rastergröße) und `positions`
  (die Liste aller Stein-Positionen als `Vector3i`).
- `scripts/logic/layout_loader.gd`: die Klasse `LayoutLoader` mit drei
  Funktionen:
  - `LayoutLoader.parse(json_text)`: liest einen JSON-Text und liefert
    ein `LayoutData`-Objekt – oder `null`, wenn der Text kaputt oder
    die Struktur falsch ist.
  - `LayoutLoader.load_from_file(path)`: liest dieselben Daten aus einer
    Datei (z. B. `data/layouts/turtle.json`).
  - `LayoutLoader.validate(data)`: prüft die Spielregeln und liefert
    eine Liste aller gefundenen Fehler (leere Liste = Layout ist gültig).
  Nach einem Fehler darf `LayoutLoader.last_error` die Erklärung als
  Text abfragen.
- `tests/test_layout_loader.gd`: 14 automatische Tests dafür, mit
  Inline-JSON-Strings für jeden Fall (gültig, kaputt, falsche Version,
  ungerade Anzahl, Überlappung, schwebender Stein, außerhalb/negativ,
  falsche id, leere Liste). Seit T13 sind es 16 (Halbversatz und
  Kantenkontakt kamen dazu).

### So funktioniert es (Schritt für Schritt)
1. **Lesen (`parse`):** Der JSON-Text wird in zwei Schritten zerlegt:
   erst wird geprüft, ob es überhaupt gültiges JSON ist
   (`JSON.new()` + `json.parse()`), dann wird Feld für Feld kontrolliert
   (Helfer `_hole_text()` und `_hole_rasterwert()`): `format_version` muss 1 sein,
   `id` und `name` müssen Text sein, `grid.cols`/`grid.rows` positive
   ganze Zahlen und `tiles` muss eine Liste sein.
2. **Steine einlesen:** Jeder Stein in `tiles` ist eine Liste
   `[x, y, z]`. Nur ganze Zahlen sind erlaubt (keine 0.5, keine
   negativen Positionen). Aus jeder Liste wird ein `Vector3i` und an
   `positions` angehängt. Doppelt verwaiste Einträge in `tiles` (kein
   Feld mit drei Ganzzahlen) lehnt `parse()` mit Fehlermeldung ab.
3. **Validieren (`validate`):** Erst wenn die Struktur passt, werden
   die Spielregeln aus `docs/spec/04_datenmodelle.md` geprüft. Jede
   Regel hat eine eigene `_check_`-Funktion und meldet auf Deutsch:
   - keine Steine,
   - ungerade Anzahl (ein Brett lässt sich nie ganz abäumen),
   - Positionen außerhalb des Rasters (x bis cols×2−2, y bis rows×2−2),
   - negative Koordinaten,
   - Überlappung (Steine auf derselben Ebene müssen in x UND y
     mindestens 2 Felder auseinander liegen),
   - schwebende Steine (Ebene 1+ braucht eine Auflage: einen Stein auf
     der Ebene darunter, der mit dem Stein überlappend steht – seit
     T13 genügt "irgendeine Überlappung" statt exakt derselben
     Position, weil die oberen Turtle-Ebenen halbe Felder versetzt
     stehen),
   - id mit Großbuchstaben oder Sonderzeichen.
   Wichtig: `validate` sammelt ALLE Fehler und hört nicht beim ersten
   auf – so sieht man beim Fixen einer Layout-Datei sofort alles.
4. **Fehler ohne Absturz:** Jeder Fehlerweg liefert `null` plus eine
   verständliche Meldung in `last_error`. Das Projekt stürzt nie ab,
   egal wie kaputt die Datei ist.

### Wo ändere ich was?
- **Eine neue Validierungsregel:** zuerst einen Test mit passendem
  Inline-JSON in `tests/test_layout_loader.gd` ergänzen, dann die Regel
  in `scripts/logic/layout_loader.gd` (Funktion `validate` oder eine
  der `_check_`-Hilfsfunktionen).
- **Das Layout-Format selbst:** `docs/spec/04_datenmodelle.md`
  (Abschnitt "Layout-Datei") und hier im Handbuch – zuerst abstimmen,
  dann Code.
- **Welche Felder ein Layout hat:** `scripts/logic/layout_data.gd`.

### Typische Änderungen
- **Ich möchte eine neue Layout-Regel** (z. B. "maximal 4 Ebenen"):
  Muster an `_check_schwebende_steine()` in `layout_loader.gd`
  orientieren: eine `_check_`-Funktion, die die Fehlermeldung auf
  Deutsch baut, plus Test in `test_layout_loader.gd`.
- **Eine Layout-Datei wird beim Laden abgelehnt:** Die Meldung steht in
  `LayoutLoader.last_error` bzw. in der Fehlerliste von `validate()`.
  Meist ist eine Zahl kein Ganzzahl-Wert, die id zu groß geschrieben
  oder ein Stein auf Ebene 1 ohne Auflage darunter.

### Begriffe
- **Layout-Datei:** JSON-Datei mit allen Stein-Positionen eines Spiels
  (Format in `docs/spec/04_datenmodelle.md`).
- **Raster (Grid):** unsichtbares Gitter aus `cols` Spalten und `rows`
  Zeilen. Stein-Positionen laufen in Schritten von 2 (Steine haben
  die doppelte Breite/Höhe eines Gitter-Felds).
- **Überlappung:** Zwei Steine auf derselben Ebene zu nah beieinander
  (x-Abstand UND y-Abstand beide kleiner als 2).
- **Auflage:** Ein Stein auf Ebene 1+ steht auf einem Stein der Ebene
  darunter, mit dem er überlappend steht (seit T13 genügt eine
  beliebige Überlappung).
- **Schwebender Stein:** Ein Stein ab Ebene 1 ohne Auflage.
- **format_version:** Die Version des Layout-Formats; unterstützt ist
  aktuell nur 1.

## T13 – Turtle-Layout als JSON

### Was wurde gebaut
- `data/layouts/turtle.json`: Das erste echte Spielbrett mit **144
  Steinen** auf 5 Ebenen (87/36/16/4/1), Raster 30 × 16, interne
  id `turtle`. Die Positionen kommen 1:1 aus der Tabelle im Abschnitt
  „Turtle-Layout (144 Steine)" von `docs/spec/04_datenmodelle.md`.
- `tools/generate_turtle_layout.gd`: Ein Generator-Skript (kein
  Spiel-Code, läuft nur im Editor/Terminal), das `turtle.json` aus
  dieser Tabelle erzeugt. Aufruf:
  `godot --headless --path . -s res://tools/generate_turtle_layout.gd`
- `LayoutData.ueberlappend(pos_a, pos_b)` in
  `scripts/logic/layout_data.gd`: die Ueberlappungs-Regel aus
  `04_datenmodelle.md` jetzt nur noch EIN MAL implementiert.
  `LayoutLoader` benutzt sie für die Validierung, der Generator für
  seinen Selbsttest, die Brett-Logik ab T14 ebenfalls.
- `tests/test_turtle_layout.gd`: 5 automatische Tests für die
  erzeugte Datei (Kopfdaten, 144 Steine, Ebenen-Verteilung
  87/36/16/4/1, `validate()` ohne Fehler, Sonderpositionen inkl.
  Deckstein).
- 2 neue Tests in `tests/test_layout_loader.gd`: halbversetzter Stein
  ist gültig; reiner Kantenkontakt (genau 2 Halbfelder Abstand) wird
  als schwebend abgelehnt.

### So funktioniert es (Schritt für Schritt)
1. **Erzeugen:** Der Generator sammelt die Positionen streng nach der
   Spec-Tabelle: Ebene 0 als 8 Zeilen-Reihen plus 3 Seiten-Steine
   `(0,7,0)`, `(26,7,0)`, `(28,7,0)`, Ebene 1 als gefülltes Rechteck
   6 × 6, Ebene 2 als 4 × 4, Ebene 3 als 4 feste Steine und Ebene 4
   als den Deckstein `(13,7,4)`. Zusammen 87 + 36 + 16 + 4 + 1 = 144.
2. **Selbsttest vor dem Schreiben:** Der Generator legt ein
   `LayoutData`-Objekt an und lässt `LayoutLoader.validate()` darüber
   laufen. Sind Fehler da (z. B. eine Zahl in der Tabelle falsch),
   wird die Datei NICHT geschrieben und das Skript endet mit Exit-Code
   1. Nur bei null Fehlern wird `turtle.json` gespeichert.
3. **Prüfen:** `test_turtle_layout.gd` lädt die gespeicherte Datei und
   prüft sie gegen die Spec-Zahlen. Weil der Test-Runner keinen
   `before()`-Hook hat, lädt jeder Test das Layout über den Helfer
   `_hole_layout()` – das Layout wird aber nur einmal wirklich gelesen.
4. **Regel-Klärung bei der Auflage:** Die Turtle hat halbversetzte
   Ebenen (z. B. der Deckstein `(13,7,4)` sitzt nicht auf einem
   einzigen Stein, sondern überlappt vier). `validate()` zählte bei
   T12 noch nur „exakt derselbe Platz darunter" als Auflage – dann
   wären alle 21 Ober-Steine schwebend. Seit T13 gilt die Regel aus
   `04_datenmodelle.md` wörtlich: Auflage = irgendeine Überlappung
   mit einem Stein der Ebene darunter. Die Datei `04_datenmodelle.md`
   selbst blieb unverändert; angepasst wurde nur der Code.

### Wo ändere ich was?
- **Turtle-Positionen:** Zuerst die Tabelle in
  `docs/spec/04_datenmodelle.md` ändern, dann die Konstanten in
  `tools/generate_turtle_layout.gd` (`EBENE_0_ZEILEN`, `EBENE_0_SEITEN`,
  `EBENE_1` … `EBENE_4`), Skript neu ausführen und die Erwartungen in
  `tests/test_turtle_layout.gd` anpassen.
- **Die Überlappungs-Rechnung:** `scripts/logic/layout_data.gd`,
  Funktion `ueberlappend()` – dort ist sie nur einmal. Zuerst Tests in
  `test_layout_loader.gd` anpassen!
- **Ein komplett neues Layout** (nicht Turtle): eigenes
  Generator-Skript in `tools/` anlegen; `generate_turtle_layout.gd`
  bleibt die dokumentierte Quelle von `turtle.json`.

### Typische Änderungen
- **Ich möchte das Turtle-Brett anders gespiegelt haben:** Nur den
  Generator ändern und neu ausführen – `turtle.json` ist erzeugt, nicht
  von Hand gepflegt. Nie die JSON-Datei direkt bearbeiten, sonst ist
  sie beim nächsten Lauf wieder anders.
- **Ein Test meldet „turtle.json lädt nicht":** Vermutlich wurde die
  Datei gelöscht oder nie erzeugt. Generator-Skript ausführen (Kommando
  oben), dann Tests erneut laufen lassen.

### Begriffe
- **Deckstein:** Der einzelne Stein auf Ebene 4, der das Brett krönt.
- **Seiten-Steine:** Die drei Steine auf der Mittellinie außerhalb des
  Hauptkörpers: `(0,7,0)` links, `(26,7,0)` und `(28,7,0)` rechts.
- **Halbversetzt:** Stein steht auf halber Höhe zwischen mehreren
  Steinen der Ebene darunter (Auflage über mehrere Überlappungen).
- **Generator:** Ein Skript, das eine Datei aus Spec-Tabellen erzeugt
  (`tools/`-Ordner, läuft mit `--headless`, nie Teil des Spiels).

## T14 – Board: Positionssuche und is_tile_free

### Was wurde gebaut
- `scripts/logic/board.gd` (Klasse `Board`): Das Spielbrett. Es
  verwaltet alle 144 Steine eines Spiels an einem Ort und kennt die
  "frei"-Regel aus `docs/spec/04_datenmodelle.md`. Die Steine haben
  hier noch keine Art (`kind` ist leer) – das Verteilen der Paare
  kommt erst mit T15 (`BoardGenerator`).
- `tests/test_board.gd`: 8 automatische Tests mit kleinen
  Mini-Brettern (Einzel-Stein, Bedecken, Halbversatz, Seiten-
  Blockade) und einem großen Test: Im Turtle-Startzustand sind genau
  die 26 erwarteten Steine frei, unter anderem die beiden Seiten-
  Steine links und rechts.

### So funktioniert es (Schritt für Schritt)
1. **Aufstellen:** `board.setup(positionen)` legt für jede Position
   einen neuen `Tile` an und trägt ihn in ein Dictionary ein
   (`position_key()` → Stein). So findet `get_tile_at(x, y, z)` jeden
   Stein sofort, ohne das gesamte Brett durchsuchen zu müssen.
2. **Bedeckt-Prüfung:** Ein Stein ist bedeckt, wenn ein nicht
   entfernter Stein auf Ebene `z + 1` an `(x + dx, y + dy)` steht,
   mit `dx` und `dy` aus `-1, 0, 1`. Der Versatz ist so groß, weil
   Steine doppelt so breit/hoch wie ein Rasterfeld sind: Schon ein
   halbversetzter Stein darüber zählt als Bedeckung.
3. **Seiten-Prüfung:** Links bzw. rechts blockiert heißt: ein nicht
   entfernter Stein auf gleicher Ebene an `(x - 2, y + dy)` bzw.
   `(x + 2, y + dy)`, mit `dy` aus `-1, 0, 1`. Auch halbversetzte
   Nachbarn blockieren also.
4. **Die Regel zusammen:** Ein Stein ist frei, wenn er nicht bedeckt
   ist und NICHT beide Seiten blockiert sind – eine freie Seite
   genügt. Entfernte Steine (`removed == true`) blockieren nie und
   sind selbst nie frei.
5. **Turtle-Abnahme:** Der Test `test_turtle_startzustand` prüft den
   kompletten Turtle-Startzustand: Auf Ebene 0 sind frei die
   Endsteine der Zeilen plus die Seiten-Steine `(0,7,0)` und
   `(28,7,0)` – der mittlere rechte `(26,7,0)` ist eingeklemmt und
   blockiert. Die Zeilen `y=6` und `y=8` haben bewusst keine freien
   Endsteine, weil ihre Endsteine an die Seiten-Steine grenzen.
   Ebene 3 ist voll gedeckt, Ebene 4 (Deckstein) ist frei.

### Wo ändere ich was?
- **Die "frei"-Regel ändern:** `scripts/logic/board.gd`, Funktionen
  `is_tile_free()`, `_ist_bedeckt()` und `_ist_seitlich_blockiert()`.
  ZUERST die Tests in `tests/test_board.gd` anpassen, dann den Code.
- **Der Seiten-Abstand:** Konstante `SEITEN_ABSTAND` in
  `board.gd` (2 Rasterfelder = genau eine Steinbreite). Nie eine Zahl
  direkt im Code ändern, immer die Konstante.
- **Neues Layout testen:** Positionen in `tests/test_board.gd`
  einfach als `Vector3i`-Liste an `_brett_mit()` übergeben – dafür
  muss man kein Turtle-Layout laden.

### Typische Änderungen
- **Ich möchte, dass halbversetzte Nachbarn NICHT mehr blockieren:**
  In `_ist_seitlich_blockiert()` den `y`-Versatz von `-1..1` auf `0`
  verringern und den Test
  `test_seitliche_blockade_mit_halbversatz` anpassen. Aber Achtung:
  Das ändert das Spielgefühl und muss mit dem Auftraggeber abgestimmt
  sein (Regel steht in `04_datenmodelle.md`).
- **Ein Test meldet "falsche Anzahl freier Steine":** Vermutlich hat
  sich die Turtle-Positionstabelle geändert. Dann in
  `test_turtle_startzustand` die Liste `erwartet` neu herleiten:
  pro Stein die drei Fragen stellen – bedeckt? links blockiert?
  rechts blockiert?

### Begriffe
- **Brett (Board):** Alle Steine eines laufenden Spiels, verwaltet
  von der Klasse `Board` in `scripts/logic/board.gd`.
- **Bedeckt:** Auf dem Stein liegt ein nicht entfernter Stein der
  nächsten Ebene darüber (Versatz -1..1, Ebene z+1).
- **Blockiert (links/rechts):** Direkt links bzw. rechts (Abstand 2
  Rasterfelder, y-Versatz -1..1) steht ein nicht entfernter Stein.
- **frei:** Nicht entfernt, nicht bedeckt und links ODER rechts frei.
  Nur freie Steine darf man anklicken.
- **position_key():** Der `Vector3i`-Schlüssel `(x, y, z)` eines
- **position_key():** Der `Vector3i`-Schlüssel `(x, y, z)` eines
  Steins; so werden Steine im Dictionary wiedergefunden.

## T15 – Lösbare Verteilung (BoardGenerator)

### Was wurde gebaut
- `scripts/logic/board_generator.gd` (Klasse `BoardGenerator`):
  Verteilt die 72 Paare aus `TileSetFactory` (T11) so auf die
  Brett-Positionen, dass das Brett garantiert komplett abgeräumt
  werden kann. Nach jedem erfolgreichen Aufruf steht die
  Abräum-Lösung in `BoardGenerator.last_solution` (Paare in genau
  dieser Reihenfolge abraumen = Spiel gewinnen).
- `tests/test_board_generator.gd`: 5 automatische Tests, darunter
  der große Abnahmetest: 200 verschiedene Seeds auf dem
  Turtle-Layout – jedes Brett hat 144 Arten, und das Replay der
  Lösung räumt jedes Paar legal ab (beide Steine frei,
  `MatchRules.tiles_match`), bis das Brett leer ist.

### So funktioniert es (Schritt für Schritt)
1. **Der Trick – rückwärts denken:** Man stellt sich vor, man räumt
   ein VOLLES Brett ab und filmt das. Der Generator dreht den Film
   um: Er legt Steinpaare auf ein (scheinbar) leeres Brett, bis es
   voll ist.
2. **Ein Schritt:** `assign_kinds()` fragt beim Brett alle freien
   Steine ab (`Board.get_free_tiles()`, T14), zieht daraus zwei
   zufällige verschiedene, gibt ihnen das nächste Paar aus der
   Liste und markiert beide vorübergehend als entfernt
   (`removed = true`).
3. **Warum das garantiert klappt:** Jeder merken-Schritt wurde in
   einem Brettzustand gemacht, in dem beide Steine WIRKlich frei
   waren. Die gemerkte Reihenfolge ist deshalb automatisch eine
   legale Abräum-Reihenfolge – man muss sie nicht mal umdrehen.
4. **Am Ende:** Alle `removed`-Marken werden gelöscht; das Spiel
   startet bei einem vollen Brett.
5. **Fehlschlag:** Gibt es weniger als zwei freie Steine (z. B. ein
   2er-Stapel), bricht `assign_kinds()` mit `false` ab und setzt
   alles zurück. `generate()` versucht dann mit abgeleitetem Seed
   (`seed_value + Versuchsnummer`) neu, höchstens
   `GameConfig.GENERATOR_MAX_ATTEMPTS` (50) Mal. Derselbe
   `seed_value` erzeugt so immer dasselbe Brett.

### Wo ändere ich was?
- **Wie die Paare verteilt werden:** `scripts/logic/board_generator.gd`,
  Funktion `assign_kinds()`. ZUERST die Tests in
  `tests/test_board_generator.gd` anpassen, dann den Code.
- **Wie oft versucht wird:** Konstante `GENERATOR_MAX_ATTEMPTS` in
  `scripts/config/game_config.gd` – nie eine Zahl direkt im Code.
- **Wie die 72 Paare zusammengesetzt werden:**
  `scripts/logic/tile_set_factory.gd` (T11); der Generator hängt nur
  dran.

### Typische Änderungen
- **Ein Seed erzeugt ein kaputtes Brett:** Test
  `test_200_seeds_alle_bretter_sind_loesbar` meldet dann den
  konkreten Seed. Die Lösung muss dort Schritt für Schritt durch das
  Replay (`_replay_loesung()`) geprüft werden: Welches Paar kann
  nicht frei abraumiert werden?
- **Ich möchte mehr Versuche bei Fehlschlag:** Nur
  `GENERATOR_MAX_ATTEMPTS` in `game_config.gd` erhöhen.

### Begriffe
- **BoardGenerator:** Die Klasse in
  `scripts/logic/board_generator.gd`, die Bretter mit garantierter
  Lösbarkeit erzeugt.
- **last_solution:** Alle Paare in Abräum-Reihenfolge; sie ist der
  Beweis (und der Hilfeführer) für die Lösbarkeit.
- **Abgeleiteter Seed:** `seed_value + Versuchsnummer`; macht
  Wiederholbarkeit und neue Versuche in einem.

## T16 – Paar entfernen, Verlauf, Undo

### Was wurde gebaut
- `scripts/logic/move_history.gd` (Klasse `MoveHistory`): Der
  Zug-Verlauf des Spiels. Jeder abgeräumte Zug (die zwei Tiles
  `[a, b]`) wird oben auf einen Stapel gelegt; `pop()` nimmt den
  obersten Zug wieder herunter und liefert ihn als Array. Der Stapel
  funktioniert nach dem Stapel-Prinzip: der zuletzt abgeräumte Zug
  ist der erste, der zurückgeholt wird (wie ein echter Undo-Button).
  Dazu: `is_empty()`, `size()`, `clear()` (für ein neues Spiel).
- `scripts/logic/board.gd` (erweitert): `remove_pair(a, b)` räumt
  zwei Steine vom Brett ab (beide werden `removed = true`);
  `restore_pair(a, b)` holt sie zurück. Damit wird aus den
  "entfernten" Steinen wieder der alte Zustand – auch die "frei"-Regel
  (T14) passt sich automatisch an, weil sie `removed`-Steine ignoriert.
- `tests/test_move_history.gd`: 7 automatische Tests, darunter der
  Abnahmetest: Nach dem Entfernen werden verdeckte Steine frei, und
  nach `restore_pair()` ist das Brett zustandsidentisch zu vorher.

### So funktioniert es (Schritt für Schritt)
1. **Der Stapel:** `MoveHistory` ist wie ein Stapel Teller. `push(a, b)`
   legt einen Zug oben auf, `pop()` nimmt den obersten Zug weg und gibt
   ihn als `[Stein a, Stein b]` zurück. `pop()` auf leerem Stapel liefert
   ein leeres Array (kein Fehler).
2. **Entfernen:** `Board.remove_pair(a, b)` setzt bei beiden Steinen
   `removed = true`. Steine, die nicht am Brett stehen oder null sind,
   werden ignoriert (kein Absturz).
3. **Warum verdeckte Steine frei werden:** Die "frei"-Regel aus T14
   fragt bei jedem Nachbarn erst `removed` ab. Ein entfernter Stein
   blockiert und bedeckt nichts mehr – das steckt schon in T14,
   T16 macht es nur erst benutzbar.
4. **Undo:** Der eigentliche Undo-Button kommt mit T19/T20 (GameSession).
   Er macht dann nur zwei Schritte: `verlauf.pop()` holt das letzte
   Paar und `Board.restore_pair(a, b)` setzt `removed = false` zurück –
   der Zustand ist exakt der von vorher.

### Wo ändere ich was?
- **Wie der Verlauf gespeichert wird:** `scripts/logic/move_history.gd`,
  die Liste `_zuege`. ZUERST die Tests in
  `tests/test_move_history.gd` anpassen, dann den Code.
- **Was beim Entfernen/Wiederherstellen passiert:**
  `scripts/logic/board.gd`, Funktionen `remove_pair()` und
  `restore_pair()`.
- **Wie viele Züge maximal gemerkt werden:** Derzeit unbegrenzt.
  Falls später begrenzt werden soll: Konstante in
  `scripts/config/game_config.gd` anlegen (nie eine Zahl direkt im Code).

### Typische Änderungen
- **Undo stellt den Zustand nicht korrekt wieder her:** Test
  `test_wiederherstellen_stellt_den_zustand_wieder_her` und
  `test_entfernen_macht_verdeckte_steine_frei` prüfen genau das.
  Prüfe erst `restore_pair()` in `board.gd`, dann die Stapel-Reihenfolge
  in `move_history.gd`.
- **Ich möchte den Verlauf für den Speicher begrenzen:** Neue
  Konstante in `game_config.gd` anlegen und in `push()` prüfen, ob der
  Stapel voll ist. Zuerst die Tests anpassen.

### Begriffe
- **MoveHistory (Zug-Verlauf):** Der Stapel aller abgeräumten Züge in
  `scripts/logic/move_history.gd`; die Grundlage für Undo.
- **Stapel-Prinzip (LIFO):** "Last in, first out": Der zuletzt
  abgeräumte Zug ist der erste, der wieder zurückgeholt wird.
- **remove_pair / restore_pair:** Die beiden `Board`-Funktionen zum
  Abäumen (seit T16) und Zurückholen eines Paars.

## T17 – Hinweis-Finder (HintFinder)

### Was wurde gebaut
- `scripts/logic/hint_finder.gd` (Klasse `HintFinder`): Drei Funktionen
  für den späteren Hinweis-Button und die "festgefahren"-Erkennung:
  - `HintFinder.find_all_pairs(board)`: die Liste ALLER aktuell möglichen
    Paare, jedes Paar als `[Stein a, Stein b]`.
  - `HintFinder.find_hint(board, rng)`: EIN zufällig ausgewähltes Paar
    (oder ein leeres Array, wenn kein Paar möglich ist). `rng` ist ein
    seeded `RandomNumberGenerator` – gleicher Seed = gleiche Wahl.
  - `HintFinder.has_move(board)`: true, wenn noch irgendein Paar
    möglich ist (later Grundlage für "festgefahren" vs. "gewonnen").
- `tests/test_hint_finder.gd`: 11 automatische Tests, darunter die
  Rechenprobe "4 gleiche freie Steine = 6 Paare" und die Blumen-/
  Jahreszeiten-Sonderfälle aus T09/T10.

### So funktioniert es (Schritt für Schritt)
1. **Nur freie Steine zählen:** `find_all_pairs()` startet mit
   `Board.get_free_tiles()` (T14). Blockierte, bedeckte und entfernte
   Steine sind gar keine Kandidaten – dieselbe Regel wie beim Anklicken.
2. **In Match-Gruppen sortieren:** Jeder freie Stein wird per
   `TileKinds.match_group()` seiner Gruppe zugeordnet (Helfer
   `_gruppe_nach_matchgruppe()`). Ergebnis ist ein Dictionary:
   Gruppen-Name → Liste der Steine dieser Gruppe. So muss man später
   nur noch innerhalb einer Gruppe vergleichen und weiß schon, dass
   zwei Steine derselben Gruppe ein Paar bilden (T10).
   Steine OHNE Art werden übersprungen – zwei leere "Positionen"
   dürfen sich nicht matchen.
3. **Alle Zweier-Kombinationen bilden:** Helfer `_alle_kombinationen()`
   vergleicht in jeder Gruppe jeden Stein nur mit den Steinen hinter
   ihm. 4 gleiche Steine ergeben so (4 × 3) / 2 = 6 Paare, jedes Paar
   nur einmal.
4. **Zufalls-Hinweis:** `find_hint()` nimmt die Liste aus
   `find_all_pairs()` und zieht damit einen Index. Die Zufallszahl
   kommt NUR aus dem übergebenen Generator (`rng.randi_range()`), nie
   aus dem globalen Zufall – gleiches Ergebnis bei gleichem Seed,
   wie in den Tests verlangt.
5. **has_move():** Fragt einfach: ist `find_all_pairs()` nicht leer?
   Die Session (T19/T20) benutzt das, um einen Stillstand vom Sieg zu
   unterscheiden.

### Wo ändere ich was?
- **Wie Paare gefunden werden:** `scripts/logic/hint_finder.gd`,
  Funktion `find_all_pairs()`. ZUERST die Tests in
  `tests/test_hint_finder.gd` anpassen, dann den Code.
- **Wie der Zufalls-Hinweis gewählt wird:** `find_hint()` in derselben
  Datei. Wer z. B. "immer das erste gefundene Paar" will, tauscht nur
  diese Auswahl – die Liste darunter bleibt gleich.
- **Was als Paar gilt:** NICHT hier! Die Paarungs-Regel steckt in
  `match_rules.gd` / `tile_kinds.gd` (T09/T10) und wird hier nur über
  `match_group()` abgefragt.

### Typische Änderungen
- **Ein Test meldet "falsche Paar-Anzahl":** Prüfe zuerst, ob alle
  Steine im Test-Tisch wirklich FREI sind (Regel T14): In einer Reihe
  mit Abstand 2 blockieren sich die inneren Steine gegenseitig auf
  beiden Seiten. Für "viele Paare" muss man die Steine weit
  auseinander setzen (siehe Test `test_vier_gleiche_steine_ergeben_sechs_paare`).
- **Der Hinweis-Button (T34) soll anders wählen:** `find_hint()`
  akzeptiert jeden `RandomNumberGenerator`. Ein anderer Generator
  (anderer Seed, andere Auswahl-Methode) ändert nur die Wahl, nicht
  die Paar-Logik.

### Begriffe
- **Hinweis (Hint):** Ein konkretes mögliches Paar auf dem Brett, das
  dem Spieler gezeigt wird (later der Hinweis-Button, T34).
- **Paar-Liste (find_all_pairs):** Alle aktuell möglichen Paare;
  leer = kein Zug mehr möglich.
- **has_move:** Schnell-Frage "geht überhaupt noch etwas?" –
  Grundlage für die Zustände STUCK (festgefahren) und WON (gewonnen).
- **Seedbarer Zufall:** Zufallszahlen nur aus einem übergebenen
  `RandomNumberGenerator` – dadurch reproduzierbar und testbar.

## T18 – Mischen (Shuffler)

### Was wurde gebaut
- `scripts/logic/shuffler.gd` (Klasse `Shuffler`): Verteilt die
  verbleibenden Steine eines bis dahin festgefahrenen Spielstands neu,
  damit das Restbrett wieder GARANTIERT lösbar ist.
  - `Shuffler.shuffle(board, rng)`: true bei Erfolg. false, wenn
    weniger als zwei Steine übrig sind, die liegenden Steine sich
    nicht vollständig zu Paaren bilden lassen (z. B. eine Match-Gruppe
    mit ungerader Anzahl) oder alle Verteilungsversuche scheitern.
    Bei JEDEM Fehlschlag bleibt das Brett unverändert.
- `tests/test_shuffler.gd`: 8 automatische Tests, darunter „Steiliste
  bleibt unverändert“, „Restbrett nach dem Mischen komplett
  abräumbar“, „entfernte Steine werden nie angefasst“, der
  Blumen-/Jahreszeiten-Sonderfall und der Fehlerfall „zwei gestapelte
  Steine = Mischen unmöglich, Brett bleibt unverändert“.

### So funktioniert es (Schritt für Schritt)
1. **Liegende Steine sammeln:** Entfernte Steine werden übersprungen
   und später auch nie angefasst – beim Mischen sollen weder Steine
   auftauchen noch verschwinden.
2. **Paare bilden:** Helfer `_paare_bilden()` legt die Steine pro
   Match-Gruppe (T09) ab; je zwei Steine derselben Gruppe = ein Paar
   (Regel T10: gleiche Art ODER zwei Blumen ODER zwei
   Jahreszeiten). Hat eine Gruppe am Ende einen Rest, war ihre Anzahl
   ungerade – dann ist Mischen unmöglich und die Funktion liefert
   false, ohne das Brett anzufassen.
3. **Mini-Brett bauen:** Ein neues `Board` (T14) bekommt NUR die
   Positionen der liegenden Steine. Warum? `BoardGenerator.
   assign_kinds()` (T15) prüft am Anfang die Steinanzahl und setzt am
   Ende ALLE removed-Marken zurück – das darf das echte Restbrett
   nicht abbekommen. Die frei-Regel rechnet live aus den Positionen,
   deshalb verhält sich das Mini-Brett beim Rückwärts-Bau exakt wie
   das echte Restbrett.
4. **Garantiert lösbare Verteilung:** Der Rückwärts-Bau aus T15
   verteilt die (zuerst gemischte) Paar-Liste auf dem Mini-Brett.
   Selten kann er festfahren, deshalb wird wiederholt: Die Paare werden
   neu gemischt (`_mische_mit_rng()`, Fisher-Yates NUR mit dem
   übergebenen seeded `rng`) und neu verteilt – höchstens
   `GameConfig.GENERATOR_MAX_ATTEMPTS` Mal.
5. **Erst bei Erfolg übernehmen:** Helfer `_uebernehmen()` kopiert die
   Arten von den Mini-Brett-Steinen zurück auf die echten Steine
   (Mini-Brett und echtes Brett haben dieselben Positionen) und biegt
   die gefundene Lösung auf die ECHTEN Steine um. Danach löst
   `BoardGenerator.last_solution` das echte Restbrett vollständig ab.

### Wo ändere ich was?
- **Wie Paare aus den Reststeinen gebildet werden:**
  `scripts/logic/shuffler.gd`, Funktion `_paare_bilden()`. ZUERST die
  Tests in `tests/test_shuffler.gd` anpassen, dann den Code.
- **Wie oft verteilt wird:** `GameConfig.GENERATOR_MAX_ATTEMPTS` in
  `scripts/config/game_config.gd` – die Zahl steht nicht selbst im
  Shuffler.
- **Was als Paar gilt:** NICHT hier! Die Regel steckt in
  `match_rules.gd` / `tile_kinds.gd` (T09/T10) und wird hier nur über
  `match_group()` abgefragt.

### Typische Änderungen
- **Ein Test meldet „Mischen sollte gelingen“:** Prüfe zuerst, ob die
  verbleibenden Steine wirklich komplett zu Paaren bilden lassen –
  jede Match-Gruppe braucht eine gerade Anzahl. Sonst liefert der
  Mischer korrekt false (Brett bleibt unverändert).
- **Mischen dauert oder scheitert oft:** Prüfe die frei-Regel (T14):
  Der Rückwärts-Bau sucht immer zwei FREIE Steine. Bei sehr spitzen
  Restbrettern (z. B. viele Gestapeltes) hilft evtl. ein höheres
  `GENERATOR_MAX_ATTEMPTS`.

### Begriffe
- **Midgame-Zustand:** Ein Spielstand mitten in der Partie – einige
  Paare sind schon weg, der Rest liegt noch. Genau dafür ist der
  Mischer da.
- **Steiliste:** Die Menge der Arten aller liegenden Steine. Beim
  Mischen bleibt sie unverändert – es wird nur NEU verteilt.
- **Mini-Brett:** Ein temporäres Brett nur mit den verbleibenden
  Positionen, auf dem die neue, garantiert lösbare Verteilung
  berechnet wird, damit entfernte Steine nie angefasst werden.

## T19 – GameSession: Auswahl und Zugablauf

### Was wurde gebaut
`scripts/logic/game_session.gd` – die Klasse `GameSession` (`extends
RefCounted`, kein Node) verwaltet EIN einzelnes Spiel: `start()`
erzeugt das Brett und `on_tile_clicked()` verarbeitet Klicks auf
Steine. Jedes Ereignis wird als Signal gemeldet, an das später die
Spielansicht (BoardView, T22) andocken kann.

### So funktioniert es (Schritt für Schritt)
1. **Start:** `start(layout, seed_value)` erzeugt das Brett mit
   `BoardGenerator.generate()` (T15). Gleicher Seed ⇒ gleiches
   Brett. Auswahl und Zug-Verlauf werden geleert.
2. **Klick-Regeln** in `on_tile_clicked(tile)`, der Reihe nach:
   - Stein ist nicht frei (bedeckt oder eingeklemmmt, Regel T14)
     ⇒ Signal `blocked_tile_clicked`, sonst nichts.
   - Klick auf den schon gewählten Stein ⇒ Abwählen,
     Signal `tile_deselected`.
   - Nichts gewählt ⇒ Stein wählen, Signal `tile_selected`.
   - Freier Partner (MatchRules, T10 ⇒ Ja) ⇒ beide Steine werden
     vom Brett entfernt (`Board.remove_pair()`, T16), der Zug in
     den Undo-Verlauf geschrieben (`MoveHistory.push()`, T16)
     und `pair_removed(a, b)` gemeldet.
   - Anderer freier Stein (passt nicht) ⇒ `invalid_selection(alt,
     neu)` – danach ist der NEUE Stein gewählt.
3. **Auswahl-Zustand:** Die Session merkt sich höchstens EINEN
   gewählten Stein in `_ausgewaehlter`. Das ist kein Stein-Feld –
   der Stein selbst weiß nichts über die Auswahl.

### Wo ändere ich was?
- Klick-Regeln ändern: `on_tile_clicked()` und die Helfer
  `_waehle()`, `_abwaehlen()`, `_entferne_paar()` – zuerst die
  Tests in `tests/test_game_session.gd` anpassen.
- Neue Signale: nur in `game_session.gd` deklarieren.

### Typische Änderungen
- **Ein Test meldet „falsches Signal“:** Prüfe die Reihenfolge der
  Regeln in `on_tile_clicked()`. Wichtig: Abwählen (gleicher
  Stein) hat Vorrang vor „Paar prüfen“ – sonst würde ein zweiter
  Klick auf den gewählten Stein als unpassendes Paar gewertet.
- **„Tile hat keine selected-Eigenschaft“-Fehler:** Die Auswahl
  liegt in der Session (`_ausgewaehlter`), nicht am Stein. Im
  Test wird die Auswahl über das Abwähl-Signal belegt.

### Begriffe
- **Session:** Die Spiel-Sitzung (`GameSession`) – ein laufendes
  Spiel mit Brett, Auswahl und Zug-Verlauf.
- **Zug-Verlauf (MoveHistory):** Liste aller entfernten Paare –
  die Grundlage für Undo (T20). T19 schreibt nur hinein.
- **Signale:** Benachrichtigungen der Session an die Außenwelt
  (z. B. die spätere Bildansicht). Die Session zeichnet selbst nichts.

## T20 – GameSession: Zustände, Zähler, Zeit, Hinweis, Undo, Mischen

### Was wurde gebaut
`scripts/logic/session_counters.gd` – die Klasse `SessionCounters`
bündelt alle Zähler einer Partie (`hints`, `undos`, `shuffles`,
`elapsed_seconds`, `pairs_removed`, `reset()`). Die bestehende
`GameSession` (`scripts/logic/game_session.gd`) wurde um die T20-Teile
erweitert: Spielzustand (PLAYING / PAUSED / WON / STUCK),
Spielende-Erkennung, Pause, Zeit, Hinweis, Undo, Mischen und Aufgeben.

### So funktioniert es (Schritt für Schritt)
1. **Zustand:** `zustand` startet mit `PLAYING`. Jeder Wechsel geht
   über `_setze_zustand()` und meldet `state_changed(new_state)`.
   Klicks, Hinweise, Pause-Steuerung und `tick()` prüfen den Zustand
   und ignorieren Aufrufe, die im aktuellen Zustand nicht sinnvoll
   sind (z. B. Klick in der Pause).
2. **Spielende:** Nach jedem entfernten Paar prüft `_ende_pruefen()`:
   - Alle Steine weg (`remaining_count() == 0`) ⇒ WON und
     `game_finished(ergebnis)` mit `won = true`.
   - Steine übrig, aber kein freies passendes Paar
     (`HintFinder.has_move()`, T18) ⇒ STUCK und
     `no_move_available`. Undo oder Mischen führen zurück nach
     PLAYING; erst `give_up()` beendet das Spiel dann mit
     `won = false`.
3. **Zeit:** `tick(delta)` wird pro Frame von der UI aufgerufen und
   zählt die Sekunden hoch – aber nur im Zustand PLAYING. Pause und
   Spielende stoppen die Zeit damit automatisch mit.
4. **Hinweise:** `request_hint()` sucht ein zufälliges freies
   passendes Paar (`HintFinder.find_hint()` mit dem eigenen `_rng`,
   gesät aus dem Start-Seed) und meldet `hint_shown(a, b)`.
   `request_all_pairs()` meldet alle Paare mit `hints_shown(pairs)` –
   zählt aber nur als EINER Hinweis (`zaehler.hints += 1`).
5. **Undo:** `undo()` holt das letzte Paar aus dem Zug-Verlauf
   (`MoveHistory.pop()`, T16) und legt es mit
   `Board.restore_pair()` zurück. Der Zähler `undos` steigt, die
   Auswahl wird geleert, ein STUCK-Zustand wird verlassen.
6. **Mischen:** `shuffle()` verteilt die liegenden Steine neu
   (`Shuffler.shuffle()`, T17 – garantiert lösbar). Nur bei Erfolg
   steigt `shuffles`; STUCK wird verlassen.
7. **Ergebnis:** `game_finished(result)` liefert immer dasselbe
   Dictionary (Dokument 04):
   `{won, seconds, hints, undos, shuffles, layout_id, theme_id}`.

### Wo ändere ich was?
- Neue Regel für Pause/Ende/Hinweise: zuerst einen Test ergänzen –
  für Spielende/Zustände in `tests/test_game_session_end.gd`, für
  Zähler und Hilfsfunktionen (Hinweise, Undo, Mischen, Festgefahren,
  Aufgeben) in `tests/test_game_session_hilfen.gd` – dann
  `game_session.gd`. Beide Testdateien erben von
  `tests/session_end_helfer.gd` (Session-Aufbau und Signal-Zähler;
  der Runner überspringt die Datei, ihr Name beginnt nicht mit
  `test_`).
- Neue Zähler: in `session_counters.gd` hinzufügen und in
  `_spiele_beendet()` ins Ergebnis-Dictionary aufnehmen (und in
  Dokument 04 nachlesen, ob die Felder passen).

### Typische Änderungen
- **„Could not find class SessionCounters“:** Godot registriert neue
  `class_name`-Klassen erst nach einem Import-Lauf
  (`godot --headless --path . --import`) – gilt für jede neue Klasse.
- **Test meldet „falsche Signal-Anzahl“:** Die Signal-Zähler im Test
  laufen über die ganze Session. Vor einer Teil-Prüfung den Zähler
  zurücksetzen (siehe STUCK-Test) statt die alten Werte mitzuzählen.

### Begriffe
- **Festgefahren (STUCK):** Es sind noch Steine übrig, aber kein
  freies, zueinander passendes Paar – ohne Mischen oder Undo ist das
  Spiel nicht mehr zu Ende zu bringen.
- **SessionCounters:** Alle Zahlen dieser einen Partie an einem Ort –
  Grundlage für das Ergebnis-Dictionary und später die Statistik.
- **Ergebnis-Dictionary:** Das feste Datenpaket (siehe Dokument 04),
 mit dem die Partie abgeschlossen wird: gewonnen/verloren,
  Zeit, Hinweise, Undos, Mischungen, Layout und Theme.
