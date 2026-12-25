"""Builds the .oxt package.

Usage: python3 build.py <unoidl-write> <types.rdb> <offapi.rdb>
The compiler comes with the LibreOffice SDK, the two .rdb files with LibreOffice.
"""

import json
import pathlib
import shutil
import subprocess
import sys
import tempfile
import zipfile
from xml.sax.saxutils import escape

VERSION = "1.0.0"
NAME = "ArteonTools for Calc"
SITE = "https://arteontools.com"
ROOT = pathlib.Path(__file__).resolve().parent
OUTPUT = ROOT.parent / "downloads" / f"arteontools-calc-{VERSION}.oxt"

FUNCTIONS = [
    ("pxToRem", "PXTOREM", [("pixels", "px"), ("baseSize", "base")]),
    ("remToPx", "REMTOPX", [("rem", "rem"), ("baseSize", "base")]),
    ("pxToLength", "PXTOLENGTH", [("pixels", "px"), ("unit", "unit"), ("dpi", "dpi")]),
    ("lengthToPx", "LENGTHTOPX", [("length", "len"), ("unit", "unit"), ("dpi", "dpi")]),
    ("contrastRatio", "CONTRASTRATIO", [("textColor", "text"), ("backgroundColor", "bg")]),
    ("contrastLevel", "CONTRASTLEVEL", [("textColor", "text"), ("backgroundColor", "bg")]),
]


def localized(name, values):
    lines = "".join(
        f'<value xml:lang="{language}">{escape(text)}</value>' for language, text in values.items()
    )
    return f'<prop oor:name="{name}">{lines}</prop>'


def calc_configuration(texts):
    nodes = []
    for index, (method, display_name, parameters) in enumerate(FUNCTIONS):
        arguments = "".join(
            f'<node oor:name="{parameter}" oor:op="replace">'
            + localized("DisplayName", {lang: t["p"][key][0] for lang, t in texts.items()})
            + localized("Description", {lang: t["p"][key][1] for lang, t in texts.items()})
            + "</node>\n"
            for parameter, key in parameters
        )
        nodes.append(
            f'<node oor:name="{method}" oor:op="replace">'
            + localized("DisplayName", {lang: display_name for lang in texts})
            + localized("Description", {lang: t["f"][index] for lang, t in texts.items()})
            + '<prop oor:name="Category"><value>Add-In</value></prop>'
            + localized("CompatibilityName", {lang: display_name for lang in texts})
            + f'<node oor:name="Parameters">\n{arguments}</node></node>\n'
        )
    return (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<oor:component-data xmlns:oor="http://openoffice.org/2001/registry" '
        'xmlns:xs="http://www.w3.org/2001/XMLSchema" '
        'oor:name="CalcAddIns" oor:package="org.openoffice.Office">\n'
        '<node oor:name="AddInInfo">\n'
        '<node oor:name="com.arteontools.calc.ArteonToolsImpl" oor:op="replace">\n'
        f'<node oor:name="AddInFunctions">\n{"".join(nodes)}</node>\n</node>\n</node>\n'
        "</oor:component-data>\n"
    )


def description(texts):
    publishers = "".join(
        f'<name xlink:href="{SITE if lang == "en" else f"{SITE}/{lang}"}" lang="{lang}">ArteonTools</name>'
        for lang in texts
    )
    names = "".join(f'<name lang="{lang}">{NAME}</name>' for lang in texts)
    abouts = "".join(f'<src xlink:href="about/{lang}.txt" lang="{lang}"/>' for lang in texts)
    return (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<description xmlns="http://openoffice.org/extensions/description/2006" '
        'xmlns:d="http://openoffice.org/extensions/description/2006" '
        'xmlns:lo="http://libreoffice.org/extensions/description/2011" '
        'xmlns:xlink="http://www.w3.org/1999/xlink">\n'
        '<identifier value="com.arteontools.calc"/>\n'
        f'<version value="{VERSION}"/>\n'
        '<platform value="all"/>\n'
        '<dependencies><lo:LibreOffice-minimal-version value="7.0" d:name="LibreOffice 7.0"/></dependencies>\n'
        f"<publisher>{publishers}</publisher>\n"
        f"<display-name>{names}</display-name>\n"
        f"<extension-description>{abouts}</extension-description>\n"
        '<icon><default xlink:href="icon.png"/></icon>\n'
        "</description>\n"
    )


def main():
    compiler, types, office_types = sys.argv[1:4]
    texts = json.loads((ROOT / "texts.json").read_text(encoding="utf-8"))
    with tempfile.TemporaryDirectory() as folder:
        package = pathlib.Path(folder) / "package"
        shutil.copytree(ROOT / "extension", package, ignore=shutil.ignore_patterns("__pycache__"))
        subprocess.run(
            [compiler, types, office_types, ROOT / "idl" / "XArteonTools.idl", package / "XArteonTools.rdb"],
            check=True,
        )
        (package / "CalcAddIns.xcu").write_text(calc_configuration(texts), encoding="utf-8")
        (package / "description.xml").write_text(description(texts), encoding="utf-8")
        (package / "about").mkdir()
        for lang, text in texts.items():
            (package / "about" / f"{lang}.txt").write_text(text["about"], encoding="utf-8")
        shutil.copy(ROOT / "LICENSE", package / "LICENSE")
        with zipfile.ZipFile(OUTPUT, "w", zipfile.ZIP_DEFLATED) as archive:
            for path in sorted(package.rglob("*")):
                if path.is_file():
                    archive.write(path, path.relative_to(package))
    print(OUTPUT)


if __name__ == "__main__":
    main()
