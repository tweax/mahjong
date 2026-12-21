# Tests

Dieser Ordner enthält den Test-Runner und die Testdateien des Projekts.

Hinweis: Godot-Pfad einmalig als Umgebungsvariable GODOT_BIN setzen (der
Pfad selbst gehört nicht ins Repository).

## Wie starte ich die Tests?

Einmalig vor dem ersten Testlauf (baut den Cache für `class_name`-Klassen wie
`TestBase`):

```
godot --headless --path . --import
```

Dann im Projektordner (dort, wo `project.godot` liegt) im Terminal ausführen:

- **Windows:** `godot.exe --headless --path . -s res://tests/run_tests.gd`
- **Linux:** `godot --headless --path . -s res://tests/run_tests.gd`

(`godot`/`godot.exe` durch den Pfad zu deiner Godot-4.8-Datei ersetzen. Den
Beispiel-Pfad bitte ohne persönlichen Benutzernamen aufschreiben, z. B. mit
`...` am Anfang.)

- `--headless` startet Godot ohne Fenster (schneller, läuft auch auf Servern).
- `-s res://tests/run_tests.gd` sagt Godot: "Führe dieses Skript als eigenes
  Programm aus."
- **Ergebnis:** Am Ende erscheint `PASS - alle Tests ok` (Exit-Code 0) oder
  `FAIL - mindestens ein Test hat Fehler` (Exit-Code 1).

## Wie baue ich einen neuen Test?

1. Neue Datei `tests/test_thema.gd` anlegen (Name MUSS mit `test_` anfangen).
2. Inhalt: `extends TestBase`, dann eine Methode pro Testfall:
   `func test_beschreibung() -> void:` mit `assert_true(...)` oder `assert_eq(...)`-Aufrufen.
3. Speichern und den Befehl von oben erneut ausführen. Der Runner findet
   die neue Datei automatisch - es muss nirgends etwas eingetragen werden.

Wichtig: `test_base.gd` passt zwar auf das Muster `test_*.gd`, ist aber die
Hilfsklasse für alle Tests (erkennbar am Namen `test_base.gd`) und wird vom
Runner übersprungen.

## Secret-Scan (vor jedem Commit)

Der Secret-Scan prueft das Repository auf sensible Daten und verbotene
Dateinamen. Befehl im Projektordner:

- **Windows:** `godot.exe --headless --path . -s res://tools/check_secrets.gd`
- **Linux:** `godot --headless --path . -s res://tools/check_secrets.gd`

Optional prueft `-- --history` zusaetzlich den gesamten Git-Verlauf.
Ergebnis: `Secret-Scan BESTANDEN` (Exit-Code 0) oder `Secret-Scan
FEHLGESCHLAGEN` mit Liste der Funde (Exit-Code 1). Gefundene Werte werden
absichtlich nie im Klartext angezeigt. Details:
`docs/handbuch/01_phase_1_setup.md` (Abschnitt T04).

## Aufbau

| Datei | Aufgabe |
|---|---|
| `run_tests.gd` | Der Runner: findet Tests, ruft sie auf, wertet aus, setzt den Exit-Code. |
| `test_base.gd` | Hilfsklasse `TestBase` mit `assert_true`, `assert_eq` und der Fehlerliste `failures`. Kein Test selbst. |
| `test_sanity.gd` | Beispieltests zum Üben und als Beweis, dass der Runner funktioniert. |
| `test_secret_scanner.gd` | Tests fuer den Secret-Scanner (`tools/secret_scanner.gd`): jeder Muster-Treffer und harmlose Texte. |
| `README.md` | Diese Datei. |

## Ausgabe verstehen

Pro Testfall erscheint eine Zeile:

```
PASS test_sanity.gd.test_rechenarten
FAIL test_sanity.gd.test_beispiel
    -> 2 + 2 muss 4 ergeben (erwartet: 4, erhalten: 5)
```

`FAIL` bedeutet: Mindestens eine Prüfung in dieser Methode hat angeschlagen.
Die Meldung unter der Zeile erklärt, was erwartet und was erhalten wurde.
