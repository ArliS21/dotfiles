#!/usr/bin/env bash
# Uso del disco (/ raíz) para waybar.
df -B1 --output=pcent / 2>/dev/null | tail -1 | tr -dc '0-9' | \
    while IFS= read -r pct || [ -n "$pct" ]; do
        printf '{"text":"\360\237\222\275 %s%%","class":""}' "$pct"
    done
