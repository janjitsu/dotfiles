#!/bin/bash
############################
# scripts/sticky-notes-export.sh
# Parse an indicator-stickynotes backup file and export each note as its
# own Markdown file, grouped into subfolders by category.
#
# Usage:
#   ./scripts/sticky-notes-export.sh [input-file] [output-dir]
#
# Defaults:
#   input-file: ~/.config/indicator-stickynotes
#   output-dir: dotfiles/tmp/sticky-notes-md
#
# Notes commonly contain sensitive data (passwords, personal info), so the
# default output dir lives under tmp/, which is gitignored.
############################

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(dirname "$SCRIPT_DIR")"

INPUT="${1:-$HOME/.config/indicator-stickynotes}"
OUTPUT_DIR="${2:-$DOTFILES_DIR/tmp/sticky-notes-md}"

if [[ ! -f "$INPUT" ]]; then
    echo "✗ Sticky notes file not found: $INPUT"
    exit 1
fi

mkdir -p "$OUTPUT_DIR"

echo "=== Sticky Notes Export ==="
echo "Source: $INPUT"
echo "Output: $OUTPUT_DIR"
echo ""

python3 - "$INPUT" "$OUTPUT_DIR" <<'PYEOF'
import json
import os
import re
import sys

input_path, output_dir = sys.argv[1], sys.argv[2]

with open(input_path, encoding="utf-8") as f:
    data = json.load(f)

categories = data.get("categories", {})


def slugify(text, fallback):
    text = text.strip().lstrip("#").strip()
    slug = re.sub(r"[^a-z0-9]+", "-", text.lower()).strip("-")
    return slug or fallback


def category_name(cat_id):
    if not cat_id:
        return "uncategorized"
    return categories.get(cat_id, {}).get("name", "uncategorized")


def note_title(body):
    for line in body.splitlines():
        line = line.strip()
        if not line or re.fullmatch(r"[-=~_]+", line):
            continue
        return line
    return ""


count = 0
for note in data.get("notes", []):
    uuid = note["uuid"]
    body = note.get("body", "")
    cat = category_name(note.get("cat", ""))

    cat_dir = os.path.join(output_dir, slugify(cat, "uncategorized"))
    os.makedirs(cat_dir, exist_ok=True)

    slug = slugify(note_title(body), uuid[:8])
    path = os.path.join(cat_dir, f"{slug}.md")
    if os.path.exists(path):
        path = os.path.join(cat_dir, f"{slug}-{uuid[:8]}.md")

    frontmatter = (
        "---\n"
        f"category: {cat}\n"
        f"uuid: {uuid}\n"
        f"last_modified: {note.get('last_modified', '')}\n"
        "---\n\n"
    )

    with open(path, "w", encoding="utf-8") as out:
        out.write(frontmatter + body + "\n")

    count += 1

print(f"Exported {count} notes")
PYEOF

echo ""
echo "=== Export complete ==="
echo "⚠ Notes may contain sensitive data (passwords, personal info)."
echo "  Keep $OUTPUT_DIR out of git (it's under tmp/, already gitignored)."
