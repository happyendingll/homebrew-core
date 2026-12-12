class Ekphos < Formula
  desc "Terminal-based markdown research tool inspired by Obsidian"
  homepage "https://ekphos.nostacks.xyz/"
  url "https://github.com/nostacks/ekphos/archive/refs/tags/v0.60.50.tar.gz"
  sha256 "b5a0726978cebe61744152c64255880e38fb30259b95ff30f78e6b2026bccf46"
  license "MIT"
  head "https://github.com/nostacks/ekphos.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "77c5d6d6d16cdd034142dd923519ff77ff99e0dbc2c79cbdf7ddb30efb765f31"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # ekphos is a TUI application
    assert_match version.to_s, shell_output("#{bin}/ekphos --version")

    assert_match "Resetting ekphos configuration...", shell_output("#{bin}/ekphos --reset")
  end
end
