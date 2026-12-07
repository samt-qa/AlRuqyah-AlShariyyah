#!/usr/bin/env python3
"""Bundle tafsir and translations of meanings for every ayah used in the app.

Collects each (surah, ayah) referenced by assets/data/volume_*.json and writes one compact
JSON file per source into assets/tafsir/, keyed "S:A":

    {"id": "...", "title": "...", "attribution": "...", "version": "...",
     "ayat": {"2:255": "..."}, "refs": {"91:2": "91:1"}}

"refs" (tafsir only) maps an ayah to the first ayah of the group whose shared explanation
covers it, so passages that explain several ayat together are stored once.

Sources
  * Arabic tafsir — quran.com API v4 (https://api.quran.com/api/v4):
      - 16  التفسير الميسر (مجمع الملك فهد لطباعة المصحف الشريف)
      - 91  تفسير السعدي (تيسير الكريم الرحمن)
  * Translations of meanings — QuranEnc, موسوعة القرآن الكريم (https://quranenc.com/api/v1).
    Their terms allow redistribution with attribution, unaltered text and the version noted;
    only footnote reference markers such as "[7]" are removed (footnotes are not bundled).

Surah numbers come from the canonical Dart index (lib/data/quran/surah_index.dart) so the
app and this tool can never disagree.

Usage:  python tool/fetch_tafsir.py
"""

from __future__ import annotations

import html
import json
import re
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "assets" / "data"
OUT_DIR = ROOT / "assets" / "tafsir"
SURAH_INDEX = ROOT / "lib" / "data" / "quran" / "surah_index.dart"

QURAN_COM = "https://api.quran.com/api/v4"
QURANENC = "https://quranenc.com/api/v1"
REQUEST_DELAY = 0.35  # seconds between calls — be polite to the public APIs.
USER_AGENT = "RuqyaApp-DataBuilder/1.0"

# (file id, quran.com tafsir id, Arabic title, attribution)
TAFSIRS = [
    ("muyassar", 16, "التفسير الميسر", "مجمع الملك فهد لطباعة المصحف الشريف — عبر quran.com"),
    ("saadi", 91, "تفسير السعدي", "تيسير الكريم الرحمن، للشيخ عبد الرحمن السعدي — عبر quran.com"),
]

# (file id, QuranEnc key, title)
TRANSLATIONS = [
    ("en", "english_saheeh", "Saheeh International"),
    ("ur", "urdu_junagarhi", "محمد جوناگڑھی"),
    ("id", "indonesian_affairs", "Kementerian Agama RI"),
    ("fr", "french_montada", "Noor International Center"),
]

_TAG = re.compile(r"<[^>]+>")
_FOOTNOTE_MARK = re.compile(r"\[\d+\]")
_SPACES = re.compile(r"\s+")
_DART_STRING = re.compile(r"'([^']+)'")


def clean(text: str, *, strip_footnotes: bool = False) -> str:
    text = html.unescape(_TAG.sub("", text or ""))
    if strip_footnotes:
        text = _FOOTNOTE_MARK.sub("", text)
    return _SPACES.sub(" ", text).strip()


def get_json(url: str, *, optional: bool = False) -> dict | None:
    """GETs JSON with retries. With [optional], a 404 yields None instead of failing."""
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT, "Accept": "application/json"})
    for attempt in range(4):
        try:
            with urllib.request.urlopen(request, timeout=30) as response:
                payload = json.load(response)
            time.sleep(REQUEST_DELAY)
            return payload
        except urllib.error.HTTPError as error:
            if optional and error.code == 404:
                time.sleep(REQUEST_DELAY)
                return None
            if attempt == 3:
                raise
            print(f"  retry {url}: {error}", file=sys.stderr)
        except (urllib.error.URLError, TimeoutError) as error:  # network hiccup: back off and retry
            if attempt == 3:
                raise
            print(f"  retry {url}: {error}", file=sys.stderr)
        time.sleep(2 * (attempt + 1))
    raise AssertionError("unreachable")


def surah_numbers() -> dict[str, int]:
    """Maps "سورة X" (as written in the data) to its number, from the Dart surah index."""
    source = SURAH_INDEX.read_text(encoding="utf-8")
    start = source.index("names = <String>[")
    body = source[start : source.index("];", start)]
    names = _DART_STRING.findall(body)
    if len(names) != 114:
        raise SystemExit(f"surah_index.dart: expected 114 names, found {len(names)}")
    return {f"سورة {name}": i + 1 for i, name in enumerate(names)}


