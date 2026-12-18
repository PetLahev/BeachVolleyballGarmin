# Releasing and testing

All builds come from one script. In the VS Code terminal (PowerShell), from the project root:

```powershell
powershell -ExecutionPolicy Bypass -File tools\build.ps1 sideload -Device fr965   # .prg for one watch (testers)
powershell -ExecutionPolicy Bypass -File tools\build.ps1 beta                     # .iq for a Beta App upload
powershell -ExecutionPolicy Bypass -File tools\build.ps1 store                    # .iq for the real store release
```

Output goes to `bin\release\`. The script uses the SDK selected in the SDK Manager and the
developer key at `%USERPROFILE%\Garmin SDK Manager\developer_key` (override with `-Key` or the
`CIQ_DEVELOPER_KEY` environment variable).

> **Back up the developer key.** Store and beta uploads must always be signed with the same
> key. If it's lost, the app can't be updated any more.

## Which build for what

| Goal | Build | Score fields in Garmin Connect? |
|---|---|---|
| Your own quick test on the watch | `sideload` | No (data is in the FIT file, but not displayed) |
| Check that the Garmin Connect fields work | `beta` (upload as Beta App) | Yes |
| Friends testing before the release | `sideload` + [INSTALACE.md](INSTALACE.md) | No |
| Public release | `store` | Yes |

Garmin Connect only shows Connect IQ fields for apps installed from the Connect IQ Store. It
reads their labels from `resources/fit/fitcontributions.xml` in the uploaded package. Beta
apps count as store apps, but **a beta is only visible to your own Garmin account**, so friends
can't install it. They have to sideload.

## 0. Optional: preview the fields without uploading

The SDK's Monkey Graph tool shows how the charts will look in Garmin Connect:

1. Record a short match with a sideloaded build, then connect the watch over USB and copy the
   newest `.fit` file from `GARMIN\Activity`.
2. Build the package: `tools\build.ps1 store`.
3. Run `monkeygraph.bat` from the SDK `bin` folder and open the `.iq` and the `.fit` file.

## 1. Beta release (check that the fields are populated)

1. Bump `version` in `manifest.xml` if this version was uploaded before (the portal rejects a
   version it has already seen).
2. `powershell -ExecutionPolicy Bypass -File tools\build.ps1 beta`
   - The beta build uses its own app ID (`$BetaAppId` in `tools/build.ps1`), so it never
     collides with the future store app. Keep that ID unchanged for all beta uploads.
3. Open the Connect IQ developer portal (<https://apps.garmin.com/developer/>), sign in with
   your Garmin account and upload `bin\release\BeachVolleyball-<version>-beta.iq`.
   **Tick "Beta App"** and fill in the required listing fields.
4. Delete the sideloaded `BeachVolleyball*.prg` from your watch (`GARMIN\Apps` over USB), so you
   don't end up with two apps of the same name.
5. Install the beta on the watch: it shows up among your uploaded apps in the Connect IQ Store,
   but only when you are signed in with the same Garmin account.
6. Play a short match. On the summary press START (save), then sync the watch.
7. Check the activity in **Garmin Connect on the web** first (the phone app shows fewer
   Connect IQ fields):
   - Charts: *Team A score*, *Team B score*, *Team A lead*
   - Laps: one lap per set with *Team A* / *Team B* points
   - Summary: *Team A result* / *Team B result*, for example `2 (21, 18, 15)`

For an updated beta, bump the version, build `beta` again and upload it to the same beta app.

## 2. Testing with friends (sideload)

1. `powershell -ExecutionPolicy Bypass -File tools\build.ps1 sideload -Device fr965`
   (use another device ID from `manifest.xml` for other watches, e.g. `fenix7s`, `vivoactive5`).
2. Send them `bin\release\BeachVolleyball-fr965.prg` together with
   [INSTALACE.md](INSTALACE.md) (Czech installation guide).
   The repository is private, so a GitHub link only works for people added as collaborators.
3. If the app crashes on their watch, ask for `GARMIN\Apps\LOGS\CIQ_LOG.YML` (see the guide).

## 3. Store release

1. Bump `version` in `manifest.xml`.
2. `powershell -ExecutionPolicy Bypass -File tools\build.ps1 store`
3. Upload `bin\release\BeachVolleyball-<version>.iq` on the developer portal **without** the
   "Beta App" checkbox and complete the listing. The app goes through Garmin's review before it
   appears in the store.
