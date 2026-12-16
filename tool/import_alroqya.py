"""Imports the thematic ayah collections in docs/رقية/*.pdf (alroqya.com, الشيخ خالد الحبشي).

Only *which* ayat each collection lists is taken from the PDFs; their commentary on the
effect of the ayat is deliberately not imported. The Quranic text itself is copied verbatim
from the same Uthmani source as the rest of the app (qurantext-uthmani.def, TeX Live), never
retyped or OCR'd.

How ayat are identified
  * Most PDFs set the Quran in the King Fahd Complex page fonts (QCF_P001 … QCF_P604): font
    QCF_Pnnn is Mushaf page nnn and every glyph is one word of that page. quran.com's
    `code_v1` field gives the same (page, glyph) -> word table, so each glyph maps to exactly
    one word of one ayah. Some PDFs embed an older font build whose codes from U+FBB2 on are
    33 code points lower; the encoding is chosen per page by which one matches better.
  * An ayah is taken when at least MIN_SHARE of its words are present (shorter quotes of a
    long ayah bring in the whole ayah); a single missing ayah between two taken ones of the
    same passage is filled in.
  * العلم-والحكمة.pdf is plain text with «[السورة: الآية]» references, which are parsed.

Outputs (then run tool/convert_docs.py and tool/fetch_tafsir.py):
  * tool/extra/volume_34.json … volume_41.json — new thematic volumes;
  * tool/extra/supplements.json — ayat appended to existing volumes (only ayat that volume
    does not already contain), applied by convert_docs.py.

Requires PyMuPDF. Run from the project root:  python tool/import_alroqya.py
"""

from __future__ import annotations

import glob
import json
import os
import re
import sys
import urllib.request
from collections import OrderedDict, defaultdict

import pymupdf

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PDF_DIR = os.path.join(ROOT, "docs", "رقية")
EXTRA_DIR = os.path.join(ROOT, "tool", "extra")
DATA_DIR = os.path.join(ROOT, "assets", "data")
CACHE = os.path.join(ROOT, "tool", ".cache")
SURAH_INDEX = os.path.join(ROOT, "lib", "data", "quran", "surah_index.dart")

MIN_SHARE = 0.2      # share of an ayah's words that must appear for it to count
MAX_BLOCK = 12       # ayat per passage card
OLD_FONT_SHIFT = 0x21

SOURCE = "الشيخ خالد الحبشي (الموقع الرسمي alroqya.com)"
INTRO = (
    "منهج القراءة: آيات هذا المجلد مختارة لموضوعها، وجمعها وترتيبها من مجموعات " + SOURCE + "، "
    "مع الاقتصار على الآيات دون ما صاحبها في الأصل من شروح. ولا يدل اختيارها أو ترتيبها على رقية "
    "مخصوصة ثابتة إلا فيما ورد به النص، ولا يلزم قراءتها كلها."
)
GUIDANCE = [
    "يقرأ المسلم ما تيسر من هذه الآيات بتدبر وحضور قلب، ويكفيه بعضها؛ فالرقية دعاء وسبب، والشفاء بيد الله وحده.",
    "المصدر: اختيار الآيات وترتيبها من مجموعات " + SOURCE + ". "
    "والنص القرآني منقول بالرسم العثماني من المصدر المعتمد في التطبيق، وأرقام الآيات بحسب مصحف المدينة.",
]
SUPPLEMENT_NOTE = "آيات إضافية مختارة في الموضوع، من جمع " + SOURCE + "."

