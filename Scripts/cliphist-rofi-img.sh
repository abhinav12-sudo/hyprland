#!/usr/bin/env bash
tmp=/tmp/cliphist-thumbs

# When an entry is selected, rofi calls this script with it as $1
if [[ -n "$1" ]]; then
    cliphist decode <<<"$1" | wl-copy >/dev/null 2>&1
    exit
fi

mkdir -p "$tmp"

# Drop thumbnails older than a day so /tmp doesn't grow forever
find "$tmp" -type f -mtime +1 -delete 2>/dev/null

cliphist list | while IFS= read -r line; do
    id="${line%%$'\t'*}"
    body="${line#*$'\t'}"

    # Only treat real image entries as images (not text that happens to say "png")
    if [[ "$body" == "[[ binary data"* && "$body" =~ (png|jpe?g|bmp) ]]; then
        f="$tmp/$id.${BASH_REMATCH[1]}"
        if [[ ! -s "$f" ]]; then
            cliphist decode "$id" > "$f" 2>/dev/null || rm -f "$f"
        fi
        if [[ -s "$f" ]]; then
            printf '%s\0icon\x1f%s\n' "$line" "$f"
            continue
        fi
    fi
    printf '%s\n' "$line"
done