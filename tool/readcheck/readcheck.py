"""Check reader-facing text and reports using the Python standard library."""

import argparse
import base64
import binascii
import colorsys
import json
import math
import re
import shutil
import struct
import subprocess
import sys
import zlib
from dataclasses import asdict, dataclass
from datetime import date, datetime, timedelta, timezone
from html.parser import HTMLParser
from pathlib import Path


SENTENCE_WARN_WORDS = 28
SENTENCE_ERROR_WORDS = 40
PARAGRAPH_SENTENCES = 4
PARAGRAPH_WORDS = 75
DENSE_WARN_TOKENS = 4
DENSE_ERROR_TOKENS = 7
HASH_MIN_LENGTH = 7
HASH_MAX_LENGTH = 40
PLAIN_NUMBER_DIGITS = 3
JARGON_ERROR_TERMS = 5
SHORT_REPLY_CHARS = 200
SUGGESTION_MIN_ITEMS = 2
SUGGESTION_MAX_ITEMS = 3
SUGGESTION_MAX_WORDS = 18
TIME_CONTEXT_WORDS = 5
FUTURE_MINUTES = 15
PAGE_MAX_LUMINANCE = 0.25
MIN_CONTRAST = 4.5
IMAGE_MAX_LUMINANCE = 0.5
IMAGE_BORDER_FRACTION = 0.03
EMBEDDED_PNG_MIN_WIDTH = 150
PNG_MAX_PIXELS = 16_000_000
FALLBACK_IMAGE_SIZE = 64
PDF_MAX_PAGES = 5
PDF_DPI = 20
EXCERPT_CHARS = 100
ERROR_WEIGHT = 3
PROGRAM_TIMEOUT_SECONDS = 30

JARGON = """
idempotent, upstream, downstream, regression, refactor, rebase, cherry-pick,
worktree, SHA, stdout, stderr, env var, payload, endpoint, schema, migration,
flaky, deps, artifact, mutex, race condition, heuristic, deterministic, TTL,
cron, systemd, daemon, CLI, API, JSON, YAML, repo, lint, linter, CI, monorepo,
namespace, runtime, latency, throughput, regex, fallback, codepath, stack trace,
segfault, OOM, PID, SSH, HEAD, exit code, nonzero, backfill, dedupe, upsert,
hook, webhook, middleware
"""
JARGON = tuple(term.strip() for term in JARGON.split(","))
WEEKDAYS = "Monday Tuesday Wednesday Thursday Friday Saturday Sunday".split()
MONTHS = "January February March April May June July August September October November December".split()
ZONE_OFFSETS = {"UTC": 0, "GMT": 0, "Z": 0, "BRT": -3, "CET": 1, "MSK": 3}

FENCE = re.compile(r"^\s*(`{3,}|~{3,})(.*)$")
INLINE_CODE = re.compile(r"(?<!`)(?P<ticks>`+)(?!`).*?(?<!`)(?P=ticks)(?!`)", re.S)
ITEM = re.compile(r"^\s*(?:[-+*]|\d+[.)])\s+")
WORD = re.compile(r"[^\W_]+(?:['’\-][^\W_]+)*", re.UNICODE)
HEADING = re.compile(r"^\s*#{1,6}\s+")
SUGGESTED_HEADING = re.compile(r"^\*{0,2}Suggested replies:?\*{0,2}\s*$", re.I)
SUGGESTED_ITEM = re.compile(r"^(\s*)(\d+)[.)]\s+(\S.*)$")
# A question TO the reader (the agent asking), not a question the reader asks: "Why is it red?" is a fine offer.
QUESTION_START = re.compile(
    r"^(?:should (?:i|we)|shall (?:i|we)|do you|would you|want me to|may i|can i|is it ok(?:ay)?|ok(?:ay)? to|"
    r"are you|did you)\b", re.I
)
APPROVAL = re.compile(r"\b(?:approv(?:e|al)|permission|go[- ]ahead|give the go|sign off|okay to|allowed to)\b", re.I)
AGENT_VOICE = re.compile(r"^(?:I['’]ll|I will|I can|Let me|We will)\b", re.I)
EXPLANATION = re.compile(r"\b(?:which means|that is|i\.e\.|meaning\b)", re.I)
QUOTE = re.compile(r'“[^”]*”|‘[^’]*’|"[^"\n]*"|(?<!\w)\'[^\'\n]*\'(?!\w)')
POSSESSIVE = re.compile(
    r"\b(?:his|her|their)\s+(?:(?:own|new|old|current)\s+)?"
    r"(?:phone|device|tablet|laptop|computer|machine|account|build|app|copy|data|files|settings)\b",
    re.I,
)

ISO_DATE = r"\d{4}-\d{2}-\d{2}"
ISO_TIME = r"[Tt ]\d{2}:\d{2}(?::\d{2}(?:[.,]\d+)?)?(?:[Zz]|[+-]\d{2}:?\d{2})?"
ISO_VALUE = re.compile(rf"\b{ISO_DATE}(?:{ISO_TIME})?(?!\w)")
CLOCK_VALUE = r"(?P<hour>\d{1,2}):(?P<minute>\d{2})(?::(?P<second>\d{2}))?"
CLOCK = re.compile(rf"(?<![\w:]){CLOCK_VALUE}(?![\d:])")
ZONE = "|".join(ZONE_OFFSETS)
CLOCK_PAIR = re.compile(
    rf"\b(\d{{1,2}}:\d{{2}})\s*({ZONE})\s*\(\s*(\d{{1,2}}:\d{{2}})\s*({ZONE})\s*\)", re.I
)
WEEKDAY = "|".join(day + "|" + day[:3] for day in WEEKDAYS)
MONTH = "|".join(month + "|" + month[:3] for month in MONTHS)
DATED_DAY = rf"(?:{ISO_DATE}|\d{{1,2}}\s+(?:{MONTH})\.?\s+\d{{4}})"
WEEKDAY_DATE = re.compile(
    rf"\b(?:(?P<before>{WEEKDAY})\.?[ ,(]+(?P<after_date>{DATED_DAY})"
    rf"|(?P<before_date>{DATED_DAY})[ ,(]+(?P<after>{WEEKDAY})\.?)\b", re.I
)
PAST_CONTEXT = {"at", "since", "finished", "ran", "merged", "started"}
HASH = (
    rf"(?<![\w#])(?=[a-fA-F0-9]*[0-9])(?=[a-fA-F0-9]*[a-fA-F])"
    rf"[a-fA-F0-9]{{{HASH_MIN_LENGTH},{HASH_MAX_LENGTH}}}(?!\w)"
)
PATH = r"(?<![\w/])(?:[\w.+@~-]+/|~/|/)[\w.+@~-]+(?:/[\w.+@~-]+)*/*"
VERSION = r"\bv?\d+(?:\.\d+){2,}(?:[-+][\w.-]*\w)?\b"
UNIT = (
    r"(?:[kmgt]i?b|bytes?|ms|msecs?|s|secs?|seconds?|mins?|minutes?|hrs?|hours?|days?|"
    r"hz|khz|mhz|ghz|px|pt|em|rem|km|cm|mm|m|kg|mg|g|ml|l|dpi|fps|°[cf])\b|%"
)
NUMBER = rf"\b(?:\d+(?:[.,]\d+)?\s*(?:{UNIT})|\d{{{PLAIN_NUMBER_DIGITS},}}(?:[.,]\d+)?)"
CODE_TOKEN = re.compile(
    rf"(?P<date>{ISO_VALUE.pattern})|(?P<path>{PATH})|(?P<hash>{HASH})"
    rf"|#\d+\b|{VERSION}|{NUMBER}(?!\w)", re.I
)
PATH_OR_HASH = re.compile(rf"{PATH}|{HASH}")
URL = re.compile(r"\bhttps?://\S+")
ABBREVIATION = re.compile(r"\b(?:i\.e\.|e\.g\.|etc\.|vs\.|Mr\.|Mrs\.|Dr\.|[A-Z]\.)", re.I)


