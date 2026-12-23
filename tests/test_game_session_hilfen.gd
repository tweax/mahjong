## test_game_session_hilfen.gd
##
## Zweck: Test-T20 (Teil 2 von 2, aufgeteilt durch Korrekturaufgabe
##        K08) - Zaehler und Hilfsfunktionen der Session
##        (GameSession): Hinweise, Undo, Mischen, Festgefahren und
##        Aufgeben. Die Spielende-/Zustands-Tests stehen in
##        test_game_session_end.gd, der gemeinsame Aufbau in
##        session_end_helfer.gd. Geprueft werden die Akzeptanz-
##        kriterien aus docs/spec/phase_2_logik.md:
##        3. Hinweis und "alle Paare" erhoehen den Zaehler und melden
##           hint_shown bzw. hints_shown.
##        4. Undo holt das letzte Paar zurueck und erhoeht den Zaehler.
##        5. Festgefahren-Brett (Steine uebrig, kein freies passendes
##           Paar) -> STUCK + no_move_available; Undo oder Mischen
##           fuehren zurueck nach PLAYING.
##        6. give_up() ist erst im Zustand STUCK wirksam und meldet
##           game_finished mit won=false.
##        7. start() setzt alle Zustaende und Zaehler zurueck.
## Zusammenspiel: Der Test-Runner (tests/run_tests.gd) findet diese
##        Datei ueber den Namen "test_*.gd". Die Datei erbt von
##        SessionEndHelfer (der wieder von TestBase erbt). Getestet
##        wird scripts/logic/game_session.gd (T19+T20) mit
##        SessionCounters (T20), HintFinder (T18) und Shuffler (T17).
##        MatchRules ist hier nur Lesewerkzeug im Test; geaendert
##        wird es nicht.
## Wo aendere ich was?:
##   - Neue Regel fuer Hinweise/Undo/Mischen/Festgefahren: hier einen
##     Test ergaenzen.
##   - Festgefahren-Brett anders praepariieren:
##     _setze_fest_brett() in session_end_helfer.gd.
## Lernhinweise:
##   - Das festgefahrene Brett besteht aus 6 Steinen: zwei Stapel
##     (oberer Stein bedeckt den unteren) plus zwei weit entfernte
##     Einzelsteine. Nur die beiden Einzelsteine passen zusammen
##     (bamboo_1); nach ihrem Entfernen ist kein freies Paar mehr
##     uebrig -> das Brett ist festgefahren.
extends SessionEndHelfer


## Akzeptanzkriterium 3: request_hint() und request_all_pairs()
## erhoehen den Hinweis-Zaehler und melden die Paare; in Pause
## werden sie ignoriert.
func test_hinweise_zaehlen_und_melden() -> void:
	var session := _neue_session()
	session.request_hint()
	assert_eq(session.zaehler.hints, 1, "Ein Hinweis erhoeht den Zaehler.")
	assert_eq(_anzahl_hint_shown, 1, "hint_shown wird emittiert.")
	assert_true(MatchRules.tiles_match(_letztes_hint_a, _letztes_hint_b), "Das Hinweis-Paar passt zusammen.")
	assert_true(session.board.is_tile_free(_letztes_hint_a) and session.board.is_tile_free(_letztes_hint_b), "Beide Hinweis-Steine sind frei.")
	session.request_all_pairs()
	assert_eq(session.zaehler.hints, 2, "Auch 'alle Paare' zaehlt als EIN Hinweis.")
	assert_eq(_anzahl_hints_shown, 1, "hints_shown wird emittiert.")
	assert_true(_letztes_hints_shown.size() > 0, "Es wird mindestens ein Paar gelistet.")
	for paar: Array in _letztes_hints_shown:
		assert_true(MatchRules.tiles_match(paar[0], paar[1]), "Jedes gelistete Paar passt zusammen.")
	# In Pause sind keine Hinweis-Wuensche wirksam.
	session.pause()
	session.request_hint()
	session.request_all_pairs()
	assert_eq(session.zaehler.hints, 2, "Hinweise in Pause werden ignoriert.")
	assert_eq(_anzahl_hint_shown, 1, "In Pause kommt kein hint_shown.")
	assert_eq(_anzahl_hints_shown, 1, "In Pause kommt kein hints_shown.")


## Akzeptanzkriterium 4a: Undo ohne Verlauf tut nichts.
func test_undo_ohne_verlauf_tut_nichts() -> void:
	var session := _neue_session()
	session.undo()
	assert_eq(session.zaehler.undos, 0, "Ein Undo aus leerem Verlauf zaehlt nicht.")
	assert_eq(_anzahl_undo_done, 0, "Ohne Undo passiert nichts (kein undo_done).")
	assert_eq(session.board.remaining_count(), 144, "Das Brett bleibt unangetastet.")


## Akzeptanzkriterium 4b: Undo holt das zuletzt entfernte Paar
## zurueck, erhoeht den Zaehler und meldet undo_done.
func test_undo_holt_letztes_paar_zurueck() -> void:
	var session := _neue_session()
	var paar: Array = BoardGenerator.last_solution[0]
	session.on_tile_clicked(paar[0])
	session.on_tile_clicked(paar[1])
	assert_eq(session.board.remaining_count(), 142, "Das Paar ist entfernt.")
	session.undo()
	assert_eq(session.zaehler.undos, 1, "Der Undo erhoeht den Zaehler.")
	assert_eq(_anzahl_undo_done, 1, "undo_done wird emittiert.")
	assert_true(_letztes_undo_a == paar[0] and _letztes_undo_b == paar[1], "undo_done meldet das zurueckgeholte Paar.")
	assert_eq(session.board.remaining_count(), 144, "Beide Steine liegen wieder auf dem Brett.")
	assert_true(not paar[0].removed and not paar[1].removed, "Die Steine sind nicht mehr entfernt.")
	assert_eq(session.verlauf.size(), 0, "Der Zug ist aus dem Verlauf verschwunden.")
	# Ein Weiterer Undo gibt es nicht mehr: der Verlauf ist leer.
	session.undo()
	assert_eq(session.zaehler.undos, 1, "Der zweite Undo zaehlt nicht (Verlauf leer).")


