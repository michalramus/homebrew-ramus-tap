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
  shotlister)
    githubRepo="michalramus/obs-shotlister"
    armAssetName="shotlister-${versionNumber}-mac-arm64.dmg"
    intelAssetName="shotlister-${versionNumber}-mac-x64.dmg" ;;
  *)
    echo "unknown cask: $caskName" >&2
    exit 1 ;;
esac

caskFile="Casks/${caskName}.rb"

downloadDir="$(mktemp -d)"
trap 'rm -rf "$downloadDir"' EXIT

# Arch casks have one sha256 per arch: "arm:" and "intel:" lines
if [[ -n "${armAssetName:-}" ]]; then
  gh release download "v${versionNumber}" -R "$githubRepo" -p "$armAssetName" -p "$intelAssetName" -D "$downloadDir"
  armSha="$(shasum -a 256 "$downloadDir/$armAssetName" | cut -d' ' -f1)"
  intelSha="$(shasum -a 256 "$downloadDir/$intelAssetName" | cut -d' ' -f1)"

  if grep -q "^  version \"${versionNumber}\"$" "$caskFile" \
    && grep -q "arm: *\"${armSha}\"" "$caskFile" \
    && grep -q "intel: \"${intelSha}\"" "$caskFile"; then
    echo "$caskName already at $versionNumber"
    exit 0
  fi

  sed -i '' -E "s/^  version \".*\"$/  version \"${versionNumber}\"/" "$caskFile"
  sed -i '' -E "s/(arm: +)\"[0-9a-f]+\"/\1\"${armSha}\"/" "$caskFile"
  sed -i '' -E "s/(intel: )\"[0-9a-f]+\"/\1\"${intelSha}\"/" "$caskFile"
else
  gh release download "v${versionNumber}" -R "$githubRepo" -p "$assetName" -D "$downloadDir"
  assetSha="$(shasum -a 256 "$downloadDir/$assetName" | cut -d' ' -f1)"

  if grep -q "^  version \"${versionNumber}\"$" "$caskFile" \
    && grep -q "^  sha256 \"${assetSha}\"$" "$caskFile"; then
    echo "$caskName already at $versionNumber"
    exit 0
  fi

  sed -i '' -E "s/^  version \".*\"$/  version \"${versionNumber}\"/" "$caskFile"
  sed -i '' -E "s/^  sha256 \".*\"$/  sha256 \"${assetSha}\"/" "$caskFile"
fi

if ! brew style "$caskFile"; then
  git checkout -- "$caskFile"
  echo "brew style failed, restored $caskFile" >&2
  exit 1
fi

git add "$caskFile"
git commit -m "chore: bump ${caskName} to ${versionNumber}" -- "$caskFile"