@dataclass
class Finding:
    severity: str
    rule: str
    message: str
    excerpt: str = ""


def finding(severity, rule, message, excerpt=""):
    excerpt = " ".join(excerpt.split())
    if len(excerpt) > EXCERPT_CHARS:
        excerpt = excerpt[:EXCERPT_CHARS - 1] + "…"
    return Finding(severity, rule, message, excerpt)


def mask(pattern, text, glyph=" "):
    return pattern.sub(lambda match: glyph * len(match[0]), text)


def strip_fences(text):
    lines = []
    opener = ""
    for line in text.splitlines():
        fence = FENCE.match(line)
        if opener:
            if fence and fence[1].startswith(opener) and not fence[2].strip():
                opener = ""
            continue
        if fence:
            opener = fence[1]
            lines.append("")
        else:
            lines.append(line)
    return "\n".join(lines)


def table_row(line):
    return "|" in line and (
        line.strip().startswith("|") or line.strip().endswith("|")
        or bool(re.fullmatch(r"\s*[:|\-\s]+", line))
    )


def paragraphs(text):
    current = []
    lines = text.splitlines()
    # A table can omit its outer pipes when it has a Markdown delimiter row.
    delimiter = re.compile(r"\s*\|?\s*:?-+:?\s*(?:\|\s*:?-+:?\s*)+\|?\s*")
    table_lines = set()
    for index, line in enumerate(lines):
        if index and "|" in lines[index - 1] and delimiter.fullmatch(line):
            table_lines.update((index - 1, index))
            for row in range(index + 1, len(lines)):
                if "|" not in lines[row] or ITEM.match(lines[row]):
                    break
                table_lines.add(row)
    for index, line in enumerate(lines):
        is_table = index in table_lines or table_row(line)
        separate = not line.strip() or ITEM.match(line) or is_table or HEADING.match(line)
        if separate and current:
            yield "\n".join(current), False
            current = []
        if is_table:
            yield line, True
        elif HEADING.match(line):
            continue
        elif line.strip():
            current.append(ITEM.sub("", line, count=1))
    if current:
        yield "\n".join(current), False


def sentences(paragraph):
    protected = mask(INLINE_CODE, paragraph, "x")

    def protect_punctuation(match):
        # Keep punctuation at the end of a token visible to the sentence splitter.
        token = match[0].rstrip(".!?")
        return "x" * len(token) + match[0][len(token):]

    protected = CODE_TOKEN.sub(protect_punctuation, protected)
    protected = mask(ABBREVIATION, protected, "x")
    start = 0
    for match in re.finditer(r"""[.!?]+["'”’)*\]]*(?=\s|$)""", protected):
        yield paragraph[start:match.end()].strip()
        start = match.end()
    if paragraph[start:].strip():
        yield paragraph[start:].strip()


def word_count(text):
    protected = INLINE_CODE.sub(" code ", text)
    protected = CODE_TOKEN.sub(" token ", protected)
    return len(WORD.findall(protected))


def code_count(text):
    return len(INLINE_CODE.findall(text)) + sum(1 for _ in CODE_TOKEN.finditer(mask(INLINE_CODE, text)))


def whole_terms(terms):
    alternatives = sorted({term.strip() for term in terms if term.strip()}, key=lambda term: (-len(term), term))
    return re.compile(r"(?<!\w)(?:" + "|".join(map(re.escape, alternatives)) + r")(?!\w)", re.I)


def check_suggestions(text):
    lines = text.splitlines()
    if len(lines) == 1 and len(lines[0]) < SHORT_REPLY_CHARS:
        return
    headings = [index for index, line in enumerate(lines) if SUGGESTED_HEADING.fullmatch(line)]
    if not headings:
        yield finding("ERROR", "sr-missing", "End the reply with a Suggested replies list.")
        return
    items = []
    for line in lines[headings[0] + 1:]:
        match = SUGGESTED_ITEM.fullmatch(line)
        if match:
            items.append((match[2], match[3], len(match[1]) + len(match[2]) + 2))
        elif line.strip():
            if items and len(line) - len(line.lstrip()) >= items[-1][2]:
                number, previous, indent = items[-1]
                items[-1] = (number, previous + " " + line.strip(), indent)
            else:
                yield finding("ERROR", "sr-not-last", "Put other text before the suggested replies.", line)
                break
    numbers = [number for number, _, _ in items]
    if not SUGGESTION_MIN_ITEMS <= len(items) <= SUGGESTION_MAX_ITEMS or numbers != [
        str(number) for number in range(1, len(items) + 1)
    ]:
        yield finding("ERROR", "sr-count", f"Number {SUGGESTION_MIN_ITEMS} or {SUGGESTION_MAX_ITEMS} offers in order.")
    for _, item, _ in items:
        plain = item.strip("*_ \"“”")
        if QUESTION_START.match(plain):
            yield finding("ERROR", "sr-question", "Write this offer as a request the reader could send.", item)
        if APPROVAL.search(plain):
            yield finding("ERROR", "sr-approval", "Remove the request for approval.", item)
        if AGENT_VOICE.match(plain):
            yield finding("WARN", "sr-agent-voice", "Use the reader's voice for this offer.", item)
        if word_count(plain) > SUGGESTION_MAX_WORDS:
            yield finding("WARN", "sr-long", f"Keep this offer to {SUGGESTION_MAX_WORDS} words or fewer.", item)


def parse_iso(value):
    if not ISO_VALUE.fullmatch(value):
        raise ValueError("Use an ISO date or timestamp.")
    if len(value) == len("2000-01-01"):
        return datetime.combine(date.fromisoformat(value), datetime.min.time(), timezone.utc)
    value = re.sub(r"[Zz]$", "+00:00", value.replace(",", "."))
    # Python 3.9 needs a colon in a numeric offset and 3 or 6 fractional digits.
    offset = re.search(r"([+-])(\d{2}):?(\d{2})$", value[11:])
    if offset:
        if int(offset[2]) > 23 or int(offset[3]) > 59:
            raise ValueError("Invalid UTC offset")
        value = value[:11 + offset.start()] + f"{offset[1]}{offset[2]}:{offset[3]}"
    value = re.sub(r"\.(\d+)", lambda match: "." + match[1][:6].ljust(6, "0"), value)
    result = datetime.fromisoformat(value)
    return result if result.tzinfo else result.replace(tzinfo=timezone.utc)


def clock_minutes(match):
    hour, minute, second = (int(value or 0) for value in match.groups())
    if hour >= 24 or minute >= 60 or second >= 60:
        raise ValueError("Invalid clock time")
    return hour * 60 + minute


