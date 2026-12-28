# 04 – Datenmodelle

## Steinarten (StringName-IDs = Dateinamen der Grafiken)
| Gruppe | IDs | Exemplare je ID |
|---|---|---|
| Zeichen | `character_1` bis `character_9` | 4 |
| Bambus | `bamboo_1` bis `bamboo_9` | 4 |
| Kreise | `circle_1` bis `circle_9` | 4 |
| Winde | `wind_east`, `wind_south`, `wind_west`, `wind_north` | 4 |
| Drachen | `dragon_red`, `dragon_green`, `dragon_white` | 4 |
| Blumen | `flower_1` bis `flower_4` | 1 |
| Jahreszeiten | `season_1` bis `season_4` | 1 |

42 IDs, 144 Steine (34x4 + 4 + 4). 72 Paare.

**Match-Gruppe** (`TileKinds.match_group`): `flower_*` wird `flower`, `season_*` wird `season`, alle anderen ihre eigene ID. Zwei Steine passen, wenn die Match-Gruppen gleich sind und es zwei verschiedene Steine sind.

## Tile
`Tile` (RefCounted): `kind: StringName`, `x: int`, `y: int`, `z: int`, `removed: bool`. `position_key() -> Vector3i`.

## Koordinaten und Regel "frei"
- Halbfeld-Raster: Ein Stein belegt 2x2 Zellen. `x` nach rechts, `y` nach unten, `z` = Ebene (0 unten).
- Stein A **überlappt** Stein B, wenn `abs(dx) < 2` und `abs(dy) < 2`.
- **Bedeckt:** Es gibt einen nicht entfernten Stein auf `z+1` an `(x+dx, y+dy)` mit `dx, dy` in {-1, 0, 1}.
- **Links blockiert:** nicht entfernter Stein auf gleichem `z` an `(x-2, y+dy)`, `dy` in {-1, 0, 1}. **Rechts blockiert:** analog `x+2`.
- **Frei** = nicht bedeckt UND (links nicht blockiert ODER rechts nicht blockiert).
- Je Position (Ursprung) höchstens ein Stein. Lookup über `Dictionary[Vector3i, Tile]`.

## Layout-Datei (`data/layouts/*.json`)
```json
{
  "format_version": 1,
  "id": "turtle",
  "name": "Turtle",
  "grid": { "cols": 30, "rows": 16 },
  "tiles": [ [2,0,0], [4,0,0] ]
}
```
`tiles` = Liste von `[x, y, z]`. Validierung (`LayoutLoader.validate`, liefert Fehlerliste):
1. `format_version == 1`, `id` und `name` nicht leer, `id` nur `a-z0-9_`.
2. Steinanzahl gerade und > 0.
3. Alle Werte ganzzahlig, `x,y,z >= 0`, im Grid (`x+2 <= cols`, `y+2 <= rows`).
4. Keine Überlappung (gleiches `z`, `abs(dx)<2` und `abs(dy)<2`).
5. Jeder Stein mit `z > 0` liegt auf mindestens einem Stein der Ebene darunter.

Die Datei-ID entspricht dem Dateinamen ohne `.json`.

## Turtle-Layout (144 Steine)
Ebene 0 (87 Steine), Reihen mit `y`, `x` von-bis in 2er-Schritten:
| y | x von | x bis | Anzahl |
|---|---|---|---|
| 0 | 2 | 24 | 12 |
| 2 | 6 | 20 | 8 |
| 4 | 4 | 22 | 10 |
| 6 | 2 | 24 | 12 |
| 8 | 2 | 24 | 12 |
| 10 | 4 | 22 | 10 |
| 12 | 6 | 20 | 8 |
| 14 | 2 | 24 | 12 |
Plus 3 Seitensteine: `(0,7,0)`, `(26,7,0)`, `(28,7,0)`.
Ebene 1: x = 8..18, y = 2..12 (2er-Schritte), 6x6 = 36. Ebene 2: x = 10..16, y = 4..10, 4x4 = 16. Ebene 3: x = 12,14, y = 6,8, 4 Steine. Ebene 4: `(13,7,4)`, 1 Stein. Summe 87+36+16+4+1 = 144.

## Theme-Namensschema
- Ordner `Themes/<ThemeName>/`, Name ASCII, ohne Leerzeichen und Umlaute (z. B. `Herbst`, `Standard`).
- Pflichtdateien: 42 PNGs, Name = `<kind_id>.png`, **komplett kleingeschrieben** (z. B. `bamboo_3.png`, `wind_east.png`, `flower_2.png`).
- Format: PNG, RGBA, empfohlen 256x352 px (Seitenverhältnis 8:11), Stein füllt das Bild bis zum Rand, transparenter Hintergrund. Andere Größen werden mit gleichem Seitenverhältnis skaliert, bei abweichendem Seitenverhältnis Warnung.
- Optional `theme.json`: `{ "display_name": "Herbst", "author": "Name" }`. Ohne Datei gilt der Ordnername als Anzeigename. Kein Chinesisch in Metadaten.
- Optionaler Hintergrund (K31, Teil 1 von 2 – nur Daten/Loader, keine Anzeige): Der Theme-Ordner darf `background.png` enthalten (Dateiname **komplett kleingeschrieben**), empfohlen **3840x1620 px**, Motiv in der Bildmitte (das HUD liegt links bzw. oben). Zusätzlich sind in `theme.json` die Felder `"background_color"` und `"background_color_bottom"` als Hex-Text erlaubt. Auswahl-Reihenfolge: Bild, sonst Farbe oder senkrechter Verlauf aus zwei Farben, sonst Standardverlauf. Alles optional – ein Theme ohne diese Angaben bleibt gültig; `background.png` wird nicht als fremde Datei beanstandet.
  Beispiel `theme.json`: `{ "display_name": "Herbst", "author": "Name", "background_color": "#2d4a2b", "background_color_bottom": "#1a2e18" }`.
