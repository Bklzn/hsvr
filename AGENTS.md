# AGENTS.md — hsvr mod (Half Sword VR debug overlay)

## Struktura projektu

```
C:\Users\Adrian\Desktop\projects\hsvr\
├── .env                    ← zmienne: GAME_DIR, MOD_REL, LOG_REL
├── .gitignore              ← ignoruje .env, *.log, CXXHeaderDump/, zDEV-UE4SS*
├── AGENTS.md
├── deploy.bat              ← robocopy /MIR scripts/ → katalog modów w grze
├── logs.bat                ← podgląd UE4SS.log z opcjami: all / watch / errors / clear / find <text>
├── scripts/
│   ├── main.lua            ← entry point: tick, command hooki, reset stanu
│   ├── player.lua          ← state machine gracza: health, weapons, stance, loadout
│   └── overlay.lua         ← HUD/UI: config panel, spectator, wave management, targeting
```

## Komendy

| Komenda                | Opis                                                      |
| ---------------------- | --------------------------------------------------------- |
| `deploy.bat`           | Kopiuje `scripts/` do `Mods/hsvr/scripts/` w katalogu gry |
| `logs.bat`             | Ostatnie 50 linii UE4SS.log                               |
| `logs.bat all`         | Cały log                                                  |
| `logs.bat watch`       | Live tail (Ctrl+C aby wyjść)                              |
| `logs.bat errors`      | Tylko ERROR/WARNING/FATAL                                 |
| `logs.bat clear`       | Czyści log                                                |
| `logs.bat find <text>` | Szuka w logu                                              |

## Konfiguracja

`.env` — wspólne ścieżki dla skryptów

## Stack

| Warstwa           | Narzędzie                      |
| ----------------- | ------------------------------ |
| Modding framework | UE4SS v3.0.1                   |
| Język             | Lua (przez UE4SS Lua API)      |
| Silnik gry        | Unreal Engine 5.4 (Half Sword) |
| Overlay UI        | UMG (przez UE4SS FindWidget)   |

## Przydatne ścieżki

- Mod w grze: {{GAME_DIR}}\{{MOD_REL}}
- UE4SS log: {{GAME_DIR}}\{{LOG_REL}}
- UE4SS settings: {{GAME_DIR}}\HalfswordUE5\Binaries\Win64\UE4SS-settings.ini