def used_ayat() -> dict[int, set[int]]:
    numbers = surah_numbers()
    used: dict[int, set[int]] = {}
    for path in sorted(DATA_DIR.glob("volume_*.json")):
        volume = json.loads(path.read_text(encoding="utf-8"))
        for section in volume["sections"]:
            for block in section["blocks"]:
                if block["type"] != "quran":
                    continue
                surah = numbers.get(block["surah"].strip())
                if surah is None:
                    raise SystemExit(f"{path.name}: unknown surah name {block['surah']!r}")
                used.setdefault(surah, set()).update(a["n"] for a in block["ayat"])
    return used


def fetch_tafsir(tafsir_id: int, used: dict[int, set[int]]) -> tuple[dict[str, str], dict[str, str]]:
    """Returns (ayat, refs).

    Tafsir books often explain several ayat in one passage. Such a text is stored once, on the
    group's first ayah (its anchor); every other ayah of the group maps to the anchor in refs.
    """
    ayat: dict[str, str] = {}
    refs: dict[str, str] = {}
    for surah in sorted(used):
        listed = chapter_tafsir(tafsir_id, surah)
        anchors: dict[str, str] = {}  # text -> anchor key, to store shared passages once
        for aya in sorted(used[surah]):
            key = f"{surah}:{aya}"
            group = (key, listed[aya]) if listed.get(aya) else ayah_group(tafsir_id, key)
            if group is None:
                print(f"  missing {key}", file=sys.stderr)
                continue
            anchor = anchors.setdefault(group[1], group[0])
            ayat.setdefault(anchor, group[1])
            if anchor != key:
                refs[key] = anchor
    return ayat, refs


def chapter_tafsir(tafsir_id: int, surah: int) -> dict[int, str]:
    """Ayah -> text for the entries quran.com lists for a chapter (group anchors only)."""
    texts: dict[int, str] = {}
    page = 1
    while page:
        data = get_json(f"{QURAN_COM}/tafsirs/{tafsir_id}/by_chapter/{surah}?per_page=50&page={page}")
        for item in data["tafsirs"]:
            texts[int(item["verse_key"].split(":")[1])] = clean(item["text"])
        page = data["pagination"].get("next_page")
    return texts


def ayah_group(tafsir_id: int, key: str) -> tuple[str, str] | None:
    """(anchor key, text) of the passage that explains [key], or None if there is none."""
    data = get_json(f"{QURAN_COM}/tafsirs/{tafsir_id}/by_ayah/{key}", optional=True)
    if not data or not clean(data["tafsir"].get("text", "")):
        return None
    verses = sorted(data["tafsir"]["verses"], key=verse_order)
    return verses[0], clean(data["tafsir"]["text"])


def verse_order(key: str) -> tuple[int, int]:
    s, a = key.split(":")
    return int(s), int(a)


def fetch_translation(key: str, used: dict[int, set[int]]) -> dict[str, str]:
    result: dict[str, str] = {}
    for surah in sorted(used):
        for item in get_json(f"{QURANENC}/translation/sura/{key}/{surah}")["result"]:
            aya = int(item["aya"])
            text = clean(item["translation"], strip_footnotes=True)
            if aya in used[surah] and text:
                result[f"{surah}:{aya}"] = text
    return result


def translation_versions() -> dict[str, str]:
    listing = get_json(f"{QURANENC}/translations/list")["translations"]
    return {t["key"]: t["version"] for t in listing}


def write(file_id: str, meta: dict, ayat: dict[str, str], refs: dict[str, str] | None = None) -> None:
    payload = {"id": file_id, **meta, "ayat": {k: ayat[k] for k in sorted(ayat, key=verse_order)}}
    if refs:
        payload["refs"] = {k: refs[k] for k in sorted(refs, key=verse_order)}
    path = OUT_DIR / f"{file_id}.json"
    path.write_text(json.dumps(payload, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print(f"  -> {path.relative_to(ROOT)}: {len(ayat)} texts, {len(refs or {})} refs, {path.stat().st_size // 1024} KB")


def main() -> None:
    used = used_ayat()
    total = sum(len(a) for a in used.values())
    print(f"{total} ayat across {len(used)} surahs")
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    for file_id, tafsir_id, title, attribution in TAFSIRS:
        print(f"tafsir {title} (#{tafsir_id})")
        ayat, refs = fetch_tafsir(tafsir_id, used)
        write(file_id, {"title": title, "attribution": attribution, "version": f"quran.com/{tafsir_id}"}, ayat, refs)

    versions = translation_versions()
    for file_id, key, title in TRANSLATIONS:
        print(f"translation {key}")
        ayat = fetch_translation(key, used)
        meta = {"title": title, "attribution": "QuranEnc.com — موسوعة القرآن الكريم", "version": f"{key} {versions.get(key, '?')}"}
        write(f"translation_{file_id}", meta, ayat)


if __name__ == "__main__":
    main()
