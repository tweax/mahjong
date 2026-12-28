# SPEC – Mahjong Solitaire in Godot 4.8

Dies ist der **Index**. Details stehen in `docs/spec/`. Lies im Act-Modus nur, was die aktuelle Aufgabe braucht.

## Projektübersicht
- 2D-Mahjong-Solitaire (Steine paarweise abräumen) in der Godot Engine **4.8 stable**, GDScript mit statischer Typisierung. Zielplattformen **Windows und Linux** (x86_64).
- **Zwei Stufen:** Stufe 1 (T01-T54) ist eine vollständig spielbare, getestete Version **ohne Steam**. Erst danach folgt Stufe 2 (T55-T64): Steam-Anbindung mit Achievements und Veröffentlichung. Das Spiel bleibt auch mit Steam ohne Steam startbar.
- **Spielbereich:** Alle Inhalte liegen in einem 16:9-Bereich. Breitere Fenster (21:9, 32:9) erweitern **nur den Hintergrund**, das Spielfeld bleibt unverändert.
- **Themes:** Ordner `Themes/<Name>/` mit Steingrafiken, beim Start automatisch gescannt und eingebunden.
- Hauptfokus: **einfache Bedienung** (klare Optik, Maus/Tastatur/Gamepad, Hinweisfunktion für mögliche Paare).
- **Code für Menschen:** sehr einfach geschrieben, Schritt für Schritt kommentiert, mit Handbuch, Glossar und Änderungsleitfaden, damit alle Änderungen später ohne KI möglich sind. Logik getrennt von Darstellung, automatische Tests für die Logik.
- **Git:** Der Agent committet und pusht nach jeder Aufgabe selbstständig. Sensible Daten kommen nie ins Repository.

## Festgelegte Entscheidungen
1. Godot 4.8 stable, Doku vor jedem Code per Context7 prüfen (`.clinerules`). 2. Nur Layout "Turtle" zum Start, weitere Layouts nur per JSON-Datei. 3. Echte Sounddateien, zunächst Platzhalter (WAV, per Skript). 4. Eigener Test-Runner ohne Plugin. 5. Standard-Theme selbst erzeugt (256x352 px, nur Zahlen/Buchstaben/Symbole). 6. Keine chinesischen Zeichen im Projekt außer in Grafiken optionaler Themes. 7. Lesbarkeit vor Kürze. 8. Git autonom, Geheimnisse nie im Repository.

## Spezifikationsdateien
| Datei | Inhalt |
|---|---|
| `docs/spec/01_technik.md` | Entscheidungen, Entwicklungsstufen, Fenster/Spielbereich, Plattformen, Teststrategie, Annahmen |
| `docs/spec/02_ordnerstruktur.md` | Projektbaum und Auslieferungsordner (Windows/Linux) |
| `docs/spec/03_konventionen.md` | Lesbarkeits- und Kommentarregeln, Handbuch, Beispiel, AK-STD |
| `docs/spec/04_datenmodelle.md` | Steine, Regeln, Layout-Format, Turtle, Theme-Schema, Savegame, Achievements, Sounds, Eingaben |
| `docs/spec/05_architektur.md` | Autoloads, Schichten, Signal-Fluss, Schnittstellen von Session und Board |
| `docs/spec/06_git_und_sicherheit.md` | Git-Ablauf, Verbote, sensible Daten, `.gitignore`-Muster, Secret-Scan |
| `docs/spec/phase_1_setup.md` ... `phase_8_steam.md` | Aufgaben je Phase im festen Format |
| `docs/spec/korrekturen.md` | Korrekturaufgaben aus Prüfungen (K01, K02, ...): je Aufgabe die normalen Felder plus Quelle und Schwere |
| `docs/spec/99_definition_of_done.md` | Definition of Done je Stufe |
| `.clinerules` | Regeln für den Agenten (Godot 4.8, Context7) |

## Aufgabenübersicht (Status hier UND in der Phasendatei pflegen)

