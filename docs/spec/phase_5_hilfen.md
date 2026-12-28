# Phase 5 – Hilfefunktionen, Undo, Mischen, Spielende
Gilt für alle Aufgaben: AK-STD. Teststrategie bei UI mit 1920x1080 und 3440x1440.

### T34 – Hinweis-Button
- **Ziel:** Ein mögliches Paar deutlich markieren.
- **Abhängigkeiten:** T26, T20
- **Dateien:** `scripts/game/game_controller.gd` (ändern), `scripts/view/tile_view.gd` (ändern)
- **Schnittstelle:** `hint_pressed` -> `session.request_hint()` -> `hint_shown(a, b)` -> beide Views `HINT`. Hinweisstil laut Einstellung: `pulse` (pulsierend) oder `outline` (statischer farbiger Rahmen). Hinweis endet nach `HINT_DURATION = 3.0` s oder beim nächsten Klick. Kein Zug möglich: Signal `no_move_available`, HUD zeigt Meldung.
- **Schritte:** 1. Verdrahten. 2. Stile. 3. Timer.
- **Akzeptanzkriterien:** Hinweis markiert immer zwei freie, passende Steine. Zähler `hints` steigt. AK-STD.
- **Teststrategie:** Manuell plus bestehende Logik-Tests.
- **Status:** `[x]` – erledigt. Notiz: Hinweis-Knopf verdrahtet (`GameController` verbindet `hint_pressed` mit `session.request_hint()`); `hint_shown` markiert beide Views als HINT, Endetimer (`HINT_DURATION`) oder nächster Brett-Klick beendet die Markierung. Zwei Stile über `GameConfig.HINT_STYLE`: `"pulse"` (Tween) und `"outline"` (StyleBox-Rahmen, `FARB_HINWEIS`). HUD-Meldung `show_message()` für `no_move_available` („Kein Zug mehr möglich“, Schlüssel `HUD_KEIN_ZUG`, Texte mit T42). Handbuch: `docs/handbuch/05_phase_5_hilfen.md`.

### T35 – Alle freien Paare anzeigen
- **Ziel:** Option, alle möglichen Paare farblich gruppiert zu zeigen.
- **Abhängigkeiten:** T34
- **Dateien:** `scripts/game/game_controller.gd` (ändern), `scenes/hud.tscn` (ändern)
- **Schnittstelle:** Zusätzlicher Button/Hotkey `A`. `session.request_all_pairs()` -> `hints_shown(pairs)`. Jedes Paar bekommt eine Farbe aus einer Palette von 6 Farben (zyklisch). Zählt als ein Hinweis.
- **Schritte:** 1. Palette als Konstante. 2. Anzeige. 3. Ausblenden beim nächsten Klick.
- **Akzeptanzkriterien:** Alle Paare sichtbar, Farben unterscheidbar, Anzeige verschwindet sauber. AK-STD.
- **Teststrategie:** Manuell.
- **Status:** `[x]` – erledigt. Notiz: HUD-Knopf „Alle Paare zeigen“ (`all_pairs_pressed`, Knopf `AllePaareButton` in `scenes/hud.tscn`) im Controller mit `session.request_all_pairs()` verbunden; `hints_shown(pairs)` färbt jedes Paar über `modulate` mit einer Farbe aus `FARB_PALETTE_ALLE_PAARE` ein (6 Farben im GameController, zyklisch). Zählt pro Anzeige als EIN Hinweis (`zaehler.hints += 1`, getestet in T20). Die Färbung endet beim nächsten Brett-Klick (`_alle_paare_beenden()`), beim Mischen oder bei neuer Partie. Der Hotkey `A` folgt, sobald die Eingabeaktion im Editor angelegt ist (Projektregel). Handbuch: `docs/handbuch/05_phase_5_hilfen.md`.

### T36 – Undo- und Mischen-Button
- **Ziel:** Rückgängig und Mischen bedienbar.
- **Abhängigkeiten:** T34
- **Dateien:** `scripts/game/game_controller.gd` (ändern), `scripts/view/board_view.gd` (ändern)
- **Schnittstelle:** `undo_pressed` -> `session.undo()` -> `undo_done(a, b)` -> `restore_tile_view`. `shuffle_pressed` -> `session.shuffle()` -> `board_shuffled` -> Views neu zuweisen (Texturen), kurzer Tween. Buttons deaktiviert, wenn nicht möglich (kein Verlauf, weniger als 2 Steine).
- **Schritte:** 1. Verdrahten. 2. Deaktivierung. 3. Animation.
- **Akzeptanzkriterien:** Mehrfaches Undo bis zum Anfang funktioniert. Nach Mischen ist das Brett lösbar (mindestens ein Zug). AK-STD.
- **Teststrategie:** Manuell.
- **Status:** `[x]` – erledigt. Notiz: Undo/Mischen sind im Controller verdrahtet (`undo_pressed` -> `session.undo()`, `shuffle_pressed` -> `session.shuffle()`). Deaktivierung (Schritt 2): `_aktualisiere_knoepfe()` läuft jeden Frame aus `_process()` – Undo nur bei nicht-leerem `_session.verlauf`, Mischen nur bei mehr als 2 Steinen (`board.remaining_count() > 2`). Schritt 3: Nach `board_shuffled` blendet das neu aufgebaute Brett sich über `GameConfig.ANIMATION_DURATION` ein. Undo mitten im Fade-out: der Controller merkt die laufenden Fades in `_fade_tweens` und bricht sie per `_fade_abbrechen()` (`tween.kill()`) ab, bevor `restore_tile_view()` die Views wieder einhängt; `restore_tile_view()` setzt `modulate` auf Weiß zurück. Bei neuer Partie/Mischen wird die Tween-Merke geleert. Manuell geprüft (Smoke-Run `game.tscn` ohne ERROR/WARNING); Logik durch die bestehenden Tests abgedeckt (163 PASS, 0 FAIL). Handbuch: `docs/handbuch/05_phase_5_hilfen.md`.

