class Ekphos < Formula
  desc "Terminal-based markdown research tool inspired by Obsidian"
  homepage "https://ekphos.nostacks.xyz/"
  url "https://github.com/nostacks/ekphos/archive/refs/tags/v0.60.30.tar.gz"
  sha256 "e034129b3f1b11b47472a15af3d7ccc2cb6ad2fca72aecef41fa86e969851377"
  license "MIT"
  head "https://github.com/nostacks/ekphos.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "309f080a8c24281d18e148bc3e7630d7ae6025c7e613587100dbef41bdd523ed"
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
