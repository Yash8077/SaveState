#!/usr/bin/env python3
"""Wire 5 Android `<activity-alias>` launcher icons + `savestate/app_icon` channel.

Runs in CI after `flutter create .`, `patch_android_identity.py`, and
`apply_brand_icons.py` so the APK can switch its home-screen icon live without
committing generated `android/` boilerplate.
"""
from pathlib import Path
import re

MANIFEST = Path("android/app/src/main/AndroidManifest.xml")

VARIANTS = [
    ("flagships", "MainActivityFlagships", True),
    ("legends", "MainActivityLegends", False),
    ("scifi", "MainActivityScifi", False),
    ("moody", "MainActivityMoody", False),
    ("heritage", "MainActivityHeritage", False),
]


def build_aliases() -> str:
    blocks = []
    for icon_id, cls_name, enabled in VARIANTS:
        blocks.append(
            f"""
        <activity-alias
            android:name=".{cls_name}"
            android:targetActivity=".MainActivity"
            android:label="SaveState"
            android:icon="@mipmap/ic_launcher_{icon_id}"
            android:roundIcon="@mipmap/ic_launcher_{icon_id}_round"
            android:enabled="{"true" if enabled else "false"}"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity-alias>"""
        )
    return "\n".join(blocks) + "\n"


def patch_manifest(text: str) -> str:
    if 'android:name=".MainActivityFlagships"' in text:
        return text

    # Remove only the MAIN/LAUNCHER intent-filter inside .MainActivity so
    # .MainActivity stays enabled and targetable by all 5 activity-alias entries.
    activity_re = re.compile(
        r'(<activity\b[^>]*android:name="\.MainActivity"[^>]*>)(.*?)(</activity>)',
        re.DOTALL,
    )
    match = activity_re.search(text)
    if not match:
        raise SystemExit("could not locate .MainActivity in AndroidManifest.xml")

    intent_re = re.compile(r"\s*<intent-filter\b[^>]*>.*?</intent-filter>", re.DOTALL)

    def strip_launcher(m: re.Match[str]) -> str:
        body = m.group(0)
        if "android.intent.action.MAIN" in body and "android.intent.category.LAUNCHER" in body:
            return ""
        return body

    new_inner = intent_re.sub(strip_launcher, match.group(2))
    patched = (
        text[: match.start()]
        + match.group(1)
        + new_inner
        + match.group(3)
        + text[match.end() :]
    )

    if "</application>" not in patched:
        raise SystemExit("missing </application> in AndroidManifest.xml")
    return patched.replace("</application>", build_aliases() + "    </application>", 1)


def main_activity_kotlin(pkg: str) -> str:
    return f"""package {pkg}

import android.content.ComponentName
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {{
    private val channelName = "savestate/app_icon"
    private val iconAliases = linkedMapOf(
        "flagships" to "{pkg}.MainActivityFlagships",
        "legends" to "{pkg}.MainActivityLegends",
        "scifi" to "{pkg}.MainActivityScifi",
        "moody" to "{pkg}.MainActivityMoody",
        "heritage" to "{pkg}.MainActivityHeritage",
    )

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {{
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler {{ call, result ->
                when (call.method) {{
                    "setIcon" -> {{
                        val id = call.argument<String>("id")
                        val target = iconAliases[id]
                        if (target == null) {{
                            result.error("INVALID_ICON", "Unknown icon id: $id", null)
                            return@setMethodCallHandler
                        }}
                        val pm = packageManager
                        for ((_, fqcn) in iconAliases) {{
                            val cn = ComponentName(packageName, fqcn)
                            val desired = if (fqcn == target) {{
                                PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                            }} else {{
                                PackageManager.COMPONENT_ENABLED_STATE_DISABLED
                            }}
                            if (pm.getComponentEnabledSetting(cn) != desired) {{
                                pm.setComponentEnabledSetting(
                                    cn,
                                    desired,
                                    PackageManager.DONT_KILL_APP,
                                )
                            }}
                        }}
                        result.success(true)
                    }}
                    "getIcon" -> {{
                        val pm = packageManager
                        val active = iconAliases.entries.firstOrNull {{ (_, fqcn) ->
                            val cn = ComponentName(packageName, fqcn)
                            pm.getComponentEnabledSetting(cn) ==
                                PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                        }}?.key ?: "flagships"
                        result.success(active)
                    }}
                    else -> result.notImplemented()
                }}
            }}
    }}
}}
"""


def find_main_activity() -> Path | None:
    for root in (Path("android/app/src/main/kotlin"), Path("android/app/src/main/java")):
        if not root.exists():
            continue
        found = list(root.rglob("MainActivity.kt"))
        if found:
            return found[0]
    return None


def main() -> None:
    if not MANIFEST.exists():
        raise SystemExit(f"missing {MANIFEST}")
    MANIFEST.write_text(patch_manifest(MANIFEST.read_text(encoding="utf-8")), encoding="utf-8")
    print("patched", MANIFEST, "with 5 launcher activity aliases")

    kt_path = find_main_activity()
    if kt_path is None:
        raise SystemExit("could not locate MainActivity.kt under android/app/src/main/")
    raw = kt_path.read_text(encoding="utf-8")
    pkg_match = re.search(r"^\s*package\s+([\w.]+)", raw, re.MULTILINE)
    if not pkg_match:
        raise SystemExit(f"could not read package declaration from {kt_path}")
    pkg = pkg_match.group(1)
    kt_path.write_text(main_activity_kotlin(pkg), encoding="utf-8")
    print("patched", kt_path, f"(package {pkg}) with savestate/app_icon channel")


if __name__ == "__main__":
    main()
