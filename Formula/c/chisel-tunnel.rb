class ChiselTunnel < Formula
  desc "Fast TCP/UDP tunnel over HTTP"
  homepage "https://github.com/jpillora/chisel"
  url "https://github.com/jpillora/chisel/archive/refs/tags/v1.13.1.tar.gz"
  sha256 "a408c1fa3d55bd9aa05616f38e14dfb41682538038d423e19813586e429220f9"
  license "MIT"
  head "https://github.com/jpillora/chisel.git", branch: "master"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any_skip_relocation, sequoia: "a84246683fbcd5ef1fb029bec416507ba483df5d305cab1d65f635ebb40530fe"
  end

  depends_on "go" => :build

  conflicts_with "chisel-ubuntu", because: "both install `chisel` binaries"
  conflicts_with "foundry", because: "both install `chisel` binaries"

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/jpillora/chisel/share.BuildVersion=v#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"chisel")
  end

  test do
    server_port = free_port
    with_test_process(bin/"chisel", "server", "-p", server_port.to_s, [:out, :err] => File::NULL) do
      sleep 2
      assert_match "Connected", shell_output("curl -v 127.0.0.1:#{server_port} 2>&1")
    end
  end
end
