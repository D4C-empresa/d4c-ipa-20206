#!/usr/bin/env python3
"""Comprobación básica del project.pbxproj generado.

- Equilibrio de llaves, paréntesis y comillas.
- Todos los IDs referenciados existen como objetos definidos.
- Todos los archivos listados existen en disco.
- Las fuentes .swift de la app están en la fase Sources y los recursos en Resources.
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PBX = os.path.join(ROOT, "DarkReset3016.xcodeproj", "project.pbxproj")


def strip_comments(text):
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    text = re.sub(r"//[^\n]*", "", text)
    return text


def main():
    raw = open(PBX, encoding="utf-8").read()
    text = strip_comments(raw)
    errors = []

    # 1. Balance
    for opening, closing in (("{", "}"), ("(", ")")):
        depth = 0
        in_string = False
        escaped = False
        for ch in text:
            if in_string:
                if escaped:
                    escaped = False
                elif ch == "\\":
                    escaped = True
                elif ch == '"':
                    in_string = False
                continue
            if ch == '"':
                in_string = True
            elif ch == opening:
                depth += 1
            elif ch == closing:
                depth -= 1
                if depth < 0:
                    errors.append("cierre %s sin apertura" % closing)
                    break
        if depth != 0:
            errors.append("desbalance %s/%s: %d" % (opening, closing, depth))
    if text.count('"') % 2 != 0:
        errors.append("comillas impares")

    # 2. Definiciones y referencias
    defined = set(re.findall(r"^\t\t([0-9A-F]{24})\s", text, flags=re.M))
    referenced = set(re.findall(r"(?<![0-9A-F])([0-9A-F]{24})(?![0-9A-F])", text))
    if not re.search(r"rootObject = ([0-9A-F]{24})", text):
        errors.append("falta rootObject")
    missing = referenced - defined
    if missing:
        errors.append("ids referenciados sin definir: %s" % sorted(missing))

    # 3. Archivos en disco
    for match in re.finditer(r"path = ([^;]+); sourceTree = \"<group>\";", text):
        name = match.group(1).strip('"')
        if name == "DarkReset3016.app":
            continue
        found = False
        for base, dirs, files in os.walk(os.path.join(ROOT, "DarkReset3016")):
            if name in files or name in dirs:
                found = True
                break
        if not found:
            errors.append("archivo listado y ausente en disco: %s" % name)

    # 4. Fuentes swift
    sources_section = re.search(
        r"Begin PBXSourcesBuildPhase section(.*?)End PBXSourcesBuildPhase section", raw, flags=re.S
    )
    entries = []
    if not sources_section:
        errors.append("falta la fase Sources")
    else:
        entries = re.findall(r"/\* ([^/]+?) in Sources \*/,", sources_section.group(1))
        dupes = {e for e in entries if entries.count(e) > 1}
        if dupes:
            errors.append("fuentes duplicadas: %s" % sorted(dupes))
        swift_files = []
        for base, _dirs, files in os.walk(os.path.join(ROOT, "DarkReset3016")):
            for f in files:
                if f.endswith(".swift"):
                    swift_files.append(f)
        missing_sources = sorted(set(swift_files) - set(entries))
        if missing_sources:
            errors.append("swift sin compilar: %s" % missing_sources)

    # 5. Info.plist
    if "INFOPLIST_FILE = DarkReset3016/Resources/Info.plist;" not in text:
        errors.append("INFOPLIST_FILE no apunta al Info.plist del proyecto")
    if not os.path.exists(os.path.join(ROOT, "DarkReset3016", "Resources", "Info.plist")):
        errors.append("falta Info.plist")

    if errors:
        print("PBXPROJ_FAIL")
        for e in errors:
            print(" -", e)
        return 1
    print("PBXPROJ_OK: %d objetos definidos, %d swift en Sources" % (len(defined), len(entries)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
