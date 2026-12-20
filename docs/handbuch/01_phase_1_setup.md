# Handbuch – Phase 1: Projekt-Setup und Grundgerüst

Dieses Handbuch erklärt, was in Phase 1 gebaut wurde und wie man es ändert.
Einfache Sprache, mit Dateinamen und Funktionsnamen. Für den Einstieg siehe
später `00_einstieg.md` (wird in Aufgabe T05 angelegt).

## T01 – Projekt anlegen, Fenster- und Skalierungseinstellungen

### Was wurde gebaut
- `project.godot`: die Projektdatei von Godot. Sie heißt so und liegt im
  Hauptordner des Projekts. Darin stehen alle wichtigen Grundeinstellungen.
- Ordnerstruktur: alle Ordner aus `docs/spec/02_ordnerstruktur.md` wurden
  angelegt. Leere Ordner enthalten eine Datei `.gitkeep`, damit Git sie
  behalten darf (Git speichert sonst leere Ordner nicht).

### So funktioniert es (Schritt für Schritt)
1. Godot 4.8 starten und dann auf "Importieren" klicken.
2. Die Datei `project.godot` auswählen und öffnen.
3. Das Projekt öffnet ohne Fehler. Über "Projekt > Projekteinstellungen"
   sind die folgenden Werte sichtbar:
   - **Anzeige > Fenster > Viewport-Breite/-Höhe:** 1920 x 1080.
     Das ist die Referenzgröße, also die Größe des Spielfelds in 16:9.
   - **Anzeige > Fenster > Streckungsmodus:** `canvas_items`.
     Das Spielfeld wird scharf auf jede Fenstergröße skaliert.
   - **Anzeige > Fenster > Streckungsverhältnis:** `expand`.
     Breitere Fenster (21:9, 32:9) zeigen mehr Hintergrund statt schwarzer
     Balken. Das Spielfeld selbst bleibt unverändert.
   - **Rendering > Renderer > Rendering-Methode:** `gl_compatibility`
     (Compatibility). Der einfache Renderer, der auf alter Hardware läuft
     und für 2D-Spiele völlig ausreicht.
   - **Rendering > Texturen > Canvas-Texturen > Standard-Texturfilter:**
     `Linear Mipmap`. In der Datei steht dafür die Zahl `2`. Mipmap sorgen
     dafür, dass verkleinerte Steine scharf bleiben und nicht flimmern.

### Wo ändere ich was?
- Fenstergröße, Streckmodus, Renderer, Texturfilter:
  Datei `project.godot` (oder im Editor: Projekt > Projekteinstellungen).
- Die Zahl hinter `textures/canvas_textures/default_texture_filter` bedeutet:
  0 = Nearest, 1 = Linear, **2 = Linear Mipmap**, 3 = Nearest Mipmap.
  (Diese Zuordnung wurde direkt in Godot 4.8 nachgeprüft.)
- Spätere einstellbare Werte (Steingröße, Hinweisdauer usw.) kommen in
  Aufgabe T05 in `scripts/config/game_config.gd`.

### Typische Änderungen
- **Ich möchte ein größeres Startfenster:** `project.godot`, Werte
  `window/size/viewport_width` und `window/size/viewport_height` ändern.
  Achtung: 1920x1080 ist bewusst so, siehe Spezifikation `01_technik.md`.
- **Ich sehe schwarze Balken bei breitem Fenster:** Prüfen, ob
  `window/stretch/aspect="expand"` in `project.godot` steht.

### Begriffe
- **Viewport:** Die Zeichenfläche des Spiels in Pixeln (hier 1920x1080).
- **Stretch Mode / Streckmodus:** Wie das Spiel auf die tatsächliche
  Fenstergröße skaliert wird.
- **Renderer:** Das Programm, das die Grafik berechnet. "Compatibility" ist
  die einfachste und ältere Variante, gut für 2D.
