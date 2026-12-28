# Änderungsleitfaden

Die Tabelle beantwortet: "Ich möchte etwas ändern -> wo?" Neue Zeilen
kommen mit jeder Aufgabe dazu. Alle einstellbaren Zahlenwerte stehen
an einem Ort: `scripts/config/game_config.gd`.

## Einstellungen (game_config.gd)

| Ich möchte ... | Datei | Konstante / Funktion | Hinweis |
|---|---|---|---|
| Die Steine größer oder kleiner machen | `scripts/config/game_config.gd` | `TILE_SIZE` **und** `CELL_SIZE` | Beide zusammen ändern: `CELL_SIZE` muss die Hälfte von `TILE_SIZE` sein |
| Den Hinweis länger/kürzer leuchten lassen | `scripts/config/game_config.gd` | `HINT_DURATION` | Wert in Sekunden; gilt auch für die Anzeigedauer der HUD-Meldung (T34) |
| Den Hinweis-Stil umstellen (pulsierend oder Rahmen) | `scripts/config/game_config.gd` | `HINT_STYLE` | Seit T34: `"pulse"` oder `"outline"`; ausgewertet in `set_visual_state()` von `tile_view.gd` |
| Das Spielfeld größer/rechnerisch anpassen | `scripts/config/game_config.gd` | `REFERENCE_SIZE` | Passend auch `project.godot` prüfen |
| Das Brett mehr/weniger Spielbereich nutzen | `scripts/config/game_config.gd` | `BOARD_FILL_RATIO` | Wert zwischen 0 und 1 |
| Animationen schneller/langsamer machen | `scripts/config/game_config.gd` | `ANIMATION_DURATION` | Wert in Sekunden |
| Den Stapel-Look (Versatz der Ebenen) ändern | `scripts/config/game_config.gd` | `LAYER_OFFSET` | Negative Werte = nach oben/links |
| Mehr Sicherheitsversuche bei der Brett-Verteilung | `scripts/config/game_config.gd` | `GENERATOR_MAX_ATTEMPTS` | Ganze Zahl |
| Die Mindest-Fenstergröße ändern | `scripts/config/game_config.gd` | `MIN_WINDOW_SIZE` | noch nicht im Einsatz (reserviert) |
| Die Exemplar-Zahl einer normalen Steinart ändern | `scripts/config/game_config.gd` | `COPIES_OF_NORMAL_KIND` | Achtung: Brett-Generator rechnet mit 144 Steinen |
| Die Exemplar-Zahl von Blumen/Jahreszeiten ändern | `scripts/config/game_config.gd` | `COPIES_OF_SINGLE_KIND` | Meist 1 lassen |

## Einstellungen-Datei (settings.cfg, seit T39)

| Ich möchte ... | Datei | Konstante / Funktion | Hinweis |
|---|---|---|---|
| Den Standardwert einer Einstellung ändern | `scripts/logic/settings_store.gd` | `_standard_werte()` | Seit T39; ZUERST Tests in `tests/test_settings_store.gd` anpassen. Die Liste ist die einzige Quelle dafür, welche Einstellungen es gibt |
| Eine neue Einstellung ergänzen | `scripts/logic/settings_store.gd` + `autoload/settings_manager.gd` | `_standard_werte()`, neue `get_`-/`set_`-Funktion | Zuerst Test! Dateiformat (INI) und Schlüssel-Liste: `docs/spec/04_datenmodelle.md`. Prüfung von Werten gehört in den Manager, nicht in den Store |
| Den Pfad der Einstellungsdatei ändern | `autoload/settings_manager.gd` | `EINSTELLUNGS_PFAD` | Standard `user://settings.cfg` (beschreibbares Benutzerverzeichnis) |
| Das Fensterverhalten ändern (Modi, Größen, Mindestgröße) | `autoload/settings_manager.gd` | `apply_display()`, `set_window_*()` | Mindestgröße kommt aus `GameConfig.MIN_WINDOW_SIZE`; wirksam ab dem nächsten Start bzw. sofort bei set_-Aufruf |

## Startfenster und Darstellung

