# Test-Report

Befunde und Ergebnisse aus manuellen und automatischen Tests uebersamtlicher
Phasen. Diese Datei wird mit T28 (Skalierungstest) angelegt und von T52, T53
und T61 erweitert.

## T28 – Skalierungstest Phase 3

### Automatische Pruefungen (bereits durchgefuehrt)

- Kompletter Testlauf (`& $env:GODOT_BIN --headless --path . -s res://tests/run_tests.gd`):
  alle Tests PASS. Die Rechnung hinter „Brett unverzerrt, zentriert, vollstaendig
  sichtbar" ist automatisiert abgedeckt durch `tests/test_frame_calculator.gd`
  (Spielbereich bei sieben Fenstergroessen) und `tests/test_board_fit.gd`
  (Brett-Skalierung und Zentrierung).
- Secret-Scan (`tools/check_secrets.gd`): BESTANDEN.
- Start von `scenes/game.tscn` im Headless-Modus ohne ERROR und WARNING.

### Manuelle Pruefung (durchgefuehrt und bestaetigt)

Voraussetzung: Das Spiel mit `& $env:GODOT_BIN --path .` starten und mit den
Tasten F1 bis F7 die sieben Fenstergroessen durchschalten (ResolutionTester,
nur im Debug-Build; seit T28 auch in der Spiel-Szene eingebunden).

| # | Taste | Fenstergroesse | Verhaeltnis | Brett unverzerrt, zentriert, vollstaendig sichtbar | Steine klickbar | Brett+HUD gleich gross und gleiche Position wie bei 16:9 gleicher Hoehe (nur breite Formate) | Befund |
|---|-------|----------------|-------------|------------------------------------------------------|-----------------|-----------------------------------------------------------------------------------------------|--------|
| 1 | F1    | 1280x720       | 16:9        | ok | ok | –   | ok |
| 2 | F2    | 1920x1080      | 16:9        | ok | ok | –   | ok |
| 3 | F3    | 1920x1200      | 16:10       | ok | ok | –   | ok |
| 4 | F4    | 2560x1080      | 21:9        | ok | ok | ok | ok |
| 5 | F5    | 3440x1440      | 21:9        | ok | ok | ok | ok |
| 6 | F6    | 3840x2160      | 16:9        | ok | ok | –   | ok |
| 7 | F7    | 3840x1080      | 32:9        | ok | ok | ok | ok |

Status: Manuelle Pruefung durchgefuehrt und vom Entwickler bestaetigt: In
allen sieben Fenstergroessen bleibt das Brett unverzerrt, zentriert und
vollstaendig sichtbar; die Steine sind klickbar. Bei den breiten Formaten
(21:9 und 32:9) sind Brett und HUD genauso groß und liegen an derselben
Stelle wie bei 16:9 gleicher Hoehe, nur der Hintergrund ist breiter.
Keine Fehler gefunden, nichts zu beheben. T28 damit abgeschlossen.