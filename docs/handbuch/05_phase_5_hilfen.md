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

## T35 – Alle freien Paare anzeigen

### Was wurde gebaut

- `scripts/ui/hud.gd` + `scenes/hud.tscn`: Neuer Knopf „Alle Paare
  zeigen“ (`AllePaareButton` in der `KnopfLeiste`, Übersetzungsschlüssel
  `HUD_ALLE_PAARE`) mit dem neuen Signal `all_pairs_pressed`. Der
  Hotkey `A` ist bewusst NICHT im Skript verdrahtet: Neue
  Eingabeaktionen legt der Entwickler im Godot-Editor an (Projektregel
  in `SPEC.md`). Ist die Action einmal angelegt, kann sie über die
  Eigenschaft `action` des Knopfes ausgelöst werden.
- `scripts/game/game_controller.gd`: Neue Konstante
  `FARB_PALETTE_ALLE_PAARE` – eine Palette von 6 gut unterscheidbaren
  Farben (Rot, Orange, Gelb, Grün, Blau, Violett). Der Knopf ist
  verdrahtet (`all_pairs_pressed` -> `session.request_all_pairs()`),
  das Signal `hints_shown(pairs)` färbt alle Paare ein und der
  Controller nimmt die Färbung sauber wieder ab.
- `scripts/logic/game_session.gd`: Unverändert – `request_all_pairs()`
  und das Signal `hints_shown` gab es schon seit T20 (inklusive Tests in
  `tests/test_game_session_hilfen.gd`).

### So funktioniert es (Schritt für Schritt)

1. **Klick auf den Knopf:** Das HUD sendet `all_pairs_pressed`. Der
   Controller verbindet das Signal in `_ready()` mit
   `session.request_all_pairs()`.
2. **Session sammelt alle Paare:** `request_all_pairs()` sucht über
   `HintFinder.find_all_pairs(board)` ALLE freien, zusammenpassenden
   Paare, erhöht den Zähler `zaehler.hints` um eins (die Anzeige zählt
   als EIN Hinweis, egal wie viele Paare kommen) und sendet
   `hints_shown(pairs)` – eine Liste von Paaren. Nur aus dem Zustand
   PLAYING wirksam.
3. **Controller färbt ein:** `_on_alle_paare_gezeigt()` beendet erst
   einen laufenden Einzel-Hinweis (`_hinweis_beenden()`, T34), damit
   sich die Markierungen nicht beißen. Danach färbt es jedes Paar der
   Reihe mit der Farbe `FARB_PALETTE_ALLE_PAARE[index % 6]` (zyklisch)
   ein: `view.modulate = farbe`. Alle gefärbten Steine werden in
   `_gefaerbte_steine` gesammelt. Die Auswahl-Markierung (SELECTED)
   bleibt erhalten, denn sie hängt am Rahmen und nicht an der Farbe.
4. **Ausblenden beim nächsten Klick:** In `_ready()` lauscht der
   Controller VOR dem Brett-Klick-Handler auf `tile_clicked` und ruft
   `_alle_paare_beenden` auf: Alle gefärbten Views bekommen
   `modulate = Color.WHITE` zurück, die Liste wird geleert. Die
   Verbindungsreihenfolge ist wichtig, damit die Färbung verschwindet,
   bevor der Klick an die Session geht.
5. **Weitere Enden:** Beim Mischen (`_on_brett_gemischt()`) und bei
   neuer Partie (`_starte_neues_spiel()`) wird die Färbung ebenfalls
   beendet – sonst würden Views referenziert, die gar nicht mehr auf
   dem Brett liegen.
6. **Sonderfall Entfernen:** Klickt man ein gefärbtes Paar zusammen,
   wird es entfernt (Fade-out). Die Liste `_gefaerbte_steine` hält
   weiterhin die Steine, aber `_view_von()` liefert für ausgehängte
   Views `null` – `_alle_paare_beenden()` überspringt sie sicher.

### Wo ändere ich was?

- **Farben der Paare:** `FARB_PALETTE_ALLE_PAARE` in
  `scripts/game/game_controller.gd` (Liste; die Anzahl ist frei, die
  Färbung läuft zyklisch).
- **Knopf-Beschriftung/Position:** `scenes/hud.tscn`
  (`KnopfLeiste/AllePaareButton`).
- **Verhalten beim Beenden:** `_alle_paare_beenden()` in
  `scripts/game/game_controller.gd`.

### Typische Änderungen

- **Farbe pro Paar-Klasse statt zyklisch:** In
  `_on_alle_paare_gezeigt()` die Farbe nicht aus dem Index, sondern z. B.
  aus der Steinklasse des Paares ableiten.