def check_times(text, now):
    for match in ISO_VALUE.finditer(text):
        try:
            value = parse_iso(match[0])
        except (ValueError, OverflowError):
            yield finding("ERROR", "time-invalid", "Use a valid date and time.", match[0])
            continue
        before = WORD.findall(text[:match.start()].lower())[-TIME_CONTEXT_WORDS:]
        try:
            later = value - now > timedelta(minutes=FUTURE_MINUTES)
        except OverflowError:
            later = False
        if later and PAST_CONTEXT.intersection(before):
            yield finding("WARN", "time-future", "This time is still ahead of the clock.", match[0])

    without_iso = mask(ISO_VALUE, text)
    for match in CLOCK.finditer(without_iso):
        try:
            clock_minutes(match)
        except ValueError:
            yield finding("ERROR", "time-invalid", "Use a valid clock time.", match[0])

    for match in WEEKDAY_DATE.finditer(text):
        weekday = (match["before"] or match["after"])[:3].lower()
        written_date = match["before_date"] or match["after_date"]
        try:
            if re.fullmatch(ISO_DATE, written_date):
                actual = date.fromisoformat(written_date)
            else:
                day, month, year = written_date.split()
                number = next(index for index, name in enumerate(MONTHS, 1) if name[:3].lower() == month[:3].lower())
                actual = date(int(year), number, int(day))
        except ValueError:
            if not re.fullmatch(ISO_DATE, written_date):
                yield finding("ERROR", "time-invalid", "Use a valid calendar date.", written_date)
            continue
        expected = WEEKDAYS[actual.weekday()]
        if weekday != expected[:3].lower():
            yield finding("ERROR", "time-weekday", f"This date falls on {expected}.", match[0])

    for match in CLOCK_PAIR.finditer(text):
        try:
            first = clock_minutes(CLOCK.fullmatch(match[1])) - ZONE_OFFSETS[match[2].upper()] * 60
            second = clock_minutes(CLOCK.fullmatch(match[3])) - ZONE_OFFSETS[match[4].upper()] * 60
        except ValueError:
            continue
        if (first - second) % (24 * 60):
            yield finding("ERROR", "time-offset", "These times disagree after accounting for the time zones.", match[0])


def check_reader(text, readers):
    if not any(name.strip() for name in readers):
        return
    prose = "\n".join(line for line in text.splitlines() if not line.lstrip().startswith(">"))
    prose = mask(QUOTE, mask(INLINE_CODE, prose))
    matches = list(whole_terms(readers).finditer(prose))
    if matches:
        for match in matches + list(POSSESSIVE.finditer(prose)):
            yield finding("WARN", "third-person", "Address the reader directly.", match[0])


# The lead: IDs and paths here hide the main point. Later in the text they are fine.
LEAD_SENTENCES = 2
# A reference list tucked at the very end ("Changes: #964, #965.") is where IDs belong.
REFERENCE_LABEL = re.compile(r"^\s*(?:[-*+]\s+)?\**[A-Za-z][\w ]{0,30}:\**\s")
# A bold lead-in such as "**What was not checked:**" works as a heading, not as words of the sentence.
LEAD_LABEL = re.compile(r"^\s*(?:[-*+]\s+|\d+[.)]\s+)?\*\*[^*\n]{1,60}\*\*:?\s*")


def check_prose(text, jargon_extra, now):
    yield from _check_prose(text, whole_terms((*JARGON, *jargon_extra)), now)


def _check_prose(text, jargon, now):
    unexplained = {}
    blocks = list(paragraphs(text))
    for index, (paragraph, is_table) in enumerate(blocks):
        parts = [paragraph] if is_table else list(sentences(paragraph))
        if index == 0:
            for match in PATH_OR_HASH.finditer(mask(URL, " ".join(parts[:LEAD_SENTENCES]))):
                yield finding("WARN", "ids-early", "Move this path or commit ID out of the opening sentences.", match[0])
        if not is_table and (len(parts) > PARAGRAPH_SENTENCES or word_count(paragraph) > PARAGRAPH_WORDS):
            yield finding("WARN", "paragraph-long", "Break this paragraph into smaller ideas.", paragraph)
        for position, sentence in enumerate(parts):
            words = word_count(LEAD_LABEL.sub("", sentence, count=1))
            if not is_table and words > SENTENCE_WARN_WORDS:
                severity = "ERROR" if words > SENTENCE_ERROR_WORDS else "WARN"
                yield finding(severity, "sentence-long", f"Shorten this sentence of {words} words.", sentence)
            count = code_count(sentence)
            tucked = index == len(blocks) - 1 and position == len(parts) - 1 and REFERENCE_LABEL.match(sentence)
            if count >= DENSE_WARN_TOKENS and not tucked:
                severity = "ERROR" if count >= DENSE_ERROR_TOKENS else "WARN"
                unit = "row" if is_table else "sentence"
                yield finding(severity, "dense", f"Spread out the {count} references and numbers in this {unit}.", sentence)
            prose = mask(URL, mask(INLINE_CODE, sentence))
            if not EXPLANATION.search(prose):
                for match in jargon.finditer(prose):
                    if not re.match(r"\s+\(", prose[match.end():]):
                        unexplained.setdefault(match[0].lower(), sentence)
    for term, sentence in unexplained.items():
        yield finding("WARN", "jargon", f"Explain or replace “{term}”.", sentence)
    if len(unexplained) >= JARGON_ERROR_TERMS:
        yield finding("ERROR", "jargon-heavy", f"Explain or replace the {len(unexplained)} unfamiliar terms.")
    dated_text = INLINE_CODE.sub(lambda match: match[0].strip("`"), text)
    yield from check_times(dated_text, now)


def check_reply(text, now=None, jargon_extra=(), readers=()):
    now = now or datetime.now(timezone.utc)
    if now.tzinfo is None:
        now = now.replace(tzinfo=timezone.utc)
    text = strip_fences(text).strip()
    return [
        *check_prose(text, jargon_extra, now),
        *check_suggestions(text),
        *check_reader(text, readers),
    ]


def check_line(text, now=None, jargon_extra=()):
    now = now or datetime.now(timezone.utc)
    if now.tzinfo is None:
        now = now.replace(tzinfo=timezone.utc)
    jargon = whole_terms((*JARGON, *jargon_extra))
    lines = (LINE_PREFIX.sub("", line, count=1) for line in strip_fences(text).splitlines() if line.strip())
    return [result for line in lines for result in _check_prose(line, jargon, now)]


# A board line's machine prefix ("- 2026-12-02T10:00Z [DONE topic=X link=https://...]") is not read as prose.
LINE_PREFIX = re.compile(r"^\s*[-*]\s+(?:\d{4}-\d\d-\d\d(?:[T ]\d\d:\d\d(?::\d\d)?Z?)?\s+)?(?:\[[A-Z]+\b[^\]]*\]\s*)?")


