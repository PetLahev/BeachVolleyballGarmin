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

A beta is a real store upload that only your Garmin account can see and install. It's the only
way to check the Garmin Connect fields before the public release.

### Prepare (once)

- **Garmin account:** the same account your watch is paired with in Garmin Connect. The beta
  only shows up for the account that uploaded it.
- **Screenshots:** the upload form asks for at least one. Take them in the simulator (F5 in
  VS Code), with the simulator's own screenshot option or the Windows Snipping Tool
  (Win+Shift+S). Useful ones: the match screen, the set-end banner, the stats page.
- **Short description**, e.g. *"Score keeper for beach volleyball: points with the side buttons,
  serve and side-change tracking, set history, Garmin Connect charts."*

### Build

1. Check `version` in `manifest.xml`. The first beta can use the current version (1.1.0).
   **Every later upload needs a higher version**, because the portal rejects one it has
   already seen.
2. In the VS Code terminal:
   ```powershell
   powershell -ExecutionPolicy Bypass -File tools\build.ps1 beta
   ```
   The result is `bin\release\BeachVolleyball-<version>-beta.iq` (about 1 MB; it contains the
   app for every supported watch). The beta build uses its own app ID (`$BetaAppId` in
   `tools/build.ps1`), so it never collides with the future store app. Keep that ID
   unchanged for all beta uploads.

### Upload

3. Open the upload form at <https://apps.garmin.com/en-US/developer/upload> (the target of the
   "Submit an App" button on <https://developer.garmin.com/connect-iq/submit-an-app>) and sign in.
4. Select the `.iq` file. The portal validates it first; if it complains about the version,
   bump it (step 1) and build again.
5. **Tick the "Beta App" checkbox.** This is what keeps it private. Without it the upload
   goes to Garmin's review and later becomes public.
6. Fill in the form: app name, description, category (sports / fitness), screenshots. For a
   beta these are only seen by you, so short is fine. Submit.

### Install on your watch

7. Delete any copied-in `BeachVolleyball*.prg` from the watch first (USB → `GARMIN\Apps`), so
   you don't have two apps with the same name.
8. Open your developer dashboard (<https://apps-developer.garmin.com>, or the older
   <https://apps.garmin.com/en-US/developer/dashboard>) and open the beta app. A beta is **not
   listed** in the Connect IQ Store, not even for you, so install it from its page:
   - Use the dashboard's **download** button and pick your watch. The app arrives at the next
     sync through the Connect IQ / Garmin Connect phone app.
   - Or open the beta app's page link **on your phone**, signed in with the same Garmin account
     in the Connect IQ app, and install it there. A beta may stay marked as "pending"; that's
     normal.
   - If neither works: copy the app ID from the end of the dashboard URL and open
     `https://apps.garmin.com/en-US/apps/<app-id>` on the phone.

### Test

9. Play a short match, for example with the "1 set 21 pts" preset. On the summary press
   **START** (save).
10. Sync the watch, then open the activity in **Garmin Connect on the web** first (the phone
    app shows fewer Connect IQ fields):
    - Charts: *Team A score*, *Team B score*, *Team A lead*
    - Laps: one lap per set with *Team A* / *Team B* points
    - Summary: *Team A result* / *Team B result*, for example `2 (21, 18, 15)`
11. If the charts are there but labels are missing (or the other way round), check
    `resources/fit/fitcontributions.xml` against the field IDs in `FitRecorder.mc`.

### Updating the beta

Bump the version in all three places: `version` in `manifest.xml`, and `AppVersion` in
`resources/strings/strings.xml` and `resources-ces/strings/strings.xml` (shown on the splash
screen). Then build `beta` again and upload it to the **same beta app** (update, don't create a new one).
The watch gets the new version at the next sync.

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
