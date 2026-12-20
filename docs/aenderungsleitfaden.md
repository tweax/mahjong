# Änderungsleitfaden

Die Tabelle beantwortet: "Ich möchte etwas ändern -> wo?" Neue Zeilen
kommen mit jeder Aufgabe dazu. Alle einstellbaren Zahlenwerte stehen
an einem Ort: `scripts/config/game_config.gd`.

## Einstellungen (game_config.gd)

| Ich möchte ... | Datei | Konstante / Funktion | Hinweis |
|---|---|---|---|
| Die Steine größer oder kleiner machen | `scripts/config/game_config.gd` | `TILE_SIZE` **und** `CELL_SIZE` | Beide zusammen ändern: `CELL_SIZE` muss die Hälfte von `TILE_SIZE` sein |
| Den Hinweis länger/kürzer leuchten lassen | `scripts/config/game_config.gd` | `HINT_DURATION` | Wert in Sekunden |
| Das Spielfeld größer/rechnerisch anpassen | `scripts/config/game_config.gd` | `REFERENCE_SIZE` | Passend auch `project.godot` prüfen |
| Das Brett mehr/weniger Spielbereich nutzen | `scripts/config/game_config.gd` | `BOARD_FILL_RATIO` | Wert zwischen 0 und 1 |
| Animationen schneller/langsamer machen | `scripts/config/game_config.gd` | `ANIMATION_DURATION` | Wert in Sekunden |
| Den Stapel-Look (Versatz der Ebenen) ändern | `scripts/config/game_config.gd` | `LAYER_OFFSET` | Negative Werte = nach oben/links |
| Mehr Sicherheitsversuche bei der Brett-Verteilung | `scripts/config/game_config.gd` | `GENERATOR_MAX_ATTEMPTS` | Ganze Zahl |
| Die Mindest-Fenstergröße ändern | `scripts/config/game_config.gd` | `MIN_WINDOW_SIZE` | Kommt mit T08 zum Einsatz |

## Startfenster und Darstellung

| Ich möchte ... | Datei | Konstante / Funktion | Hinweis |
|---|---|---|---|
| Die Startfenstergröße ändern | `project.godot` | `window/size/viewport_width` / `viewport_height` | Standard 1920x1080 |
| Das Verhalten bei breiten Fenstern ändern | `project.godot` | `window/stretch/aspect` | `expand` zeigt mehr Hintergrund |
| Stein-Art-IDs oder Anordnung ändern | `data/layouts/` | Layout-JSON-Dateien | Kommt mit T13 |

## Log und Ereignisse (Autoloads)

| Ich möchte ... | Datei | Konstante / Funktion | Hinweis |
|---|---|---|---|
| Das Präfix einer Log-Meldung ändern | `autoload/game_log.gd` | `PREFIX_INFO`, `PREFIX_WARN`, `PREFIX_ERROR` | Wirkt auf alle Ausgaben dieser Stufe |
| Ein neues Log-Level ergänzen (z. B. DEBUG) | `autoload/game_log.gd` | neue Funktion | Nach dem Muster von `info()` ergänzen |
| Ein neues Spielereignis ergänzen | `autoload/game_events.gd` | neue `signal`-Zeile | Nur Deklaration, keine Logik |
| Einen Autoload ein- oder ausschalten | `project.godot` | Abschnitt `[autoload]` | `*` vor dem Pfad = aktiv |

## Regeln, Tests, Werkzeug

| Ich möchte ... | Datei | Konstante / Funktion | Hinweis |
|---|---|---|---|
| Eine Spielregel ändern (z. B. "frei") | `scripts/logic/` | z. B. `is_tile_free()` | Kommt ab Phase 2; Regeln sind dort kommentiert |
| Einen Test ergänzen | `tests/test_thema.gd` | neue `test_`-Methode | Anleitung in `tests/README.md` |
| Den Test-Runner erweitern | `tests/run_tests.gd` | z. B. `find_test_files()` | Nur dort, wenn nötig, nachfragen |
| Das Secret-Scan-Muster ändern | `tools/secret_scanner.gd` | Muster-Liste | Doku: `docs/spec/06_git_und_sicherheit.md` |
| Die Git-Regeln ändern | `docs/spec/06_git_und_sicherheit.md` | – | Abstimmung mit dem Auftraggeber |