WHITE = (1., 1., 1., 1.)
BLACK = (0., 0., 0., 1.)
DARK_CANVAS = (0.07, 0.07, 0.07, 1.)
NAMED_COLORS = {
    "black": "#000", "white": "#fff", "gray": "#808080", "grey": "#808080",
    "red": "#f00", "green": "#008000", "blue": "#00f", "yellow": "#ff0",
    "orange": "#ffa500", "purple": "#800080", "pink": "#ffc0cb", "navy": "#000080",
    "teal": "#008080", "silver": "#c0c0c0", "maroon": "#800000", "olive": "#808000",
    "lime": "#0f0", "aqua": "#0ff", "fuchsia": "#f0f", "rebeccapurple": "#639",
    "darkgray": "#a9a9a9", "darkgrey": "#a9a9a9", "lightgray": "#d3d3d3",
    "lightgrey": "#d3d3d3", "transparent": "#0000",
}
CSS_STRING = r'''"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*' '''.rstrip()
CSS_COMMENT_OR_STRING = re.compile(r"/\*.*?\*/|" + CSS_STRING, re.S)
CSS_IMPORT = re.compile(r"""@import\s+(?:url\(\s*)?['"]?((?:https?:)?//[^\s)'"]+)""", re.I)
CSS_FONT = re.compile(r"""url\(\s*['"]?((?:https?:)?//[^)'"]+)""", re.I)
CSS_IMPORTANT = re.compile(r"\s*!\s*important\s*$", re.I)
CSS_SELECTOR = re.compile(r"(\*|[\w-]+)?((?:[.#][\w-]+|:root)*)$")
DATA_PNG = re.compile(r"^data:image/png;base64,", re.I)
REMOTE = re.compile(r"^(?:https?:)?//", re.I)
LIGHT_MEDIA = re.compile(r"\(\s*prefers-color-scheme\s*:\s*light\s*\)", re.I)
PRINT_MEDIA = re.compile(r"(?<![-\w])print(?![-\w])", re.I)


def clamp(value):
    return max(0., min(1., value))


def color_channel(value, basis=1):
    return clamp(float(value[:-1]) / 100 if value.endswith("%") else float(value) / basis)


def parse_color(value):
    value = value.strip().lower()
    value = NAMED_COLORS.get(value, value)
    if re.fullmatch(r"#[0-9a-f]{3,8}", value) and len(value) in (4, 5, 7, 9):
        digits = value[1:]
        if len(digits) in (3, 4):
            digits = "".join(digit * 2 for digit in digits)
        if len(digits) == 6:
            digits += "ff"
        return tuple(int(digits[index:index + 2], 16) / 255 for index in range(0, 8, 2))
    function = re.fullmatch(r"(rgba?|hsla?)\((.*)\)", value, re.S)
    if not function:
        return None
    parts = [part for part in re.split(r"[,/\s]+", function[2].strip()) if part]
    if len(parts) not in (3, 4):
        return None
    try:
        alpha = color_channel(parts[3]) if len(parts) == 4 else 1.
        if function[1].startswith("rgb"):
            rgb = tuple(color_channel(part, 255) for part in parts[:3])
        else:
            hue = re.fullmatch(r"([+\-]?[\d.]+(?:e[+\-]?\d+)?)(deg|grad|turn|rad)?", parts[0])
            if not hue:
                return None
            turns = {"deg": 360, "grad": 400, "turn": 1, "rad": math.tau}
            degrees = float(hue[1]) / turns[hue[2] or "deg"]
            saturation, lightness = (color_channel(part) for part in parts[1:3])
            rgb = colorsys.hls_to_rgb(degrees % 1, lightness, saturation)
    except (ValueError, OverflowError):
        return None
    result = (*rgb, alpha)
    return result if all(math.isfinite(channel) for channel in result) else None


def composite(color, background):
    alpha = color[3]
    return tuple(channel * alpha + under * (1 - alpha) for channel, under in zip(color[:3], background)) + (1.,)


def linear_channel(channel):
    return channel / 12.92 if channel <= 0.04045 else ((channel + 0.055) / 1.055) ** 2.4


def luminance(color):
    return sum(linear_channel(channel) * weight for channel, weight in zip(color, (0.2126, 0.7152, 0.0722)))


def contrast(color, background):
    light, dark = sorted((luminance(composite(color, background)), luminance(background)), reverse=True)
    return (light + 0.05) / (dark + 0.05)


def css_color_tokens(value):
    # Read top-level tokens so a color inside a gradient is not mistaken for a solid background.
    pattern = re.compile(CSS_STRING + r"|[^\s(),/]+|[(),/]")
    depth = 0
    start = 0
    function = ""
    for match in pattern.finditer(value):
        token = match[0]
        if token == "(":
            if depth == 0:
                start = match.start() - len(function)
            depth += 1
        elif token == ")" and depth:
            depth -= 1
            if depth == 0:
                yield value[start:match.end()]
        elif depth == 0 and token not in (",", "/"):
            if value[match.end():].startswith("("):
                function = token
            else:
                yield token


def background_color(value):
    for token in css_color_tokens(value):
        color = parse_color(token)
        if color is not None:
            return color
    # The shorthand resets background-color when there is no solid color.
    return NAMED_TRANSPARENT


NAMED_TRANSPARENT = (0., 0., 0., 0.)


def css_parts(text, delimiter):
    """Split on a CSS delimiter outside strings and function arguments."""
    tokens = re.compile(CSS_STRING + r"|[();" + re.escape(delimiter) + r"]")
    depth = 0
    start = 0
    for match in tokens.finditer(text):
        if match[0] == "(":
            depth += 1
        elif match[0] == ")":
            depth = max(0, depth - 1)
        elif match[0] == delimiter and not depth:
            yield text[start:match.start()]
            start = match.end()
    yield text[start:]


def declarations(text):
    for part in css_parts(text, ";"):
        name, separator, value = part.partition(":")
        if not separator:
            continue
        name, value = name.strip(), value.strip()
        important = CSS_IMPORTANT.search(value)
        if not name.startswith("--"):
            name = name.lower()
        yield name, CSS_IMPORTANT.sub("", value).strip(), bool(important)


def css_blocks(text):
    """Yield a rule's selector and body, or an at-rule's header and body."""
    pattern = re.compile(CSS_STRING + r"|[(){};]")
    braces = parentheses = start = body = 0
    for match in pattern.finditer(text):
        token = match[0]
        if token == "(":
            parentheses += 1
        elif token == ")":
            parentheses = max(0, parentheses - 1)
        elif not parentheses:
            if token == "{":
                if not braces:
                    header, body = text[start:match.start()].strip(), match.end()
                braces += 1
            elif token == "}" and braces:
                braces -= 1
                if not braces:
                    yield header, text[body:match.start()]
                    start = match.end()
            elif token == ";" and not braces:
                start = match.end()


@dataclass
class CSSRule:
    selectors: tuple
    declarations: tuple
    media: tuple


def read_css(text, media=()):
    text = CSS_COMMENT_OR_STRING.sub(lambda match: "" if match[0].startswith("/*") else match[0], text)
    for selector, body in css_blocks(text):
        lowered = selector.lower()
        if re.match(r"@media(?=\s|\()", lowered):
            yield from read_css(body, (*media, selector[6:].strip()))
        elif lowered == "@layer" or lowered.startswith("@layer "):
            yield from read_css(body, media)
        elif not selector.startswith("@"):
            yield CSSRule(tuple(css_parts(selector, ",")), tuple(declarations(body)), media)


def media_matches(conditions, mode):
    for condition in conditions:
        if not any(media_query_matches(query, mode) for query in css_parts(condition, ",")):
            return False
    return True


