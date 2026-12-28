# Korrekturaufgaben aus Prüfungen

Diese Datei sammelt Korrekturaufgaben (K), die aus Prüfungen abgeschlossener Aufgaben entstanden sind.

- **ID:** `K01`, `K02`, ... – projektweit fortlaufend, nie wiederverwenden.
- **Felder:** wie bei einer normalen Aufgabe (Ziel, Abhängigkeiten, Dateien, Schnittstelle, Schritte, Akzeptanzkriterien, Teststrategie, Status), zusätzlich **Quelle** (geprüfte Aufgabe und Fund-Nummer) und **Schwere** (kritisch / sollte behoben werden / Schönheitsfehler).
- **Ablauf:** wie bei normalen Aufgaben (siehe `SPEC.md`, Arbeitsanweisung): offene Korrekturaufgaben haben Vorrang, eine pro Durchlauf, Tests, Handbuch, Status hier UND in der SPEC.md-Tabelle, Commit `Kxx: ...`, Push.
- **AK-STD** gilt wie überall (`03_konventionen.md`).

> **Hinweis:** K27 und K28 wurden nicht vergeben. (Geprüft per `git log -S "K27"` bzw. `-S "K28"` auf diese Datei: keine Treffer in der Historie.)

## Korrekturaufgaben

### K01 – Überschrift für den T20-Abschnitt in der Phasendatei ergänzen
- **Quelle:** T20-Prüfung, Fund 1
- **Schwere:** Schönheitsfehler
- **Ziel:** Der T20-Block in `docs/spec/phase_2_logik.md` hat keine `### T20 – ...`-Überschrift; alle anderen Aufgaben (T09–T19) haben eine.
- **Abhängigkeiten:** keine
- **Dateien:** `docs/spec/phase_2_logik.md`
- **Schnittstelle:** keine (nur Doku, kein Code betroffen).
- **Schritte:** 1. Vor die Zeile `- **Ziel:**` des T20-Blocks (derzeit um Zeile 126) die Überschrift `### T20 – Spielende, Zustände, Zähler und Hilfsfunktionen` einfügen. 2. Mit `git diff` prüfen, dass sonst nichts geändert wurde.
- **Akzeptanzkriterien:** Die Überschrift existiert und passt im Format zu T09–T19. Der übrige T20-Inhalt ist unverändert. AK-STD.
- **Teststrategie:** Kein Code betroffen; der komplette Testlauf muss weiter BESTANDEN melden (inkl. Secret-Scan).
- **Status:** `[x]` – erledigt. Notiz: Überschrift `### T20 – Spielende, Zustände, Zähler und Hilfsfunktionen` vor dem T20-Block eingefügt; Format passt zu T09–T19, übriger Inhalt unverändert (per `git diff` geprüft: eine Zeile hinzugefügt).

### K02 – give_up() in der Schnittstellenliste von 05_architektur.md ergänzen
- **Quelle:** T20-Prüfung, Fund 2
- **Schwere:** sollte behoben werden
- **Ziel:** `docs/spec/05_architektur.md` listet das GameSession-Interface (Zeilen 62–70) ohne `give_up()`; der Code (`scripts/logic/game_session.gd`) und die Phasendatei (T20) verlangen die Methode aber.
- **Abhängigkeiten:** keine
- **Dateien:** `docs/spec/05_architektur.md`
- **Schnittstelle:** keine Änderung am Interface (nur Doku); danach stimmt die Doku mit dem Code überein.
- **Schritte:** 1. Im GameSession-Interface-Block von `05_architektur.md` die Zeile `func give_up() -> void` mit dem Kommentar "nur aus STUCK wirksam" ergänzen. 2. Mit `scripts/logic/game_session.gd` und dem T20-Block in `phase_2_logik.md` abgleichen.
- **Akzeptanzkriterien:** `give_up()` steht in der 05-Schnittstellenliste; Name und Signatur stimmen exakt mit Code und Phasendatei überein. AK-STD.
- **Teststrategie:** Kein Code betroffen; der komplette Testlauf muss weiter BESTANDEN melden (inkl. Secret-Scan).
- **Status:** `[x]` – erledigt. Notiz: `func give_up() -> void` mit dem Kommentar "nur aus STUCK wirksam" in die GameSession-Schnittstellenliste von `docs/spec/05_architektur.md` eingefuegt (nach `tick()`, in der Reihenfolge des Codes). Signatur stimmt exakt mit `scripts/logic/game_session.gd` (Zeile mit `func give_up()`) und dem T20-Block in `phase_2_logik.md` ueberein. Kein Code geaendert; kompletter Testlauf und Secret-Scan BESTANDEN.

### K03 – Glossar-Einträge für T20 aktualisieren und ergänzen
- **Quelle:** T20-Prüfung, Fund 3
- **Schwere:** sollte behoben werden
- **Ziel:** Der GameSession-Eintrag in `docs/glossar.md` (um Zeile 186–187) sagt noch, die T20-Funktionen "kommen mit T20" (Zukunft), obwohl T20 erledigt ist. Es fehlen Einträge für SessionCounters, Festgefahren/STUCK, Ergebnis-Dictionary und Zustand.
- **Abhängigkeiten:** keine
- **Dateien:** `docs/glossar.md`
- **Schnittstelle:** keine.
- **Schritte:** 1. GameSession-Eintrag in der Gegenwart umformulieren ("Seit T20 gehören dazu ..."). 2. Je einen Eintrag in einfacher Sprache ergänzen für: `SessionCounters`, Festgefahren/STUCK, Ergebnis-Dictionary (`game_finished`), Zustand (`State`). 3. Begriffe mit `04_datenmodelle.md` und `05_architektur.md` abgleichen.
- **Akzeptanzkriterien:** Keine Zukunfts-Aussage zu T20 mehr im GameSession-Eintrag; jeder der vier Begriffe hat einen eigenen Eintrag; Format und Ordnung wie bei den bestehenden Einträgen. AK-STD.
- **Teststrategie:** Kein Code betroffen; der komplette Testlauf muss weiter BESTANDEN melden (inkl. Secret-Scan).
- **Status:** `[x]` – erledigt. Notiz: GameSession-Eintrag in der Gegenwart umformuliert ("Seit T20 gehören dazu ..."); vier neue Einträge ergänzt: `SessionCounters`, `Zustand (State)`, `Festgefahren (STUCK)` und `Ergebnis-Dictionary (game_finished)`. Begriffe mit `04_datenmodelle.md` (Ergebnis-Felder, State-Enum) und `05_architektur.md` (Signale, `give_up()` nur aus STUCK) abgeglichen. Format wie bei den bestehenden Einträgen; kein Code geändert, kompletter Testlauf und Secret-Scan BESTANDEN.

### K04 – Änderungsleitfaden um T20-Einträge ergänzen
- **Quelle:** T20-Prüfung, Fund 4
- **Schwere:** sollte behoben werden
- **Ziel:** `docs/aenderungsleitfaden.md` hat im Logik-Abschnitt keine Einträge zu den T20-Themen (Zähler, Spielende, Pause, Hinweise, Undo, Mischen, Aufgeben).
- **Abhängigkeiten:** keine
- **Dateien:** `docs/aenderungsleitfaden.md`
- **Schnittstelle:** keine.
- **Schritte:** 1. Im Logik-Abschnitt 2–3 Zeilen im Format der bestehenden Einträge ergänzen, z. B.: Zähler ändern/zurücksetzen -> `scripts/logic/session_counters.gd` (`reset()`); Spielende, Pause, Hinweis, Undo, Mischen, Aufgeben -> `scripts/logic/game_session.gd` (`request_hint()`, `request_all_pairs()`, `undo()`, `shuffle()`, `pause()`, `resume()`, `tick()`, `give_up()`, `_spiele_beendet()`). 2. Prüfen, dass alle genannten Funktionsnamen im Code existieren.
- **Akzeptanzkriterien:** Die Einträge existieren, die genannten Namen stimmen exakt mit dem Code überein, das Format passt zu den bestehenden Zeilen. AK-STD.
- **Teststrategie:** Kein Code betroffen; der komplette Testlauf muss weiter BESTANDEN melden (inkl. Secret-Scan).
- **Status:** `[x]` – erledigt. Notiz: Drei Einträge im Logik-Abschnitt von `docs/aenderungsleitfaden.md` ergänzt (nach dem T18-Misch-Eintrag): Zähler (`session_counters.gd`, `reset()`), Spielende/Zustände (`game_session.gd`: `_ende_pruefen()`, `_spiele_beendet()`, `pause()`, `resume()`, `give_up()`), Hinweis/Undo/Mischen (`request_hint()`, `request_all_pairs()`, `undo()`, `shuffle()`, `tick()`). Alle genannten Funktionsnamen wurden im Code geprüft und stimmen überein; `tests/test_game_session_end.gd` existiert. Format wie bei den bestehenden Zeilen; kein Code geändert; kompletter Testlauf und Secret-Scan BESTANDEN.

### K05 – Tippfehler in session_counters.gd korrigieren
- **Quelle:** T20-Prüfung, Fund 5
- **Schwere:** Schönheitsfehler
- **Ziel:** In `scripts/logic/session_counters.gd` (Zeile 43) steht im Kommentar "(seele: von GameSession.tick(delta) hochgezaehlt)"; statt "seele" muss "siehe" stehen.
- **Abhängigkeiten:** keine
- **Dateien:** `scripts/logic/session_counters.gd`
- **Schnittstelle:** keine (nur Kommentar).
- **Schritte:** 1. Im Kommentar von Zeile 43 "seele" durch "siehe" ersetzen. 2. Mit `git diff` prüfen, dass sonst nichts geändert wurde.
- **Akzeptanzkriterien:** Der Tippfehler ist behoben; der Kommentar ist sonst unverändert. AK-STD.
- **Teststrategie:** Testlauf muss BESTANDEN melden (inkl. Secret-Scan).
- **Status:** `[x]` – erledigt. Notiz: Im Kommentar von Zeile 43 in `scripts/logic/session_counters.gd` "seele" durch "siehe" ersetzt. `git diff` bestaetigt: genau eine Zeile geaendert, Kommentar sonst unverändert. Kompletter Testlauf (120 Tests) und Secret-Scan BESTANDEN. Kein Handbuch betroffen (nur Kommentar, keine Funktionsaenderung).

### K06 – Fachbegriffe in session_counters.gd korrigieren
- **Quelle:** T20-Prüfung, Fund 6
- **Schwere:** Schönheitsfehler
- **Ziel:** In `scripts/logic/session_counters.gd` steht in Zeile 22 "leves Objekt" (Godot-Fachbegriff: "leve Objekt" bzw. "leichtgewichtiges Objekt") und in Zeile 25 "Queue.free()" (richtig: `queue_free()`).
- **Abhängigkeiten:** keine
- **Dateien:** `scripts/logic/session_counters.gd`
- **Schnittstelle:** keine (nur Kommentare).
- **Schritte:** 1. "leves Objekt" in Zeile 22 zu "leve Objekt" (oder "leichtgewichtiges Objekt") korrigieren. 2. "Queue.free()" in Zeile 25 zu "queue_free()" korrigieren.
- **Akzeptanzkriterien:** Beide Stellen verwenden die richtigen Godot-Begriffe; der Rest ist unverändert. AK-STD.
- **Teststrategie:** Testlauf muss BESTANDEN melden (inkl. Secret-Scan).
- **Status:** `[x]` – erledigt. Notiz: "leves Objekt" in "leve Objekt" und "Queue.free()" in "queue_free()" korrigiert (Godot-Doku per Context7 geprüft: "leve object" ist der offizielle Begriff für lightweight objects; `queue_free()` ist die Node-Methode). `git diff` bestaetigt: genau zwei Zeilen geaendert, nur Kommentare. Kompletter Testlauf (120 Tests) und Secret-Scan BESTANDEN. Kein Handbuch betroffen (nur Kommentar, keine Funktionsaenderung).

