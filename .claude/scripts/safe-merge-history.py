#!/usr/bin/env python3
"""
Safely merge a conflicted history.jsonl during git rebase/merge.

JSONL files are append-only logs (one JSON object per line). Merge strategy:
- Read both sides of the conflict (ours + theirs)
- Union all unique lines
- Sort by timestamp if present, else preserve original order
- Write back without conflict markers

Exits 0 on success, 1 on failure (caller should abort merge).
"""
import sys
import json
import re
from pathlib import Path


def parse_conflict(text):
    """Split a file with conflict markers into (ours, theirs, prefix, suffix).

    Returns None if no conflict markers found.
    """
    pattern = re.compile(
        r"^<{7} .*?\n(.*?)^={7}\n(.*?)^>{7} .*?\n",
        re.MULTILINE | re.DOTALL,
    )
    matches = list(pattern.finditer(text))
    if not matches:
        return None

    ours_blocks = []
    theirs_blocks = []
    last_end = 0
    clean_parts = []

    for m in matches:
        clean_parts.append(text[last_end : m.start()])
        ours_blocks.append(m.group(1))
        theirs_blocks.append(m.group(2))
        last_end = m.end()

    clean_parts.append(text[last_end:])
    common = "".join(clean_parts)
    return common, ours_blocks, theirs_blocks


def line_key(line):
    """Stable key for dedup. Use raw line trimmed."""
    return line.strip()


def line_timestamp(line):
    """Try to extract a sortable timestamp from a JSONL entry."""
    s = line.strip()
    if not s:
        return ""
    try:
        obj = json.loads(s)
    except Exception:
        return ""
    for k in ("timestamp", "ts", "time", "createdAt", "created_at"):
        if k in obj:
            return str(obj[k])
    return ""


def merge_jsonl(common, ours_blocks, theirs_blocks):
    """Union lines from common + ours + theirs, dedup, sort by timestamp."""
    all_lines = []
    seen = set()

    def add(text):
        for line in text.splitlines(keepends=False):
            if not line.strip():
                continue
            k = line_key(line)
            if k in seen:
                continue
            seen.add(k)
            all_lines.append(line)

    add(common)
    for block in ours_blocks:
        add(block)
    for block in theirs_blocks:
        add(block)

    # Sort by timestamp if all have one. Otherwise leave order alone.
    timestamped = [(line_timestamp(l), i, l) for i, l in enumerate(all_lines)]
    if all(t for t, _, _ in timestamped):
        timestamped.sort(key=lambda x: (x[0], x[1]))
        all_lines = [l for _, _, l in timestamped]

    return "\n".join(all_lines) + "\n"


def main():
    if len(sys.argv) != 2:
        print("usage: safe-merge-history.py <path>", file=sys.stderr)
        return 2

    path = Path(sys.argv[1])
    if not path.exists():
        print(f"file not found: {path}", file=sys.stderr)
        return 1

    text = path.read_text(encoding="utf-8", errors="replace")
    parsed = parse_conflict(text)
    if parsed is None:
        print(f"no conflict markers in {path} -- nothing to merge", file=sys.stderr)
        return 0

    common, ours, theirs = parsed
    merged = merge_jsonl(common, ours, theirs)
    path.write_text(merged, encoding="utf-8")
    print(f"merged {path}: {len(merged.splitlines())} unique lines")
    return 0


if __name__ == "__main__":
    sys.exit(main())
