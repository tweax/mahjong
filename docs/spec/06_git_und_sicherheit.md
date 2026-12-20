# 06 – Git-Ablauf und Sicherheit

Das Repository ist eingerichtet (Remote auf GitHub). **Der Agent führt Git selbstständig aus.** Das Repository wird behandelt, als wäre es öffentlich.

## Ablauf je Aufgabe
1. **Vor dem Start:** `git status` (Arbeitsverzeichnis sauber?) und `git pull --ff-only`. Bei Konflikten oder unerwarteten Änderungen: stoppen und mich informieren.
2. **Arbeiten** laut Aufgabe.
3. **Vor dem Commit:** alle Tests bestehen, Secret-Scan besteht (`godot --headless --path . -s res://tools/check_secrets.gd`, ab T04; in T03 manuelle Prüfung).
4. **Commit:** Nur die zur Aufgabe gehörenden Dateien gezielt mit `git add <Dateien>` hinzufügen (keine blinden Sammel-Adds). `git status` prüfen: Es dürfen nur erwartete Dateien enthalten sein. Dann `git commit -m "Txx: Kurzbeschreibung"` (Deutsch, Imperativ, max. ca. 70 Zeichen, z. B. `T09: Paarungsregel tiles_match mit Tests`). Ein Commit pro Aufgabe. Kein Commit, solange Tests fehlschlagen.
5. **Push:** `git push` auf den aktuellen Branch (`main`, sofern nicht anders eingerichtet). Kein Branchwechsel und keine neuen Branches ohne Rückfrage.
6. **Meilenstein-Tags:** `v0.1-spielbar` (T54) und `v1.0.0` (T64), mit `git push origin <tag>`.

## Verboten (immer)
`git push --force`, `git reset --hard`, `git rebase`, `git filter-branch`, Löschen von Branches oder Tags, Ändern der Remote-URL, Eintragen von Zugangsdaten. Schlägt ein Git-Befehl fehl (Konflikt, Push abgelehnt, Anmeldung), wird gestoppt und gemeldet. Keine Rettungsaktionen auf eigene Faust.

## Sensible Daten: niemals ins Repository
- Passwörter, API-Schlüssel, Tokens, private Schlüssel und Zertifikate (`.env`, `*.pem`, `*.key`, `*.p12`, `*.pfx`).
- Steam: Zugangsdaten und `steamcmd`-Login (`+login ...`), Steam-Guard-Codes, Dateien `ssfn*` und `config.vdf` von steamcmd, Steamworks-Web-API-Schlüssel, Partner-Konto-Daten.
- Zugangsdaten und Konfigurationen der Werkzeuge: Cline-/MCP-Einstellungen (`cline_mcp_settings.json`, `mcp_settings.json`), Context7-Schlüssel, GitHub-Tokens, Godot-Export-Zugangsdaten (`export_credentials.cfg`).
- Echte Steam-App-ID und Depot-IDs in den Build-Dateien: nur lokal (`steam/*.local.vdf`, `.gitignore`). Im Repository stehen nur Vorlagen mit Platzhaltern. Die lokale `steam_appid.txt` bleibt ebenfalls außerhalb des Repositorys.
- Persönliche Daten: Klarnamen, Adressen, E-Mail-Adressen in Dateien, absolute Pfade mit Benutzernamen (`C:\Users\...`, `/home/...`), Screenshots mit solchen Angaben.
- Spielstände, Logs, Build-Ordner.
- Wird ein Geheimnis trotzdem versehentlich committet: sofort stoppen, mich informieren, nichts selbst "reparieren". Der Schlüssel muss dann widerrufen/erneuert werden.
- Der Agent fragt nie nach Passwörtern oder Tokens und schreibt nie welche in Dateien, Logs oder Commit-Nachrichten.

## Pflichtmuster für `.gitignore`
```
# Godot
.godot/
export_credentials.cfg
*.translation.tmp
# Builds
build/
# Geheimnisse und lokale Konfiguration (NIE committen)
.env
.env.*
*.pem
*.key
*.p12
*.pfx
secrets*
cline_mcp_settings.json
mcp_settings.json
steam_appid.txt
steam/*.local.vdf
steam/local.*
steam/output/
ssfn*
config.vdf
# Editor, System, Logs
.vscode/
.idea/
Thumbs.db
.DS_Store
*.log
```
`.clinerules`, `Themes/`, `data/` und `docs/` dürfen NICHT ignoriert werden.

## Secret-Scan (T04)
Muster (Groß-/Kleinschreibung egal), Treffer werden maskiert ausgegeben:
- Zuweisungen: `password`, `passwd`, `secret`, `api_key`, `apikey`, `token`, `auth` gefolgt von `=` oder `:` und einem Wert.
- `-----BEGIN ... PRIVATE KEY-----`
- Token-Präfixe: `ghp_`, `github_pat_`, `ctx7sk-`, `AKIA` + 16 Zeichen, `sk-` + 20 Zeichen.
- `steamcmd`-Anmeldung: `+login` mit Namen.
- Absolute Benutzerpfade: `C:\Users\`, `C:/Users/`, `/home/<name>/`, `/Users/<name>/`.
Verbotene Dateinamen: `.env`, `*.pem`, `*.key`, `*.p12`, `*.pfx`, `ssfn*`, `config.vdf`, `cline_mcp_settings.json`, `mcp_settings.json`, `export_credentials.cfg`, `*.local.vdf`, `secrets*`.
Bekannte harmlose Treffer (z. B. Muster in Dokumentation und Tests) stehen mit Begründung in `tools/check_secrets_allowlist.txt`. Neue Einträge dort nur mit meiner Zustimmung.