### Phase 1 – Projekt-Setup und Grundgerüst (Stufe 1)
| Status | ID | Titel | Datei |
|---|---|---|---|
| `[x]` | T01 | Projekt anlegen, Fenster- und Skalierungseinstellungen | `docs/spec/phase_1_setup.md` |
| `[x]` | T02 | Test-Runner-Gerüst | `docs/spec/phase_1_setup.md` |
| `[x]` | T03 | Git-Regeln, `.clinerules` und `.gitignore` | `docs/spec/phase_1_setup.md` |
| `[x]` | T04 | Secret-Scan-Skript | `docs/spec/phase_1_setup.md` |
| `[x]` | T05 | Handbuch-Gerüst und GameConfig | `docs/spec/phase_1_setup.md` |
| `[x]` | T06 | GameLog und GameEvents (Autoloads) | `docs/spec/phase_1_setup.md` |
| `[x]` | T07 | SceneRouter und Platzhalterszenen | `docs/spec/phase_1_setup.md` |
| `[x]` | T08 | GameFrame, Hintergrund und Auflösungs-Testhilfe | `docs/spec/phase_1_setup.md` |

### Phase 2 – Spiellogik (ohne Grafik, mit automatischen Tests)
| Status | ID | Titel | Datei |
|---|---|---|---|
| `[x]` | T09 | Steinarten (TileKinds) und Tile | `docs/spec/phase_2_logik.md` |
| `[x]` | T10 | Paarungsregel tiles_match | `docs/spec/phase_2_logik.md` |
| `[x]` | T11 | Steinsatz-Fabrik | `docs/spec/phase_2_logik.md` |
| `[x]` | T12 | Layout laden und validieren | `docs/spec/phase_2_logik.md` |
| `[x]` | T13 | Turtle-Layout als JSON | `docs/spec/phase_2_logik.md` |
| `[x]` | T14 | Board: Positionssuche und is_tile_free | `docs/spec/phase_2_logik.md` |
| `[x]` | T15 | Lösbare Verteilung (BoardGenerator) | `docs/spec/phase_2_logik.md` |
| `[x]` | T16 | Paar entfernen, Verlauf, Undo | `docs/spec/phase_2_logik.md` |
| `[x]` | T17 | Hinweis-Logik (HintFinder) | `docs/spec/phase_2_logik.md` |
| `[x]` | T18 | Mischen (Shuffler) | `docs/spec/phase_2_logik.md` |
| `[x]` | T19 | GameSession: Auswahl und Zugablauf | `docs/spec/phase_2_logik.md` |
| `[x]` | T20 | GameSession: Zustände, Zähler, Zeit, Hinweis, Undo, Mischen | `docs/spec/phase_2_logik.md` |

### Phase 3 – Darstellung und Steuerung des Bretts
| Status | ID | Titel | Datei |
|---|---|---|---|
| `[x]` | T21 | TileView (Szene und Zustände) | `docs/spec/phase_3_brett.md` |
| `[x]` | T22 | BoardView: Steine aufbauen und positionieren | `docs/spec/phase_3_brett.md` |
| `[x]` | T23 | BoardFit: Einpassen und Zentrieren | `docs/spec/phase_3_brett.md` |
| `[x]` | T24 | TilePicker: Stein unter einem Brett-Punkt finden (reine Rechnung) | `docs/spec/phase_3_brett.md` |
| `[x]` | T25 | Game-Szene verdrahten | `docs/spec/phase_3_brett.md` |
| `[x]` | T26 | HUD im Spielbereich | `docs/spec/phase_3_brett.md` |
| `[zurückgestellt]` | T27 | Tastatur- und Gamepad-Steuerung | `docs/spec/phase_3_brett.md` |
| `[x]` | T28 | Skalierungstest Phase 3 | `docs/spec/phase_3_brett.md` |

### Phase 4 – Theme-System
| Status | ID | Titel | Datei |
|---|---|---|---|
| `[x]` | T29 | Generator für das Standard-Theme | `docs/spec/phase_4_themes.md` |
| `[x]` | T30 | ThemeScanner | `docs/spec/phase_4_themes.md` |
| `[x]` | T31 | ThemeLoader (Bilder zur Laufzeit) | `docs/spec/phase_4_themes.md` |
| `[x]` | T32 | ThemeManager (Autoload) | `docs/spec/phase_4_themes.md` |
| `[x]` | T33 | Test-Theme "Herbst" und Groß-/Kleinschreibung | `docs/spec/phase_4_themes.md` |