- **Anzeige mit Timer beenden (wie der Einzel-Hinweis):** In
  `_on_alle_paare_gezeigt()` einen Einmal-Timer mit
  `GameConfig.HINT_DURATION` starten und in dessen Callback
  `_alle_paare_beenden()` aufrufen.

### Begriffe

- **Alle-Paare-Anzeige:** Das gleichzeitige Einfärben aller möglichen
  Paare; jedes Paar bekommt eine eigene Farbe aus der Palette, damit
  man die Gruppen unterscheiden kann.
- **Zyklische Palette:** Bei mehr als 6 Paaren beginnen die Farben von
  vorn (`index % FARB_PALETTE_ALLE_PAARE.size()`).

## T36 – Undo/Mischen-Knöpfe sperren + Misch-Animation

### Was wurde gebaut

- `scripts/game/game_controller.gd`:
  - Neue Merke `_fade_tweens` (Dictionary Stein -> Tween) für die
    laufenden Fade-out-Tweens entfernter Paare.
  - Neue Funktion `_aktualisiere_knoepfe()`, die jeden Frame aus
    `_process()` aufgerufen wird: Der Undo-Knopf ist gesperrt, solange
    der Zug-Verlauf der Session leer ist (`_session.verlauf.is_empty()`);
    der Misch-Knopf ist gesperrt, wenn höchstens 2 Steine liegen
    (`board.remaining_count() > 2` erst dann freigeben).
  - `_on_undo_zurueck()` bricht vor dem Wiedereinhängen der Views alle
    laufenden Fade-Tweens der beiden Steine ab (neue Helfer-Funktion
    `_fade_abbrechen()`), damit ein fertig werdender Tween die zurückge-
    brachte View nicht sofort wieder aushängt.
  - `_nach_fade_beenden()` räumt den fertigen Tween aus der Merke aus;
    `_starte_neues_spiel()` leert die ganze Merke, weil `set_board()`
    alle alten Views wegwirft. (K30: `_on_brett_gemischt()` leert sie
    NICHT mehr – beim Mischen bleiben die Views stehen.)
  - Nach dem Mischen werden über `refresh_textures()` (K30) nur die
    Texturen der liegenden Steine aktualisiert und das Brett anschließend
    über `GameConfig.ANIMATION_DURATION` Sekunden eingeblendet (kurzer
    Tween auf `modulate.a` des BoardView).
- `scripts/view/board_view.gd`: `restore_tile_view()` setzt
  `view.modulate = Color.WHITE` zurück. Ein Stein kann nämlich mitten im
  Fade-out per Undo zurückkommen; dann muss die Transparenz verschwinden.

### So funktioniert es (Schritt für Schritt)

1. **Knöpfe sperren/freigeben:** `_process()` ruft jeden Frame
   `_aktualisiere_knoepfe()` auf. Das HUD-Knopf-Setzen ist billig, weil
   Godot nur ändert, was sich unterscheidet – ein eigener Signal-
   Anschluss wäre also nur Aufwand.
2. **Pair entfernt:** `_fade_starten()` merkt den Tween jedes Steins
   in `_fade_tweens[stein]`. Läuft der Tween normal durch, hängt
   `_nach_fade_beenden()` die View aus und löscht die Merke.
3. **Undo mitten im Fade:** `session.undo()` sendet `undo_done(a, b)`.
   Der Controller ruft `_fade_abbrechen()` für beide Steine auf:
   `tween.kill()` stoppt den Tween sofort OHNE das `finished`-Signal,
   danach hängt `restore_tile_view()` die View wieder ein und setzt
   `modulate` auf Weiß zurück.
4. **Mischen:** `_on_brett_gemischt()` ruft über `refresh_textures()`
   (K30) nur die neuen Texturen der liegenden Steine auf – die Views
   bleiben stehen, damit laufende Fade-outs zu Ende laufen können – und
   startet dann den kurzen Einblend-Tween. Sichtbarkeit: „frisch
   gemischt“. (Früher wurde das Brett komplett neu aufgebaut; dabei
   tauchten entfernte Steine wieder auf – der K30-Fehler.)
5. **Neue Partie:** `_starte_neues_spiel()` leert die Merke, bevor das
   Layout neu geladen wird; alte Tweens dürfen nichts mehr auslösen.

### Wo ändere ich was?

- **Sperren-Regeln:** `_aktualisiere_knoepfe()` in
  `scripts/game/game_controller.gd`.
- **Dauer der Fade-/Einblend-Animation:** `GameConfig.ANIMATION_DURATION`
  in `scripts/config/game_config.gd`.
