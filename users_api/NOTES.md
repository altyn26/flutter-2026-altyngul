#Practice 11 - NOTES

## GET /users
- Status: 200 OK, Content-Type: application/json; charset=utf-8
- 10 users (a JSON array)
- Nested objects: address, company. Nested twice: address.geo
- No null fields in the real data; website is treated as optional (String?)

### User
| field    | JSON type | Dart type                           | nullable? |
|----------|-----------|-------------------------------------|-----------|
| id       | number    | int                                 | no        |
| name     | string    | String                              | no        |
| username | string    | String                              | no        |
| email    | string    | String                              | no        |
| address  | object    | Address                             | no        |
| phone    | string    | String                              | no        |
| website  | string    | String?                             | yes (treated as optional) |
| company  | object    | ({String name, String catchPhrase}) | no        |

### Address
| field   | JSON type | Dart type | nullable? |
|---------|-----------|-----------|-----------|
| street  | string    | String    | no        |
| suite   | string    | String    | no        |
| city    | string    | String    | no        |
| zipcode | string    | String    | no        |
| geo     | object    | Geo       | no        |

### Geo
| field | JSON type | Dart type             | nullable? |
|-------|-----------|-----------------------|-----------|
| lat   | string    | double (double.parse) | no        |
| lng   | string    | double (double.parse) | no        |

### Company
| field       | JSON type | Dart type      | nullable? |
|-------------|-----------|----------------|-----------|
| name        | string    | String         | no        |
| catchPhrase | string    | String         | no        |
| bs          | string    | — (not stored) | no        |

## Statuses
- GET /users/999 → 404 Not Found, body: `{}`
- POST /users (Content-Type: application/json) → 201 Created; the server returns what I sent plus `"id": 11`
- With a typo in Content-Type the server still answers 201, but ignores the body and returns only `{"id": 11}`
- GET /users?id=3 → 200 OK, a list of one user `[ {...} ]`, not an object

## No-network timings
- Airplane mode → Offline view after: ~0.4 s
- Wi-Fi without internet → Offline view after:21 s (the OS connect timeout) — without .timeout() the spinner would spin for 21 s

## grep "package:http"
- api_client.dart, user_repository.dart — the network layer
- main.dart — the composition root: the only place that creates http.Client() (as the brief requires); no screen or model imports http


## Caret and pubspec.lock
- pubspec.yaml says http: ^1.6.0; pub resolved it to exactly 1.6.0 (see pubspec.lock).
- ^1.6.0 accepts >=1.6.0 <2.0.0: 1.6.1, 1.7.0, 1.9.9 would all be fine.
- It refuses 1.5.x and older (below the minimum I tested against) and 2.0.0+ (a new major version may break the API).
- pubspec.lock is committed for an app so that every machine and every CI build gets exactly the same versions as mine; libraries do not commit it because their users resolve their own versions.

- Experiment: I changed http: ^1.6.0 to http: 1.6.0 (no caret) and ran flutter pub get and flutter pub outdated. Nothing changed in the table, because 1.6.0 is already the latest http. The difference would appear when 1.6.1 is released: ^1.6.0 would accept it, but the pinned 1.6.0 would block it. I restored the caret.

## pub outdated
- cupertino_icons is locked at 1.0.9, and 2.0.0 is available (Resolvable and Latest columns). I did not upgrade it because my constraint ^1.0.8 does not allow a new major version, and a major version can have breaking changes. Upgrading would mean editing pubspec.yaml by hand (or running flutter pub upgrade --major-versions) and checking the changelog first. The app barely uses it, so there is no reason to risk it now.
- Other packages in the list (meta, hooks, objective_c, ...) are transitive: I did not choose them, and they can be upgraded safely with flutter pub upgrade, because their constraints already allow it.

## Package verdicts
1. shared_preferences 2.5.6: verified publisher flutter.dev (Flutter Favorite),released 49 days ago, all six platforms (Android, iOS, Linux, macOS, web, Windows), 160 pub points, BSD-3-Clause, depends only on Flutter and its own per-platform implementation packages.

2. flutter_secure_storage 11.2.0: verified publisher steenbakker.dev, released 2 months ago, all six platforms (Android, iOS, macOS, Windows, Linux, web), 160 pub points, BSD-3-Clause, depends only on Flutter, meta and its own per-platform implementation packages.

