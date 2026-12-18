# BeachVolleyball for Garmin

A Connect IQ watch app for keeping score in beach volleyball. Score points with the side
buttons and the watch tracks serves, side changes and sets. Each match is saved as a volleyball
activity with heart rate, calories and distance.

The app is in English and Czech, following the watch's language.

> **Status:** in testing, not yet in the Connect IQ Store. Until it is, install it by copying
> a file to the watch (see [Install](#install)).

## Features

- **Scoring with buttons:** UP = point for team A, DOWN = point for team B, BACK = undo.
- **Serve tracking:** shows which team serves and which player, rotating players automatically.
- **Side changes:** vibrates and shows an alert every N points (separate interval for the
  tiebreak), and optionally after each set.
- **Presets:** Beach standard (best of 3, 21/21/15), best of 5 to 15, best of 3 to 15/15/11,
  one set to 21, free play. Every rule can also be set by hand.
- **Mistake-proof set and match end:** the end of a set has to be confirmed, and BACK undoes
  the winning point, even from the match summary.
- **Live stats** (START during a match): time of day, set scores and durations, match and set
  time, distance, calories, heart rate.
- **Team colours** for the score boxes, a vibration toggle, optional GPS. Touch input is
  disabled during a match, so sweat and sand don't trigger anything.
- **High-contrast colours** that stay readable on the memory-in-pixel (MIP) screens in sunlight.
- **Garmin Connect:** charts of both teams' scores, one lap per set and the final result in the
  activity summary. These fields only appear for apps installed from the Connect IQ Store.

## Supported watches

| Family | Models |
|---|---|
| fēnix | 7S, 7, 7X, 8 (43 mm, 47 mm), 8 Pro 47 mm, 8 Solar 51 mm |
| epix | epix (Gen 2), epix Pro (Gen 2) 42 / 47 / 51 mm |
| Forerunner | 965 |
| Venu | Venu 4 (41 mm, 45 mm) |
| vívoactive | vívoactive 3 (all variants), vívoactive 5 |

## Controls

| Button | During a match | On the set/match-end screen |
|---|---|---|
| UP | point for team A | confirm |
| DOWN | point for team B | confirm |
| START | live stats | confirm |
| BACK | undo last point (at 0:0: leave the match) | undo the winning point |
| Hold UP | match menu: adjust serve, vibration, end match, new match | |

On the match summary, START saves the activity and BACK reopens the match.
In the settings list, UP/DOWN scroll, START changes a value, and BACK leaves the app.

## Install

Until the app is in the Connect IQ Store, install it by copying it to the watch over USB:

1. Get the `.prg` file built for your watch model (build it yourself, see below).
2. Connect the watch to a computer with its USB cable. On Windows it appears in File Explorer;
   on a Mac use [OpenMTP](https://openmtp.ganeshrvel.com).
3. Copy the `.prg` into the `GARMIN/Apps` folder on the watch and disconnect it.
4. On the watch, press START on the watch face and find **BeachVolleyball** in the list of
   activities and apps.

A step-by-step guide in Czech for the Forerunner 965: [docs/INSTALACE.md](docs/INSTALACE.md).

## Building from source

Requirements:

- the [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/), installed with the SDK Manager;
- a developer key, generated once in VS Code;
- [VS Code](https://code.visualstudio.com/) with the Monkey C extension.

- **Run in the simulator:** open the folder in VS Code, press **F5** and pick a device.
- **Build files to distribute** (Windows PowerShell):

  ```powershell
  powershell -ExecutionPolicy Bypass -File tools\build.ps1 sideload -Device fr965   # .prg for one watch
  powershell -ExecutionPolicy Bypass -File tools\build.ps1 store                    # .iq for the Connect IQ Store
  powershell -ExecutionPolicy Bypass -File tools\build.ps1 beta                     # .iq for a beta upload
  ```

  Device IDs are listed in [manifest.xml](manifest.xml). The release process is described in
  [docs/RELEASE.md](docs/RELEASE.md).
- **Unit tests** (the simulator must be running):

  ```powershell
  $sdk = "$env:APPDATA\Garmin\ConnectIQ\Sdks\<sdk-folder>\bin"
  & "$sdk\monkeyc.bat" -f monkey.jungle -d fenix7s -o bin\test.prg -y <path-to-developer_key> --unit-test
  & "$sdk\monkeydo.bat" bin\test.prg fenix7s /t
  ```

### Project layout

| Path | Contents |
|---|---|
| `source/controller` | match logic (`MatchController`), rules and presets, sensors, FIT recording |
| `source/views`, `source/delegates` | screens and their button handling |
| `source/layout*` | per-screen-size layout constants (240–280 px, 390 px, 416–454 px) |
| `source/tests` | unit tests (only compiled into test builds) |
| `resources`, `resources-ces` | images and English / Czech strings |
| `resources/fit` | how Garmin Connect displays the recorded score fields |
| `tools/build.ps1` | builds sideload, beta and store packages |

## License

[MIT](LICENSE)
