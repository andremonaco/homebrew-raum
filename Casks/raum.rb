cask "raum" do
  arch arm: "aarch64", intel: "x64"

  version "0.2.0"
  sha256 arm:   "1ad6414dfe2b06580affbf64c7a7ef4c76b0c939207c1802e875ec6525d8638d",
         intel: "b99e632d50a4d3146fd793d3a10559b770639b10ccca2fb1612a25afb3f8a705"

  url "https://github.com/andremonaco/raum/releases/download/v#{version}/raum_#{version}_#{arch}.dmg"
  name "raum"
  desc "Lightning-fast, recoverable terminals for AI agent harnesses"
  homepage "https://github.com/andremonaco/raum"

  livecheck do
    url :url
    strategy :github_latest
  end

  # The app needs macOS 26 (bundle.macOS.minimumSystemVersion in
  # src-tauri/tauri.conf.json); a bare symbol means "this release or newer".
  depends_on macos: :tahoe
  depends_on formula: "tmux"

  app "raum.app"
  # `raum <dir>` opens a directory as a project from the terminal. The wrapper
  # (bundled at Contents/Resources/raum-cli) launches the GUI detached so the
  # shell returns immediately.
  binary "#{appdir}/raum.app/Contents/Resources/raum-cli", target: "raum"

  # Homebrew only unlinks the artifacts recorded in the *installed* cask's
  # receipt, and the `binary` stanza above only landed in 0.1.11. Receipts
  # written before that — and receipts that never got refreshed across an
  # upgrade; we have seen a 0.1.14 install still carrying a 0.1.3 receipt —
  # list only `app` + `zap`, so uninstalling the old version leaves
  # `bin/raum` behind. Linking the binary then finds an occupied target,
  # raises "It seems there is already a Binary at '<prefix>/bin/raum'", and
  # the whole upgrade rolls back: the user stays pinned to their installed
  # version until they delete the symlink by hand.
  #
  # Drop the orphan first (preflight steps run before any artifact is
  # installed, whatever their position in this file). Only a symlink
  # pointing into a raum.app bundle is touched — exactly the link we, or a
  # manual DMG install, created — and the `binary` stanza recreates it
  # immediately. Without `sudo:` the removal is best-effort: an unwritable
  # prefix leaves the link in place and linking raises the error above,
  # where `brew upgrade --cask --force raum` still gets through.
  preflight_steps do
    remove "bin/raum", base: :homebrew_prefix,
           symlink_target_contains: "raum.app/Contents/Resources/raum-cli"
  end

  zap trash: [
    "~/Library/Application Support/de.raum.desktop",
    "~/Library/Caches/de.raum.desktop",
    "~/Library/Preferences/de.raum.desktop.plist",
  ]
end
