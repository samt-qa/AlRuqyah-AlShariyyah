"""Converts the encyclopedia .docx volumes in /docs into JSON assets.

The Quranic text is copied verbatim from the source documents (never retyped).
Run from the project root:  python tool/convert_docs.py
"""

from __future__ import annotations

import glob
import json
import os
import re
import sys

import docx

from repeat_count import annotate_repeats

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DOCS_DIR = os.path.join(ROOT, "docs")
OUT_DIR = os.path.join(ROOT, "assets", "data")

# Home-screen grouping: (group id, title, icon key, [volume numbers]).
GROUPS = [
    ("essentials", "الرقية الأساسية", "spa", [1, 30, 29]),
    ("protection", "الأذكار والتحصين", "shield", [27, 13, 26, 24, 25, 32]),
    ("treatment", "العلاج بالرقية", "healing", [7, 8, 9, 10, 11, 12, 14, 31, 33]),
    ("soul", "راحة النفس", "self", [3, 2, 4, 5, 6, 28]),
    ("faith", "معاني إيمانية", "star", [16, 17, 18, 15, 19, 20, 21, 22, 23]),
    ("topics", "موضوعات قرآنية", "topics", [35, 36, 37, 34, 39, 38, 40, 41]),
]

SECTION_KINDS = {
    "أولًا": "quran",
    "ثانيًا": "hadith",
    "ثالثًا": "dua",
    "رابعًا": "guidance",
    "المراجع": "references",
}

AYAH_RE = re.compile(r"(.+?)\s*﴿([٠-٩]+)﴾")
ARABIC_DIGITS = str.maketrans("٠١٢٣٤٥٦٧٨٩", "0123456789")


def split_ayat(text: str) -> list[dict]:
    ayat = []
    for match in AYAH_RE.finditer(text):
        ayat.append({
            "n": int(match.group(2).translate(ARABIC_DIGITS)),
            "text": match.group(1).strip(),
        })
    if not ayat:
        raise ValueError(f"Verse paragraph without ayah markers: {text[:40]}")
    return ayat


def parse_reference(text: str) -> dict:
    surah, _, range_label = (part.strip() for part in text.partition("|"))
    return {"surah": surah, "range": range_label}


def section_kind(heading: str) -> str:
    for prefix, kind in SECTION_KINDS.items():
        if heading.startswith(prefix):
            return kind
    raise ValueError(f"Unknown section heading: {heading}")


def strip_heading(heading: str) -> str:
    return heading.split(":", 1)[1].strip() if ":" in heading else heading


def paragraphs(path: str):
    for p in docx.Document(path).paragraphs:
        text = p.text.strip()
        if text:
            yield p.style.name, text


def convert_volume(path: str, number: int) -> dict:
    items = list(paragraphs(path))
    # Header: "المجلد NN | ...", title, description.
    title, description = items[1][1], items[2][1]
    volume = {
        "id": number,
        "title": title,
        "description": description,
        "intro": None,
        "sections": [],
    }

    section = None
    pending_source = None
    last_block = None

    for style, text in items[3:]:
        if style == "Heading 1":
            section = {"kind": section_kind(text), "title": strip_heading(text), "note": None, "blocks": []}
            volume["sections"].append(section)
            pending_source, last_block = None, None
            continue

        if section is None:
            if style == "Note":
                volume["intro"] = text
            continue

        blocks = section["blocks"]
        if style == "Reference":
            if section["kind"] == "quran":
                last_block = {"type": "quran", **parse_reference(text), "ayat": []}
                blocks.append(last_block)
            else:
                pending_source = text.removeprefix("المصدر:").strip()
        elif style == "Verse":
            if last_block is None or last_block["type"] != "quran":
                raise ValueError(f"Verse without reference in {path}")
            last_block["ayat"].extend(split_ayat(text))
        elif style == "Hadith":
            kind = "hadith" if section["kind"] == "hadith" else "dua"
            last_block = {"type": kind, "text": text, "source": pending_source, "note": None}
            blocks.append(last_block)
            pending_source = None
        elif style == "Note":
            if last_block is not None and last_block["type"] in ("hadith", "dua") and last_block["note"] is None:
                last_block["note"] = text
            elif not blocks:
                section["note"] = text
            else:
                blocks.append({"type": "note", "text": text})
        else:  # Normal
            last_block = {"type": "text", "text": text}
            blocks.append(last_block)

    # Per-volume reference notes are identical across volumes: keep them once in meta.json.
    volume["sections"] = [s for s in volume["sections"] if s["kind"] != "references"]
    annotate_repeats(volume)
    return volume


