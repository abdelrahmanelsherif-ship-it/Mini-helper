# MINI HELPER

One to-do list for Google Classroom and Moodle, with reminders that actually arrive.

## Install on your phone
1. Open this repository on GitHub, tap **Releases** (right side, or under the Code tab).
2. Open the newest release and tap **MINI-HELPER.apk** to download it.
3. Open the downloaded file. If Android asks, allow "Install unknown apps" for your browser.

The first build takes about 10 minutes after you upload the project. Check progress in the **Actions** tab.
If the build shows a red cross, open it and send the error text to get it fixed.

## Connect Moodle (works right away)
Moodle, then Calendar, then Import or export calendars, then Export calendar. Copy the URL, open MINI HELPER, tap the settings icon, and paste it.

## Connect Google Classroom (one-time setup)
1. Go to console.cloud.google.com and create a project.
2. Enable **Google Classroom API**.
3. OAuth consent screen: choose External, then add your Gmail (and classmates') under **Test users**.
4. Credentials, then Create credentials, then **OAuth client ID**, type **Android**.
   - Package name: `com.minihelper.mini_helper`
   - SHA-1: `FA:C4:F4:12:15:3D:4C:B9:72:73:00:9F:71:55:4C:21:F6:2E:18:31`
5. In the app, tap **Connect Google account**.

## Battery tip
On Samsung, Xiaomi, Oppo and similar phones, set MINI HELPER to **Unrestricted** battery use so background checks are not delayed.

## For developers
CI creates the Android wrapper, applies `tool/patch_android.py`, signs with `keystore/debug.keystore`, and publishes the APK as a GitHub Release. The keystore is a public debug key. Do not reuse it for apps you publish on Google Play.