def media_query_matches(query, mode):
    query = query.strip().lower()
    if query.startswith("not "):
        return not media_query_matches(query[4:], mode)
    query = re.sub(r"^only\s+", "", query)
    if PRINT_MEDIA.search(query) and mode != "print":
        return False
    if re.match(r"screen\b", query) and mode == "print":
        return False
    scheme = re.search(r"\(\s*prefers-color-scheme\s*:\s*(light|dark)\s*\)", query)
    return not scheme or scheme[1] == ("light" if mode == "light" else "dark")


@dataclass
class Element:
    tag: str
    attrs: dict
    parent: object = None


def simple_specificity(selector, element):
    match = CSS_SELECTOR.fullmatch(selector)
    if not match or not selector or (match[1] not in (None, "*") and match[1].lower() != element.tag):
        return None
    ids = classes = 0
    for part in re.findall(r"[.#][\w-]+|:root", match[2]):
        if part == ":root":
            if element.parent is not None:
                return None
            classes += 1
        elif part.startswith("#"):
            if element.attrs.get("id") != part[1:]:
                return None
            ids += 1
        else:
            if part[1:] not in element.attrs.get("class", "").split():
                return None
            classes += 1
    return ids, classes, int(bool(match[1] and match[1] != "*"))


def specificity(selector, element):
    parts = re.sub(r"\s*>\s*", " > ", selector.strip()).split()
    total = [0, 0, 0]
    direct_parent = True
    for part in reversed(parts):
        if part == ">":
            direct_parent = True
            continue
        while element is not None:
            match = simple_specificity(part, element)
            element = element.parent
            if match is not None or direct_parent:
                break
        else:
            return None
        if match is None:
            return None
        total = [before + after for before, after in zip(total, match)]
        direct_parent = False
    return tuple(total) if parts else None


def element_cascade(element, rules, mode):
    winners = {}
    groups = [(tuple(declarations(element.attrs.get("style", ""))), (1, 0, 0, 0), ())]
    for rule in rules:
        if media_matches(rule.media, mode):
            weights = [weight for selector in rule.selectors if (weight := specificity(selector, element)) is not None]
            if weights:
                groups.append((rule.declarations, (0, *max(weights)), rule.media))
    for source_order, (group, weight, media) in enumerate(groups):
        for index, (name, value, important) in enumerate(group):
            if name == "background":
                name = "background-color"
            rank = (important, *weight, source_order, index)
            if name not in winners or rank >= winners[name][0]:
                winners[name] = (rank, value, media)
    return {name: (value, media) for name, (_, value, media) in winners.items()}


def resolve_vars(value, custom, trail=()):
    while (match := re.search(r"\bvar\(", value, re.I)) is not None:
        rest = value[match.end():]
        depth = 1
        for token in re.finditer(CSS_STRING + r"|[()]", rest):
            if token[0] == "(":
                depth += 1
            elif token[0] == ")":
                depth -= 1
                if not depth:
                    break
        else:
            return None
        args = list(css_parts(rest[:token.start()], ","))
        name = args[0].strip()
        replacement = None
        if name in custom and name not in trail:
            replacement = resolve_vars(custom[name], custom, (*trail, name))
        if replacement is None and len(args) > 1:
            replacement = resolve_vars(",".join(args[1:]).strip(), custom, trail)
        if replacement is None:
            return None
        value = value[:match.start()] + replacement + rest[token.end():]
    return value


def computed_styles(element, rules, mode, inherited_custom):
    cascade = element_cascade(element, rules, mode)
    local = {name: value for name, (value, _) in cascade.items() if name.startswith("--")}
    custom = {**inherited_custom, **local}
    for name, value in local.items():
        resolved = resolve_vars(value, custom, (name,))
        custom[name] = resolved if resolved is not None else "var(--" + name.lstrip("-") + ")"
    values = {}
    for name, (value, media) in cascade.items():
        if not name.startswith("--"):
            resolved = resolve_vars(value, custom)
            if resolved is not None:
                values[name] = resolved, media
    return values, custom


@dataclass
class PageColors:
    background: tuple
    foreground: tuple
    exact_print: bool
    media_background: bool
    custom: dict


@dataclass
class SVG:
    attrs: dict
    rects: list
    styles: list


