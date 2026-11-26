#!/usr/bin/env python3
"""Group log lines into error signatures, so agents read a table instead of raw logs.

Usage: log_signatures.py [--all] [--top N] [--width N] LOGFILE...
Prints a Markdown table: signature ID, count, number of files, first occurrence,
normalized message. By default only warning and error lines are counted.
"""
import argparse
import re
import sys

KEYWORDS = re.compile(
    r"\b(error|err|fatal|critical|severe|warn|warning|panic|exception|traceback|failed|failure)\b",
    re.IGNORECASE,
)
# Android logcat levels: "E/Tag" (brief format) or " E Tag:" (threadtime format)
LOGCAT_LEVEL = re.compile(r"(^|\s)[EWF]/|\s[EWF]\s")

SUBSTITUTIONS = [
    # logcat threadtime prefix: "11-15 20:40:01.123  1234  1250 "
    (re.compile(r"^\d{2}-\d{2} \d{2}:\d{2}:\d{2}\.\d+\s+\d+\s+\d+\s+"), ""),
    # ISO 8601 and similar timestamps
    (re.compile(r"\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}:\d{2}(?:[.,]\d+)?(?:Z|[+-]\d{2}:?\d{2})?"), ""),
    (re.compile(r"\b[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\b", re.IGNORECASE), "<uuid>"),
    (re.compile(r"\b0x[0-9a-f]+\b", re.IGNORECASE), "<hex>"),
    (re.compile(r"\b[0-9a-f]{16,}\b", re.IGNORECASE), "<hash>"),
    (re.compile(r"(?<![A-Za-z_])\d+(?:\.\d+)?"), "<n>"),
    (re.compile(r"\s+"), " "),
]


def looks_like_problem(line: str) -> bool:
    return bool(KEYWORDS.search(line) or LOGCAT_LEVEL.search(line))


def normalize(line: str) -> str:
    for pattern, replacement in SUBSTITUTIONS:
        line = pattern.sub(replacement, line)
    return line.strip()


def main() -> int:
    parser = argparse.ArgumentParser(description="Group log lines into error signatures.")
    parser.add_argument("files", nargs="+", help="log files")
    parser.add_argument("--all", action="store_true", help="count every line, not only warnings and errors")
    parser.add_argument("--top", type=int, default=30, help="rows to print (default 30)")
    parser.add_argument("--width", type=int, default=140, help="signature length (default 140)")
    args = parser.parse_args()

    signatures = {}
    read_files = 0
    for path in args.files:
        try:
            handle = open(path, encoding="utf-8", errors="replace")
        except OSError as error:
            print(f"skipped {path}: {error}", file=sys.stderr)
            continue
        read_files += 1
        with handle:
            for number, line in enumerate(handle, 1):
                line = line.rstrip("\n")
                if not line.strip():
                    continue
                if not args.all and not looks_like_problem(line):
                    continue
                key = normalize(line)[: args.width]
                if not key:
                    continue
                entry = signatures.get(key)
                if entry is None:
                    entry = signatures[key] = {"count": 0, "files": set(), "first": f"{path}:{number}"}
                entry["count"] += 1
                entry["files"].add(path)

    rows = sorted(signatures.items(), key=lambda item: -item[1]["count"])[: args.top]
    print(f"{len(signatures)} signatures in {read_files} file(s); showing {len(rows)}")
    print("| id | count | files | first | signature |")
    print("|---|---|---|---|---|")
    for index, (key, entry) in enumerate(rows, 1):
        text = key.replace("|", "\\|")
        print(f"| S-{index:02d} | {entry['count']} | {len(entry['files'])} | {entry['first']} | {text} |")
    return 0


if __name__ == "__main__":
    sys.exit(main())