3. path_provider 2.1.6: verified publisher flutter.dev, released 5 months ago, five platforms (Android, iOS, Linux, macOS, Windows; no web), 160 pub points, BSD-3-Clause, depends only on Flutter and its own per-platform implementation packages.

4. image_picker 1.2.4: verified publisher flutter.dev, released 49 days ago, all six platforms (Android, iOS, Linux, macOS, web, Windows; camera on desktop needs a custom delegate), 160 pub points, Apache-2.0 and BSD-3-Clause, depends on Flutter and its own per-platform implementation packages. README notes that photos taken with the camera are saved only in a temporary cache, so I 
must copy them to a permanent location myself.

5. permission_handler 13.0.2: verified publisher baseflow.com (a third-party company, not flutter.dev), released 2 months ago, four platforms (Android, iOS, web, Windows; no Linux/macOS), 160 pub points, MIT, depends on Flutter, meta and its own per-platform implementation packages. README warns that on iOS a missing Info.plist entry kills the app as soon as the permission is checked, and that on Android status never returns permanentlyDenied, only request() does.

6. url_launcher 6.3.3: verified publisher flutter.dev, released 52 days ago, all six platforms (Android, iOS, Linux, macOS, web, Windows), 160 pub points, BSD-3-Clause, depends on Flutter and its own per-platform implementation packages. README says canLaunchUrl can return false even when launchUrl would work, so I call launchUrl directly and check the returned bool.


## Level 2: why read settings in main()
- I read darkMode and cityFilter in main() before runApp, so the first frame already has the right theme.

## Where the token lives
- prefs.setString('token', ...) would store it in a plain, unencrypted file inside the app's data folder (an XML file on Android, a plist on iOS). Anyone with a backup, a rooted/jailbroken phone or a debug cable can read it. flutter_secure_storage uses the Keychain (iOS) and encrypted storage with a key in the Android Keystore, so the file alone is useless.
- Surprise 1 (iOS): Keychain items can survive deleting the app, so after a reinstall the old token may still be there.
- Surprise 2 (Android): Android auto backup can restore the encrypted data onto a device without the key, which throws "Failed to unwrap key"; the fix is android:allowBackup="false".
- Verified in DevTools → Network: the users request carries "Authorization: Bearer tok_...", and it disappears after Sign out.

## Level 4: Documents vs Temporary
- The cache file lives in getApplicationDocumentsDirectory(), because Documents is meant to keep data until the user deletes the app; Temporary may be cleared by the OS at any time.
- Offline logic: on NoConnectionException the repository returns the saved list with fromCache = true; if there is no saved file it rethrows, so the user sees the honest Offline screen and not an empty list.
- Verified on the Android emulator: loaded the list online, turned on airplane mode, killed the app, reopened it: the ten users appear immediately with the "Saved data · no connection" banner. Retry in airplane mode keeps the banner; with the network back, Retry removes it.
- On the slow emulator the first request hit the 10 s timeout, which is mapped to NoConnectionException and showed the Offline screen, as designed.

## Level 5: permissions
- iOS (not tested, no Mac): the system dialog appears only once. After one "Don't Allow" permission_handler reports permanentlyDenied and the only way back is openAppSettings(). The fourth Photos state is called limited (the user shared only selected photos).
- launchUrl(Uri.parse('kbtu.edu.kz')) without a scheme returned false and nothing opened; with https:// the browser opens. I check the bool and show "No app can open this".
- The camera photo is copied to Documents/avatar.jpg because image_picker keeps camera photos only in a temporary cache; the path is stored in shared_preferences, so the photo survives a restart.

## Practice 13 — Level 2
Against the old UsersModel that built its own repository inside, the first line
of the "NoConnection sets error" test I cannot write is the arrange step: there is
no way to hand the model a FakeUserRepository(fail: true), so the only way to get
a NoConnectionException would be to really turn off the network.

## Practice 13 — Level 4
A widget, unlike a _buildX() method, can be const, has its own rebuild scope
(and its own Element), shows up by name in DevTools, and can be pumped in a test on its own.
UsersScreen has no filter row: the city filter lives in Settings, so the extracted
parts are UsersAppBar, OfflineBanner, EmptyView, UsersBody and the error views.

## Practice 13 — Level 5: reading a trace

Run: `flutter run -d chrome`, FakeUserRepository returning user 1 with `"lat": -37.3159`
(a number instead of a string).

