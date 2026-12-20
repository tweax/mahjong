# Phase 8 – Steam-Integration und Veröffentlichung (Stufe 2)
**Beginnt erst, wenn T54 (Meilenstein M1) abgeschlossen ist.** Die spielbare Version muss davor ohne Steam vollständig laufen. Steam wird nur ergänzt: Das Spiel bleibt auch ohne Steam startbar und spielbar. Nur `SteamManager` darf GodotSteam ansprechen. Gilt für alle Aufgaben: AK-STD. Zugangsdaten, Schlüssel und echte IDs kommen nie ins Repository (siehe `06_git_und_sicherheit.md`).

### T55 – Achievement-Definitionen
- **Ziel:** Achievements als Daten.
- **Abhängigkeiten:** T42, T47, T54
- **Dateien:** `data/achievements.json`, `data/translations/ui.csv` (ändern)
- **Schnittstelle:** Format und Liste laut `04`. Für jedes Achievement Schlüssel `ACH_<ID>_NAME` und `ACH_<ID>_DESC` in DE und EN.
- **Schritte:** 1. JSON. 2. Übersetzungen. 3. Handbuch: Wie füge ich ein Achievement hinzu.
- **Akzeptanzkriterien:** 11 Achievements, IDs eindeutig, jede mit Name und Beschreibung in DE und EN. AK-STD.
- **Teststrategie:** Automatisch (JSON parsebar, IDs eindeutig, Schlüssel vorhanden).
- **Status:** `[ ]`

### T56 – SteamManager mit Fallback
- **Ziel:** Einziger Zugang zu GodotSteam, robust ohne Steam.
- **Abhängigkeiten:** T06, T54
- **Dateien:** `autoload/steam_manager.gd`, `project.godot` (Autoload)
- **Schnittstelle:** `func is_available() -> bool`, `func unlock_achievement(id: String) -> bool`, `func is_unlocked(id: String) -> bool`. Erkennung per `Engine.has_singleton("Steam")`, Zugriff über `Engine.get_singleton("Steam")` in einer `Object`-Variable (Skript lädt auch ohne Addon). Initialisierung beim Start, `run_callbacks()` in `_process`. Funktionsnamen gegen die Doku der in T59 gewählten GodotSteam-Version prüfen.
- **Schritte:** 1. Skript. 2. Start ohne Steam testen. 3. Handbuch: Warum ein Wrapper.
- **Akzeptanzkriterien:** Ohne Steam/Addon: `is_available() == false`, keine Fehler, `unlock_achievement` gibt false zurück. AK-STD.
- **Teststrategie:** Manuell (Spiel ohne Steam starten).
- **Status:** `[ ]`

### T57 – AchievementRules und AchievementTracker
- **Ziel:** Entscheiden, welche Achievements nach einer Partie freigeschaltet werden.
- **Abhängigkeiten:** T55, T47, T56, T06
- **Dateien:** `scripts/logic/achievement_rules.gd`, `autoload/achievement_tracker.gd`, `tests/test_achievement_rules.gd`
- **Schnittstelle:** `static func evaluate(defs: Array, result: Dictionary, stats: Dictionary, layout_count: int) -> Array[String]` (IDs, die erfüllt sind). Der Tracker verbindet sich in `_ready()` mit `GameEvents.game_finished`, gibt neue IDs an `SteamManager` und später an den lokalen Speicher weiter und zeigt eine kurze Meldung im Spiel. Der Spielcode bleibt unverändert.
- **Schritte:** 1. Tests je Typ. 2. Regeln. 3. Tracker.
- **Akzeptanzkriterien:** Tests für alle 11 Achievements (erfüllt und nicht erfüllt, Grenzfälle wie genau 600 s). `ACH_ALL_LAYOUTS` wird bei nur einem Layout nicht ausgelöst. AK-STD.
- **Teststrategie:** Automatisch.
- **Status:** `[ ]`

