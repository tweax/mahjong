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