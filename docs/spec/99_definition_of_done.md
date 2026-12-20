# 99 – Definition of Done

## Stufe 1 – Spielbare Version ohne Steam (Meilenstein M1, Tag `v0.1-spielbar`)
- [ ] Alle Aufgaben T01-T54 sind `[x]`.
- [ ] Alle automatischen Tests bestehen (`godot --headless --path . -s res://tests/run_tests.gd`, Exit-Code 0), unter Windows und Linux.
- [ ] Das Spiel läuft als Export auf Windows und Linux identisch, ohne Steam.
- [ ] Getestet in 16:9, 16:10, 21:9 und 32:9 (Tabelle in `docs/test_report.md`). In 21:9 und 32:9 ist nur der Hintergrund breiter, Spielfeld, HUD und Menüs sind unverändert.
- [ ] Standard-Theme und mindestens ein weiteres Theme werden beim Start automatisch gefunden. Fehlerhafte Themes fallen auf "Standard" zurück.
- [ ] Weitere Layouts lassen sich allein durch eine JSON-Datei ergänzen (T49).
- [ ] Jede Partie ist lösbar (Test über 200 Seeds), Mischen erhält die Lösbarkeit.
- [ ] Hilfefunktionen (Hinweis, alle Paare, Undo, Mischen, Pause) funktionieren.
- [ ] Spielstand speichern und fortsetzen funktioniert, Einstellungen bleiben erhalten.
- [ ] Kein Script über ca. 150 Codezeilen, keine Funktion über ca. 25 Zeilen, keine veraltete Syntax, jede Datei und Funktion kommentiert.
- [ ] Handbuch vollständig: jede Aufgabe hat einen Abschnitt, Glossar und Änderungsleitfaden sind aktuell. Ein Wiedereinsteiger kann damit typische Änderungen ohne KI durchführen.
- [ ] Keine chinesischen Zeichen außerhalb optionaler Theme-Grafiken.
- [ ] Repository enthält keine Geheimnisse, kein `steam_appid.txt`, keine Steam-Bibliotheken (Secret-Scan inkl. `--history` besteht).

## Stufe 2 – Steam (Meilenstein M2, Tag `v1.0.0`)
- [ ] Alle Aufgaben T55-T64 sind `[x]`.
- [ ] Spiel ohne Steam weiterhin voll spielbar, mit Steam werden Achievements freigeschaltet.
- [ ] Alle 11 Achievements sind in Steamworks eingetragen und getestet.
- [ ] Windows- und Linux-Build mit Steam getestet, Release-Ordner enthält kein `steam_appid.txt`.
- [ ] Echte App-/Depot-IDs und alle Zugangsdaten liegen nur lokal, nicht im Repository oder seinem Verlauf.
- [ ] Store-Seite vollständig (T63).