# New volumes: id, title, description, [(section title, [pdf files])].
VOLUMES = [
    (34, "آيات الوعيد والعذاب",
     "آيات الوعيد للكافرين والظالمين، وأوصاف عذاب الآخرة والنار، تذكيرًا بعاقبة المعاصي وتعظيمًا لحدود الله.",
     [("آيات الوعيد والعذاب", ["azab_view.pdf"]), ("آيات النار وحرّها", ["harq_view.pdf"])]),
    (35, "آيات الخلق وعظمة الله",
     "آيات التفكر في خلق السماوات والأرض والإنسان، الدالة على عظمة الخالق وقدرته وتفرده بالخلق والتدبير.",
     [("آيات الخلق وعظمة الله", ["khalq_view.pdf"])]),
    (36, "آيات الملائكة",
     "ما ورد في القرآن عن الملائكة: خلقهم وصفاتهم وعبادتهم وأعمالهم، وتأييدهم للمؤمنين بإذن الله.",
     [("آيات الملائكة", ["malyka_view.pdf"])]),
    (37, "آيات الجن والشياطين",
     "ما ورد في القرآن عن الجن والشياطين: خلقهم وتكليفهم، وعداوة الشيطان للإنسان وضعف كيده، والاستعاذة بالله منه.",
     [("آيات الجن والشياطين", ["jn_shytn_print.pdf"])]),
    (38, "آيات أهل الكتاب",
     "آيات خطاب أهل الكتاب ودعوتهم إلى التوحيد، وما قصه القرآن من أخبار بني إسرائيل والنصارى، بيانًا وإقامةً للحجة.",
     [("بنو إسرائيل واليهود", ["yahod_view.pdf"]), ("النصارى", ["nasara_view.pdf"])]),
    (39, "آيات النصر والعزة",
     "آيات وعد الله عباده بالنصر والفتح، وعزته وقهره فوق عباده، وأخبار نصره لأنبيائه والمؤمنين.",
     [("الفتح والنصر", ["fath_nasr_print.pdf"]), ("القتال ونصر المؤمنين", ["harb_view.pdf"]),
      ("القهر والعزة", ["kahr_2.pdf"])]),
    (40, "آيات الأسرة والأرحام",
     "آيات الزواج والطلاق وصلة الأرحام وبر الوالدين، وما شرعه الله من حقوق وآداب لاستقرار الأسرة.",
     [("الزواج والطلاق والأرحام", ["talak_print.pdf"]), ("بر الوالدين", ["fathers_print.pdf"])]),
    (41, "آيات العلم والحكمة",
     "آيات فضل العلم والحكمة، والتعلم والتذكر وتدبر القرآن والإنصات له، والدعاء بزيادة العلم.",
     [("آيات العلم والحكمة", ["العلم-والحكمة.pdf"])]),
]

# Collections that match an existing volume: their missing ayat are appended to it.
SUPPLEMENTS = {
    7: ["sihr_view.pdf"],                     # السحر وإبطاله
    8: ["eye_view.pdf"],                      # العين والحسد
    13: ["hosoon_view.pdf"],                  # الحفظ والتحصين
    14: ["shifa_view.pdf"],                   # الشفاء
    17: ["sabr_view.pdf"],                    # الصبر والفرج
    18: ["ehyaa_view.pdf"],                   # الرجاء وعدم اليأس
    19: ["zolm_view.pdf"],                    # دفع الظلم
    21: ["zina_view.pdf", "tamato_view.pdf"], # العفة وحفظ النفس
    23: ["rizq_view.pdf"],                    # البركة والرزق
}

ARABIC_DIGITS = str.maketrans("0123456789", "٠١٢٣٤٥٦٧٨٩")


# ---------------------------------------------------------------- sources

def cached(name: str, url: str) -> str:
    path = os.path.join(CACHE, name)
    if not os.path.exists(path):
        os.makedirs(CACHE, exist_ok=True)
        req = urllib.request.Request(url, headers={"User-Agent": "RuqyaApp-DataBuilder/1.0"})
        with urllib.request.urlopen(req, timeout=120) as resp, open(path, "wb") as fh:
            fh.write(resp.read())
    return path


def surah_names() -> list[str]:
    src = open(SURAH_INDEX, encoding="utf-8").read()
    names = re.findall(r"'([^']+)'", src.split("names = <String>[")[1].split("];")[0])
    assert len(names) == 114
    return names


def verse_counts() -> list[int]:
    path = cached("chapters.json", "https://api.quran.com/api/v4/chapters?language=ar")
    return [c["verses_count"] for c in json.load(open(path, encoding="utf-8"))["chapters"]]


