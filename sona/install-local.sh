#!/usr/bin/env bash
# Install Creative Adults X for just you on Sona.
# Run: sona/install-local.sh        It appears in the menu under Games.
# To remove it: sona/install-local.sh remove
# Your players, tokens and achievements stay in ~/.local/share/SonaGroop/CreativeAdultsX.
set -euo pipefail
cd "$(dirname "$0")/.."
SHARE=${XDG_DATA_HOME:-$HOME/.local/share}
LINK=$SHARE/creative-adults-x/app
if [ "${1:-}" = remove ]; then
  rm -f "$LINK" "$SHARE/applications/creative-adults-x.desktop"
  echo "Creative Adults X removed from the menu. Your progress is kept."
  exit 0
fi
mkdir -p "$SHARE/creative-adults-x" "$SHARE/applications"
echo "Building Creative Adults X..."
nix-build default.nix -o "$LINK" >/dev/null
sed "s|^Exec=.*|Exec=$LINK/bin/creative-adults-x|" sona/creative-adults-x.desktop > "$SHARE/applications/creative-adults-x.desktop"
command -v update-desktop-database >/dev/null && update-desktop-database "$SHARE/applications" 2>/dev/null || true
echo "Creative Adults X installed. Find it in the menu under Games."
