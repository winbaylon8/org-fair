# Unit 8 Assignment — written answers

Winbealle Baylon, BSIT 3B. Copy these into the docx.
Items marked **YOURS** need something only you can see or do.

---

## Part A

**A5 (2 points) — screenshot of `git status` showing `cms.json` is not committed.**

`git check-ignore -v cms.json` reports the rule that hides it:

```
.gitignore:50:cms.json	cms.json
```

`git status` lists no `cms.json`, because `.gitignore` excludes it along with
`android/key.properties` and `*.jks`.

**YOURS:** take the screenshot of your own terminal after running `git status`
in the project folder.

---

## Part B

**B1 (3 points) — What does `build/web/version.json` contain, and which screen reads it?**

After `flutter build web --release --dart-define-from-file=cms.json`, the file
contains:

```json
{"app_name":"org_fair","version":"1.1.0","build_number":"2","package_name":"org_fair"}
```

It is the `version:` line from `pubspec.yaml` written out as JSON at build
time: `1.1.0+2` becomes `"version":"1.1.0"` and `"build_number":"2"`.

The **About screen** reads it. `VersionTile` in `lib/screens/about_screen.dart`
calls `PackageInfo.fromPlatform()`; on Android that reads the APK's own
manifest, but on the web there is no package manifest, so `package_info_plus`
fetches `version.json` over HTTP instead. That is why the tile shows
"Version 1.1.0 (build 2)" on the live site without any extra code.

**B3 (4 points) — Problems opening the live site on a phone, and how you fixed them.**

The site is live at https://winbaylon8.github.io/org-fair/ and What's On loads
the Contentful events correctly, so none of the CORS or mixed-content problems
below actually occurred.

**One problem did happen, in CI rather than in the browser.** The first three
workflow runs all failed. `subosito/flutter-action` with `channel: stable`
installed Flutter **3.50.3**, while this project was written on **3.47.7**. In
3.50, `package:flutter/material.dart` is deprecated in favour of
`package:material_ui/material_ui.dart`, so `flutter analyze` reported an info
on every file and exited non-zero: 18 issues in this project, 7 in the
exercise. Nothing was wrong with the code. The fix was to pin
`flutter-version: '3.47.7'` in both workflows so the build no longer floats on
whichever Flutter is newest that day. CI went green immediately afterwards.

A second, expected failure followed: the deploy job built and tested fine but
could not publish, with `Failed to create deployment (status: 404) ... Ensure
GitHub Pages has been enabled`. That was simply Settings > Pages > Source not
yet set to GitHub Actions. Setting it and re-running the workflow published the
site.

Things that did **not** go wrong here, but are worth knowing:

- DevTools > Console showing a CORS error means Contentful has not been told to
  trust `https://<user>.github.io`. For Contentful's Content Delivery API this
  is normally not a problem (the CDA sends `Access-Control-Allow-Origin: *`),
  so a CORS error here more likely points at a wrong space id or token.
- An `https://` page cannot call an `http://` CMS — the browser blocks it as
  mixed content. `cdn.contentful.com` is https, so this does not bite here.
- A blank page with a 404 for `main.dart.js` means the `--base-href` does not
  match the repository name.

**B4 (4 points) — Content without a release: why did the live site change?**

Because the events are not in the app. The build output contains only the code
that *asks* for events; the events themselves sit in Contentful and are fetched
over HTTP every time the app starts. Cancelling an event or editing a venue
changes what `cdn.contentful.com` returns, so the next load of the same,
unchanged JavaScript shows the new data. Code lives in the deployment; content
lives in the CMS. Only a change to the code needs a rebuild and a redeploy.