| Ich möchte ... | Datei | Konstante / Funktion | Hinweis |
|---|---|---|---|
| Die Startfenstergröße ändern | `project.godot` | `window/size/viewport_width` / `viewport_height` | Standard 1920x1080 |
| Das Verhalten bei breiten Fenstern ändern | `project.godot` | `window/stretch/aspect` | `expand` zeigt mehr Hintergrund |
| Die Größe des Spielbereichs im Fenster ändern (kleiner/mittig mit Hintergrund rundherum) | `scripts/config/game_config.gd` | `FRAME_FILL_RATIO` | Seit K26; Anteil des größten 16:9-Rechtecks, gültig 0.5 bis 1.0 (1.0 = volle Größe) |
| Die Regel ändern, wie der 16:9-Spielbereich berechnet wird | `scripts/view/frame_calculator.gd` | `compute_frame_rect()` | Zuerst Tests in `tests/test_frame_calculator.gd` anpassen |
| Die Hintergrundfarben ändern (Rückfall ohne Theme-Daten) | `scripts/ui/background_view.gd` | `_verlauf_erzeugen()` | Seit K32 folgt der Hintergrund dem aktiven Theme (siehe Theme-Abschnitt); eigenes Bild: `assets/backgrounds/background.png` ablegen (letzte Rückfallebene vor dem Standardverlauf) |
| Die Fenstergrößen der Auflösungs-Testhilfe ändern | `scripts/debug/resolution_tester.gd` | `TEST_GROESSEN` | Testszene: `scenes/debug/scale_test.tscn`, Tasten F1–F7; seit T28 auch in der Spiel-Szene `scenes/game.tscn` (nur Debug-Build), Befunde: `docs/test_report.md` |
| Die Stein-Art-IDs oder Anordnung ändern | `scripts/logic/tile_kinds.gd` | Listen oben in der Datei | Seit T09: IDs der 42 Steinarten; Layout-Dateien kommen mit T13 |
| Die Zustands-Darstellung eines Steins ändern (frei/blockiert/gewählt/Hinweis) | `scripts/view/tile_view.gd` | `set_visual_state()`, Konstanten `FARB_*`, `SKALA_*` | Seit T21; Testszene: `scenes/debug/tile_view_test.tscn` (Tasten 1-4) |
| Die Zustands-Darstellung eines Steins ändern (frei/blockiert/gewählt/Hinweis) | `scripts/view/tile_view.gd` | `set_visual_state()`, Konstanten `FARB_*`, `SKALA_*` | Seit T21; Testszene: `scenes/debug/tile_view_test.tscn` (Tasten 1-4) |
| Wann die Platzhalterfarbe sichtbar ist (K33) | `scripts/view/tile_view.gd` | `_update_placeholder_visibility()` | Die Platzhalterfläche ist nur sichtbar, solange kein Steinbild gesetzt ist; `set_texture(null)` blendet sie wieder ein. Tests: `tests/test_tile_view_platzhalter.gd` |
| Abdunklung blockierter Steine ein-/ausschalten | Einstellungsmenü (T44) | Einstellung `dim_blocked_tiles` (`[game]` in `settings.cfg`, Standard `true`) | Aussehen der Abdunklung: Farbkonstante `FARB_BLOCKIERT` in `scripts/view/tile_view.gd` (liegt bewusst nicht in `GameConfig`, siehe K13-Nachtrag) |
| Die Positionsrechnung der Steine auf dem Brett ändern | `scripts/view/board_geometry.gd` | `tile_position()` | Seit T21; ZUERST Tests in `tests/test_board_geometry.gd` anpassen |
| Die Puls-Geschwindigkeit des Hinweises ändern | `scripts/view/tile_view.gd` | `DAUER_HINWEIS_PULS` | Seit T21; Wert in Sekunden pro Halbschritt |
| Die Einpass-Regel ändern (wie das Brett skaliert und zentriert wird) | `scripts/view/board_fit.gd` | `compute()`, `_einheitliche_skalierung()`, `_zentrierter_versatz()` | Seit T23; ZUERST Tests in `tests/test_board_fit.gd` anpassen. Wie viel Prozent gefüllt wird: `GameConfig.BOARD_FILL_RATIO` |
| Ändern, wo das Einpass-Ergebnis am Brett angewendet wird | `scripts/view/board_area.gd` | `_on_selbst_resized()`, `_brett_einpassen()` | Seit T23; `BoardArea` liegt seit K29 unter der HUD-Leiste im `VBoxContainer` `Inhalt` im GameFrame und enthält die `BoardView` |
| Die Klick-/Hover-Erkennung auf dem Brett ändern (Maus → Stein) | `scripts/view/board_area.gd` | `zu_brettkoordinaten()`, `_gui_input()`, `_klick_verarbeiten()`, `_hover_verarbeiten()` | Seit K20; ZUERST Tests in `tests/test_board_area.gd` anpassen. Die Treffer-Regel selbst: `scripts/view/tile_picker.gd` |

