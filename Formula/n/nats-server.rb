class NatsServer < Formula
  desc "Lightweight cloud messaging system"
  homepage "https://nats.io"
  url "https://github.com/nats-io/nats-server/archive/refs/tags/v2.15.4.tar.gz"
  sha256 "c713341c8a3a9a5c00bb4f652bc0495bc752bd15336585ee51f1df781c949b96"
  license "Apache-2.0"
  head "https://github.com/nats-io/nats-server.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any_skip_relocation, sequoia: "5d9cfe035316e6d4ef31bc5e8a050cef5eb7b4b83e98a6ffcdae709642b3374c"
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
