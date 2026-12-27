# Handbuch – Phase 5: Hilfefunktionen, Undo, Mischen, Spielende

Diese Seite beschreibt die Hilfefunktionen des Spiels. Phase 5 macht
Funktionen bedienbar, die die Spiel-Logik (Phase 2) schon kann:
Hinweis, Alle-Paare-zeigen, Undo, Mischen, Pause und die Spielende-
Dialoge.

## T34 – Hinweis-Button

### Was wurde gebaut

- `scripts/game/game_controller.gd`: Der Knopf „Hinweis“ im HUD ist
  jetzt echt verdrahtet. Beim Klick fragt der Controller die Session
  (`request_hint()`), markiert die zwei gemeldeten Steine über den
  Zustand `HINT` ihrer Views und beendet die Markierung nach
  `GameConfig.HINT_DURATION` Sekunden oder beim nächsten Brett-Klick.
- `scripts/view/tile_view.gd`: Der Zustand `HINT` hat jetzt zwei Stile,
  einstellbar über `GameConfig.HINT_STYLE`: `"pulse"` (der Stein pulsiert,
  wie seit T21) und `"outline"` (ein statischer, farbiger Rahmen).
- `scripts/ui/hud.gd` + `scenes/hud.tscn`: Neues Label „MeldungLabel“
  in der HUD-Leiste und die Funktion `show_message(text)`. Sie zeigt
  eine vorübergehende Meldung (z. B. „Kein Zug mehr möglich“) und
  blendet sie nach `HINT_DURATION` Sekunden wieder aus.
- `scripts/config/game_config.gd`: Neue Konstante `HINT_STYLE`.

### So funktioniert es (Schritt für Schritt)

1. **Klick auf den Hinweis-Knopf:** Das HUD sendet sein Signal
   `hint_pressed`. Der Controller verbindet dieses Signal in `_ready()`
   direkt mit `session.request_hint()`.
2. **Session sucht ein Paar:** `request_hint()` in
   `scripts/logic/game_session.gd` (T20) sucht mit `HintFinder` ein
   zufälliges freies, zusammenpassendes Paar, erhöht den Zähler
   `zaehler.hints` und sendet `hint_shown(stein_a, stein_b)`.
3. **Controller markiert die Steine:** Der Handler
   `_on_hinweis_gezeigt()` setzt beide Views auf den Zustand
   `TileView.VisualState.HINT` und merkt sich die beiden Steine in
   `_hinweis_steine`. Die View entscheidet je nach
   `GameConfig.HINT_STYLE`, ob sie pulst (`_start_hint_pulse()`) oder
   einen farbigen Rahmen zeigt (`_zeige_hint_rahmen()`).
4. **Timer beendet den Hinweis:** Der Controller legt einen Einmal-
   `Timer` an (nur beim ersten Hinweis) mit
   `wait_time = GameConfig.HINT_DURATION`. Läuft er ab, ruft
   `_hinweis_abgelaufen()` -> `_hinweis_beenden()`: Timer stoppen,
   beide Views wieder auf `FREE` setzen.
5. **Klick beendet den Hinweis früher:** In `_ready()` lauscht der
   Controller zuerst auf `_hinweis_beenden` und ERST danach auf
   `session.on_tile_clicked`. Godot führt mehrere Empfänger eines
   Signals in Verbindungs-Reihenfolge aus – so ist der Hinweis weg,
   bevor der Klick verarbeitet wird.
6. **Sonderfälle:** Bei neuer Partie (`_starte_neues_spiel()`) und
   beim Mischen (`_on_brett_gemischt()`) wird ein alter Hinweis
   ebenfalls beendet. Ein Hinweis auf einen gerade gewählten Stein
   (`_gewaehlter_stein`) lässt dessen SELECTED-Markierung bestehen.
7. **Kein Zug mehr möglich:** Steuert die Session (T20): Liegen noch
   Steine übrig, aber kein freies passendes Paar, sendet sie
   `no_move_available`. Der Controller-Handler
   `_on_kein_zug_moeglich()` zeigt die HUD-Meldung
   `tr("HUD_KEIN_ZUG")`. Bis die Übersetzungen kommen (T42) erscheint
   der Schlüssel selbst – wie bei allen anderen HUD-Texten auch.

### Wo ändere ich was?

- **Hinweis-Stil umstellen** (pulsierend oder Rahmen):
  `GameConfig.HINT_STYLE` in `scripts/config/game_config.gd`
  (`"pulse"` oder `"outline"`).
- **Wie lange der Hinweis bleibt:** `GameConfig.HINT_DURATION`.
- **Farbe des Rahmen-Stils:** Konstante `FARB_HINWEIS` in
  `scripts/view/tile_view.gd`.
- **Puls-Geschwindigkeit:** `DAUER_HINWEIS_PULS` in
  `scripts/view/tile_view.gd`.
- **Der Meldungstext bei „kein Zug“:** Schlüssel `HUD_KEIN_ZUG`
  (Texte kommen mit T42).

### Typische Änderungen

- **Neuen Hinweis-Stil ergänzen:** In `tile_view.gd` im
  `VisualState.HINT`-Zweig von `set_visual_state()` einen weiteren
  `if`-Zweig für den neuen Wert von `GameConfig.HINT_STYLE` ergänzen
  und eine eigene `_zeige_...`-Funktion nach dem Muster von
  `_zeige_hint_rahmen()` schreiben.
- **Hinweis anders beenden lassen** (z. B. nur per Klick): Im
  Controller in `_ready()` die Verbindung des Hinweis-Timers weglassen;
  `_hinweis_beenden()` hängt schon an `tile_clicked`.

### Begriffe

- **Hinweis-Markierung:** Die Sichtbarmachung eines gefundenen Paares
  (Zustand `HINT` der `TileView`). Endet nach Timer-Ablauf oder beim
  nächsten Brett-Klick.
- **Stil `"outline"`:** Statischer, farbiger Rahmen um den Stein. Der
  Stil wird als eigene `StyleBoxFlat`-Instanz auf den einzelnen Stein
  gelegt (`add_theme_stylebox_override`) und der Szenen-Stil in
  `_reset_to_base()` zurückgelegt, damit SELECTED seinen hellen Rahmen
  behält.