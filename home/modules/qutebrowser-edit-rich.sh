tmp=$(mktemp --suffix=.md)
orig=$(mktemp)
saved=$(mktemp)
trap 'rm -f "$tmp" "$orig" "$saved"' EXIT

has_saved=0
if wl-paste -n -t text > "$saved" 2>/dev/null; then has_saved=1; fi
wl-copy --clear

echo 'fake-key <Ctrl-a>' >> "$QUTE_FIFO"
echo 'fake-key <Ctrl-c>' >> "$QUTE_FIFO"
sleep 0.3
wl-paste -n > "$tmp" 2>/dev/null || true
cp "$tmp" "$orig"

# Without --gtk-single-instance=false, ghostty hands off to a running
# instance and exits at once.
ghostty --gtk-single-instance=false -e nvim "$tmp"

if ! cmp -s <(printf '%s' "$(cat "$tmp")") <(printf '%s' "$(cat "$orig")"); then
  printf '%s' "$(cat "$tmp")" | wl-copy
  echo 'fake-key <Ctrl-a>' >> "$QUTE_FIFO"
  echo 'fake-key <Ctrl-v>' >> "$QUTE_FIFO"
  sleep 0.5
fi

if [ "$has_saved" = 1 ]; then wl-copy < "$saved"; else wl-copy --clear; fi