## Akzeptanzkriterium 5a: Praepariertes Brett ohne moeglichen Zug
## -> STUCK und no_move_available; Klicks werden ignoriert;
## undo fuehrt zurueck nach PLAYING.
func test_festgefahren_undo_fuehrt_zurueck() -> void:
	var session := _neue_session()
	_setze_fest_brett(session)
	_entferne_das_freie_paar(session)
	assert_eq(_anzahl_pair_removed, 1, "Das freie Paar wurde entfernt.")
	assert_eq(session.zustand, GameSession.State.STUCK, "Steine uebrig, kein freies Paar -> STUCK.")
	assert_eq(_anzahl_no_move, 1, "no_move_available wird gemeldet.")
	# Klicks im Zustand STUCK werden ignoriert.
	# Vorher auf null setzen: Der Zaehler zaehlt ALLE Selektionen
	# seit dem Session-Start, inklusive des Selektions-Klicks in
	# _entferne_das_freie_paar - die ist hier nicht gemeint.
	_anzahl_selected = 0
	session.on_tile_clicked(session.board.get_tile_at(0, 0, 1))
	assert_eq(_anzahl_selected, 0, "Klicks bei STUCK werden ignoriert.")
	session.undo()
	assert_eq(session.zaehler.undos, 1, "Der Undo aus STUCK zaehlt.")
	assert_eq(session.zustand, GameSession.State.PLAYING, "Undo fuehrt zurueck nach PLAYING.")
	assert_eq(session.board.remaining_count(), 6, "Alle sechs Steine liegen wieder da.")
	assert_eq(session.board.get_free_tiles().size(), 4, "Wieder 4 freie Steine (je einer pro Stapel + die Einzelsteine).")


## Akzeptanzkriterium 5b: Mischen loest das Festgefahren-Sein;
## das Brett bleibt vollstaendig, danach gibt es wieder einen Zug.
func test_festgefahren_mischen_fuehrt_zurueck() -> void:
	var session := _neue_session()
	_setze_fest_brett(session)
	_entferne_das_freie_paar(session)
	assert_eq(session.zustand, GameSession.State.STUCK, "Vor dem Mischen: STUCK.")
	session.shuffle()
	assert_eq(session.zaehler.shuffles, 1, "Das Mischen erhoeht den Zaehler.")
	assert_eq(_anzahl_board_shuffled, 1, "board_shuffled wird emittiert.")
	assert_eq(session.zustand, GameSession.State.PLAYING, "Mischen fuehrt zurueck nach PLAYING.")
	assert_eq(session.board.remaining_count(), 4, "Mischen entfernt und fuegt keine Steine hinzu.")
	assert_true(HintFinder.has_move(session.board), "Nach dem Mischen gibt es wieder einen moeglichen Zug.")


## Akzeptanzkriterium 6: give_up() ist erst im Zustand STUCK
## wirksam und meldet game_finished mit won=false.
func test_give_up_geht_nur_beim_festgefahren_sein() -> void:
	var session := _neue_session()
	session.give_up()
	assert_eq(_anzahl_game_finished, 0, "give_up() im Zustand PLAYING wird ignoriert.")
	_setze_fest_brett(session)
	_entferne_das_freie_paar(session)
	session.give_up()
	assert_eq(_anzahl_game_finished, 1, "Im Zustand STUCK meldet give_up() das Spielende.")
	assert_true(_letztes_ergebnis["won"] == false, "Ergebnis: won == false (aufgegeben).")
	assert_eq(_letztes_ergebnis["layout_id"], _layout.id, "Ergebnis: die Layout-id steht drin.")


## Akzeptanzkriterium 7: start() setzt Zustand, Zaehler und Verlauf
## eines bereits gespielten Spiels vollstaendig zurueck.
func test_start_setzt_alles_zurueck() -> void:
	var session := _neue_session()
	var paar: Array = BoardGenerator.last_solution[0]
	session.on_tile_clicked(paar[0])
	session.on_tile_clicked(paar[1])
	session.request_hint()
	session.undo()
	session.tick(3.0)
	session.start(_layout, TEST_SEED)
	assert_eq(session.zustand, GameSession.State.PLAYING, "Nach start() laeuft das Spiel.")
	assert_eq(session.zaehler.hints, 0, "Hinweis-Zaehler zurueckgesetzt.")
	assert_eq(session.zaehler.undos, 0, "Undo-Zaehler zurueckgesetzt.")
	assert_eq(session.zaehler.pairs_removed, 0, "Paar-Zaehler zurueckgesetzt.")
	assert_eq(session.zaehler.elapsed_seconds, 0.0, "Zeit zurueckgesetzt.")
	assert_eq(session.verlauf.size(), 0, "Der Zug-Verlauf ist leer.")
	assert_eq(session.board.remaining_count(), 144, "Das neue Brett hat alle 144 Steine.")