**YOURS** — the before and after screenshots, and the actual edits in Contentful
(cancel one event, change another's venue). The delivery token is read-only, so
these have to be done in the Contentful web UI.

**B5 (4 points) — Searching `build/web/main.dart.js` for the CMS address and token.**

Both are there. Searching the release bundle finds one match for the space id,
one for the delivery token, and one for `cdn.contentful.com`:

```bash
grep -c "<space id>"      build/web/main.dart.js   # 1
grep -c "<delivery token>" build/web/main.dart.js  # 1
grep -c "cdn.contentful.com" build/web/main.dart.js # 1
```

This is expected. `--dart-define` values are compiled *into* the program, so
anything the app needs at runtime ends up in a file the browser downloads.
There is no way to hide it: the browser has to be able to read it to run it.

That is acceptable **only** because the token is a read-only Content Delivery
token for published entries. The worst a stranger can do with it is read the
same public event list the app already shows anyone. A Content Management
token would be a different matter — it can create, edit and delete entries, so
putting one in the bundle would hand anyone who views source the ability to
rewrite the fair's schedule. The rule of thumb: if the value would let someone
*change* something, or costs money per call, it cannot live in client code; it
needs a server of your own that holds the key and that the app calls instead.

---

## Part C

**(8 points) — CI catches a bug.**

Done on https://github.com/winbaylon8/org-fair, **pull request #1**.

| Step | Result |
|---|---|
| Branch `fix-cancelled-label`, chip changed to "Canceled", PR opened | CI run #4 **failed** in 1m0s |
| What failed | `flutter analyze` passed, **`flutter test` failed**, `flutter build web` was skipped |
| Which test | `TODO 9: cancelled events are marked`, in `test/events_test.dart` |
| Fixed on the same branch, pushed | CI run #5 **passed** in 1m30s |
| Merged into main | CI #6 and Deploy #5 both **passed**, and the deploy started on its own |

Nobody triggered that last deployment. `deploy.yml` has
`push: branches: [main]`, so the merge commit started it, it rebuilt the site
and republished it to GitHub Pages without a human step.

Screenshots: `CC207B-Screenshots/Unit-8-Assignment/part-c-ci/`.

Why it failed, in one line: the chip and the test have to agree.

- `lib/widgets/event_tile.dart:61` renders `const Chip(label: Text('Cancelled'))`
- `test/events_test.dart:166` asserts `expect(find.text('Cancelled'), findsOneWidget)`

This is what CI is for. The change was perfectly valid Dart, it compiled, and
`flutter analyze` was happy with it — nothing but the test knew it was wrong.
Without CI it would have reached main and the live site unnoticed.

**(4 points) — Is `deploy.yml` continuous delivery or continuous deployment?**

It is continuous **deployment**. The trigger is `push: branches: [main]`, and
the `deploy` job runs straight after `build` with nothing in between — a commit
that lands on `main` and passes `flutter test` is live on GitHub Pages a few
minutes later, with no human pressing anything.

To make it continuous **delivery** instead, I would put a gate in front of the
deploy job so that every build is *ready* to release but a person chooses when.
The simplest way with GitHub Actions is a protected environment: the `deploy`
job already declares `environment: name: github-pages`, so adding a **required
reviewer** to that environment under Settings > Environments makes the job wait
for an approval before it publishes. Removing `push:` and leaving only
`workflow_dispatch:` would do it too, though more bluntly — then nothing deploys
until someone runs the workflow by hand.

---

## Part D

**D1 (3 points) — the keystore, and a screenshot of the passwords.**

**YOURS.** Run, outside the project folder:

```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Pick the passwords yourself and write them down. I have deliberately not
created the keystore or chosen passwords for you — they are yours, and the
assignment asks for a screenshot of them.

**D4 (3 points) — Why must every update be signed with the same key?**

Android identifies an app by its package name *and* the certificate that signed
it. The signature is how the phone knows that the new APK came from whoever
shipped the one already installed — without it, anybody could publish an
"update" to someone else's app. So an update signed with a different key is not
treated as an update at all: the installer refuses it with a signature mismatch,
and the only way to install it is to uninstall the old app first, which wipes
its data.

Losing `upload-keystore.jks`:

- **With Play App Signing** it is survivable. Google holds the real *app
  signing* key and re-signs every upload; your keystore is only the *upload*
  key. You contact Play support, prove who you are, and register a new upload
  key. Users notice nothing.
- **Without it** — a self-signed app distributed as an APK, which is what this
  assignment builds — it is final. There is no authority holding a copy. You
  can never ship an update that existing installs will accept. The app has to
  be republished under a new package name, and every user has to uninstall and
  reinstall, losing their data.

That is why the keystore belongs outside the project folder, out of Git, and
backed up somewhere you will still have in two years.

---

## Evidence URLs

| Field | Value |
|---|---|
| GitHub repository | https://github.com/winbaylon8/org-fair |
| Deployed Web App URL | https://winbaylon8.github.io/org-fair/ |
