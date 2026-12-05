#!/usr/bin/env python3
"""Turn on core library desugaring for flutter_local_notifications.

That plugin's release AAR refuses to build until the app Gradle file
sets isCoreLibraryDesugaringEnabled and depends on desugar_jdk_libs.
`flutter create` does not do this.
"""
from pathlib import Path
import sys

APP = Path("android/app")
KTS = APP / "build.gradle.kts"
GROOVY = APP / "build.gradle"
DESUGAR = "com.android.tools:desugar_jdk_libs:2.1.4"


def patch_kts(text: str) -> str:
    if "isCoreLibraryDesugaringEnabled" not in text:
        needle = "compileOptions {"
        if needle not in text:
            sys.exit("compileOptions block missing from build.gradle.kts")
        text = text.replace(
            needle,
            needle + "\n        isCoreLibraryDesugaringEnabled = true",
            1,
        )
    if "coreLibraryDesugaring(" not in text:
        text = text.rstrip() + (
            "\n\ndependencies {\n"
            f'    coreLibraryDesugaring("{DESUGAR}")\n'
            "}\n"
        )
    return text


def patch_groovy(text: str) -> str:
    if "coreLibraryDesugaringEnabled" not in text:
        needle = "compileOptions {"
        if needle not in text:
            sys.exit("compileOptions block missing from build.gradle")
        text = text.replace(
            needle,
            needle + "\n        coreLibraryDesugaringEnabled true",
            1,
        )
    if "desugar_jdk_libs" not in text:
        text = text.rstrip() + (
            "\n\ndependencies {\n"
            f"    coreLibraryDesugaring '{DESUGAR}'\n"
            "}\n"
        )
    return text


def main() -> None:
    if KTS.exists():
        KTS.write_text(patch_kts(KTS.read_text()))
        print("patched", KTS)
        return
    if GROOVY.exists():
        GROOVY.write_text(patch_groovy(GROOVY.read_text()))
        print("patched", GROOVY)
        return
    sys.exit("missing android/app/build.gradle or build.gradle.kts")


if __name__ == "__main__":
    main()