## Szenen und Navigation

| Ich möchte ... | Datei | Konstante / Funktion | Hinweis |
|---|---|---|---|
| Ändern, wohin ein Button führt | `scripts/ui/main_menu.gd` o. Szenen-Skript | `_on_..._button_pressed()` | Ruft eine `SceneRouter.go_to_...`-Funktion auf |
| Die Szenenpfade ändern | `autoload/scene_router.gd` | `SCENE_PATH_MAIN_MENU`, `SCENE_PATH_GAME`, `SCENE_PATH_SETTINGS` | Pfad muss auf eine existierende .tscn zeigen |
| Eine neue Szene ergänzen | `scenes/` + `autoload/scene_router.gd` | neue `SCENE_PATH_...` + `go_to_...`-Funktion | Nach dem Muster der vorhandenen Szenen |
| Die Texte der Platzhalter ändern | `scenes/*.tscn` | Label-/Button-Text | Nur Anzeige, keine Logik |
| Ändern, welche Szene beim Start erscheint | `project.godot` | `run/main_scene` | Standard: `res://scenes/main_menu.tscn` |
| Den Spielablauf ändern (was beim Start oder einer neuen Partie passiert) | `scripts/game/game_controller.gd` | `_starte_neues_spiel()`, Konstante `LAYOUT_PFAD` | Seit T25; lädt das Layout, zieht den Zufalls-Seed und startet die Session. Die Klick-Regeln selbst: `scripts/logic/game_session.gd` |
| Eine Ereignis-zu-UI-Verbindung ergänzen oder ändern (was bei einem Signal der Session passiert) | `scripts/game/game_controller.gd` | `_ready()` und die `_on_...`-Handler, z. B. `_on_stein_gewaehlt()`, `_on_paar_entfernt()` | Seit T25; Querverweis auf `autoload/game_events.gd` für die Spielereignisse (`game_started`, `game_finished`) |
| Die HUD-Werte ändern (was oben im Spielbild angezeigt wird) | `scenes/hud.tscn` + `scripts/ui/hud.gd` | Felder in der Szene, `set_werte()` im Skript | Seit T26; die Zahlen kommen vom Controller aus der Session. Zeitformat: `_formatiere_zeit()` |
| Den HUD-Buttons neue Aktionen geben (neuer Button) | `scenes/hud.tscn` + `scripts/ui/hud.gd` | neuer Button + neues Signal (`..._angefordert`) | Seit T26; Muster: `ButtonHinweis`. Der Controller verbindet das Signal mit der Session; Sperren: `set_aktion_aktiv()` |
| Wann HUD-Buttons gesperrt werden (z. B. Undo ohne Zug) | `scripts/game/game_controller.gd` | Aufrufe von `hud.set_aktion_aktiv(...)` | Vorbereitung seit T26; die eigentliche Regel (welche Aktion wann erlaubt ist) kommt mit T28 |
| Die Höhe der HUD-Leiste ändern | `scripts/config/game_config.gd` | `HUD_BAR_HEIGHT` | Seit K29; feste Höhe der HUD-Leiste am oberen Rand des GameFrames in Pixeln |
| Die Hinweis-Markierung ändern (wie zwei Steine gezeigt werden, wann sie endet) | `scripts/game/game_controller.gd` + `scripts/view/tile_view.gd` | `_on_hinweis_gezeigt()`, `_hinweis_beenden()`; `set_visual_state()` mit `VisualState.HINT` | Seit T34; Paar-Suche: `session.request_hint()`, Endetimer nutzt `HINT_DURATION`. Stil-Umschalter: `GameConfig.HINT_STYLE` |
| Eine vorübergehende HUD-Meldung zeigen (z. B. bei Festfahren) | `scripts/ui/hud.gd` | `show_message(text)` + Label „MeldungLabel“ in `scenes/hud.tscn` | Seit T34; blendet sich nach `HINT_DURATION` Sekunden aus. Aufrufer im Controller: `_on_kein_zug_moeglich()` |
| Das Pause-Overlay ändern (Knöpfe, Texte, Anordnung) | `scenes/pause_overlay.tscn` + `scripts/ui/pause_overlay.gd` | Knopf-Knoten und ihre Texte; die drei Signale `resume_pressed`, `new_game_pressed`, `menu_pressed` | Seit T37; das Overlay weiß nichts vom Spiel. Wer reagiert: `_on_zustand_geaendert()` und die Signal-Verbindungen in `_ready()` von `scripts/game/game_controller.gd`. Automatische Pause bei Fenster-Fokusverlust: `_notification()` im Controller |
| Den Spielende-Dialog ändern (Knöpfe, Texte, Anordnung) | `scenes/end_dialog.tscn` + `scripts/ui/end_dialog.gd` | Knopf-Knoten und ihre Texte; die vier Signale `new_game_pressed`, `menu_pressed`, `shuffle_pressed`, `undo_pressed`; Ansichten `show_win(result)` und `show_stuck()` | Seit T38; der Dialog weiß nichts vom Spiel. Wer einblendet und reagiert: `_on_spiel_beendet()`, `_on_zustand_geaendert()` und die Signal-Verbindungen in `_ready()` von `scripts/game/game_controller.gd`. Zeit-Format: `_formatiere_zeit()` im Dialog-Skript |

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
| Eine Spielregel ändern (z. B. "frei") | `scripts/logic/` | z. B. `Board.is_tile_free()` | Seit T14: "frei"-Regel in `scripts/logic/board.gd`; zuerst Tests in `tests/test_board.gd` anpassen |
| Die Klick-/Auswahl-Regeln ändern (was passiert bei einem Klick auf einen Stein) | `scripts/logic/game_session.gd` | `on_tile_clicked()`, die Helfer `_waehle()`, `_abwaehlen()`, `_entferne_paar()` | Seit T19; zuerst Tests in `tests/test_game_session.gd` anpassen. Brett-Regel "frei": `Board.is_tile_free()`, Paar-Regel: `MatchRules.tiles_match()` |
| Den Zug-Verlauf (Undo) ändern | `scripts/logic/move_history.gd` | `push()`, `pop()`, `clear()` | Seit T16; zuerst Tests in `tests/test_move_history.gd` anpassen. Paare entfernen/zurückholen: `Board.remove_pair()`/`restore_pair()` in `board.gd` |
| Die Paarungs-Regel ändern (welche Steine ein Paar sind) | `scripts/logic/match_rules.gd` | `tiles_match()` | Seit T10; zuerst Tests in `tests/test_match_rules.gd` anpassen. Gruppen selbst: `tile_kinds.gd`, `match_group()` |
| Ändern, wie die 72 Paare des Steinsatzes gemischt werden | `scripts/logic/tile_set_factory.gd` | `create_pairs()`, `_mische_mit_rng()` | Seit T11; zuerst Tests in `tests/test_tile_set_factory.gd` anpassen. Welche Arten es gibt: `tile_kinds.gd`, Exemplar-Zahlen: `game_config.gd` |
| Das Mischen des Spielstands ändern (bei Festfahren neu verteilen) | `scripts/logic/shuffler.gd` | `shuffle()`, `_paare_bilden()` | Seit T18; zuerst Tests in `tests/test_shuffler.gd` anpassen. Die garantierte Verteilung selbst: `board_generator.gd`, `assign_kinds()` |
| Die Zähler einer Partie ändern oder zurücksetzen (Hinweise, Undos, Mischungen, Zeit, Paare) | `scripts/logic/session_counters.gd` | Zähler-Variablen oben in der Datei, `reset()` | Seit T20; `GameSession.start()` ruft `reset()` auf; die Zähler fließen ins Ergebnis-Dictionary (`_spiele_beendet()` in `game_session.gd`) |
| Die Spielende-Regeln oder Zustände ändern (Sieg, Pause, Festfahren, Aufgeben) | `scripts/logic/game_session.gd` | `_ende_pruefen()`, `_spiele_beendet()`, `pause()`, `resume()`, `give_up()` | Seit T20; zuerst Tests in `tests/test_game_session_end.gd` anpassen. State-Enum und Signale: Dokument `docs/spec/05_architektur.md` |
| Hinweis, Undo oder Mischen-Verhalten der Partie ändern | `scripts/logic/game_session.gd` | `request_hint()`, `request_all_pairs()`, `undo()`, `shuffle()`, `tick()` | Seit T20; zuerst Tests in `tests/test_game_session_end.gd` anpassen. Zähler dafür: `session_counters.gd`, Paar-Suche: `hint_finder.gd` |
| Eine Layout-Validierungsregel ändern oder ergänzen | `scripts/logic/layout_loader.gd` | `validate()`, `_pruefe_*()` | Seit T12; zuerst Tests in `tests/test_layout_loader.gd` anpassen. Layout-Format: `docs/spec/04_datenmodelle.md` |
| Einen Test ergänzen | `tests/test_thema.gd` | neue `test_`-Methode | Anleitung in `tests/README.md` |
| Den Test-Runner erweitern | `tests/run_tests.gd` | z. B. `find_test_files()` | Nur dort, wenn nötig, nachfragen |
| Das Secret-Scan-Muster ändern | `tools/secret_scanner.gd` | Muster-Liste | Doku: `docs/spec/06_git_und_sicherheit.md` |
| Die Platzhalter-Grafik des Standard-Themes ändern | `tools/generate_standard_theme.gd` | Konstanten oben (Farben, Groessen), `_zeichne_stein()` | Seit T29; ausfuehren mit `godot --headless --path . -s res://tools/generate_standard_theme.gd`. Bitmap-Schrift: `tools/bitmap_font.gd`; Tests: `tests/test_standard_theme.gd`, `tests/test_bitmap_font.gd` |
| Die Theme-Pruefregeln aendern (welche Dateien ein Theme braucht) | `scripts/themes/theme_scanner.gd` | `check_theme()`, `scan()` | Seit T30; zuerst Tests in `tests/test_theme_scanner.gd` anpassen. Erwartete Dateinamen kommen aus `tile_kinds.gd`; Theme-Wurzel: `get_themes_root()`; Datenobjekt: `theme_info.gd` |
| Die Theme-Lade-Logik aendern (wie PNGs zu Texturen werden) | `scripts/themes/theme_loader.gd` | `load_textures()`, `_lade_bild()` | Seit T31; zuerst Tests in `tests/test_theme_loader.gd` anpassen. Bilder ueber Bytes dekodieren (`load_png_from_buffer`), nicht `Image.load_from_file` (Grund: `.import`-Dateien, siehe Handbuch Phase 4) |
| Das Theme-Wechsel-Verhalten aendern (welches Theme aktiv ist, was beim Wechsel passiert) | `autoload/theme_manager.gd` | `set_current_theme()`, `refresh_themes()` | Seit T32; Autoload in `project.godot` registriert. Signal `theme_changed` loest das Umfaerben der TileViews aus (`scripts/view/board_view.gd`). Debug-Taste T: Konstante `DEBUG_THEME_KEY` |
| Den Hintergrund eines Themes aendern | `Themes/<Name>/theme.json`, `Themes/<Name>/background.png` | – | Seit K32; Datei `background.png` (kleingeschrieben, empfohlen 3840x1620 px) oder `background_color` / `background_color_bottom` in der `theme.json`. Bild geht vor Farben; ohne beides gilt der Rueckfall-Pfad bzw. Standardverlauf. Beispielwerte schreibt `tools/generate_standard_theme.gd` bzw. `tools/generate_test_theme.gd` |
| Die Git-Regeln ändern | `docs/spec/06_git_und_sicherheit.md` | – | Abstimmung mit dem Auftraggeber |