class ReportParser(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.html = {}
        self.body = {}
        self.scheme = ""
        self.styles = []
        self.scripts = []
        self.pngs = []
        self.external = []
        self.svgs = []
        self.svg_stack = []
        self.capture = None

    def handle_starttag(self, tag, attributes):
        attrs = {name: value or "" for name, value in attributes}
        if tag == "html":
            self.html = attrs
        elif tag == "body":
            self.body = attrs
        elif tag == "meta" and attrs.get("name", "").lower() == "color-scheme":
            self.scheme = attrs.get("content", "")
        elif tag in ("img", "image"):
            src = (attrs.get("src") or attrs.get("href") or attrs.get("xlink:href") or "").strip()
            if DATA_PNG.match(src):
                self.pngs.append(src.split(",", 1)[1])
        elif tag == "link" and REMOTE.match(attrs.get("href", "").strip()):
            rel = attrs.get("rel", "").lower().split()
            if "stylesheet" in rel or attrs.get("as", "").lower() in ("font", "style"):
                self.external.append(attrs["href"])
        elif tag == "svg":
            chart = SVG(attrs, [], [])
            self.svgs.append(chart)
            self.svg_stack.append(chart)
        elif tag == "rect" and self.svg_stack:
            self.svg_stack[-1].rects.append(attrs)
        if tag in ("script", "style"):
            self.capture = (tag, attrs, [])
        if tag == "script" and REMOTE.match(attrs.get("src", "").strip()):
            self.external.append(attrs["src"])

    def handle_startendtag(self, tag, attrs):
        self.handle_starttag(tag, attrs)
        self.handle_endtag(tag)

    def handle_data(self, text):
        if self.capture is not None:
            self.capture[2].append(text)

    def handle_endtag(self, tag):
        if tag == "svg" and self.svg_stack:
            self.svg_stack.pop()
        if self.capture is None or tag != self.capture[0]:
            return
        _, attrs, pieces = self.capture
        content = "".join(pieces)
        if tag == "script":
            self.scripts.append((content, attrs.get("type", "")))
        else:
            if self.svg_stack:
                self.svg_stack[-1].styles.append(content)
            else:
                self.styles.append((content, attrs.get("media", "")))
        self.capture = None


def read_report(text):
    report = ReportParser()
    report.feed(text)
    report.close()
    return report


def page_colors(report, rules, mode):
    root = Element("html", report.html)
    body = Element("body", report.body, root)
    scheme, custom = report.scheme, {}
    foreground = None
    adjustments = {"print-color-adjust": "", "-webkit-print-color-adjust": ""}
    backgrounds = []
    for element in (root, body):
        styles, custom = computed_styles(element, rules, mode, custom)
        if "color-scheme" in styles and styles["color-scheme"][0].lower() != "inherit":
            scheme = styles["color-scheme"][0]
        if "color" in styles:
            foreground = parse_color(styles["color"][0]) or foreground
        for name in adjustments:
            if name in styles and styles[name][0].lower() != "inherit":
                adjustments[name] = styles[name][0].lower()
        if "background-color" in styles:
            value, media = styles["background-color"]
            if value.lower() == "inherit" and backgrounds:
                color = backgrounds[-1][0]
            else:
                color = background_color(value)
            backgrounds.append((color, media))
    dark_scheme = scheme.strip().lower() in ("dark", "only dark", "dark only")
    solid_background = any(color[3] > 0 for color, _ in backgrounds)
    background = WHITE if solid_background or not dark_scheme else DARK_CANVAS
    for color, _ in backgrounds:
        background = composite(color, background)
    explicit_media = any(
        (color[3] > 0 or mode == "light") and any(
            (mode == "print" and PRINT_MEDIA.search(query)) or (mode == "light" and LIGHT_MEDIA.search(query))
            for query in media
        )
        for color, media in backgrounds
    )
    return PageColors(
        background, foreground or (WHITE if dark_scheme else BLACK),
        "exact" in adjustments.values(), explicit_media, custom,
    )


def svg_full_rect(rect, svg):
    def matches(size, other):
        return size.strip() == "100%" or (other and size.strip().removesuffix("px") == other.strip().removesuffix("px"))
    if any(rect.get(axis, "0") not in ("0", "0px", "0%") for axis in ("x", "y")):
        return False
    viewbox = re.split(r"[\s,]+", svg.get("viewbox", "").strip())
    bounds = [viewbox[2], viewbox[3]] if len(viewbox) == 4 else ["", ""]
    return all(
        matches(rect.get(dimension, ""), svg.get(dimension, "")) or matches(rect.get(dimension, ""), bound)
        for dimension, bound in zip(("width", "height"), bounds)
    )


def svg_background(chart, styles=(), custom=None, parent=None, base=WHITE):
    """The chart's own background over `base` (white for a standalone file, the page for an inline chart)."""
    element = Element("svg", chart.attrs, parent)
    rules = [*styles, *(rule for style in chart.styles for rule in read_css(style))]
    values, variables = computed_styles(element, rules, "screen", custom or {})
    result = background_color(values.get("background-color", ("transparent", ()))[0])
    for rect in chart.rects:
        if not svg_full_rect(rect, chart.attrs):
            continue
        attrs, _ = computed_styles(Element("rect", rect, element), rules, "screen", variables)
        fill = attrs.get("fill", (rect.get("fill", values.get("fill", ("black", ()))[0]), ()))[0]
        color = parse_color(resolve_vars(fill, variables) or "") if fill != "none" else None
        if color is not None:
            opacity = attrs.get("fill-opacity", (rect.get("fill-opacity", "1"), ()))[0]
            try:
                color = (*color[:3], color[3] * color_channel(opacity))
            except ValueError:
                pass
            if color[3] == 0:
                continue  # a transparent full-size rect is a hover/hit area, not a background
            result = composite(color, composite(result, base))
        elif fill != "none" and result[3] == 0:
            return None
        break
    return composite(result, base) if result[3] else None


SCRIPT_STRING = r'''"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|`(?:\\.|[^`\\])*`'''
SCRIPT_STRINGS = re.compile(SCRIPT_STRING)
SCRIPT_PART = re.compile(SCRIPT_STRING + r"|[(){}\[\],]")
SCRIPT_COMMENT = re.compile(SCRIPT_STRING + r"|//[^\n]*|/\*.*?\*/", re.S)
SCRIPT_KEY = re.compile(r"""^\s*(?:(["'])([\w$-]+)\1|([\w$-]+))\s*:\s*(.*)$""", re.S)
PLOTLY = re.compile(r"\bPlotly\s*\.\s*newPlot\s*\(")
VEGA = re.compile(r"\bvegaEmbed\s*\(")
VEGA_SCHEMA = re.compile(r"""['"]\$schema['"]\s*:\s*['"][^'"]*vega-lite\b""", re.I)


def script_parts(text):
    """Read the top-level arguments, array items, or properties in a script literal."""
    depth = 0
    start = 0
    for match in SCRIPT_PART.finditer(text):
        token = match[0]
        if token in ("(", "{", "["):
            depth += 1
        elif token in (")", "}", "]"):
            if not depth:
                yield text[start:match.start()].strip()
                return
            depth -= 1
        elif token == "," and not depth:
            yield text[start:match.start()].strip()
            start = match.end()
    if text[start:].strip():
        yield text[start:].strip()


def script_properties(text):
    if not text.startswith("{"):
        return {}
    properties = {}
    for part in script_parts(text[1:]):
        if (match := SCRIPT_KEY.fullmatch(part)) is not None:
            properties[match[2] or match[3]] = match[4]
    return properties


def script_value(text):
    if len(text) >= 2 and text[0] in ('"', "'", "`") and text[0] == text[-1]:
        return text[1:-1]
    return text


def chart_color(value):
    return parse_color(script_value(value))


def plotly_light(layout, check_default):
    properties = script_properties(layout)
    raw_template = properties.get("template", "")
    template = script_properties(script_properties(raw_template).get("layout", ""))
    dark_template = any("dark" in part.lower().split("_") for part in script_value(raw_template).split("+"))
    paper = chart_color(properties.get("paper_bgcolor", template.get("paper_bgcolor", "")))
    plot = chart_color(properties.get("plot_bgcolor", template.get("plot_bgcolor", "")))
    if paper is not None and luminance(composite(paper, WHITE)) > IMAGE_MAX_LUMINANCE:
        return True
    under_plot = composite(paper, WHITE) if paper is not None else DARK_CANVAS if dark_template else WHITE
    if plot is not None and luminance(composite(plot, under_plot)) > IMAGE_MAX_LUMINANCE:
        return True
    return check_default and paper is None and not dark_template


def vega_light(spec):
    properties = script_properties(spec)
    background = properties.get("background", script_properties(properties.get("config", "")).get("background", ""))
    color = chart_color(background)
    return color is None or luminance(composite(color, WHITE)) > IMAGE_MAX_LUMINANCE


def chart_scripts(content, media_type):
    script = SCRIPT_COMMENT.sub(lambda match: match[0] if match[0][0] in "\"'`" else "", content).strip()
    code = mask(SCRIPT_STRINGS, script)

    def resolve(argument):
        if re.fullmatch(r"[\w$]+", argument):
            assignment = re.search(rf"\b{re.escape(argument)}\s*=\s*(?={{)", code)
            if assignment:
                return next(script_parts(script[assignment.end():]), argument)
        return argument

    examined = set()
    for match in PLOTLY.finditer(code):
        args = list(script_parts(script[match.end():]))
        container = script_properties(resolve(args[1])) if len(args) > 1 else {}
        layout = resolve(args[2]) if len(args) > 2 else container.get("layout", "")
        examined.add(layout)
        if plotly_light(layout, check_default=True):
            yield "Plotly chart"
    properties = script_properties(script)
    layout = properties.get("layout", script)
    if layout not in examined and plotly_light(layout, check_default=False):
        yield "Plotly chart"

    examined.clear()
    for match in VEGA.finditer(code):
        args = list(script_parts(script[match.end():]))
        if len(args) > 1:
            spec = resolve(args[1])
            if spec.startswith("{"):
                examined.add(spec)
                if vega_light(spec):
                    yield "Vega-Lite chart"
    if script.startswith("{") and script not in examined and (
        "vega-lite" in media_type.lower() or VEGA_SCHEMA.search(script)
    ) and vega_light(script):
        yield "Vega-Lite chart"


def check_html(text):
    report = read_report(text)
    rules = [rule for content, media in report.styles for rule in read_css(content, (media,) if media else ())]
    screen = page_colors(report, rules, "screen")
    if luminance(screen.background) > PAGE_MAX_LUMINANCE:
        yield finding("ERROR", "html-light-bg", "Use a dark page background.")
    if contrast(screen.foreground, screen.background) < MIN_CONTRAST:
        yield finding("ERROR", "html-contrast", "Give the page text more contrast against its background.")

    light = page_colors(report, rules, "light")
    if light.media_background and luminance(light.background) > PAGE_MAX_LUMINANCE:
        yield finding("WARN", "html-light-scheme", "Keep the background dark with a light system theme.")
    printed = page_colors(report, rules, "print")
    if (not (printed.media_background or printed.exact_print)
            or luminance(printed.background) > PAGE_MAX_LUMINANCE
            or contrast(printed.foreground, printed.background) < MIN_CONTRAST):
        yield finding("ERROR", "html-print", "Keep the printed page dark with readable light text.")

    parent = Element("body", report.body, Element("html", report.html))
    for chart in report.svgs:
        background = svg_background(chart, rules, screen.custom, parent, screen.background)
        if background is not None and luminance(background) > IMAGE_MAX_LUMINANCE:
            yield finding("ERROR", "html-chart-light", "Give this embedded SVG a dark background.", "SVG chart")
    for index, encoded in enumerate(report.pngs, 1):
        try:
            data = base64.b64decode("".join(encoded.split()), validate=True)
            width, _ = png_dimensions(data)
        except (ValueError, binascii.Error):
            yield finding("WARN", "image-unchecked", "Could not read this embedded PNG.", f"PNG {index}")
            continue
        if width > EMBEDDED_PNG_MIN_WIDTH:
            levels = image_levels(data)
            if levels is None:
                yield finding("WARN", "image-unchecked", "Could not measure this embedded PNG.", f"PNG {index}")
            elif levels[0] > IMAGE_MAX_LUMINANCE:
                yield finding("ERROR", "html-chart-light", "Give this embedded PNG a dark background.", f"PNG {index}")
    for script, media_type in report.scripts:
        for chart in chart_scripts(script, media_type):
            yield finding("ERROR", "html-chart-light", "Give this embedded chart a dark background.", chart)

    external = report.external.copy()
    styles = [content for content, _ in report.styles] + [style for svg in report.svgs for style in svg.styles]
    for content in styles:
        clean = CSS_COMMENT_OR_STRING.sub(lambda match: "" if match[0].startswith("/*") else match[0], content)
        external.extend(match[1] for match in CSS_IMPORT.finditer(clean))
        for header, block in css_blocks(clean):
            if header.lower() == "@font-face":
                external.extend(match[1] for match in CSS_FONT.finditer(block))
    for source in dict.fromkeys(external):
        yield finding("WARN", "html-external", "Bundle this dependency so the report works offline.", source)


PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"
PNG_CHANNELS = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}
LINEAR_BYTES = tuple(linear_channel(channel / 255) for channel in range(256))