### T37 – Pause-Overlay
- **Ziel:** Pause, die das Brett verbirgt.
- **Abhängigkeiten:** T26
- **Dateien:** `scenes/pause_overlay.tscn`, `scripts/ui/pause_overlay.gd`
- **Schnittstelle:** Signale `resume_pressed`, `menu_pressed`, `new_game_pressed`. In PAUSED: Brett unsichtbar, Zeit steht. Automatische Pause bei Fensterfokusverlust.
- **Schritte:** 1. Overlay. 2. Verdrahten. 3. Fokus-Event.
- **Akzeptanzkriterien:** Zeit läuft in Pause nicht, Steine sind nicht erkennbar, Fortsetzen stellt exakt den Zustand wieder her. AK-STD.
- **Teststrategie:** Manuell.
- **Status:** `[x]` – erledigt. Notiz: Overlay-Szene `scenes/pause_overlay.tscn` (`scripts/ui/pause_overlay.gd`) mit drei Knöpfen und den Signalen `resume_pressed`, `new_game_pressed`, `menu_pressed`; das Overlay selbst weiß nichts vom Spiel. Der Controller blendet es bei `state_changed` ein (PAUSED: Overlay sichtbar, `BoardArea` unsichtbar) und aus (sonst), verbindet die Knöpfe in `_ready()` (`session.resume()`, `_starte_neues_spiel()`, `SceneRouter.go_to_main_menu()`) und pausiert bei Fenster-Fokusverlust automatisch über `_notification()` (`NOTIFICATION_APPLICATION_FOCUS_OUT`, nur aus dem Zustand PLAYING). Die Zeit steht, weil `tick()` in PAUSED nichts tut. Manuell geprüft (Smoke-Run `game.tscn` ohne ERROR/WARNING); Logik durch die bestehenden Tests abgedeckt (164 PASS, 0 FAIL). Handbuch: `docs/handbuch/05_phase_5_hilfen.md`.

### T38 – Spielende-Dialoge
- **Ziel:** Sieg- und Keine-Züge-Dialog.
- **Abhängigkeiten:** T20, T26
- **Dateien:** `scenes/end_dialog.tscn`, `scripts/ui/end_dialog.gd`
- **Schnittstelle:** `func show_win(result: Dictionary) -> void` (Zeit, Hinweise, Undos; Buttons Neues Spiel, Hauptmenü). `func show_stuck() -> void` (Buttons Mischen, Zug zurück, Neues Spiel). Signale je Button.
- **Schritte:** 1. Dialog. 2. Verdrahten mit `state_changed`.
- **Akzeptanzkriterien:** Bei Sieg erscheint der Dialog mit korrekten Werten. Bei präpariertem Brett ohne Zug erscheint der STUCK-Dialog und alle drei Wege führen zurück ins Spiel. AK-STD.
- **Teststrategie:** Manuell (STUCK per Debug-Taste erzwingen).
- **Status:** `[x]` – erledigt. Notiz: Dialog-Szene `scenes/end_dialog.tscn` 
(`scripts/ui/end_dialog.gd`) mit zwei Ansichten: `show_win(result)` zeigt Zeit (MM:SS), Hinweise und Undos plus die 
Knöpfe „Neues Spiel“ und „Hauptmenü“, `show_stuck()` die drei Rettungs-Knöpfe „Mischen“, „Zug zurück“ und „Neues 
Spiel“. Der Dialog sendet ein Signal pro Knopf (`new_game_pressed`, `menu_pressed`, `shuffle_pressed`, 
`undo_pressed`) und weiß nichts vom Spiel. Der Controller (`scripts/game/game_controller.gd`) verbindet die Signale 
in `_ready()` (`session.shuffle()`, `session.undo()`, `_starte_neues_spiel()`, `SceneRouter.go_to_main_menu()`), 
blendet bei Sieg über `game_finished` den Sieg-Dialog ein und bei `STUCK` über `state_changed` den 
Festfahren-Dialog ein; in allen anderen Zuständen verschwindet der Dialog. Manuell geprüft (vorübergehendes Prüfskript für beide 
Ansichten, Smoke-Run `game.tscn` ohne ERROR/WARNING); Logik (`STUCK`-Erkennung, Ergebnis-Dictionary) durch die 
bestehenden Tests abgedeckt (164 PASS, 0 FAIL). Handbuch: `docs/handbuch/05_phase_5_hilfen.md`.
