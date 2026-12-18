# Homebrew tap for Flint

[Flint](https://github.com/Sealos/flint) is a desktop app for watching and managing Kubernetes clusters.

## Install

```sh
brew install sealos/tap/flint
flint --version
```

The formula builds Flint from source on your Mac, so the first install takes a while (Rust and the dependencies
are compiled). Because Homebrew builds it locally, the result is not quarantined and Gatekeeper does not block it:
no Apple signing is involved. The Xcode Command Line Tools are enough; full Xcode is not needed.

It installs the `flint` command and `Flint.app`. To find the app in Launchpad and Spotlight, link it into
Applications:

```sh
ln -sf "$(brew --prefix)/opt/flint/Flint.app" ~/Applications/Flint.app
```

or open it directly with `open "$(brew --prefix)/opt/flint/Flint.app"`.

Upgrade with `brew upgrade flint`.

## Latest master

```sh
brew install --HEAD sealos/tap/flint
```

builds the current `master` branch instead of the latest release. Update it with `brew upgrade --fetch-HEAD flint`.

## Updates

The formula follows Flint releases by hand for now: each release needs a new `url` and `sha256` in
`Formula/flint.rb`.
