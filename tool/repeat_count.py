"""Derives how many times a hadith / dua is to be repeated (e.g. «ثلاث مرات», «(٣ مرات)»).

Only unambiguous instructions are recognised, so a narration that merely *mentions* a number
("يفعل ذلك ثلاث مرات") or a note giving two different counts never gets a counter:
  * a note that opens with the count, e.g. «سبع مرات عند عيادة مريض…», «مائة مرة في يوم…»;
  * a bracketed count anywhere in the text or note, e.g. «(٣ مرات)», «(ثلاثًا)».
Returns 1 when no clear count is stated.
"""

from __future__ import annotations

import re

_WORDS = {
    "مرتين": 2, "مرتان": 2,
    "ثلاث": 3, "ثلاثا": 3, "ثلاثًا": 3, "ثلاثاً": 3,
    "أربع": 4, "أربعا": 4, "أربعًا": 4, "أربعاً": 4,
    "خمس": 5, "خمسا": 5, "خمسًا": 5, "خمساً": 5,
    "سبع": 7, "سبعا": 7, "سبعًا": 7, "سبعاً": 7,
    "عشر": 10, "عشرا": 10, "عشرًا": 10, "عشراً": 10,
    "مائة": 100, "مئة": 100,
}
_DIGITS = str.maketrans("٠١٢٣٤٥٦٧٨٩", "0123456789")

_WORD_ALT = "|".join(sorted(map(re.escape, _WORDS), key=len, reverse=True))
# A count: digits followed by «مرة/مرات» (so references like «(5016)» never match), or a number
# word optionally followed by «مرة/مرات».
_COUNT = rf"(?:(?P<n>[0-9٠-٩]+)\s*(?:مرات|مرة)|(?P<w>{_WORD_ALT})(?:\s*(?:مرات|مرة))?)"
_LEADING = re.compile(rf"^\(?\s*{_COUNT}(?=$|[\s،,.؛)])")
_BRACKETED = re.compile(rf"\(\s*{_COUNT}\s*\)")
_ANY_COUNT = re.compile(rf"(?<!\w){_COUNT}(?!\w)")


def _value(match: re.Match) -> int:
    if word := match.group("w"):
        return _WORDS[word]
    return int(match.group("n").translate(_DIGITS))


def repeat_count(text: str, note: str | None) -> int:
    note = (note or "").strip()
    # Two different counts in the note (e.g. «باسم الله ثلاثًا، ثم الدعاء الآخر سبع مرات») are ambiguous.
    if len({_value(m) for m in _ANY_COUNT.finditer(note)}) > 1:
        return 1
    match = _LEADING.match(note) or _BRACKETED.search(note) or _BRACKETED.search(text)
    if not match:
        return 1
    value = _value(match)
    return value if value > 1 else 1


def annotate_repeats(volume: dict) -> None:
    """Adds `repeat` to every hadith / dua block that states a count (omitted when 1)."""
    for section in volume["sections"]:
        for block in section["blocks"]:
            if block["type"] in ("hadith", "dua"):
                count = repeat_count(block["text"], block["note"])
                if count > 1:
                    block["repeat"] = count


if __name__ == "__main__":  # Self-check: python tool/repeat_count.py
    cases = [
        ("", "ثلاث مرات صباحًا وثلاثًا مساءً.", 3),
        ("", "سبع مرات عند عيادة مريض لم يحضر أجله.", 7),
        ("", "مائة مرة في يوم؛ ورد فضل الحفظ.", 100),
        ("", "يضع يده ويقول «باسم الله» ثلاثًا، ثم الدعاء الآخر سبع مرات.", 1),
        ("… يفعل ذلك ثلاث مرات.", None, 1),
        ("أستغفر الله (٣ مرات)", None, 3),
        ("", "(ثلاثًا)", 3),
        ("", "١٠ مرات بعد الصلاة", 10),
        ("", "مرة واحدة", 1),
        ("", "سبحان الله", 1),
        ("", "عشرة أيام", 1),
        ("نص (5016)", "رواه البخاري (2709)", 1),
    ]
    for text, note, expected in cases:
        got = repeat_count(text, note)
        assert got == expected, (text, note, got, expected)
    print(f"repeat_count: {len(cases)} cases OK")