- **Rücksetzen der Transparenz:** `restore_tile_view()` in
  `scripts/view/board_view.gd`.

### Typische Änderungen

- **Undo auch in anderen Zuständen erlauben:** In `_aktualisiere_knoepfe()`
   die Bedingung erweitern (der Session-Code `undo()` bleibt trotzdem
   die einzige Wahrheitsquelle – er tut im falschen Zustand nichts).
- **Misch-Animation anders (z. B. Kurzzittern statt Einblenden):** In
  `_on_brett_gemischt()` den Tween durch einen anderen ersetzen, z. B.
  `tween_property(brett_ansicht, "position:x", ...)` mit
  `Tween.EASING bounce`.

### Begriffe

- **Fade-out-Tween:** Der kurze Verblass-Effekt (Tween auf `modulate.a`
  von 1 auf 0), wenn ein Paar entfernt wird.
- **Tween abbrechen (`kill()`):** Stoppt einen laufenden Tween sofort;
  das `finished`-Signal feuert dann nicht mehr. Genau das braucht Undo,
  damit der zurückgebrachte Stein nicht wieder verschwindet.

## T37 – Pause-Overlay (verbirgt das Brett in der Pause)

### Was wurde gebaut

- `scenes/pause_overlay.tscn` + `scripts/ui/pause_overlay.gd`: Neue Szene
  mit einem dunklen, halbtransparenten Panel (`PausePanel`) und drei
  Knöpfen: „Fortsetzen“, „Neues Spiel“ und „Hauptmenü“. Das Overlay hat
  drei eigene Signale (`resume_pressed`, `new_game_pressed`,
  `menu_pressed`) und weiß bewusst nichts vom Spiel – es leitet nur
  Knopf-Klicks weiter (gleiche Denkweise wie das HUD).
- `scenes/game.tscn`: Das Overlay wird als Kind des `GameFrame`
  eingereiht (`PauseOverlay`, Vollrektangel über die Spielfläche). Als
  letztes Kind liegt es über dem Brett.
- `scripts/game/game_controller.gd`:
  - `_on_zustand_geaendert()` (hängt an `state_changed`): Bei `PAUSED`
    wird das Overlay eingeblendet und das Brett (`BoardArea`)
    unsichtbar geschaltet – die Steine sind also wirklich nicht
    erkennbar. Bei jedem anderen Zustand verschwindet das Overlay und
    das Brett kommt zurück.
  - `_ready()` verbindet die drei Overlay-Signale: „Fortsetzen“ ->
    `session.resume()`, „Neues Spiel“ -> `_starte_neues_spiel()`,
    „Hauptmenü“ -> `SceneRouter.go_to_main_menu()`.
  - `_notification()` behandelt den Fenster-Fokusverlust: Verliert das
    Anwendungsfenster den Fokus (`NOTIFICATION_APPLICATION_FOCUS_OUT`)
    und läuft gerade eine Partie (`PLAYING`), pausiert das Spiel
    automatisch. Beim Zurückholen des Fokus wird NICHT automatisch
    weitergespielt – das macht der Spieler über „Fortsetzen“.

### So funktioniert es (Schritt für Schritt)

1. **Pause auslösen:** Der Zustand kommt immer von der Session
   (`session.pause()` per Debug-Taste `P` oder der automatische
   Fokusverlust). Die Session sendet `state_changed(PAUSED)`.
2. **Brett verdecken:** `_on_zustand_geaendert()` setzt
   `brett_area.visible = false` und blendet das Overlay ein. Damit ist
   erfüllt, dass in der Pause keine Steine erkennbar sind.
3. **Zeit steht:** `GameSession.tick()` tut im Zustand `PAUSED` nichts;
   die Anzeigeseite (`_process()` -> `_aktualisiere_zeit_anzeige()`)
   läuft zwar weiter, zeigt aber denselben (eingefrorenen) Wert.
4. **Fortsetzen:** „Fortsetzen“ -> `session.resume()` ->
   `state_changed(PLAYING)` -> Overlay aus, Brett wieder sichtbar.
   Brett, Auswahl und Zug-Verlauf sind unverändert – der Zustand wird
   exakt wiederhergestellt, weil die Pause nichts am Spielstand ändert.
5. **Neues Spiel:** „Neues Spiel“ -> `_starte_neues_spiel()` zieht einen
   frischen Seed und startet eine neue Partie; die Session geht zurück
   nach `PLAYING`, das Overlay verschwindet über `state_changed`.
6. **Hauptmenü:** „Hauptmenü“ -> `SceneRouter.go_to_main_menu()`; beim
   Verlassen der Szene wird alles verworfen, ein Reset der Session ist
   nicht nötig (neue Partie zieht ohnehin einen frischen Seed).

