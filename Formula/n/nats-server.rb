class NatsServer < Formula
  desc "Lightweight cloud messaging system"
  homepage "https://nats.io"
  url "https://github.com/nats-io/nats-server/archive/refs/tags/v2.15.3.tar.gz"
  sha256 "034a2a7535d67ae6f28962976a530dad1bd912dd2d9af05a3990f3b7e674008e"
  license "Apache-2.0"
  head "https://github.com/nats-io/nats-server.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-6"
    sha256 cellar: :any_skip_relocation, sequoia: "1cb75fecbe74cfc004093b180107144aa004712914c2b7351f732fe4b9ebe0a8"
  end

  depends_on "go" => :build

  # `test do` block runs a local server
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  service do
    run opt_bin/"nats-server"
  end

  test do
    port = free_port
    http_port = free_port
    args = %W[
      --port=#{port}
      --http_port=#{http_port}
      --pid=#{testpath}/pid
      --log=#{testpath}/log
    ]
    with_test_process(bin/"nats-server", *args) do
      sleep 3

      assert_match version.to_s, shell_output("curl localhost:#{http_port}/varz")
      assert_path_exists testpath/"log"
    end
  end
end
