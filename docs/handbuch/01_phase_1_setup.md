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