class KamalProxy < Formula
  desc "Lightweight proxy server for Kamal"
  homepage "https://kamal-deploy.org/"
  url "https://github.com/basecamp/kamal-proxy/archive/refs/tags/v0.10.5.tar.gz"
  sha256 "630a82c112601ca78cf03f009f815221874cbbfa7698caa37dd8ba689dddcacf"
  license "MIT"
  head "https://github.com/basecamp/kamal-proxy.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any_skip_relocation, sequoia: "2f491e109ac9831b14485b50174db344d788eac8f57dfb4369db7e303f3dce77"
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