```
DartError: TypeError: -37.3159: type 'double' is not a subtype of type 'String'
dart-sdk/lib/_internal/js_dev_runtime/private/ddc_runtime/errors.dart 274:3  throw_
dart-sdk/lib/_internal/js_shared/lib/rti.dart 1717:3                         _asString
package:users_api/features/users/user.dart 11:35                             fromJson
package:users_api/features/users/user.dart 39:14                             fromJson
package:users_api/features/users/user.dart 100:24                            fromJson
package:users_api/features/users/fake_user_repository.dart 77:26             <fn>
dart-sdk/lib/_internal/js_dev_runtime/patch/async_patch.dart 618:19          <fn>
... (async plumbing of the SDK)
package:users_api/features/users/fake_user_repository.dart 71:3              <fn>
...
dart-sdk/lib/_internal/js_dev_runtime/private/isolate_helper.dart 47:11      internalCallback
```

1. **Message:** `TypeError: -37.3159: type 'double' is not a subtype of type 'String'`
   — the code claimed a value is a String; the value `-37.3159` is a double.

2. **My first frame:** `package:users_api/features/users/user.dart 11:35  fromJson`
   — the first two frames are inside dart-sdk (`throw_`, `_asString`), so I skip them.
   Line 11 is `lat: double.parse(json['lat'] as String)` in **Geo.fromJson**;
   column 35 points at the `as String` cast.

3. **The path (read down):**
   - `user.dart 11:35` — Geo.fromJson (the cast of `lat`)
   - `user.dart 39:14` — Address.fromJson (`geo: Geo.fromJson(...)`)
   - `user.dart 100:24` — User.fromJson (`address: Address.fromJson(...)`)
   - `fake_user_repository.dart 77:26` — FakeUserRepository.getAll
   - then SDK async frames (`async_patch.dart`, `future_impl.dart`), and above them
     `fake_user_repository.dart 71:3` — the `await _wait()` that resumed getAll.
   On the web (DDC) the async gap is shown as SDK plumbing instead of
   `<asynchronous suspension>`, so the caller `UsersModel.load` does not appear;
   on the Dart VM (`flutter run -d windows`) it would be
   `<asynchronous suspension>` followed by `UsersModel.load`.

4. **The data that went in:** user 1 (Leanne Graham), field `address.geo.lat`,
   value `-37.3159` as a JSON number instead of the string `"-37.3159"`.

5. **What the user saw:** not a crash but "No users here" — a lie.
   UsersModel.load catches only ApiException, so the TypeError went past it:
   `error` stayed null, `items` stayed empty, and the screen showed the empty state.

**Why #0 is the right place to throw and the wrong place to fix:**
Geo.fromJson is where the claim "lat is a String" is checked, so that is where it must
fail loudly; but Geo cannot know that the server broke the contract or what the user
should see. The repository is the border with the outside world, so it maps the
TypeError to `BadResponseException` and the screen shows the generic error instead of
a crash or a false "No users here".

# Practice 14 - NOTES

## Level 1: version 1.0.0+1
- `1.0.0` — version name (Android `versionName`, iOS `CFBundleShortVersionString`).
  For people: shown in the store and on the About screen. MAJOR.minor.patch —
  changes when users should notice.
- `+1` — build number (Android `versionCode`, iOS `CFBundleVersion`).
  For the store: must be greater than the last upload, so it changes on **every** upload.
- Both are read from pubspec through `flutter.versionCode` / `flutter.versionName`;
  never typed in Gradle.
- Broke it on purpose: `versionCode = 1` in Gradle + pubspec `1.0.1+3` → About still
  showed `1.0.1 (1)`. That is the third-upload rejection: the store sees build 1 again.

## Level 2: signing key
- Keystore: `C:\Users\baisu\upload-keystore.jks` (outside the project folder)
- Backup: Telegram Saved Messages (password stored separately)
- `android/key.properties` is ignored: `git check-ignore -v android/key.properties`
  → `android/.gitignore:12:key.properties`