def convert_index(path: str) -> dict:
    items = list(paragraphs(path))
    meta = {"subtitle": items[3][1], "summary": items[5][1], "guidelines": [], "references": []}
    current = None
    for style, text in items:
        if style == "Heading 1":
            current = text
        elif current == "ضوابط الاستخدام":
            meta["guidelines"].append(text)
        elif current == "المراجع ومنهج النقل":
            meta["references"].append(text)
    return meta


def main() -> int:
    os.makedirs(OUT_DIR, exist_ok=True)
    files = sorted(glob.glob(os.path.join(DOCS_DIR, "*.docx")))
    volumes = {}
    for path in files:
        number = int(os.path.basename(path).split(" ", 1)[0])
        if number == 0:
            meta = convert_index(path)
            continue
        volumes[number] = convert_volume(path, number)
        with open(os.path.join(OUT_DIR, f"volume_{number:02d}.json"), "w", encoding="utf-8") as fh:
            json.dump(volumes[number], fh, ensure_ascii=False, separators=(",", ":"))

    # Hand-authored, sourced volumes already in the output schema (tool/extra/volume_NN.json).
    for path in sorted(glob.glob(os.path.join(ROOT, "tool", "extra", "volume_*.json"))):
        with open(path, encoding="utf-8") as fh:
            extra = json.load(fh)
        annotate_repeats(extra)
        volumes[extra["id"]] = extra
        with open(os.path.join(OUT_DIR, f"volume_{extra['id']:02d}.json"), "w", encoding="utf-8") as fh:
            json.dump(extra, fh, ensure_ascii=False, separators=(",", ":"))

    # Ayat appended to existing volumes (tool/import_alroqya.py). They go at the end of the
    # volume's first Quran section so the section/block indices of saved progress and
    # favorites stay valid.
    supplements_path = os.path.join(ROOT, "tool", "extra", "supplements.json")
    if os.path.exists(supplements_path):
        with open(supplements_path, encoding="utf-8") as fh:
            supplements = json.load(fh)
        for vid, extra in supplements.items():
            volume = volumes[int(vid)]
            section = next(s for s in volume["sections"] if s["kind"] == "quran")
            if extra["blocks"]:
                section["blocks"].append({"type": "note", "text": extra["note"]})
                section["blocks"].extend(extra["blocks"])
            with open(os.path.join(OUT_DIR, f"volume_{volume['id']:02d}.json"), "w", encoding="utf-8") as fh:
                json.dump(volume, fh, ensure_ascii=False, separators=(",", ":"))

    grouped = {n for _, _, _, ids in GROUPS for n in ids}
    missing = set(volumes) - grouped
    if missing:
        raise SystemExit(f"Volumes not assigned to a group: {sorted(missing)}")

    def summary(n: int) -> dict:
        v = volumes[n]
        quran = [b for s in v["sections"] for b in s["blocks"] if b["type"] == "quran"]
        ayat = sum(len(b["ayat"]) for b in quran)
        athar = sum(1 for s in v["sections"] for b in s["blocks"] if b["type"] in ("hadith", "dua"))
        return {"id": n, "title": v["title"], "description": v["description"], "ayatCount": ayat, "passageCount": len(quran), "athkarCount": athar}

    catalog = {
        **meta,
        "groups": [
            {"id": gid, "title": title, "icon": icon, "volumes": [summary(n) for n in ids]}
            for gid, title, icon, ids in GROUPS
        ],
    }
    with open(os.path.join(OUT_DIR, "catalog.json"), "w", encoding="utf-8") as fh:
        json.dump(catalog, fh, ensure_ascii=False, indent=1)

    print(f"Converted {len(volumes)} volumes into {OUT_DIR}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