- Prüfung gegen die **tatsächliche Dateiliste** (`DirAccess.get_files()`), nicht per `file_exists`, damit Fehler in der Groß-/Kleinschreibung auch unter Windows auffallen.

## Spielstand (`user://savegame.json`)
```json
{
  "version": 1, "layout_id": "turtle", "theme_id": "Standard", "seed": 12345,
  "elapsed_seconds": 123.4, "hints": 1, "undos": 0, "shuffles": 0,
  "tiles": [ { "kind": "bamboo_3", "x": 2, "y": 0, "z": 0, "removed": false } ],
  "history": [ [0, 5] ]
}
```
`history` verweist auf Indizes in `tiles`. Fehlerhafte oder fremde Version: ignorieren und Warnung.

## Statistik (`user://stats.json`)
`{ "version": 1, "games_started": 0, "wins": 0, "best_time_seconds": -1, "themes_played": [], "layouts_won": [] }`

## Einstellungen (`user://settings.cfg`, ConfigFile)
`[audio] master, music, sfx` (0.0-1.0) · `[display] fullscreen, window_mode, width, height` · `[game] theme_id, hint_style (pulse|outline), last_layout_id, dim_blocked_tiles (bool, Standard true)` · `[ui] language (de|en)`.

## Ergebnis einer Partie (Dictionary, Signal `game_finished`)
`{ won: bool, seconds: float, hints: int, undos: int, shuffles: int, layout_id: String, theme_id: String }`

## Achievements (`data/achievements.json`, Stufe 2)
Liste von `{ id, name_key, desc_key, type, value }`. Typen: `wins_total` (value N), `win_no_hint`, `win_no_undo`, `win_flawless` (weder Hinweis, Undo noch Mischen), `win_under_seconds` (value Sekunden), `themes_played` (value N), `layouts_won_all`.
| ID (Steam-API-Name) | Name | Bedingung |
|---|---|---|
| `ACH_FIRST_WIN` | Erster Sieg | 1 Sieg |
| `ACH_WINS_10` | Zehn Siege | 10 Siege |
| `ACH_WINS_50` | Fünfzig Siege | 50 Siege |
| `ACH_WINS_100` | Hundert Siege | 100 Siege |
| `ACH_NO_HINT` | Ohne Hilfe | Sieg ohne Hinweis |
| `ACH_NO_UNDO` | Kein Zurück | Sieg ohne Undo |
| `ACH_FLAWLESS` | Makellos | Sieg ohne Hinweis, Undo und Mischen |
| `ACH_FAST_10` | Flott | Sieg unter 10 Minuten (600 s) |
| `ACH_FAST_5` | Blitzschnell | Sieg unter 5 Minuten (300 s) |
| `ACH_THEMES_3` | Modebewusst | 3 verschiedene Themes gespielt |
| `ACH_ALL_LAYOUTS` | Alle Bretter | Jedes vorhandene Layout gewonnen (zählt erst ab 2 Layouts) |

## Sound-Liste (`assets/audio/sfx/<name>.wav`, 44100 Hz, 16 Bit, mono)
| Name | Zweck | Platzhalter-Ton |
|---|---|---|
| `sfx_select` | Stein gewählt | 660 Hz, 0.08 s |
| `sfx_match` | Paar entfernt | 523 Hz dann 784 Hz, 0.25 s |
| `sfx_invalid` | Ungültiger Zug | 180 Hz Rechteck, 0.2 s |
| `sfx_hint` | Hinweis | 880 Hz, 2x 0.12 s |
| `sfx_shuffle` | Mischen | Sweep 300 auf 600 Hz, 0.4 s |
| `sfx_undo` | Rückgängig | Sweep 600 auf 400 Hz, 0.2 s |
| `sfx_win` | Sieg | Arpeggio C-E-G-C, 0.8 s |
| `sfx_lose` | Keine Züge | Sweep 400 auf 200 Hz, 0.6 s |
| `sfx_click` | Menüklick | 1000 Hz, 0.03 s |
Optional `assets/audio/music/music_ambient.wav` (ruhig, Loop).

## Eingabeaktionen (InputMap)
- `select`: Enter, linke Maustaste, Gamepad A (Button 0).
- `hint`: H, Gamepad Y (Button 3).
- `undo`: U, Strg+Z, Gamepad X (Button 2). Strg+Z wird mit `keycode` statt `physical_keycode` eingetragen (deutsches Layout).
- `shuffle`: S.
- `show_all_pairs`: A.
- `pause`: P, Esc, Gamepad Start (Button 6).
- `new_game`: N.
- `cursor_left/right/up/down`: Pfeiltasten und D-Pad.

Hinweise: WASD entfällt (`S` und `A` würden mit `shuffle` und `show_all_pairs` kollidieren). Eine Aktion `menu` gibt es nicht.
