# 03 – Codekonventionen (wird in JEDER Aufgabe gelesen)

## Ziel: Lesbar, nachvollziehbar, selbst änderbar
Der Entwickler ist ausgebildeter Fachinformatiker für Anwendungsentwicklung und steigt mit diesem Projekt wieder ein. Er will jeden Schritt nachvollziehen und Änderungen langfristig **ohne KI** selbst durchführen. Deshalb gilt: **Lesbarkeit und Verständlichkeit gehen vor Kürze, Eleganz und Performance.** Im Zweifel den längeren, einfacheren Code schreiben.

## Lesbarkeitsregeln
1. **Einfach statt clever:** Eine Anweisung pro Zeile. Kein Ternary (`a if bedingung else b`), außer völlig trivial. Keine Lambdas (stattdessen eine benannte Funktion). Keine langen Aufrufketten. Keine Tricks (z. B. Bool als Zahl verwenden).
2. **Zwischenvariablen** mit sprechenden Namen statt verschachtelter Ausdrücke (`var is_left_blocked: bool = ...` statt alles in einem `if`).
3. **Namen ausschreiben**, keine Abkürzungen: `tile`, `position`, `index`, `column`, nicht `t`, `pos`, `i`, `col`.
4. **Kurze Funktionen:** max. ca. 25 Zeilen, ein Zweck, Name beginnt mit einem Verb (`find_free_tiles`). Max. 3 Verschachtelungsebenen, sonst Hilfsfunktion. Frühe `return`-Zeilen für Sonderfälle (Guard Clauses) sind erwünscht, sie halten den Code flach.
5. **Typen immer angeben** (`var count: int = 0`, `-> bool`).
6. **Einstellbare Werte als Konstanten:** Zahlen, die man später ändern möchte, stehen mit Kommentar in `scripts/config/game_config.gd`. Nur lokal relevante Konstanten stehen oben im Script.
7. **Dateigröße:** max. ca. 150 **Codezeilen** (ohne Kommentare und Leerzeilen), Gesamtlänge max. ca. 300 Zeilen. Größer: aufteilen. Eine Klasse/Datei = eine Verantwortung.
8. **Feste Reihenfolge im Script:** Kopfkommentar, `class_name`, `extends`, Signale, Enums, Konstanten, `@export`, öffentliche Variablen, private Variablen (`_name`), Lebenszyklus (`_ready`, `_process`), öffentliche Funktionen, private Funktionen, Signal-Handler (`_on_...`).
9. Signals statt enger Kopplung. Logik (`scripts/logic/`) kennt keine Nodes und keine Autoloads.

## Kommentarregeln (Deutsch, einfache Sprache)
1. **Kopfkommentar jeder Datei** mit vier Abschnitten:
   - `Zweck:` Wofür ist die Datei da?
   - `Zusammenspiel:` Wer nutzt sie, welche Dateien nutzt sie?
   - `Wo ändere ich was?:` Typische Änderungswünsche und die passende Stelle (z. B. "Steingröße ändern: `GameConfig.TILE_SIZE`").
   - `Lernhinweise:` Godot-/GDScript-Konzepte, die in dieser Datei im Projekt zum ersten Mal vorkommen (z. B. Signal, `@onready`, Tween, `await`, Dictionary, typisiertes Array, `static`), in ein bis zwei einfachen Sätzen erklärt. Entfällt, wenn nichts Neues vorkommt.
2. **Jede Funktion** hat einen `##`-Kommentar: Was tut sie, warum (wenn nicht offensichtlich), `[param name]`, Rückgabe.
3. **Schrittkommentare:** In jeder Funktion mit mehr als ca. 5 Zeilen steht vor jedem logischen Abschnitt ein Kommentar (`# Schritt 1: ...`). Kommentare erklären das **Warum**, nicht nur das Was.
4. **Mahjong-Regeln** werden in einfachem Deutsch dort erklärt, wo sie umgesetzt sind (z. B. bei `is_tile_free()` und `tiles_match()`).
5. **Rechnungen** mit Beispielzahlen erklären (z. B. "Stein (4, 2, Ebene 0): x = 4 * 64 = 256 px").
6. Keine auskommentierten Codeblöcke. Kein `TODO` ohne Aufgaben-ID.
7. **Tests** sind Lernmaterial: Jede Testfunktion erklärt in einem Kommentar, welche Regel geprüft wird und warum das Ergebnis so sein muss.

## Handbuch (Pflicht in jeder Aufgabe)
Jede Aufgabe aktualisiert das Handbuch, bevor sie abgeschlossen wird:
- `docs/handbuch/00_einstieg.md`: Projekt öffnen, Spiel starten, Tests starten, Git-Ablauf, Ordnerübersicht.
- `docs/handbuch/<nn>_<phase>.md`: Je Aufgabe ein Abschnitt mit **Was wurde gebaut**, **So funktioniert es (Schritt für Schritt)**, **Wo ändere ich was** (Datei, Funktion, Konstante), **Typische Änderungen** (kurze Anleitung) und **Begriffe**.
- `docs/glossar.md`: Mahjong- und Programmierbegriffe des Projekts.
- `docs/aenderungsleitfaden.md`: Tabelle "Ich möchte ... -> Datei / Konstante / Funktion".
Handbuchtexte: kurz, einfache Sprache, mit Dateinamen und Funktionsnamen.

