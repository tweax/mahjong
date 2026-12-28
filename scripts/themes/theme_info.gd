## theme_info.gd
##
## Zweck: Die Daten zu EINEM Theme-Ordner (Aufgabe T30): wo er liegt, wie
##        er heißt, wie er angezeigt wird und ob er vollständig ist.
##        Der Scanner (scripts/themes/theme_scanner.gd) erzeugt ThemeInfo-
##        Objekte; spätere Aufgaben (ThemeLoader T31, Optionsmenü) lesen
##        diese Liste.
## Zusammenspiel: id = Ordner-Name, display_name = Anzeigename aus
##        theme.json (oder der Ordner-Name, wenn die Datei fehlt).
##        is_valid ist nur true, wenn ALLE 42 Stein-PNGs vorhanden sind;
##        problems erklärt für Menschen, was fehlt oder stört.
## Wo ändere ich was?:
##   - Neue Information je Theme (z. B. Vorschaubild): hier ein Feld
##     ergänzen und im Scanner befüllen; zuerst den Test anpassen.
## Lernhinweise:
##   - class_name macht diese Datei unter dem Namen ThemeInfo überall
##     verfügbar, ohne import.
##   - extends RefCounted: Godot verwaltet die Objekt-Lebensdauer selbst
##     (wie bei LayoutData und TileKind, siehe scripts/logic/).
class_name ThemeInfo
extends RefCounted

## Der Ordner-Name, z. B. "Standard". Diese ID wird im Spiel verwendet.
var id: String = ""

## Der volle Pfad zum Ordner, z. B. "res://Themes/Standard/" oder ein
## "user://"-Pfad für selbst angelegte Themes.
var path: String = ""

## Der Name, der in Menüs angezeigt wird (aus theme.json).
var display_name: String = ""

## Nur true, wenn ALLE 42 Stein-PNGs vorhanden sind.
var is_valid: bool = false

## Fehlermeldungen für Menschen: fehlende oder unerwartete Dateien.
var problems: Array[String] = []

## Hintergrund des Spielfelds, an das Theme gekoppelt (K31, Teil 1 von 2).
## Auswahl-Reihenfolge (ausgewertet wird sie erst in Teil 2, der Anzeige):
## background.png, sonst background_color[_bottom], sonst Standardverlauf.
## Alle vier Felder sind optional; ein Theme ohne Angaben bleibt gültig.

## Obere Hintergrundfarbe aus theme.json ("background_color", z. B. "#2d4a2b").
## Nur sinnvoll, wenn has_background_color true ist.
var background_color: Color = Color.BLACK

## Untere Farbe für den senkrechten Verlauf ("background_color_bottom").
## Fehlt sie oder ist sie ungültig, gilt die obere Farbe (einfarbig).
var background_color_bottom: Color = Color.BLACK

## True, wenn theme.json einen gültigen Hex-Wert für "background_color" enthält.
var has_background_color: bool = false

## True, wenn im Theme-Ordner die Datei "background.png" (kleingeschrieben) liegt.
var has_background_image: bool = false