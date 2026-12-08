class Tfswitch < Formula
  desc "Command-line tool to switch between Terraform versions"
  homepage "https://tfswitch.warrensbox.com"
  url "https://github.com/warrensbox/terraform-switcher/archive/refs/tags/v1.21.0.tar.gz"
  sha256 "d439d200b2ba3c2477da073a1de6e8103efb8740cdab9d7eb0ec5c70dc697a56"
  license "MIT"
  head "https://github.com/warrensbox/terraform-switcher.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "3f73cdf7d12f1dc291a6ab67648a5c9e4007e9d0d7efc19dec910a2c057772bf"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"

    system "go", "build", *std_go_args(ldflags: "-X main.version=v#{version}")

    bash_completion.install "completions/tfswitch.bash"
    fish_completion.install "completions/tfswitch.fish"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tfswitch --version")

    (testpath/"versions.tf").write <<~HCL
      terraform {
        required_version = "~> 1.5.0"
      }
    HCL
    assert_match 'Version "1.5.7" matches requirement "~> 1.5.0"',
                 shell_output("#{bin}/tfswitch --match-version-requirement 1.5.7 2>&1")
    assert_match 'Version "1.6.0" mismatches requirement "~> 1.5.0"',
                 shell_output("#{bin}/tfswitch --match-version-requirement 1.6.0 2>&1", 2)
  end
end
