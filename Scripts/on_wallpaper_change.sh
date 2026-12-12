#!/usr/bin/env bash
export PATH="$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
{
  echo "=== $(date) | wallpaper: $1"
  ~/scripts/pywal_global_update.sh "$1"
  echo "exit code: $?"
} >> /tmp/wallpaper-change.log 2>&1