### Phase 5 – Hilfefunktionen, Undo, Mischen, Spielende
| Status | ID | Titel | Datei |
|---|---|---|---|
| `[x]` | T34 | Hinweis-Button | `docs/spec/phase_5_hilfen.md` |
| `[x]` | T35 | Alle freien Paare anzeigen | `docs/spec/phase_5_hilfen.md` |
| `[x]` | T36 | Undo- und Mischen-Button | `docs/spec/phase_5_hilfen.md` |
| `[x]` | T37 | Pause-Overlay | `docs/spec/phase_5_hilfen.md` |
| `[x]` | T38 | Spielende-Dialoge | `docs/spec/phase_5_hilfen.md` |

### Phase 6 – Menüs, Einstellungen, Speichern, Lokalisierung, Audio
| Status | ID | Titel | Datei |
|---|---|---|---|
| `[ ]` | T39 | SettingsStore und SettingsManager | `docs/spec/phase_6_menues.md` |
| `[ ]` | T40 | AudioManager und Busse | `docs/spec/phase_6_menues.md` |
| `[ ]` | T41 | Platzhalter-Sounds erzeugen | `docs/spec/phase_6_menues.md` |
| `[ ]` | T42 | Lokalisierung DE/EN | `docs/spec/phase_6_menues.md` |
| `[ ]` | T43 | Hauptmenü | `docs/spec/phase_6_menues.md` |
| `[ ]` | T44 | Einstellungsmenü | `docs/spec/phase_6_menues.md` |
| `[ ]` | T45 | Layout-Registry und Neues-Spiel-Auswahl | `docs/spec/phase_6_menues.md` |
| `[ ]` | T46 | Spielstand speichern und fortsetzen | `docs/spec/phase_6_menues.md` |
| `[ ]` | T47 | StatsStore und StatsManager | `docs/spec/phase_6_menues.md` |

### Phase 7 – Politur, Export und Test der spielbaren Version (Stufe 1, ohne Steam)
| Status | ID | Titel | Datei |
|---|---|---|---|
| `[ ]` | T48 | Politur: Animationen und Übergänge | `docs/spec/phase_7_politur.md` |
| `[ ]` | T49 | Erweiterbarkeit der Layouts prüfen | `docs/spec/phase_7_politur.md` |
| `[ ]` | T50 | Export-Presets für Windows und Linux (ohne Steam) | `docs/spec/phase_7_politur.md` |
| `[ ]` | T51 | Export-Skripte | `docs/spec/phase_7_politur.md` |
| `[ ]` | T52 | Test der spielbaren Version auf Windows und Linux | `docs/spec/phase_7_politur.md` |
| `[ ]` | T53 | Skalierungs-Endtest (Export) | `docs/spec/phase_7_politur.md` |
| `[ ]` | T54 | Meilenstein M1: Spielbare Version abschließen | `docs/spec/phase_7_politur.md` |

### Phase 8 – Steam-Integration und Veröffentlichung (Stufe 2)
| Status | ID | Titel | Datei |
|---|---|---|---|
| `[ ]` | T55 | Achievement-Definitionen | `docs/spec/phase_8_steam.md` |
| `[ ]` | T56 | SteamManager mit Fallback | `docs/spec/phase_8_steam.md` |
| `[ ]` | T57 | AchievementRules und AchievementTracker | `docs/spec/phase_8_steam.md` |
| `[ ]` | T58 | Lokaler Achievement-Speicher und Nachsenden | `docs/spec/phase_8_steam.md` |
| `[ ]` | T59 | GodotSteam einbinden und testen | `docs/spec/phase_8_steam.md` |
| `[ ]` | T60 | Export mit Steam-Bibliotheken | `docs/spec/phase_8_steam.md` |
| `[ ]` | T61 | Test mit Steam auf Windows und Linux | `docs/spec/phase_8_steam.md` |
| `[ ]` | T62 | Steam-Depots und Build-Skripte | `docs/spec/phase_8_steam.md` |
| `[ ]` | T63 | Store-Assets und Veröffentlichungs-Checkliste | `docs/spec/phase_8_steam.md` |
| `[ ]` | T64 | Meilenstein M2: Veröffentlichung vorbereiten | `docs/spec/phase_8_steam.md` |