### T58 – Lokaler Achievement-Speicher und Nachsenden
- **Ziel:** Achievements nicht verlieren, wenn Steam fehlt.
- **Abhängigkeiten:** T57
- **Dateien:** `scripts/logic/achievement_store.gd`, `tests/test_achievement_store.gd`, `autoload/achievement_tracker.gd` (ändern)
- **Schnittstelle:** `AchievementStore`: `unlock(id: String, timestamp: int) -> bool` (false, wenn schon vorhanden), `is_unlocked(id)`, `get_pending() -> Array[String]`, `mark_synced(id)`, `to_dict()`, `from_dict()`; Datei `user://achievements_local.json`. Beim Steam-Start werden offene Einträge nachgesendet.
- **Schritte:** 1. Test. 2. Store. 3. Sync beim Start.
- **Akzeptanzkriterien:** Offline freigeschaltete Achievements werden später genau einmal gesendet. Doppelte Freischaltung wird ignoriert. AK-STD.
- **Teststrategie:** Automatisch für den Store, manuell für den Sync.
- **Status:** `[ ]`

### T59 – GodotSteam einbinden und testen
- **Ziel:** GodotSteam (GDExtension) für Windows und Linux integrieren.
- **Abhängigkeiten:** T56, T58
- **Dateien:** `addons/godotsteam/` (inkl. `.gdextension`), lokale `steam_appid.txt` (Inhalt `480`, per `.gitignore` nicht im Repository), Handbuch-Abschnitt "Steam in der Entwicklung"
- **Schnittstelle:** –
- **Schritte:** 1. Prüfen, welche GodotSteam-GDExtension-Version mit Godot 4.8 kompatibel ist (Releaseseite und Doku von GodotSteam, `compatibility_minimum` in der `.gdextension`), Versionsnummer in `01_technik.md` eintragen. Falls keine passende Version existiert: stoppen und mich fragen. 2. Dateien für Windows und Linux ablegen, die Standard-Export-Templates von Godot verwenden. 3. Steam-Client starten, Spiel aus dem Editor starten (Overlay im Editor funktioniert laut GodotSteam nur mit Renderer Compatibility, den wir nutzen). 4. Mit AppID 480 (Spacewar) nur den Wrapper testen: Initialisierung, Overlay (Shift+Tab), Freischalten eines Spacewar-Achievements per Debug-Taste. Eigene Achievements funktionieren erst mit eigener AppID.
- **Akzeptanzkriterien:** `is_available() == true` bei laufendem Steam, Spiel startet auch bei beendetem Steam ohne Fehler. Auf Windows und Linux getestet. Keine Steam-Zugangsdaten und keine lokalen Pfade im Repository. AK-STD.
- **Teststrategie:** Manuell auf beiden Systemen.
- **Status:** `[ ]`

### T60 – Export mit Steam-Bibliotheken
- **Ziel:** Release-Ordner mit Steam-Dateien, getrennt von der Steam-freien Variante.
- **Abhängigkeiten:** T59, T51
- **Dateien:** `tools/export_release.sh`, `tools/export_release.ps1` (ändern), `export_presets.cfg` (ändern, falls nötig)
- **Schnittstelle:** Neuer Schalter `--steam`/`-Steam`: kopiert die Steam-Bibliotheken (Pfad per Umgebungsvariable, nicht fest im Skript) und die GodotSteam-Bibliothek ins Build, kopiert NICHT `steam_appid.txt`. Ohne Schalter bleibt der Build steam-frei wie in T51.
- **Schritte:** 1. Skripte erweitern. 2. Beide Varianten bauen. 3. Handbuch ergänzen.
- **Akzeptanzkriterien:** Beide Varianten starten. Der Steam-Build enthält `steam_api64.dll` bzw. `libsteam_api.so`, aber keine `steam_appid.txt`. AK-STD.
- **Teststrategie:** Manuell auf Windows und Linux.
- **Status:** `[ ]`

