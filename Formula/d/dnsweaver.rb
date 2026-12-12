class Dnsweaver < Formula
  desc "Automatic DNS records for containers, VMs and clusters"
  homepage "https://maxfield-allison.github.io/dnsweaver/"
  url "https://github.com/maxfield-allison/dnsweaver/archive/refs/tags/v3.7.0.tar.gz"
  sha256 "4a37bfdff4e6b05ef0ada5f182d5b5532fdb677eee68decb999752ced72c8506"
  license "MIT"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "a25ef6b2685538078df4ad573a688bec79b133d446abdf9fb95914155b01386f"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.Version=v#{version}
      -X main.BuildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/dnsweaver"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dnsweaver --version")

    # With no provider configured, validation must fail and say why.
    output = shell_output("#{bin}/dnsweaver --validate 2>&1", 1)
    assert_match "no providers configured", output
  end
end