def png_dimensions(data):
    if not data.startswith(PNG_SIGNATURE) or len(data) < 33 or data[12:16] != b"IHDR":
        raise ValueError("Invalid PNG header")
    width, height = struct.unpack_from(">II", data, 16)
    if width == 0 or height == 0:
        raise ValueError("Invalid PNG dimensions")
    return width, height


def png_chunks(data):
    offset = len(PNG_SIGNATURE)
    while offset + 12 <= len(data):
        size, name = struct.unpack_from(">I4s", data, offset)
        end = offset + 8 + size
        if end + 4 > len(data):
            raise ValueError("Truncated PNG chunk")
        yield name, data[offset + 8:end]
        if name == b"IEND":
            return
        offset = end + 4
    raise ValueError("Missing PNG end")


def paeth(left, above, corner):
    estimate = left + above - corner
    left_delta, above_delta, corner_delta = abs(estimate - left), abs(estimate - above), abs(estimate - corner)
    if left_delta <= min(above_delta, corner_delta):
        return left
    return above if above_delta <= corner_delta else corner


def png_rows(data, stride, channels):
    previous = bytearray(stride)
    for start in range(0, len(data), stride + 1):
        method = data[start]
        if method > 4:
            raise ValueError("Unknown PNG row filter")
        row = bytearray(data[start + 1:start + 1 + stride])
        if method:
            for index in range(stride):
                left = row[index - channels] if index >= channels else 0
                above = previous[index]
                corner = previous[index - channels] if index >= channels else 0
                if method == 1:
                    predictor = left
                elif method == 2:
                    predictor = above
                elif method == 3:
                    predictor = (left + above) // 2
                else:
                    predictor = paeth(left, above, corner)
                row[index] = (row[index] + predictor) & 255
        yield row
        previous = row


def rgba_luminance(r, g, b, a=255):
    if a == 255:
        return LINEAR_BYTES[r] * 0.2126 + LINEAR_BYTES[g] * 0.7152 + LINEAR_BYTES[b] * 0.0722
    if a == 0:
        return 1.
    return luminance(composite((r / 255, g / 255, b / 255, a / 255), WHITE))


def png_luminances(row, kind, palette, transparency):
    if kind == 3:
        return (palette[index] for index in row)
    if kind == 0:
        return (1. if value == transparency else LINEAR_BYTES[value] for value in row)
    if kind == 4:
        return (rgba_luminance(gray, gray, gray, alpha) for gray, alpha in zip(row[::2], row[1::2]))
    if kind == 2:
        return (1. if pixel == transparency else rgba_luminance(*pixel)
                for pixel in zip(row[::3], row[1::3], row[2::3]))
    return (rgba_luminance(*pixel) for pixel in zip(row[::4], row[1::4], row[2::4], row[3::4]))


def image_means(rows, width, height):
    side = math.ceil(width * IMAGE_BORDER_FRACTION)
    top = math.ceil(height * IMAGE_BORDER_FRACTION)
    total = border = border_count = 0
    for y, row in enumerate(rows):
        values = list(row)
        row_total = sum(values)
        total += row_total
        if y < top or y >= height - top or 2 * side >= width:
            border += row_total
            border_count += width
        else:
            border += sum(values[:side]) + sum(values[-side:])
            border_count += 2 * side
    return total / (width * height), border / border_count


def png_levels(data):
    width, height = png_dimensions(data)
    depth, kind, compression, filtering, interlace = data[24:29]
    if depth != 8 or kind not in PNG_CHANNELS or compression or filtering or interlace or width * height > PNG_MAX_PIXELS:
        raise ValueError("Unsupported PNG format")

    palette = []
    transparency = b""
    pieces = []
    for name, part in png_chunks(data):
        if name == b"PLTE":
            palette = list(zip(part[::3], part[1::3], part[2::3]))
        elif name == b"tRNS":
            transparency = part
        elif name == b"IDAT":
            pieces.append(part)
    if kind == 3:
        palette = [
            rgba_luminance(*color, transparency[index] if index < len(transparency) else 255)
            for index, color in enumerate(palette)
        ]
    elif kind == 0:
        transparency = struct.unpack(">H", transparency)[0] if transparency else None
    elif kind == 2:
        transparency = struct.unpack(">HHH", transparency) if transparency else None

    channels = PNG_CHANNELS[kind]
    stride = width * channels
    size = (stride + 1) * height
    decoder = zlib.decompressobj()
    raw = decoder.decompress(b"".join(pieces), size + 1)
    if len(raw) != size or not decoder.eof:
        raise ValueError("Invalid PNG pixel data")
    rows = (png_luminances(row, kind, palette, transparency) for row in png_rows(raw, stride, channels))
    return image_means(rows, width, height)