def uthmani_text(counts: list[int]) -> dict[str, str]:
    path = os.path.join(CACHE, "qurantext-uthmani.def")
    if not os.path.exists(path):
        raise SystemExit(f"Missing {path}: extract quran/tex/qurantext-uthmani.def from "
                         "https://mirrors.ctan.org/macros/unicodetex/latex/quran.zip")
    lines = [l for l in open(path, encoding="utf-8").read().splitlines() if l.startswith("\\qt@newcmd")]
    keys = [f"{s}:{a}" for s, n in enumerate(counts, 1) for a in range(1, n + 1)]
    assert len(keys) == len(lines) == 6236
    text = {}
    for key, line in zip(keys, lines):
        body = line.split("{", 1)[1].rsplit("}", 1)[0]
        body = re.sub(r"\\qt@no\{[^}]*\}", "", body).replace("\\basmalah", "").strip()
        assert "\\" not in body, key
        text[key] = body
    return text


def word_glyphs(counts: list[int]) -> dict[str, list]:
    path = os.path.join(CACHE, "words_v1.json")
    if not os.path.exists(path):
        words = {}
        for surah in range(1, 115):
            page = 1
            while page:
                url = (f"https://api.quran.com/api/v4/verses/by_chapter/{surah}?words=true"
                       f"&word_fields=code_v1,v1_page&per_page=50&page={page}")
                req = urllib.request.Request(url, headers={"User-Agent": "RuqyaApp-DataBuilder/1.0"})
                data = json.load(urllib.request.urlopen(req, timeout=60))
                for v in data["verses"]:
                    words[v["verse_key"]] = [(w["code_v1"], w["v1_page"], w["char_type_name"]) for w in v["words"]]
                page = data["pagination"]["next_page"]
        with open(path, "w", encoding="utf-8") as fh:
            json.dump(words, fh, ensure_ascii=False)
    return json.load(open(path, encoding="utf-8"))


# ---------------------------------------------------------------- PDF parsing

class GlyphIndex:
    def __init__(self, words: dict[str, list]):
        self.index: dict[tuple[int, str], tuple[str, int]] = {}
        self.length = {k: len(ws) for k, ws in words.items()}
        for key, ws in words.items():
            for i, (code, page, _) in enumerate(ws):
                for ch in code:
                    if not ch.isspace():
                        self.index[(page, ch)] = (key, i)

    def ayat(self, path: str) -> list[str]:
        stream: list[tuple[int, str]] = []
        for page in pymupdf.open(path):
            for block in page.get_text("dict")["blocks"]:
                for line in block.get("lines", []):
                    for span in line["spans"]:
                        m = re.match(r"QCF_P(\d+)", span["font"])
                        if m:
                            p = int(m.group(1))
                            stream += [(p, c) for c in span["text"] if not c.isspace() and c not in "ﭽﭼ"]

        def shifted(c: str) -> str:
            return chr(ord(c) + OLD_FONT_SHIFT) if ord(c) >= 0xFBB2 else c

        by_page = defaultdict(list)
        for p, c in stream:
            by_page[p].append(c)
        old_font = {
            p: sum((p, shifted(c)) not in self.index for c in cs) < sum((p, c) not in self.index for c in cs)
            for p, cs in by_page.items()
        }
        seen: "OrderedDict[str, set[int]]" = OrderedDict()
        for p, c in stream:
            hit = self.index.get((p, shifted(c) if old_font[p] else c))
            if hit:
                seen.setdefault(hit[0], set()).add(hit[1])
        keep = [k for k, ix in seen.items() if len(ix) / self.length[k] >= MIN_SHARE]
        # Fill a single missing ayah inside a continuous passage.
        out, taken = [], set(keep)
        for key in keep:
            out.append(key)
            s, a = map(int, key.split(":"))
            gap, after = f"{s}:{a + 1}", f"{s}:{a + 2}"
            if after in taken and gap not in taken and gap in self.length:
                out.append(gap)
                taken.add(gap)
        return out


def text_reference_ayat(path: str, names: list[str]) -> list[str]:
    number = {re.sub(r"\s", "", n): i + 1 for i, n in enumerate(names)}
    text = "\n".join(p.get_text() for p in pymupdf.open(path))
    out: list[str] = []
    for name, nums in re.findall(r"\[\s*([^\[\]:]+?)\s*:\s*([\d٠-٩\s\-–]+?)\s*\]", text):
        surah = number.get(re.sub(r"\s", "", name))
        if surah is None:
            raise SystemExit(f"{os.path.basename(path)}: unknown surah {name!r}")
        ns = [int(x) for x in re.findall(r"\d+", nums)]
        for a in range(ns[0], ns[-1] + 1):
            out.append(f"{surah}:{a}")
    return out