### T61 – Test mit Steam auf Windows und Linux
- **Ziel:** Steam-Verhalten auf beiden Systemen prüfen.
- **Abhängigkeiten:** T60
- **Dateien:** `docs/test_report.md`
- **Schnittstelle:** –
- **Schritte:** Checkliste je System: Start mit Steam, Start ohne Steam, Overlay, Achievement-Wrapper (Spacewar-Test), Nachsenden lokaler Achievements, alle automatischen Tests, Secret-Scan.
- **Akzeptanzkriterien:** Checkliste für beide Systeme ausgefüllt. AK-STD.
- **Teststrategie:** Manuell.
- **Status:** `[ ]`

### T62 – Steam-Depots und Build-Skripte
- **Ziel:** Upload nach Steam vorbereiten, ohne Geheimnisse im Repository.
- **Abhängigkeiten:** T61
- **Dateien:** `steam/app_build.template.vdf`, `steam/depot_windows.template.vdf`, `steam/depot_linux.template.vdf`, `docs/steam_release.md`
- **Schnittstelle:** Vorlagen mit Platzhaltern (`<APP_ID>`, `<DEPOT_ID_WINDOWS>`, `<DEPOT_ID_LINUX>`). Die echten Dateien (`steam/*.local.vdf`) sind in `.gitignore`. Startoptionen je System (`Mahjong.exe`, `Mahjong.x86_64`), `steamcmd`-Befehl ohne Passwort (Anmeldung immer von Hand, Steam Guard), Eintragen der 11 Achievements in Steamworks (API-Namen aus `04`, Icons 256x256 freigeschaltet/gesperrt), Test mit eigener AppID.
- **Schritte:** 1. Vorlagen. 2. Anleitung. 3. Secret-Scan.
- **Akzeptanzkriterien:** Anleitung vollständig, Platzhalter klar markiert, keine echten IDs-Listen mit Zugangsdaten, keine Passwörter oder Tokens in irgendeiner Datei. AK-STD.
- **Teststrategie:** Review, Testupload auf einen privaten Branch.
- **Status:** `[ ]`

### T63 – Store-Assets und Veröffentlichungs-Checkliste
- **Ziel:** Alles für die Steam-Seite.
- **Abhängigkeiten:** T62
- **Dateien:** `docs/store_checklist.md`
- **Schnittstelle:** Liste der Grafiken (Header, Kapseln, Library-Grafiken, Hintergrund, Screenshots mindestens 1920x1080, ein 21:9-Screenshot, optional Trailer), Texte DE/EN, Altersfreigabe-Fragebogen, Steam-Direct-Gebühr, Zeitplan für Prüfung. Maße und Gebühr vor Abgabe gegen die aktuelle Steamworks-Dokumentation prüfen.
- **Schritte:** 1. Checkliste schreiben. 2. Abhaken.
- **Akzeptanzkriterien:** Checkliste vollständig, Pflichtpunkte von Steam enthalten. AK-STD.
- **Teststrategie:** Review.
- **Status:** `[ ]`

### T64 – Meilenstein M2: Veröffentlichung vorbereiten
- **Ziel:** Gesamtprojekt abschließen und markieren.
- **Abhängigkeiten:** T61, T63
- **Dateien:** `README.md` (ergänzen), `docs/spec/99_definition_of_done.md` (abhaken)
- **Schnittstelle:** –
- **Schritte:** 1. Alle Punkte der Definition of Done prüfen. 2. Alle Tests, Secret-Scan inkl. `--history`. 3. Handbuch vollständig. 4. Git-Tag `v1.0.0` setzen und pushen. 5. Abschlussbericht an mich.
- **Akzeptanzkriterien:** Definition of Done vollständig erfüllt. Tag liegt im Remote. Verlauf enthält keine Geheimnisse. AK-STD.
- **Teststrategie:** Test-Runner, Secret-Scan, Durchspielen mit und ohne Steam.
- **Status:** `[ ]`