### K07 – Schreibweise in session_counters.gd vereinheitlichen
- **Quelle:** T20-Prüfung, Fund 7
- **Schwere:** Schönheitsfehler
- **Ziel:** In `scripts/logic/session_counters.gd` enthalten die Kommentare in Zeile 6 und 12 echte Umlaute ("fließen", "Zählkram"); alle anderen Code-Kommentare im Projekt (und der übrige Teil der Datei) schreiben konsequent ASCII-Deutsch ("fuer", "Zaehler", "zurueck").
- **Abhängigkeiten:** keine
- **Dateien:** `scripts/logic/session_counters.gd`
- **Schnittstelle:** keine (nur Kommentare).
- **Schritte:** 1. "fließen" durch "fliessen" und "Zählkram" durch "Zaehlkram" ersetzen. 2. Per Suche prüfen, dass keine echten Umlaute mehr in der Datei stehen (die Bezeichner sind bereits ASCII).
- **Akzeptanzkriterien:** Die Datei verwendet in Kommentaren durchgehend ASCII-Deutsch wie der Rest des Codes; die Bezeichner sind unverändert. AK-STD.
- **Teststrategie:** Testlauf muss BESTANDEN melden (inkl. Secret-Scan).
- **Status:** `[x]` – erledigt. Notiz: "fließen" in "fliessen" (Zeile 6) und "Zählkram" in "Zaehlkram" (Zeile 12) ersetzt. Umlaut-Suche bestaetigt: keine echten Umlaute mehr in der Datei; Bezeichner unverändert. `git diff` bestaetigt: genau zwei Zeilen geaendert, nur Kommentare. Kompletter Testlauf (120 Tests) und Secret-Scan BESTANDEN. Kein Handbuch betroffen (nur Kommentar, keine Funktionsaenderung).

### K08 – test_game_session_end.gd aufteilen oder Abweichung dokumentieren
- **Quelle:** T20-Prüfung, Fund 8
- **Schwere:** sollte behoben werden
- **Ziel:** `tests/test_game_session_end.gd` hat ca. 225 Codezeilen (Grenze: ca. 150, siehe `03_konventionen.md`) und ist damit das größte Script des Projekts.
- **Abhängigkeiten:** keine
- **Dateien:** `tests/test_game_session_end.gd`, ggf. eine neue Testdatei, `tests/run_tests.gd`
- **Schnittstelle:** keine Änderung am Produktionscode; alle 9 Testfunktionen müssen über den Test-Runner weiterlaufen.
- **Schritte:** 1. Die Testdatei in zwei thematisch sinnvolle Dateien aufteilen (z. B. Endsziel-/Zustands-Tests und Zähler-/Hilfsfunktionen-Tests). 2. Die neue Datei in `tests/run_tests.gd` registrieren. 3. Testlauf ausführen. Alternative: Abweichung dokumentieren (siehe Akzeptanzkriterien).
- **Akzeptanzkriterien:** Jede Testdatei hat höchstens ca. 150 Codezeilen; ODER die Abweichung ist in der T20-Notiz in `phase_2_logik.md` begründet dokumentiert. Alle 9 Tests laufen weiter und bestehen. AK-STD.
- **Teststrategie:** Testlauf (`godot --headless --path . -s res://tests/run_tests.gd`) muss BESTANDEN melden, inklusive Secret-Scan.
- **Status:** `[x]` – erledigt. Notiz: Die 9 Tests wurden aufgeteilt (nicht nur dokumentiert): `tests/test_game_session_end.gd` bleibt mit den Spielende-/Zustands-Tests (Sieg, Pause, 37 Codezeilen), die Zaehler-/Hilfsfunktionen-Tests (Hinweise, Undo, Festgefahren, Aufgeben, start-Reset) stehen in der neuen Datei `tests/test_game_session_hilfen.gd` (93 Codezeilen). Der gemeinsame Aufbau (frische Session mit Signal-Zaehlern, Layout-Lader, festgefahrenes Brett) liegt in `tests/session_end_helfer.gd` (class_name `SessionEndHelfer`, 102 Codezeilen); der Name beginnt nicht mit "test_", deshalb ueberspringt ihn der Runner automatisch – `run_tests.gd` brauchte keine Anpassung. Alle 9 Testfunktionen laufen mit unveraenderten Namen weiter und bestehen. Kompletter Testlauf (16 Testdateien) und Secret-Scan BESTANDEN, keine Fehler/Warnungen in der Konsole.

### K09 – Größe von game_session.gd entscheiden und dokumentieren
- **Quelle:** T20-Prüfung, Fund 9
- **Schwere:** Schönheitsfehler
- **Ziel:** `scripts/logic/game_session.gd` hat 371 Zeilen gesamt; `03_konventionen.md` nennt max. ca. 300 Zeilen Gesamtlänge. Die Codezeilen-Grenze (ca. 150) ist eingehalten (145 Codezeilen) – der Überschuss stammt aus den geforderten Kommentaren.
- **Abhängigkeiten:** keine
- **Dateien:** `scripts/logic/game_session.gd`, ggf. `docs/spec/phase_2_logik.md` (T20-Notiz)
- **Schnittstelle:** keine Änderung am Interface.
- **Schritte:** 1. Entscheidung treffen: (a) bewusst akzeptieren und den Grund in der T20-Notiz in `phase_2_logik.md` dokumentieren (laut Prüfung empfohlen), oder (b) Kommentarichte leicht straffen, oder (c) das Script aufteilen. 2. Bei (b) oder (c): umsetzen und den Testlauf ausführen.
- **Akzeptanzkriterien:** Die Entscheidung ist umgesetzt ODER in der T20-Notiz begründet dokumentiert. Bei Code-Änderung: alle Tests bestehen. AK-STD.
- **Teststrategie:** Testlauf muss BESTANDEN melden (inkl. Secret-Scan; zwingend, falls Code geändert wird).
- **Status:** `[x]` – erledigt. Notiz: Entscheidung (a) gewaehlt: die Groesse bewusst akzeptiert und in der T20-Notiz in `docs/spec/phase_2_logik.md` begruendet dokumentiert (wie von der Prüfung empfohlen). Verifiziert: `scripts/logic/game_session.gd` hat 371 Zeilen gesamt, aber nur 145 Codezeilen ohne Kommentare und Leerzeilen - die Grenze von ca. 150 Codezeilen aus `03_konventionen.md` ist eingehalten, der Ueberschuss stammt aus den geforderten Kommentaren (Kopfkommentar, `##`-Kommentare, Schrittkommentare). Kein Code geaendert (weder aufteilen noch Kommentare straffen), daher keine Test-Änderungen; kompletter Testlauf und Secret-Scan BESTANDEN.

### K10 – Doppelte Funktion _baue_steine_unten in tile_view_test.gd entfernen
- **Quelle:** T21-Prüfung, Fund 1
- **Schwere:** kritisch
- **Ziel:** `scripts/debug/tile_view_test.gd` definiert `_baue_steine_unten()` zweimal (Zeile 70 und Zeile 96). Godot meldet daraus einen Parse-Fehler ("Function has the same name as a previously declared function", verifiziert mit `--check-only`). Die manuelle Testszene `scenes/debug/tile_view_test.tscn` kann dadurch nicht geladen werden; die Teststrategie von T21 ("Manuell mit Testszene, Zustände per Tasten umschalten") ist damit derzeit nicht durchführbar (AK-STD 1 und 6 verletzt).
- **Abhängigkeiten:** T21
- **Dateien:** `scripts/debug/tile_view_test.gd`
- **Schnittstelle:** keine Änderung am öffentlichen Interface; die Szene `scenes/debug/tile_view_test.tscn` muss danach wieder fehlerfrei laden.
- **Schritte:** 1. Die erste, veraltete Definition von `_baue_steine_unten()` (Zeilen 69-80 inklusive `##`-Kommentar) löschen und die zweite, vollständige Definition (ab Zeile 94, inkl. Markierungs-Rahmen) behalten. 2. Parse-Check ausführen: `& $env:GODOT_BIN --headless --path . --check-only --script res://scripts/debug/tile_view_test.gd` muss ohne Fehler durchlaufen. 3. Manuell prüfen, dass die Testszene startet und die Tasten 1-4 sowie die Pfeiltasten funktionieren.
- **Akzeptanzkriterien:** `scripts/debug/tile_view_test.gd` übersetzungsfehlerfrei (Parse-Check ohne Meldung); `scenes/debug/tile_view_test.tscn` lädt ohne Fehler in der Konsole; alle vier Zustände per Tasten umschaltbar; kompletter Testlauf und Secret-Scan BESTANDEN. AK-STD.
- **Teststrategie:** Parse-Check (`--check-only`) auf das Skript, kompletter Testlauf (`& $env:GODOT_BIN --headless --path . -s res://tests/run_tests.gd`) und Secret-Scan; zusätzlich manueller Start der Testszene (Tasten 1-4, Pfeiltasten links/rechts).
- **Status:** `[x]` – erledigt. Notiz: Die veraltete, doppelte `_baue_steine_unten()` (ohne Markierungs-Rahmen) wurde geloescht; die vollstaendige Definition bleibt. Dabei traten drei versteckte Fehler zutage, die vom Parse-Fehler verdeckt waren und K10s eigene Akzeptanzkriterien ("Parse-Check ohne Meldung", "Szene laedt ohne Fehler") verhinderten; der Nutzer hat die Erweiterung freigegeben: (1) `wrapi()` in `tile_view_test.gd` wurde mit 2 Argumenten aufgerufen, Godot 4.8 erwartet aber 3 (`wrapi(value, min, max)`); jetzt `wrapi(..., 0, _steine.size())`. (2) `tile_view.gd`: `tween_property()` liefert ein `PropertyTweener`-Objekt, das in Godot 4.8 nicht mehr von `Tween` erbt (sondern von `Tweener`); die Typangabe von `grow_step`/`shrink_step` wurde von `Tween` auf `PropertyTweener` geaendert. (3) `tile_view_test.gd`: `setup()` wurde vor `add_child()` aufgerufen, wodurch die `@onready`-Nodes (z. B. `Hintergrund`) noch null waren (Laufzeitfehler in `_apply_placeholder_background`); Reihenfolge vertauscht: View erst in den Baum haengen, dann `setup()`. Verifiziert: Parse-Checks fuer `scripts/debug/tile_view_test.gd` UND `scripts/view/tile_view.gd` ohne Meldung, Szenenstart headless ohne Konsolenfehler, 125 Tests PASS, Secret-Scan BESTANDEN. Der manuelle Tastentest (1-4, Pfeiltasten) erfordert einen GUI-Start durch den Nutzer; der Codepfad ist geprueft und der korrigierte `wrapi`-Bereich (0 bis Anzahl) logisch verifiziert. Handbuch nicht betroffen: K10 stellt das bereits dokumentierte Verhalten wieder her (docs/handbuch/03_phase_3_darstellung.md passt zum korrigierten Stand).

