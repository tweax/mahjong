## test_game_session_end.gd
##
## Zweck: Test-T20 (Teil 1 von 2, aufgeteilt durch Korrekturaufgabe
##        K08) - Spielende und Zustaende der Session (GameSession).
##        Die Tests zu Zaehlern und Hilfsfunktionen stehen in
##        test_game_session_hilfen.gd, der gemeinsame Aufbau in
##        session_end_helfer.gd. Geprueft werden die Akzeptanz-
##        kriterien aus docs/spec/phase_2_logik.md:
##        1. Komplettes Durchspielen per last_solution -> WON mit
##           korrektem Ergebnis-Dictionary (Dokument 04).
##        2. Pause stoppt die Zeit; Klicks in Pause werden ignoriert;
##           resume() macht weiter.
## Zusammenspiel: Der Test-Runner (tests/run_tests.gd) findet diese
##        Datei ueber den Namen "test_*.gd". Die Datei erbt von
##        SessionEndHelfer (der wieder von TestBase erbt). Getestet
##        wird scripts/logic/game_session.gd (T19+T20).
## Wo aendere ich was?:
##   - Neue Regel fuer Spielende/Zustaende: hier einen Test ergaenzen.
##   - Aufbau aendern (Session, Signal-Zaehler, festgefahrenes Brett):
##     session_end_helfer.gd.
## Lernhinweise:
##   - Vererbung ueber Dateien: "extends SessionEndHelfer" erbt den
##     gesamten Aufbau aus dieser einen Datei; hier stehen nur die
##     Tests selbst.
##   - Signale werden hier ueber BENANNTE Funktionen gezaehlt
##     (Projekt-Konvention: keine Lambdas), genau wie in
##     test_game_session.gd.
extends SessionEndHelfer


## Akzeptanzkriterium 1: Komplettes Durchspielen per last_solution
## ergibt WON; game_finished meldet das vollstaendige Ergebnis-
## Dictionary aus Dokument 04; danach laeuft die Zeit nicht mehr.
func test_vollstaendige_partie_ergibt_sieg() -> void:
	var session := _neue_session()
	# Die Loesung wird in ihrer eigenen Reihenfolge abgespielt:
	# Jedes Paar ist in diesem Moment garantiert frei.
	for paar: Array in BoardGenerator.last_solution:
		session.tick(0.25)
		session.on_tile_clicked(paar[0])
		session.on_tile_clicked(paar[1])
	assert_eq(session.zustand, GameSession.State.WON, "Alle 144 Steine entfernt -> WON.")
	assert_eq(session.board.remaining_count(), 0, "Das Brett ist leer.")
	assert_eq(_anzahl_pair_removed, 72, "Es wurden 72 Paare entfernt.")
	assert_eq(_anzahl_game_finished, 1, "game_finished kommt genau einmal.")
	assert_true(_letztes_ergebnis["won"] == true, "Ergebnis: won == true.")
	assert_eq(_letztes_ergebnis["seconds"], 18.0, "Ergebnis: 72 * 0.25 s vergangen.")
	assert_eq(_letztes_ergebnis["hints"], 0, "Ergebnis: keine Hinweise genutzt.")
	assert_eq(_letztes_ergebnis["undos"], 0, "Ergebnis: keine Undos.")
	assert_eq(_letztes_ergebnis["shuffles"], 0, "Ergebnis: nicht gemischt.")
	assert_eq(_letztes_ergebnis["layout_id"], _layout.id, "Ergebnis: die Layout-id.")
	assert_eq(_letztes_ergebnis["theme_id"], session.theme_id, "Ergebnis: die Theme-id.")
	assert_eq(_anzahl_state_changed, 1, "state_changed: PLAYING -> WON, einmal.")
	# Nach dem Sieg laeuft die Zeit nicht weiter.
	session.tick(5.0)
	assert_eq(session.zaehler.elapsed_seconds, 18.0, "Im Zustand WON zaehlt tick() die Zeit nicht mehr.")


## Akzeptanzkriterium 2: Pause stoppt die Zeit und blockiert Klicks;
## resume() fuehrt zum Zustand PLAYING zurueck.
func test_pause_stoppt_zeit_und_blockiert_klicks() -> void:
	var session := _neue_session()
	session.pause()
	assert_eq(session.zustand, GameSession.State.PAUSED, "pause() setzt den Zustand PAUSED.")
	assert_eq(_letzter_neuer_zustand, GameSession.State.PAUSED, "state_changed meldet den neuen Zustand.")
	var paar: Array = BoardGenerator.last_solution[0]
	session.on_tile_clicked(paar[0])
	assert_eq(_anzahl_selected, 0, "Klicks in Pause werden ignoriert.")
	session.tick(5.0)
	assert_eq(session.zaehler.elapsed_seconds, 0.0, "In Pause laeuft die Zeit nicht.")
	session.resume()
	assert_eq(session.zustand, GameSession.State.PLAYING, "resume() setzt den Zustand PLAYING.")
	session.on_tile_clicked(paar[0])
	assert_eq(_anzahl_selected, 1, "Nach resume() funktionieren Klicks wieder.")
	session.tick(2.0)
	assert_eq(session.zaehler.elapsed_seconds, 2.0, "Nach resume() laeuft die Zeit wieder.")