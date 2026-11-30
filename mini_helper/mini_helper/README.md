# MINI HELPER: setup (Android)

## 1. Create the Flutter project and copy these files in
    flutter create --org com.minihelper --project-name mini_helper mini_helper
    # then copy this folder's lib/ and pubspec.yaml over the new project's
    cd mini_helper && flutter pub get

## 2. android/app/build.gradle(.kts)
- minSdk 21 or higher
- In `compileOptions` add `isCoreLibraryDesugaringEnabled = true` (Kotlin DSL)
  or `coreLibraryDesugaringEnabled true` (Groovy)
- In `dependencies` add
  `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")`

## 3. android/app/src/main/AndroidManifest.xml
Inside <manifest>, above <application>:
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>

Inside <application>:
    <receiver android:exported="false"
        android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
    <receiver android:exported="false"
        android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
      <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
      </intent-filter>
    </receiver>

## 4. Google Classroom sign-in (Google Cloud Console)
1. Create a project, enable "Google Classroom API".
2. OAuth consent screen: External, add yourself and classmates as Test users.
3. Credentials > Create OAuth client ID > Android.
   Package name: com.minihelper.mini_helper
   SHA-1: run `cd android && ./gradlew signingReport` and copy the debug SHA-1.
4. Run the app and tap "Connect Google account".

Note: some colleges block third-party apps on student Google accounts.
If sign-in is refused, ask your IT admin to allow the app.

## 5. Run
    flutter run
