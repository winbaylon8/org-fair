# CICT Org Fair

**Live web app:** https://winbaylon8.github.io/org-fair/

**Repository:** https://github.com/winbaylon8/org-fair

CC 207B Unit 8 Assignment — CICT Org Fair App, part 4: releasing the app.
Winbealle Baylon, BSIT 3B.

Version `1.1.0+2`. The About screen shows it, read from `pubspec.yaml`
(on the web, from `build/web/version.json`).

## Running it

The CMS values are not in the repository. Copy the example file and fill it in:

```bash
cp cms.example.json cms.json
flutter run -d chrome --dart-define-from-file=cms.json
```

`cms.json`, `android/key.properties` and any `*.jks` keystore are in
`.gitignore` and must never be committed.

## Building

```bash
flutter build web --release --dart-define-from-file=cms.json
flutter build apk --release --dart-define-from-file=cms.json
```

## Workflows

| File | What it does |
|---|---|
| `.github/workflows/ci.yml` | On every pull request and push to `main`: `flutter analyze`, `flutter test`, `flutter build web` |
| `.github/workflows/deploy.yml` | On every push to `main` (and by hand): test, build with the release base href and the CMS values, publish to GitHub Pages |

Repository settings the workflows need:

- Settings > Pages > Source: **GitHub Actions**
- Settings > Secrets and variables > Actions
  - Variables: `CMS` = `contentful`, `CMS_SPACE` = the space id
  - Secrets: `CMS_TOKEN` = the read-only Content Delivery token

## Android release signing

The upload keystore lives **outside** the project folder. Create it with:

```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Then copy `android/key.properties.example` to `android/key.properties` and fill
in the passwords. `android/app/build.gradle.kts` reads that file; when it is
absent (a fresh clone, or CI) the release build falls back to the debug keys so
the build still runs.

## Written answers

See [UNIT_8_ANSWERS.md](UNIT_8_ANSWERS.md).