### K11 – BoardGeometry in der Schichten-Liste von 05_architektur.md ergänzen
- **Quelle:** T21-Prüfung, Fund 2
- **Schwere:** sollte behoben werden
- **Ziel:** `docs/spec/05_architektur.md` listet in der Schichten-Übersicht (Zeile 16) unter "Darstellung (scripts/view)" FrameCalculator, BoardView, TileView, BoardFit, TilePicker und BoardCursor auf, aber nicht die seit T21 vorhandene Klasse `BoardGeometry` (`scripts/view/board_geometry.gd`, Positionsrechnung über `tile_position()`). Die Architektur-Doku stimmt damit nicht mit dem tatsächlichen Aufbau.
- **Abhängigkeiten:** T21
- **Dateien:** `docs/spec/05_architektur.md`
- **Schnittstelle:** keine Änderung am Code (nur Doku); `BoardGeometry` hat die Signatur `static func tile_position(tile: Tile) -> Vector2` (reine Berechnung, ohne Nodes).
- **Schritte:** 1. In Zeile 16 von `05_architektur.md` in der Darstellung-Liste `BoardGeometry` ergänzen (an passender Stelle, z. B. vor BoardView). 2. Prüfen, ob eine kurze Erwähnung der statischen Funktion sinnvoll ist, analog zu den anderen Einträgen.
- **Akzeptanzkriterien:** `BoardGeometry` steht in der Schichten-Liste von `05_architektur.md`; der Eintrag passt zum T21-Block in `phase_3_brett.md` und zum Code in `scripts/view/board_geometry.gd`. AK-STD.
- **Teststrategie:** Kein Code betroffen; der komplette Testlauf muss weiter BESTANDEN melden (inkl. Secret-Scan).
- **Status:** `[x]` – erledigt. Notiz: `BoardGeometry` in der Schichten-Liste (Darstellung, scripts/view) in `docs/spec/05_architektur.md` vor `BoardView` ergänzt – analog zur Reihenfolge in der T21-Schnittstelle (Geometrie zuerst, sie wird von TileView und BoardView benutzt). Keine kurze Erwähnung der statischen Funktion: alle anderen Einträge in dieser Liste nennen nur Klassennamen ohne Signatur, die Signatur `static func tile_position(tile: Tile) -> Vector2` steht bereits im T21-Block von `phase_3_brett.md` und im Kopfkommentar von `scripts/view/board_geometry.gd`. Kein Code geändert; kompletter Testlauf und Secret-Scan BESTANDEN.

### K12 – T21-Angaben in phase_3_brett.md vervollständigen
- **Quelle:** T21-Prüfung, Fund 3
- **Schwere:** Schönheitsfehler
- **Ziel:** Der T21-Block in `docs/spec/phase_3_brett.md` ist unvollständig: (a) Die Dateien-Liste (Zeile 7) nennt nur drei Dateien, der T21-Commit hat aber zusätzlich `scripts/debug/tile_view_test.gd`, `scenes/debug/tile_view_test.tscn` und `tests/test_board_geometry.gd` angelegt. (b) Die Schnittstelle (Zeile 8) nennt die Parameternamen `tile`, `tex` und `s`; der Code verwendet `new_tile`, `texture` und `new_state` (bewusst, weil `03_konventionen.md` Abkürzungen verbietet und `tile` den Membershadowing-Konflikt mit der Variable `tile` vermeidet). (c) Es fehlt eine kurze Notiz zu Abweichungen (Arbeitsanweisung Punkt 9 in `SPEC.md`).
- **Abhängigkeiten:** T21
- **Dateien:** `docs/spec/phase_3_brett.md`
- **Schnittstelle:** keine Code-Änderung; die Doku soll den tatsächlich gebauten Schnittstellen entsprechen.
- **Schritte:** 1. In der Dateien-Liste des T21-Blocks die drei genannten Dateien ergänzen. 2. In der Schnittstellen-Zeile die echten Parameternamen aus dem Code eintragen (`setup(new_tile: Tile)`, `set_texture(texture: Texture2D)`, `set_visual_state(new_state: VisualState)`). 3. Eine kurze Notiz zu Abweichungen ergänzen, die begründet, warum die Parameternamen von der ursprünglichen Angabe abweichen (Konventionsregeln in `03_konventionen.md`: keine Abkürzungen, kein Shadowing). 4. Mit `git diff` prüfen, dass sonst nichts geändert wurde; den Status `[x]` darf nicht geändert werden.
- **Akzeptanzkriterien:** Dateien-Liste und Schnittstelle entsprechen dem Code; die Abweichungs-Notiz erklärt die Parameternamen. Der übrige T21-Inhalt und der Status sind unverändert. AK-STD.
- **Teststrategie:** Kein Code betroffen; der komplette Testlauf muss weiter BESTANDEN melden (inkl. Secret-Scan).
- **Status:** `[x]` – erledigt. Notiz: (a) In der Dateien-Liste des T21-Blocks die drei fehlenden Dateien ergaenzt (`scripts/debug/tile_view_test.gd`, `scenes/debug/tile_view_test.tscn`, `tests/test_board_geometry.gd`; alle drei existieren und stammen aus dem T21-Commit). (b) In der Schnittstellen-Zeile die echten Parameternamen aus dem Code eingetragen (`setup(new_tile: Tile)`, `set_texture(texture: Texture2D)`, `set_visual_state(new_state: VisualState)`). (c) Kurze Abweichungs-Notiz am T21-Block ergaenzt, die die Parameternamen begruendet (03_konventionen.md: keine Abkuerzungen, kein Membershadowing mit der Variable `tile`). Der uebrige T21-Inhalt und der Status `[x]` sind unverändert (per `git diff` geprueft). Kein Code geaendert; kompletter Testlauf und Secret-Scan BESTANDEN.

### K13 – Magic Numbers und Platzierung der Darstellungs-Konstanten in tile_view.gd klären
- **Quelle:** T21-Prüfung, Fund 4 und Fund 5
- **Schwere:** Schönheitsfehler
- **Ziel:** Vier kleine Punkte rund um `scripts/view/tile_view.gd`: (a) `_placeholder_color()` (Zeile 203) verwendet `Color.from_hsv(hue_value, 0.45, 0.92)` mit den unbenannten Werten 0.45 und 0.92 (Magic Numbers, AK-STD 5); (b) der Kommentar zu `_placeholder_color()` (Zeilen 183-185) behauptet, "verschiedene Arten bekommen verschiedene Töne" - da der Farbton aus der Summe der Buchstabenwerte berechnet wird, können verschiedene Arten aber denselben Ton bekommen (die Aussage ist nicht garantiert); (c) die einstellbaren Darstellungs-Konstanten `FARB_BLOCKIERT`, `FARB_NEUTRAL`, `SKALA_GEWAHLT`, `SKALA_HINWEIS_KLEIN`, `SKALA_HINWEIS_GROSS`, `DAUER_HINWEIS_PULS` und `ECKEN_RADIUS` (Zeilen 38-55) stehen oben im Skript, während Konventionsregel 6 in `03_konventionen.md` und der Glossar-Eintrag "const" sagen, dass einstellbare Werte in `scripts/config/game_config.gd` gehören (nur lokal relevante Konstanten dürfen im Skript stehen) - hier ist die Einordnung unklar; (d) zwischen dem Ende von `_ready()` (Zeile 87) und dem `##`-Kommentar von `setup()` (Zeile 88) fehlt eine Leerzeile.
- **Abhängigkeiten:** T21, K10 (die manuelle Prüfung der Testszene funktioniert erst nach K10)
- **Dateien:** `scripts/view/tile_view.gd`, ggf. `scripts/config/game_config.gd`, ggf. `docs/spec/phase_3_brett.md` (Notiz)
- **Schnittstelle:** keine Änderung am Interface (nur Konstanten, Kommentare).
- **Schritte:** 1. Für die Werte 0.45 und 0.92 in `_placeholder_color()` benannte Konstanten anlegen (z. B. `PLATZHALTER_SAETTIGUNG` und `PLATZHALTER_HELLKEYT` mit Kommentar, Groß-Mit-Unterstrich wie die übrigen Konstanten). 2. Den Kommentar zu `_placeholder_color()` so präzisieren, dass er korrekt ist: gleiche Buchstabensumme ergibt denselben Ton; verschiedene Arten können denselben Ton bekommen. 3. Entscheidung treffen (analog K09): (a) die einstellbaren Darstellungs-Konstanten nach `scripts/config/game_config.gd` ziehen ODER (b) ihre lokale Relevanz kurz begründen - dann in der T21-Notiz in `phase_3_brett.md` dokumentieren. 4. Die fehlende Leerzeile vor dem `##`-Kommentar von `setup()` einfügen. 5. Kompletten Testlauf und Secret-Scan ausführen; bei Variante (a) zusätzlich die Testszene manuell prüfen (erst nach K10 möglich).
- **Akzeptanzkriterien:** Keine unbenannten Zahlen in `_placeholder_color()`; der Kommentar zur Farbregel ist korrekt; die Platzierung der Darstellungs-Konstanten ist entschieden und umgesetzt oder dokumentiert; die Leerzeile steht. Alle Tests bestehen. AK-STD.
- **Teststrategie:** Kompletter Testlauf (`& $env:GODOT_BIN --headless --path . -s res://tests/run_tests.gd`) und Secret-Scan BESTANDEN; bei Code-Änderung zusätzlich manueller Start der Testszene (erst nach K10 möglich).
- **Status:** `[x]` – erledigt. Notiz: (a) Die Magic Numbers in `_placeholder_color()` wurden benannt: neue Konstanten `PLATZHALTER_SAETTIGUNG` (0.45) und `PLATZHALTER_HELLHEIT` (0.92) im Konstanten-Block von `scripts/view/tile_view.gd`, jeweils mit Kommentar (die in K13 vorgeschlagene Schreibweise "HELLKEYT" war ein Tippfehler, verwendet wurde die korrekte ASCII-Schreibweise). (b) Der Kommentar zu `_placeholder_color()` ist korrigiert: gleiche Buchstabensumme ergibt denselben Ton; verschiedene Arten bekommen NICHT automatisch verschiedene Töne. (c) Platzierung entschieden wie in K09: Variante (b) – die Darstellungs-Konstanten bleiben oben in `tile_view.gd`, weil sie dort ausschließlich benutzt werden (per Suche geprüft) und nur das Aussehen eines einzelnen Steins beschreiben ("nur lokal relevante Konstanten" nach Konventionsregel 6). Die Begründung steht als K13-Nachtrag in der T21-Notiz in `docs/spec/phase_3_brett.md`; Glossar-Eintrag "const" wurde passend präzisiert. Variante (a) wurde verworfen, da sie zusätzlich einen manuellen GUI-Start der Testszene erfordert hätte. (d) Die fehlende Leerzeile zwischen `_ready()` und dem `##`-Kommentar von `setup()` wurde eingefügt. Zusätzlich im Kopfkommentar ("Wo ändere ich was?") und im Handbuch (`docs/handbuch/03_phase_3_darstellung.md`) die neuen Konstanten ergänzt. Verifiziert: Parse-Check für `scripts/view/tile_view.gd` ohne Meldung, kompletter Testlauf BESTANDEN, Secret-Scan BESTANDEN.
### K14 – Tippfehler in board_fit.gd korrigieren
- **Quelle:** T23-Prüfung, Fund 1
- **Schwere:** Schönheitsfehler
- **Ziel:** Der Kommentar zu Schritt 3 in `_einheitliche_skalierung()` (`scripts/view/board_fit.gd`, Zeile 91) enthält den Tippfehler "Die kleinere winskt" – gemeint ist "gewinnt".
- **Abhängigkeiten:** T23
- **Dateien:** `scripts/view/board_fit.gd`
- **Schnittstelle:** keine Änderung am Interface (nur Kommentar).
- **Schritte:** 1. Tippfehler in Zeile 91 berichtigen. 2. Kompletten Testlauf und Secret-Scan ausführen.
- **Akzeptanzkriterien:** Der Kommentar ist fehlerfrei und liesbar. Alle Tests bestehen. AK-STD.
- **Teststrategie:** Kompletter Testlauf (`& $env:GODOT_BIN --headless --path . -s res://tests/run_tests.gd`) und Secret-Scan BESTANDEN.
- **Status:** `[x]` – erledigt. Notiz: Tippfehler in Zeile 91 von `scripts/view/board_fit.gd` korrigiert ("winskt" -> "gewinnt"). `git diff` bestaetigt: genau eine Zeile geaendert, nur Kommentar, keine Funktionsaenderung. Kompletter Testlauf (18 Testdateien, alle PASS) und Secret-Scan BESTANDEN. Kein Handbuch betroffen (nur Kommentar).