## Godot 4.8 und Syntax
- Vor dem Schreiben von Godot-Code die Doku per Context7 prüfen (siehe `.clinerules`). Bei Unsicherheit über eine API: nachfragen, nicht raten.
- Keine Syntax oder Workarounds aus Godot 3 und 4.0-4.3. Verboten: `yield`, `export var`, `onready var`, `connect("sig", self, "fn")`, `emit_signal()`, `KinematicBody2D`, `.func()` statt `super()`.
- Verwenden: `@export`, `@onready`, `signal name(param: Typ)`, `x.pressed.connect(_on_x)`, `name.emit(wert)`, `await`, `Callable`, `create_tween()`, `FileAccess`, `DirAccess`, `class_name`, `preload()`.

## Namen und Struktur
- Dateien, Ordner, Funktionen, Variablen: `snake_case`, ASCII, keine Umlaute. Klassen: `PascalCase`. Konstanten: `GROSS_MIT_UNTERSTRICH`. Private Member: `_name`.
- Keine Magic Numbers.
- Keine chinesischen Zeichen in Code, Kommentaren, Dateinamen, Logs, UI-Texten. Keine Unicode-Mahjong-Zeichen. Steinarten intern als englische IDs (`bamboo_3`).

## Beispiel (so soll Code aussehen)
```gdscript
## board.gd (Ausschnitt)
##
## Zweck: Verwaltet alle Steine auf dem Brett und beantwortet die Frage,
##        welche Steine der Spieler anklicken darf.
## Zusammenspiel: Wird von GameSession, HintFinder und BoardGenerator benutzt.
##        Enthält keine Darstellung und kennt keine Nodes.
## Wo ändere ich was?:
##   - Abstand für "links/rechts blockiert": Konstante SIDE_DISTANCE.
## Lernhinweise:
##   - Ein Dictionary ist eine Tabelle aus Schlüssel und Wert. Hier: Position -> Stein.
class_name Board
extends RefCounted

## Ein Stein ist 2 Rasterzellen breit. Der linke/rechte Nachbar liegt deshalb 2 Zellen weg.
const SIDE_DISTANCE: int = 2


## Prüft, ob ein Stein frei ist, also ob der Spieler ihn anklicken darf.
## Regel: Ein Stein ist frei, wenn
##   1. kein Stein auf ihm liegt UND
##   2. links ODER rechts neben ihm kein Stein liegt.
## [param tile] Der zu prüfende Stein.
## Rückgabe: true, wenn der Stein frei ist.
func is_tile_free(tile: Tile) -> bool:
	# Schritt 1: Liegt ein Stein auf diesem Stein? Dann ist er blockiert.
	if _is_covered(tile):
		return false

	# Schritt 2: Wie sieht es links und rechts aus?
	var is_left_blocked: bool = _is_side_blocked(tile, -SIDE_DISTANCE)
	var is_right_blocked: bool = _is_side_blocked(tile, SIDE_DISTANCE)

	# Schritt 3: Gesperrt ist der Stein nur, wenn BEIDE Seiten blockiert sind.
	var are_both_sides_blocked: bool = is_left_blocked and is_right_blocked
	return not are_both_sides_blocked
```

## AK-STD (Standard-Akzeptanzkriterien, gelten für JEDE Aufgabe)
1. **Syntax:** Godot-4.8-Syntax, keine veraltete Syntax, alles statisch typisiert, Doku vorher per Context7 geprüft.
2. **Größe:** Kein Script über ca. 150 Codezeilen, keine Funktion über ca. 25 Zeilen.
3. **Lesbarkeit:** Keine Lambdas, keine Ternary-Ausdrücke, keine Abkürzungen, Zwischenvariablen statt verschachtelter Ausdrücke.
4. **Kommentare:** Kopfkommentar mit allen Abschnitten, `##`-Kommentar je Funktion, Schrittkommentare, Regeln in einfachem Deutsch.
5. **Sauberkeit:** Keine Magic Numbers, ASCII-Bezeichner, keine chinesischen Zeichen, keine auskommentierten Codeblöcke.
6. **Laufzeit:** Start ohne Fehler und Warnungen in der Konsole.
7. **Tests:** Test-Runner läuft und alle Tests bestehen (sobald vorhanden).
8. **Handbuch:** Handbuch, Glossar und Änderungsleitfaden sind für diese Aufgabe aktualisiert.
9. **Sicherheit und Git:** Secret-Scan besteht (ab T04), Commit `Txx: ...` und Push sind erfolgt (siehe `06_git_und_sicherheit.md`).
