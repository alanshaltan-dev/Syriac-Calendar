# Syriac Orthodox Calendar 2027 – Android & iPhone app

One Flutter codebase that builds both the Android (Google Play) and iPhone (App Store) apps.
All content comes from the printed *2027 Calendar of the Syriac Orthodox Church of Antioch in the USA*
("Fishers of Men – The Apostles and Their Mission").

## What's in the app

| Tab | Contents |
|---|---|
| **Today** | Today's date, apostle of the month, feasts and saints, the three scripture readings, fasting status, holidays, and the next feasts coming up. Swipe or tap to move day by day. |
| **Calendar** | Month-by-month grid (swipe between months) with dots for feasts, fasting days and readings. Tap any day for full details. |
| **Sunday playlists** | Every Sunday page has the playlist in a video player under the readings, with with previous / next / full-screen buttons; videos play one after another. "Open the full playlist" shows the list of videos, still inside the app. On weekdays, Today shows next Sunday's playlist. Calendar marks those Sundays with a red ▶. |
| **Feasts** | The five fasts of the year, then every feast and commemoration, grouped by month, with search. |
| **Playlists** | Every Sunday's YouTube playlist, grouped by church season (Great Lent, Easter & Pentecost, the Middle Sundays…), with "This Sunday" at the top and search. Tapping one opens that Sunday with its player. |
| **More** | Emergency Phone Numbers (70 Bible verses for life's situations, with search), cover art, the 12 apostle icons, both Archdioceses with tap-to-call / email / map / website, 2028 key dates, credits. |

All the calendar data is in **`assets/calendar_2027.json`**. To make the 2028 app, replace that file
(and the icons) and bump the version in `pubspec.yaml`; no code changes needed.

## One-time setup

1. Install Flutter: https://docs.flutter.dev/get-started/install
2. In this folder, generate the Android and iOS platform folders:
   ```
   flutter create --org org.syriacorthodox --project-name syriac_calendar --platforms android,ios .
   flutter pub get
   dart run flutter_launcher_icons
   ```
   (`--org` sets the app ID, e.g. `org.syriacorthodox.syriac_calendar`. Choose it carefully; it can't change after publishing.)
3. Set the display name:
   - Android: `android/app/src/main/AndroidManifest.xml` → `android:label="Syriac Calendar"`
   - iOS: `ios/Runner/Info.plist` → `CFBundleDisplayName` = `Syriac Calendar`
4. Let Android release builds reach the internet (needed for the Sunday playlists). In
   `android/app/src/main/AndroidManifest.xml`, add this line just above `<application`:
   ```
   <uses-permission android:name="android.permission.INTERNET"/>
   ```
   iPhone needs nothing extra.
   If a video says it can't be played here, its owner has turned off embedding: in YouTube Studio
   → the video → Show more → "Allow embedding".
5. Run on a phone or emulator: `flutter run`
6. Run the data checks: `flutter test`

## Building for the stores

**Android (Google Play)**
```
flutter build appbundle --release
```
Upload `build/app/outputs/bundle/release/app-release.aab` in Play Console. You must sign it with an
upload key first: https://docs.flutter.dev/deployment/android

**iPhone (App Store)** (needs a Mac with Xcode, or a cloud build service such as Codemagic)
```
flutter build ipa --release
```
Upload with Xcode's Organizer or the Transporter app. Guide: https://docs.flutter.dev/deployment/ios

## Notes on the content

- Sunday playlists: 50 of 52 Sundays have one. Palm Sunday (Apr 25) and Easter (May 2) have none yet:
  add the playlist id as `"playlist": "PL…"` on those days in `assets/calendar_2027.json`.

- Fasting days follow the fish symbol printed in the calendar, plus the full spans of the Fast of
  Nineveh, Great Lent, the Apostles' Fast, the Virgin Mary's Fast and the Christmas Fast.
- English text only for now. The Arabic and Syriac commemoration lists at the foot of each month can be
  added as extra fields in the JSON.
- One reference was corrected from the print: "Ephesians:22–33" → **Ephesians 5:22–33**.
- One printed reading looks like a typo and is kept as printed: Feb 21 "Romans 28:39 & 9:1-5"
  (probably Romans 8:28-39). Please confirm.
- Icons: © All rights reserved; written permission is required for any reproduction or use.