### Wo ändere ich was?

- **Knöpfe/Texte/Anordnung des Overlays:** `scenes/pause_overlay.tscn`
  (`PausePanel`, `FortsetzenButton` usw.).
- **Was die Knöpfe tun:** Signal-Verbindungen in `_ready()` von
  `scripts/game/game_controller.gd`.
- **Ein-/Ausblenden und Brett verdecken:** `_on_zustand_geaendert()` in
  `scripts/game/game_controller.gd`.
- **Automatische Pause bei Fokusverlust:** `_notification()` in
  `scripts/game/game_controller.gd`.

### Typische Änderungen

- **Neuen Knopf im Overlay ergänzen** (z. B. „Optionen“): `Button`-Knoten
  in `pause_overlay.tscn` anlegen, im Skript ein neues Signal senden und
  in `_ready()` des Controllers verbinden.
- **Overlay auch bei Spielende zeigen:** Die Bedingung in
  `_on_zustand_geaendert()` erweitern (z. B. `WON`/`STUCK`); für die
  End-Dialoge ist aber T38 zuständig.
- **Tasten-Kürzel für die Knöpfe:** Sobald die Eingabeaktionen im Editor
  angelegt sind, können sie über die `action`-Eigenschaft der Buttons
  ausgelöst werden (gleiche Regel wie der Hotkey `A` bei T35).

### Begriffe

- **Pause-Overlay:** Das Panel über dem Spiel, das in `PAUSED` eingeblendet
  wird und das Brett verdeckt. Es kennt keine Spielregeln, nur drei Signale.
- **Fokusverlust:** Das Anwendungsfenster ist nicht mehr das aktive
  Fenster (Alt-Tab o. Ä.). Godot meldet das über `_notification()`; das
  Spiel pausiert dann automatisch.
- **Verdecktes Brett:** `BoardArea.visible = false`. Unsichtbare Knoten
  empfangen auch keine Klicks – in der Pause lässt sich also nichts am
  Brett auswählen.

### Warum gibt es keine automatischen Tests dafür?