## Korrekturaufgaben (Status hier UND in `docs/spec/korrekturen.md` pflegen)
| Status | ID | Titel | Quelle |
|---|---|---|---|
| `[x]` | K01 | Überschrift für den T20-Abschnitt in der Phasendatei ergänzen | T20-Prüfung, Fund 1 |
| `[x]` | K02 | give_up() in der Schnittstellenliste von 05_architektur.md ergänzen | T20-Prüfung, Fund 2 |
| `[x]` | K03 | Glossar-Einträge für T20 aktualisieren und ergänzen | T20-Prüfung, Fund 3 |
| `[x]` | K04 | Änderungsleitfaden um T20-Einträge ergänzen | T20-Prüfung, Fund 4 |
| `[x]` | K05 | Tippfehler in session_counters.gd korrigieren | T20-Prüfung, Fund 5 |
| `[x]` | K06 | Fachbegriffe in session_counters.gd korrigieren | T20-Prüfung, Fund 6 |
| `[x]` | K07 | Schreibweise in session_counters.gd vereinheitlichen | T20-Prüfung, Fund 7 |
| `[x]` | K08 | test_game_session_end.gd aufteilen oder Abweichung dokumentieren | T20-Prüfung, Fund 8 |
| `[x]` | K09 | Größe von game_session.gd entscheiden und dokumentieren | T20-Prüfung, Fund 9 |
| `[x]` | K10 | Doppelte Funktion _baue_steine_unten in tile_view_test.gd entfernen | T21-Prüfung, Fund 1 |
| `[x]` | K11 | BoardGeometry in der Schichten-Liste von 05_architektur.md ergänzen | T21-Prüfung, Fund 2 |
| `[x]` | K12 | T21-Angaben in phase_3_brett.md vervollständigen | T21-Prüfung, Fund 3 |
| `[x]` | K13 | Magic Numbers und Platzierung der Darstellungs-Konstanten in tile_view.gd klären | T21-Prüfung, Fund 4 und 5 |
| `[x]` | K14 | Tippfehler in board_fit.gd korrigieren | T23-Prüfung, Fund 1 |
| `[x]` | K15 | Prüfung auf einheitliche Skalierung überarbeiten und Grenzfall ungültiger GameFrame ergänzen | T23-Prüfung, Fund 2 und 3 |
| `[x]` | K16 | Abschnitt "Typische Änderungen" für T23 im Handbuch ergänzen | T23-Prüfung, Fund 4 |
| `[x]` | K17 | Glossar-Einträge für T23 ergänzen | T23-Prüfung, Fund 5 |
| `[x]` | K18 | Änderungsleitfaden um T23-Einträge ergänzen | T23-Prüfung, Fund 6 |
| `[x]` | K19 | BoardArea in der Schichten-Liste von 05_architektur.md ergänzen | T23-Prüfung, Fund 7 |
| `[x]` | K20 | BoardArea: Mausposition in Brettkoordinaten umrechnen und Signale senden (Vorrang vor T25) | T24 geteilt |
| `[x]` | K21 | Änderungsleitfaden um T25-Einträge ergänzen | T25-Prüfung, Fund 1 |
| `[x]` | K22 | Glossar-Eintrag für GameController ergänzen | T25-Prüfung, Fund 2 |
| `[x]` | K23 | Kopfkommentar in game_controller.gd berichtigen | T25-Prüfung, Fund 3 |
| `[x]` | K24 | T25-Spielablauf manuell mit 1920x1080 und 3440x1440 prüfen | T25-Prüfung, Fund 4 |
| `[x]` | K25 | HUD links anordnen und Mausklicks auf das Brett wieder freigeben | Spieltest T26 durch den Entwickler |
| `[x]` | K26 | Spielbereich per FRAME_FILL_RATIO verkleinern und mittig lassen (Hintergrund rundherum) | Wunsch des Entwicklers, Schwere "sollte behoben werden", Abhängigkeit T08 |
| `[x]` | K29 | HUD als Leiste am oberen Rand des GameFrames anordnen | Wunsch des Entwicklers, Schwere "sollte behoben werden", Abhängigkeit T26 |
| `[x]` | K30 | Mischen zeigt entfernte Steine nicht mehr (refresh_textures statt build) | Spieltest des Entwicklers, Schwere "kritisch" |
| `[x]` | K31 | Theme-Hintergrund: Daten und Loader (Teil 1 von 2) | Wunsch des Entwicklers, Schwere "sollte behoben werden", Abhängigkeit Theme-Loader/ThemeManager |
| `[x]` | K32 | Theme-Hintergrund: Anzeige und Beispiel-Themes (Teil 2 von 2) | Wunsch des Entwicklers, Schwere "sollte behoben werden", Abhängigkeit K31 |
| `[x]` | K33 | Platzhalterfarbe nur ohne Steinbild sichtbar (set_texture schaltet um) | Rekonstruktion halbfertiger Änderungen im Arbeitsverzeichnis (kein Spec-Eintrag vorhanden), Abhängigkeit T21/T32 |

