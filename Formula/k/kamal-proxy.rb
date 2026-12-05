class KamalProxy < Formula
  desc "Lightweight proxy server for Kamal"
  homepage "https://kamal-deploy.org/"
  url "https://github.com/basecamp/kamal-proxy/archive/refs/tags/v0.10.4.tar.gz"
  sha256 "8cef2b9ecb09b5bebc924225efd71ce547e07d172009c7c7d111cca1f64d1654"
  license "MIT"
  head "https://github.com/basecamp/kamal-proxy.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "9054c836273ecabe6250c52069551c26d76df5eae685789d484ec865b1801905"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/kamal-proxy"
  end

  test do
    assert_match "HTTP proxy for zero downtime deployments", shell_output(bin/"kamal-proxy")

    read, write = IO.pipe
    port = free_port
    with_test_process(bin/"kamal-proxy", "run", "--http-port=#{port}", out: write, signal: "HUP") do
      system "curl -A 'HOMEBREW' http://localhost:#{port} > /dev/null 2>&1"
      sleep 2

      output = read.gets
      assert_match "Starting kamal-proxy", output
    end
  end
end
