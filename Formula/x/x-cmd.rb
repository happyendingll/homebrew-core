class XCmd < Formula
  desc "Bootstrap 1000+ command-line tools in seconds"
  homepage "https://x-cmd.com"
  url "https://github.com/x-cmd/x-cmd/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "90f4160c07d938eff5c491d5453d10bc02148ef36186a1400f39ba1b3a725324"
  license all_of: ["Apache-2.0", "MIT", "BSD-3-Clause"]
  head "https://github.com/x-cmd/x-cmd.git", branch: "X"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any_skip_relocation, sequoia: "9b3869b5ae25648a227c7b0692e81c69df454a3b566782fcdf7528d2115ea58a"
  end

  deny_network_access!

  def install
    # Build an `:all` bottle
    inreplace %w[mod/brew/lib/snap mod/mac/lib/sb/lib.sb mod/x-cmd/lib/bin/x], "/opt/homebrew", HOMEBREW_PREFIX

    prefix.install Dir.glob("*")
    prefix.install Dir.glob(".x-cmd")
    inreplace prefix/"mod/x-cmd/lib/bin/x-cmd", "/opt/homebrew/Cellar/x-cmd/latest", prefix.to_s
    bin.install prefix/"mod/x-cmd/lib/bin/x-cmd"
  end

  test do
    assert_match "Welcome to x-cmd", shell_output("#{bin}/x-cmd 2>&1")
    assert_match "hello", shell_output("#{bin}/x-cmd cowsay hello")
  end
end
