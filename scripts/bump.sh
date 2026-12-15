#!/usr/bin/env bash
# Bumps a cask to a released version: downloads the dmg, updates version and sha256, commits.
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "usage: $0 <cask> <version>" >&2
  exit 2
fi

caskName="$1"
versionNumber="${2#v}"

scriptDir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$scriptDir/.."

case "$caskName" in
  eye-protector)
    githubRepo="michalramus/eye-protector"
    assetName="EyeProtector-v${versionNumber}.dmg" ;;
  curfew)
    githubRepo="michalramus/eye-protector"
    assetName="Curfew-v${versionNumber}.dmg" ;;
  immich-selector)
    githubRepo="michalramus/immich-selector"
    assetName="Immich.Selector-v${versionNumber}-macos.dmg" ;;
  *)
    echo "unknown cask: $caskName" >&2
    exit 1 ;;
esac

caskFile="Casks/${caskName}.rb"

downloadDir="$(mktemp -d)"
trap 'rm -rf "$downloadDir"' EXIT

gh release download "v${versionNumber}" -R "$githubRepo" -p "$assetName" -D "$downloadDir"
assetSha="$(shasum -a 256 "$downloadDir/$assetName" | cut -d' ' -f1)"

if grep -q "^  version \"${versionNumber}\"$" "$caskFile" \
  && grep -q "^  sha256 \"${assetSha}\"$" "$caskFile"; then
  echo "$caskName already at $versionNumber"
  exit 0
fi

sed -i '' -E "s/^  version \".*\"$/  version \"${versionNumber}\"/" "$caskFile"
sed -i '' -E "s/^  sha256 \".*\"$/  sha256 \"${assetSha}\"/" "$caskFile"

if ! brew style "$caskFile"; then
  git checkout -- "$caskFile"
  echo "brew style failed, restored $caskFile" >&2
  exit 1
fi

git add "$caskFile"
git commit -m "chore: bump ${caskName} to ${versionNumber}" -- "$caskFile"