# ---------------------------------------------------------------- output

def blocks_for(keys: list[str], names: list[str], text: dict[str, str]) -> list[dict]:
    blocks: list[dict] = []
    for key in keys:
        s, a = map(int, key.split(":"))
        last = blocks[-1] if blocks else None
        if last and last["_s"] == s and last["ayat"][-1]["n"] == a - 1 and len(last["ayat"]) < MAX_BLOCK:
            last["ayat"].append({"n": a, "text": text[key]})
        else:
            blocks.append({"type": "quran", "_s": s, "surah": f"سورة {names[s - 1]}", "ayat": [{"n": a, "text": text[key]}]})
    for b in blocks:
        del b["_s"]
        first, last = b["ayat"][0]["n"], b["ayat"][-1]["n"]
        b["range"] = (f"الآية {first}" if first == last else f"الآيات {first}–{last}").translate(ARABIC_DIGITS)
    # Key order: type, surah, range, ayat (matches the converter's output).
    return [{"type": b["type"], "surah": b["surah"], "range": b["range"], "ayat": b["ayat"]} for b in blocks]


def quran_keys(blocks: list[dict], number: dict[str, int]) -> set[str]:
    return {f"{number[b['surah']]}:{a['n']}" for b in blocks if b["type"] == "quran" for a in b["ayat"]}


def existing_keys(volume_id: int, names: list[str], previous: dict) -> set[str]:
    """Ayat the volume has from its own source (assets minus a previous run's supplement)."""
    number = {f"سورة {n}": i + 1 for i, n in enumerate(names)}
    volume = json.load(open(os.path.join(DATA_DIR, f"volume_{volume_id:02d}.json"), encoding="utf-8"))
    have = quran_keys([b for s in volume["sections"] for b in s["blocks"]], number)
    return have - quran_keys(previous.get(str(volume_id), {}).get("blocks", []), number)


def main() -> int:
    names = surah_names()
    counts = verse_counts()
    text = uthmani_text(counts)
    glyphs = GlyphIndex(word_glyphs(counts))

    def ayat_of(pdf: str) -> list[str]:
        path = os.path.join(PDF_DIR, pdf)
        keys = glyphs.ayat(path) or text_reference_ayat(path, names)
        if not keys:
            raise SystemExit(f"No ayat found in {pdf}")
        return keys

    report = []
    for vid, title, description, sections in VOLUMES:
        used: set[str] = set()
        out_sections = []
        for section_title, pdfs in sections:
            keys = []
            for pdf in pdfs:
                for k in ayat_of(pdf):
                    if k not in used:
                        used.add(k)
                        keys.append(k)
            out_sections.append({"kind": "quran", "title": section_title, "note": None,
                                 "blocks": blocks_for(keys, names, text)})
        out_sections.append({"kind": "guidance", "title": "طريقة القراءة والتنبيهات", "note": None,
                             "blocks": [{"type": "text", "text": t} for t in GUIDANCE]})
        volume = {"id": vid, "title": title, "description": description, "intro": INTRO, "sections": out_sections}
        with open(os.path.join(EXTRA_DIR, f"volume_{vid}.json"), "w", encoding="utf-8") as fh:
            json.dump(volume, fh, ensure_ascii=False, indent=1)
        report.append(f"volume {vid} {title}: {len(used)} ayat")

    supplements_path = os.path.join(EXTRA_DIR, "supplements.json")
    previous = json.load(open(supplements_path, encoding="utf-8")) if os.path.exists(supplements_path) else {}
    supplements = {}
    for vid, pdfs in SUPPLEMENTS.items():
        have = existing_keys(vid, names, previous)
        keys = []
        for pdf in pdfs:
            for k in ayat_of(pdf):
                if k not in have:
                    have.add(k)
                    keys.append(k)
        supplements[str(vid)] = {"note": SUPPLEMENT_NOTE, "blocks": blocks_for(keys, names, text)}
        report.append(f"supplement → volume {vid}: +{len(keys)} ayat")
    with open(supplements_path, "w", encoding="utf-8") as fh:
        json.dump(supplements, fh, ensure_ascii=False, indent=1)

    print("\n".join(report))
    return 0


if __name__ == "__main__":
    sys.exit(main())
