"""Applies the Android tweaks MINI HELPER needs. Fails loudly if a pattern is missing."""
import os, re, sys

def fail(msg):
    print("PATCH FAILED:", msg)
    sys.exit(1)

# ---------- AndroidManifest.xml ----------
mpath = "android/app/src/main/AndroidManifest.xml"
m = open(mpath, encoding="utf-8").read()

perms = """    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
"""
receivers = """        <receiver android:exported="false"
            android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
        <receiver android:exported="false"
            android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
            </intent-filter>
        </receiver>
"""
if "<application" not in m or "</application>" not in m:
    fail("manifest has no <application> block")
if "ScheduledNotificationReceiver" not in m:
    m = m.replace("<application", perms + "    <application", 1)
    m = m.replace("</application>", receivers + "    </application>", 1)
m = re.sub(r'android:label="[^"]*"', 'android:label="MINI HELPER"', m, count=1)
open(mpath, "w", encoding="utf-8").write(m)

# ---------- app/build.gradle(.kts) ----------
kts = "android/app/build.gradle.kts"
groovy = "android/app/build.gradle"
if os.path.exists(kts):
    path, is_kts = kts, True
elif os.path.exists(groovy):
    path, is_kts = groovy, False
else:
    fail("no app build.gradle found")

g = open(path, encoding="utf-8").read()
if "coreLibraryDesugaring" not in g:
    if not re.search(r"compileOptions\s*\{", g):
        fail("no compileOptions block in " + path)
    flag = ("isCoreLibraryDesugaringEnabled = true" if is_kts
            else "coreLibraryDesugaringEnabled true")
    g = re.sub(r"compileOptions\s*\{", "compileOptions {\n        " + flag, g, count=1)
    dep = ('coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")' if is_kts
           else "coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'")
    g += "\ndependencies {\n    " + dep + "\n}\n"
open(path, "w", encoding="utf-8").write(g)
print("Android patched OK (" + path + ")")