### Proof that the release is signed with my key
`keytool -printcert -jarfile app-release.apk` prints "Not a signed jar file":
with minSdk ≥ 24 the APK is signed only with the v2 scheme, and keytool reads
only v1 (JAR) signatures. Checked with apksigner instead:

    apksigner verify --print-certs -v app-release.apk
    Verifies
    Verified using v1 scheme (JAR signing): false
    Verified using v2 scheme (APK Signature Scheme v2): true
    Number of signers: 1
    V2 Signer: certificate DN: CN=Altyngul Baisultanova, OU=Student, O=KBTU, L=Almaty, ST=Almaty, C=KZ
    V2 Signer: certificate SHA-256 digest: e6cfe223981a2c96837907d9391819c7a65067aa196b5ac5e9abfc76fd8f0041

### If the key and applicationId had been committed
- Anyone could build an APK with `kz.altyngul.users`, sign it with my key and
  Android would install it as an **update** to my app — with their code, and
  access to my app's data on that phone.
- With **Play App Signing** my key is only the *upload* key: Google holds the
  real signing key. I would request an upload-key reset in Play Console, make a
  new keystore and continue — users notice nothing. Without it the signing key
  cannot be changed: the only way out is a new applicationId, i.e. a new app.

### Scrubbing a file from git history
Deleting it in a new commit is not enough — it stays in history:

    git filter-repo --path android/key.properties --invert-paths
    git push --force

(or BFG: `bfg --delete-files key.properties`). Then treat the old key as burned.

## Level 3: environments
- `Env` in `lib/core/env.dart` is the only place that calls `fromEnvironment`
  (`git grep -n fromEnvironment -- lib/` prints only env.dart).
- `USE_FAKES=true` + airplane mode: 2 fake users, no network at all.
- `ENV=staging API_HOST=example.invalid`: About shows both; the list shows cached
  data with the "Saved data · no connection" banner (Practice 12 cache) instead of
  an empty Offline view, because the users were cached by an earlier run.

### Why the developer host switch can't use fromEnvironment
`fromEnvironment` is a `const`: the value is baked in when the build runs, one value
per build. A tester changing it at runtime needs a variable stored on the phone —
`shared_preferences`, read in `main.dart` on the next start.

### Why it must never be visible in a release build
It lets anyone point the app at any server: a user could break the app or send their
data (with the auth token) to a host they don't control. `if (kDebugMode)` is a
compile-time const, so in release the tile and the prefs read are removed entirely.

## Level 4: icon, splash, name
- Icon: `assets/icon/icon.png` (1024², no alpha) + adaptive foreground on `#3F51B5`;
  splash `#3F51B5` with `splash12.png` for Android 12+ (icon inside the 768 circle).
- Display name: `android:label="Users"`, `CFBundleDisplayName` = `Users`.
- Found while generating the splash: `ios/Runner/Info.plist` was truncated at line 31
  (since Practice 12, when the camera usage strings were added) — invalid XML, an
  iOS build would have failed. Restored the full file with both usage strings.
- Removed INTERNET from the main manifest: a **debug** run still loaded the list
  (the debug manifest declares INTERNET for you); a **release** run showed
  "No connection" instantly, even with Wi-Fi on. Put the line back.
- Installing the release over the debug build failed: "signatures do not match" —
  Android refuses an update signed with a different key.

## Level 5: release

    flutter build apk --release --split-per-abi --obfuscate \
      --split-debug-info=build/symbols --dart-define-from-file=env/prod.json

| build | size |
|---|---|
| `flutter build apk --debug` (app-debug.apk) | 94 MB |
| release, arm64-v8a (split, obfuscated) | 18 MB |
| `flutter build appbundle` (app-release.aab, every ABI) | 50 MB |

Debug carries the Dart VM, the JIT compiler and debugging tools; release is compiled
ahead of time to native code for one CPU architecture — ~5× smaller.

About shows `1.0.1 (4002)` on x86_64 (and `(2002)` on arm64), not `(2)`: with
`--split-per-abi` Flutter adds 1000 × ABI number to versionCode so the store can
tell the APKs apart.

### Symbols
Archived per build in `releases/1.0.1+2/` (gitignored), together with the APKs and
the AAB. Without them a crash log from an obfuscated release is only addresses:

    #00 abs 0000007a3f2c1e4c _kDartIsolateSnapshotInstructions+0x1a2b4c

With the symbols from the **same** build it turns back into files and lines:

    flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols

### App Bundle
Dropping `app-release.aab` onto the emulator only copied it as a file ("File Copy"),
while the APK opened the "APK Installer". An AAB is for Google Play, which builds a
per-device APK from it; testers and the defence need the APK.