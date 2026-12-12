class DdnsGo < Formula
  desc "Simple and easy-to-use DDNS"
  homepage "https://github.com/jeessy2/ddns-go"
  url "https://github.com/jeessy2/ddns-go/archive/refs/tags/v6.18.2.tar.gz"
  sha256 "3c16cf58bc46fc46ecefd0035124878c5449e6f1d7a4175702d2f8656716311d"
  license "MIT"
  head "https://github.com/jeessy2/ddns-go.git", branch: "master"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "81b8a9cc9175ee83579765eef201d5f35b82f27b8d1ad6bcb41eed9c509a7257"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=v#{version}
      -X main.buildTime=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ddns-go -v")

    port = free_port
    with_test_process(bin/"ddns-go", "-l", ":#{port}", "-c", testpath/"ddns-go.yaml") do
      sleep 1

      system "curl", "--silent", "localhost:#{port}/clearLog"
      output = shell_output("curl --silent localhost:#{port}/logs")
      assert_match "Temporary Redirect", output
    end
  end
end
