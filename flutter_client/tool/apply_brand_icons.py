#!/usr/bin/env python3
"""Install SaveState launcher icons (5 selectable variants + Material You monochrome).

`flutter create` stamps the default Flutter icons. Run this after that so the
APK ships all five 4-world PlayStation memory-card variants plus a themed-icon layer.
"""
from pathlib import Path
import shutil

ROOT = Path(__file__).resolve().parents[1]
BRAND = ROOT / "brand_icons"
VARIANTS_DIR = BRAND / "variants"
RES = ROOT / "android/app/src/main/res"

ICON_IDS = ("flagships", "legends", "scifi", "moody", "heritage")

COLORS = """<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#0B0E17</color>
</resources>
"""


def adaptive_xml(fg_name: str) -> str:
    return f"""<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@drawable/{fg_name}"/>
    <monochrome android:drawable="@drawable/ic_launcher_monochrome"/>
</adaptive-icon>
"""


def write(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")


def copy(src: Path, dest: Path) -> None:
    dest.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, dest)


def main() -> None:
    if not RES.exists():
        raise SystemExit(f"missing {RES} — run flutter create first")
    if not BRAND.exists():
        raise SystemExit(f"missing {BRAND}")

    write(RES / "values/ic_launcher_background.xml", COLORS)
    copy(
        BRAND / "ic_launcher_monochrome.png",
        RES / "drawable-nodpi/ic_launcher_monochrome.png",
    )

    # Default ic_launcher (mirrors flagships)
    write(RES / "mipmap-anydpi-v26/ic_launcher.xml", adaptive_xml("ic_launcher_foreground"))
    write(RES / "mipmap-anydpi-v26/ic_launcher_round.xml", adaptive_xml("ic_launcher_foreground"))
    copy(
        BRAND / "ic_launcher_foreground.png",
        RES / "drawable-nodpi/ic_launcher_foreground.png",
    )
    for density in ("mdpi", "hdpi", "xhdpi", "xxhdpi", "xxxhdpi"):
        src = BRAND / f"mipmap-{density}" / "ic_launcher.png"
        if src.exists():
            copy(src, RES / f"mipmap-{density}/ic_launcher.png")
            copy(src, RES / f"mipmap-{density}/ic_launcher_round.png")

    # Install all five selectable icon variants
    for icon_id in ICON_IDS:
        vdir = VARIANTS_DIR / icon_id
        if not vdir.exists():
            raise SystemExit(f"missing variant directory: {vdir}")
        fg_name = f"ic_launcher_fg_{icon_id}"
        copy(
            vdir / "ic_launcher_foreground.png",
            RES / f"drawable-nodpi/{fg_name}.png",
        )
        xml = adaptive_xml(fg_name)
        write(RES / f"mipmap-anydpi-v26/ic_launcher_{icon_id}.xml", xml)
        write(RES / f"mipmap-anydpi-v26/ic_launcher_{icon_id}_round.xml", xml)
        for density in ("mdpi", "hdpi", "xhdpi", "xxhdpi", "xxxhdpi"):
            src = vdir / f"mipmap-{density}" / "ic_launcher.png"
            if src.exists():
                copy(src, RES / f"mipmap-{density}/ic_launcher_{icon_id}.png")
                copy(src, RES / f"mipmap-{density}/ic_launcher_{icon_id}_round.png")

    print("installed 5 SaveState adaptive + themed launcher icon variants")


if __name__ == "__main__":
    main()
