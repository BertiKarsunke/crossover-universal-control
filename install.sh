#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

install_dir="${INSTALL_DIR:-/Applications}"
if [[ ! -d "$install_dir" || ! -w "$install_dir" ]]; then
  echo "Cannot write to installation directory: $install_dir" >&2
  exit 1
fi

./build-app.sh
app=".build/Crossover.app"
codesign --force --deep -s "${SIGN_ID:--}" "$app"
codesign --verify --deep "$app"
if [[ "$install_dir" -ef .build ]]; then
  echo "Installation directory cannot be the build directory: $install_dir" >&2
  exit 1
fi

if pgrep -x Crossover >/dev/null; then
  osascript -e 'quit app "Crossover"' || true
  sleep 2
  if pgrep -x Crossover >/dev/null; then
    pkill -x Crossover || true
  fi
fi

destination="$install_dir/Crossover.app"
rm -rf "$destination"
ditto "$app" "$destination"
if [[ "${NO_LAUNCH:-0}" != 1 ]]; then
  open "$destination"
fi
echo "Installed $destination"