Das Overlay ist reines UI-Binde-Blatt (Sichtbarkeit umschalten, Signale
weiterleiten), ähnlich wie das HUD. Die dahinterliegende Regel („Pause hält
die Zeit an, Fortsetzen stellt den Zustand wieder her“) steckt in der
`GameSession` und ist durch `tests/test_game_session_end.gd` abgedeckt.
Die Szene wurde per Headless-Smoke-Run geprüft (`game.tscn`, 30 Frames,
Die Szene wurde per Headless-Smoke-Run geprüft (`game.tscn`, 30 Frames,
ohne ERROR/WARNING).

## T38 – Spielende-Dialog (Sieg und Festfahren)

### Was wurde gebaut

- `scenes/end_dialog.tscn` + `scripts/ui/end_dialog.gd`: Neue Szene mit
  einem dunklen, halbtransparenten Panel (`Mitte/Inhalt`) und zwei
  Gesichter. Bei Sieg zeigt `show_win(result)` die Ergebnis-Werte Zeit
  (als „MM:SS“, Beispiel: 125 Sekunden -> „02:05“), Hinweise und Undos
  plus die Knöpfe „Neues Spiel“ und „Hauptmenü“. Bei Festfahren zeigt
  `show_stuck()` keine Ergebnis-Werte, dafür die drei Rettungs-Knöpfe
  „Mischen“, „Zug zurück“ und „Neues Spiel“. Der Dialog hat vier eigene
  Signale (`new_game_pressed`, `menu_pressed`, `shuffle_pressed`,
  `undo_pressed`) und weiß bewusst nichts vom Spiel – er leitet nur
  Knopf-Klicks weiter (gleiche Denkweise wie HUD und Pause-Overlay).
- `scenes/game.tscn`: Der Dialog wird als Kind des `GameFrame`
  eingereiht (`EndDialog`, Vollrektangel über der Spielfläche) und
  startet unsichtbar.
- `scripts/game/game_controller.gd`:
  - `_ready()` verbindet die vier Dialog-Signale: „Mischen“ ->
    `session.shuffle()`, „Zug zurück“ -> `session.undo()`,
    „Neues Spiel“ -> `_starte_neues_spiel()`, „Hauptmenü“ ->
    `SceneRouter.go_to_main_menu()`.
  - `_on_spiel_beendet()` (hängt an `game_finished`): blendet den
    Sieg-Dialog mit dem Ergebnis-Dictionary ein.
  - `_on_zustand_geaendert()` (hängt an `state_changed`): Bei `STUCK`
    wird der Festfahren-Dialog eingeblendet, in allen anderen Zuständen
    verschwindet der Dialog wieder.

### So funktioniert es (Schritt für Schritt)

1. **Sieg:** Die Session erkennt das leere Brett und sendet
   `game_finished(result)` mit dem Ergebnis-Dictionary
   ({ won, seconds, hints, undos, shuffles, ... } aus Dokument 04).
   Der Controller ruft `show_win(result)` auf; der Dialog rechnet die
   Sekunden in „MM:SS“ um und trägt die Zähler ein.
2. **Festfahren:** Die Session wechselt in den Zustand `STUCK` (es gibt
   keine Paare mehr, die man entfernen könnte). Der Controller ruft bei
   diesem Zustand `show_stuck()` auf.
3. **Zurück ins Spiel:** „Mischen“ und „Zug zurück“ rufen direkt
   `session.shuffle()` bzw. `session.undo()` auf. Danach kommt ein
   neues `state_changed(PLAYING)` und der Dialog verschwindet über
   `_on_zustand_geaendert()` – alle drei Wege führen also zurück ins
   Spiel, ohne die Szene zu verlassen.
4. **Neues Spiel / Hauptmenü:** „Neues Spiel“ zieht einen frischen Seed
   (`_starte_neues_spiel()`, der Dialog verschwindet über den
   neuen Zustand), „Hauptmenü“ wechselt die Szene
   (`SceneRouter.go_to_main_menu()`).
5. **Kein Spiel-Know-how im Dialog:** Der Dialog kennt weder die Session
   noch das Brett. Er setzt nur `visible` und die Knopf-Sichtbarkeiten
   und sendet Signale – testbar bleibt damit nur die Session-Logik
   dahinter (abgedeckt in `tests/test_game_session_end.gd`).

### Wo ändere ich was?

- **Knöpfe/Texte/Anordnung des Dialogs:** `scenes/end_dialog.tscn`
  (`MischenButton`, `NeuButton` usw.).
- **Was bei einem Signal passiert:** Signal-Verbindungen in `_ready()`
  von `scripts/game/game_controller.gd`.
- **Wann der Dialog erscheint:** `_on_spiel_beendet()` und
  `_on_zustand_geaendert()` in `scripts/game/game_controller.gd`.
- **Zeit-Format („MM:SS“):** `_formatiere_zeit()` in
  `scripts/ui/end_dialog.gd`.

### Typische Änderungen

- **Weiteren Wert im Sieg-Dialog zeigen** (z. B. Mischungen): Zeile in
  der Ergebnis-Box (`Ergebnis`) in `end_dialog.tscn` anlegen, im Skript
  per `@onready` holen und in `show_win()` befüllen.
- **Dialog auch bei `GAVE_UP` zeigen:** Die Bedingung in
  `_on_zustand_geaendert()` um den Zustand erweitern und eine passende
  Ansicht (wie `show_stuck()`) aufrufen.
- **Feste Knopf-Texte übersetzen:** Die Texte sind Übersetzungsschlüssel
  („ENDE_...“). Es gibt noch keine Übersetzungen (die kommen mit T42),
  deshalb erscheinen bis dahin die Schlüssel.

### Begriffe

- **Sieg-Dialog:** Die Ansicht von `show_win()` mit den Ergebnis-Werten
  (Zeit, Hinweise, Undos) und den Knöpfen „Neues Spiel“/„Hauptmenü“.
- **Festfahren-Dialog:** Die Ansicht von `show_stuck()` mit den drei
  Wegen zurück ins Spiel („Mischen“, „Zug zurück“, „Neues Spiel“).
- **Ergebnis-Dictionary:** Das Paket `{ won, seconds, hints, undos,
  shuffles, layout_id, theme_id }`, das die Session bei Spielende
  liefert (Dokument 04).

### Warum gibt es keine automatischen Tests dafür?

Der Dialog ist reines UI-Binde-Blatt (Sichtbarkeit umschalten, Werte
eintragen, Signale weiterleiten), ähnlich wie HUD und Pause-Overlay.
Die dahinterliegende Logik („Wann ist Sieg/Festfahren?, was steht im
Ergebnis-Dictionary?“) steckt in der `GameSession` und ist durch
`tests/test_game_session_end.gd` abgedeckt. Beide Ansichten wurden mit
einem temporären Prüfskript verifiziert (Sichtbarkeiten, Werte,
„MM:SS“-Format), die Szene per Headless-Smoke-Run geprüft
(`game.tscn`, 30 Frames, ohne ERROR/WARNING).
ohne ERROR/WARNING).