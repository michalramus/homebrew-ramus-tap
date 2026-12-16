# ramus-tap

Personal Homebrew tap.

```sh
brew tap michalramus/ramus-tap
brew install --cask eye-protector
brew install --cask curfew
brew install --cask immich-selector
brew install --cask shotlister
```

## Bumping

After a release is published with its dmg asset:

```sh
scripts/bump.sh <cask> <version>   # e.g. scripts/bump.sh curfew 0.4.0
```

Downloads the asset, updates `version` and `sha256`, runs `brew style`, commits. Does not push.