## Arbeitsanweisung für den Act-Modus
1. **Lesen:** diese `SPEC.md`, `docs/spec/03_konventionen.md`, `docs/spec/06_git_und_sicherheit.md`, nur die Phasendatei der aktuellen Aufgabe und die Dateien ihrer Abhängigkeiten. Nicht das ganze Projekt lesen.
2. **Eine Aufgabe pro Durchlauf**, nichts vorziehen. Stufe 2 (ab T55) erst, wenn T54 `[x]` ist.
3. **Korrekturaufgaben:** Offene Korrekturaufgaben (K..) haben Vorrang vor allen regulären Aufgaben. Sie werden wie normale Aufgaben bearbeitet (eine pro Durchlauf, Tests, Handbuch, Status in `korrekturen.md` UND in `SPEC.md`, Commit `Kxx: ...`, Push).
4. **Godot-Doku prüfen:** Vor jedem Godot-Code Context7 abfragen (siehe `.clinerules`). Bei Unsicherheit nachfragen, nicht raten.
5. **Code für Menschen:** einfach und ausführlich kommentiert nach `03_konventionen.md` (keine Lambdas, kein Ternary, keine Abkürzungen, kurze Funktionen, Schrittkommentare, Kopfkommentar mit "Wo ändere ich was?"). Der Entwickler will alles später ohne KI selbst ändern können.
6. **Logik-Aufgaben:** zuerst den Test schreiben oder ergänzen, nach der Umsetzung den Test-Runner ausführen (`godot --headless --path . -s res://tests/run_tests.gd`). Erst abschließen, wenn alle Tests bestehen.
7. **Plattform- und UI-Regeln:** Pfade mit `/`, Groß-/Kleinschreibung, `user://`, Anker/Container, keine festen Pixelpositionen. Alle Inhalte im `GameFrame`, Spielfeld unabhängig vom Seitenverhältnis. Logik-Code nutzt keine Nodes und keine Autoloads. Einstellbare Werte in `GameConfig`.
8. **Handbuch aktualisieren:** Abschnitt der Aufgabe in `docs/handbuch/`, Glossar und Änderungsleitfaden (siehe `03_konventionen.md`).
9. **Status setzen:** `[x]` in der Phasendatei UND in der Tabelle oben, kurze Notiz zu Abweichungen in der Phasendatei. Wird ein Script zu groß, in der Notiz Aufteilung vorschlagen.
10. **Git selbstständig:** `git pull --ff-only`, Secret-Scan (ab T04), gezieltes `git add`, Commit `Txx: Kurzbeschreibung`, `git push`. Details und Verbote in `06_git_und_sicherheit.md`.
11. **Sensible Daten nie veröffentlichen:** keine Passwörter, Tokens, Schlüssel, Steam-Zugangsdaten, MCP-/Cline-Einstellungen, persönlichen Daten oder absoluten Benutzerpfade in Dateien, Logs oder Commits. Nie nach Zugangsdaten fragen. Bei einem Fund: stoppen und mich informieren.
12. **Keine chinesischen Zeichen** in Code, Kommentaren, Dateinamen oder UI-Texten.
13. **Abschlussmeldung:** in höchstens 5 Zeilen: was gebaut wurde, Teststand, Commit-Hash, Besonderheiten oder Fragen. Bei Unklarheiten vorher nachfragen statt raten.
14. **Zurückgestellte Aufgaben:** Zurückgestellte reguläre Aufgaben (`[zurückgestellt]`, z. B. T27) werden übersprungen, bis alle anderen offenen Aufgaben bis T47 erledigt sind. Danach werden sie als nächste Aufgabe nachgeholt, noch vor T48. T54 darf erst starten, wenn keine zurückgestellte Aufgabe mehr offen ist.

Startsatz je Aufgabe (frischer Chat): *Lies SPEC.md, docs/spec/03_konventionen.md und docs/spec/06_git_und_sicherheit.md. Bearbeite ausschließlich Aufgabe T05. Lies dafür nur die zugehörige Phasendatei und die Dateien der Abhängigkeiten. Halte dich an die Arbeitsanweisung in SPEC.md.*
