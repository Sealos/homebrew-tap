class Flint < Formula
  desc "Desktop app for watching and managing Kubernetes clusters"
  homepage "https://github.com/Sealos/flint"
  url "https://github.com/Sealos/flint/archive/refs/tags/v0.12.1.tar.gz"
  sha256 "d02c5a534a1058ca0eea94d4e4d824a29162e7724cb3ceedb67eb44fe5bf1a5e"
  license "Apache-2.0"
  head "https://github.com/Sealos/flint.git", branch: "master"

  # GPUI compiles its Metal shaders at run time (gpui-kit enables `runtime_shaders`), so the
  # Command Line Tools are enough: no full Xcode.
  depends_on "rust" => :build
  depends_on :macos

  def install
    # The release profile with the locked dependencies, as the release workflow builds it, for this
    # Mac's architecture only. No `automation` feature: that test-only channel never ships.
    system "cargo", "install", *std_cargo_args(path: "crates/flint-app")

    # Flint.app as scripts/package-macos-app.sh builds it, without the DMG.
    # CFBundleVersion must be X.Y.Z, also for --HEAD builds.
    app_version = (buildpath/"Cargo.toml").read[/^version = "(\d+\.\d+\.\d+)"/, 1]
    odie "no X.Y.Z version in Cargo.toml" if app_version.nil?

    app = buildpath/"Flint.app"
    (app/"Contents/MacOS").mkpath
    (app/"Contents/Resources").mkpath
    cp bin/"flint", app/"Contents/MacOS/flint"
    cp "assets/brand/Flint.icns", app/"Contents/Resources/Flint.icns"
    cp "LICENSE", app/"Contents/Resources/LICENSE"
    cp "crates/flint-app/assets/icons/LICENSE-LUCIDE", app/"Contents/Resources/LICENSE-LUCIDE"
    (app/"Contents/Info.plist").write (buildpath/"packaging/macos/Info.plist").read.gsub("@VERSION@", app_version)
    (app/"Contents/PkgInfo").write "APPL????"
    system "plutil", "-lint", app/"Contents/Info.plist"
    # Ad-hoc signature: Apple silicon refuses unsigned code, and it seals Info.plist and the
    # resources with the executable.
    system "codesign", "--force", "--deep", "--sign", "-", app
    system "codesign", "--verify", "--deep", "--strict", app
    prefix.install app
  end

  def caveats
    <<~EOS
      The first install builds Flint from source and takes a while (about 15 minutes or more).

      Flint.app is in #{opt_prefix}/Flint.app. To find it in Launchpad and Spotlight, link it
      into Applications:
        ln -sf "#{opt_prefix}/Flint.app" ~/Applications/Flint.app
      or open it directly:
        open "#{opt_prefix}/Flint.app"
    EOS
  end

  test do
    output = shell_output("#{bin}/flint --version")
    assert_match(/^flint \d+\.\d+\.\d+/, output)
    assert_match version.to_s, output unless version.head?
  end
end
