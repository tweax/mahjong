## layout_data.gd
##
## Zweck: Die Daten eines Spielbretts-Layouts (Aufgabe T12): ID,
##        Anzeigename, Rastergroesse und alle Steinpositionen. Diese
##        Klasse speichert nur Zahlen und Text und kann nichts
##        rechnen oder pruefen.
## Zusammenspiel: scripts/logic/layout_loader.gd liest eine
##        Layout-Datei (JSON) und fuellt ein LayoutData-Objekt damit.
##        Spaeter stellt scripts/board/board.gd aus den Positionen
##        die Stein-Objekte her. Die Regeln fuer gueltige Werte stehen
##        in docs/spec/04_datenmodelle.md (Abschnitt "Layout-Datei").
## Wo aendere ich was?:
##   - Neue Felder in einer Layout-Datei: hier ein passendes Attribut
##     ergaenzen und im Konstruktor uebernehmen; auch
##     LayoutLoader.parse() und die Tests muessen dann angepasst
##     werden (tests/test_layout_loader.gd).
##   - Der Loader soll anders funktionieren: das aenderst du in
##     scripts/logic/layout_loader.gd, nicht hier.
## Lernhinweise:
##   - Vector3i ist ein Ort aus drei ganzen Zahlen (x, y, z). Im
##     Mahjong-Spiel ist x die Spalte, y die Zeile und z die Ebene:
##     Ein Stein auf einem anderen Stein hat z = 1.
##   - RefCounted ist die Basisklasse fuer Skripte, die nur Daten
##     halten und von selbst verworfen werden, wenn niemand sie
##     mehr braucht.
class_name LayoutData
extends RefCounted

# --- Die Grunddaten eines Layouts ------------------------------------------
# ID: kurze Kennung fuer Datei und Speicher, nur a-z, 0-9, _
# (z. B. "turtle").
var id: String = ""
# Anzeigename fuer den Menschen, frei formuliert (z. B. "Schildkroete").
var display_name: String = ""
# Rasterbreite in Halbfeldern: ein Stein deckt 2 x 2 Halbfelder ab.
var cols: int = 0
# Rasterhoehe in Halbfeldern.
var rows: int = 0
# Alle Steinorte als Vector3i; ein Eintrag pro Stein (siehe 04_datenmodelle).
var positions: Array[Vector3i] = []

## Konstruktor: bekommt alle Werte gleich mit, damit das Layout
## sofort fertig und konsistent ist.
func _init(
	initial_id: String = "",
	initial_display_name: String = "",
	initial_cols: int = 0,
	initial_rows: int = 0,
	initial_positions: Array[Vector3i] = [],
) -> void:
	id = initial_id
	display_name = initial_display_name
	cols = initial_cols
	rows = initial_rows
	positions = initial_positions

# --- Die Ueberlappungs-Regel (T13) -------------------------------------------
# Diese Funktion ist die EINZIGE Stelle im Projekt, an der die
# Ueberlappungs-Regel aus docs/spec/04_datenmodelle.md gerechnet wird.
# LayoutLoader (Validierung und Auflage-Pruefung), der
# Layout-Generator (tools/generate_turtle_layout.gd) und die
# Brett-Logik ab T14 nutzen sie alle, damit sich die Stellen
# spaeter nicht auseinanderlaufen koennen.
static func ueberlappend(pos_a: Vector3i, pos_b: Vector3i) -> bool:
	# Abstand in x und y berechnen (Betrag, damit die Reihenfolge
	# der beiden Steine keine Rolle spielt).
	var abstand_x: int = absi(pos_a.x - pos_b.x)
	var abstand_y: int = absi(pos_a.y - pos_b.y)
	# Ueberlappung heisst: BEIDE Abstaende kleiner als 2.
	# Genau 2 Halbfelder Abstand ist Kanten-Kontakt, KEINE
	# Ueberlappung (wichtig fuer die Auflage-Regel, T13).
	return abstand_x < 2 and abstand_y < 2