# Korrekturaufgaben aus Prüfungen

Diese Datei sammelt Korrekturaufgaben (K), die aus Prüfungen abgeschlossener Aufgaben entstanden sind.

- **ID:** `K01`, `K02`, ... – projektweit fortlaufend, nie wiederverwenden.
- **Felder:** wie bei einer normalen Aufgabe (Ziel, Abhängigkeiten, Dateien, Schnittstelle, Schritte, Akzeptanzkriterien, Teststrategie, Status), zusätzlich **Quelle** (geprüfte Aufgabe und Fund-Nummer) und **Schwere** (kritisch / sollte behoben werden / Schönheitsfehler).
- **Ablauf:** wie bei normalen Aufgaben (siehe `SPEC.md`, Arbeitsanweisung): offene Korrekturaufgaben haben Vorrang, eine pro Durchlauf, Tests, Handbuch, Status hier UND in der SPEC.md-Tabelle, Commit `Kxx: ...`, Push.
- **AK-STD** gilt wie überall (`03_konventionen.md`).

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