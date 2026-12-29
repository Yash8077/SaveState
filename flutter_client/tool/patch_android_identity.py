#!/usr/bin/env python3
"""Set the visible app name, Android package ID, and predictive back.

`flutter create` uses `com.example.savestate`, labels the app from the Dart
package name, and leaves predictive-back off. Android 13–16 need
enableOnBackInvokedCallback to preview the previous screen (or the launcher)
during a back gesture.
"""
from pathlib import Path
import re

PACKAGE_NAME = "com.savestate.sync"
MANIFEST = Path("android/app/src/main/AndroidManifest.xml")
GRADLE_FILES = [
    Path("android/app/build.gradle.kts"),
    Path("android/app/build.gradle"),
]
STRINGS = Path("android/app/src/main/res/values/strings.xml")
STYLES = [
    Path("android/app/src/main/res/values/styles.xml"),
    Path("android/app/src/main/res/values-night/styles.xml"),
]


CALLBACK_ACTIVITY = '''
        <activity
            android:name="com.linusu.flutter_web_auth_2.CallbackActivity"
            android:exported="true"
            android:taskAffinity="">
            <intent-filter android:label="flutter_web_auth_2">
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="savestate" />
            </intent-filter>
        </activity>
'''


def patch_manifest(text: str) -> str:
    text = re.sub(
        r'(<manifest\b[^>]*\bpackage=")[^"]+(")',
        rf'\g<1>{PACKAGE_NAME}\2',
        text,
        count=1,
    )
    text = re.sub(r'android:label="[^"]*"', 'android:label="SaveState"', text)
    if "android:allowBackup=" in text:
        text = re.sub(
            r'android:allowBackup="[^"]*"',
            'android:allowBackup="false"',
            text,
        )
    else:
        text = text.replace(
            "<application",
            '<application android:allowBackup="false"',
            1,
        )
    if "enableOnBackInvokedCallback" in text:
        text = re.sub(
            r'android:enableOnBackInvokedCallback="[^"]*"',
            'android:enableOnBackInvokedCallback="true"',
            text,
        )
    else:
        text = text.replace(
            "<application",
            '<application android:enableOnBackInvokedCallback="true"',
            1,
        )
        text = text.replace(
            "<activity",
            '<activity android:enableOnBackInvokedCallback="true"',
            1,
        )
    if "flutter_web_auth_2.CallbackActivity" not in text:
        text = text.replace("</application>", CALLBACK_ACTIVITY + "    </application>", 1)
    return text


def patch_strings(text: str) -> str:
    text = re.sub(
        r'<string name="app_name">[^<]*</string>',
        '<string name="app_name">SaveState</string>',
        text,
    )
    return text


def patch_styles(text: str) -> str:
    # Gives the predictive-back peek a dark plate instead of white flash.
    if "android:windowBackground" in text:
        return text
    return text.replace(
        "</style>",
        "        <item name=\"android:windowBackground\">#0F1416</item>\n    </style>",
        1,
    )


def patch_gradle_package(path: Path) -> bool:
    if not path.exists():
        return False
    text = path.read_text(encoding="utf-8")
    ns_re = re.compile(r'(\bnamespace\s*=?\s*["\'])([^"\']+)(["\'])')
    id_re = re.compile(r'(\bapplicationId\s*=?\s*["\'])([^"\']+)(["\'])')
    text, ns_count = ns_re.subn(rf"\g<1>{PACKAGE_NAME}\3", text)
    text, id_count = id_re.subn(rf"\g<1>{PACKAGE_NAME}\3", text)
    if ns_count == 0 or id_count == 0:
        raise SystemExit(
            f"failed to update namespace/applicationId in {path} "
            f"(namespace={ns_count}, applicationId={id_count})"
        )
    path.write_text(text, encoding="utf-8")
    print("patched", path, f"-> {PACKAGE_NAME}")
    return True


def relocate_main_activity() -> None:
    src_root = None
    old_path = None
    for candidate in (Path("android/app/src/main/kotlin"), Path("android/app/src/main/java")):
        if not candidate.exists():
            continue
        found = list(candidate.rglob("MainActivity.kt")) + list(candidate.rglob("MainActivity.java"))
        if found:
            src_root = candidate
            old_path = found[0]
            break
    if src_root is None or old_path is None:
        raise SystemExit("could not locate MainActivity under android/app/src/main/")

    raw = old_path.read_text(encoding="utf-8")
    pkg_re = re.compile(r"(^\s*package\s+)[\w.]+", re.MULTILINE)
    patched, count = pkg_re.subn(rf"\g<1>{PACKAGE_NAME}", raw, count=1)
    if count == 0:
        raise SystemExit(f"could not update package declaration in {old_path}")

    new_dir = src_root.joinpath(*PACKAGE_NAME.split("."))
    new_dir.mkdir(parents=True, exist_ok=True)
    new_path = new_dir / old_path.name
    new_path.write_text(patched, encoding="utf-8")
    if old_path.resolve() != new_path.resolve():
        old_path.unlink()
        parent = old_path.parent
        while parent != src_root and parent.exists():
            try:
                parent.rmdir()
            except OSError:
                break
            parent = parent.parent
    print("moved", old_path, "->", new_path, f"(package {PACKAGE_NAME})")


def main() -> None:
    if not MANIFEST.exists():
        raise SystemExit(f"missing {MANIFEST}")
    MANIFEST.write_text(patch_manifest(MANIFEST.read_text(encoding="utf-8")), encoding="utf-8")
    print("patched", MANIFEST)

    updated_gradle = False
    for gradle_path in GRADLE_FILES:
        if patch_gradle_package(gradle_path):
            updated_gradle = True
    if not updated_gradle:
        raise SystemExit("could not find android/app/build.gradle(.kts)")

    relocate_main_activity()

    if STRINGS.exists():
        STRINGS.write_text(patch_strings(STRINGS.read_text(encoding="utf-8")), encoding="utf-8")
        print("patched", STRINGS)

    for path in STYLES:
        if path.exists():
            path.write_text(patch_styles(path.read_text(encoding="utf-8")), encoding="utf-8")
            print("patched", path)


if __name__ == "__main__":
    main()
