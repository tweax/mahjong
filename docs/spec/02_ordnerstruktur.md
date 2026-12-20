# 02 – Ordnerstruktur

## Projekt (Entwicklung)
```
mahjong/
  project.godot
  SPEC.md
  README.md                  (T54)
  .clinerules                (Agentenregeln, T03)
  .gitignore                 (Schutz vor Geheimnissen, T03)
  steam_appid.txt            (nur lokal, nicht im Repository, Stufe 2)
  docs/
    spec/                    (diese Spezifikation)
    handbuch/                (Handbuch fürs Wiederlernen, T05 ff.)
    glossar.md  aenderungsleitfaden.md
    test_report.md           (T52, T53, T61)
    steam_release.md         (Stufe 2, T59, T62)
    store_checklist.md       (Stufe 2, T63)
  autoload/                  (Autoloads, ohne class_name)
    game_log.gd  game_events.gd  scene_router.gd
    settings_manager.gd  audio_manager.gd  theme_manager.gd
    stats_manager.gd  save_manager.gd
    steam_manager.gd  achievement_tracker.gd      (Stufe 2)
  scripts/
    config/
      game_config.gd         (alle einstellbaren Werte)
    logic/                   (reine Logik, KEINE Nodes, KEINE Autoloads)
      tile_kinds.gd  tile.gd  match_rules.gd  tile_set_factory.gd
      layout_data.gd  layout_loader.gd  layout_registry.gd
      board.gd  board_generator.gd  move_history.gd
      hint_finder.gd  shuffler.gd
      game_session.gd  session_counters.gd
      settings_store.gd  stats_store.gd  savegame_codec.gd
      achievement_rules.gd  achievement_store.gd   (Stufe 2)
    view/                    (Darstellung)
      frame_calculator.gd  board_geometry.gd  tile_view.gd  board_view.gd
      board_fit.gd  board_area.gd  tile_picker.gd  board_cursor.gd
    ui/                      (Menüs, HUD)
      game_frame.gd  background_view.gd  hud.gd  pause_overlay.gd
      end_dialog.gd  main_menu.gd  settings_menu.gd  new_game_dialog.gd
    game/
      game_controller.gd
    themes/
      theme_info.gd  theme_scanner.gd  theme_loader.gd
    audio/
      sound_names.gd
    debug/
      resolution_tester.gd
  scenes/
    main_menu.tscn  settings_menu.tscn  game.tscn  hud.tscn
    tile_view.tscn  pause_overlay.tscn  end_dialog.tscn  new_game_dialog.tscn
    debug/scale_test.tscn
  data/
    layouts/turtle.json
    achievements.json        (Stufe 2)
    translations/ui.csv
  assets/
    audio/sfx/   (sfx_select.wav usw.)
    audio/music/ (optional)
    backgrounds/ (optional, background.png)
    icons/
  Themes/                    (Editor-Stand; im Export neben der Exe)
    Standard/   (42 PNG + theme.json)
    Herbst/     (Testtheme, T33)
  tools/                     (Generatoren, Skripte; nicht im Export)
    secret_scanner.gd  check_secrets.gd  check_secrets_allowlist.txt
    bitmap_font.gd  generate_standard_theme.gd  generate_test_theme.gd
    generate_turtle_layout.gd  generate_placeholder_sounds.gd
    export_release.sh  export_release.ps1
  steam/                     (Stufe 2: nur Vorlagen *.template.vdf, T62)
  tests/
    run_tests.gd  test_base.gd  test_*.gd  README.md
  default_bus_layout.tres
```

## Auslieferungsordner (Windows)
```
Mahjong/
  Mahjong.exe
  Mahjong.pck
  Themes/Standard/...  Themes/Herbst/...
  Layouts/                    (optional, eigene Layout-JSONs)
  (Stufe 2: steam_api64.dll und GodotSteam-Bibliothek .dll)
```
## Auslieferungsordner (Linux)
```
Mahjong/
  Mahjong.x86_64
  Mahjong.pck
  Themes/...   Layouts/...
  (Stufe 2: libsteam_api.so und GodotSteam-Bibliothek .so)
```
`steam_appid.txt` gehört NICHT ins Release (Steam liefert die AppID selbst).
