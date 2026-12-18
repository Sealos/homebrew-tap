class Flint < Formula
  desc "Desktop app for watching and managing Kubernetes clusters"
  homepage "https://github.com/Sealos/flint"
  url "https://github.com/Sealos/flint/releases/download/v0.12.1/flint-v0.12.1-macos-universal.tar.gz"
  sha256 "6fb7992f9a6313035694efd69bb71c840b712c8cebcf829b9022a78ebada9205"
  license "Apache-2.0"

  depends_on :macos

  def install
    bin.install "flint"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/flint --version")
  end
end