PGM_TOKEN = re.compile(rb"(?:\s|#[^\r\n]*)*([^\s#]+)")
PGM_SEPARATOR = re.compile(rb"\r\n|\s")


def pgm_images(data):
    """Read one or more binary P5 images without stripping whitespace from their pixels."""
    offset = 0
    while offset < len(data):
        header = []
        for _ in range(4):
            match = PGM_TOKEN.match(data, offset)
            if not match:
                raise ValueError("Invalid grayscale image header")
            header.append(match[1])
            offset = match.end()
        magic, width, height, maximum = header
        width, height, maximum = int(width), int(height), int(maximum)
        separator = PGM_SEPARATOR.match(data, offset)
        if magic != b"P5" or not separator or min(width, height, maximum) < 1 or maximum > 65535:
            raise ValueError("Invalid grayscale image")
        start = separator.end()
        size = width * height * (1 if maximum < 256 else 2)
        offset = start + size
        if offset > len(data):
            raise ValueError("Truncated grayscale image")
        pixels = memoryview(data)[start:offset]
        samples = iter(pixels) if maximum < 256 else (sample[0] for sample in struct.iter_unpack(">H", pixels))
        yield width, height, maximum, samples


def run_renderer(argv, data):
    return subprocess.run(
        argv, input=data, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
        check=True, timeout=PROGRAM_TIMEOUT_SECONDS,
    ).stdout


def image_levels(data):
    try:
        return png_levels(data)
    except (ValueError, struct.error, zlib.error, IndexError):
        pass
    magick = shutil.which("magick")
    if magick:
        try:
            rendered = run_renderer([
                magick, "png:-", "-background", "white", "-alpha", "remove",
                "-resize", f"{FALLBACK_IMAGE_SIZE}x{FALLBACK_IMAGE_SIZE}",
                "-colorspace", "gray", "-depth", "8", "pgm:-",
            ], data)
            width, height, maximum, pixels = next(pgm_images(rendered))
            rows = ([next(pixels) / maximum for _ in range(width)] for _ in range(height))
            return image_means(rows, width, height)
        except (OSError, subprocess.SubprocessError, ValueError, StopIteration):
            pass
    return None


def check_image(data, kind=None):
    if kind == "svg" or (kind is None and not data.startswith(PNG_SIGNATURE)):
        charts = read_report(data.decode("utf-8-sig")).svgs
        if not charts:
            raise ValueError("Expected an SVG image")
        background = svg_background(charts[0])
        if background is None or luminance(background) > IMAGE_MAX_LUMINANCE:
            yield finding("ERROR", "image-light", "Give this SVG a solid dark background.")
        return

    levels = image_levels(data)
    if levels is None:
        yield finding("WARN", "image-unchecked", "Could not measure this PNG.")
    else:
        mean, border = levels
        if mean > IMAGE_MAX_LUMINANCE:
            yield finding("ERROR", "image-light", "Use a darker image background.")
        elif border > IMAGE_MAX_LUMINANCE:
            yield finding("ERROR", "image-light", "Use a darker border around the image.")


def check_pdf(data):
    renderer = shutil.which("pdftoppm")
    if renderer is None:
        yield finding("WARN", "pdf-unchecked", "Install pdftoppm to check the PDF background.")
        return
    # Read the PDF from stdin. Omitting the output prefix sends all pages to stdout.
    rendered = run_renderer([renderer, "-r", str(PDF_DPI), "-gray", "-l", str(PDF_MAX_PAGES), "-"], data)
    if not rendered:
        raise ValueError("Could not render any PDF pages")
    for page, (width, height, maximum, pixels) in enumerate(pgm_images(rendered), 1):
        if sum(pixels) / (width * height * maximum) > IMAGE_MAX_LUMINANCE:
            yield finding("ERROR", "pdf-light", "Use a darker background on this PDF page.", f"Page {page}")


SUFFIX_MODES = {
    ".md": "reply", ".txt": "reply", ".html": "html", ".htm": "html",
    ".pdf": "pdf", ".png": "image", ".svg": "image",
}


def read_input(filename, binary):
    if filename == "-":
        return sys.stdin.buffer.read() if binary else sys.stdin.read()
    path = Path(filename)
    return path.read_bytes() if binary else path.read_text(encoding="utf-8-sig")


def write_report(findings, output_json):
    errors = sum(item.severity == "ERROR" for item in findings)
    warnings = sum(item.severity == "WARN" for item in findings)
    score = ERROR_WEIGHT * errors + warnings
    if output_json:
        print(json.dumps({
            "findings": [asdict(item) for item in findings],
            "errors": errors, "warnings": warnings, "score": score,
        }))
    else:
        for item in findings:
            excerpt = f" [{item.excerpt}]" if item.excerpt else ""
            print(f"{item.severity} {item.rule}: {item.message}{excerpt}")
        print(f"readcheck: {errors} errors, {warnings} warnings, score {score}")
    return errors


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("reply", "line", "html", "pdf", "image", "auto"))
    parser.add_argument("file", nargs="?", default="-", metavar="FILE")
    parser.add_argument("--now", metavar="ISO", help="override the current UTC time for text checks")
    parser.add_argument("--json", action="store_true", help="write a JSON report")
    parser.add_argument("--warn-only", action="store_true", help="exit successfully even when checks report errors")
    parser.add_argument("--jargon-extra", metavar="FILE", help="read additional terms, one per line")
    parser.add_argument("--reader", metavar="NAME", action="append", default=[], help="flag this name in replies")
    args = parser.parse_intermixed_args(argv)

    suffix = Path(args.file).suffix.lower()
    mode = args.mode
    if mode == "auto":
        mode = "reply" if args.file == "-" else SUFFIX_MODES.get(suffix)
        if mode is None:
            parser.error("choose a mode for this file extension")
    try:
        now = parse_iso(args.now) if args.now else datetime.now(timezone.utc)
        extra = Path(args.jargon_extra).read_text(encoding="utf-8-sig").splitlines() if args.jargon_extra else ()
        data = read_input(args.file, binary=mode in ("image", "pdf"))
        if mode == "reply":
            results = check_reply(data, now, extra, args.reader)
        elif mode == "line":
            results = check_line(data, now, extra)
        elif mode == "html":
            results = check_html(data)
        elif mode == "pdf":
            results = check_pdf(data)
        else:
            kind = suffix[1:] if suffix in (".png", ".svg") else None
            results = check_image(data, kind)
        errors = write_report(list(results), args.json)
    except (OSError, ValueError, OverflowError, subprocess.SubprocessError) as error:
        print(f"readcheck: {error}", file=sys.stderr)
        return 2
    return int(bool(errors) and not args.warn_only)


if __name__ == "__main__":
    sys.exit(main())