### K15 – Prüfung auf einheitliche Skalierung überarbeiten und Grenzfall ungültiger GameFrame ergänzen
- **Quelle:** T23-Prüfung, Fund 2 und 3
- **Schwere:** sollte behoben werden
- **Ziel:** Zwei kleine Punkte in `tests/test_board_fit.gd`: (a) `test_skalierung_verzerrt_nicht()` (Zeilen 125-133) vergleicht `BRETT_GROESSE.x / BRETT_GROESSE.y` mit `(BRETT_GROESSE.x * skalierung) / (BRETT_GROESSE.y * skalierung)` – das ist für jede Skalierung ungleich 0 mathematisch wahr (tautologisch), der Test kann nie fehlschlagen und beweist damit nichts gegen eine verzerrte Darstellung. Eine aussagekräftige Prüfung müsste die skalierte Brettgröße UNABHÄNGIG vom gelieferten `scale` herleiten, z. B. das Seitenverhältnis aus `(spielfeld.x - 2*offset.x) / (spielfeld.y - 2*offset.y)` gegen das Originalverhältnis der Brettgröße prüfen, oder explizit absichern, dass `scale` ein einzelner float-Wert ist. (b) Der Guard in `BoardFit.compute()` (`scripts/view/board_fit.gd`, Zeile 49) deckt auch ein ungültiges `frame_size` ab (dokumentiert in den Zeilen 43-45), getestet ist aber nur das leere Brett (`test_leeres_brett_ist_sicher`, Zeilen 138-142); ein Grenzfall-Test für leeres oder negatives `frame_size` fehlt.
- **Abhängigkeiten:** T23
- **Dateien:** `tests/test_board_fit.gd`
- **Schnittstelle:** keine Änderung am Interface (nur Test).
- **Schritte:** 1. Die tautologische Verhältnisrechnung in `test_skalierung_verzerrt_nicht()` durch eine echte, am Ergebnis orientierte Prüfung ersetzen (z. B. über `offset` und Spielbereichsgröße, s. Ziel) und den Kommentar dazu passend präzisieren. 2. Einen Grenzfall-Test für ungültiges `frame_size` (`Vector2.ZERO` und/oder negative Komponente) ergänzen, der `{"scale": 0.0, "offset": (0, 0)}` erwartet – analog zu `test_leeres_brett_ist_sicher()`. 3. Kompletten Testlauf und Secret-Scan ausführen.
- **Akzeptanzkriterien:** Die überarbeitete Prüfung bezieht sich tatsächlich auf Ergebniswerte (nicht auf eine algebraische Identität) und würde eine verzerrte Implementierung erkennen; der Grenzfall ungültiger GameFrame ist getestet; alle Tests bestehen. AK-STD.
- **Teststrategie:** Kompletter Testlauf (`& $env:GODOT_BIN --headless --path . -s res://tests/run_tests.gd`) und Secret-Scan BESTANDEN.
- **Status:** `[x]` – erledigt. Notiz: (a) `test_skalierung_verzerrt_nicht()` in `tests/test_board_fit.gd` ist nicht mehr tautologisch: die skalierte Brettgröße wird jetzt UNABHÄNGIG vom gelieferten "scale" hergeleitet (Spielbereich minus 2 mal Versatz, also `frame - 2*offset`) und deren Seitenverhältnis gegen das Originalverhältnis der Brettgröße geprüft; eine verzerrte Implementierung (getrennte x/y-Skalen) ergäbe ein abweichendes Verhältnis und der Test würde fehlschlagen. Zusätzlich wird `scale > 0` abgesichert und der Kommentar präzisiert. (b) Neuer Grenzfall-Test `test_ungueltiger_spielfeldbereich_ist_sicher()`: `frame_size` = `Vector2.ZERO` und `Vector2(-1920, 1080)` (negative Komponente) liefern beide `{"scale": 0.0, "offset": (0, 0)}` – analog zu `test_leeres_brett_ist_sicher()`. Der Kopfkommentar der Testdatei (Regel 5) wurde angepasst. Nur die Testdatei geändert, kein Produktionscode; kompletter Testlauf (18 Testdateien, alle PASS) und Secret-Scan BESTANDEN. Handbuch nicht betroffen.

### K16 – Abschnitt "Typische Änderungen" für T23 im Handbuch ergänzen
- **Quelle:** T23-Prüfung, Fund 4
- **Schwere:** Schönheitsfehler
- **Ziel:** Der T23-Abschnitt in `docs/handbuch/03_phase_3_darstellung.md` (ab Zeile 155) enthält „Was wurde gebaut" (157), „So funktioniert es" (167), „Manuell testen" (191), „Wo ändere ich was?" (200) und „Begriffe" (209), aber der nach Konventionsregel in `docs/spec/03_konventionen.md` (Zeile 33) vorgeschriebene Abschnitt „Typische Änderungen" fehlt (im T21-Abschnitt ist er vorhanden, ab Zeile 72). Die vorhandene Tabelle „Wo ändere ich was?" (Zeilen 200-207) deckt die Inhalte teilweise ab. (Hinweis: Der T22-Abschnitt ab Zeile 94 hat dieselbe Lücke; ihn zu ergänzen ist nicht Teil dieser Aufgabe.)
- **Abhängigkeiten:** T23
- **Dateien:** `docs/handbuch/03_phase_3_darstellung.md`
- **Schnittstelle:** keine.
- **Schritte:** 1. Nach „Wo ändere ich was?" (vor „Begriffe") einen Abschnitt „### Typische Änderungen" mit 2-4 konkreten Beispieländerungen ergänzen, z. B. „Brett soll mehr/weniger Platz füllen: `GameConfig.BOARD_FILL_RATIO` ändern, danach Test laufen lassen" und „Einpass-Regel ändern: zuerst Test in `tests/test_board_fit.gd`, dann `scripts/view/board_fit.gd`". 2. mit den übrigen Abschnitten und der Tabelle verträglich halten.
- **Akzeptanzkriterien:** Der Abschnitt existiert, ist inhaltlich korrekt und widerspricht keinen anderen Abschnitten. AK-STD.
- **Teststrategie:** Kein Code geändert; kompletter Testlauf und Secret-Scan BESTANDEN.
- **Status:** `[x]` – erledigt. Notiz: Im T23-Abschnitt von `docs/handbuch/03_phase_3_darstellung.md` zwischen „Wo ändere ich was?" und „Begriffe" den Abschnitt „### Typische Änderungen" mit drei konkreten Beispieländerungen ergänzt (Format wie im T21-Abschnitt): (1) Brett soll mehr/weniger Platz füllen -> `GameConfig.BOARD_FILL_RATIO`, danach Test-Runner; (2) Einpass-Regel ändern -> ZUERST `tests/test_board_fit.gd`, dann `scripts/view/board_fit.gd` (`_einheitliche_skalierung()`, `_zentrierter_versatz()`); (3) Reagieren auf Fensteränderung -> `resized`-Signal bzw. `_on_selbst_resized()` in `scripts/view/board_area.gd`. Alle genannten Funktionsnamen und Konstanten wurden im Code geprüft und stimmen überein; der Abschnitt widerspricht der vorhandenen Tabelle und den übrigen Abschnitten nicht. Der T22-Abschnitt bleibt (laut Aufgabe) unberührt. Kein Code geändert; kompletter Testlauf (18 Testdateien, alle PASS) und Secret-Scan BESTANDEN.