- **Mipmap:** Verkleinerte Kopien einer Textur in mehreren Größen. Sie
  verhindern, dass kleine Texturen flimmern oder unscharf werden.
- **.gitkeep:** Eine leere Datei. Git ignoriert leere Ordner; mit dieser
  Datei bleibt der Ordner im Repository erhalten.
- **.gitkeep:** Eine leere Datei. Git ignoriert leere Ordner; mit dieser
  Datei bleibt der Ordner im Repository erhalten.

## T02 – Test-Runner-Gerüst

### Was wurde gebaut
- `tests/test_base.gd`: die Hilfsklasse `TestBase` für alle Tests. Sie
  stellt `assert_true()` und `assert_eq()` bereit und sammelt Fehler in der
  Liste `failures`.
- `tests/run_tests.gd`: der Runner. Er sucht alle Dateien `tests/test_*.gd`,
  ruft in jeder Datei alle Methoden mit Präfix `test_` auf und meldet pro
  Methode `PASS` oder `FAIL`.
- `tests/test_sanity.gd`: drei Beispieltests (Rechnen, Texte, Listen), die
  den Aufbau zeigen und den Runner selbst prüfen.
- `tests/README.md`: Kurzanleitung zum Starten und Erweitern der Tests.

### So starte ich die Tests
1. Einmalig vor dem ersten Lauf (baut den Cache für `class_name`-Klassen):
   `godot --headless --path . --import`
2. Dann (Windows): `godot.exe --headless --path . -s res://tests/run_tests.gd`
   oder (Linux): `godot --headless --path . -s res://tests/run_tests.gd`
3. Am Ende erscheint `PASS - alle Tests ok` (Exit-Code 0) oder
   `FAIL - mindestens ein Test hat Fehler` (Exit-Code 1). Der Exit-Code
   lässt sich z. B. für spätere Automatisierung auswerten.

### So baue ich einen neuen Test
1. Neue Datei `tests/test_thema.gd` anlegen (Name muss mit `test_` anfangen).
2. Erste Zeile: `extends TestBase`.
3. Pro Testfall eine Methode `func test_beschreibung() -> void:` mit
   `assert_true(...)` oder `assert_eq(...)`-Aufrufen. Der Runner findet sie
   automatisch; nirgends muss ein Name eingetragen werden.

### Wo ändere ich was?
- Neuer Testfall: neue `test_`-Methode in der passenden `test_*.gd`-Datei.
- Neue Prüf-Funktion (z. B. `assert_not_null`): in `tests/test_base.gd`.
- Suchlogik des Runners (welche Dateien es als Test erkennt):
  `tests/run_tests.gd`, Funktion `find_test_files()`.

### Wichtige Eigenheiten
- `test_base.gd` passt zwar auf das Muster `test_*.gd`, ist aber die
  Hilfsklasse und kein Test. Der Runner überspringt sie bewusst.
- Ein Test stoppt nicht beim ersten Fehler: alle Prüfungen einer Methode
  laufen durch, jeder Fehler bekommt eine eigene Meldung.
- Getestet wurde der Runner in beide Richtungen: mit nur funktionierenden
  Tests (PASS, Exit-Code 0) und mit einem absichtlich falschen Test
  (FAIL, Exit-Code 1). Der falsche Test wurde danach wieder entfernt.

### Begriffe
- **Headless:** Godot ohne Fenster starten. Schneller und auf Servern ohne
  Bildschirm möglich.
- **Exit-Code:** Die Nummer, mit der ein Programm endet. 0 bedeutet "alles
  gut", anything else "es gab ein Problem". Programme können den Exit-Code
  auslesen (z. B. um zu entscheiden, ob ein Build weitergeht).
- **Sanity-Test:** Ein kleiner Test, der zuerst prüft, ob die Grundeinstellungen
  (hier: der Runner selbst) überhaupt funktionieren.
- **`class_name`:** Macht eine GDScript-Klasse im ganzen Projekt unter einem
  Namen verfügbar, z. B. `TestBase`.