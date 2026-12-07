class Paneru < Formula
  desc "Sliding, tiling window manager for MacOS"
  homepage "https://github.com/karinushka/paneru"
  url "https://github.com/karinushka/paneru/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "89a23cb54e425f4d47b1a618d1d1f5671be932724b003fcdf3ccab9b01c6bbff"
  license "MIT"
  head "https://github.com/karinushka/paneru.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "27dda4b52ad0e0cba6d6ac00010cba1f183e151e6a0a5eb38ea535331ca15e91"
  end

  depends_on "rust" => :build
  depends_on :macos

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  # The test verifies that the binary has been correctly installed.
  # Once the binary is installed, the user will have to:
  # - Configure the initial configuration file.
  # - Start the binary directly or install it as a service.
  # - Grant the required AXUI priviledge in System Preferences.
  test do
    assert_match version.to_s, shell_output("#{bin}/paneru --version")
  end
end