### K17 – Glossar-Einträge für T23 ergänzen
- **Quelle:** T23-Prüfung, Fund 5
- **Schwere:** sollte behoben werden
- **Ziel:** `docs/glossar.md` (endet bei Zeile 242, letzter Eintrag „Tween" ab Zeile 239) enthält keine Einträge für die neuen Begriffe aus T23: `BoardFit`, `BoardArea` und die Einpass-Regel (einheitliche Skalierung / zentrierter Versatz). „GameFrame" (Zeile 134) und „FrameCalculator" (Zeile 138) aus T22 sind bereits vorhanden. Präzedenz: K03 (Glossar-Einträge für T20).
- **Abhängigkeiten:** T23
- **Dateien:** `docs/glossar.md`
- **Schnittstelle:** keine.
- **Schritte:** 1. Am Ende des Abschnitts „Godot- und Programmier-Begriffe" (nach „Tween", Zeile 242) im Format der bestehenden Einträge („**Begriff:** Text … Seit T23 …") 2-3 Einträge ergänzen: z. B. **BoardFit** (statische Rechnung, die das Brett ohne Verzerrung in den GameFrame skaliert und zentriert), **BoardArea** (Control im GameFrame, das das BoardFit-Ergebnis bei jeder Größenänderung anwendet) und ggf. **einheitliche Skalierung**. 2. Die Begriffe konsistent zu den Erläuterungen im Handbuch (`docs/handbuch/03_phase_3_darstellung.md`, Zeilen 209-216) und zur Implementierung formulieren.
- **Akzeptanzkriterien:** Die Einträge existieren, sind korrekt und konsistent zu Implementierung und Handbuch. AK-STD.
- **Teststrategie:** Kein Code geändert; kompletter Testlauf und Secret-Scan BESTANDEN.
- **Status:** `[x]` – erledigt. Notiz: Am Ende von `docs/glossar.md` (nach „Tween") drei Einträge im Format der bestehenden Einträge ergänzt: **BoardFit** (statische Rechenklasse `scripts/view/board_fit.gd`, `compute()` mit Ergebnis-Dictionary `{"scale", "offset"}`, nur GameFrame-Größe zählt, getestet in `tests/test_board_fit.gd`), **BoardArea** (`Control` `scripts/view/board_area.gd`, füllt den GameFrame per `PRESET_FULL_RECT`, enthält die BoardView, wendet das BoardFit-Ergebnis bei jeder Größenänderung an) und **einheitliche Skalierung / zentrierter Versatz** (die beiden Teile der Einpass-Regel: eine Skala für x und y, kleinere Achse gewinnt, höchstens `GameConfig.BOARD_FILL_RATIO`; Versatz halbiert den Rest). Formulierungen konsistent zu Handbuch (`docs/handbuch/03_phase_3_darstellung.md`, T23-Abschnitt) und Implementierung (`scripts/view/board_fit.gd`, `scripts/view/board_area.gd`). Kein Code geändert; kompletter Testlauf und Secret-Scan BESTANDEN.

### K18 – Änderungsleitfaden um T23-Einträge ergänzen
- **Quelle:** T23-Prüfung, Fund 6
- **Schwere:** sollte behoben werden
- **Ziel:** `docs/aenderungsleitfaden.md` (endet bei Zeile 189) enthält keinen T23-Eintrag. Präzedenz: K04 (Änderungsleitfaden-Einträge für T20). Typische Änderungen auf diesem Stand: „Brett soll mehr/weniger Platz im Spielbereich füllen" (`GameConfig.BOARD_FILL_RATIO` in `scripts/config/game_config.gd`) und „Einpass-Regel (Skalierung/Versatz) ändern" (`scripts/view/board_fit.gd`, zuerst Test ändern).
- **Abhängigkeiten:** T23
- **Dateien:** `docs/aenderungsleitfaden.md`
- **Schnittstelle:** keine.
- **Schritte:** 1. 1-2 Einträge im bestehenden Format des Dokuments ergänzen („Was möchtest du ändern?" -> Datei/Stelle -> Schritte -> welcher Test läuft). 2. Für Regeländerungen ausdrücklich zuerst `tests/test_board_fit.gd` nennen.
- **Akzeptanzkriterien:** Die Einträge existieren und passen Format und Stil des Dokuments. AK-STD.
- **Teststrategie:** Kein Code geändert; kompletter Testlauf und Secret-Scan BESTANDEN.
- **Status:** `[x]` – erledigt. Notiz: Zwei Einträge im Abschnitt "Startfenster und Darstellung" von `docs/aenderungsleitfaden.md` ergänzt (nach dem T21-Eintrag `DAUER_HINWEIS_PULS`): (1) Einpass-Regel ändern -> `scripts/view/board_fit.gd` (`compute()`, `_einheitliche_skalierung()`, `_zentrierter_versatz()`), mit ausdrücklichem Hinweis "ZUERST Tests in `tests/test_board_fit.gd` anpassen" und Querverweis auf `GameConfig.BOARD_FILL_RATIO`; (2) Anwendung des Einpass-Ergebnis ändern -> `scripts/view/board_area.gd` (`_on_selbst_resized()`, `_brett_einpassen()`). Alle genannten Funktionsnamen und Konstanten wurden im Code geprüft (`board_fit.gd`, `board_area.gd`, `game_config.gd`) und stimmen überein; der bereits vorhandene `BOARD_FILL_RATIO`-Eintrag im game_config-Abschnitt deckt den Füll-Anteil ab und wurde nicht doppelt angelegt. Format und Stil wie bei den bestehenden Zeilen; kein Code geändert; kompletter Testlauf (18 Testdateien, alle PASS) und Secret-Scan BESTANDEN.

### K19 – BoardArea in der Schichten-Liste von 05_architektur.md ergänzen
- **Quelle:** T23-Prüfung, Fund 7
- **Schwere:** sollte behoben werden
- **Ziel:** In der Schichten-Liste der Darstellung (`docs/spec/05_architektur.md`, Zeile 16) sind `TileView`, `BoardView` und `FrameCalculator` aufgeführt, aber nicht `scripts/view/board_area.gd` (seit T23, in `docs/spec/phase_3_brett.md`, Zeile 30 spezifiziert). `BoardFit` ist in Zeile 26 bereits gelistet. Präzedenz: K11 (BoardGeometry nachgetragen).
- **Abhängigkeiten:** T23
- **Dateien:** `docs/spec/05_architektur.md`
- **Schnittstelle:** keine Änderung am Interface (nur Doku).
- **Schritte:** 1. In der Liste in Zeile 16 (oder als eigener Punkt) einen Eintrag für `scripts/view/board_area.gd` mit kurzer Beschreibung ergänzen: füllt den GameFrame (`PRESET_FULL_RECT`), enthält die `BoardView` und wendet das `BoardFit`-Ergebnis bei jeder Größenänderung an. 2. Wortlaut an die übrigen Einträge anpassen.
- **Akzeptanzkriterien:** `BoardArea` ist in der Schichten-Liste aufgeführt; die Beschreibung stimmt mit der Implementierung (`scripts/view/board_area.gd`) überein. AK-STD.
- **Teststrategie:** Kein Code geändert; kompletter Testlauf und Secret-Scan BESTANDEN.
- **Status:** `[x]` – erledigt. Notiz: `BoardArea` in der Schichten-Liste (Darstellung, scripts/view) in `docs/spec/05_architektur.md` ergaenzt – vor `BoardView`, weil sie die `BoardView` enthaelt (analog zur Reihenfolge bei `BoardGeometry` in K11). Die kurze Beschreibung steht als Hinweis-Zeile direkt unter dem Schichten-Block (die uebrigen Einträge in der Liste nennen nur Klassennamen): "fuellt den GameFrame, enthaelt die BoardView und wendet das BoardFit-Ergebnis bei jeder Groessenanderung an" – wortwoertlich geprueft gegen `scripts/view/board_area.gd` (`set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)`, `BoardView.new()` als Kind, `resized`-Signal -> `BoardFit.compute()`). Nur Doku geaendert (per `git diff` geprueft); kompletter Testlauf (18 Testdateien, alle PASS) und Secret-Scan BESTANDEN. Kein Handbuch betroffen (K17 hat BoardArea bereits im Glossar dokumentiert).

### K20 – BoardArea: Mausposition in Brettkoordinaten umrechnen und Signale senden
- **Quelle:** T24 geteilt (Restaufgabe aus der ursprünglichen T24; siehe die Notiz im T24-Block von `docs/spec/phase_3_brett.md`)
- **Schwere:** kritisch
- **Vorrang:** vor T25 (T24 ist die nächste reguläre Aufgabe; K20 baut auf T24 auf und muss vor T25 erledigt sein).
- **Ziel:** `BoardArea` rechnet die Mausposition (Klick und Hover) mit der Skalierung und dem Versatz aus dem `BoardFit`-Ergebnis in Brettkoordinaten um, findet den Stein mit `TilePicker.pick` und meldet ihn über die Signale `tile_clicked` bzw. `tile_hovered`.
- **Abhängigkeiten:** T24
- **Dateien:** `scripts/view/board_area.gd` (ändern)
- **Schnittstelle:** `BoardArea`-Signale: `tile_clicked(tile: Tile)`, `tile_hovered(tile: Tile)`. Umrechnung: `brett_point = (maus_position - versatz) / skalierung`, wobei `versatz` und `skalierung` das Ergebnis von `BoardFit.compute()` sind, das `BoardArea` auf die `BoardView` anwend (`_board_view.position` und `_board_view.scale`). Liefert `TilePicker.pick` `null`, wird kein Signal gesendet.
- **Zahlenbeispiel:** Einpass-Ergebnis: Skalierung 0.5, Versatz (160, 90) – die `BoardView` steht also bei Position (160, 90) und ist halb groß. Die Maus zeigt auf (310, 215) → Brettkoordinaten ((310 - 160) / 0.5, (215 - 90) / 0.5) = (300, 250). Laut dem Zahlenbeispiel in T24 (`docs/spec/phase_3_brett.md`) liegt (300, 250) in den Rechtecken der Steine A (Ebene 0) und B (Ebene 1), `pick` liefert B → `tile_clicked(B)` bzw. `tile_hovered(B)`. Ein Klick daneben, z. B. auf (50, 50) → Brettkoordinaten ((50 - 160) / 0.5, (50 - 90) / 0.5) = (-220, -80): außerhalb aller Rechtecke, `pick` liefert `null` → kein Signal.
- **Schritte:** 1. Die beiden Signale in `BoardArea` ergänzen. 2. Die Umrechnung in Brettkoordinaten als kleine, klar kommentierte Funktion bauen. 3. Klick (`_gui_input` / `gui_input`-Signal) und Hover verdrahten, jeweils `TilePicker.pick` aufrufen und nur bei Treffer das Signal senden. 4. Manuell testen.
- **Akzeptanzkriterien:** Ein Klick auf einen Stein meldet genau diesen Stein (bei überlappenden Steinen den obersten); Hover verhält sich genauso; Klicks neben dem Brett senden kein Signal; bei 1920x1080 und 3440x1440 stimmt die Umrechnung identisch (der GameFrame ist in beiden Fenstern gleich groß, das Einpass-Ergebnis ist identisch, das breitere Fenster zeigt nur mehr Hintergrund). AK-STD.
- **Teststrategie:** UI-Regel: manuell mit 1920x1080 und 3440x1440. Falls die Umrechnung als reine Funktion extrahiert wird (analog `BoardFit`), zusätzlich automatischer Test dafür; der Klick-Teil bleibt manuell.
- **Status:** `[x]` – erledigt. Notiz: Die Umrechnung wurde als reine statische Funktion `BoardArea.zu_brettkoordinaten(maus_position, versatz, skalierung)` extrahiert (analog `BoardFit`) und mit 4 neuen Tests in `tests/test_board_area.gd` automatisch geprüft (beide Zahlenbeispiele aus dem Spec, Klick daneben, Schutz vor Division durch 0 bei Skalierung 0.0 → `Vector2.ZERO`). TDD: erst Test geschrieben (rot: Funktion nicht gefunden), dann Implementiert; alle 20 Testdateien grün, Secret-Scan bestanden. Implementiert in `scripts/view/board_area.gd`: Signale `tile_clicked(tile)`/`tile_hovered(tile)`, `_gui_input()` für Linksklick (`InputEventMouseButton`) und Hover (`InputEventMouseMotion`), Helfer `_klick_verarbeiten()`/`_hover_verarbeiten()`/`_stein_unter_punkt()`; `set_board()` merkt das Brett zusaetzlich in `_board` fuer `TilePicker.pick`. `tile_hovered` feuert nur beim Steinwechsel (Merk-Variable `_hover_stein`), Klicks/Hovers ins Leere senden kein Signal. Der Klick-Teil bleibt manuell zu pruefen, sobald T25 die Spiel-Szene verdrahtet (die 1920x1080/3440x1440-Umrechnung ist identisch, weil `BoardArea` immer ihre eigene GameFrame-Groesse misst). Doku: neuer Abschnitt K20 in `docs/handbuch/03_phase_3_darstellung.md`, Glossar-Eintrag BoardArea erweitert, Änderungsleitfaden um eine Zeile ergaenzt.
### K21 – Änderungsleitfaden um T25-Einträge ergänzen
- **Quelle:** T25-Prüfung, Fund 1
- **Schwere:** sollte behoben werden
- **Ziel:** `docs/aenderungsleitfaden.md` enthält keinen Eintrag zu den T25-Themen (Verdrahtung der Spiel-Szene). Der Abschnitt „Szenen und Navigation" (Zeilen 39-47) deckt Szenenwechsel ab, aber nichts über den Spielablauf in `scripts/ui/game_controller.gd` (Buttons → `SceneRouter`/`GameSession`, `GameEvents` → UI-Aktualisierung). Präzedenz: K04 und K18 haben je Aufgaben-Einträge nachgetragen.
- **Abhängigkeiten:** T25
- **Dateien:** `docs/aenderungsleitfaden.md`
- **Schnittstelle:** keine (nur Doku).
- **Schritte:** 1. Im Abschnitt „Szenen und Navigation" ein bis zwei Einträge im bestehenden Format ergänzen: z. B. „Den Spielablauf ändern (was passiert bei einem Button-Klick)" → `scripts/ui/game_controller.gd` (`_on_start_button_pressed()`, `_on_neue_partie()`, `_on_zuruck_button_pressed()`) und „Eine Ereignis-zu-UI-Verbindung ergänzen oder ändern" → `scripts/ui/game_controller.gd` (`_verdrahte_events()`), mit Querverweis auf `autoload/game_events.gd`. 2. Prüfen, dass alle genannten Funktionsnamen im Code existieren.
- **Akzeptanzkriterien:** Die Einträge existieren, die genannten Namen stimmen exakt mit dem Code überein, das Format passt zu den bestehenden Zeilen. AK-STD.
- **Teststrategie:** Kein Code geändert; der komplette Testlauf muss weiter BESTANDEN melden (inkl. Secret-Scan).
- **Status:** `[x]` – erledigt. Notiz: Zwei Einträge im Abschnitt „Szenen und Navigation" von `docs/aenderungsleitfaden.md` ergänzt (nach dem T25-Start-Szenen-Eintrag): (1) Spielablauf ändern -> `scripts/game/game_controller.gd` (`_starte_neues_spiel()`, Konstante `LAYOUT_PFAD`), mit Querverweis auf die Klick-Regeln in `game_session.gd`; (2) Ereignis-zu-UI-Verbindung ergänzen/ändern -> `scripts/game/game_controller.gd` (`_ready()` und die `_on_...`-Handler, z. B. `_on_stein_gewaehlt()`, `_on_paar_entfernt()`), mit Querverweis auf `autoload/game_events.gd`. Abweichung zur Aufgabenstellung: Die Aufgabe nennt den Pfad `scripts/ui/game_controller.gd` und die Funktionen `_on_start_button_pressed()`, `_on_neue_partie()`, `_on_zuruck_button_pressed()` und `_verdrahte_events()` – diese existieren im Code nicht. Tatsächlich liegt der Controller unter `scripts/game/game_controller.gd` (so auch in `02_ordnerstruktur.md` und der T25-Notiz), die Verdrahtung passiert in `_ready()`, der Start in `_starte_neues_spiel()`; es gibt keine Buttons im Controller (HUD kommt mit T26). Da die Akzeptanzkriterien verlangen, dass die Namen exakt mit dem Code übereinstimmen, wurden die echten Pfade und Funktionsnamen eingetragen (per Datei gelesen und geprüft). Kein Code geändert; kompletter Testlauf und Secret-Scan BESTANDEN.

### K22 – Glossar-Eintrag für GameController ergänzen
- **Quelle:** T25-Prüfung, Fund 2
- **Schwere:** sollte behoben werden
- **Ziel:** `docs/glossar.md` enthält keinen Eintrag für den neuen Begriff aus T25: `GameController` / Verdrahtung der Spiel-Szene (`scripts/ui/game_controller.gd`). Vorhandene Einträge decken die Bausteine ab (BoardArea, GameSession, SceneRouter), aber nicht die Verbindung. Präzedenz: K03 und K17 haben je Glossar-Einträge nachgetragen.
- **Abhängigkeiten:** T25
- **Dateien:** `docs/glossar.md`
- **Schnittstelle:** keine.
- **Schritte:** 1. Am Ende der Godot-/Programmier-Begriffe (nach „Einheitliche Skalierung / zentrierter Versatz") im Format der bestehenden Einträge („**Begriff:** Text … Seit T25 …") einen Eintrag ergänzen: **GameController (Verdrahtung):** das Skript (`scripts/ui/game_controller.gd`), das in `_ready()` die Buttons der Spiel-Szene mit `SceneRouter` und `GameSession` verbindet und die `GameEvents`-Signale auf UI-Aktualisierungen abonniert; keine eigene Spiellogik. 2. Formulierung konsistent zu Handbuch (`docs/handbuch/03_phase_3_darstellung.md`, T25-Abschnitt) und Code halten.
- **Akzeptanzkriterien:** Der Eintrag existiert, ist korrekt und konsistent zu Implementierung und Handbuch. AK-STD.
- **Teststrategie:** Kein Code geändert; der komplette Testlauf muss weiter BESTANDEN melden (inkl. Secret-Scan).
- **Status:** `[x]` – erledigt. Notiz: Glossar-Eintrag **GameController (Verdrahtung)** am Ende von `docs/glossar.md` (nach „Einheitliche Skalierung / zentrierter Versatz") im Format der bestehenden Einträge ergänzt. Abweichung zur Aufgabenstellung (analog K21): Die Aufgabe nennt `scripts/ui/game_controller.gd`, die „Buttons der Spiel-Szene", `SceneRouter` und `GameEvents`-Signale als abonnierte Quelle – das entspricht nicht dem Code. Tatsächlich liegt der Controller unter `scripts/game/game_controller.gd` (so auch Handbuch-T25-Abschnitt), es gibt keine Buttons im Controller (HUD kommt mit T26), kein `SceneRouter` wird benutzt, und der Controller LAUSCHT auf die Signale der `GameSession` (nicht auf `GameEvents`; `GameEvents` wird nur gesendet: `game_started`, `game_finished`). Der Eintrag beschreibt den tatsächlichen Aufbau: Klicks der `BoardArea` gehen direkt an `session.on_tile_clicked`, die Session-Signale werden in `_on_...`-Handler übersetzt (Darstellung aktualisieren), keine eigene Spiellogik. Formulierung konsistent zu Handbuch (`docs/handbuch/03_phase_3_darstellung.md`, T25-Abschnitt) und Code (`scripts/game/game_controller.gd`). Kein Code geändert; kompletter Testlauf und Secret-Scan BESTANDEN.

### K23 – Kopfkommentar in game_controller.gd berichtigen
- **Quelle:** T25-Prüfung, Fund 3
- **Schwere:** sollte behoben werden
- **Ziel:** Der Kopfkommentar von `scripts/ui/game_controller.gd` (Zeilen 4-5) beschreibt: „Was passiert bei einem Klick auf den 'Start'-Button: eine neue Partie beginnt …". Tatsächlich führt der „Start"-Button aber in die Einstellungen (`_on_start_button_pressed()` → `SceneRouter.go_to_settings()`, Zeile 44); eine neue Partie startet über „Neue Partie" (`_on_neue_partie()`, Zeilen 36-41). Der Kommentar ist damit irreführend. Außerdem nennt der Abschnitt „Wo ändere ich was?" (Zeilen 6-9) den Partiestart- und Zurück-Fluss nicht.
- **Abhängigkeiten:** T25
- **Dateien:** `scripts/ui/game_controller.gd`
- **Schnittstelle:** keine Änderung am Interface (nur Kommentare).
- **Schritte:** 1. Den Kopfkommentar so korrigieren, dass er dem tatsächlichen Ablauf entspricht („Start" → Einstellungen, „Neue Partie" → neue Partie, „Zurück" → Hauptmenü). 2. Den Abschnitt „Wo ändere ich was?" um den Partiestart- und Zurück-Fluss ergänzen (z. B. „Den Spielablauf ändern (was passiert bei einem Button-Klick)" → `_on_start_button_pressed()`, `_on_neue_partie()`, `_on_zuruck_button_pressed()`). 3. Kompletten Testlauf und Secret-Scan ausführen (Kommentaränderung an einer Code-Datei).
- **Akzeptanzkriterien:** Der Kommentar beschreibt den tatsächlichen Ablauf korrekt; „Wo ändere ich was?" nennt den Partiestart- und Zurück-Fluss; keine Funktionsänderung. Alle Tests bestehen. AK-STD.
- **Teststrategie:** Kompletter Testlauf (`& $env:GODOT_BIN --headless --path . -s res://tests/run_tests.gd`) und Secret-Scan BESTANDEN.
- **Status:** `[x]` – erledigt als "Befund nicht zutreffend" (keine Code-Änderung, Entscheidung des Nutzers). Notiz: Die Prüfung wurde gegen den aktuellen Code geführt und der beschriebene Fehler existiert so nicht. (1) Der Ziel-Pfad `scripts/ui/game_controller.gd` existiert nicht; der echte Controller liegt unter `scripts/game/game_controller.gd` (ebenso in den Notizen zu K21/K22 bereits festgestellt). (2) Der zitierte Kommentartext "Was passiert bei einem Klick auf den 'Start'-Button: eine neue Partie beginnt ..." steht nirgends im Projekt (Volltextsuche geprüft). (3) Die genannten Funktionen `_on_start_button_pressed()`, `_on_neue_partie()` und `_on_zuruck_button_pressed()` existieren im Code nicht. (4) Der Kopfkommentar des echten `scripts/game/game_controller.gd` beschreibt den T25-Ablauf korrekt: es gibt keine Buttons im Controller (HUD kommt mit T26), die Partie startet automatisch in `_ready()` über `_starte_neues_spiel()`; die Navigation liegt in `scripts/ui/main_menu.gd` ("Spiel starten" -> Spiel, "Einstellungen" -> Einstellungen) und den Platzhalter-Skripten mit Zurück-Button. Das Akzeptanzkriterium "Der Kommentar beschreibt den tatsächlichen Ablauf korrekt" ist damit bereits durch den vorhandenen Code erfüllt. Kompletter Testlauf (20 Testdateien, alle PASS) und Secret-Scan BESTANDEN.

### K24 – T25-Spielablauf manuell mit 1920x1080 und 3440x1440 prüfen
- **Quelle:** T25-Prüfung, Fund 4
- **Schwere:** sollte behoben werden
- **Ziel:** Die T25-Akzeptanzkriterien (Klick auf zwei freie passende Steine entfernt sie; Hinweis/Undo/Mischen funktionieren in der Spiel-Szene; Sieg und Festfahren mit Undos/Mischen/Aufgeben) sind nur manuell prüfbar – die automatischen Tests decken nur die Einpass-Rechnung ab. Die Notiz zu K20 hält ausdrücklich fest: „Der Klick-Teil bleibt manuell zu prüfen, sobald T25 die Spiel-Szene verdrahtet." Es gibt keine Aufzeichnung, dass diese Prüfung stattgefunden hat.
- **Abhängigkeiten:** T25
- **Dateien:** keine (nur Prüfung); werden dabei Fehler gefunden, ist dafür eine neue Korrekturaufgabe anzulegen.
- **Schnittstelle:** keine.
- **Schritte:** 1. Das Spiel per GUI starten (`& $env:GODOT_BIN --path .`) und mit 1920x1080 sowie 3440x1440 prüfen: Hauptmenü → „Einstellungen" → „Zurück"; „Neue Partie" startet eine Partie; ein Klick auf zwei freie, zusammenpassende Steine entfernt sie (Zähler +1); Hinweis, Undo und Mischen funktionieren in der Spiel-Szene; bei Sieg und Festfahren greifen Undos/Mischen/Aufgeben. 2. Das Ergebnis als Notiz im Status von K24 festhalten (bestanden oder gefundene Fehler).
- **Akzeptanzkriterien:** Alle Punkte sind mit beiden Auflösungen geprüft und bestanden, ODER die gefundenen Fehler sind als neue Korrekturaufgaben erfasst. Der komplette Testlauf meldet weiter BESTANDEN (inkl. Secret-Scan). AK-STD.
- **Teststrategie:** Manuelle Prüfung per GUI-Start in beiden Auflösungen; danach kompletter Testlauf und Secret-Scan.
- **Status:** `[x]` – erledigt. Notiz: Die manuelle Prüfung wurde vom Entwickler per GUI-Start durchgeführt (der Agent kann keine Maus-Klicks in einem echtem Fenster ausführen) und am 26.12.2026 bestätigt: Alle Punkte bestanden in beiden Auflösungen (1920x1080 und 3440x1440): Navigation Hauptmenue → Einstellungen → Zurueck; "Neue Partie" startet eine Partie; ein Klick auf zwei freie, zusammenpassende Steine entfernt sie (Zaehler +1); Hinweis, Undo und Mischen funktionieren in der Spiel-Szene; bei Sieg und Festfahren greifen Undos/Mischen/Aufgeben. Keine Fehler gefunden, daher keine neuen Korrekturaufgaben noetig. Der komplette Testlauf und Secret-Scan wurden danach erneut ausgefuehrt und melden BESTANDEN.

### K25 – HUD links anordnen und Mausklicks auf das Brett wieder frei geben
- **Quelle:** Spieltest T26 durch den Entwickler
- **Schwere:** kritisch
- **Ziel:** Nach T26 liegt das HUD als Vollflächen-Overlay über dem GameFrame, und die HUD-Container `Rand`, `Spalte`, `InfoLeiste` und `KnopfLeiste` (`scenes/hud.tscn`) haben den Default `mouse_filter = STOP`; da die HUD in der Szenenreihenfolge von `scenes/game.tscn` nach der `BoardArea` kommt, fängt sie alle Mausklicks ab – auf dem gesamten Spielfeld lässt sich kein Stein mehr anklicken. Zudem liegt das HUD unten: `MittelAbstand` (`size_flags_vertical = 3`) schiebt die Knöpfe an den unteren Rand. Gewünscht: Das HUD steht als schmale Spalte am linken Rand des GameFrames (nicht des Fensters), die Buttons untereinander, Zeit und Reststeine oben in der Spalte; das Brett liegt rechts daneben und wird nicht überdeckt; alle Steine sind wieder anklickbar.
- **Abhängigkeiten:** T26
- **Dateien:** `scenes/game.tscn`, `scenes/hud.tscn`, `scripts/ui/hud.gd`, `scripts/view/board_area.gd`, `scripts/game/game_controller.gd`, `scripts/config/game_config.gd`
- **Schnittstelle:** Keine neuen Signale. Neu: `GameConfig.HUD_SPALTE_BREITE` (Mindestbreite der HUD-Spalte in Pixeln). `BoardFit.compute()` bekommt als `frame_size` die Größe der `BoardArea` (der Platz rechts neben dem HUD innerhalb des GameFrames), nie die Fenster- oder GameFrame-Gesamtgröße.
- **Schritte:** 1. Diagnose mit Belegen. 2. In `scenes/game.tscn` einen `HBoxContainer` (`Inhalt`) im GameFrame anlegen: HUD-Spalte links (Mindestbreite aus `GameConfig`), `BoardArea` rechts mit `size_flags` Expand+Fill – dadurch überlappt das HUD das Brett gar nicht. 3. Reine Anzeigeelemente ohne Interaktion (`Rand`, `Spalte`, `InfoLeiste`, `KnopfLeiste`, Labels, Abstände) auf `mouse_filter = Ignore`; nur Buttons bleiben `Stop`. Info- und Knopfleiste untereinander (VBox). 4. `BoardArea` nicht mehr per `PRESET_FULL_RECT` sizing (der Container verwaltet die Größe); Änderung bei T23 in `phase_3_brett.md` und im Handbuch dokumentieren. 5. Keine festen Pixelwerte, Konstanten in `GameConfig`. 6. Prüfläufe: Spiel-Szene headless ohne ERROR/WARNING, Test-Runner und Secret-Scan.
- **Akzeptanzkriterien:** HUD als schmale linke Spalte im GameFrame (Buttons untereinander, Zeit und Reststeine oben), Brett rechts daneben ohne Überlappung; alle Steine anklickbar (Auswählen und Entfernen funktioniert); alle sechs Buttons bedienbar; Fenstergrößenänderung (F-Tasten, auch 21:9) lässt HUD und Brett korrekt nebeneinander; keine festen Pixelwerte außer `GameConfig.HUD_SPALTE_BREITE`; der headless-Lauf der Spiel-Szene meldet kein ERROR/WARNING; Test-Runner und Secret-Scan bestehen. AK-STD.
- **Teststrategie:** Manuell (Steine anklicken, Auswahl/Entfernen, Buttons, Fenstergrößen inkl. 21:9); headless-Lauf `res://scenes/game.tscn --quit-after 30`; kompletter Testlauf und Secret-Scan.
- **Status:** `[x]` – erledigt. Notiz: Diagnose bestätigt: Die Wurzel `Hud` hatte zwar `mouse_filter = IGNORE`, die Container `Rand`, `Spalte`, `InfoLeiste` und `KnopfLeiste` (`scenes/hud.tscn`) standen aber auf dem Default `STOP`, und das HUD kam in der Szenenreihenfolge von `scenes/game.tscn` nach der `BoardArea` und lag als Vollflächen-Overlay darüber – es fing alle Klicks ab. Fix: In `scenes/game.tscn` liegt jetzt `GameFrame/Inhalt` (`HBoxContainer`, Vollfläche, `IGNORE`) mit der HUD-Spalte links (Mindestbreite `GameConfig.HUD_SPALTE_BREITE = 260`, gesetzt in `hud.gd::_ready()`) und der `BoardArea` rechts (`size_flags` Expand+Fill); `PRESET_FULL_RECT` aus `board_area.gd` entfernt, `BoardFit.compute()` rechnet mit der eigenen Größe der `BoardArea`. Alle anzeigenden Knoten in `scenes/hud.tscn` auf `mouse_filter = 2` (IGNORE), nur die sechs Buttons bleiben `STOP`. Doku: Handbuch-Abschnitte T23/T26 in `docs/handbuch/03_phase_3_darstellung.md`, Glossar-Einträge BoardFit/BoardArea/HUD, Korrekturnotizen bei T23/T26 in `phase_3_brett.md`. Prüfläufe: headless-Lauf `res://scenes/game.tscn --quit-after 30` ohne ERROR/WARNING (exit 0), Test-Runner „PASS - alle Tests ok" (exit 0), Secret-Scan BESTANDEN (exit 0). Die manuellen Spieltest-Punkte (Steine anklicken, Auswahl/Entfernen, Buttons, Fenstergrößen) liegen beim Entwickler.
### K26 – Spielbereich per FRAME_FILL_RATIO verkleinern und mittig lassen
- **ID:** K26
- **Titel:** Spielbereich im großen Fenster/Vollbild verkleinern, Hintergrund rundherum
- **Quelle:** Wunsch des Entwicklers: Das Spiel soll auch in einem großen Fenster oder im Vollbild etwas kleiner und mittig erscheinen, mit dem Hintergrund rundherum.
- **Schwere:** sollte behoben werden
- **Ziel:** Der `GameFrame` (Spielbereich) nutzt heute immer das größte mögliche 16:9-Rechteck im Fenster ohne Verkleinerung (`frame_calculator.gd`: nur „größtes Rechteck, zentriert“, kein Faktor; `game_frame.gd` übergibt keinen Faktor). Gewünscht: Der Spielbereich soll nur einen einstellbaren Anteil (`GameConfig.FRAME_FILL_RATIO`, Startwert 0.85) dieses größten Rechtecks einnehmen und weiterhin zentriert sein, sodass der Hintergrund rundherum sichtbar bleibt. Das Seitenverhältnis des Spielbereichs bleibt immer 16:9; in 21:9 und 32:9 ist er genauso groß wie in 16:9 mit gleicher Höhe, nur der Hintergrund wird breiter.
- **Abhängigkeit:** T08
- **Dateien:** `scripts/config/game_config.gd`, `scripts/view/frame_calculator.gd`, `scripts/ui/game_frame.gd`, `tests/test_frame_calculator.gd`
- **Schnittstelle:** Neu: `GameConfig.FRAME_FILL_RATIO = 0.85` – Anteil des größten möglichen 16:9-Rechtecks, den der Spielbereich nutzt. 1.0 = volle Größe, kleiner = Hintergrund bleibt rundherum sichtbar. Gültiger Bereich 0.5 bis 1.0; ungültige Werte werden auf diesen Bereich begrenzt. Geändert: `FrameCalculator.compute_frame_rect(window_size, reference_size, fill_ratio := 1.0)` liefert das verkleinerte, weiterhin zentrierte 16:9-Rechteck (`fill_ratio` wird vorher auf 0.5–1.0 begrenzt). `GameFrame` übergibt `GameConfig.FRAME_FILL_RATIO`. Alles im Spielbereich schrumpft mit (HUD-Spalte links, Brett, Menüs, Dialoge). Am HUD-Aufbau und an `BoardFit` wird nichts geändert: `BoardFit` bekommt weiter die Größe von `BoardArea`, und `BoardArea` verwendet weiterhin nie die Fenstergröße. Einstellbare Werte nur in `GameConfig`, keine festen Pixelwerte, keine absoluten Pfade mit Benutzernamen.
- **Zahlenbeispiel:**
  - Fenster 1920x1080, Ratio 1.0: Größtes Rechteck 1920x1080, unverändert → Rect(0, 0, 1920, 1080).
  - Fenster 1920x1080, Ratio 0.85: 1920*0.85 = 1632, 1080*0.85 = 918; zentriert (1920-1632)/2 = 144, (1080-918)/2 = 81 → Rect(144, 81, 1632, 918).
  - Fenster 2520x1080 (21:9), Ratio 0.85: Größtes Rechteck ist höhen-begrenzt 1920x1080, mal 0.85 = 1632x918; zentriert x=(2520-1632)/2 = 444, y=81 → Rect(444, 81, 1632, 918). Größe identisch zum 16:9-Fall, nur der Hintergrund ist breiter.
  - Fenster 1920x1200 (16:10), Ratio 0.85: 1632x918; zentriert x=144, y=(1200-918)/2 = 141 → Rect(144, 141, 1632, 918).
  - Ratio 0.2 wird auf 0.5 begrenzt: Fenster 1920x1080 → 960x540, zentriert → Rect(480, 270, 960, 540). Ratio 1.5 wird auf 1.0 begrenzt: Fenster 1920x1080 → Rect(0, 0, 1920, 1080).
- **Schritte:** 1. Tests in `tests/test_frame_calculator.gd` anpassen/ergänzen (alle fünf Zahlenbeispiele). 2. `FRAME_FILL_RATIO` in `game_config.gd`. 3. `fill_ratio`-Parameter mit Begrenzung auf 0.5–1.0 in `compute_frame_rect()`. 4. Übergabe in `game_frame.gd`. 5. Doku aktualisieren: T08-Beschreibung in `phase_1_setup.md`, Abschnitt „Fenster und Spielbereich“ in `01_technik.md`, Handbuch („Wo stelle ich die Größe des Spielbereichs ein: `FRAME_FILL_RATIO`“) und `aenderungsleitfaden.md`.
- **Akzeptanzkriterien:** Test: Die fünf Zahlenbeispiele oben als Testfälle, alle grün. Der Spielbereich ist im großen Fenster/Vollbild kleiner und mittig; der Hintergrund ist rundherum sichtbar. In 21:9/32:9 ist der Spielbereich genauso groß wie in 16:9 mit gleicher Höhe. `BoardArea` verwendet weiterhin nie die Fenstergröße; `BoardFit` unverändert. Keine festen Pixelwerte, kein Benuterpfad. AK-STD.
- **Teststrategie:** Automatisch für `compute_frame_rect()` (alle fünf Fälle); manuell im Vollbild und großen Fenster sowie per F-Tasten (21:9).
- **Status:** `[x]` – erledigt. Notiz: `GameConfig.FRAME_FILL_RATIO = 0.85` angelegt (mit Kommentar, Begrenzung 0.5–1.0); `FrameCalculator.compute_frame_rect()` bekommt den Parameter `fill_ratio := 1.0` und begrenzt ihn auf 0.5–1.0, bevor das größte Rechteck verkleinert und neu zentriert wird; `GameFrame` übergibt `GameConfig.FRAME_FILL_RATIO`. HUD-Aufbau und `BoardFit` unverändert; `BoardArea` verwendet weiterhin nie die Fenstergröße (geprüft). Fünf neue Tests in `tests/test_frame_calculator.gd` (alle fünf Zahlenbeispiele inkl. 21:9-Gleichheit und Begrenzung), alle Tests grün, Secret-Scan bestanden, `game.tscn`, `main_menu.tscn` und `settings_menu.tscn` headless ohne ERROR/WARNING gestartet. Doku: T08-Schnittstelle in `phase_1_setup.md`, „Fenster und Spielbereich“ in `01_technik.md`, Handbuch-Abschnitt T08 („Wo stelle ich die Größe des Spielbereichs ein“) und `aenderungsleitfaden.md` aktualisiert.
### K29 – HUD als Leiste am oberen Rand des GameFrames anordnen
- **Quelle:** Wunsch des Entwicklers
- **Schwere:** sollte behoben werden
- **Ziel:** Das HUD soll nicht mehr als Spalte links stehen, sondern als eigene Leiste am oberen Rand des GameFrames: Im GameFrame ein VBoxContainer mit der HUD-Leiste oben und der BoardArea darunter (Expand und Fill in beide Richtungen). Die Leiste ist ein HBoxContainer: links Zeit und Anzahl der Steine, rechts die Knöpfe in einer Reihe, dazwischen ein Füllelement mit Expand; die Knöpfe werden nicht gedehnt. Größen nur über `custom_minimum_size` und Container-Sizing-Flags, nicht über Anker oder Position. Anzeige-Elemente ohne Interaktion bekommen `mouse_filter = Ignore`, nur Knöpfe bleiben `Stop`; alle Steine müssen anklickbar bleiben.
- **Abhängigkeit:** T26
- **Dateien:** `scenes/game.tscn`, `scenes/hud.tscn`, `scripts/ui/hud.gd`, `scripts/config/game_config.gd`
- **Schnittstelle:** Neu: `GameConfig.HUD_BAR_HEIGHT` (feste Höhe der HUD-Leiste in Pixeln). Entfernt: `GameConfig.HUD_SPALTE_BREITE`. `BoardFit` und `BoardArea` unverändert.
- **Schritte:** 1. In `scenes/game.tscn` den Container `Inhalt` vom HBox- in einen VBoxContainer umbauen (Leiste oben, BoardArea darunter). 2. `scenes/hud.tscn` zur Leiste umbauen: Wurzel als HBoxContainer, Zeit/Steine links, Füllelement mit Expand, Knöpfe rechts in einer Reihe (ohne Expand). 3. `mouse_filter = Ignore` für Anzeige-Elemente setzen. 4. `HUD_SPALTE_BREITE` durch `HUD_BAR_HEIGHT` ersetzen und in `hud.gd` die Knotenpfade anpassen. 5. Test-Runner, Secret-Scan und Headless-Start der Spiel-Szene.
- **Akzeptanzkriterien:** Alle Tests BESTANDEN, Secret-Scan bestanden, `game.tscn` startet headless ohne Fehler. HUD als Leiste oben im GameFrame, BoardArea darunter; alle Steine anklickbar. AK-STD.
- **Teststrategie:** Test-Runner, Secret-Scan und Headless-Start automatisch; Sichtprüfung der Anordnung per GUI durch den Entwickler.
- **Status:** `[x]` – erledigt. Notiz: `Inhalt` in scenes/game.tscn ist jetzt ein VBoxContainer (HUD-Leiste oben, BoardArea darunter mit Expand+Fill); hud.tscn wurde zur Leiste umgebaut (Wurzel HBoxContainer: Zeit/Steine links, Füllelement mit Expand, Knöpfe rechts in einer Reihe ohne Expand, `mouse_filter = Ignore` für Anzeige-Elemente, Knöpfe bleiben Stop). `GameConfig.HUD_BAR_HEIGHT = 96.0` angelegt, `HUD_SPALTE_BREITE` entfernt; in hud.gd nur die Knotenpfade und `_ready()` (Mindesthöhe) angepasst. BoardFit und BoardArea unverändert. Test-Runner: PASS - alle Tests ok; Secret-Scan bestanden; game.tscn headless gestartet ohne ERROR/WARNING. Sichtprüfung der Anordnung per GUI steht dem Entwickler offen.

### K30 – Mischen zeigt entfernte Steine nicht mehr
- **ID:** K30
- **Titel:** Mischen zeigt entfernte Steine nicht mehr (refresh_textures statt build)
- **Quelle:** Spieltest des Entwicklers
- **Schwere:** kritisch
- **Ziel:** Nach dem Mischen tauchen bereits entfernte Steine wieder auf. Diagnose: `GameController._on_brett_gemischt` ruft `BoardView.build(...)` auf, und `build` legt für alle Steine in `board.tiles` neue Views an, ohne `removed` zu beachten (auch entfernte Steine bekommen eine View und werden sichtbar). Der Shuffler ändert dagegen nur `kind`, nie Positionen (`Shuffler._uebernehmen`). Gewünscht: Beim Mischen bleiben die bestehenden Views stehen; es werden nur die Texturen der nicht entfernten Steine auf die neue Steinart aktualisiert.
- **Abhängigkeit:** T36 (T18, T22)
- **Dateien:** `scripts/view/board_view.gd`, `scripts/game/game_controller.gd`, `tests/test_shuffler.gd`, `docs/spec/phase_6_menues.md`
- **Schnittstelle:** Neu: `BoardView.refresh_textures()` – setzt die Textur jedes nicht entfernten Steins über `ThemeManager.get_texture(tile.kind)` (dieselbe Quelle wie `_view_fuer_stein_erzeugen`) und ruft am Ende `refresh_free_states()`; ohne Brett oder ThemeManager passiert nichts. `GameController._on_brett_gemischt` ruft statt `build(...)` jetzt `refresh_textures()` auf und leert `_fade_tweens` nicht mehr (laufende Fade-out-Tweens dürfen zu Ende laufen; `_nach_fade_beenden` und `_fade_abbrechen` funktionieren mit den bestehenden Views weiter).
- **Schritte:** 1. `refresh_textures()` in `board_view.gd`. 2. Handler `_on_brett_gemischt` in `game_controller.gd` umstellen, veraltete Kommentare korrigieren. 3. Test ergänzen: `Shuffler.shuffle` lässt die Positionen aller Steine unverändert. 4. Notiz bei T46 (`phase_6_menues.md`): `BoardView.build` muss für bereits entfernte Steine losgelöste Views anlegen (nicht im Baum), damit Undo nach dem Fortsetzen funktioniert. 5. Prüfläufe: Test-Runner, Secret-Scan, headless-Start der Spiel-Szene.
- **Akzeptanzkriterien:** Nach dem Mischen sind keine entfernten Steine mehr sichtbar; die restlichen Steine zeigen ihre neuen Texturen an denselben Positionen; Hinweis/Undo/Mischen und der Einblend-Tween funktionieren weiter; alle Tests BESTANDEN (inkl. neuem Positionstest), Secret-Scan bestanden, Spiel-Szene startet headless ohne ERROR/WARNING. AK-STD.
- **Teststrategie:** Automatisch: kompletter Test-Runner (enthält den neuen Positionstest für `Shuffler.shuffle`), Secret-Scan, headless-Lauf `res://scenes/game.tscn --quit-after 30`. Manuell: Mischen im Spiel und Sichtprüfung.
- **Status:** `[x]` – erledigt. Notiz: `BoardView.refresh_textures()` in `scripts/view/board_view.gd` ergänzt (Guard für `_brett`/ThemeManager, überspringt `removed`-Steine, Textur über `manager.get_texture(tile.kind)` wie in `_view_fuer_stein_erzeugen`, endet mit `refresh_free_states()`). `_on_brett_gemischt()` in `scripts/game/game_controller.gd` ruft jetzt `refresh_textures()` statt `build(_session.board)` auf; `_fade_tweens.clear()` entfernt, weil die Views stehen bleiben und laufende Fade-out-Tweens zu Ende laufen dürfen (`_nach_fade_beenden` hängt die View weiter aus, `_fade_abbrechen` kann sie bei Undo weiter killen – beide arbeiten über das unveränderte `_views`-Dictionary). Veraltete Kommentare am Handler korrigiert. Neuer Test `test_mischen_laesst_positionen_unveraendert` in `tests/test_shuffler.gd` (Positionen aller Steine vor/nach `shuffle` identisch). Notiz bei T46 in `docs/spec/phase_6_menues.md` ergänzt. Handbuch-Abschnitt T36 in `docs/handbuch/05_phase_5_hilfen.md` aktualisiert. Prüfläufe: Test-Runner, Secret-Scan und headless-Lauf der Spiel-Szene BESTANDEN.